-- NKS Loader V2 / Midnight Iris
-- Standalone presentation. License flow and cache policy are inherited from the supplied loader.
local Players      = game:GetService('Players')
local TweenService = game:GetService('TweenService')
local UIS          = game:GetService('UserInputService')
local HttpService  = game:GetService('HttpService')
local RunService   = game:GetService('RunService')

local ENDPOINT   = 'https://nks-loader.nks.workers.dev'
local CACHE_FILE = 'NKS_key.txt'

local httpRequest = request or http_request or (syn and syn.request)
local hasRequest  = type(httpRequest) == 'function'
local isStudio    = RunService:IsStudio()
local lp          = Players.LocalPlayer

if not hasRequest then
    warn('[NKS] Executor tidak menyediakan fungsi request. Mode preview aktif.')
end

-- parent: gethui() > CoreGui (if writable) > PlayerGui -------------------
local function resolveParent()
    local okHui, hui = pcall(function() return gethui and gethui() end)
    if okHui and typeof(hui) == 'Instance' then return hui end
    local okCG, cg = pcall(function() return game:GetService('CoreGui') end)
    if okCG and cg then
        local probe = Instance.new('Folder')
        local okSet = pcall(function() probe.Parent = cg end)
        probe:Destroy()
        if okSet then return cg end
    end
    return lp:WaitForChild('PlayerGui')
end

local parent = resolveParent()
local old = parent:FindFirstChild('NKSKeyPrompt'); if old then old:Destroy() end

local GuiService = game:GetService('GuiService')
local hex = Color3.fromHex
local C = {
    rail = hex('0D0E17'), panel = hex('11121C'), row = hex('202235'), well = hex('191B2A'),
    rule = hex('31344A'), muted = hex('ACB0CA'), text = hex('F6F5FF'), accent = hex('B6A3FF'),
    highlight = hex('E0D9FF'), plum = hex('1C113D'), iris = hex('8467FF'), ice = hex('85CFFF'),
    bloom = hex('E193EE'), ok = hex('72E4C3'), error = hex('FF9DAF'), white = Color3.new(1,1,1),
}
local function make(class, p, props)
    local obj = Instance.new(class)
    for key, value in pairs(props) do obj[key] = value end
    obj.Parent = p
    return obj
end
local offset = UDim2.fromOffset
local function wide(widthAdjustment, height)
    return UDim2.new(1, widthAdjustment, 0, height)
end
local function round(node, r)
    make('UICorner', node, {CornerRadius = UDim.new(0, r)})
    return node
end
local function border(node, color, fade)
    return make('UIStroke', node, {Color = color, Thickness = 1, Transparency = fade or 0,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border})
end
local function gradient(node, a, b, angle)
    return make('UIGradient', node, {Color = ColorSequence.new(a,b), Rotation = angle})
end
local function rect(p, name, pos, size, color, radius)
    local f = make('Frame', p, {Name = name, Position = pos, Size = size, BorderSizePixel = 0,
        BackgroundTransparency = color and 0 or 1, BackgroundColor3 = color or C.white})
    return radius and round(f, radius) or f
end
local function label(p, name, pos, size, str, fontSize, color, font)
    return make('TextLabel', p, {Name = name, Position = pos, Size = size, BackgroundTransparency = 1,
        Text = str, TextSize = fontSize, TextColor3 = color, Font = font or Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd})
end
local function line(p, x1, y1, x2, y2, color, thickness)
    local dx, dy = x2-x1, y2-y1
    local l = rect(p, 'Line', offset((x1+x2)/2, (y1+y2)/2), offset(math.sqrt(dx*dx + dy*dy), thickness or 1.5), color, 1)
    l.AnchorPoint, l.Rotation = Vector2.new(.5,.5), math.deg(math.atan2(dy,dx))
    return l
end
local function ring(p, x, y, diameter, color, opacity)
    local node = rect(p, 'Ring', offset(x,y), offset(diameter,diameter), nil, diameter)
    node.AnchorPoint = Vector2.new(.5,.5)
    border(node, color, opacity)
    return node
end

local gui = make('ScreenGui', parent, {Name = 'NKSKeyPrompt', ResetOnSpawn = false, DisplayOrder = 100,
    ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets, ZIndexBehavior = Enum.ZIndexBehavior.Sibling})
local tweens, connections = {}, {}
local function listen(signal, fn)
    table.insert(connections, signal:Connect(fn))
