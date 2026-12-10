local pluginPath = __ml_plugin_path
local ffi = require 'ffi'
local bit = require 'bit'

ffi.cdef [[
typedef unsigned short ImWchar;
typedef unsigned short ImWchar16;
typedef unsigned int ImU32;
typedef unsigned int ImGuiID;
typedef struct ImVec2 { float x, y; } ImVec2;
typedef struct ImVec4 { float x, y, z, w; } ImVec4;
typedef struct ImFont ImFont;
typedef struct MLDrawList MLDrawList;
typedef struct MLFontConfig {
	bool FontDataOwnedByAtlas;
	int FontNo;
	int OversampleH;
	int OversampleV;
	bool PixelSnapH;
	ImVec2 GlyphExtraSpacing;
	ImVec2 GlyphOffset;
	const ImWchar* GlyphRanges;
	float GlyphMinAdvanceX;
	float GlyphMaxAdvanceX;
	bool MergeMode;
	unsigned int FontBuilderFlags;
	float RasterizerMultiply;
	float SizePixels;
	ImWchar EllipsisChar;
	char Name[40];
	void* DstFont;
} MLFontConfig;
int mlig_IsInFrame(void);
void* mlig_GetStylePtr(void);
int mlig_StyleFieldCount(void);
const char* mlig_StyleFieldName(int i);
int mlig_StyleFieldOffset(int i);
int mlig_StyleFieldKind(int i);
int mlig_StyleColorsOffset(void);
int mlig_ColCount(void);
int mlig_EnumCount(void);
const char* mlig_EnumGroup(int i);
const char* mlig_EnumName(int i);
int mlig_EnumValue(int i);
const char* mlig_GetVersion(void);
void mlig_StyleColorsDark(void);
void mlig_StyleColorsLight(void);
void mlig_StyleColorsClassic(void);
void mlig_StyleScaleAllSizes(float scale);
const char* mlig_GetStyleColorName(int idx);
void mlig_GetDisplaySize(float* out);
float mlig_GetDeltaTime(void);
float mlig_GetFramerate(void);
void mlig_IO_MousePos(float* out);
void mlig_IO_MouseDelta(float* out);
float mlig_IO_MouseWheel(void);
int mlig_IO_MouseDown(int b);
int mlig_IO_WantCaptureMouse(void);
int mlig_IO_WantCaptureKeyboard(void);
int mlig_IO_WantTextInput(void);
int mlig_IO_KeyCtrl(void);
int mlig_IO_KeyShift(void);
int mlig_IO_KeyAlt(void);
ImFont* mlig_IO_GetFontDefault(void);
void mlig_IO_SetFontDefault(ImFont* font);
void mlig_FontConfigDefaults(MLFontConfig* cfg);
const ImWchar* mlig_GetGlyphRanges(int kind);
ImFont* mlig_AddFontFromFileTTF(const char* path, float size, const MLFontConfig* cfgIn, const ImWchar* ranges);
ImFont* mlig_AddFontFromMemoryCompressedBase85TTF(const char* data, float size, const MLFontConfig* cfgIn, const ImWchar* ranges);
ImFont* mlig_AddFontFromMemoryCompressedTTF(const void* data, int dataSize, float size, const MLFontConfig* cfgIn, const ImWchar* ranges);
ImFont* mlig_AddFontFromMemoryTTF(const void* data, int dataSize, float size, const MLFontConfig* cfgIn, const ImWchar* ranges);
ImFont* mlig_AddFontDefault(const MLFontConfig* cfgIn);
float mlig_FontLegacySize(ImFont* font);
int mlig_Begin(const char* name, bool* open, int flags);
void mlig_End(void);
int mlig_BeginChild(const char* id, float w, float h, int childFlags, int windowFlags);
int mlig_BeginChildID(unsigned int id, float w, float h, int childFlags, int windowFlags);
void mlig_EndChild(void);
void mlig_SetNextWindowPos(float x, float y, int cond, float px, float py);
void mlig_SetNextWindowSize(float w, float h, int cond);
void mlig_SetNextWindowSizeConstraints(float minx, float miny, float maxx, float maxy);
void mlig_SetNextWindowContentSize(float w, float h);
void mlig_SetNextWindowCollapsed(int collapsed, int cond);
void mlig_SetNextWindowFocus(void);
void mlig_SetNextWindowBgAlpha(float a);
void mlig_SetWindowPos(float x, float y, int cond);
void mlig_SetWindowPosStr(const char* name, float x, float y, int cond);
void mlig_SetWindowSize(float w, float h, int cond);
void mlig_SetWindowSizeStr(const char* name, float w, float h, int cond);
void mlig_SetWindowCollapsed(int collapsed, int cond);
void mlig_SetWindowFocus(void);
void mlig_SetWindowFocusStr(const char* name);
void mlig_SetWindowFontScale(float s);
void mlig_GetWindowPos(float* out);
void mlig_GetWindowSize(float* out);
float mlig_GetWindowWidth(void);
float mlig_GetWindowHeight(void);
int mlig_IsWindowFocused(int flags);
int mlig_IsWindowHovered(int flags);
int mlig_IsWindowAppearing(void);
int mlig_IsWindowCollapsed(void);
void mlig_GetContentRegionAvail(float* out);
void mlig_GetContentRegionMax(float* out);
void mlig_GetWindowContentRegionMin(float* out);
void mlig_GetWindowContentRegionMax(float* out);
float mlig_GetScrollX(void);
float mlig_GetScrollY(void);
void mlig_SetScrollX(float v);
void mlig_SetScrollY(float v);
float mlig_GetScrollMaxX(void);
float mlig_GetScrollMaxY(void);
void mlig_SetScrollHereX(float r);
void mlig_SetScrollHereY(float r);
void mlig_SetScrollFromPosX(float x, float r);
void mlig_SetScrollFromPosY(float y, float r);
void mlig_Separator(void);
void mlig_SameLine(float offset, float spacing);
void mlig_NewLine(void);
void mlig_Spacing(void);
void mlig_Dummy(float w, float h);
void mlig_Indent(float w);
void mlig_Unindent(float w);
void mlig_BeginGroup(void);
void mlig_EndGroup(void);
void mlig_GetCursorPos(float* out);
float mlig_GetCursorPosX(void);
float mlig_GetCursorPosY(void);
void mlig_SetCursorPos(float x, float y);
void mlig_SetCursorPosX(float x);
void mlig_SetCursorPosY(float y);
void mlig_GetCursorStartPos(float* out);
void mlig_GetCursorScreenPos(float* out);
void mlig_SetCursorScreenPos(float x, float y);
void mlig_AlignTextToFramePadding(void);
float mlig_GetTextLineHeight(void);
float mlig_GetTextLineHeightWithSpacing(void);
float mlig_GetFrameHeight(void);
float mlig_GetFrameHeightWithSpacing(void);
void mlig_PushItemWidth(float w);
void mlig_PopItemWidth(void);
void mlig_SetNextItemWidth(float w);
float mlig_CalcItemWidth(void);
void mlig_PushTextWrapPos(float x);
void mlig_PopTextWrapPos(void);
float mlig_GetTreeNodeToLabelSpacing(void);
void mlig_Columns(int count, const char* id, int border);
void mlig_NextColumn(void);
int mlig_GetColumnIndex(void);
float mlig_GetColumnWidth(int i);
void mlig_SetColumnWidth(int i, float w);
float mlig_GetColumnOffset(int i);
void mlig_SetColumnOffset(int i, float o);
int mlig_GetColumnsCount(void);
void mlig_PushIDStr(const char* id);
void mlig_PushIDInt(int id);
void mlig_PushIDPtr(const void* id);
void mlig_PopID(void);
unsigned int mlig_GetIDStr(const char* id);
void mlig_Text(const char* t);
void mlig_TextColored(float r, float g, float b, float a, const char* t);
void mlig_TextDisabled(const char* t);
void mlig_TextWrapped(const char* t);
void mlig_LabelText(const char* label, const char* t);
void mlig_BulletText(const char* t);
void mlig_Bullet(void);
void mlig_SeparatorText(const char* t);
int mlig_Button(const char* label, float w, float h);
int mlig_SmallButton(const char* label);
int mlig_InvisibleButton(const char* id, float w, float h, int flags);
int mlig_ArrowButton(const char* id, int dir);
int mlig_Checkbox(const char* label, bool* v);
int mlig_CheckboxFlags(const char* label, int* flags, int value);
int mlig_RadioButtonBool(const char* label, int active);
int mlig_RadioButtonIntPtr(const char* label, int* v, int button);
void mlig_ProgressBar(float fraction, float w, float h, const char* overlay);
int mlig_Selectable(const char* label, int selected, int flags, float w, float h);
int mlig_SelectableBoolPtr(const char* label, bool* selected, int flags, float w, float h);
int mlig_BeginCombo(const char* label, const char* preview, int flags);
void mlig_EndCombo(void);
int mlig_Combo(const char* label, int* current, const char* const* items, int count, int maxHeight);
int mlig_ComboStr(const char* label, int* current, const char* items, int maxHeight);
int mlig_ListBox(const char* label, int* current, const char* const* items, int count, int height);
int mlig_BeginListBox(const char* label, float w, float h);
void mlig_EndListBox(void);
int mlig_SliderFloatN(const char* label, float* v, int n, float mn, float mx, const char* fmt, int flags);
int mlig_SliderIntN(const char* label, int* v, int n, int mn, int mx, const char* fmt, int flags);
int mlig_SliderAngle(const char* label, float* v, float mn, float mx, const char* fmt, int flags);
int mlig_VSliderFloat(const char* label, float w, float h, float* v, float mn, float mx, const char* fmt, int flags);
int mlig_VSliderInt(const char* label, float w, float h, int* v, int mn, int mx, const char* fmt, int flags);
int mlig_DragFloatN(const char* label, float* v, int n, float speed, float mn, float mx, const char* fmt, int flags);
int mlig_DragIntN(const char* label, int* v, int n, float speed, int mn, int mx, const char* fmt, int flags);
int mlig_InputText(const char* label, char* buf, int size, int flags);
int mlig_InputTextMultiline(const char* label, char* buf, int size, float w, float h, int flags);
int mlig_InputTextWithHint(const char* label, const char* hint, char* buf, int size, int flags);
int mlig_InputInt(const char* label, int* v, int step, int stepFast, int flags);
int mlig_InputIntN(const char* label, int* v, int n, int flags);
int mlig_InputFloat(const char* label, float* v, float step, float stepFast, const char* fmt, int flags);
int mlig_InputFloatN(const char* label, float* v, int n, const char* fmt, int flags);
int mlig_InputDouble(const char* label, double* v, double step, double stepFast, const char* fmt, int flags);
int mlig_ColorEdit3(const char* label, float* col, int flags);
int mlig_ColorEdit4(const char* label, float* col, int flags);
int mlig_ColorPicker3(const char* label, float* col, int flags);
int mlig_ColorPicker4(const char* label, float* col, int flags, const float* ref);
int mlig_ColorButton(const char* id, float r, float g, float b, float a, int flags, float w, float h);
int mlig_TreeNode(const char* label);
int mlig_TreeNodeEx(const char* label, int flags);
void mlig_TreePush(const char* id);
void mlig_TreePop(void);
int mlig_CollapsingHeader(const char* label, int flags);
int mlig_CollapsingHeaderBoolPtr(const char* label, bool* visible, int flags);
void mlig_SetNextItemOpen(int open, int cond);
int mlig_BeginMenuBar(void);
void mlig_EndMenuBar(void);
int mlig_BeginMainMenuBar(void);
void mlig_EndMainMenuBar(void);
int mlig_BeginMenu(const char* label, int enabled);
void mlig_EndMenu(void);
int mlig_MenuItem(const char* label, const char* shortcut, int selected, int enabled);
int mlig_MenuItemBoolPtr(const char* label, const char* shortcut, bool* selected, int enabled);
void mlig_BeginTooltip(void);
void mlig_EndTooltip(void);
void mlig_SetTooltip(const char* t);
void mlig_OpenPopup(const char* id, int flags);
int mlig_BeginPopup(const char* id, int flags);
int mlig_BeginPopupModal(const char* name, bool* open, int flags);
void mlig_EndPopup(void);
void mlig_CloseCurrentPopup(void);
int mlig_IsPopupOpen(const char* id, int flags);
int mlig_BeginPopupContextItem(const char* id, int flags);
int mlig_BeginPopupContextWindow(const char* id, int flags);
int mlig_BeginPopupContextVoid(const char* id, int flags);
void mlig_OpenPopupOnItemClick(const char* id, int flags);
int mlig_BeginTabBar(const char* id, int flags);
void mlig_EndTabBar(void);
int mlig_BeginTabItem(const char* label, bool* open, int flags);
void mlig_EndTabItem(void);
void mlig_SetTabItemClosed(const char* label);
int mlig_BeginTable(const char* id, int columns, int flags, float w, float h, float innerWidth);
void mlig_EndTable(void);
void mlig_TableNextRow(int flags, float minHeight);
int mlig_TableNextColumn(void);
int mlig_TableSetColumnIndex(int i);
void mlig_TableSetupColumn(const char* label, int flags, float width, unsigned int id);
void mlig_TableHeadersRow(void);
void mlig_PushStyleColorU32(int idx, unsigned int col);
void mlig_PushStyleColorVec4(int idx, float r, float g, float b, float a);
void mlig_PopStyleColor(int count);
void mlig_PushStyleVarFloat(int idx, float v);
void mlig_PushStyleVarVec2(int idx, float x, float y);
void mlig_PopStyleVar(int count);
void mlig_GetStyleColorVec4(int idx, float* out);
unsigned int mlig_GetColorU32Col(int idx, float alpha);
unsigned int mlig_GetColorU32Vec4(float r, float g, float b, float a);
unsigned int mlig_GetColorU32U32(unsigned int col, float alpha);
unsigned int mlig_ColorConvertFloat4ToU32(float r, float g, float b, float a);
void mlig_ColorConvertU32ToFloat4(unsigned int col, float* out);
void mlig_ColorConvertRGBtoHSV(float r, float g, float b, float* out);
void mlig_ColorConvertHSVtoRGB(float h, float s, float v, float* out);
void mlig_PushFont(ImFont* font);
void mlig_PushFontSize(ImFont* font, float size);
void mlig_PopFont(void);
ImFont* mlig_GetFont(void);
float mlig_GetFontSize(void);
void mlig_CalcTextSize(const char* text, int hideAfterHash, float wrap, float* out);
int mlig_IsItemHovered(int flags);
int mlig_IsItemActive(void);
int mlig_IsItemFocused(void);
int mlig_IsItemClicked(int b);
int mlig_IsItemVisible(void);
int mlig_IsItemEdited(void);
int mlig_IsItemActivated(void);
int mlig_IsItemDeactivated(void);
int mlig_IsItemDeactivatedAfterEdit(void);
int mlig_IsAnyItemHovered(void);
int mlig_IsAnyItemActive(void);
int mlig_IsAnyItemFocused(void);
void mlig_GetItemRectMin(float* out);
void mlig_GetItemRectMax(float* out);
void mlig_GetItemRectSize(float* out);
void mlig_SetItemDefaultFocus(void);
void mlig_SetKeyboardFocusHere(int offset);
void mlig_SetItemAllowOverlap(void);
int mlig_IsMouseDown(int b);
int mlig_IsMouseClicked(int b, int repeat);
int mlig_IsMouseReleased(int b);
int mlig_IsMouseDoubleClicked(int b);
int mlig_IsMouseDragging(int b, float threshold);
int mlig_IsMouseHoveringRect(float x1, float y1, float x2, float y2, int clip);
int mlig_IsAnyMouseDown(void);
void mlig_GetMousePos(float* out);
void mlig_GetMouseDragDelta(int b, float threshold, float* out);
void mlig_ResetMouseDragDelta(int b);
int mlig_IsKeyDown(int key);
int mlig_IsKeyPressed(int key, int repeat);
int mlig_IsKeyReleased(int key);
double mlig_GetTime(void);
int mlig_GetFrameCount(void);
void mlig_PushClipRect(float x1, float y1, float x2, float y2, int intersect);
void mlig_PopClipRect(void);
void mlig_SetClipboardText(const char* t);
const char* mlig_GetClipboardText(void);
void mlig_SetMouseCursor(int c);
int mlig_IsRectVisible(float w, float h);
MLDrawList* mlig_GetWindowDrawList(void);
MLDrawList* mlig_GetForegroundDrawList(void);
MLDrawList* mlig_GetBackgroundDrawList(void);
void mlig_DL_AddLine(MLDrawList* dl, float x1, float y1, float x2, float y2, unsigned int col, float th);
void mlig_DL_AddRect(MLDrawList* dl, float x1, float y1, float x2, float y2, unsigned int col, float rounding, int flags, float th);
void mlig_DL_AddRectFilled(MLDrawList* dl, float x1, float y1, float x2, float y2, unsigned int col, float rounding, int flags);
void mlig_DL_AddRectFilledMultiColor(MLDrawList* dl, float x1, float y1, float x2, float y2, unsigned int a, unsigned int b, unsigned int c, unsigned int d);
void mlig_DL_AddCircle(MLDrawList* dl, float x, float y, float r, unsigned int col, int seg, float th);
void mlig_DL_AddCircleFilled(MLDrawList* dl, float x, float y, float r, unsigned int col, int seg);
void mlig_DL_AddTriangle(MLDrawList* dl, float x1, float y1, float x2, float y2, float x3, float y3, unsigned int col, float th);
void mlig_DL_AddTriangleFilled(MLDrawList* dl, float x1, float y1, float x2, float y2, float x3, float y3, unsigned int col);
void mlig_DL_AddQuadFilled(MLDrawList* dl, float x1, float y1, float x2, float y2, float x3, float y3, float x4, float y4, unsigned int col);
void mlig_DL_AddText(MLDrawList* dl, float x, float y, unsigned int col, const char* text);
void mlig_DL_AddTextFont(MLDrawList* dl, ImFont* font, float size, float x, float y, unsigned int col, const char* text, float wrap);
void mlig_DL_PushClipRect(MLDrawList* dl, float x1, float y1, float x2, float y2, int intersect);
void mlig_DL_PopClipRect(MLDrawList* dl);
]]

