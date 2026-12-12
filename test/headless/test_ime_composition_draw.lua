-- run: cd src && luajit ../test/headless/test_ime_composition_draw.lua   (needs: eval "$(luarocks --lua-version 5.1 path)", </dev/null)
-- Guarantees: while the IME is composing, a focused EditControl shows the composing text at the caret
-- (replacing any selection) without changing what the field holds, underlines it, places the candidate
-- window at the IME caret in screen coordinates, reports nothing when unfocused, and turns full-width
-- characters the field would reject into their half-width form, both typed and pasted. An open drop-down's
-- search box takes composing text the same way, and its Backspace removes whole characters.
io.stdout:setvbuf("no")
package.path = "../runtime/lua/?.lua;../runtime/lua/?/init.lua;" .. package.path
ResetViewport = function() end
dofile("HeadlessWrapper.lua")

local fails = 0
local function check(name, cond, detail)
	if cond then print("PASS", name) else fails = fails + 1; print("FAIL", name, detail or "") end
end

local drawn, images, caretRects
DrawString = function(x, y, align, h, font, text)
	drawn[#drawn + 1] = StripEscapes(text)
end
DrawStringWidth = function(h, font, text)
	return #StripEscapes(text)
end
DrawImage = function(handle, x, y, w, h)
	images[#images + 1] = { x = x, y = y, w = w, h = h }
end
SetViewport = function() end
SetIMECaretRect = function(control, x, y, h)
	caretRects[#caretRects + 1] = { control = control, x = x, y = y, h = h }
end

local composition = { "", 0, 0 }
GetIMEComposition = function()
	return composition[1], composition[2], composition[3]
end

local function draw(edit)
	drawn, images, caretRects = {}, {}, {}
	edit:Draw({ x = 0, y = 0, width = 800, height = 600 })
	return table.concat(drawn)
end

local function underline(height)
	for _, img in ipairs(images) do
		if img.h == height then return img end
	end
end

local edit = new("EditControl"):EditControl(nil, { 10, 20, 200, 24 }, "abc")
edit.hasFocus = true
edit.caret, edit.sel = 2, nil
edit.blinkStart = GetTime() - 600

composition = { "かん", 6, 0 }
local shown = draw(edit)
check("composing text is drawn at the caret", shown == "aかんbc", shown)
check("the field's text and caret are unchanged by drawing", edit.buf == "abc" and edit.caret == 2 and edit.sel == nil,
	string.format("buf=%s caret=%s sel=%s", edit.buf, tostring(edit.caret), tostring(edit.sel)))
local thin = underline(1)
check("the whole composing text is underlined", thin and thin.x == 1 and thin.w == 6,
	thin and string.format("x=%s w=%s", thin.x, thin.w) or "no underline")
local rect = caretRects[1]
check("candidate window goes to the IME caret in screen coordinates",
	rect and rect.control == edit and rect.x == 12 + 1 + 6 and rect.y == 22 and rect.h == 20,
	rect and string.format("x=%s y=%s h=%s", rect.x, rect.y, rect.h) or "no rect")

composition = { "かんじへんかん", 9, 12 }
draw(edit)
local thick = underline(2)
check("the clause being converted gets a thicker underline over its own bytes",
	thick and thick.x == 1 + 9 and thick.w == 12, thick and string.format("x=%s w=%s", thick.x, thick.w) or "none")
check("candidate window follows the clause being converted", caretRects[1] and caretRects[1].x == 12 + 1 + 9,
	caretRects[1] and tostring(caretRects[1].x))

edit.caret, edit.sel = 3, 1
composition = { "か", 3, 0 }
shown = draw(edit)
check("composing over a selection shows it replacing the selection", shown == "かc", shown)
check("the selection survives drawing", edit.caret == 3 and edit.sel == 1)

composition = { "", 0, 0 }
edit.caret, edit.sel = 4, nil
shown = draw(edit)
check("no composition draws the plain text and still reports the caret",
	shown == "abc" and caretRects[1] and caretRects[1].x == 12 + 3 and not underline(1), shown)

edit.hasFocus = false
composition = { "か", 3, 0 }
shown = draw(edit)
check("an unfocused field never shows composing text nor claims the IME", shown == "abc" and #caretRects == 0, shown)

local notes = new("EditControl"):EditControl(nil, { 0, 0, 300, 100 }, "ab\ncd", nil, "^%C\t\n", nil, nil, 16)
notes.hasFocus = true
notes.caret, notes.sel = 6, nil
composition = { "か", 3, 0 }
shown = draw(notes)
check("multi-line: composing text lands on the caret's line", shown:find("cdか", 1, true) ~= nil, shown)
check("multi-line: candidate window is one line down", caretRects[1] and caretRects[1].y == 2 + 16,
	caretRects[1] and tostring(caretRects[1].y))

local pass = new("EditControl"):EditControl(nil, { 0, 0, 200, 24 }, "ab")
pass.protected = true
pass.hasFocus = true
pass.caret = 3
composition = { "か", 3, 0 }
shown = draw(pass)
check("protected field masks the composing text too", not shown:find("か", 1, true), shown)

local num = new("EditControl"):EditControl(nil, { 0, 0, 100, 20 }, "", nil, "%D")
num.hasFocus = true
num:OnChar("１")
num:OnChar("２")
check("full-width digits typed into a number field become half-width", num.buf == "12", num.buf)
num:OnChar("あ")
check("characters with no half-width form are still rejected", num.buf == "12", num.buf)

local name = new("EditControl"):EditControl(nil, { 0, 0, 100, 20 }, "")
name.hasFocus = true
name:OnChar("Ａ")
name:OnChar("　")
name:OnChar("漢")
check("fields that accept full-width keep it as typed", name.buf == "Ａ　漢", name.buf)

local clipboard
Paste = function() return clipboard end
local function paste(edit, text)
	clipboard = text
	edit.ctrlDown = true
	edit:OnKeyDown("v")
	edit.ctrlDown = false
end
local pasteName = new("EditControl"):EditControl(nil, { 0, 0, 100, 20 }, "")
pasteName.hasFocus = true
paste(pasteName, "火の耐性")
check("pasted Japanese is kept, not turned into ?", pasteName.buf == "火の耐性", pasteName.buf)
local pasteNum = new("EditControl"):EditControl(nil, { 0, 0, 100, 20 }, "", nil, "%D")
pasteNum.hasFocus = true
paste(pasteNum, "１２あ3")
check("pasted full-width digits become half-width and rejected characters drop out", pasteNum.buf == "123", pasteNum.buf)
main.unicode = false
local pasteAscii = new("EditControl"):EditControl(nil, { 0, 0, 100, 20 }, "", nil, "%c")
pasteAscii.hasFocus = true
paste(pasteAscii, "火a")
main.unicode = true
check("without unicode support pasted bytes still become ? (upstream behaviour)", pasteAscii.buf == "???a", pasteAscii.buf)

local dd = new("DropDownControl"):DropDownControl(nil, { 10, 20, 200, 20 }, { "火", "水" }, function() end)
dd.dropped = true
dd.hasFocus = true
composition = { "かな", 6, 0 }
drawn, images, caretRects = {}, {}, {}
dd:Draw({ x = 0, y = 0, width = 800, height = 600 })
check("an open drop-down shows the composing text in its search box", table.concat(drawn):find("かな", 1, true) ~= nil, table.concat(drawn))
check("an open drop-down claims the IME and places the candidate window after its search text",
	caretRects[1] and caretRects[1].control == dd and caretRects[1].x > 12 and caretRects[1].y == 22,
	caretRects[1] and string.format("x=%s y=%s", caretRects[1].x, caretRects[1].y) or "no rect")
dd.dropped = false
drawn, images, caretRects = {}, {}, {}
dd:Draw({ x = 0, y = 0, width = 800, height = 600 })
check("a closed drop-down neither shows composing text nor claims the IME",
	#caretRects == 0 and not table.concat(drawn):find("かな", 1, true), table.concat(drawn))
dd.dropped, dd.hasFocus = true, false
drawn, images, caretRects = {}, {}, {}
dd:Draw({ x = 0, y = 0, width = 800, height = 600 })
check("an open drop-down that lost focus (Ctrl+F moved it to a search field) neither shows composing text nor claims the IME",
	#caretRects == 0 and not table.concat(drawn):find("かな", 1, true), table.concat(drawn))
dd.hasFocus = true
composition = { "", 0, 0 }
dd.dropped = true
dd:OnChar("火")
dd:OnChar("水")
dd:OnKeyDown("BACK")
check("Backspace in a drop-down search removes one whole Japanese character", dd.searchTerm == "火", dd.searchTerm)
dd:OnChar("a")
dd:OnKeyDown("BACK")
check("Backspace still removes a single ASCII character", dd.searchTerm == "火", dd.searchTerm)

os.exit(fails == 0 and 0 or 1)
