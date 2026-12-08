-- SWILL v13.6 | AUTO TP TO ENEMY (каждые 0.1с) | + CFG
local P=game:GetService("Players")local R=game:GetService("RunService")local U=game:GetService("UserInputService")local L=game:GetService("Lighting")local S=game:GetService("Stats")local T=game:GetService("TweenService")local LP=P.LocalPlayer
local CAM=workspace.CurrentCamera
local aim,wall,esp,infj,spin,trig,night=true,true,true,false,false,false,0
local fovC=true
local sm=0.3
local fovS=120
local hbx="Head"
local spd=16
local jmp=50
local noclip,noFog,fpsB=false,false,false
local autoTp=false
local autoAcc=0
local dashCD=0
local spn,mOp,tOp,bind=100,false,false,nil
local con,dr,team,unl={},{},{},false
local cT=1
local oFog,oFX=nil,{}
local spdC={}
local K={aim=Enum.KeyCode.V,wall=Enum.KeyCode.H,esp=Enum.KeyCode.X,infj=Enum.KeyCode.C,spin=Enum.KeyCode.F,trig=Enum.KeyCode.G,noclip=Enum.KeyCode.M,dash=Enum.KeyCode.Q,tp=Enum.KeyCode.N,autoTp=Enum.KeyCode.Y,team=Enum.KeyCode.T,night=Enum.KeyCode.J,fovc=Enum.KeyCode.P}
local C={bg=Color3.fromRGB(12,12,16),bg2=Color3.fromRGB(18,18,24),row=Color3.fromRGB(28,28,36),rH=Color3.fromRGB(38,38,48),lt=Color3.fromRGB(22,22,30),acc=Color3.fromRGB(100,170,255),accD=Color3.fromRGB(50,100,180),grn=Color3.fromRGB(80,220,120),red=Color3.fromRGB(255,80,80),org=Color3.fromRGB(255,160,60),pur=Color3.fromRGB(190,120,255),cyn=Color3.fromRGB(80,220,220),txt=Color3.fromRGB(240,240,245),dim=Color3.fromRGB(130,130,140),str=Color3.fromRGB(50,50,65)}
local cp,ce,lR,lW,fc,ft,fps,pg,hue,wC={},{},0,0,0,0,60,0,0,{}
local function iT(p)if p==LP then return true end if not p or not p.Parent then return true end return team[p.Name]==true end
local function aL(c)if not c then return false end local h=c:FindFirstChildOfClass("Humanoid")return h and h.Health>0 end
local function rb()cp=P:GetPlayers()end
-- NOTIF
local nG=Instance.new("ScreenGui")nG.Parent=LP:WaitForChild("PlayerGui")nG.ResetOnSpawn=false nG.IgnoreGuiInset=true
local nF=Instance.new("Frame",nG)nF.Size=UDim2.new(0,280,0,300)nF.Position=UDim2.new(1,-300,0,130)nF.BackgroundTransparency=1
local nL=Instance.new("UIListLayout",nF)nL.Padding=UDim.new(0,6)
local function notif(t,c)
    c=c or C.acc
    local b=Instance.new("Frame",nF)b.Size=UDim2.new(1,0,0,36)b.BackgroundColor3=C.bg b.BorderSizePixel=0 b.BackgroundTransparency=0.1
    Instance.new("UICorner",b).CornerRadius=UDim.new(0,8)
    local s=Instance.new("UIStroke",b)s.Color=c s.Thickness=1.5
    local d=Instance.new("Frame",b)d.Size=UDim2.new(0,6,0,6)d.Position=UDim2.new(0,10,0.5,-3)d.BackgroundColor3=c d.BorderSizePixel=0
    Instance.new("UICorner",d).CornerRadius=UDim.new(1,0)
    local l=Instance.new("TextLabel",b)l.Size=UDim2.new(1,-30,1,0)l.Position=UDim2.new(0,24,0,0)l.BackgroundTransparency=1 l.Font=Enum.Font.GothamBold l.TextSize=12 l.TextColor3=C.txt l.TextXAlignment=Enum.TextXAlignment.Left l.Text=t
    b.Position=UDim2.new(1,50,0,0)
    T:Create(b,TweenInfo.new(0.3),{Position=UDim2.new(0,0,0,0)}):Play()
    task.delay(2.5,function()
        T:Create(b,TweenInfo.new(0.3),{Position=UDim2.new(1,50,0,0)}):Play()
        task.wait(0.35)b:Destroy()
    end)
end
-- WATERMARK
local wG=Instance.new("ScreenGui")wG.Parent=LP:WaitForChild("PlayerGui")wG.ResetOnSpawn=false wG.IgnoreGuiInset=true
local wF=Instance.new("Frame",wG)wF.Size=UDim2.new(0,250,0,40)wF.Position=UDim2.new(0,12,0,70)wF.BackgroundColor3=C.bg wF.BackgroundTransparency=.1 wF.BorderSizePixel=0
Instance.new("UICorner",wF).CornerRadius=UDim.new(0,10)
local wS=Instance.new("UIStroke",wF)wS.Color=C.acc wS.Thickness=1.5 wS.Transparency=.2
local wG2=Instance.new("UIGradient",wF)wG2.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,C.bg),ColorSequenceKeypoint.new(1,C.bg2)})wG2.Rotation=45
local wL=Instance.new("TextLabel",wF)wL.Size=UDim2.new(0,50,1,0)wL.BackgroundTransparency=1 wL.Font=Enum.Font.GothamBlack wL.TextSize=16 wL.TextColor3=C.acc wL.Text="SWILL"
local wD=Instance.new("Frame",wF)wD.Size=UDim2.new(0,1,.7,0)wD.Position=UDim2.new(0,52,.15,0)wD.BackgroundColor3=C.str wD.BorderSizePixel=0
local wI=Instance.new("TextLabel",wF)wI.Size=UDim2.new(1,-60,1,0)wI.Position=UDim2.new(0,56,0,0)wI.BackgroundTransparency=1 wI.Font=Enum.Font.GothamMedium wI.TextSize=11 wI.TextColor3=C.txt wI.TextXAlignment=Enum.TextXAlignment.Left wI.Text="loading..."
-- MENU
local sG=Instance.new("ScreenGui")sG.Parent=LP:WaitForChild("PlayerGui")sG.ResetOnSpawn=false sG.IgnoreGuiInset=true sG.Enabled=false
local mF=Instance.new("Frame",sG)mF.Size=UDim2.new(0,420,0,600)mF.Position=UDim2.new(.5,-210,.5,-300)mF.BackgroundColor3=C.bg mF.BackgroundTransparency=.05 mF.BorderSizePixel=0
Instance.new("UICorner",mF).CornerRadius=UDim.new(0,16)
local mS=Instance.new("UIStroke",mF)mS.Color=C.acc mS.Thickness=1.5 mS.Transparency=.4
local mG=Instance.new("UIGradient",mF)mG.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(15,15,22)),ColorSequenceKeypoint.new(1,Color3.fromRGB(10,10,16))})mG.Rotation=135
local tB=Instance.new("Frame",mF)tB.Size=UDim2.new(1,0,0,3)tB.BackgroundColor3=C.acc tB.BorderSizePixel=0
Instance.new("UICorner",tB).CornerRadius=UDim.new(0,16)
local tG=Instance.new("UIGradient",tB)tG.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,C.cyn),ColorSequenceKeypoint.new(.5,C.acc),ColorSequenceKeypoint.new(1,C.pur)})
local tT=Instance.new("TextLabel",mF)tT.Size=UDim2.new(1,-130,0,34)tT.Position=UDim2.new(0,20,0,14)tT.BackgroundTransparency=1 tT.Font=Enum.Font.GothamBlack tT.TextSize=20 tT.TextColor3=C.acc tT.TextXAlignment=Enum.TextXAlignment.Left tT.Text="SWILL"
local vT=Instance.new("TextLabel",mF)vT.Size=UDim2.new(0,60,0,16)vT.Position=UDim2.new(1,-80,0,22)vT.BackgroundTransparency=1 vT.Font=Enum.Font.GothamBold vT.TextSize=11 vT.TextColor3=C.dim vT.TextXAlignment=Enum.TextXAlignment.Right vT.Text="v13.6"
local mB=Instance.new("TextButton",mF)mB.Size=UDim2.new(0,24,0,24)mB.Position=UDim2.new(1,-56,0,18)mB.BackgroundColor3=C.lt mB.BorderSizePixel=0 mB.Font=Enum.Font.GothamBold mB.TextSize=14 mB.TextColor3=C.dim mB.Text="−"
Instance.new("UICorner",mB).CornerRadius=UDim.new(0,6)
local drg,dS,dP=false,nil,nil
local tD=Instance.new("TextButton",mF)tD.Size=UDim2.new(1,-80,0,50)tD.Position=UDim2.new(0,0,0,0)tD.BackgroundTransparency=1 tD.Text=""
tD.InputBegan:Connect(function(i)if i.UserInputType==Enum.UserInputType.MouseButton1 then drg=true dS=i.Position dP=mF.Position end end)
U.InputChanged:Connect(function(i)if drg and i.UserInputType==Enum.UserInputType.MouseMovement then local d=i.Position-dS mF.Position=UDim2.new(dP.X.Scale,dP.X.Offset+d.X,dP.Y.Scale,dP.Y.Offset+d.Y) end end)
U.InputEnded:Connect(function(i)if i.UserInputType==Enum.UserInputType.MouseButton1 then drg=false end end)
local tBar=Instance.new("Frame",mF)tBar.Size=UDim2.new(1,-30,0,34)tBar.Position=UDim2.new(0,15,0,56)tBar.BackgroundTransparency=1
local tLay=Instance.new("UIListLayout",tBar)tLay.FillDirection=Enum.FillDirection.Horizontal tLay.Padding=UDim.new(0,6)
local tN={"AIM","VISUAL","MOVE","MISC","CFG"}
local tBtns={}
local dV=Instance.new("Frame",mF)dV.Size=UDim2.new(1,-30,0,1)dV.Position=UDim2.new(0,15,0,98)dV.BackgroundColor3=C.str dV.BorderSizePixel=0
local cont=Instance.new("Frame",mF)cont.Size=UDim2.new(1,-30,1,-110)cont.Position=UDim2.new(0,15,0,104)cont.BackgroundTransparency=1
local mz=false
mB.MouseButton1Click:Connect(function()
    mz=not mz
    if mz then mF.Size=UDim2.new(0,420,0,44)cont.Visible=false tBar.Visible=false dV.Visible=false mB.Text="+"
    else mF.Size=UDim2.new(0,420,0,600)cont.Visible=true tBar.Visible=true dV.Visible=true mB.Text="−" end
end)
local pages={}
for i=1,#tN do
    local p=Instance.new("ScrollingFrame",cont)p.Size=UDim2.new(1,0,1,0)p.BackgroundTransparency=1 p.BorderSizePixel=0 p.ScrollBarThickness=4 p.ScrollBarImageColor3=C.accD p.CanvasSize=UDim2.new()p.AutomaticCanvasSize=Enum.AutomaticSize.Y p.Visible=(i==1)
    local l=Instance.new("UIListLayout",p)l.Padding=UDim.new(0,6)
    table.insert(pages,p)