local lib = ffi.load(pluginPath)
local imgui = {}

local ImVec2, ImVec4
ImVec2 = ffi.metatype('ImVec2', {
	__add = function(a, b) return ImVec2(a.x + b.x, a.y + b.y) end,
	__sub = function(a, b) return ImVec2(a.x - b.x, a.y - b.y) end,
	__mul = function(a, b)
		if type(a) == 'number' then return ImVec2(a * b.x, a * b.y) end
		if type(b) == 'number' then return ImVec2(a.x * b, a.y * b) end
		return ImVec2(a.x * b.x, a.y * b.y)
	end,
	__div = function(a, b)
		if type(b) == 'number' then return ImVec2(a.x / b, a.y / b) end
		return ImVec2(a.x / b.x, a.y / b.y)
	end,
	__unm = function(a) return ImVec2(-a.x, -a.y) end,
	__eq = function(a, b) return type(b) == 'cdata' and a.x == b.x and a.y == b.y end,
	__tostring = function(a) return string.format('ImVec2(%g, %g)', a.x, a.y) end,
})
ImVec4 = ffi.metatype('ImVec4', {
	__add = function(a, b) return ImVec4(a.x + b.x, a.y + b.y, a.z + b.z, a.w + b.w) end,
	__sub = function(a, b) return ImVec4(a.x - b.x, a.y - b.y, a.z - b.z, a.w - b.w) end,
	__mul = function(a, b)
		if type(a) == 'number' then return ImVec4(a * b.x, a * b.y, a * b.z, a * b.w) end
		if type(b) == 'number' then return ImVec4(a.x * b, a.y * b, a.z * b, a.w * b) end
		return ImVec4(a.x * b.x, a.y * b.y, a.z * b.z, a.w * b.w)
	end,
	__eq = function(a, b) return type(b) == 'cdata' and a.x == b.x and a.y == b.y and a.z == b.z and a.w == b.w end,
	__tostring = function(a) return string.format('ImVec4(%g, %g, %g, %g)', a.x, a.y, a.z, a.w) end,
})
imgui.ImVec2 = ImVec2
imgui.ImVec4 = ImVec4

