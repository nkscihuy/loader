-- NKS Loader V2 / STUD EDITION
-- Redesigned shell (drag title bar, minimize, password eye, progress status)
-- wired to the real key-system flow from the legacy prompt:
--   GET /  ->  loadstring(body)()  ->  optional NKS_key.txt cache.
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
local function c(h) return Color3.fromHex(h) end
local function make(class,p,props)
 local o=Instance.new(class); for k,v in pairs(props) do o[k]=v end; o.Parent=p; return o
end
local gui=make('ScreenGui',parent,{Name='NKSKeyPrompt',ResetOnSpawn=false,IgnoreGuiInset=true,DisplayOrder=100})
local panel=make('Frame',gui,{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromOffset(766,584),BackgroundColor3=c('30242D'),BorderSizePixel=0,ClipsDescendants=true})
make('UICorner',panel,{CornerRadius=UDim.new(0,15)})
make('UIStroke',panel,{Color=c('5F4556'),Thickness=1})
local scale=make('UIScale',panel,{Scale=.65})
local function resize() local s=gui.AbsoluteSize; scale.Scale=math.max(.01,math.min(.65,(s.X-20)/766,(s.Y-20)/584)) end
resize(); gui:GetPropertyChangedSignal('AbsoluteSize'):Connect(resize)
local function rect(p,x,y,w,h,col) return make('Frame',p,{Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),BackgroundColor3=c(col),BorderSizePixel=0}) end
local function stroke(o,col) make('UIStroke',o,{Color=c(col),Thickness=1,ApplyStrokeMode=Enum.ApplyStrokeMode.Border}) end
local function text(p,x,y,w,h,str,size,col,bold,center)
 return make('TextLabel',p,{Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),BackgroundTransparency=1,Text=str,TextSize=size,TextColor3=c(col),Font=bold and Enum.Font.GothamBold or Enum.Font.Gotham,TextXAlignment=center and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left})
end
local function button(p,x,y,w,h,str,col,fg,size)
 return make('TextButton',p,{Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),BackgroundColor3=c(col),BorderSizePixel=0,Text=str,TextColor3=c(fg),TextSize=size,Font=Enum.Font.GothamMedium,AutoButtonColor=false})