end
local function setTab(n)
    cT=n
    for i,b in ipairs(tBtns)do
        if i==n then T:Create(b,TweenInfo.new(.15),{BackgroundColor3=C.acc,TextColor3=C.bg}):Play()
        else T:Create(b,TweenInfo.new(.15),{BackgroundColor3=C.lt,TextColor3=C.dim}):Play()end
    end
    for i,p in ipairs(pages)do p.Visible=(i==n)end
end
for i,n in ipairs(tN)do
    local b=Instance.new("TextButton",tBar)b.Size=UDim2.new(0,72,1,0)b.BackgroundColor3=(i==1)and C.acc or C.lt b.BorderSizePixel=0 b.Font=Enum.Font.GothamBold b.TextSize=12 b.TextColor3=(i==1)and C.bg or C.dim b.Text=n
    Instance.new("UICorner",b).CornerRadius=UDim.new(0,8)
    b.MouseButton1Click:Connect(function()setTab(i)end)
    b.MouseEnter:Connect(function()if cT~=i then T:Create(b,TweenInfo.new(.15),{BackgroundColor3=C.rH}):Play()end end)
    b.MouseLeave:Connect(function()if cT~=i then T:Create(b,TweenInfo.new(.15),{BackgroundColor3=C.lt}):Play()end end)
    table.insert(tBtns,b)
end
local btns={}
local function mkBtn(pI,n,t,o,cb)
    local p=pages[pI]
    local r=Instance.new("Frame",p)r.Size=UDim2.new(1,0,0,42)r.BackgroundTransparency=1 r.LayoutOrder=o
    local b=Instance.new("TextButton",r)b.Size=UDim2.new(1,-74,1,0)b.BackgroundColor3=C.row b.BorderSizePixel=0 b.Font=Enum.Font.GothamBold b.TextSize=13 b.TextColor3=C.txt b.TextXAlignment=Enum.TextXAlignment.Left b.Text="   "..t
    Instance.new("UICorner",b).CornerRadius=UDim.new(0,8)
    local s=Instance.new("UIStroke",b)s.Color=C.str s.Thickness=1
    local bb=Instance.new("TextButton",r)bb.Size=UDim2.new(0,66,1,0)bb.Position=UDim2.new(1,-66,0,0)bb.BackgroundColor3=C.lt bb.BorderSizePixel=0 bb.Font=Enum.Font.GothamBold bb.TextSize=12 bb.TextColor3=C.dim bb.Text=K[n]and K[n].Name or "?"
    Instance.new("UICorner",bb).CornerRadius=UDim.new(0,8)
    local bs=Instance.new("UIStroke",bb)bs.Color=C.str bs.Thickness=1
    b.MouseButton1Click:Connect(cb)
    b.MouseEnter:Connect(function()T:Create(b,TweenInfo.new(.15),{BackgroundColor3=C.rH}):Play()end)
    b.MouseLeave:Connect(function()T:Create(b,TweenInfo.new(.15),{BackgroundColor3=C.row}):Play()end)
    bb.MouseButton1Click:Connect(function()bind=n bb.Text="..." bb.TextColor3=C.org end)
    btns[n]={btn=b,str=s,bind=bb}
end
local function mkInp(pI,lb,o,df,cb)
    local p=pages[pI]
    local r=Instance.new("Frame",p)r.Size=UDim2.new(1,0,0,42)r.BackgroundTransparency=1 r.LayoutOrder=o
    local l=Instance.new("TextLabel",r)l.Size=UDim2.new(0,150,1,0)l.Position=UDim2.new(0,15,0,0)l.BackgroundTransparency=1 l.Font=Enum.Font.GothamBold l.TextSize=13 l.TextColor3=C.txt l.TextXAlignment=Enum.TextXAlignment.Left l.Text=lb
    local b=Instance.new("TextBox",r)b.Size=UDim2.new(0,120,1,0)b.Position=UDim2.new(1,-120,0,0)b.BackgroundColor3=C.lt b.BorderSizePixel=0 b.Font=Enum.Font.GothamBold b.TextSize=13 b.TextColor3=C.txt b.ClearTextOnFocus=false b.Text=tostring(df)
    Instance.new("UICorner",b).CornerRadius=UDim.new(0,8)
    local s=Instance.new("UIStroke",b)s.Color=C.str s.Thickness=1
    b.FocusLost:Connect(function(e)if e then local v=tonumber(b.Text)if v then cb(v)end end end)
    btns["inp_"..lb]={btn=b,str=s}
end
local function mkTxt(pI,lb,o,df,cb)
    local p=pages[pI]
    local r=Instance.new("Frame",p)r.Size=UDim2.new(1,0,0,42)r.BackgroundTransparency=1 r.LayoutOrder=o
    local l=Instance.new("TextLabel",r)l.Size=UDim2.new(0,150,1,0)l.Position=UDim2.new(0,15,0,0)l.BackgroundTransparency=1 l.Font=Enum.Font.GothamBold l.TextSize=13 l.TextColor3=C.txt l.TextXAlignment=Enum.TextXAlignment.Left l.Text=lb
    local b=Instance.new("TextBox",r)b.Size=UDim2.new(0,180,1,0)b.Position=UDim2.new(1,-180,0,0)b.BackgroundColor3=C.lt b.BorderSizePixel=0 b.Font=Enum.Font.GothamBold b.TextSize=13 b.TextColor3=C.txt b.ClearTextOnFocus=false b.Text=tostring(df)
    Instance.new("UICorner",b).CornerRadius=UDim.new(0,8)
    local s=Instance.new("UIStroke",b)s.Color=C.str s.Thickness=1
    b.FocusLost:Connect(function(e)if e then cb(b.Text)end end)
    btns["txt_"..lb]={btn=b,str=s}
