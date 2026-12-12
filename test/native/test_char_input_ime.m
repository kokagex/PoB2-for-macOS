#import <Cocoa/Cocoa.h>
#define GLFW_EXPOSE_NATIVE_COCOA
#include <GLFW/glfw3.h>
#include <GLFW/glfw3native.h>

void CharInput_Init(void* glfw_window);
int GetCharInput(void);
int CharInput_IMEAvailable(void);
void CharInput_SetTextActive(int active);
void CharInput_CancelComposition(void);
const char* CharInput_GetMarkedText(int* sel_start, int* sel_len);
void CharInput_SetCaretRect(int x, int y, int height);

static int fails = 0;
static int key_presses[GLFW_KEY_LAST + 1];

static void check(const char* name, BOOL ok, NSString* detail) {
    if (ok) {
        printf("PASS %s\n", name);
    } else {
        fails++;
        printf("FAIL %s %s\n", name, detail ? [detail UTF8String] : "");
    }
}

static void key_cb(GLFWwindow* w, int key, int sc, int action, int mods) {
    (void)w; (void)sc; (void)mods;
    if (action == GLFW_PRESS && key >= 0 && key <= GLFW_KEY_LAST) key_presses[key]++;
}

static void press(NSWindow* win, NSView* view, unsigned short code, NSString* chars) {
    NSEvent* ev = [NSEvent keyEventWithType:NSEventTypeKeyDown location:NSZeroPoint modifierFlags:0
                                  timestamp:0 windowNumber:[win windowNumber] context:nil
                                 characters:chars charactersIgnoringModifiers:chars isARepeat:NO keyCode:code];
    [view keyDown:ev];
    NSEvent* up = [NSEvent keyEventWithType:NSEventTypeKeyUp location:NSZeroPoint modifierFlags:0
                                  timestamp:0 windowNumber:[win windowNumber] context:nil
                                 characters:chars charactersIgnoringModifiers:chars isARepeat:NO keyCode:code];
    [view keyUp:up];
}

static void mark(NSView* view, NSString* s, NSRange sel) {
    [(id<NSTextInputClient>)view setMarkedText:s selectedRange:sel replacementRange:NSMakeRange(NSNotFound, 0)];
}

static NSString* drain_chars(void) {
    NSMutableString* out = [NSMutableString string];
    int cp;
    while ((cp = GetCharInput()) != 0) {
        uint32_t c = (uint32_t)cp;
        [out appendString:[[NSString alloc] initWithBytes:&c length:4 encoding:NSUTF32LittleEndianStringEncoding]];
    }
    return out;
}

