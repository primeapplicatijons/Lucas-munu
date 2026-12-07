-- LUCAS MENU V3.1 | Instalador unico para Roblox Studio
-- Cole o arquivo completo na Command Bar, em modo de edicao (fora do Play).
-- Instala apenas em experiencia propria; nao e um script de executor.
-- O sistema de duelo aceita participantes voluntarios em Studio ou servidor privado.
-- Cria um Script e um LocalScript automaticamente; nao altera o mapa.
local RunService = game:GetService("RunService")
assert(RunService:IsStudio() and not RunService:IsRunning(), "Execute na Command Bar do Studio, fora do Play.")
local serverParent = game:GetService("ServerScriptService")
local clientParent = game:GetService("StarterPlayer"):WaitForChild("StarterPlayerScripts")
assert(not serverParent:FindFirstChild("LucasServer") and not clientParent:FindFirstChild("LucasClient"), "Lucas Menu ja instalado; remova somente os dois scripts antigos antes de reinstalar.")
local server = Instance.new("Script")
server.Name = "LucasServer"
server.Source = [==[
-- ServerScriptService > Script | LUCAS POWERS - authorized private duel
local P = game:GetService('Players')
local R = game:GetService('ReplicatedStorage')
local Run = game:GetService('RunService')
-- Explicitly enable in this experience only. No public-server support.
local enabled = Run:IsStudio() or (game.PrivateServerId ~= '' and game.PrivateServerOwnerId > 0)
if not enabled then return end
local remote = Instance.new('RemoteEvent')
remote.Name = 'LucasPrivateDuelV3'
remote.Parent = R
local states = {}
local originalMovement = setmetatable({}, {__mode='k'})
local function defaults()
    return {active=false, aim=false, head=true, esp=false, speed=16, jump=50, rapid=false, infinite=false, recoil=true, god=false, fly=false, fov=20, ammo=30, lastShot=0, lastMove=0, motion=Vector3.zero, tokens=30, tick=os.clock()}
end
local function character(p)
    local c=p.Character
    local h=c and c:FindFirstChildOfClass('Humanoid')
    local root=c and c:FindFirstChild('HumanoidRootPart')
    if c and h and root and h.Health>0 then return c,h,root end
end
local function sync(p,s)
    for _,k in ipairs({'active','aim','head','esp','speed','jump','rapid','infinite','recoil','god','fly','fov','ammo'}) do p:SetAttribute('Lucas_'..k,s[k]) end
end
local function apply(p,s)
    local c,h,root=character(p)
    if not c then return end
    if s.active then
        if not originalMovement[h] then originalMovement[h]={speed=h.WalkSpeed, useJump=h.UseJumpPower, jump=h.JumpPower} end
        h.WalkSpeed=s.speed
        h.UseJumpPower=true
        h.JumpPower=s.jump
    elseif originalMovement[h] then
        local base=originalMovement[h]
        h.WalkSpeed=base.speed; h.JumpPower=base.jump; h.UseJumpPower=base.useJump
        originalMovement[h]=nil
    end
    local shield=c:FindFirstChild('LucasShield')
    if s.active and s.god then
        if not shield then shield=Instance.new('ForceField'); shield.Name='LucasShield'; shield.Parent=c end
    elseif shield then shield:Destroy() end
    local vel=root:FindFirstChild('LucasFlight')
    if s.active and s.fly then
        if not vel then
            local att=Instance.new('Attachment'); att.Name='LucasFlightAttachment'; att.Parent=root
            vel=Instance.new('LinearVelocity'); vel.Name='LucasFlight'; vel.Attachment0=att; vel.RelativeTo=Enum.ActuatorRelativeTo.World; vel.MaxForce=math.huge; vel.VectorVelocity=Vector3.zero; vel.Parent=root
            h.PlatformStand=true
            pcall(function() root:SetNetworkOwner(nil) end)
        end
    elseif vel then
        vel:Destroy()
        local att=root:FindFirstChild('LucasFlightAttachment'); if att then att:Destroy() end
        h.PlatformStand=false
        pcall(function() root:SetNetworkOwnershipAuto() end)
    end
end
local function enemy(p,q)
    return p~=q and states[q] and states[q].active and (p.Neutral or q.Neutral or p.Team~=q.Team)
end
local function ray(c,origin,direction)
    local rp=RaycastParams.new(); rp.FilterType=Enum.RaycastFilterType.Exclude; rp.FilterDescendantsInstances={c}
    return workspace:Raycast(origin,direction,rp)
end
local function finite(n) return type(n)=='number' and n==n and math.abs(n)<math.huge end
local function vector(v) return typeof(v)=='Vector3' and finite(v.X) and finite(v.Y) and finite(v.Z) and v.Magnitude>0.001 and v.Magnitude<10000 end
local function shoot(p,s,dir)
    if not vector(dir) then return end
    local c,h,root=character(p); if not c then return end
    local now=os.clock(); if now-s.lastShot<(s.rapid and .10 or .30) or (not s.infinite and s.ammo<=0) then return end
    s.lastShot=now; if not s.infinite then s.ammo=s.ammo-1 end
    local origin=(c:FindFirstChild('Head') or root).Position
    local direction=dir.Unit
    local initialDirection=direction
    if s.aim then
        local best=math.cos(math.rad(s.fov))
        for _,q in ipairs(P:GetPlayers()) do
            if enemy(p,q) then
                local qc=character(q)
                if qc then
                    local part=qc:FindFirstChild(s.head and 'Head' or 'UpperTorso') or qc:FindFirstChild('Torso')
                    if part and part:IsA('BasePart') then
                        local delta=part.Position-origin
                        if delta.Magnitude>0.01 and delta.Magnitude<=250 then
                            local dot=initialDirection:Dot(delta.Unit)
                            if dot>=best then
                                local hit=ray(c,origin,delta)
                                if hit and hit.Instance:IsDescendantOf(qc) then best=dot; direction=delta.Unit end
                            end
                        end
                    end
                end
            end
        end
    end
    local hit=ray(c,origin,direction*250)
    local result='MISS'
    if hit then
        local model=hit.Instance
        local target=nil
        while model and model~=workspace do
            if model:IsA('Model') then target=P:GetPlayerFromCharacter(model); if target then break end end
            model=model.Parent
        end
        local th=target and model:FindFirstChildOfClass('Humanoid')
        if target and th and th.Health>0 and enemy(p,target) then
            if states[target].god or model:FindFirstChildOfClass('ForceField') then result='BLOCKED'
            else
                local head=hit.Instance.Name=='Head'; th:TakeDamage(head and 60 or 25); result=head and 'HEADSHOT' or 'HIT'
            end
        end
    end
    p:SetAttribute('Lucas_ammo',s.ammo)
    remote:FireClient(p,'shot',result,s.recoil)
end
local bools={aim=true,head=true,esp=true,rapid=true,infinite=true,recoil=true,god=true,fly=true}
local ranges={speed={16,70},jump={50,150},fov={5,60}}
remote.OnServerEvent:Connect(function(p,action,key,value)
    local s=states[p]; if not s or type(action)~='string' then return end
    local now=os.clock(); s.tokens=math.min(30,s.tokens+(now-s.tick)*24); s.tick=now
    if s.tokens<1 then return end; s.tokens=s.tokens-1
    if action=='join' then
        if type(key)~='boolean' then return end
        if not key then s=defaults(); states[p]=s end
        s.active=key; sync(p,s); apply(p,s); return
    end
    if not s.active then return end
    if action=='set' and type(key)=='string' then
        if bools[key] and type(value)=='boolean' then s[key]=value
        elseif ranges[key] and finite(value) then s[key]=math.clamp(value,ranges[key][1],ranges[key][2])
        else return end
        sync(p,s); apply(p,s)
    elseif action=='shoot' then shoot(p,s,key)
    elseif action=='reload' then s.ammo=30; p:SetAttribute('Lucas_ammo',30)
    elseif action=='reset' then
        local n=defaults(); n.active=true; states[p]=n; sync(p,n); apply(p,n)
    elseif action=='move' and s.fly then
        if typeof(key)=='Vector3' and finite(key.X) and finite(key.Y) and finite(key.Z) and key.Magnitude<=1.01 then s.motion=key; s.lastMove=now end
    elseif action=='teleport' then
        local c=character(p); local folder=workspace:FindFirstChild('LucasTeleportPads'); local pad=folder and folder:FindFirstChild('Return')
        if not pad then pad=p.RespawnLocation or workspace:FindFirstChildWhichIsA('SpawnLocation',true) end
        if c and pad and pad:IsA('BasePart') then c:PivotTo(pad.CFrame*CFrame.new(0,4,0)) end
    end
end)
local function added(p)
    states[p]=defaults(); sync(p,states[p])
    p.CharacterAdded:Connect(function(c)
        c:WaitForChild('Humanoid',10); c:WaitForChild('HumanoidRootPart',10)
        if states[p] then states[p].ammo=30; sync(p,states[p]); if states[p].active then apply(p,states[p]) end end
    end)
end
P.PlayerAdded:Connect(added); P.PlayerRemoving:Connect(function(p) states[p]=nil end)
for _,p in ipairs(P:GetPlayers()) do added(p) end
Run.Heartbeat:Connect(function()
    for p,s in pairs(states) do
        if s.active and s.fly then
            local c,h,root=character(p); local vel=root and root:FindFirstChild('LucasFlight')
            if vel then vel.VectorVelocity=(os.clock()-s.lastMove<.5 and s.motion or Vector3.zero)*35 end
        end
    end
end)
]==]
local client = Instance.new("LocalScript")
client.Name = "LucasClient"
client.Source = [==[
-- StarterPlayer > StarterPlayerScripts > LocalScript
-- Requires LucasServer.lua in a private experience or Studio.
local P=game:GetService('Players'); local R=game:GetService('ReplicatedStorage'); local Run=game:GetService('RunService'); local Lighting=game:GetService('Lighting')
local UIS=game:GetService('UserInputService')
local p=P.LocalPlayer; local remote=R:WaitForChild('LucasPrivateDuelV3',10); if not remote then return end
local pg=p:WaitForChild('PlayerGui'); if pg:FindFirstChild('LucasDuelUI') then return end
local red=Color3.fromRGB(255,49,75); local white=Color3.fromRGB(240,240,245); local dark=Color3.fromRGB(13,13,19)
local function new(class,parent,props) local o=Instance.new(class); for k,v in pairs(props) do o[k]=v end; o.Parent=parent; return o end
local function round(o) new('UICorner',o,{CornerRadius=UDim.new(0,8)}) end
local gui=new('ScreenGui',pg,{Name='LucasDuelUI',ResetOnSpawn=false})
local panel=new('Frame',gui,{Size=UDim2.new(0,250,.72,0),Position=UDim2.fromScale(.02,.13),BackgroundColor3=dark}); round(panel); new('UIStroke',panel,{Color=red,Thickness=1.5})
local function button(parent,text,size,pos,callback)
    local b=new('TextButton',parent,{Text=text,Size=size,Position=pos,TextColor3=white,BackgroundColor3=Color3.fromRGB(46,20,29),Font=Enum.Font.GothamBold,TextSize=13}); round(b); b.Activated:Connect(callback); return b
end
local function label(parent,text,size,pos)
    return new('TextLabel',parent,{Text=text,Size=size,Position=pos,BackgroundTransparency=1,TextColor3=white,Font=Enum.Font.GothamBold,TextSize=14})
end
local title=label(panel,'LUCAS MENU • V3.1',UDim2.new(1,0,0,35),UDim2.fromOffset(0,0)); title.TextColor3=red
local function state(k) return p:GetAttribute('Lucas_'..k) end
local toggle=button(gui,'LUCAS',UDim2.fromOffset(90,32),UDim2.fromOffset(12,8),function() panel.Visible=not panel.Visible end)
local list=new('ScrollingFrame',panel,{Position=UDim2.fromOffset(8,40),Size=UDim2.new(1,-16,1,-48),CanvasSize=UDim2.fromOffset(0,0),AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollBarThickness=4,BackgroundTransparency=1})
new('UIListLayout',list,{Padding=UDim.new(0,6),SortOrder=Enum.SortOrder.LayoutOrder})
local order=0
local function row(text,callback)
    order=order+1; local b=button(list,text,UDim2.new(1,-5,0,34),UDim2.fromOffset(0,0),callback); b.LayoutOrder=order; return b
end
local function bind(k,b,format) local function update() b.Text=format(state(k)) end; p:GetAttributeChangedSignal('Lucas_'..k):Connect(update); update() end
local join=row('ENTRAR NO DUELO',function() remote:FireServer('join',not state('active')) end); bind('active',join,function(v) return v and 'SAIR DO DUELO' or 'ENTRAR NO DUELO' end)
local function flag(k,name)
    local b=row(name,function() remote:FireServer('set',k,not state(k)) end); bind(k,b,function(v) return name..(v and ' : ON' or ' : OFF') end)
end
local function number(k,name,step,lo,hi)
    local b=row(name,function() local v=(state(k) or lo)+step; remote:FireServer('set',k,v>hi and lo or v) end); bind(k,b,function(v) return name..' : '..tostring(v or lo)..'  [+]' end)
end
flag('aim','AIM ASSIST'); local head=row('ALVO',function() remote:FireServer('set','head',not state('head')) end); bind('head',head,function(v) return v and 'ALVO: CABEÇA' or 'ALVO: PEITO' end)
flag('esp','ESP / VIDA / DISTÂNCIA'); number('fov','FOV',5,5,60); number('speed','SPEED',6,16,70); number('jump','SUPER JUMP',10,50,150); flag('rapid','RAPID FIRE'); flag('infinite','INFINITE AMMO'); flag('recoil','RECUO ATIVO'); flag('god','GOD MODE'); flag('fly','FLY')
row('TELEPORT / RETURN',function() remote:FireServer('teleport') end)
local shadows=Lighting.GlobalShadows; local boost=false; local boostButton
boostButton=row('FPS BOOST: OFF',function() boost=not boost; Lighting.GlobalShadows=not boost and shadows or false; boostButton.Text=boost and 'FPS BOOST: ON' or 'FPS BOOST: OFF' end)
row('RESET',function() remote:FireServer('reset'); boost=false; Lighting.GlobalShadows=shadows; boostButton.Text='FPS BOOST: OFF' end)
local cross=label(gui,'+',UDim2.fromOffset(28,28),UDim2.fromScale(.5,.5)); cross.AnchorPoint=Vector2.new(.5,.5); cross.TextSize=27; cross.TextColor3=red
local fire=button(gui,'ATIRAR',UDim2.fromOffset(88,55),UDim2.new(1,-103,1,-120),function() end)
local reload=button(gui,'RECARREGAR',UDim2.fromOffset(100,35),UDim2.new(1,-115,1,-57),function() remote:FireServer('reload') end)
local up=button(gui,'SUBIR',UDim2.fromOffset(78,38),UDim2.new(1,-98,.32,0),function() end)
local down=button(gui,'DESCER',UDim2.fromOffset(78,38),UDim2.new(1,-98,.32,42),function() end)
local forward=button(gui,'FRENTE',UDim2.fromOffset(78,38),UDim2.new(1,-98,.32,84),function() end)
local back=button(gui,'TRÁS',UDim2.fromOffset(78,38),UDim2.new(1,-98,.32,126),function() end)
local status=label(gui,'',UDim2.fromOffset(200,28),UDim2.new(.5,-100,0,8)); status.TextColor3=red
local firing=false; local vertical=0; local longitudinal=0
local releases={}
local function hold(b,begin,finish)
    b.InputBegan:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then
            if not releases[i] then releases[i]=finish; begin() end
        end
    end)
end
UIS.InputEnded:Connect(function(i)
    local finish=releases[i]
    if finish then releases[i]=nil; finish() end
end)
UIS.WindowFocusReleased:Connect(function()
    for i,finish in pairs(releases) do releases[i]=nil; finish() end
    firing=false; vertical=0; longitudinal=0
end)
hold(fire,function()
    if state('active') then
        firing=true
        local camera=workspace.CurrentCamera
        if camera then remote:FireServer('shoot',camera.CFrame.LookVector) end
    end
end,function() firing=false end)
hold(up,function() vertical=1 end,function() if vertical==1 then vertical=0 end end)
hold(down,function() vertical=-1 end,function() if vertical==-1 then vertical=0 end end)
hold(forward,function() longitudinal=1 end,function() if longitudinal==1 then longitudinal=0 end end)
hold(back,function() longitudinal=-1 end,function() if longitudinal==-1 then longitudinal=0 end end)
local function visibility()
    local active=state('active')==true; fire.Visible=active; reload.Visible=active; cross.Visible=active; status.Visible=active; up.Visible=active and state('fly')==true; down.Visible=up.Visible; forward.Visible=up.Visible; back.Visible=up.Visible
    if not active then firing=false end
    if not up.Visible then vertical=0; longitudinal=0 end
end
p:GetAttributeChangedSignal('Lucas_active'):Connect(visibility); p:GetAttributeChangedSignal('Lucas_fly'):Connect(visibility); visibility()
local markers={}
local function clear(q) local m=markers[q]; if m then m.h:Destroy(); m.b:Destroy(); markers[q]=nil end end
local function updateMarkers()
    for _,q in ipairs(P:GetPlayers()) do
        local c=q.Character; local h=c and c:FindFirstChildOfClass('Humanoid'); local head=c and c:FindFirstChild('Head'); local own=p.Character and p.Character:FindFirstChild('HumanoidRootPart')
        local valid=state('active') and state('esp') and q~=p and q:GetAttribute('Lucas_active') and (p.Neutral or q.Neutral or p.Team~=q.Team) and h and h.Health>0 and head and own
        if not valid then clear(q) else
            local m=markers[q]
            if m and m.c~=c then clear(q); m=nil end
            if not m then
                local hi=new('Highlight',gui,{Adornee=c,FillTransparency=.8,FillColor=red,OutlineColor=red,DepthMode=Enum.HighlightDepthMode.AlwaysOnTop})
                local bill=new('BillboardGui',gui,{Adornee=head,Size=UDim2.fromOffset(130,32),StudsOffset=Vector3.new(0,2,0),AlwaysOnTop=true})
                local txt=label(bill,'',UDim2.fromScale(1,1),UDim2.fromOffset(0,0)); txt.TextSize=12; txt.TextStrokeTransparency=.2
                m={h=hi,b=bill,t=txt,c=c}; markers[q]=m
            end
            m.t.Text=string.format('ADVERSARIO | %d HP\n%d studs',math.floor(h.Health),math.floor((head.Position-own.Position).Magnitude))
        end
    end
end
P.PlayerRemoving:Connect(clear)
local message=''; local expires=0
remote.OnClientEvent:Connect(function(action,result,recoil)
    if action=='shot' then message=result; expires=os.clock()+.6; if recoil and workspace.CurrentCamera then workspace.CurrentCamera.CFrame=workspace.CurrentCamera.CFrame*CFrame.Angles(math.rad(1.8),0,0) end end
end)
local fireTime,moveTime,espTime=0,0,0
Run.Heartbeat:Connect(function(dt)
    fireTime=fireTime+dt; moveTime=moveTime+dt; espTime=espTime+dt
    if state('active') then
        if firing and fireTime>=(state('rapid') and .11 or .31) and workspace.CurrentCamera then fireTime=0; remote:FireServer('shoot',workspace.CurrentCamera.CFrame.LookVector) end
        if state('fly') and moveTime>=.12 then
            moveTime=0; local c=p.Character; local h=c and c:FindFirstChildOfClass('Humanoid'); local v=(h and h.MoveDirection or Vector3.zero)+Vector3.new(0,vertical,0); local cam=workspace.CurrentCamera; if cam then local d=cam.CFrame.LookVector; local flat=Vector3.new(d.X,0,d.Z); if flat.Magnitude>.01 then v=v+flat.Unit*longitudinal end end; if v.Magnitude>1 then v=v.Unit end; remote:FireServer('move',v)
        end
        status.Text=(os.clock()<expires and message..'  |  ' or '')..'AMMO: '..(state('infinite') and 'INF' or tostring(state('ammo') or 0))
    end
    if espTime>=.25 then espTime=0; updateMarkers() end
end)
]==]
server.Parent = serverParent
client.Parent = clientParent
print("Lucas Menu V3.1 instalado. Teste com dois jogadores; ambos precisam entrar no duelo.")