end
local function animate(obj, duration, goals)
    if tweens[obj] then tweens[obj]:Cancel() end
    if GuiService.ReducedMotionEnabled then
        for k, v in pairs(goals) do obj[k] = v end
        return
    end
    local t = TweenService:Create(obj, TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), goals)
    tweens[obj] = t
    t.Completed:Once(function()
        if tweens[obj] == t then tweens[obj] = nil end
        t:Destroy()
    end)
    t:Play()
end
gui.Destroying:Connect(function()
    for _, conn in connections do conn:Disconnect() end
    for _, t in table.clone(tweens) do t:Cancel() end
end)
local function button(p, name, pos, size, title, style)
    local quiet, primary = style == 'icon' or style == 'close', style == 'primary'
    local tint = style == 'close' and C.error or C.accent
    local base = primary and C.accent or quiet and tint or C.row
    local node = round(make('TextButton', p, {Name = name, Position = pos, Size = size, BorderSizePixel = 0,
        Text = title, Font = Enum.Font.GothamBold, TextSize = primary and 14 or 13, AutoButtonColor = false,
        BackgroundColor3 = base, BackgroundTransparency = quiet and 1 or 0, TextColor3 = primary and C.plum or C.text}), 9)
    local outline = border(node, tint, 1)
    if primary then gradient(node, C.white, hex('D9DAFF'), 25) end
    local hover, pressed, selected = false, false, false
    local function paint()
        local hot = hover or selected
        local strength = pressed and .17 or hot and .09 or 0
        animate(node, .11, {BackgroundColor3 = quiet and base or base:Lerp(C.highlight, strength),
            BackgroundTransparency = quiet and 1 - strength or 0})
        animate(outline, .11, {Transparency = selected and .14 or quiet and 1 or pressed and .56 or hover and .78 or 1})
    end
    node.MouseEnter:Connect(function() hover = true; paint() end)
    node.MouseLeave:Connect(function() hover, pressed = false, false; paint() end)
    node.SelectionGained:Connect(function() selected = true; paint() end)
    node.SelectionLost:Connect(function() selected, pressed = false, false; paint() end)
    node.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            pressed = true; paint()
        end
    end)
    node.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.Touch then hover = false end
        if pressed then pressed = false; paint() end
    end)
    return node
end

local root = rect(gui, 'SafeArea', offset(0,0), UDim2.fromScale(1,1))
local panel = rect(root, 'Loader', offset(0,0), offset(456,390), C.panel, 14)
panel.ClipsDescendants = true
border(panel, C.rule)
local header = rect(panel, 'TitleBar', offset(0,0), wide(0,52), C.rail, 14)
rect(header, 'HeaderBase', UDim2.new(0,0,1,-14), wide(0,14), C.rail)
rect(header, 'Divider', UDim2.new(0,0,1,-1), wide(0,1), C.rule)
local logo = rect(header, 'Monogram', offset(16,12), offset(28,28), C.white, 8)
gradient(logo, C.bloom, C.iris, 50)
label(logo, 'Mark', offset(0,0), UDim2.fromScale(1,1), 'N', 18, C.text, Enum.Font.GothamBlack).TextXAlignment = Enum.TextXAlignment.Center
label(header, 'Wordmark', offset(54,0), offset(48,52), 'NKS', 17, C.text, Enum.Font.GothamBlack)
label(header, 'Context', offset(100,0), wide(-198,52), '/   Loader', 13, C.muted)
local minimize = button(header, 'Minimize', UDim2.new(1,-96,0,4), offset(44,44), '', 'icon')
local close = button(header, 'Close', UDim2.new(1,-50,0,4), offset(44,44), '', 'close')
line(minimize,15,22,29,22,C.muted)
local plus = line(minimize,22,15,22,29,C.muted)
plus.Visible = false
line(close,16,16,28,28,C.muted)
line(close,28,16,16,28,C.muted)
local dragArea = rect(header, 'DragArea', offset(0,0), wide(-98,52))
dragArea.Active, dragArea.ZIndex = true, 3

local body = make('ScrollingFrame', panel, {Name = 'Content', BackgroundTransparency = 1, BorderSizePixel = 0,
    Position = offset(0,52), Size = UDim2.new(1,0,1,-52), CanvasSize = offset(0,0), ScrollBarThickness = 3,
    ScrollBarImageColor3 = C.rule, ScrollingDirection = Enum.ScrollingDirection.Y, ClipsDescendants = true})