local FLT_MAX = 3.402823466e+38
local FLT_MIN = 1.175494351e-38
local tmp2 = ffi.new('float[2]')
local tmp4 = ffi.new('float[4]')

local function xy(v, dx, dy)
	if v == nil then return dx or 0, dy or 0 end
	if type(v) == 'table' then return v.x or v[1] or 0, v.y or v[2] or 0 end
	return v.x, v.y
end

local function xyzw(v)
	if type(v) == 'table' then return v.x or v[1] or 0, v.y or v[2] or 0, v.z or v[3] or 0, v.w or v[4] or 1 end
	return v.x, v.y, v.z, v.w
end

local function vec2out(fn, ...)
	local n = select('#', ...)
	if n == 0 then fn(tmp2) else
		local args = { ... }
		args[n + 1] = tmp2
		fn(unpack(args, 1, n + 1))
	end
	return ImVec2(tmp2[0], tmp2[1])
end

local function fmt(s, ...)
	if select('#', ...) > 0 then return string.format(tostring(s), ...) end
	if s == nil then return '' end
	return tostring(s)
end

local function ptr(p)
	if type(p) == 'cdata' then return p end
	return nil
end

local function b(r) return r ~= 0 end

local function sflags(f)
	if type(f) ~= 'number' or f % 1 ~= 0 then return 0 end
	return bit.band(f, bit.bnot(0x7000000F))
end

local function int(v, d)
	if type(v) == 'boolean' then return v and 1 or 0 end
	return v or d or 0
end

local enumPrefixes = { Col = 'ImGuiCol_', DrawFlags = 'ImDrawFlags_', FontAtlasFlags = 'ImFontAtlasFlags_' }
local libConstants = {}
local enums = {}
for i = 0, lib.mlig_EnumCount() - 1 do
	local group = ffi.string(lib.mlig_EnumGroup(i))
	local name = ffi.string(lib.mlig_EnumName(i))
	local value = lib.mlig_EnumValue(i)
	enums[group] = enums[group] or {}
	enums[group][name] = value
	libConstants[(enumPrefixes[group] or ('ImGui' .. group .. '_')) .. name] = value
end
imgui.lib = setmetatable(libConstants, { __index = function(t, k)
	local ok, f = pcall(function() return lib[k] end)
	if ok then return f end
	return nil
end })
local function enumTable(group)
	return setmetatable(enums[group] or {}, { __index = function() return 0 end })
end
for group in pairs(enums) do imgui[group] = enumTable(group) end
for _, group in ipairs({ 'Col', 'WindowFlags', 'Cond', 'StyleVar', 'ChildFlags', 'TreeNodeFlags', 'SelectableFlags', 'ComboFlags',
	'TabBarFlags', 'TabItemFlags', 'InputTextFlags', 'HoveredFlags', 'FocusedFlags', 'ColorEditFlags', 'SliderFlags', 'MouseButton',
	'Dir', 'TableFlags', 'TableColumnFlags', 'TableRowFlags', 'PopupFlags', 'Key', 'MouseCursor', 'DrawFlags', 'ConfigFlags',
	'BackendFlags', 'DragDropFlags', 'DataType', 'ButtonFlags', 'FontAtlasFlags' }) do
	if not rawget(imgui, group) then imgui[group] = enumTable(group) end
end
imgui.DrawCornerFlags = imgui.DrawFlags
imgui.NavInput = enumTable('NavInput')
imgui.DrawListFlags = enumTable('DrawListFlags')
imgui.TableBgTarget = enumTable('TableBgTarget')

local styleFields = {}
for i = 0, lib.mlig_StyleFieldCount() - 1 do
	styleFields[ffi.string(lib.mlig_StyleFieldName(i))] = { lib.mlig_StyleFieldOffset(i), lib.mlig_StyleFieldKind(i) }
end
local colorsOffset = lib.mlig_StyleColorsOffset()
local colCount = lib.mlig_ColCount()

local function stylePtr() return ffi.cast('char*', lib.mlig_GetStylePtr()) end

local StyleMeta = {}
StyleMeta.__index = function(t, k)
	if k == 'Colors' then return ffi.cast('ImVec4*', stylePtr() + colorsOffset) end
	local f = styleFields[k]
	if not f then
		if k == 'ScaleAllSizes' then return function(_, s) lib.mlig_StyleScaleAllSizes(s) end end
		return nil
	end
	local p = stylePtr() + f[1]
	if f[2] == 0 then return ffi.cast('float*', p)[0] end
	if f[2] == 1 then return ffi.cast('ImVec2*', p)[0] end
	if f[2] == 2 then return ffi.cast('int*', p)[0] end
	return ffi.cast('bool*', p)[0]
end
StyleMeta.__newindex = function(t, k, v)
	local f = styleFields[k]
	if not f then return end
	local p = stylePtr() + f[1]
	if f[2] == 0 then ffi.cast('float*', p)[0] = tonumber(v) or ffi.cast('float*', p)[0]
	elseif f[2] == 1 then
		local x, y = xy(v)
		local d = ffi.cast('ImVec2*', p)
		d[0].x = x
		d[0].y = y
	elseif f[2] == 2 then ffi.cast('int*', p)[0] = int(type(v) == 'string' and tonumber(v) or v)
	else ffi.cast('bool*', p)[0] = v and true or false end
end
local styleProxy = setmetatable({}, StyleMeta)
function imgui.GetStyle() return styleProxy end
function imgui.StyleColorsDark() lib.mlig_StyleColorsDark() end
function imgui.StyleColorsLight() lib.mlig_StyleColorsLight() end
function imgui.StyleColorsClassic() lib.mlig_StyleColorsClassic() end
function imgui.GetStyleColorName(idx) return ffi.string(lib.mlig_GetStyleColorName(idx)) end

function imgui.ImFontConfig()
	local cfg = ffi.new('MLFontConfig')
	lib.mlig_FontConfigDefaults(cfg)
	return cfg
end

local glyphKinds = { Default = 0, Cyrillic = 1, Greek = 2, Korean = 3, Japanese = 4, ChineseFull = 5, ChineseSimplifiedCommon = 6, Thai = 7, Vietnamese = 8 }
local Fonts = {}
for name, kind in pairs(glyphKinds) do
	Fonts['GetGlyphRanges' .. name] = function() return lib.mlig_GetGlyphRanges(kind) end
end
-- ===== Fonts: one scheme for every script =====================================
-- The loader keeps a single default font for all scripts: the first one anybody
-- loaded, be it an icon font without letters. So each script has its own here:
--   * text is always drawn with a font that has letters (BASE_FONTS to begin with);
--   * an icon font loaded on its own gets letters from the base font;
--   * icons loaded with MergeMode go into this script's font, not a stranger's;
--   * a font file that is missing is replaced by the base font.
local BASE_FONTS, BASE_SIZE = { 'trebucbd.ttf', 'tahoma.ttf', 'arial.ttf', 'segoeui.ttf' }, 14
local baseFont, defaultFont, lastFont
imgui.KeepBaseFont = false -- true: fonts a script loads never become its default one

local function readFont(path)
	local f = io.open(path, 'rb')
	if not f then f = io.open((os.getenv('WINDIR') or 'C:\\Windows') .. '\\Fonts\\' .. (path:match('[^\\/]+$') or path), 'rb') end
	if not f then return nil end
	local data = f:read('*a')
	f:close()
	return data
end

-- true/false: the font has / has not the letter "a"; nil: no such file.
local function parseLetters(d)
	local function u16(o) local a, c = d:byte(o + 1, o + 2) return a * 256 + c end
	local function u32(o) return u16(o) * 65536 + u16(o + 2) end
	local o = d:sub(1, 4) == 'ttcf' and u32(12) or 0
	local cmap
	for i = 0, u16(o + 4) - 1 do
		local r = o + 12 + 16 * i
		if d:sub(r + 1, r + 4) == 'cmap' then cmap = u32(r + 8) end
	end
	local known = false
	for i = 0, u16(cmap + 2) - 1 do
		local s = cmap + u32(cmap + 8 + 8 * i)
		local format = u16(s)
		if format == 4 then
			known = true
			local n = u16(s + 6)
			for j = 0, n - 2, 2 do
				if u16(s + 16 + n + j) <= 0x61 and u16(s + 14 + j) >= 0x61 then return true end
			end
		elseif format == 12 then
			known = true
			for j = 0, u32(s + 12) - 1 do
				if u32(s + 16 + 12 * j) <= 0x61 and u32(s + 20 + 12 * j) >= 0x61 then return true end
			end
		end
	end
	return not known
