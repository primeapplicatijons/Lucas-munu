-- Lucas Menu Mobile V4 | Local visual accessibility and performance display.
-- Standard Roblox LocalScript APIs; intended for experiences you own.
-- No target tracking, damage changes, anti-cheat bypass, or external requests.
local Players=game:GetService("Players")
local UIS=game:GetService("UserInputService")
local Run=game:GetService("RunService")
local Lighting=game:GetService("Lighting")
local player=Players.LocalPlayer
local pg=player:WaitForChild("PlayerGui")
local old=pg:FindFirstChild("LucasMobileDemo")
if old then old:Destroy() end
local function new(class,parent,props)
    local obj=Instance.new(class)
    for k,v in pairs(props) do obj[k]=v end
    obj.Parent=parent
    return obj
end
local red=Color3.fromRGB(255,48,75)
local white=Color3.fromRGB(240,240,245)
local dark=Color3.fromRGB(15,15,19)
local muted=Color3.fromRGB(158,153,165)
local colors={red,white,Color3.fromRGB(65,220,140),Color3.fromRGB(65,180,255),Color3.fromRGB(190,100,255),Color3.fromRGB(255,220,65)}
local colorNames={"VERMELHO","BRANCO","VERDE","AZUL","ROXO","AMARELO"}
local styles={"CRUZ","PONTO","CIRCULO"}
local s={on=false,style=1,color=1,size=12,gap=5,thickness=2,dot=false,fps=true,opacity=0,compact=false,shadows=false}
local gui=new("ScreenGui",pg,{Name="LucasMobileDemo",ResetOnSpawn=false,IgnoreGuiInset=true,DisplayOrder=15})
local connections={}
local function listen(signal,fn)
    local c=signal:Connect(fn)
    table.insert(connections,c)
    return c
end
local function round(o,r) new("UICorner",o,{CornerRadius=UDim.new(0,r or 8)}) end
local function label(parent,text,x,y,w,h)
    return new("TextLabel",parent,{Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),Text=text,BackgroundTransparency=1,TextColor3=white,TextSize=12,Font=Enum.Font.Gotham})
end
local function button(parent,text,x,y,w,h,fn)
    local b=new("TextButton",parent,{Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),BackgroundColor3=Color3.fromRGB(42,23,31),TextColor3=white,TextSize=12,Font=Enum.Font.GothamBold,Text=text,AutoButtonColor=true})
    round(b)
    b.Activated:Connect(function() fn(b) end)
    return b
end
local reticle=new("Frame",gui,{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromOffset(1,1),BackgroundTransparency=1,Visible=false})
local bars={}
for i=1,4 do
    bars[i]=new("Frame",reticle,{BorderSizePixel=0,BackgroundColor3=red})
end
local dot=new("Frame",reticle,{AnchorPoint=Vector2.new(.5,.5),BorderSizePixel=0,BackgroundColor3=red})
round(dot,20)
local circle=new("Frame",reticle,{AnchorPoint=Vector2.new(.5,.5),BackgroundTransparency=1})
new("UICorner",circle,{CornerRadius=UDim.new(1,0)})
local circleStroke=new("UIStroke",circle,{Color=red,Thickness=2})
local fpsLabel=new("TextLabel",gui,{AnchorPoint=Vector2.new(1,0),Position=UDim2.new(1,-10,0,12),Size=UDim2.fromOffset(132,27),BackgroundColor3=dark,BackgroundTransparency=.15,TextColor3=white,TextSize=12,Font=Enum.Font.GothamBold,Text="FPS: --"})
round(fpsLabel)
local panel=new("Frame",gui,{Position=UDim2.fromOffset(12,50),Size=UDim2.fromOffset(280,310),BackgroundColor3=dark,Active=true})
round(panel,12)
new("UIStroke",panel,{Color=red,Thickness=1.5})
local scale=new("UIScale",panel,{Scale=1})
local header=label(panel,"LUCAS MENU  /  V4",12,0,256,34)
header.TextColor3=red;header.Font=Enum.Font.GothamBold;header.TextSize=16;header.Active=true
local launcher=button(gui,"LUCAS V4",12,10,96,32,function() panel.Visible=not panel.Visible end)
local pages={}
local nav={}
local names={"MIRA","FPS","CONFIG"}
for i,name in ipairs(names) do
    local page=new("Frame",panel,{Position=UDim2.fromOffset(8,78),Size=UDim2.fromOffset(264,224),BackgroundTransparency=1,Visible=i==1})
    pages[name]=page
    nav[name]=button(panel,name,8+(i-1)*89,38,85,33,function()
        for k,p in pairs(pages) do p.Visible=k==name;nav[k].BackgroundColor3=k==name and Color3.fromRGB(120,28,44) or Color3.fromRGB(42,23,31) end
    end)