end
local function mkUnl(pI,t,o,cb)
    local p=pages[pI]
    local r=Instance.new("Frame",p)r.Size=UDim2.new(1,0,0,44)r.BackgroundTransparency=1 r.LayoutOrder=o
    local b=Instance.new("TextButton",r)b.Size=UDim2.new(1,0,1,0)b.BackgroundColor3=Color3.fromRGB(160,35,35)b.BorderSizePixel=0 b.Font=Enum.Font.GothamBlack b.TextSize=14 b.TextColor3=Color3.new(1,1,1)b.Text=t
    Instance.new("UICorner",b).CornerRadius=UDim.new(0,8)
    local s=Instance.new("UIStroke",b)s.Color=Color3.fromRGB(255,80,80)s.Thickness=1.5 s.Transparency=.3
    b.MouseButton1Click:Connect(cb)
    b.MouseEnter:Connect(function()T:Create(b,TweenInfo.new(.15),{BackgroundColor3=Color3.fromRGB(200,45,45)}):Play()end)
    b.MouseLeave:Connect(function()T:Create(b,TweenInfo.new(.15),{BackgroundColor3=Color3.fromRGB(160,35,35)}):Play()end)
    btns["unl"]={btn=b,str=s}
end
local function mkCfg(pI,t,o,col,cb)
    local p=pages[pI]
    local r=Instance.new("Frame",p)r.Size=UDim2.new(1,0,0,44)r.BackgroundTransparency=1 r.LayoutOrder=o
    local b=Instance.new("TextButton",r)b.Size=UDim2.new(1,0,1,0)b.BackgroundColor3=col b.BorderSizePixel=0 b.Font=Enum.Font.GothamBlack b.TextSize=14 b.TextColor3=Color3.new(1,1,1)b.Text=t
    Instance.new("UICorner",b).CornerRadius=UDim.new(0,8)
    local s=Instance.new("UIStroke",b)s.Color=col:Lerp(Color3.new(1,1,1),0.4)s.Thickness=1.5 s.Transparency=.3
    b.MouseButton1Click:Connect(cb)
    b.MouseEnter:Connect(function()T:Create(b,TweenInfo.new(.15),{BackgroundColor3=col:Lerp(Color3.new(1,1,1),0.15)}):Play()end)
    b.MouseLeave:Connect(function()T:Create(b,TweenInfo.new(.15),{BackgroundColor3=col}):Play()end)
end
local function setS(n,e,oc,lb)
    local x=btns[n]if not x then return end
    local c=e and(oc or C.grn)or C.red
    T:Create(x.btn,TweenInfo.new(.15),{BackgroundColor3=e and Color3.fromRGB(28,50,35)or C.row}):Play()
    T:Create(x.btn,TweenInfo.new(.15),{TextColor3=c}):Play()
    x.str.Color=c x.str.Transparency=.5
    if lb then x.btn.Text="   "..lb end
end
-- LIGHTING
local ls=nil
local aFX={}
local pO={}
local function clrFX()for _,v in ipairs(aFX)do pcall(function()v:Destroy()end)end aFX={}end
local function addFX(c,p)local f=Instance.new(c)for k,v in pairs(p)do f[k]=v end f.Parent=L table.insert(aFX,f)return f end
local function savL()if ls then return end ls={L.Brightness,L.ClockTime,L.GeographicLatitude,L.Ambient,L.OutdoorAmbient,L.FogEnd,L.FogStart,L.FogColor,L.GlobalShadows,L.EnvironmentDiffuseScale,L.EnvironmentSpecularScale,L.ExposureCompensation,L.ColorShift_Top,L.ColorShift_Bottom}end
local function rM()for p,d in pairs(pO)do if p and p.Parent then pcall(function()p.Material=d[1]p.Color=d[2]end)end end end
local function rstL()if not ls then return end L.Brightness=ls[1]L.ClockTime=ls[2]L.GeographicLatitude=ls[3]L.Ambient=ls[4]L.OutdoorAmbient=ls[5]L.FogEnd=ls[6]L.FogStart=ls[7]L.FogColor=ls[8]L.GlobalShadows=ls[9]L.EnvironmentDiffuseScale=ls[10]L.EnvironmentSpecularScale=ls[11]L.ExposureCompensation=ls[12]L.ColorShift_Top=ls[13]L.ColorShift_Bottom=ls[14]clrFX()rM()end
local function bA()L.GeographicLatitude=0 L.GlobalShadows=true end
local function sPO()if next(pO)then return end for _,v in ipairs(workspace:GetDescendants())do if v:IsA("BasePart")then pO[v]={v.Material,v.Color}end end end
local function aM(m,c,sN)
    sPO()
    for _,v in ipairs(workspace:GetDescendants())do
        if v:IsA("BasePart")then
            local ic=false
            for _,p in ipairs(P:GetPlayers())do if p.Character and v:IsDescendantOf(p.Character)then ic=true break end end
            if not ic then pcall(function()if sN and v.Material==Enum.Material.Neon then return end v.Material=m v.Color=c end)end
        end
    end
