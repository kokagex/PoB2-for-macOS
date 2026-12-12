#import <Cocoa/Cocoa.h>
#import <objc/runtime.h>
#define GLFW_EXPOSE_NATIVE_COCOA
#include <GLFW/glfw3.h>
#include <GLFW/glfw3native.h>

#define QUEUE_SIZE 64
#define MARKED_SIZE 4096

static unsigned int char_queue[QUEUE_SIZE];
static int queue_head = 0;
static int queue_tail = 0;

static NSView* ime_view = nil;
static BOOL text_active = NO;
static char marked_utf8[MARKED_SIZE];
static int marked_sel_start = 0;
static int marked_sel_len = 0;
static BOOL caret_known = NO;
static NSRect caret_rect;

static IMP orig_key_down;
static IMP orig_set_marked;
static IMP orig_unmark;
static IMP orig_insert;
static IMP orig_first_rect;
static IMP orig_marked_range;

static void char_callback(GLFWwindow* window, unsigned int codepoint) {
    (void)window;
    int next = (queue_head + 1) % QUEUE_SIZE;
    if (next != queue_tail) {
        char_queue[queue_head] = codepoint;
        queue_head = next;
    }
}

static int utf8_len_of(NSString* s, NSUInteger utf16_end) {
    if (utf16_end > [s length]) utf16_end = [s length];
    return (int)[[s substringToIndex:utf16_end] lengthOfBytesUsingEncoding:NSUTF8StringEncoding];
}

static void clear_marked(void) {
    marked_utf8[0] = '\0';
    marked_sel_start = 0;
    marked_sel_len = 0;
}

static void store_marked(id string, NSRange sel) {
    NSString* s = [string isKindOfClass:[NSAttributedString class]] ? [string string] : (NSString*)string;
    const char* utf8 = [s UTF8String];
    if (!utf8 || strlen(utf8) >= MARKED_SIZE) {
        clear_marked();
        return;
    }
    memcpy(marked_utf8, utf8, strlen(utf8) + 1);
    NSUInteger loc = sel.location == NSNotFound ? [s length] : sel.location;
    marked_sel_start = utf8_len_of(s, loc);
    marked_sel_len = utf8_len_of(s, loc + sel.length) - marked_sel_start;
}

static BOOL view_has_marked(id view) {
    return [(id<NSTextInputClient>)view hasMarkedText];
}

static void discard_composition(id view) {
    [[view inputContext] discardMarkedText];
    ((void (*)(id, SEL))orig_unmark)(view, @selector(unmarkText));
    clear_marked();
}

static void ime_key_down(id self, SEL cmd, NSEvent* event) {
    if (text_active && view_has_marked(self)) {
        [self interpretKeyEvents:@[event]];
        return;
    }
    ((void (*)(id, SEL, NSEvent*))orig_key_down)(self, cmd, event);
    if (!text_active && view_has_marked(self)) {
        discard_composition(self);
    }
}

static void ime_set_marked(id self, SEL cmd, id string, NSRange sel, NSRange repl) {
    ((void (*)(id, SEL, id, NSRange, NSRange))orig_set_marked)(self, cmd, string, sel, repl);
    if (view_has_marked(self)) {
        store_marked(string, sel);
    } else {
        clear_marked();
    }
}

static void ime_unmark(id self, SEL cmd) {
    ((void (*)(id, SEL))orig_unmark)(self, cmd);
    clear_marked();
}

// GLFW 3.4 insertText does not clear its marked text, so hasMarkedText stays YES after a commit.
static void ime_insert(id self, SEL cmd, id string, NSRange repl) {
    ((void (*)(id, SEL, id, NSRange))orig_insert)(self, cmd, string, repl);
    ((void (*)(id, SEL))orig_unmark)(self, @selector(unmarkText));
    clear_marked();
}

// GLFW 3.4 markedRange reports one less than the marked length, so the IME does not report deleting a one-char composition.
static NSRange ime_marked_range(id self, SEL cmd) {
    NSRange r = ((NSRange (*)(id, SEL))orig_marked_range)(self, cmd);
    if (r.location == NSNotFound) return r;
    return NSMakeRange(r.location, r.length + 1);
}