end
nav.MIRA.BackgroundColor3=Color3.fromRGB(120,28,44)
local a=pages.MIRA
local bOn,bStyle,bColor,bDot
local sizeText,gapText,thickText
local fpsToggle,compactToggle,opacityToggle,shadowToggle
local originalShadows=Lighting.GlobalShadows
local function render()
    local c=colors[s.color]
    reticle.Visible=s.on
    local l,g,t=s.size,s.gap,s.thickness
    local function bar(i,x,y,w,h)
        local b=bars[i];b.Position=UDim2.fromOffset(x,y);b.Size=UDim2.fromOffset(w,h);b.BackgroundColor3=c;b.Visible=s.style==1
    end
    bar(1,-g-l,-t/2,l,t);bar(2,g,-t/2,l,t)
    bar(3,-t/2,-g-l,t,l);bar(4,-t/2,g,t,l)
    local d=math.max(3,t+2)
    dot.Size=UDim2.fromOffset(d,d);dot.BackgroundColor3=c;dot.Visible=s.style==2 or s.dot
    circle.Size=UDim2.fromOffset((l+g)*2,(l+g)*2);circle.Visible=s.style==3;circleStroke.Color=c;circleStroke.Thickness=t
    fpsLabel.Visible=s.fps
    panel.BackgroundTransparency=s.opacity
    scale.Scale=s.compact and .82 or 1
    if bOn then bOn.Text="RETICULA: "..(s.on and "ON" or "OFF") end
    if bStyle then bStyle.Text="ESTILO: "..styles[s.style] end
    if bColor then bColor.Text="COR: "..colorNames[s.color] end
    if bDot then bDot.Text="PONTO CENTRAL: "..(s.dot and "ON" or "OFF") end
    if sizeText then sizeText.Text="TAMANHO: "..s.size end
    if gapText then gapText.Text="ESPACO: "..s.gap end
    if thickText then thickText.Text="ESPESSURA: "..s.thickness end
    if fpsToggle then fpsToggle.Text="CONTADOR FPS: "..(s.fps and "ON" or "OFF") end
    if compactToggle then compactToggle.Text="MENU COMPACTO: "..(s.compact and "ON" or "OFF") end
    if opacityToggle then opacityToggle.Text="TRANSPARENCIA: "..math.floor(s.opacity*100).."%" end
    if shadowToggle then shadowToggle.Text="SOMBRAS LEVES: "..(s.shadows and "ON" or "OFF") end