end
local TP={
    [1]={"DAY",function()bA()L.Brightness=1.5 L.ClockTime=14 L.Ambient=Color3.fromRGB(50,50,55)L.OutdoorAmbient=Color3.fromRGB(110,110,120)L.FogEnd=1e5 L.FogStart=0 L.FogColor=Color3.fromRGB(180,190,210)L.EnvironmentDiffuseScale=0.8 L.EnvironmentSpecularScale=0.8 L.ExposureCompensation=-0.1 L.ColorShift_Top=Color3.new()L.ColorShift_Bottom=Color3.new()aM(Enum.Material.Concrete,Color3.fromRGB(180,180,185))addFX("BloomEffect",{Intensity=0.4,Size=20,Threshold=1.2})addFX("ColorCorrectionEffect",{Brightness=-0.05,Contrast=0.25,Saturation=0.2,TintColor=Color3.fromRGB(240,245,255)})end},
    [2]={"EVENING",function()bA()L.Brightness=1.2 L.ClockTime=17.5 L.Ambient=Color3.fromRGB(70,50,45)L.OutdoorAmbient=Color3.fromRGB(150,100,70)L.FogEnd=700 L.FogStart=100 L.FogColor=Color3.fromRGB(220,130,90)L.EnvironmentDiffuseScale=0.6 L.EnvironmentSpecularScale=0.7 L.ExposureCompensation=-0.1 L.ColorShift_Top=Color3.fromRGB(70,30,10)L.ColorShift_Bottom=Color3.fromRGB(25,8,3)aM(Enum.Material.Marble,Color3.fromRGB(200,160,130))addFX("BloomEffect",{Intensity=0.7,Size=28,Threshold=1.1})addFX("ColorCorrectionEffect",{Brightness=-0.05,Contrast=0.35,Saturation=0.35,TintColor=Color3.fromRGB(255,210,180)})addFX("SunRaysEffect",{Intensity=0.1,Spread=0.9})end},
    [3]={"LATE EVE",function()bA()L.Brightness=0.8 L.ClockTime=19.5 L.Ambient=Color3.fromRGB(40,38,60)L.OutdoorAmbient=Color3.fromRGB(70,60,110)L.FogEnd=450 L.FogStart=70 L.FogColor=Color3.fromRGB(80,65,120)L.EnvironmentDiffuseScale=0.4 L.EnvironmentSpecularScale=0.5 L.ExposureCompensation=-0.1 L.ColorShift_Top=Color3.fromRGB(35,18,60)L.ColorShift_Bottom=Color3.fromRGB(12,5,22)aM(Enum.Material.Marble,Color3.fromRGB(140,125,170))addFX("BloomEffect",{Intensity=0.9,Size=32,Threshold=1})addFX("ColorCorrectionEffect",{Brightness=-0.05,Contrast=0.4,Saturation=0.35,TintColor=Color3.fromRGB(190,175,240)})end},
    [4]={"MORNING",function()bA()L.Brightness=1.5 L.ClockTime=7 L.Ambient=Color3.fromRGB(90,80,70)L.OutdoorAmbient=Color3.fromRGB(160,150,130)L.FogEnd=1000 L.FogStart=150 L.FogColor=Color3.fromRGB(240,220,200)L.EnvironmentDiffuseScale=0.8 L.EnvironmentSpecularScale=0.85 L.ExposureCompensation=-0.1 L.ColorShift_Top=Color3.fromRGB(80,50,15)L.ColorShift_Bottom=Color3.fromRGB(30,20,8)aM(Enum.Material.Sand,Color3.fromRGB(210,190,160))addFX("BloomEffect",{Intensity=0.5,Size=24,Threshold=1.15})addFX("ColorCorrectionEffect",{Brightness=-0.05,Contrast=0.25,Saturation=0.2,TintColor=Color3.fromRGB(255,235,215)})addFX("SunRaysEffect",{Intensity=0.12,Spread=0.8})end},
    [5]={"NIGHT v1",function()bA()L.Brightness=1 L.ClockTime=0 L.Ambient=Color3.fromRGB(70,75,105)L.OutdoorAmbient=Color3.fromRGB(85,90,130)L.FogEnd=400 L.FogStart=80 L.FogColor=Color3.fromRGB(100,110,150)L.EnvironmentDiffuseScale=0.5 L.EnvironmentSpecularScale=0.5 L.ExposureCompensation=0 L.ColorShift_Top=Color3.fromRGB(20,25,60)L.ColorShift_Bottom=Color3.fromRGB(10,15,35)aM(Enum.Material.Marble,Color3.fromRGB(120,140,180))addFX("BloomEffect",{Intensity=0.6,Size=24,Threshold=1.1})addFX("ColorCorrectionEffect",{Brightness=0.05,Contrast=0.3,Saturation=0.3,TintColor=Color3.fromRGB(180,200,255)})end},
    [6]={"DAWN",function()bA()L.Brightness=1.4 L.ClockTime=5.5 L.Ambient=Color3.fromRGB(90,80,110)L.OutdoorAmbient=Color3.fromRGB(180,150,180)L.FogEnd=900 L.FogStart=120 L.FogColor=Color3.fromRGB(240,180,200)L.EnvironmentDiffuseScale=0.7 L.EnvironmentSpecularScale=0.75 L.ExposureCompensation=-0.1 L.ColorShift_Top=Color3.fromRGB(100,50,90)L.ColorShift_Bottom=Color3.fromRGB(50,30,70)aM(Enum.Material.Marble,Color3.fromRGB(230,200,215))addFX("BloomEffect",{Intensity=0.7,Size=28,Threshold=1.05})addFX("ColorCorrectionEffect",{Brightness=-0.05,Contrast=0.35,Saturation=0.4,TintColor=Color3.fromRGB(255,190,220)})addFX("SunRaysEffect",{Intensity=0.15,Spread=0.85})end},
}
local function cyT()
    night=night+1
    if night>6 then night=0 end
    if night==0 then rstL()setS("night",false,C.cyn,"TIME: OFF")
    else if ls then rM()end savL()clrFX()TP[night][2]()setS("night",true,C.cyn,"TIME: "..TP[night][1])end
end
-- FOV
local fovD=Drawing.new("Circle")fovD.Thickness=1.5 fovD.Color=Color3.fromRGB(255,255,255)fovD.Transparency=0.8 fovD.Filled=false fovD.NumSides=64 fovD.Visible=false fovD.ZIndex=5
local function upFov()
    if not fovC then fovD.Visible=false return end
    if not CAM then fovD.Visible=false return end
    local vp=CAM.ViewportSize
    local hA=math.rad(math.min(fovS,179)/2)
    local hC=math.rad(CAM.FieldOfView/2)
    local r=math.tan(hA)/math.tan(hC)*(vp.Y/2)
    local mR=vp.Y*0.49
    if r>mR then r=mR end
    if r<5 then r=5 end
    fovD.Position=Vector2.new(vp.X/2,vp.Y/2)fovD.Radius=r fovD.Visible=true
end
-- SPEED HOOK
local function applySpd()
    for _,c in ipairs(spdC)do pcall(function()c:Disconnect()end)end
    spdC={}
    local c=LP.Character if not c then return end
    local h=c:FindFirstChildOfClass("Humanoid")if not h then return end
    local hr=c:FindFirstChild("HumanoidRootPart")if not hr then return end
    h.JumpPower=jmp
    h.UseJumpPower=true
    h.WalkSpeed=16
    table.insert(spdC,h:GetPropertyChangedSignal("JumpPower"):Connect(function()if h.JumpPower~=jmp then h.JumpPower=jmp end end))
    table.insert(spdC,h:GetPropertyChangedSignal("WalkSpeed"):Connect(function()if h.WalkSpeed~=16 and not h.PlatformStand then h.WalkSpeed=16 end end))
    if spd<=16 then return end
    local bv=nil
    table.insert(spdC,R.Heartbeat:Connect(function()
        if not hr or not hr.Parent or not h or not h.Parent then return end
        local dir=h.MoveDirection
        if dir.Magnitude>0 then
            if not bv or not bv.Parent then
                bv=Instance.new("BodyVelocity")
                bv.MaxForce=Vector3.new(9e9,0,9e9)
                bv.P=1250
                bv.Parent=hr
            end
            bv.Velocity=Vector3.new(dir.X*spd,0,dir.Z*spd)
        else
            if bv then bv:Destroy() bv=nil end
            local v=hr.AssemblyLinearVelocity
            hr.AssemblyLinearVelocity=Vector3.new(0,v.Y,0)
        end
    end))
end
local function applyNoclip()
    local c=LP.Character
    if not c then return end
    for _,p in ipairs(c:GetDescendants())do
        if p:IsA("BasePart") then p.CanCollide=false end
    end
end
local function applyAll()
    task.wait(0.5)
    applySpd()
    if noclip then applyNoclip() end
    local sB=btns["inp_SPEED:"] and btns["inp_SPEED:"].btn
    if sB then sB.Text=tostring(spd) end
    local jB=btns["inp_JUMP:"] and btns["inp_JUMP:"].btn
    if jB then jB.Text=tostring(jmp) end