local form = rect(body, 'Form', offset(16,0), wide(-32,338))
local hero = rect(form, 'Intro', offset(0,16), wide(0,86), C.white, 11)
hero.ClipsDescendants = true
gradient(hero, hex('23203F'), hex('5737AF'), 9)
border(hero, hex('645198'), .32)
local orbit = rect(hero, 'Orbit', UDim2.new(1,-62,0.5,0), offset(0,0))
for i=1,3 do ring(orbit,0,0,54+i*22,C.highlight,.64+i*.08) end
local sphere = rect(orbit, 'Planet', offset(-27,-27), offset(54,54), C.white, 27)
local glow = gradient(sphere, C.bloom, C.iris, 55)
glow.Color = ColorSequence.new({ColorSequenceKeypoint.new(0,hex('FFE5FF')),ColorSequenceKeypoint.new(.34,C.bloom),
    ColorSequenceKeypoint.new(.62,C.iris),ColorSequenceKeypoint.new(1,hex('281451'))})
border(sphere,C.highlight,.55)
local satellite = rect(orbit,'Satellite',offset(0,0),offset(0,0))
rect(satellite,'Moon',offset(21,-32),offset(7,7),C.ice,4)
rect(satellite,'Star',offset(-40,12),offset(4,4),C.text,2)
local heading = label(hero,'Title',offset(16,15),wide(-116,30),'Verify access',22,C.text,Enum.Font.GothamBold)
local hint = label(hero,'Subtitle',offset(16,46),wide(-108,24),'Enter your NKS license key.',13,C.highlight)
local well = rect(form, 'KeyField', offset(0,116), wide(0,48), C.well, 9)
local fieldStroke = border(well,C.rule)
ring(well,17,22,10,C.accent)
line(well,21,25,30,34,C.accent,2)
line(well,26,30,29,27,C.accent,2)
local input = make('TextBox',well,{Name='LicenseKey',Position=offset(42,0),Size=UDim2.new(1,-92,1,0),
    BackgroundTransparency=1,Text='',PlaceholderText='NKS-••••-••••-••••',PlaceholderColor3=C.muted,
    TextColor3=C.text,TextSize=14,Font=Enum.Font.Gotham,TextXAlignment=Enum.TextXAlignment.Left,ClearTextOnFocus=false})
local eye = button(well,'RevealKey',UDim2.new(1,-46,0,2),offset(44,44),'','icon')
local points = {{12,22},{16,18},{22,16},{28,18},{32,22},{28,26},{22,28},{16,26},{12,22}}
for i=1,#points-1 do line(eye,points[i][1],points[i][2],points[i+1][1],points[i+1][2],C.muted) end
ring(eye,22,22,5,C.muted)
local slash = line(eye,14,14,30,30,C.muted,2)
local hidden = true
local mask = label(well,'MaskedKey',input.Position,input.Size,'',14,C.text)
mask.ZIndex = 2
local function masking()
    local count = utf8.len(input.Text) or #input.Text
    mask.Visible = hidden and count > 0
    mask.Text = string.rep('•', math.min(count, 64))
    input.TextTransparency = mask.Visible and 1 or 0
    slash.Visible = hidden
end
input:GetPropertyChangedSignal('Text'):Connect(masking)
eye.Activated:Connect(function() hidden = not hidden; masking() end)
input.Focused:Connect(function() animate(fieldStroke,.12,{Color=C.accent,Transparency=.3}) end)
input.FocusLost:Connect(function() animate(fieldStroke,.12,{Color=C.rule,Transparency=0}) end)
masking()