int main(void) {
    @autoreleasepool {
        if (!glfwInit()) { printf("FAIL glfwInit\n"); return 1; }
        glfwWindowHint(GLFW_CLIENT_API, GLFW_NO_API);
        glfwWindowHint(GLFW_VISIBLE, GLFW_FALSE);
        GLFWwindow* w = glfwCreateWindow(640, 400, "ime", NULL, NULL);
        glfwSetKeyCallback(w, key_cb);
        CharInput_Init(w);
        NSWindow* win = glfwGetCocoaWindow(w);
        NSView* view = [win contentView];
        id<NSTextInputClient> client = (id<NSTextInputClient>)view;

        check("hooks install on the GLFW 3.4 content view (a GLFW upgrade that renames its methods fails here)",
              CharInput_IMEAvailable() == 1, nil);

        CharInput_SetTextActive(1);
        press(win, view, 36, @"\r");
        check("Enter with no composition still reaches the app as a key", key_presses[GLFW_KEY_ENTER] == 1,
              [NSString stringWithFormat:@"enter=%d", key_presses[GLFW_KEY_ENTER]]);

        mark(view, @"かんじ", NSMakeRange(3, 0));
        int ss = -1, sl = -1;
        const char* m = CharInput_GetMarkedText(&ss, &sl);
        check("composing text is exposed as UTF-8 with the caret as a byte offset",
              strcmp(m, "かんじ") == 0 && ss == 9 && sl == 0,
              [NSString stringWithFormat:@"%s ss=%d sl=%d", m, ss, sl]);

        press(win, view, 36, @"\r");
        press(win, view, 51, @"\x7f");
        press(win, view, 53, @"\x1b");
        press(win, view, 123, @"");
        press(win, view, 48, @"\t");
        check("Enter / Backspace / Esc / Left / Tab during composition never reach the app as keys",
              key_presses[GLFW_KEY_ENTER] == 1 && key_presses[GLFW_KEY_BACKSPACE] == 0 &&
              key_presses[GLFW_KEY_ESCAPE] == 0 && key_presses[GLFW_KEY_LEFT] == 0 && key_presses[GLFW_KEY_TAB] == 0,
              [NSString stringWithFormat:@"enter=%d back=%d esc=%d left=%d tab=%d", key_presses[GLFW_KEY_ENTER],
               key_presses[GLFW_KEY_BACKSPACE], key_presses[GLFW_KEY_ESCAPE], key_presses[GLFW_KEY_LEFT],
               key_presses[GLFW_KEY_TAB]]);

        mark(view, @"かんじへんかん", NSMakeRange(3, 4));
        m = CharInput_GetMarkedText(&ss, &sl);
        check("the clause being converted is reported as a byte range", ss == 9 && sl == 12,
              [NSString stringWithFormat:@"ss=%d sl=%d", ss, sl]);

        drain_chars();
        [client insertText:@"漢字変換" replacementRange:NSMakeRange(NSNotFound, 0)];
        NSString* got = drain_chars();
        m = CharInput_GetMarkedText(NULL, NULL);
        check("committing delivers the characters and ends the composition",
              [got isEqualToString:@"漢字変換"] && m[0] == '\0' && ![client hasMarkedText],
              [NSString stringWithFormat:@"got=%@ marked=%s has=%d", got, m, [client hasMarkedText]]);

        press(win, view, 36, @"\r");
        check("Enter after a commit reaches the app again (GLFW leaves stale marked text without the hook)",
              key_presses[GLFW_KEY_ENTER] == 2, [NSString stringWithFormat:@"enter=%d", key_presses[GLFW_KEY_ENTER]]);

        mark(view, @"か", NSMakeRange(1, 0));
        NSRange mr = [client markedRange];
        check("a one-char composition reports its full length (else the IME never says it was backspaced away)",
              mr.location == 0 && mr.length == 1,
              [NSString stringWithFormat:@"markedRange=%lu,%lu", (unsigned long)mr.location, (unsigned long)mr.length]);
        mark(view, @"", NSMakeRange(0, 0));
        mr = [client markedRange];
        check("no composition reports an empty marked range", mr.location == NSNotFound,
              [NSString stringWithFormat:@"markedRange=%lu,%lu", (unsigned long)mr.location, (unsigned long)mr.length]);
        m = CharInput_GetMarkedText(NULL, NULL);
        check("an empty composition (Esc in the IME) clears the exposed text", m[0] == '\0' && ![client hasMarkedText],
              [NSString stringWithFormat:@"marked=%s", m]);

        mark(view, @"か", NSMakeRange(1, 0));
        CharInput_SetTextActive(0);
        m = CharInput_GetMarkedText(NULL, NULL);
        check("losing the text field throws the composition away", m[0] == '\0' && ![client hasMarkedText],
              [NSString stringWithFormat:@"marked=%s", m]);

        mark(view, @"か", NSMakeRange(1, 0));
        press(win, view, 0, @"a");
        m = CharInput_GetMarkedText(NULL, NULL);
        check("with no text field, keys reach the app and no composition is left to swallow the next key",
              key_presses[GLFW_KEY_A] == 1 && m[0] == '\0' && ![client hasMarkedText],
              [NSString stringWithFormat:@"a=%d marked=%s", key_presses[GLFW_KEY_A], m]);

        CharInput_SetTextActive(1);
        mark(view, @"か", NSMakeRange(1, 0));
        CharInput_CancelComposition();
        check("cancel ends a composition while the field stays active", ![client hasMarkedText], nil);

        CharInput_SetCaretRect(100, 50, 20);
        NSRect r = [client firstRectForCharacterRange:NSMakeRange(0, 0) actualRange:NULL];
        NSRect content = [win contentRectForFrameRect:[win frame]];
        double ex = content.origin.x + 100;
        double ey = content.origin.y + content.size.height - 50 - 20;
        check("the candidate window is placed at the caret in screen coordinates (top-left origin input)",
              fabs(r.origin.x - ex) < 0.5 && fabs(r.origin.y - ey) < 0.5 && fabs(r.size.height - 20) < 0.5,
              [NSString stringWithFormat:@"got=%@ want=(%g,%g)", NSStringFromRect(r), ex, ey]);

        glfwDestroyWindow(w);
        glfwTerminate();
    }
    printf("%s\n", fails == 0 ? "ALL PASS" : "FAILED");
    return fails == 0 ? 0 : 1;
}