end
LP.CharacterAdded:Connect(applyAll)
if LP.Character then task.spawn(applyAll) end
-- AUTO TP LOOP (каждые 0.1с)
con.autoTp=R.Heartbeat:Connect(function(dt)
    if not autoTp then return end
    autoAcc=autoAcc+dt
    if autoAcc<0.01 then return end
    autoAcc=0
    local targets={}
    for _,p in ipairs(cp)do
        if p~=LP and not iT(p)then
            local c=p.Character
            if c then
                local h=c:FindFirstChildOfClass("Humanoid")
                local hr=c:FindFirstChild("HumanoidRootPart")
                if h and h.Health>0 and hr then
                    targets[#targets+1]={hr=hr}
                end
            end
        end
    end
    if #targets==0 then return end
    local t=targets[math.random(1,#targets)]
    local mc=LP.Character if not mc then return end
    local mh=mc:FindFirstChild("HumanoidRootPart")if not mh then return end
    local cf=t.hr.CFrame
    pcall(function()
        mh.CFrame=CFrame.new(t.hr.Position+cf.LookVector*-3+Vector3.new(0,.5,0),t.hr.Position)
    end)
end)
-- TOGGLES
local function tAim()aim=not aim setS("aim",aim,nil,"AIM: "..(aim and"ON"or"OFF"))notif("AIM: "..(aim and"ON"or"OFF"),aim and C.grn or C.red)end
local function tWall()wall=not wall setS("wall",wall,nil,"WALLCHECK: "..(wall and"ON"or"OFF"))notif("WALL: "..(wall and"ON"or"OFF"),wall and C.grn or C.red)end
local function tEsp()esp=not esp if not esp then for _,d in pairs(dr)do d.box.Visible=false d.name.Visible=false d.hp.Visible=false d.dist.Visible=false end end setS("esp",esp,nil,"ESP: "..(esp and"ON"or"OFF"))notif("ESP: "..(esp and"ON"or"OFF"),esp and C.grn or C.red)end
local function tInf()infj=not infj setS("infj",infj,nil,"INF JUMP: "..(infj and"ON"or"OFF"))notif("INFJ: "..(infj and"ON"or"OFF"),infj and C.grn or C.red)end
local function tSpin()spin=not spin setS("spin",spin,C.pur,"SPINBOT: "..(spin and"ON"or"OFF"))notif("SPIN: "..(spin and"ON"or"OFF"),C.pur)end
local function tTrig()trig=not trig setS("trig",trig,C.org,"TRIGGER: "..(trig and"ON"or"OFF"))notif("TRIG: "..(trig and"ON"or"OFF"),trig and C.grn or C.red)end
local function tFovC()fovC=not fovC setS("fovc",fovC,C.cyn,"FOV: "..(fovC and"ON"or"OFF"))notif("FOV: "..(fovC and"ON"or"OFF"),C.cyn)end
local function tNoclip()
    noclip=not noclip
    setS("noclip",noclip,C.cyn,"NOCLIP: "..(noclip and"ON"or"OFF"))
    notif("NOCLIP: "..(noclip and"ON"or"OFF"),C.cyn)
    if noclip then applyNoclip()
    else
        local c=LP.Character
        if c then
            for _,p in ipairs(c:GetDescendants())do
                if p:IsA("BasePart") then p.CanCollide=true end
            end
        end
    end
end
local function tAutoTp()
    autoTp=not autoTp
    setS("autoTp",autoTp,C.org,"AUTO TP: "..(autoTp and"ON"or"OFF"))
    notif("AUTO TP: "..(autoTp and"ON"or"OFF"),autoTp and C.grn or C.red)
end
local function tNoFog()
    noFog=not noFog
    if noFog then oFog={L.FogStart,L.FogEnd}L.FogStart=0 L.FogEnd=1e9
    else if oFog then L.FogStart=oFog[1]L.FogEnd=oFog[2]end end
    setS("nofog",noFog,C.cyn,"NO FOG: "..(noFog and"ON"or"OFF"))notif("NO FOG: "..(noFog and"ON"or"OFF"),noFog and C.grn or C.red)
end
local function tFps()
    fpsB=not fpsB
    if fpsB then
        for _,v in ipairs(L:GetChildren())do if v:IsA("PostEffect") then oFX[v]={v.Enabled}v.Enabled=false end end
        L.GlobalShadows=false
    else
        for v,d in pairs(oFX)do if v and v.Parent then v.Enabled=d[1]end end
        L.GlobalShadows=true oFX={}
    end
    setS("fps",fpsB,C.cyn,"FPS BOOST: "..(fpsB and"ON"or"OFF"))notif("FPS: "..(fpsB and"ON"or"OFF"),fpsB and C.grn or C.red)
end
local function doRej()notif("Rejoin 3 сек...",C.org)task.wait(3)game:GetService("TeleportService"):Teleport(game.PlaceId,LP)end
local function doDash()
    if tick()-dashCD<3 then return end
    local c=LP.Character if not c then return end
    local h=c:FindFirstChild("HumanoidRootPart")if not h then return end
    local hum=c:FindFirstChildOfClass("Humanoid")if not hum then return end
    dashCD=tick()
    local dir=hum.MoveDirection
    if dir.Magnitude<0.1 then dir=h.CFrame.LookVector end
    local bv=Instance.new("BodyVelocity")bv.MaxForce=Vector3.new(9e9,9e9,9e9)bv.Velocity=dir.Unit*150 bv.Parent=h
    task.wait(0.2)bv:Destroy()
end
local hbM={"Head","Torso","Nearest","Random"}
local hbI=1
local function cycHb()
    hbI=hbI+1
    if hbI>#hbM then hbI=1 end
    hbx=hbM[hbI]
    setS("hb",true,C.org,"HITBOX: "..hbx)
    notif("HITBOX: "..hbx,C.org)
end
-- BUTTONS
mkBtn(1,"aim","AIM: ON",1,tAim)
mkBtn(1,"wall","WALLCHECK: ON",2,tWall)
mkBtn(1,"trig","TRIGGER: OFF",3,tTrig)
mkBtn(1,"fovc","FOV: ON",4,tFovC)
mkInp(1,"SMOOTH:",5,sm,function(v)if v>=0 and v<=1 then sm=v notif("SM: "..v,C.cyn)end end)
mkInp(1,"FOV SIZE:",6,fovS,function(v)if v>=10 and v<=360 then fovS=v notif("FOV: "..v,C.cyn)end end)
mkBtn(1,"hb","HITBOX: Head",7,cycHb)
mkBtn(2,"esp","ESP: ON",1,tEsp)
mkBtn(2,"night","TIME: OFF",2,cyT)
mkBtn(3,"infj","INF JUMP: OFF",1,tInf)
mkBtn(3,"spin","SPINBOT: OFF",2,tSpin)
mkBtn(3,"noclip","NOCLIP: OFF",3,tNoclip)
mkBtn(3,"dash","DASH (Q)",4,function()doDash()end)
mkInp(3,"SPEED:",5,spd,function(v)if v>=0 and v<=500 then spd=v notif("SPD: "..v,C.cyn)applySpd()end end)
mkInp(3,"JUMP:",6,jmp,function(v)if v>=0 and v<=500 then jmp=v notif("JMP: "..v,C.cyn)applySpd()end end)
mkBtn(4,"nofog","NO FOG: OFF",1,tNoFog)
mkBtn(4,"fps","FPS BOOST: OFF",2,tFps)
mkBtn(4,"tp","TP TO ENEMY",3,function()tpR()end)
mkBtn(4,"autoTp","AUTO TP: OFF",4,tAutoTp)
mkBtn(4,"team","TEAM SELECT",5,function()tglTeam()end)
mkBtn(4,"rej","REJOIN",6,doRej)
setS("aim",true)setS("wall",true)setS("esp",true)setS("infj",false)setS("spin",false,C.pur)setS("trig",false,C.org)setS("fovc",true,C.cyn)setS("night",false,C.cyn,"TIME: OFF")setS("noclip",false,C.cyn,"NOCLIP: OFF")setS("nofog",false,C.cyn,"NO FOG: OFF")setS("fps",false,C.cyn,"FPS BOOST: OFF")setS("hb",true,C.org,"HITBOX: Head")setS("autoTp",false,C.org,"AUTO TP: OFF")

-- =========================================================
-- CFG SYSTEM (добавлено, основной код не тронут)
-- =========================================================
local CFG_NAME="default"
local function serialize()
    local t={}
    t[#t+1]="aim="..tostring(aim)
    t[#t+1]="wall="..tostring(wall)
    t[#t+1]="esp="..tostring(esp)
    t[#t+1]="infj="..tostring(infj)
    t[#t+1]="spin="..tostring(spin)
    t[#t+1]="trig="..tostring(trig)
    t[#t+1]="fovC="..tostring(fovC)
    t[#t+1]="noclip="..tostring(noclip)
    t[#t+1]="noFog="..tostring(noFog)
    t[#t+1]="fpsB="..tostring(fpsB)
    t[#t+1]="sm="..tostring(sm)
    t[#t+1]="fovS="..tostring(fovS)
    t[#t+1]="spd="..tostring(spd)
    t[#t+1]="jmp="..tostring(jmp)
    t[#t+1]="hbx="..tostring(hbx)
    t[#t+1]="night="..tostring(night)
    for n,k in pairs(K)do t[#t+1]="bind_"..n.."="..k.Name end
    local tl={}
    for name,v in pairs(team)do if v then tl[#tl+1]=name end end
    t[#t+1]="team="..table.concat(tl,",")
    return table.concat(t,"\n")
end
local function splitStr(s,sep)
    local out={}
    for part in string.gmatch(s,"[^"..sep.."]+")do out[#out+1]=part end
    return out
end
local function deserialize(data)
    local cfg={}
    for line in string.gmatch(data,"[^\n]+")do
        local k,v=string.match(line,"^([%w_]+)=(.*)$")
        if k then cfg[k]=v end
    end
    local function b(v)if v=="true" then return true end return false end
    local function n(v,d)local x=tonumber(v)if x then return x end return d end
    if cfg.aim then aim=b(cfg.aim)end
    if cfg.wall then wall=b(cfg.wall)end
    if cfg.esp then esp=b(cfg.esp)end
    if cfg.infj then infj=b(cfg.infj)end
    if cfg.spin then spin=b(cfg.spin)end
    if cfg.trig then trig=b(cfg.trig)end
    if cfg.fovC then fovC=b(cfg.fovC)end
    if cfg.noclip then noclip=b(cfg.noclip)end
    if cfg.noFog then noFog=b(cfg.noFog)end
    if cfg.fpsB then fpsB=b(cfg.fpsB)end
    if cfg.sm then sm=n(cfg.sm,0.3)end
    if cfg.fovS then fovS=n(cfg.fovS,120)end
    if cfg.spd then spd=n(cfg.spd,16)end
    if cfg.jmp then jmp=n(cfg.jmp,50)end
    if cfg.hbx then hbx=cfg.hbx end
    if cfg.night then night=n(cfg.night,0)end
    for n2,k in pairs(K)do
        local v=cfg["bind_"..n2]
        if v then local ok,key=pcall(function()return Enum.KeyCode[v]end)if ok and key then K[n2]=key end end
    end
    if cfg.team then for _,name in ipairs(splitStr(cfg.team,","))do if name~="" then team[name]=true end end end
    local aS="AIM: OFF" if aim then aS="AIM: ON" end setS("aim",aim,nil,aS)
    local wS="WALLCHECK: OFF" if wall then wS="WALLCHECK: ON" end setS("wall",wall,nil,wS)
    local eS="ESP: OFF" if esp then eS="ESP: ON" end setS("esp",esp,nil,eS)
    local iS="INF JUMP: OFF" if infj then iS="INF JUMP: ON" end setS("infj",infj,nil,iS)
    local sS="SPINBOT: OFF" if spin then sS="SPINBOT: ON" end setS("spin",spin,C.pur,sS)
    local tS="TRIGGER: OFF" if trig then tS="TRIGGER: ON" end setS("trig",trig,C.org,tS)
    local fS="FOV: OFF" if fovC then fS="FOV: ON" end setS("fovc",fovC,C.cyn,fS)
    local nS="NOCLIP: OFF" if noclip then nS="NOCLIP: ON" end setS("noclip",noclip,C.cyn,nS)
    local nfS="NO FOG: OFF" if noFog then nfS="NO FOG: ON" end setS("nofog",noFog,C.cyn,nfS)
    local fpS="FPS BOOST: OFF" if fpsB then fpS="FPS BOOST: ON" end setS("fps",fpsB,C.cyn,fpS)
    setS("hb",true,C.org,"HITBOX: "..hbx)
    if btns["inp_SPEED:"]then btns["inp_SPEED:"].btn.Text=tostring(spd)end
    if btns["inp_JUMP:"]then btns["inp_JUMP:"].btn.Text=tostring(jmp)end
    if btns["inp_SMOOTH:"]then btns["inp_SMOOTH:"].btn.Text=tostring(sm)end
    if btns["inp_FOV SIZE:"]then btns["inp_FOV SIZE:"].btn.Text=tostring(fovS)end
    for n2,x in pairs(btns)do if x.bind then local kb=K[n2]if kb then x.bind.Text=kb.Name else x.bind.Text="?" end end end
    applySpd()
    if noclip then applyNoclip()end
    if noFog then L.FogStart=0 L.FogEnd=1e9 end
end
local function cfgSave()
    local data=serialize()
    local fn=CFG_NAME..".cfg"
    local ok=pcall(function()
        if writefile then writefile(fn,data)
        else local ds=game:GetService("DataStoreService"):GetDataStore("SWILL_CFG")ds:SetAsync(LP.UserId.."_"..CFG_NAME,data)end
    end)
    if ok then notif("SAVED: "..fn,C.grn)else notif("SAVE FAIL",C.red)end
end
local function cfgLoad()
    local fn=CFG_NAME..".cfg"
    local data=nil
    local ok=pcall(function()
        if readfile then data=readfile(fn)
        else local ds=game:GetService("DataStoreService"):GetDataStore("SWILL_CFG")data=ds:GetAsync(LP.UserId.."_"..CFG_NAME)end
    end)
    if ok and data then
        local ok2=pcall(function()deserialize(data)end)
        if ok2 then notif("LOADED: "..fn,C.grn)else notif("PARSE ERR",C.red)end
    else notif("NOT FOUND: "..fn,C.red)end
end
local function cfgReset()
    aim,wall,esp,infj,spin,trig,fovC=true,true,true,false,false,false,true
    noclip,noFog,fpsB=false,false,false
    sm=0.3 fovS=120 spd=16 jmp=50 hbx="Head" night=0
    team={}
    setS("aim",true,"AIM: ON")setS("wall",true,"WALLCHECK: ON")setS("esp",true,"ESP: ON")
    setS("infj",false,"INF JUMP: OFF")setS("spin",false,C.pur,"SPINBOT: OFF")
    setS("trig",false,C.org,"TRIGGER: OFF")setS("fovc",true,C.cyn,"FOV: ON")
    setS("noclip",false,C.cyn,"NOCLIP: OFF")setS("nofog",false,C.cyn,"NO FOG: OFF")
    setS("fps",false,C.cyn,"FPS BOOST: OFF")setS("hb",true,C.org,"HITBOX: Head")
    if btns["inp_SPEED:"]then btns["inp_SPEED:"].btn.Text="16"end
    if btns["inp_JUMP:"]then btns["inp_JUMP:"].btn.Text="50"end
    if btns["inp_SMOOTH:"]then btns["inp_SMOOTH:"].btn.Text="0.3"end
    if btns["inp_FOV SIZE:"]then btns["inp_FOV SIZE:"].btn.Text="120"end
    applySpd()
    if ls then rstL()end
    notif("CFG RESET",C.org)
end
local function listCfgs()
    local files={}
    if listfiles then
        pcall(function()
            for _,f in ipairs(listfiles(""))do
                local name=string.match(f,"([^/\\]+)%.cfg$")
                if name then files[#files+1]=name end
            end
        end)
    end
    return files
end
mkTxt(5,"CFG NAME:",1,CFG_NAME,function(v)if v and v~="" then CFG_NAME=v notif("NAME: "..v,C.cyn)end end)
mkCfg(5,"CFG SAVE",2,Color3.fromRGB(40,140,80),cfgSave)
mkCfg(5,"CFG LOAD",3,Color3.fromRGB(50,100,180),cfgLoad)
mkCfg(5,"CFG RESET",4,Color3.fromRGB(160,120,40),cfgReset)
mkCfg(5,"LIST CFGs",5,Color3.fromRGB(100,60,160),function()
    local f=listCfgs()
    if #f==0 then notif("CFG LIST EMPTY",C.red)
    else notif("CFGs: "..table.concat(f,", "),C.cyn)end
end)

-- UNLOAD
local function unload()
    if unl then return end unl=true
    for _,c in ipairs(spdC)do pcall(function()c:Disconnect()end)end
    spdC={}
    if noFog and oFog then L.FogStart=oFog[1]L.FogEnd=oFog[2]end
    if fpsB then for v,d in pairs(oFX)do if v and v.Parent then v.Enabled=d[1]end end L.GlobalShadows=true end
    spin=false autoTp=false
    if night>0 then rstL()end
    for _,c in pairs(con)do pcall(function()c:Disconnect()end)end
    con={}
    pcall(function()sG:Destroy()end)pcall(function()tG2:Destroy()end)pcall(function()wG:Destroy()end)pcall(function()nG:Destroy()end)
    for _,d in pairs(dr)do d.box:Remove()d.name:Remove()d.hp:Remove()d.dist:Remove()end dr={}
    pcall(function()fovD:Remove()end)
    pcall(function()U.MouseBehavior=Enum.MouseBehavior.LockCenter end)
    pcall(function()U.MouseIconEnabled=false end)
end
mkUnl(4,"ВЫГРУЗИТЬ",7,unload)
-- TEAM MENU
local tG2=Instance.new("ScreenGui")tG2.Parent=LP:WaitForChild("PlayerGui")tG2.ResetOnSpawn=false tG2.Enabled=false tG2.IgnoreGuiInset=true
local tBg=Instance.new("Frame",tG2)tBg.Size=UDim2.new(0,300,0,420)tBg.Position=UDim2.new(.5,-150,.5,-210)tBg.BackgroundColor3=C.bg tBg.BackgroundTransparency=.05 tBg.BorderSizePixel=0
Instance.new("UICorner",tBg).CornerRadius=UDim.new(0,14)
local tS=Instance.new("UIStroke",tBg)tS.Color=C.acc tS.Thickness=1.5 tS.Transparency=.3
local tT2=Instance.new("TextLabel",tBg)tT2.Size=UDim2.new(1,0,0,30)tT2.Position=UDim2.new(0,0,0,10)tT2.BackgroundTransparency=1 tT2.Font=Enum.Font.GothamBlack tT2.TextSize=16 tT2.TextColor3=C.acc tT2.Text="TEAM SELECT"
local tSb=Instance.new("TextLabel",tBg)tSb.Size=UDim2.new(1,0,0,16)tSb.Position=UDim2.new(0,0,0,38)tSb.BackgroundTransparency=1 tSb.Font=Enum.Font.GothamMedium tSb.TextSize=11 tSb.TextColor3=C.dim tSb.Text="клик = добавить/убрать"
local sc=Instance.new("ScrollingFrame",tBg)sc.Size=UDim2.new(1,-20,1,-90)sc.Position=UDim2.new(0,10,0,62)sc.BackgroundTransparency=1 sc.BorderSizePixel=0 sc.ScrollBarThickness=4 sc.ScrollBarImageColor3=C.accD sc.CanvasSize=UDim2.new()sc.AutomaticCanvasSize=Enum.AutomaticSize.Y
local l2=Instance.new("UIListLayout",sc)l2.Padding=UDim.new(0,4)
local pb={}
local function uPb(n)local b=pb[n]if not b then return end local t=team[n]==true b.BackgroundColor3=t and Color3.fromRGB(30,55,35)or C.row b.TextColor3=t and C.grn or C.txt end
local function mkPb(p)
    if pb[p.Name]then return end
    local b=Instance.new("TextButton",sc)b.Size=UDim2.new(1,-10,0,32)b.BackgroundColor3=C.row b.BorderSizePixel=0 b.Font=Enum.Font.GothamBold b.TextSize=13 b.TextColor3=C.txt b.Text=p.Name
    Instance.new("UICorner",b).CornerRadius=UDim.new(0,6)
    b.MouseButton1Click:Connect(function()team[p.Name]=not team[p.Name]and true or nil uPb(p.Name)ce={}lR=0 end)
    pb[p.Name]=b uPb(p.Name)
end
rb()for _,p in ipairs(cp)do if p~=LP then mkPb(p)end end
P.PlayerAdded:Connect(function(p)rb()task.wait(.1)if p~=LP then mkPb(p)end end)
P.PlayerRemoving:Connect(function(p)rb()if pb[p.Name]then pb[p.Name]:Destroy()pb[p.Name]=nil end team[p.Name]=nil wC[p]=nil ce={}lR=0 end)
function tglTeam()
    tOp=not tOp tG2.Enabled=tOp
    if tOp then pcall(function()U.MouseBehavior=Enum.MouseBehavior.Default end)pcall(function()U.MouseIconEnabled=true end)
    else pcall(function()U.MouseBehavior=Enum.MouseBehavior.LockCenter end)pcall(function()U.MouseIconEnabled=false end)end
end
-- SPIN
con.spin=R.Heartbeat:Connect(function()
    if not spin then return end
    local c=LP.Character if not c then return end
    local h=c:FindFirstChild("HumanoidRootPart")if not h then return end
    h.CFrame=CFrame.new(h.CFrame.Position)*CFrame.Angles(0,(tick()*spn)%(math.pi*2),0)
end)
-- INF JUMP
con.inf=R.Heartbeat:Connect(function()
    if not infj then return end
    if not U:IsKeyDown(Enum.KeyCode.Space)then return end
    local c=LP.Character if not c then return end
    local h=c:FindFirstChildOfClass("Humanoid")if not h then return end
    pcall(function()h:ChangeState(Enum.HumanoidStateType.Jumping)end)
end)
-- NOCLIP LOOP
con.nc=R.Heartbeat:Connect(function()
    if not noclip then return end
    local c=LP.Character if not c then return end
    for _,p in ipairs(c:GetDescendants())do if p:IsA("BasePart")and p.CanCollide then p.CanCollide=false end end
end)
function tpR()
    local t2={}
    for _,p in ipairs(cp)do
        if p~=LP and not iT(p)then
            local c=p.Character
            if c then local h=c:FindFirstChildOfClass("Humanoid")local hr=c:FindFirstChild("HumanoidRootPart")
                if h and h.Health>0 and hr then t2[#t2+1]={hr=hr}end
            end
        end
    end
    if #t2==0 then return end
    local t=t2[math.random(1,#t2)]
    local mc=LP.Character if not mc then return end
    local mh=mc:FindFirstChild("HumanoidRootPart")if not mh then return end
    local cf=t.hr.CFrame
    pcall(function()mh.CFrame=CFrame.new(t.hr.Position+cf.LookVector*-3+Vector3.new(0,.5,0),t.hr.Position)end)
end
-- LOS
local function los(tp,tc,pl)
    if not wall then return true end
    if not CAM then return true end
    local n=tick()
    if pl and wC[pl]then local c=wC[pl]if n-c.t<.2 then return c.r end end
    local ok,res=pcall(function()
        local o=CAM.CFrame.Position local d=tp-o local ds=d.Magnitude
        if ds<.1 then return true end d=d.Unit
        local ig={}local mc=LP.Character if mc then ig[#ig+1]=mc end if tc then ig[#ig+1]=tc end
        local pm=RaycastParams.new()pm.FilterType=Enum.RaycastFilterType.Exclude pm.IgnoreWater=true
        if #ig>0 then pm.FilterDescendantsInstances=ig end
        local rr=workspace:Raycast(o,d*(ds+.5),pm)
        if not rr then return true end
        if tc and rr.Instance:IsDescendantOf(tc)then return true end
        if mc and rr.Instance:IsDescendantOf(mc)then return true end
        return(rr.Position-o).Magnitude>=ds-1.5
    end)
    local f=(not ok)and true or res
    if pl then wC[pl]={t=n,r=f}end
    return f
end
local function refCE()
    local n=tick()if n-lR<.2 then return end lR=n
    local l={}
    for _,p in ipairs(cp)do
        if p~=LP and not iT(p)then
            local c=p.Character
            if c and aL(c)then
                local part=c:FindFirstChild("Head")
                if hbx=="Torso" then part=c:FindFirstChild("Torso")or c:FindFirstChild("UpperTorso")
                elseif hbx=="Nearest" then
                    local m=math.huge
                    for _,prt in ipairs(c:GetChildren())do
                        if prt:IsA("BasePart")then local d=(CAM.CFrame.Position-prt.Position).Magnitude if d<m then m=d part=prt end end
                    end
                elseif hbx=="Random" then
                    local pts={}
                    for _,prt in ipairs(c:GetChildren())do if prt:IsA("BasePart")then pts[#pts+1]=prt end end
                    if #pts>0 then part=pts[math.random(1,#pts)]end
                end
                if part then l[#l+1]={p=p,c=c,h=part}end
            end
        end
    end
    ce=l
end
local function nearE()
    refCE()
    local best,bd=nil,math.huge
    local vp=CAM.ViewportSize local cx,cy=vp.X/2,vp.Y/2
    local hF=fovS/2
    for i=1,#ce do
        local e=ce[i]
        local hp=e.h.Position
        local sp,on=CAM:WorldToViewportPoint(hp)
        if on then
            local dx,dy=sp.X-cx,sp.Y-cy
            local d=math.sqrt(dx*dx+dy*dy)
            local a=math.deg(math.acos(math.clamp((hp-CAM.CFrame.Position).Unit:Dot(CAM.CFrame.LookVector),-1,1)))
            if a<=hF and d<bd and los(hp,e.c,e.p)then bd=d best=e.h end
        end
    end
    return best
end
local function aimb()
    if not aim then return end
    local t=nearE()if not t then return end
    local tc=CFrame.lookAt(CAM.CFrame.Position,t.Position)
    if sm<=0 then CAM.CFrame=tc else CAM.CFrame=CAM.CFrame:Lerp(tc,1-sm)end
end
local function trigb()
    if not trig then return end
    local t=nearE()if not t then return end
    local sp,on=CAM:WorldToViewportPoint(t.Position)
    if not on then return end
    local vp=CAM.ViewportSize
    local d=math.sqrt((sp.X-vp.X/2)^2+(sp.Y-vp.Y/2)^2)
    if d<20 then pcall(function()mouse1click()end)end
end
-- ESP
local function mkEsp(p)
    if p==LP or iT(p)or dr[p]then return end
    local c=p.Character if not c then return end
    local h=c:FindFirstChildOfClass("Humanoid")if not h or h.Health<=0 then return end
    local hrp=c:FindFirstChild("HumanoidRootPart")if not hrp then return end
    local hd=c:FindFirstChild("Head")if not hd then return end
    local box=Drawing.new("Square")box.Thickness=1.5 box.Color=Color3.fromRGB(255,50,50)box.Transparency=1 box.Filled=false box.Visible=false box.ZIndex=10
    local nm=Drawing.new("Text")nm.Text=p.Name nm.Color=Color3.fromRGB(255,255,255)nm.Size=14 nm.Center=true nm.Outline=true nm.OutlineColor=Color3.new()nm.Visible=false
    local hp=Drawing.new("Text")hp.Text="100"hp.Color=Color3.fromRGB(0,255,0)hp.Size=13 hp.Center=true hp.Outline=true hp.OutlineColor=Color3.new()hp.Visible=false
    local ds=Drawing.new("Text")ds.Text="0m"ds.Color=Color3.fromRGB(200,200,200)ds.Size=12 ds.Center=true ds.Outline=true ds.OutlineColor=Color3.new()ds.Visible=false
    dr[p]={box=box,name=nm,hp=hp,dist=ds,hd=hd,hrp=hrp,hm=h,c=c}
end
local function upEsp()
    for p,d in pairs(dr)do
        local hide=false
        if not esp or iT(p)or not p or not p.Character then hide=true
        elseif d.c~=p.Character then hide=true
        elseif not d.hd or not d.hd.Parent or not d.hrp or not d.hrp.Parent or not d.hm or d.hm.Health<=0 then hide=true
        else
            local tp,to=CAM:WorldToViewportPoint(d.hd.Position+Vector3.new(0,0.5,0))
            local bp,bo=CAM:WorldToViewportPoint(d.hrp.Position-Vector3.new(0,3,0))
            if not to or not bo then hide=true
            else
                local hpx=math.abs(bp.Y-tp.Y)
                local wpx=hpx*0.55
                local cx=(tp.X+bp.X)/2
                local cy=(tp.Y+bp.Y)/2
                d.box.Size=Vector2.new(wpx,hpx)
                d.box.Position=Vector2.new(cx-wpx/2,cy-hpx/2)
                d.box.Visible=true
                local pc=d.hm.Health/math.max(d.hm.MaxHealth,1)
                d.box.Color=Color3.new(1-pc,pc,0)
                d.name.Position=Vector2.new(cx,cy-hpx/2-22)d.name.Visible=true
                d.hp.Text=math.floor(d.hm.Health).."/"..math.floor(d.hm.MaxHealth)
                d.hp.Color=Color3.new(1-pc,pc,0)
                d.hp.Position=Vector2.new(cx,cy-hpx/2-8)
                d.hp.Visible=true
                local mc2=LP.Character
                local mh2=mc2 and mc2:FindFirstChild("HumanoidRootPart")
                if mh2 then
                    local dist=(mh2.Position-d.hrp.Position).Magnitude
                    d.dist.Text=math.floor(dist).."m"
                    d.dist.Position=Vector2.new(cx,cy+hpx/2+5)
                    d.dist.Visible=true
                else d.dist.Visible=false end
            end
        end
        if hide then d.box.Visible=false d.name.Visible=false d.hp.Visible=false d.dist.Visible=false end
    end
end
local function upAll()
    for _,p in ipairs(cp)do
        if p~=LP and not iT(p)and not dr[p]then
            if p.Character and aL(p.Character)then mkEsp(p)end
        end
    end
end
local function onCa(p)
    return function()
        task.wait(.3)
        if dr[p]then local d=dr[p]d.box:Remove()d.name:Remove()d.hp:Remove()d.dist:Remove()dr[p]=nil end
        if esp and p~=LP and not iT(p)then mkEsp(p)end
    end
end
P.PlayerAdded:Connect(function(p)p.CharacterAdded:Connect(onCa(p))end)
for _,p in ipairs(P:GetPlayers())do if p~=LP then p.CharacterAdded:Connect(onCa(p))end end
-- MAIN
R:BindToRenderStep("SW_A",Enum.RenderPriority.Camera.Value+1,aimb)
R:BindToRenderStep("SW_T",Enum.RenderPriority.Camera.Value+2,trigb)
con.aim={Disconnect=function()pcall(function()R:UnbindFromRenderStep("SW_A")end)pcall(function()R:UnbindFromRenderStep("SW_T")end)end}
con.esp=R.RenderStepped:Connect(function()if esp then upEsp()end end)
con.fov=R.RenderStepped:Connect(function()upFov()end)
local aa=0
con.all=R.Heartbeat:Connect(function(dt)
    aa=aa+dt
    if aa>=1 then aa=0 if esp then upAll()end end
    fc=fc+1 ft=ft+dt
    if ft>=1 then fps=fc fc=0 ft=0 end
    lW=lW+dt
    if lW>=1 then
        lW=0
        pcall(function()pg=math.floor(S.Network.ServerStatsItem["Data Ping"]:GetValue())end)
        wI.Text=string.format("%s | %d FPS | %d ms",LP.Name,fps,pg)
    end
end)
con.hue=R.RenderStepped:Connect(function(dt)
    hue=(hue+dt*.1)%1
    local c=Color3.fromHSV(hue,.6,1)
    wL.TextColor3=c wS.Color=c
end)
con.ms=R.RenderStepped:Connect(function()
    if mOp or tOp then pcall(function()U.MouseBehavior=Enum.MouseBehavior.Default end)pcall(function()U.MouseIconEnabled=true end)end
end)
local function hKey(kc)
    if kc==Enum.KeyCode.K then
        mOp=not mOp sG.Enabled=mOp
        if mOp then pcall(function()U.MouseBehavior=Enum.MouseBehavior.Default end)pcall(function()U.MouseIconEnabled=true end)
        elseif not tOp then pcall(function()U.MouseBehavior=Enum.MouseBehavior.LockCenter end)pcall(function()U.MouseIconEnabled=false end)end
        return
    end
    if mOp or tOp then return end
    if kc==K.aim then tAim()
    elseif kc==K.wall then tWall()
    elseif kc==K.esp then tEsp()
    elseif kc==K.infj then tInf()
    elseif kc==K.spin then tSpin()
    elseif kc==K.trig then tTrig()
    elseif kc==K.fovc then tFovC()
    elseif kc==K.noclip then tNoclip()
    elseif kc==K.dash then doDash()
    elseif kc==K.autoTp then tAutoTp()
    elseif kc==K.night then cyT()
    elseif kc==K.tp then tpR()
    elseif kc==K.team then tglTeam()end
end
con.inp=U.InputBegan:Connect(function(i,gp)
    if gp then return end
    if bind then
        local n=bind bind=nil
        if i.KeyCode~=Enum.KeyCode.Unknown then K[n]=i.KeyCode local x=btns[n]if x and x.bind then x.bind.Text=i.KeyCode.Name x.bind.TextColor3=C.dim end end
        return
    end
    hKey(i.KeyCode)
end)
task.wait(.5)rb()upAll()task.spawn(applyAll)
notif("SWILL v13.6 + CFG загружен",C.acc)