end
local lettersCache = {}
local function hasLetters(path)
	if lettersCache[path] == nil then
		local data = readFont(path)
		if not data then return nil end
		local ok, res = pcall(parseLetters, data)
		lettersCache[path] = not ok or res
	end
	return lettersCache[path]
end

local function loadBase(size)
	for _, path in ipairs(BASE_FONTS) do
		if hasLetters(path) ~= nil then
			local f = lib.mlig_AddFontFromFileTTF(path, size, nil, nil)
			lib.mlig_IO_SetFontDefault(nil)
			if f ~= nil then return f end
		end
	end
	return nil
end
local function ensureBase()
	if baseFont == nil and lib.mlig_IsInFrame() ~= 0 then
		baseFont = loadBase(BASE_SIZE) or false
		lastFont = lastFont or baseFont or nil
	end
end

-- load(cfg) calls the loader; letters == false means the font has no letters.
local function addFont(load, size, cfg, letters)
	if lib.mlig_IsInFrame() == 0 then return nil end
	ensureBase()
	cfg = ptr(cfg)
	local own = cfg
	if cfg ~= nil and not cfg.MergeMode and letters == false or cfg == nil and letters == false then
		local text = loadBase(size)
		if text then
			own = cfg or imgui.ImFontConfig()
			local merge, dst = own.MergeMode, own.DstFont
			own.MergeMode, own.DstFont = true, text
			load(own)
			own.MergeMode, own.DstFont = merge, dst
			lastFont = text
			return text
		end
	end
	local f
	if cfg ~= nil and cfg.MergeMode then
		local dst = cfg.DstFont
		if dst == nil and lastFont then cfg.DstFont = lastFont end
		f = load(cfg)
		cfg.DstFont = dst
	else
		f = load(cfg)
		if f ~= nil then
			lastFont = f
			if letters and not defaultFont and not imgui.KeepBaseFont then defaultFont = f end
		end
	end
	lib.mlig_IO_SetFontDefault(nil)
	if f == nil then return nil end
	return f
end

function Fonts:AddFontFromFileTTF(path, size, cfg, ranges)
	path, size = tostring(path), size or BASE_SIZE
	local letters = hasLetters(path)
	if letters == nil and not (ptr(cfg) ~= nil and cfg.MergeMode) then
		print('mimgui: font file not found, the base font is used instead: ' .. path)
		ensureBase()
		return baseFont and loadBase(size) or nil
	end
	return addFont(function(c) return lib.mlig_AddFontFromFileTTF(path, size, c, ptr(ranges)) end, size, cfg, letters)
end
function Fonts:AddFontFromMemoryCompressedBase85TTF(data, size, cfg, ranges)
	return addFont(function(c) return lib.mlig_AddFontFromMemoryCompressedBase85TTF(data, size or 13, c, ptr(ranges)) end, size or 13, cfg)