end
bOn=button(a,"",0,0,264,30,function() s.on=not s.on;render() end)
bStyle=button(a,"",0,34,128,30,function() s.style=s.style%#styles+1;render() end)
bColor=button(a,"",136,34,128,30,function() s.color=s.color%#colors+1;render() end)
local function stepRow(parent,y,key,min,max,step)
    button(parent,"-",0,y,44,31,function() s[key]=math.max(min,s[key]-step);render() end)
    local txt=label(parent,"",48,y,168,31)
    button(parent,"+",220,y,44,31,function() s[key]=math.min(max,s[key]+step);render() end)
    return txt
end
sizeText=stepRow(a,70,"size",4,28,2)
gapText=stepRow(a,106,"gap",0,20,1)
thickText=stepRow(a,142,"thickness",1,5,1)
bDot=button(a,"",0,180,264,31,function() s.dot=not s.dot;render() end)
local f=pages.FPS
local live=label(f,"FPS atual: --",0,0,264,30)
local frame=label(f,"Tempo por quadro: --",0,33,264,28)
local low=label(f,"Minimo da sessao: --",0,61,264,28)
fpsToggle=button(f,"",0,96,264,32,function() s.fps=not s.fps;render() end)
local minimum=nil
button(f,"ZERAR ESTATISTICAS",0,134,264,32,function() minimum=nil;low.Text="Minimo da sessao: --" end)
local note=label(f,"Mede o desempenho real; nao promete aumento de FPS.",0,171,264,44)
note.TextWrapped=true;note.TextColor3=muted
local cfg=pages.CONFIG
compactToggle=button(cfg,"",0,0,264,32,function() s.compact=not s.compact;render() end)
opacityToggle=button(cfg,"",0,38,264,32,function() s.opacity=(s.opacity+.15);if s.opacity>.46 then s.opacity=0 end;render() end)
if Run:IsStudio() then
    shadowToggle=button(cfg,"",0,76,264,32,function()
        s.shadows=not s.shadows
        Lighting.GlobalShadows=not s.shadows and originalShadows or false
        render()
    end)
else
    local msg=label(cfg,"Ajustes de iluminacao: apenas Studio",0,76,264,32);msg.TextColor3=muted
end
button(cfg,"RESETAR CONFIGURACOES",0,114,264,32,function()
    s={on=false,style=1,color=1,size=12,gap=5,thickness=2,dot=false,fps=true,opacity=0,compact=false,shadows=false}
    if Run:IsStudio() then Lighting.GlobalShadows=originalShadows end
    render()
end)
button(cfg,"FECHAR E REMOVER MENU",0,152,264,34,function() gui:Destroy() end)
local help=label(cfg,"Arraste pelo titulo. LUCAS abre e fecha.",0,190,264,26);help.TextColor3=muted
local dragging=false
local start,origin,activeInput
local function clampPanel(x,y)
    local bounds=gui.AbsoluteSize
    local actual=panel.AbsoluteSize
    panel.Position=UDim2.fromOffset(math.clamp(x,0,math.max(0,bounds.X-actual.X)),math.clamp(y,0,math.max(0,bounds.Y-actual.Y)))
end
header.InputBegan:Connect(function(i)
    if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then
        dragging=true;start=i.Position;origin=panel.AbsolutePosition;activeInput=i
    end
end)
listen(UIS.InputChanged,function(i)
    if not dragging or not activeInput then return end
    if i~=activeInput and not (activeInput.UserInputType==Enum.UserInputType.MouseButton1 and i.UserInputType==Enum.UserInputType.MouseMovement) then return end
    local delta=i.Position-start
    clampPanel(origin.X+delta.X,origin.Y+delta.Y)
end)
listen(UIS.InputEnded,function(i) if i==activeInput then dragging=false;activeInput=nil end end)
listen(gui:GetPropertyChangedSignal("AbsoluteSize"),function() clampPanel(panel.Position.X.Offset,panel.Position.Y.Offset) end)
local elapsed,frames=0,0
listen(Run.RenderStepped,function(dt)
    elapsed=elapsed+dt;frames=frames+1
    if elapsed>=1 then
        local fps=math.floor(frames/elapsed+.5)
        local ms=elapsed/frames*1000
        minimum=minimum and math.min(minimum,fps) or fps
        fpsLabel.Text=string.format("%d FPS | %.1f ms",fps,ms)
        live.Text="FPS atual: "..fps
        frame.Text=string.format("Tempo por quadro: %.1f ms",ms)
        low.Text="Minimo da sessao: "..minimum
        elapsed=0;frames=0
    end
end)
gui.Destroying:Connect(function()
    for _,c in ipairs(connections) do c:Disconnect() end
    if Run:IsStudio() and s.shadows then Lighting.GlobalShadows=originalShadows end
end)
render()
clampPanel(12,50)