end
local header=rect(panel,0,0,766,117,'F2A8C3'); rect(header,0,111,766,6,'AB5D7D')
for y=15,85,34 do for x=17,747,34 do local dot=rect(header,x-7,y-7,15,15,'FFD2E3'); dot.BackgroundTransparency=.35+.64*x/766; make('UICorner',dot,{CornerRadius=UDim.new(1,0)}) end end
local logo=rect(header,26,30,56,56,'421E32'); logo.Rotation=-6
local sq=rect(logo,12,12,32,32,'F2A8C3'); rect(sq,4,4,24,24,'421E32'); local inner=rect(sq,8,8,16,16,'F2A8C3'); rect(inner,4,4,8,8,'421E32')
local brand=text(header,99,12,136,83,'NKS',62,'421E32',true); brand.FontFace=Font.new('rbxasset://fonts/families/GothamSSm.json',Enum.FontWeight.Heavy,Enum.FontStyle.Italic)
rect(header,235,30,1,57,'AB5D7D'); text(header,255,29,125,29,'S T U D',18,'421E32',true); text(header,255,55,125,29,'E D I T I O N',17,'421E32',true)
local rev=rect(header,385,36,53,41,'F2A8C3'); stroke(rev,'AB5D7D'); text(rev,0,0,53,41,'V2',21,'421E32',true,true)
local minimize=button(header,607,30,56,56,'','F2A8C3','421E32',24); minimize.BackgroundTransparency=1; rect(minimize,13,26,30,4,'421E32')
local close=button(header,688,30,56,56,'','F2A8C3','421E32',24); close.BackgroundTransparency=1
local a=rect(close,9,26,38,4,'421E32'); a.Rotation=45; local b=rect(close,9,26,38,4,'421E32'); b.Rotation=-45
local body=rect(panel,0,117,766,434,'30242D')
text(body,16,12,300,24,'AUTHENTICATION / 01',12,'F2A8C3',true)
local gate=text(body,550,12,200,24,'LICENSE GATE',12,'D7B6C6'); gate.TextXAlignment=Enum.TextXAlignment.Right
local shield=rect(body,16,47,47,47,'211821'); stroke(shield,'5F4556'); text(shield,0,0,47,47,'♧',27,'F2A8C3',true,true)
-- Native line shield approximation, no external image asset required.
shield:FindFirstChildOfClass('TextLabel'):Destroy()
local function line(p,x1,y1,x2,y2,color,width) local dx,dy=x2-x1,y2-y1; local l=rect(p,(x1+x2)/2,(y1+y2)/2,math.sqrt(dx*dx+dy*dy),width,color); l.AnchorPoint=Vector2.new(.5,.5); l.Rotation=math.deg(math.atan2(dy,dx)); return l end
local pts={{24,11},{35,16},{34,26},{30,32},{24,36},{18,32},{13,26},{13,16},{24,11}}; for i=1,#pts-1 do line(shield,pts[i][1],pts[i][2],pts[i+1][1],pts[i+1][2],'F2A8C3',2.5) end
line(shield,19,23,23,27,'F2A8C3',2); line(shield,23,27,29,19,'F2A8C3',2)
text(body,75,45,650,30,'Access verification',19,'FFF1F7',true); text(body,75,75,650,25,'Enter your license to continue.',14,'D7B6C6')
rect(body,16,116,734,1,'5F4556'); text(body,16,134,734,24,'LICENSE KEY',12,'D7B6C6',true)
local well=rect(body,16,165,734,45,'211821'); stroke(well,'5F4556'); text(well,10,0,22,45,'⚿',17,'F2A8C3',false,true)
local input=make('TextBox',well,{Position=UDim2.fromOffset(36,0),Size=UDim2.fromOffset(650,45),BackgroundTransparency=1,Text='',PlaceholderText='NKS-••••-••••-••••',PlaceholderColor3=c('D7B6C6'),TextColor3=c('FFF1F7'),TextSize=14,Font=Enum.Font.Gotham,TextXAlignment=Enum.TextXAlignment.Left,ClearTextOnFocus=false})
local eye=button(well,693,0,40,45,'','211821','D7B6C6',17); eye.BackgroundTransparency=1
local ep={{13,22},{17,18},{23,17},{29,18},{33,22},{29,26},{23,27},{17,26},{13,22}}; for i=1,#ep-1 do line(eye,ep[i][1],ep[i][2],ep[i+1][1],ep[i+1][2],'D7B6C6',1.4) end
local slash=line(eye,15,15,31,29,'D7B6C6',1.5)
local hidden=true; local mask=text(well,36,0,650,45,'',14,'FFF1F7'); mask.Visible=false
local function masking() mask.Text=string.rep('•',#input.Text); mask.Visible=hidden and not input:IsFocused() and input.Text~=''; input.TextTransparency=mask.Visible and 1 or 0; slash.Visible=hidden end
input:GetPropertyChangedSignal('Text'):Connect(masking); input.Focused:Connect(masking); input.FocusLost:Connect(masking); eye.Activated:Connect(function() hidden=not hidden; masking() end)
local VERIFY_LABEL='♧  Verify license'
local verify=button(body,16,223,734,50,VERIFY_LABEL,'F2A8C3','421E32',16); verify.Font=Enum.Font.GothamBold
local paste=button(body,16,285,362,37,'▢  Paste key','3D2D38','FFF1F7',14); stroke(paste,'5F4556')
local support=button(body,388,285,362,37,'ⓘ  Get support','3D2D38','FFF1F7',14); stroke(support,'5F4556')
local status=rect(body,16,335,734,82,'211821'); stroke(status,'5F4556'); local dot=rect(status,12,19,6,6,'F2A8C3'); local state=text(status,25,9,690,28,'Awaiting verification',14,'D7B6C6'); local track=rect(status,12,40,708,5,'3D2D38'); local fill=rect(track,0,0,0,5,'F2A8C3'); local detail=text(status,12,50,708,24,'Enter a valid license key to proceed.',12,'D7B6C6')
local footer=rect(panel,0,551,766,33,'211821'); rect(footer,8,13,6,6,'F2A8C3'); text(footer,22,0,600,33,'NKS V2 / LICENSE SERVICE',12,'D7B6C6'); local auth=text(footer,680,0,77,33,'AUTH',12,'D7B6C6'); auth.TextXAlignment=Enum.TextXAlignment.Right

-- status helpers ---------------------------------------------------------
local COLORS={idle='D7B6C6', pending='F2A8C3', ok='9BE8A8', error='FF8FA0'}
local function setStatus(title,bodyText,kind)
 kind=kind or 'idle'
 state.Text=title
 detail.Text=bodyText or ''
 state.TextColor3=c(COLORS[kind] or COLORS.idle)
 dot.BackgroundColor3=c(kind=='error' and COLORS.error or 'F2A8C3')
end
local function setProgress(frac)
 fill.Size=UDim2.fromOffset(math.clamp(frac,0,1)*708,5)
end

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
 verify.Text='  VERIFYING…'
 setStatus('Verifying','Contacting license server…','pending')
 setProgress(.12)

 -- Studio / unsupported executor: keep the UI demonstrable, no fake auth.
 if not hasRequest then
  task.wait(.7)
  if not gui.Parent then return end
  TweenService:Create(fill,TweenInfo.new(.5),{Size=UDim2.fromOffset(708,5)}):Play()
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
 verify.Text='  LOADING…'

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
local minimized=false; minimize.Activated:Connect(function() minimized=not minimized; body.Visible=not minimized; footer.Visible=not minimized; panel.Size=UDim2.fromOffset(766,minimized and 117 or 584) end)
close.Activated:Connect(function() gui:Destroy() end)

-- Drag using the title bar, excluding the window controls.
local dragArea=make('Frame',header,{Name='DragArea',Size=UDim2.fromOffset(600,111),BackgroundTransparency=1,Active=true,ZIndex=5})
local activeInput, startPointer, startCenter
local function clampCenter(center)
 local screen=gui.AbsoluteSize
 local half=panel.AbsoluteSize/2
 return Vector2.new(math.clamp(center.X,half.X,math.max(half.X,screen.X-half.X)),math.clamp(center.Y,half.Y,math.max(half.Y,screen.Y-half.Y)))
end
local function move(center)
 center=clampCenter(center)
 panel.Position=UDim2.fromOffset(center.X,center.Y)
end
dragArea.InputBegan:Connect(function(i)
 if activeInput then return end
 if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
  activeInput=i; startPointer=Vector2.new(i.Position.X,i.Position.Y); startCenter=panel.AbsolutePosition+panel.AbsoluteSize/2
 end
end)
local changed=UIS.InputChanged:Connect(function(i)
 if not activeInput then return end
 if i==activeInput or (activeInput.UserInputType==Enum.UserInputType.MouseButton1 and i.UserInputType==Enum.UserInputType.MouseMovement) then
  move(startCenter+Vector2.new(i.Position.X,i.Position.Y)-startPointer)
 end
end)
local ended=UIS.InputEnded:Connect(function(i) if i==activeInput then activeInput=nil end end)
local resized=gui:GetPropertyChangedSignal('AbsoluteSize'):Connect(function() task.defer(function() if gui.Parent then move(panel.AbsolutePosition+panel.AbsoluteSize/2) end end) end)
panel:GetPropertyChangedSignal('AbsoluteSize'):Connect(function() task.defer(function() if gui.Parent then move(panel.AbsolutePosition+panel.AbsoluteSize/2) end end) end)
gui.Destroying:Connect(function() changed:Disconnect(); ended:Disconnect(); resized:Disconnect() end)

-- saved key: auto-fill + auto-verify (legacy behaviour)
if type(readfile)=='function' then
 local ok,savedKey=pcall(readfile,CACHE_FILE)
 if ok and type(savedKey)=='string' and savedKey:match('%S') then
  input.Text=savedKey
  masking()
  task.defer(submit)
 end
end
