-- Lucas Menu Mobile | UI demonstration for Roblox experiences you own.
-- Install as a LocalScript under StarterPlayerScripts.
-- No gameplay modifications, player targeting, external requests or executor APIs.
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local player = Players.LocalPlayer
local pg = player:WaitForChild("PlayerGui")
local old = pg:FindFirstChild("LucasMobileDemo")
if old then old:Destroy() end
local function new(class, parent, props)
    local o = Instance.new(class)
    for k,v in pairs(props) do o[k] = v end
    o.Parent = parent
    return o
end
local function round(o) new("UICorner",o,{CornerRadius=UDim.new(0,10)}) end
local red = Color3.fromRGB(255,48,75)
local white = Color3.fromRGB(240,240,245)
local dark = Color3.fromRGB(15,15,19)
local gui = new("ScreenGui",pg,{Name="LucasMobileDemo",ResetOnSpawn=false})
local panel = new("Frame",gui,{Size=UDim2.fromOffset(280,260),Position=UDim2.fromOffset(20,45),BackgroundColor3=dark,Active=true})
round(panel)
local outline = new("UIStroke",panel,{Color=red,Thickness=2})
local header = new("TextLabel",panel,{Size=UDim2.new(1,0,0,36),Text="LUCAS MENU | MOBILE",BackgroundTransparency=1,TextColor3=red,Font=Enum.Font.GothamBold,TextSize=16,Active=true})
local function button(parent,text,x,y,w,h,callback)
    local b=new("TextButton",parent,{Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),BackgroundColor3=Color3.fromRGB(45,22,29),TextColor3=white,TextSize=13,Font=Enum.Font.GothamBold,Text=text})
    round(b)
    b.Activated:Connect(function() callback(b) end)
    return b
end
local function label(parent,text,x,y,w,h)
    return new("TextLabel",parent,{Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),Text=text,BackgroundTransparency=1,TextColor3=white,TextSize=13,Font=Enum.Font.Gotham})
end
local pages={}
for _,name in ipairs({"VISUAL","CONFIG","INFO"}) do
    pages[name]=new("Frame",panel,{Position=UDim2.fromOffset(8,82),Size=UDim2.fromOffset(264,170),BackgroundTransparency=1,Visible=false})
end
for i,name in ipairs({"VISUAL","CONFIG","INFO"}) do
    button(panel,name,8+(i-1)*89,40,85,34,function()
        for k,p in pairs(pages) do p.Visible=k==name end
    end)
end
pages.VISUAL.Visible=true
local visual=pages.VISUAL
local preview=new("Frame",visual,{Position=UDim2.fromOffset(0,0),Size=UDim2.fromOffset(264,76),BackgroundColor3=Color3.fromRGB(25,25,30)})
round(preview)
local mark=label(preview,"+",102,8,60,60)
mark.TextColor3=red
mark.TextSize=32
local enabled=true
local visibility=button(visual,"PREVIEW: ON",0,82,264,34,function(b)
    enabled=not enabled; mark.Visible=enabled; b.Text=enabled and "PREVIEW: ON" or "PREVIEW: OFF"
end)
local colors={red,Color3.fromRGB(60,170,255),Color3.fromRGB(170,90,255),white}
local ci=1
button(visual,"CHANGE PREVIEW COLOR",0,122,264,34,function()
    ci=ci%#colors+1;mark.TextColor3=colors[ci]
end)
local config=pages.CONFIG
local value=32
local amount=label(config,"Preview size: 32",0,8,264,30)
local function adjust(delta)
    value=math.clamp(value+delta,16,60)
    amount.Text="Preview size: "..value;mark.TextSize=value
end
button(config,"- 4",0,44,128,36,function() adjust(-4) end)
button(config,"+ 4",136,44,128,36,function() adjust(4) end)
button(config,"RESET",0,94,264,36,function()
    value=32;ci=1;enabled=true;mark.TextSize=32;mark.TextColor3=red;mark.Visible=true
    amount.Text="Preview size: 32";visibility.Text="PREVIEW: ON"
end)
local info=label(pages.INFO,"Lucas Menu Mobile\nUI demo / Touch controls\nNo gameplay modifications",0,0,264,105)
info.TextWrapped=true
button(gui,"LUCAS",12,8,92,32,function() panel.Visible=not panel.Visible end)
local dragging,start,origin,activeInput
header.InputBegan:Connect(function(input)
    if input.UserInputType==Enum.UserInputType.Touch or input.UserInputType==Enum.UserInputType.MouseButton1 then
        dragging=true;start=input.Position;origin=panel.AbsolutePosition;activeInput=input
    end
end)
local changed=UIS.InputChanged:Connect(function(input)
    if not dragging then return end
    if input~=activeInput and not (activeInput.UserInputType==Enum.UserInputType.MouseButton1 and input.UserInputType==Enum.UserInputType.MouseMovement) then return end
    local delta=input.Position-start
    local screen=gui.AbsoluteSize
    panel.Position=UDim2.fromOffset(math.clamp(origin.X+delta.X,0,math.max(0,screen.X-panel.AbsoluteSize.X)),math.clamp(origin.Y+delta.Y,0,math.max(0,screen.Y-panel.AbsoluteSize.Y)))
end)
local ended=UIS.InputEnded:Connect(function(input)
    if input==activeInput then dragging=false;activeInput=nil end
end)
gui.Destroying:Connect(function() changed:Disconnect();ended:Disconnect() end)