static NSRect ime_first_rect(id self, SEL cmd, NSRange range, NSRangePointer actual) {
    if (!caret_known) {
        return ((NSRect (*)(id, SEL, NSRange, NSRangePointer))orig_first_rect)(self, cmd, range, actual);
    }
    NSRect bounds = [self bounds];
    NSRect in_view = NSMakeRect(caret_rect.origin.x,
                                bounds.size.height - caret_rect.origin.y - caret_rect.size.height,
                                caret_rect.size.width, caret_rect.size.height);
    NSRect in_window = [self convertRect:in_view toView:nil];
    return [[self window] convertRectToScreen:in_window];
}

static IMP swap_method(Class cls, SEL sel, IMP replacement) {
    Method m = class_getInstanceMethod(cls, sel);
    if (!m) return NULL;
    return method_setImplementation(m, replacement);
}

static void install_ime_hooks(NSView* view) {
    Class cls = [view class];
    if (!class_getInstanceMethod(cls, @selector(keyDown:)) ||
        !class_getInstanceMethod(cls, @selector(setMarkedText:selectedRange:replacementRange:)) ||
        !class_getInstanceMethod(cls, @selector(unmarkText)) ||
        !class_getInstanceMethod(cls, @selector(insertText:replacementRange:)) ||
        !class_getInstanceMethod(cls, @selector(firstRectForCharacterRange:actualRange:)) ||
        !class_getInstanceMethod(cls, @selector(markedRange)) ||
        ![view respondsToSelector:@selector(hasMarkedText)]) {
        return;
    }
    orig_key_down = swap_method(cls, @selector(keyDown:), (IMP)ime_key_down);
    orig_set_marked = swap_method(cls, @selector(setMarkedText:selectedRange:replacementRange:), (IMP)ime_set_marked);
    orig_unmark = swap_method(cls, @selector(unmarkText), (IMP)ime_unmark);
    orig_insert = swap_method(cls, @selector(insertText:replacementRange:), (IMP)ime_insert);
    orig_first_rect = swap_method(cls, @selector(firstRectForCharacterRange:actualRange:), (IMP)ime_first_rect);
    orig_marked_range = swap_method(cls, @selector(markedRange), (IMP)ime_marked_range);
    ime_view = view;
}

void CharInput_Init(void* glfw_window) {
    if (!glfw_window) return;
    queue_head = 0;
    queue_tail = 0;
    clear_marked();
    glfwSetCharCallback((GLFWwindow*)glfw_window, char_callback);
    if (ime_view) return;
    @autoreleasepool {
        NSWindow* win = glfwGetCocoaWindow((GLFWwindow*)glfw_window);
        if (win) install_ime_hooks([win contentView]);
    }
}

int GetCharInput(void) {
    if (queue_head == queue_tail) return 0;
    unsigned int cp = char_queue[queue_tail];
    queue_tail = (queue_tail + 1) % QUEUE_SIZE;
    return (int)cp;
}

int CharInput_IMEAvailable(void) {
    return ime_view != nil;
}

void CharInput_CancelComposition(void) {
    if (ime_view && view_has_marked(ime_view)) {
        @autoreleasepool {
            discard_composition(ime_view);
        }
    }
}

void CharInput_SetTextActive(int active) {
    text_active = active ? YES : NO;
    if (!text_active) CharInput_CancelComposition();
}

const char* CharInput_GetMarkedText(int* sel_start, int* sel_len) {
    if (sel_start) *sel_start = marked_sel_start;
    if (sel_len) *sel_len = marked_sel_len;
    return marked_utf8;
}

void CharInput_SetCaretRect(int x, int y, int height) {
    NSRect r = NSMakeRect(x, y, 1, height);
    if (caret_known && NSEqualRects(r, caret_rect)) return;
    caret_rect = r;
    caret_known = YES;
    if (ime_view) {
        @autoreleasepool {
            [[ime_view inputContext] invalidateCharacterCoordinates];
        }
    }
}