local VERIFY_LABEL = 'Verify license'
local verify = button(form,'Verify',offset(0,176),wide(0,46),VERIFY_LABEL,'primary')
local arrow = rect(verify,'Arrow',UDim2.new(1,-32,.5,-8),offset(16,16))
line(arrow,1,8,14,8,C.plum,2)
line(arrow,9,3,14,8,C.plum,2)
line(arrow,9,13,14,8,C.plum,2)
local paste = button(form,'Paste',offset(0,232),UDim2.new(.5,-5,0,44),'Paste key','secondary')
local support = button(form,'Support',UDim2.new(.5,5,0,232),UDim2.new(.5,-5,0,44),'Get support','secondary')
local status = rect(form,'Status',offset(0,288),wide(0,58))
local dot = rect(status,'Dot',offset(1,6),offset(7,7),C.accent,4)
local state = label(status,'State',offset(16,0),wide(-16,18),'',13,C.text,Enum.Font.GothamBold)
local detail = label(status,'Detail',offset(16,20),wide(-16,32),'',12,C.muted)
detail.TextWrapped, detail.TextYAlignment = true, Enum.TextYAlignment.Top
local track = rect(status,'Progress',UDim2.new(0,0,1,-3),wide(0,3),C.rule,2)
local fill = rect(track,'Fill',offset(0,0),UDim2.fromScale(0,1),C.accent,2)
local COLORS = {idle=C.muted,pending=C.accent,ok=C.ok,error=C.error}
local function setStatus(title,bodyText,kind)
    local ink = COLORS[kind] or C.muted
    state.Text, detail.Text, state.TextColor3 = title, bodyText or '', ink
    dot.BackgroundColor3, fill.BackgroundColor3 = kind == 'idle' and C.accent or ink, ink
    arrow.Visible = kind ~= 'pending' and kind ~= 'ok'
end
local function setProgress(frac)
    animate(fill,.22,{Size=UDim2.fromScale(math.clamp(frac,0,1),1)})
end
setStatus('Ready', type(writefile)=='function' and 'Verified keys are saved on this device.' or 'Enter a key to begin verification.', 'idle')
local minimized = false
local dragged, activeInput, startPointer, startPanel
local bounds = Vector2.zero
local function place(pos)
    panel.Position = offset(math.clamp(pos.X,0,bounds.X), math.clamp(pos.Y,0,bounds.Y))
end
local function layout()
    local screen = root.AbsoluteSize
    if screen.X < 1 or screen.Y < 1 then return end
    local height = screen.Y
    local keyboard = UIS.OnScreenKeyboardVisible and UIS.OnScreenKeyboardSize.Y > 0
    if keyboard then
        local inset = GuiService:GetGuiInset()
        height = math.clamp(UIS.OnScreenKeyboardPosition.Y - inset.Y - root.AbsolutePosition.Y, 1, height)
    end
    local compact = height < 394
    local width = math.clamp(screen.X - 24, 1, minimized and 278 or 456)
    local narrow = width < 362
    local gap = narrow and 12 or 16
    local formHeight = compact and 248 or 362
    local panelHeight = minimized and 52 or math.clamp(height - 16, 52, 52 + formHeight)
    panel.Size = offset(width,panelHeight)
    header.HeaderBase.Visible = not minimized
    header.Divider.Visible = not minimized
    body.Visible, plus.Visible = not minimized, minimized
    form.Position, form.Size = offset(gap,0), wide(-gap*2,formHeight)
    hero.Visible = not compact
    orbit.Position = UDim2.new(1,narrow and -43 or -62,.5,0)
    heading.TextSize, hint.TextSize = narrow and 18 or 22, narrow and 12 or 13
    heading.Size, hint.Size = wide(narrow and -86 or -116,30), wide(narrow and -86 or -108,24)
    hint.Text = narrow and 'Enter your license key.' or 'Enter your NKS license key.'
    well.Position = offset(0,compact and 10 or 116)
    verify.Position = offset(0,compact and 66 or 176)
    paste.Position = offset(0,compact and 120 or 232)
    support.Position = UDim2.new(.5,5,0,compact and 120 or 232)
    status.Position = offset(0,compact and 174 or 288)
    body.CanvasSize = offset(0,formHeight)
    body.CanvasPosition = Vector2.zero
    bounds = Vector2.new(math.max(0,screen.X-width), math.max(0,height-panelHeight))
    local center = Vector2.new(math.floor(bounds.X/2), math.floor(bounds.Y/2))
    place((keyboard or not dragged) and center or dragged)