end
function Fonts:AddFontFromMemoryCompressedTTF(data, dataSize, size, cfg, ranges)
	return addFont(function(c) return lib.mlig_AddFontFromMemoryCompressedTTF(data, dataSize or #data, size or 13, c, ptr(ranges)) end, size or 13, cfg)
end
function Fonts:AddFontFromMemoryTTF(data, dataSize, size, cfg, ranges)
	return addFont(function(c) return lib.mlig_AddFontFromMemoryTTF(data, dataSize or #data, size or 13, c, ptr(ranges)) end, size or 13, cfg)
end
function Fonts:AddFontDefault(cfg)
	return addFont(function(c) return lib.mlig_AddFontDefault(c) end, 13, cfg, true)
end
function Fonts:Build() return true end
function Fonts:Clear() end
function Fonts:ClearFonts() end
function Fonts:ClearTexData() end
function Fonts:ClearInputData() end
local fontsProxy = setmetatable({}, { __index = Fonts })

local mouseDownProxy = setmetatable({}, { __index = function(t, i) return b(lib.mlig_IO_MouseDown(i)) end })
local ioStore = {}
local IOGetters = {
	DisplaySize = function() return vec2out(lib.mlig_GetDisplaySize) end,
	DeltaTime = function() return lib.mlig_GetDeltaTime() end,
	Framerate = function() return lib.mlig_GetFramerate() end,
	MousePos = function() return vec2out(lib.mlig_IO_MousePos) end,
	MouseDelta = function() return vec2out(lib.mlig_IO_MouseDelta) end,
	MouseWheel = function() return lib.mlig_IO_MouseWheel() end,
	MouseDown = function() return mouseDownProxy end,
	WantCaptureMouse = function() return b(lib.mlig_IO_WantCaptureMouse()) end,
	WantCaptureKeyboard = function() return b(lib.mlig_IO_WantCaptureKeyboard()) end,
	WantTextInput = function() return b(lib.mlig_IO_WantTextInput()) end,
	KeyCtrl = function() return b(lib.mlig_IO_KeyCtrl()) end,
	KeyShift = function() return b(lib.mlig_IO_KeyShift()) end,
	KeyAlt = function() return b(lib.mlig_IO_KeyAlt()) end,
	Fonts = function() return fontsProxy end,
	FontDefault = function() return defaultFont or baseFont or nil end,
}
local ioProxy = setmetatable({}, {
	__index = function(t, k)
		local g = IOGetters[k]
		if g then return g() end
		return ioStore[k]
	end,
	__newindex = function(t, k, v)
		if k == 'FontDefault' then defaultFont = ptr(v) return end
		ioStore[k] = v
	end,
})
function imgui.GetIO() return ioProxy end

local DrawList = {}
function DrawList:AddLine(p1, p2, col, th)
	local x1, y1 = xy(p1)
	local x2, y2 = xy(p2)
	lib.mlig_DL_AddLine(self, x1, y1, x2, y2, col, th or 1)
end
function DrawList:AddRect(a, c, col, rounding, flags, th)
	local x1, y1 = xy(a)
	local x2, y2 = xy(c)
	lib.mlig_DL_AddRect(self, x1, y1, x2, y2, col, rounding or 0, flags or 0, th or 1)
end
function DrawList:AddRectFilled(a, c, col, rounding, flags)
	local x1, y1 = xy(a)
	local x2, y2 = xy(c)
	lib.mlig_DL_AddRectFilled(self, x1, y1, x2, y2, col, rounding or 0, flags or 0)
end
function DrawList:AddRectFilledMultiColor(a, c, c1, c2, c3, c4)
	local x1, y1 = xy(a)
	local x2, y2 = xy(c)
	lib.mlig_DL_AddRectFilledMultiColor(self, x1, y1, x2, y2, c1, c2, c3, c4)
end
function DrawList:AddCircle(center, r, col, seg, th)
	local x, y = xy(center)
	lib.mlig_DL_AddCircle(self, x, y, r, col, seg or 0, th or 1)
end
function DrawList:AddCircleFilled(center, r, col, seg)
	local x, y = xy(center)
	lib.mlig_DL_AddCircleFilled(self, x, y, r, col, seg or 0)
end
function DrawList:AddTriangle(p1, p2, p3, col, th)
	local x1, y1 = xy(p1)
	local x2, y2 = xy(p2)
	local x3, y3 = xy(p3)
	lib.mlig_DL_AddTriangle(self, x1, y1, x2, y2, x3, y3, col, th or 1)
end
function DrawList:AddTriangleFilled(p1, p2, p3, col)
	local x1, y1 = xy(p1)
	local x2, y2 = xy(p2)
	local x3, y3 = xy(p3)
	lib.mlig_DL_AddTriangleFilled(self, x1, y1, x2, y2, x3, y3, col)
end
function DrawList:AddQuadFilled(p1, p2, p3, p4, col)
	local x1, y1 = xy(p1)
	local x2, y2 = xy(p2)
	local x3, y3 = xy(p3)
	local x4, y4 = xy(p4)
	lib.mlig_DL_AddQuadFilled(self, x1, y1, x2, y2, x3, y3, x4, y4, col)
end
function DrawList:AddText(pos, col, text)
	local x, y = xy(pos)
	lib.mlig_DL_AddText(self, x, y, col, tostring(text))
end
function DrawList:AddTextFontPtr(font, size, pos, col, text, textEnd, wrap)
	local x, y = xy(pos)
	lib.mlig_DL_AddTextFont(self, ptr(font), size or 0, x, y, col, tostring(text), wrap or 0)
end
function DrawList:PushClipRect(a, c, intersect)
	local x1, y1 = xy(a)
	local x2, y2 = xy(c)
	lib.mlig_DL_PushClipRect(self, x1, y1, x2, y2, intersect and 1 or 0)
end
function DrawList:PopClipRect() lib.mlig_DL_PopClipRect(self) end
ffi.metatype('MLDrawList', { __index = DrawList })
local function dl(p) if p == nil then return nil end return p end
function imgui.GetWindowDrawList() return dl(lib.mlig_GetWindowDrawList()) end
function imgui.GetForegroundDrawList() return dl(lib.mlig_GetForegroundDrawList()) end
function imgui.GetBackgroundDrawList() return dl(lib.mlig_GetBackgroundDrawList()) end
imgui.GetOverlayDrawList = imgui.GetForegroundDrawList

local beginStack = {}

function imgui.Begin(name, open, flags)
	beginStack[#beginStack + 1] = 'w'
	return b(lib.mlig_Begin(tostring(name), ptr(open), flags or 0))
end
function imgui.End()
	local top = table.remove(beginStack)
	if top == 'p' then lib.mlig_EndPopup() else lib.mlig_End() end
end
function imgui.BeginChild(id, size, border, flags)
	local w, h = xy(size)
	local childFlags = int(border)
	if type(id) == 'number' then return b(lib.mlig_BeginChildID(id, w, h, childFlags, flags or 0)) end
	return b(lib.mlig_BeginChild(tostring(id), w, h, childFlags, flags or 0))
end
imgui.BeginChildStr = imgui.BeginChild
imgui.BeginChildID = imgui.BeginChild
function imgui.EndChild() lib.mlig_EndChild() end

function imgui.SetNextWindowPos(pos, cond, pivot)
	local x, y = xy(pos)
	local px, py = xy(pivot)
	lib.mlig_SetNextWindowPos(x, y, cond or 0, px, py)
end
function imgui.SetNextWindowSize(size, cond)
	local w, h = xy(size)
	lib.mlig_SetNextWindowSize(w, h, cond or 0)
end
function imgui.SetNextWindowSizeConstraints(mn, mx)
	local x1, y1 = xy(mn)
	local x2, y2 = xy(mx, FLT_MAX, FLT_MAX)
	lib.mlig_SetNextWindowSizeConstraints(x1, y1, x2, y2)
end
function imgui.SetNextWindowContentSize(size) local w, h = xy(size) lib.mlig_SetNextWindowContentSize(w, h) end
function imgui.SetNextWindowCollapsed(c, cond) lib.mlig_SetNextWindowCollapsed(c and 1 or 0, cond or 0) end
function imgui.SetNextWindowFocus() lib.mlig_SetNextWindowFocus() end
function imgui.SetNextWindowBgAlpha(a) lib.mlig_SetNextWindowBgAlpha(a) end
function imgui.SetWindowPos(a, c, d)
	if type(a) == 'string' then local x, y = xy(c) lib.mlig_SetWindowPosStr(a, x, y, d or 0) return end
	local x, y = xy(a)
	lib.mlig_SetWindowPos(x, y, c or 0)
end
imgui.SetWindowPosVec2 = imgui.SetWindowPos
imgui.SetWindowPosStr = imgui.SetWindowPos
function imgui.SetWindowSize(a, c, d)
	if type(a) == 'string' then local w, h = xy(c) lib.mlig_SetWindowSizeStr(a, w, h, d or 0) return end
	local w, h = xy(a)
	lib.mlig_SetWindowSize(w, h, c or 0)
end
imgui.SetWindowSizeVec2 = imgui.SetWindowSize
imgui.SetWindowSizeStr = imgui.SetWindowSize
function imgui.SetWindowCollapsed(c, cond) lib.mlig_SetWindowCollapsed(c and 1 or 0, cond or 0) end
imgui.SetWindowCollapsedBool = imgui.SetWindowCollapsed
function imgui.SetWindowFocus(name)
	if name then lib.mlig_SetWindowFocusStr(name) else lib.mlig_SetWindowFocus() end
end
imgui.SetWindowFocusNil = imgui.SetWindowFocus
imgui.SetWindowFocusStr = imgui.SetWindowFocus
function imgui.SetWindowFontScale(s) lib.mlig_SetWindowFontScale(s) end
function imgui.GetWindowPos() return vec2out(lib.mlig_GetWindowPos) end
function imgui.GetWindowSize() return vec2out(lib.mlig_GetWindowSize) end
function imgui.GetWindowWidth() return lib.mlig_GetWindowWidth() end
function imgui.GetWindowHeight() return lib.mlig_GetWindowHeight() end
function imgui.IsWindowFocused(flags) return b(lib.mlig_IsWindowFocused(flags or 0)) end
function imgui.IsWindowHovered(flags) return b(lib.mlig_IsWindowHovered(flags or 0)) end
function imgui.IsWindowAppearing() return b(lib.mlig_IsWindowAppearing()) end
function imgui.IsWindowCollapsed() return b(lib.mlig_IsWindowCollapsed()) end
function imgui.GetContentRegionAvail() return vec2out(lib.mlig_GetContentRegionAvail) end
function imgui.GetContentRegionAvailWidth() return imgui.GetContentRegionAvail().x end
function imgui.GetContentRegionMax() return vec2out(lib.mlig_GetContentRegionMax) end
function imgui.GetWindowContentRegionMin() return vec2out(lib.mlig_GetWindowContentRegionMin) end
function imgui.GetWindowContentRegionMax() return vec2out(lib.mlig_GetWindowContentRegionMax) end
function imgui.GetWindowContentRegionWidth()
	return imgui.GetWindowContentRegionMax().x - imgui.GetWindowContentRegionMin().x
end
function imgui.GetScrollX() return lib.mlig_GetScrollX() end
function imgui.GetScrollY() return lib.mlig_GetScrollY() end
function imgui.SetScrollX(v) lib.mlig_SetScrollX(v) end
function imgui.SetScrollY(v) lib.mlig_SetScrollY(v) end
imgui.SetScrollXFloat = imgui.SetScrollX
imgui.SetScrollYFloat = imgui.SetScrollY
function imgui.GetScrollMaxX() return lib.mlig_GetScrollMaxX() end
function imgui.GetScrollMaxY() return lib.mlig_GetScrollMaxY() end
function imgui.SetScrollHereX(r) lib.mlig_SetScrollHereX(r or 0.5) end
function imgui.SetScrollHereY(r) lib.mlig_SetScrollHereY(r or 0.5) end
imgui.SetScrollHere = imgui.SetScrollHereY
function imgui.SetScrollFromPosX(x, r) lib.mlig_SetScrollFromPosX(x, r or 0.5) end
function imgui.SetScrollFromPosY(y, r) lib.mlig_SetScrollFromPosY(y, r or 0.5) end

function imgui.Separator() lib.mlig_Separator() end
function imgui.SameLine(offset, spacing) lib.mlig_SameLine(offset or 0, spacing or -1) end
function imgui.NewLine() lib.mlig_NewLine() end
function imgui.Spacing() lib.mlig_Spacing() end
function imgui.Dummy(size) local w, h = xy(size) lib.mlig_Dummy(w, h) end
function imgui.Indent(w) lib.mlig_Indent(w or 0) end
function imgui.Unindent(w) lib.mlig_Unindent(w or 0) end
function imgui.BeginGroup() lib.mlig_BeginGroup() end
function imgui.EndGroup() lib.mlig_EndGroup() end
function imgui.GetCursorPos() return vec2out(lib.mlig_GetCursorPos) end
function imgui.GetCursorPosX() return lib.mlig_GetCursorPosX() end
function imgui.GetCursorPosY() return lib.mlig_GetCursorPosY() end
function imgui.SetCursorPos(pos) local x, y = xy(pos) lib.mlig_SetCursorPos(x, y) end
function imgui.SetCursorPosX(x) lib.mlig_SetCursorPosX(x) end
function imgui.SetCursorPosY(y) lib.mlig_SetCursorPosY(y) end
function imgui.GetCursorStartPos() return vec2out(lib.mlig_GetCursorStartPos) end
function imgui.GetCursorScreenPos() return vec2out(lib.mlig_GetCursorScreenPos) end
function imgui.SetCursorScreenPos(pos) local x, y = xy(pos) lib.mlig_SetCursorScreenPos(x, y) end
function imgui.AlignTextToFramePadding() lib.mlig_AlignTextToFramePadding() end
function imgui.GetTextLineHeight() return lib.mlig_GetTextLineHeight() end
function imgui.GetTextLineHeightWithSpacing() return lib.mlig_GetTextLineHeightWithSpacing() end
function imgui.GetFrameHeight() return lib.mlig_GetFrameHeight() end
function imgui.GetFrameHeightWithSpacing() return lib.mlig_GetFrameHeightWithSpacing() end
function imgui.PushItemWidth(w) lib.mlig_PushItemWidth(w) end
function imgui.PopItemWidth() lib.mlig_PopItemWidth() end
function imgui.SetNextItemWidth(w) lib.mlig_SetNextItemWidth(w) end
function imgui.CalcItemWidth() return lib.mlig_CalcItemWidth() end
function imgui.PushTextWrapPos(x) lib.mlig_PushTextWrapPos(x or 0) end
function imgui.PopTextWrapPos() lib.mlig_PopTextWrapPos() end
function imgui.GetTreeNodeToLabelSpacing() return lib.mlig_GetTreeNodeToLabelSpacing() end

function imgui.Columns(count, id, border)
	if border == nil then border = true end
	lib.mlig_Columns(count or 1, id, border and 1 or 0)
end
function imgui.NextColumn() lib.mlig_NextColumn() end
function imgui.GetColumnIndex() return lib.mlig_GetColumnIndex() end
function imgui.GetColumnWidth(i) return lib.mlig_GetColumnWidth(i or -1) end
function imgui.SetColumnWidth(i, w) lib.mlig_SetColumnWidth(i, w) end
function imgui.GetColumnOffset(i) return lib.mlig_GetColumnOffset(i or -1) end
function imgui.SetColumnOffset(i, o) lib.mlig_SetColumnOffset(i, o) end
function imgui.GetColumnsCount() return lib.mlig_GetColumnsCount() end

function imgui.PushID(id)
	local t = type(id)
	if t == 'number' then lib.mlig_PushIDInt(id)
	elseif t == 'cdata' then lib.mlig_PushIDPtr(id)
	else lib.mlig_PushIDStr(tostring(id)) end
end
imgui.PushIDStr = imgui.PushID
imgui.PushIDInt = imgui.PushID
imgui.PushIDPtr = imgui.PushID
function imgui.PopID() lib.mlig_PopID() end
function imgui.GetID(id) return lib.mlig_GetIDStr(tostring(id)) end
imgui.GetIDStr = imgui.GetID

function imgui.Text(s, ...) lib.mlig_Text(fmt(s, ...)) end
function imgui.TextUnformatted(s) lib.mlig_Text(tostring(s)) end
function imgui.TextColored(col, s, ...)
	local r, g, bb, a = xyzw(col)
	lib.mlig_TextColored(r, g, bb, a, fmt(s, ...))
end
function imgui.TextDisabled(s, ...) lib.mlig_TextDisabled(fmt(s, ...)) end
function imgui.TextWrapped(s, ...) lib.mlig_TextWrapped(fmt(s, ...)) end
function imgui.LabelText(label, s, ...) lib.mlig_LabelText(tostring(label), fmt(s, ...)) end
function imgui.BulletText(s, ...) lib.mlig_BulletText(fmt(s, ...)) end
function imgui.Bullet() lib.mlig_Bullet() end
function imgui.SeparatorText(s) lib.mlig_SeparatorText(tostring(s)) end

function imgui.Button(label, size)
	local w, h = xy(size)
	return b(lib.mlig_Button(tostring(label), w, h))
end
function imgui.SmallButton(label) return b(lib.mlig_SmallButton(tostring(label))) end
function imgui.InvisibleButton(id, size, flags)
	local w, h = xy(size)
	return b(lib.mlig_InvisibleButton(tostring(id), w, h, flags or 0))
end
function imgui.ArrowButton(id, dir) return b(lib.mlig_ArrowButton(tostring(id), dir or 0)) end
function imgui.Checkbox(label, v) return b(lib.mlig_Checkbox(tostring(label), ptr(v))) end
function imgui.CheckboxFlags(label, flags, value) return b(lib.mlig_CheckboxFlags(tostring(label), ptr(flags), value)) end
function imgui.RadioButtonBool(label, active) return b(lib.mlig_RadioButtonBool(tostring(label), active and 1 or 0)) end
function imgui.RadioButtonIntPtr(label, v, button) return b(lib.mlig_RadioButtonIntPtr(tostring(label), ptr(v), button or 0)) end
function imgui.RadioButton(label, a, c)
	if type(a) == 'cdata' then return imgui.RadioButtonIntPtr(label, a, c) end
	return imgui.RadioButtonBool(label, a)
end
function imgui.ProgressBar(fraction, size, overlay)
	local w, h = xy(size, -FLT_MIN, 0)
	lib.mlig_ProgressBar(fraction, w, h, overlay)
end
function imgui.SelectableBool(label, selected, flags, size)
	local w, h = xy(size)
	return b(lib.mlig_Selectable(tostring(label), selected and 1 or 0, flags or 0, w, h))
end
function imgui.SelectableBoolPtr(label, selected, flags, size)
	local w, h = xy(size)
	return b(lib.mlig_SelectableBoolPtr(tostring(label), ptr(selected), flags or 0, w, h))
end
function imgui.Selectable(label, selected, flags, size)
	if type(selected) == 'cdata' then return imgui.SelectableBoolPtr(label, selected, flags, size) end
	return imgui.SelectableBool(label, selected, flags, size)
end

local function cstrArray(items, count)
	if type(items) == 'table' then
		count = count or #items
		local arr = ffi.new('const char*[?]', math.max(count, 1))
		local keep = {}
		for i = 1, count do
			keep[i] = tostring(items[i])
			arr[i - 1] = keep[i]
		end
		return arr, count, keep
	end
	return items, count or 0
end

function imgui.BeginCombo(label, preview, flags) return b(lib.mlig_BeginCombo(tostring(label), preview, flags or 0)) end
function imgui.EndCombo() lib.mlig_EndCombo() end
function imgui.ComboStr(label, current, items, height)
	return b(lib.mlig_ComboStr(tostring(label), ptr(current), items, height or -1))
end
function imgui.Combo(label, current, items, count, height)
	if type(items) == 'string' then return imgui.ComboStr(label, current, items, count) end
	local arr, n, keep = cstrArray(items, count)
	local r = b(lib.mlig_Combo(tostring(label), ptr(current), arr, n, height or -1))
	keep = nil
	return r
end
imgui.ComboStr_arr = imgui.Combo
function imgui.ListBox(label, current, items, count, height)
	local arr, n, keep = cstrArray(items, count)
	local r = b(lib.mlig_ListBox(tostring(label), ptr(current), arr, n, height or -1))
	keep = nil
	return r
end
imgui.ListBoxStr_arr = imgui.ListBox
function imgui.BeginListBox(label, size) local w, h = xy(size) return b(lib.mlig_BeginListBox(tostring(label), w, h)) end
imgui.ListBoxHeaderVec2 = imgui.BeginListBox
function imgui.EndListBox() lib.mlig_EndListBox() end
imgui.ListBoxFooter = imgui.EndListBox

local function sliderF(n)
	return function(label, v, mn, mx, format, flags)
		return b(lib.mlig_SliderFloatN(tostring(label), ptr(v), n, mn or 0, mx or 0, format, sflags(flags)))
	end
end
local function sliderI(n)
	return function(label, v, mn, mx, format, flags)
		return b(lib.mlig_SliderIntN(tostring(label), ptr(v), n, mn or 0, mx or 0, format, sflags(flags)))
	end
end
local function dragF(n)
	return function(label, v, speed, mn, mx, format, flags)
		return b(lib.mlig_DragFloatN(tostring(label), ptr(v), n, speed or 1, mn or 0, mx or 0, format, sflags(flags)))
	end
end
local function dragI(n)
	return function(label, v, speed, mn, mx, format, flags)
		return b(lib.mlig_DragIntN(tostring(label), ptr(v), n, speed or 1, mn or 0, mx or 0, format, sflags(flags)))
	end
end
local function inputF(n)
	return function(label, v, format, flags)
		return b(lib.mlig_InputFloatN(tostring(label), ptr(v), n, format, flags or 0))
	end
end
local function inputI(n)
	return function(label, v, flags)
		return b(lib.mlig_InputIntN(tostring(label), ptr(v), n, flags or 0))
	end
end
imgui.SliderFloat = sliderF(1)
imgui.SliderFloat2 = sliderF(2)
imgui.SliderFloat3 = sliderF(3)
imgui.SliderFloat4 = sliderF(4)
imgui.SliderInt = sliderI(1)
imgui.SliderInt2 = sliderI(2)
imgui.SliderInt3 = sliderI(3)
imgui.SliderInt4 = sliderI(4)
imgui.DragFloat = dragF(1)
imgui.DragFloat2 = dragF(2)
imgui.DragFloat3 = dragF(3)
imgui.DragFloat4 = dragF(4)
imgui.DragInt = dragI(1)
imgui.DragInt2 = dragI(2)
imgui.DragInt3 = dragI(3)
imgui.DragInt4 = dragI(4)
imgui.InputFloat2 = inputF(2)
imgui.InputFloat3 = inputF(3)
imgui.InputFloat4 = inputF(4)
imgui.InputInt2 = inputI(2)
imgui.InputInt3 = inputI(3)
imgui.InputInt4 = inputI(4)
function imgui.SliderAngle(label, v, mn, mx, format, flags)
	return b(lib.mlig_SliderAngle(tostring(label), ptr(v), mn or -360, mx or 360, format, sflags(flags)))
end
function imgui.VSliderFloat(label, size, v, mn, mx, format, flags)
	local w, h = xy(size)
	return b(lib.mlig_VSliderFloat(tostring(label), w, h, ptr(v), mn or 0, mx or 0, format, sflags(flags)))
end
function imgui.VSliderInt(label, size, v, mn, mx, format, flags)
	local w, h = xy(size)
	return b(lib.mlig_VSliderInt(tostring(label), w, h, ptr(v), mn or 0, mx or 0, format, sflags(flags)))
end

local function bufSize(buf, size)
	if size and size > 0 then return size end
	return ffi.sizeof(buf)
end
function imgui.InputText(label, buf, size, flags)
	return b(lib.mlig_InputText(tostring(label), buf, bufSize(buf, size), flags or 0))
end
function imgui.InputTextMultiline(label, buf, size, sz, flags)
	local w, h = xy(sz)
	return b(lib.mlig_InputTextMultiline(tostring(label), buf, bufSize(buf, size), w, h, flags or 0))
end
function imgui.InputTextWithHint(label, hint, buf, size, flags)
	return b(lib.mlig_InputTextWithHint(tostring(label), tostring(hint), buf, bufSize(buf, size), flags or 0))
end
function imgui.InputInt(label, v, step, stepFast, flags)
	return b(lib.mlig_InputInt(tostring(label), ptr(v), step or 1, stepFast or 100, flags or 0))
end
function imgui.InputFloat(label, v, step, stepFast, format, flags)
	return b(lib.mlig_InputFloat(tostring(label), ptr(v), step or 0, stepFast or 0, format, flags or 0))
end
function imgui.InputDouble(label, v, step, stepFast, format, flags)
	return b(lib.mlig_InputDouble(tostring(label), ptr(v), step or 0, stepFast or 0, format, flags or 0))
end
function imgui.ColorEdit3(label, col, flags) return b(lib.mlig_ColorEdit3(tostring(label), ptr(col), flags or 0)) end
function imgui.ColorEdit4(label, col, flags) return b(lib.mlig_ColorEdit4(tostring(label), ptr(col), flags or 0)) end
function imgui.ColorPicker3(label, col, flags) return b(lib.mlig_ColorPicker3(tostring(label), ptr(col), flags or 0)) end
function imgui.ColorPicker4(label, col, flags, ref) return b(lib.mlig_ColorPicker4(tostring(label), ptr(col), flags or 0, ptr(ref))) end
function imgui.ColorButton(id, col, flags, size)
	local r, g, bb, a = xyzw(col)
	local w, h = xy(size)
	return b(lib.mlig_ColorButton(tostring(id), r, g, bb, a, flags or 0, w, h))
end

function imgui.TreeNode(label) return b(lib.mlig_TreeNode(tostring(label))) end
imgui.TreeNodeStr = imgui.TreeNode
function imgui.TreeNodeEx(label, flags) return b(lib.mlig_TreeNodeEx(tostring(label), flags or 0)) end
imgui.TreeNodeExStr = imgui.TreeNodeEx
function imgui.TreePush(id) lib.mlig_TreePush(id and tostring(id) or '#TreePush') end
imgui.TreePushStr = imgui.TreePush
function imgui.TreePop() lib.mlig_TreePop() end
function imgui.CollapsingHeader(label, a, c)
	if type(a) == 'cdata' then return b(lib.mlig_CollapsingHeaderBoolPtr(tostring(label), a, c or 0)) end
	return b(lib.mlig_CollapsingHeader(tostring(label), a or 0))
end
imgui.CollapsingHeaderTreeNodeFlags = imgui.CollapsingHeader
imgui.CollapsingHeaderBoolPtr = imgui.CollapsingHeader
function imgui.SetNextItemOpen(open, cond) lib.mlig_SetNextItemOpen(open and 1 or 0, cond or 0) end
imgui.SetNextTreeNodeOpen = imgui.SetNextItemOpen

function imgui.BeginMenuBar() return b(lib.mlig_BeginMenuBar()) end
function imgui.EndMenuBar() lib.mlig_EndMenuBar() end
function imgui.BeginMainMenuBar() return b(lib.mlig_BeginMainMenuBar()) end
function imgui.EndMainMenuBar() lib.mlig_EndMainMenuBar() end
function imgui.BeginMenu(label, enabled)
	if enabled == nil then enabled = true end
	return b(lib.mlig_BeginMenu(tostring(label), enabled and 1 or 0))
end
function imgui.EndMenu() lib.mlig_EndMenu() end
function imgui.MenuItem(label, shortcut, selected, enabled)
	if enabled == nil then enabled = true end
	if type(selected) == 'cdata' then
		return b(lib.mlig_MenuItemBoolPtr(tostring(label), shortcut, selected, enabled and 1 or 0))
	end
	return b(lib.mlig_MenuItem(tostring(label), shortcut, selected and 1 or 0, enabled and 1 or 0))
end
imgui.MenuItemBool = imgui.MenuItem
imgui.MenuItemBoolPtr = imgui.MenuItem

function imgui.BeginTooltip() lib.mlig_BeginTooltip() end
function imgui.EndTooltip() lib.mlig_EndTooltip() end
function imgui.SetTooltip(s, ...) lib.mlig_SetTooltip(fmt(s, ...)) end

function imgui.OpenPopup(id, flags) lib.mlig_OpenPopup(tostring(id), flags or 0) end
imgui.OpenPopupStr = imgui.OpenPopup
local function pushPopup(r)
	if r ~= 0 then beginStack[#beginStack + 1] = 'p' return true end
	return false
end
function imgui.BeginPopup(id, flags) return pushPopup(lib.mlig_BeginPopup(tostring(id), flags or 0)) end
function imgui.BeginPopupModal(name, open, flags) return pushPopup(lib.mlig_BeginPopupModal(tostring(name), ptr(open), flags or 0)) end
function imgui.BeginPopupContextItem(id, flags) return pushPopup(lib.mlig_BeginPopupContextItem(id, flags or 1)) end
function imgui.BeginPopupContextWindow(id, flags) return pushPopup(lib.mlig_BeginPopupContextWindow(id, flags or 1)) end
function imgui.BeginPopupContextVoid(id, flags) return pushPopup(lib.mlig_BeginPopupContextVoid(id, flags or 1)) end
function imgui.EndPopup()
	if beginStack[#beginStack] == 'p' then table.remove(beginStack) end
	lib.mlig_EndPopup()
end
function imgui.CloseCurrentPopup() lib.mlig_CloseCurrentPopup() end
function imgui.IsPopupOpen(id, flags) return b(lib.mlig_IsPopupOpen(tostring(id), flags or 0)) end
imgui.IsPopupOpenStr = imgui.IsPopupOpen
function imgui.OpenPopupOnItemClick(id, flags) lib.mlig_OpenPopupOnItemClick(id, flags or 1) end

function imgui.BeginTabBar(id, flags) return b(lib.mlig_BeginTabBar(tostring(id), flags or 0)) end
function imgui.EndTabBar() lib.mlig_EndTabBar() end
function imgui.BeginTabItem(label, open, flags) return b(lib.mlig_BeginTabItem(tostring(label), ptr(open), flags or 0)) end
function imgui.EndTabItem() lib.mlig_EndTabItem() end
function imgui.SetTabItemClosed(label) lib.mlig_SetTabItemClosed(tostring(label)) end

function imgui.BeginTable(id, columns, flags, size, innerWidth)
	local w, h = xy(size)
	return b(lib.mlig_BeginTable(tostring(id), columns, flags or 0, w, h, innerWidth or 0))
end
function imgui.EndTable() lib.mlig_EndTable() end
function imgui.TableNextRow(flags, minHeight) lib.mlig_TableNextRow(flags or 0, minHeight or 0) end
function imgui.TableNextColumn() return b(lib.mlig_TableNextColumn()) end
function imgui.TableSetColumnIndex(i) return b(lib.mlig_TableSetColumnIndex(i)) end
function imgui.TableSetupColumn(label, flags, width, id) lib.mlig_TableSetupColumn(label, flags or 0, width or 0, id or 0) end
function imgui.TableHeadersRow() lib.mlig_TableHeadersRow() end

local function isVec(v)
	return type(v) == 'table' or (type(v) == 'cdata' and ffi.istype('ImVec4', v))
end
function imgui.PushStyleColor(idx, col)
	if isVec(col) then
		local r, g, bb, a = xyzw(col)
		lib.mlig_PushStyleColorVec4(idx, r, g, bb, a)
	else
		lib.mlig_PushStyleColorU32(idx, col)
	end
end
imgui.PushStyleColorU32 = imgui.PushStyleColor
imgui.PushStyleColorVec4 = imgui.PushStyleColor
function imgui.PopStyleColor(count) lib.mlig_PopStyleColor(count or 1) end
function imgui.PushStyleVar(idx, v)
	if type(v) == 'number' then lib.mlig_PushStyleVarFloat(idx, v)
	else local x, y = xy(v) lib.mlig_PushStyleVarVec2(idx, x, y) end
end
imgui.PushStyleVarFloat = imgui.PushStyleVar
imgui.PushStyleVarVec2 = imgui.PushStyleVar
function imgui.PopStyleVar(count) lib.mlig_PopStyleVar(count or 1) end
function imgui.GetStyleColorVec4(idx)
	lib.mlig_GetStyleColorVec4(idx, tmp4)
	return ImVec4(tmp4[0], tmp4[1], tmp4[2], tmp4[3])
end
function imgui.GetColorU32Vec4(col)
	local r, g, bb, a = xyzw(col)
	return lib.mlig_GetColorU32Vec4(r, g, bb, a)
end
function imgui.GetColorU32U32(col, alpha) return lib.mlig_GetColorU32U32(col, alpha or 1) end
function imgui.GetColorU32(a, alpha)
	if isVec(a) then return imgui.GetColorU32Vec4(a) end
	if a >= 0 and a < colCount then return lib.mlig_GetColorU32Col(a, alpha or 1) end
	return lib.mlig_GetColorU32U32(a, alpha or 1)
end
imgui.GetColorU32Col = imgui.GetColorU32
function imgui.ColorConvertFloat4ToU32(col)
	local r, g, bb, a = xyzw(col)
	return lib.mlig_ColorConvertFloat4ToU32(r, g, bb, a)
end
function imgui.ColorConvertU32ToFloat4(col)
	lib.mlig_ColorConvertU32ToFloat4(col, tmp4)
	return ImVec4(tmp4[0], tmp4[1], tmp4[2], tmp4[3])
end
function imgui.ColorConvertRGBtoHSV(r, g, bb)
	lib.mlig_ColorConvertRGBtoHSV(r, g, bb, tmp4)
	return tmp4[0], tmp4[1], tmp4[2]
end
function imgui.ColorConvertHSVtoRGB(h, s, v)
	lib.mlig_ColorConvertHSVtoRGB(h, s, v, tmp4)
	return tmp4[0], tmp4[1], tmp4[2]
end

local ImColorMeta = {}
ImColorMeta.__index = ImColorMeta
function ImColorMeta:GetU32() return lib.mlig_ColorConvertFloat4ToU32(self.Value.x, self.Value.y, self.Value.z, self.Value.w) end
function ImColorMeta:GetVec4() return self.Value end
function imgui.ImColor(r, g, bb, a)
	if type(r) == 'cdata' then return setmetatable({ Value = ImVec4(r.x, r.y, r.z, r.w) }, ImColorMeta) end
	r, g, bb, a = r or 0, g or 0, bb or 0, a
	if math.floor(r) == r and math.floor(g) == g and math.floor(bb) == bb and (r > 1 or g > 1 or bb > 1 or (a and a > 1)) then
		return setmetatable({ Value = ImVec4(r / 255, g / 255, bb / 255, (a or 255) / 255) }, ImColorMeta)
	end
	return setmetatable({ Value = ImVec4(r, g, bb, a or 1) }, ImColorMeta)
end

function imgui.PushFont(font) lib.mlig_PushFont(ptr(font)) end
function imgui.PopFont() lib.mlig_PopFont() end
function imgui.GetFont() local f = lib.mlig_GetFont() if f == nil then return nil end return f end
function imgui.GetFontSize() return lib.mlig_GetFontSize() end
function imgui.CalcTextSize(text, textEnd, hide, wrap)
	lib.mlig_CalcTextSize(tostring(text), hide and 1 or 0, wrap or -1, tmp2)
	return ImVec2(tmp2[0], tmp2[1])
end

function imgui.IsItemHovered(flags) return b(lib.mlig_IsItemHovered(flags or 0)) end
function imgui.IsItemActive() return b(lib.mlig_IsItemActive()) end
function imgui.IsItemFocused() return b(lib.mlig_IsItemFocused()) end
function imgui.IsItemClicked(button) return b(lib.mlig_IsItemClicked(button or 0)) end
function imgui.IsItemVisible() return b(lib.mlig_IsItemVisible()) end
function imgui.IsItemEdited() return b(lib.mlig_IsItemEdited()) end
function imgui.IsItemActivated() return b(lib.mlig_IsItemActivated()) end
function imgui.IsItemDeactivated() return b(lib.mlig_IsItemDeactivated()) end
function imgui.IsItemDeactivatedAfterEdit() return b(lib.mlig_IsItemDeactivatedAfterEdit()) end
function imgui.IsAnyItemHovered() return b(lib.mlig_IsAnyItemHovered()) end
function imgui.IsAnyItemActive() return b(lib.mlig_IsAnyItemActive()) end
function imgui.IsAnyItemFocused() return b(lib.mlig_IsAnyItemFocused()) end
function imgui.GetItemRectMin() return vec2out(lib.mlig_GetItemRectMin) end
function imgui.GetItemRectMax() return vec2out(lib.mlig_GetItemRectMax) end
function imgui.GetItemRectSize() return vec2out(lib.mlig_GetItemRectSize) end
function imgui.SetItemDefaultFocus() lib.mlig_SetItemDefaultFocus() end
function imgui.SetKeyboardFocusHere(offset) lib.mlig_SetKeyboardFocusHere(offset or 0) end
function imgui.SetItemAllowOverlap() lib.mlig_SetItemAllowOverlap() end
imgui.SetNextItemAllowOverlap = imgui.SetItemAllowOverlap

function imgui.IsMouseDown(button) return b(lib.mlig_IsMouseDown(button or 0)) end
function imgui.IsMouseClicked(button, rep) return b(lib.mlig_IsMouseClicked(button or 0, rep and 1 or 0)) end
function imgui.IsMouseReleased(button) return b(lib.mlig_IsMouseReleased(button or 0)) end
function imgui.IsMouseDoubleClicked(button) return b(lib.mlig_IsMouseDoubleClicked(button or 0)) end
function imgui.IsMouseDragging(button, threshold) return b(lib.mlig_IsMouseDragging(button or 0, threshold or -1)) end
function imgui.IsMouseHoveringRect(a, c, clip)
	local x1, y1 = xy(a)
	local x2, y2 = xy(c)
	if clip == nil then clip = true end
	return b(lib.mlig_IsMouseHoveringRect(x1, y1, x2, y2, clip and 1 or 0))
end
function imgui.IsAnyMouseDown() return b(lib.mlig_IsAnyMouseDown()) end
function imgui.GetMousePos() return vec2out(lib.mlig_GetMousePos) end
function imgui.GetMouseDragDelta(button, threshold) return vec2out(lib.mlig_GetMouseDragDelta, button or 0, threshold or -1) end
function imgui.ResetMouseDragDelta(button) lib.mlig_ResetMouseDragDelta(button or 0) end
function imgui.IsKeyDown(key) return b(lib.mlig_IsKeyDown(key)) end
function imgui.IsKeyPressed(key, rep)
	if rep == nil then rep = true end
	return b(lib.mlig_IsKeyPressed(key, rep and 1 or 0))
end
function imgui.IsKeyReleased(key) return b(lib.mlig_IsKeyReleased(key)) end
function imgui.GetTime() return lib.mlig_GetTime() end
function imgui.GetFrameCount() return lib.mlig_GetFrameCount() end
function imgui.PushClipRect(a, c, intersect)
	local x1, y1 = xy(a)
	local x2, y2 = xy(c)
	lib.mlig_PushClipRect(x1, y1, x2, y2, intersect and 1 or 0)
end
function imgui.PopClipRect() lib.mlig_PopClipRect() end
function imgui.SetClipboardText(t) lib.mlig_SetClipboardText(tostring(t)) end
function imgui.GetClipboardText() return ffi.string(lib.mlig_GetClipboardText()) end
function imgui.SetMouseCursor(c) lib.mlig_SetMouseCursor(c) end
function imgui.IsRectVisible(size) local w, h = xy(size) return b(lib.mlig_IsRectVisible(w, h)) end
function imgui.GetVersion() return ffi.string(lib.mlig_GetVersion()) end

local subscriptionsInitialize = {}
local subscriptionsNewFrame = {}
local eventsRegistered = false
local initialized = false
local active = false
local cursorActive = false
local playerLocked = false

local function ShowCursor(show)
	if show then
		showCursor(true)
	elseif cursorActive then
		showCursor(false)
	end
	cursorActive = show
end

local function LockPlayer(lock)
	if lock then
		lockPlayerControl(true)
	elseif playerLocked then
		lockPlayerControl(false)
	end
	playerLocked = lock
end

local function render()
	if not active then return end
	ensureBase()
	lib.mlig_IO_SetFontDefault(nil)
	if not initialized then
		initialized = true
		for _, cb in ipairs(subscriptionsInitialize) do cb() end
	end
	for i = #beginStack, 1, -1 do beginStack[i] = nil end
	for _, sub in ipairs(subscriptionsNewFrame) do
		if sub._render and sub._before then sub:_before() end
	end
	local font = defaultFont or baseFont or nil
	if font then lib.mlig_PushFont(font) end
	local hideCursor = true
	for _, sub in ipairs(subscriptionsNewFrame) do
		if sub._render then
			sub:_draw()
			hideCursor = hideCursor and sub.HideCursor
		end
	end
	if font then lib.mlig_PopFont() end
	if hideCursor and not isCursorActive() then lib.mlig_SetMouseCursor(-1) end
end

local function RegisterEvents()
	__ml_set_render(render)
	addEventHandler('onScriptTerminate', function(scr)
		if scr == script.this then
			ShowCursor(false)
			LockPlayer(false)
		end
	end)
	lua_thread.create(function()
		while true do
			wait(0)
			local activate, hideCursor, lockPlayer = false, true, false
			for _, sub in ipairs(subscriptionsNewFrame) do
				if type(sub.Condition) == 'function' then
					sub._render = sub.Condition() and true or false
				else
					sub._render = sub.Condition and true or false
				end
				if sub._render then
					hideCursor = hideCursor and sub.HideCursor
					lockPlayer = lockPlayer or sub.LockPlayer
				end
				activate = activate or sub._render
			end
			active = activate
			ShowCursor(active and not hideCursor)
			LockPlayer(active and lockPlayer)
		end
	end)
end

local function Unsubscribe(t, sub)
	for i, v in ipairs(t) do
		if v == sub then
			table.remove(t, i)
			return
		end
	end
end

imgui._VERSION = '1.7.0'
imgui.DisableInput = false

function imgui.OnInitialize(cb)
	assert(type(cb) == 'function')
	table.insert(subscriptionsInitialize, cb)
	return { Unsubscribe = function() Unsubscribe(subscriptionsInitialize, cb) end }
end

function imgui.OnFrame(cond, cbBeforeFrame, cbDraw)
	assert(type(cond) == 'function')
	assert(type(cbBeforeFrame) == 'function')
	if cbDraw then assert(type(cbDraw) == 'function') end
	if not eventsRegistered then
		RegisterEvents()
		eventsRegistered = true
	end
	local sub = {
		Condition = cond,
		LockPlayer = false,
		HideCursor = false,
		_before = cbDraw and cbBeforeFrame or nil,
		_draw = cbDraw or cbBeforeFrame,
		_render = false,
	}
	function sub:Unsubscribe() Unsubscribe(subscriptionsNewFrame, self) end
	function sub:IsActive() return self._render end
	table.insert(subscriptionsNewFrame, sub)
	return sub
end

function imgui.SwitchContext() end
function imgui.GetRenderer() return nil end
function imgui.IsInitialized() return initialized end
function imgui.CreateTextureFromFile() return nil end
function imgui.CreateTextureFromFileInMemory() return nil end
function imgui.ReleaseTexture() end
function imgui.CreateFontsTexture() return true end
function imgui.InvalidateFontsTexture() end
function imgui.Image() end
function imgui.ImageButton() return false end

function imgui.StrCopy(dst, src, len)
	if len or tostring(ffi.typeof(dst)):find('*', 1, true) then
		ffi.copy(dst, src, len)
	else
		len = math.min(ffi.sizeof(dst) - 1, #src)
		ffi.copy(dst, src, len)
		dst[len] = 0
	end
end

local new = {}
setmetatable(new, {
	__index = function(self, key)
		local basetype = ffi.typeof(key)
		local mt = {
			__index = function(self, sz)
				return setmetatable({ type = ffi.typeof('$[$]', self.type, sz) }, getmetatable(self))
			end,
			__call = function(self, ...)
				return self.type(...)
			end
		}
		return setmetatable({ type = ffi.typeof('$[1]', basetype), basetype = basetype }, {
			__index = function(self, sz)
				return setmetatable({ type = ffi.typeof('$[$]', self.basetype, sz) }, mt)
			end,
			__call = mt.__call
		})
	end,
	__call = function(self, t, ...)
		return ffi.new(t, ...)
	end
})
imgui.new = new

local warned = {}
setmetatable(imgui, { __index = function(t, k)
	if type(k) ~= 'string' then return nil end
	if not warned[k] then
		warned[k] = true
		print('[mimgui] imgui.' .. k .. ' is not supported')
	end
	return function() return false end
end })

return imgui
