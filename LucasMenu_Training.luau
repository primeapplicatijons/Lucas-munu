-- Lucas Menu 2.0 | Roblox Studio: StarterPlayerScripts / LocalScript
-- Development only. TrainingTargets must contain NPC models with Humanoid.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
if not RunService:IsStudio() then return end
local player = Players.LocalPlayer
local pg = player:WaitForChild("PlayerGui")
if pg:FindFirstChild("LucasTrainingMenu") then return end
local settings = {highlight = false, speed = 16, region = "Head", crosshair = true}
local red = Color3.fromRGB(255, 50, 75)
local gui = Instance.new("ScreenGui")
gui.Name = "LucasTrainingMenu"
gui.ResetOnSpawn = false
gui.Parent = pg
local function make(class, parent, props)
    local obj = Instance.new(class)
    for k,v in pairs(props) do obj[k] = v end
    obj.Parent = parent
    return obj
end
local function round(obj)
    make("UICorner", obj, {CornerRadius = UDim.new(0,8)})
end
local panel = make("Frame",gui,{Size=UDim2.fromOffset(240,290),Position=UDim2.fromOffset(12,52),BackgroundColor3=Color3.fromRGB(12,12,16)})
round(panel)
make("UIStroke",panel,{Color=red,Thickness=1.5})
local function button(label,y,callback,parent)
    local b=make("TextButton",parent or panel,{Size=UDim2.new(1,-16,0,34),Position=UDim2.fromOffset(8,y),BackgroundColor3=Color3.fromRGB(44,17,23),TextColor3=Color3.new(1,1,1),TextSize=14,Font=Enum.Font.GothamBold,Text=label})
    round(b)
    b.Activated:Connect(function() callback(b) end)
    return b
end
make("TextLabel",panel,{Size=UDim2.new(1,0,0,38),BackgroundTransparency=1,Text="LUCAS MENU / TRAINING",Font=Enum.Font.GothamBold,TextColor3=red,TextSize=15})
local highlights = {}
local function refresh()
    for _,h in pairs(highlights) do h:Destroy() end
    table.clear(highlights)
    local folder=workspace:FindFirstChild("TrainingTargets")
    if not settings.highlight or not folder then return end
    for _,model in ipairs(folder:GetChildren()) do
        if model:IsA("Model") and not Players:GetPlayerFromCharacter(model) then
            local hum=model:FindFirstChildOfClass("Humanoid")
            local part=model:FindFirstChild(settings.region) or (settings.region=="UpperTorso" and model:FindFirstChild("Torso"))
            if hum and hum.Health>0 and part and part:IsA("BasePart") then
                highlights[model]=make("Highlight",gui,{Adornee=part,DepthMode=Enum.HighlightDepthMode.Occluded,FillColor=red,OutlineColor=red,FillTransparency=0.65})
            end
        end
    end
end
local function applySpeed()
    local hum=player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if hum then hum.WalkSpeed=settings.speed end
end
local hi=button("NPC MARKER: OFF",40,function(b)
    settings.highlight=not settings.highlight
    b.Text=settings.highlight and "NPC MARKER: ON" or "NPC MARKER: OFF"
    refresh()
end)
local region=button("TARGET: HEAD",80,function(b)
    settings.region=settings.region=="Head" and "UpperTorso" or "Head"
    b.Text=settings.region=="Head" and "TARGET: HEAD" or "TARGET: CHEST"
    refresh()
end)
local speed=make("TextBox",panel,{Size=UDim2.new(1,-16,0,34),Position=UDim2.fromOffset(8,120),BackgroundColor3=Color3.fromRGB(44,17,23),TextColor3=Color3.new(1,1,1),TextSize=14,Text="16",PlaceholderText="Speed: 8-40",ClearTextOnFocus=false})
round(speed)
speed.FocusLost:Connect(function()
    local n=tonumber(speed.Text)
    if n and n==n and math.abs(n)<math.huge then settings.speed=math.clamp(n,8,40) end
    speed.Text=tostring(settings.speed)
    applySpeed()
end)
local cross=make("TextLabel",gui,{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromOffset(24,24),Text="+",TextSize=24,TextColor3=red,BackgroundTransparency=1})
local reticle=button("CROSSHAIR: ON",160,function(b)
    settings.crosshair=not settings.crosshair
    cross.Visible=settings.crosshair
    b.Text=settings.crosshair and "CROSSHAIR: ON" or "CROSSHAIR: OFF"
end)
local fps=make("TextLabel",panel,{Size=UDim2.new(1,0,0,24),Position=UDim2.fromOffset(0,200),BackgroundTransparency=1,Text="FPS: --",TextColor3=red,TextSize=13})
button("RESET",240,function()
    settings.highlight=false; settings.region="Head"; settings.speed=16; settings.crosshair=true
    hi.Text="NPC MARKER: OFF"; region.Text="TARGET: HEAD"; speed.Text="16"; reticle.Text="CROSSHAIR: ON"; cross.Visible=true
    refresh(); applySpeed()
end)
local toggle=make("TextButton",gui,{Size=UDim2.fromOffset(100,34),Position=UDim2.fromOffset(12,12),Text="LUCAS",TextColor3=red,BackgroundColor3=Color3.fromRGB(12,12,16),Font=Enum.Font.GothamBold})
round(toggle)
toggle.Activated:Connect(function() panel.Visible=not panel.Visible end)
local elapsed,frames=0,0
RunService.RenderStepped:Connect(function(dt)
    elapsed+=dt; frames+=1
    if elapsed>=1 then
        fps.Text="FPS: "..math.floor(frames/elapsed+.5)
        elapsed=0; frames=0
        refresh()
    end
end)
player.CharacterAdded:Connect(function(character)
    character:WaitForChild("Humanoid",10)
    applySpeed()
end)
applySpeed()