end
minimize.Activated:Connect(function()
    minimized = not minimized
    if minimized and input:IsFocused() then input:ReleaseFocus() end
    layout()
end)
close.Activated:Connect(function() gui:Destroy() end)
dragArea.InputBegan:Connect(function(i)
    if activeInput then return end
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        activeInput, startPointer = i, Vector2.new(i.Position.X,i.Position.Y)
        startPanel = Vector2.new(panel.Position.X.Offset,panel.Position.Y.Offset)
    end
end)
listen(UIS.InputChanged,function(i)
    if not activeInput then return end
    if i == activeInput or (activeInput.UserInputType == Enum.UserInputType.MouseButton1 and i.UserInputType == Enum.UserInputType.MouseMovement) then
        place(startPanel + Vector2.new(i.Position.X,i.Position.Y) - startPointer)
        dragged = Vector2.new(panel.Position.X.Offset,panel.Position.Y.Offset)
    end
end)
listen(UIS.InputEnded,function(i) if i == activeInput then activeInput = nil end end)
listen(UIS.WindowFocusReleased,function() activeInput = nil end)
for _, property in {'OnScreenKeyboardVisible','OnScreenKeyboardPosition','OnScreenKeyboardSize'} do
    listen(UIS:GetPropertyChangedSignal(property),layout)
end
root:GetPropertyChangedSignal('AbsoluteSize'):Connect(layout)
layout()
satellite.Rotation, glow.Offset = -58, Vector2.new(-.24,0)
animate(satellite,.72,{Rotation=8})
animate(glow,.58,{Offset=Vector2.zero})

-- key-system flow --------------------------------------------------------
local busy=false
local function submit()
 if busy then return end

 local key=input.Text:match('^%s*(.-)%s*$')
 if key=='' then
  setStatus('License required','Enter your license key first.','error')
  input:CaptureFocus()
  return
 end

 busy=true
 verify.Text='Verifying…'
 setStatus('Verifying','Contacting license server…','pending')
 setProgress(.12)

 -- Studio / unsupported executor: keep the UI demonstrable, no fake auth.
 if not hasRequest then
  task.wait(.7)
  if not gui.Parent then return end
  setProgress(1)
  setStatus('Preview only', isStudio and 'Studio has no request(); run this in your executor.'
   or 'Executor tidak menyediakan request().', 'error')
  busy=false
  verify.Text=VERIFY_LABEL
  return
 end

 local ok,response=pcall(httpRequest,{
  Url=ENDPOINT,
  Method='GET',
  Headers={
   Authorization='Bearer '..key,
   ['X-NKS-Username']=HttpService:UrlEncode(lp.Name),
   ['X-NKS-Display-Name']=HttpService:UrlEncode(lp.DisplayName),
   ['X-NKS-User-Id']=tostring(lp.UserId),
  },
 })

 if not gui.Parent then return end

 local function fail(msg)
  setStatus('Verification failed',msg,'error')
  setProgress(0)
  busy=false
  verify.Text=VERIFY_LABEL
 end

 if not ok or type(response)~='table' then
  fail('Gagal menghubungi server.')
  return
 end
 if response.StatusCode~=200 or type(response.Body)~='string' then
  fail('Key ditolak atau server error: '..tostring(response.StatusCode))
  return
 end

 local chunk,err=loadstring(response.Body)
 if not chunk then
  warn('[NKS] '..tostring(err))
  fail('Script gagal dimuat.')
  return
 end

 setProgress(1)
 setStatus('Verified','License accepted. Loading script…','ok')
 verify.Text='Loading…'

 if type(writefile)=='function' then
  pcall(writefile,CACHE_FILE,key)
 end

 key=nil
 input.Text=''
 task.delay(.25,function()
  if gui.Parent then gui:Destroy() end
  chunk()
 end)
end

verify.Activated:Connect(submit)
input.FocusLost:Connect(function(enter) if enter then submit() end end)
local getClipboard = getclipboard or get_clipboard
paste.Activated:Connect(function()
 input:CaptureFocus()
 if type(getClipboard)=='function' then
  local okClip,txt=pcall(getClipboard)
  if okClip and type(txt)=='string' and txt:match('%S') then
   input.Text=txt:match('^%s*(.-)%s*$')
   masking()
   setStatus('Key pasted','Press "Verify license" to continue.','idle')
   return
  end
 end
 setStatus('Paste requested','Use your device paste command to enter a key.','idle')
end)
support.Activated:Connect(function()
 setStatus('Support','Support URL is not configured in this build.','idle')
end)

-- saved key: auto-fill + auto-verify (legacy behaviour)
if type(readfile)=='function' then
 local ok,savedKey=pcall(readfile,CACHE_FILE)
 if ok and type(savedKey)=='string' and savedKey:match('%S') then
  input.Text=savedKey
  masking()
  task.defer(submit)
 end
end
