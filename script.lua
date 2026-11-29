local P,R,U,T,L,H,S,V,PP=game:GetService("Players"),game:GetService("RunService"),game:GetService("UserInputService"),game:GetService("TweenService"),game:GetService("Lighting"),game:GetService("HttpService"),game:GetService("Stats"),game:GetService("VirtualUser"),game:GetService("ProximityPromptService")
local LP=P.LocalPlayer
_G.GUIU={
	Core={Conn={},Parent=(typeof(gethui)=="function" and gethui()) or LP:WaitForChild("PlayerGui")},
	Theme={Bg=Color3.fromRGB(7,11,22),Side=Color3.fromRGB(10,16,32),Elem=Color3.fromRGB(17,26,50),Acc=Color3.fromRGB(37,99,235),Glow=Color3.fromRGB(56,189,248),Txt=Color3.fromRGB(248,250,252),Sub=Color3.fromRGB(148,163,184)},
	State={WalkSpeed=120,SpeedOn=true,FlySpeed=120,FlyOn=false,InfJump=false,Noclip=false,LowGrav=false,SpinOn=false,GodMode=false,AntiVoid=true,ClickTP=false,BlinkKill=false,BringAll=false,HookOn=false,InstantInteract=false,AntiAFK=true,EspOn=false,FullBright=false,UltraGfx=false,HudOn=false,FOV=70},
	Physics={},Combat={},World={},Visual={},Optimizer={},Config={},UI={},Window={},Live={}
}
local G=_G.GUIU
function G.Core:Bind(n,e,f) self:Unbind(n); self.Conn[n]=e:Connect(f) end
function G.Core:Unbind(n) if self.Conn[n] then self.Conn[n]:Disconnect(); self.Conn[n]=nil end end
function G.Core:Tween(o,d,p) local tw=T:Create(o,TweenInfo.new(d,Enum.EasingStyle.Quint,Enum.EasingDirection.Out),p); tw:Play(); return tw end
function G.Core:GetChar() local c=LP.Character; return c,c and c:FindFirstChildOfClass("Humanoid"),c and c:FindFirstChild("HumanoidRootPart") end
function G.Core:New(cls,props,parent) local o=Instance.new(cls); for k,v in pairs(props) do o[k]=v end; o.Parent=parent; return o end
function G.Physics:SetSpeed(v)
	G.State.SpeedOn=v
	if v then G.Core:Bind("Spd",R.Heartbeat,function(dt) local _,h,r=G.Core:GetChar(); if h and r then h.WalkSpeed=G.State.WalkSpeed; if h.MoveDirection.Magnitude>0 and G.State.WalkSpeed>24 then r.CFrame=r.CFrame+(h.MoveDirection*((G.State.WalkSpeed-16)*dt*0.85)) end end end)
	else G.Core:Unbind("Spd"); local _,h=G.Core:GetChar(); if h then h.WalkSpeed=16 end end
end
local fAtt,lVel,aOri,fPad,upH,dnH=nil,nil,nil,nil,false,false
local function togglePad(s)
	if fPad then fPad:Destroy(); fPad=nil end; if not s then upH,dnH=false,false; return end
	local sg=G.Core.Parent:FindFirstChild("ZevoxHub_UI"); if not sg then return end
	fPad=G.Core:New("Frame",{Name="FlyPad",Size=UDim2.new(0,76,0,126),Position=UDim2.new(1,-92,0.48,0),BackgroundTransparency=1},sg)
	local function mk(t,y,cb)
		local b=G.Core:New("TextButton",{Size=UDim2.new(1,0,0,56),Position=UDim2.new(0,0,0,y),BackgroundColor3=G.Theme.Side,Text=t,TextColor3=G.Theme.Glow,Font=Enum.Font.GothamBlack,TextSize=12},fPad)
		G.Core:New("UICorner",{CornerRadius=UDim.new(0,14)},b); G.Core:New("UIStroke",{Color=G.Theme.Glow,Thickness=1.5},b)
		b.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then cb(true); b.BackgroundColor3=G.Theme.Acc end end)
		b.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then cb(false); b.BackgroundColor3=G.Theme.Side end end)
	end
	mk("▲ NAIK",0,function(h) upH=h end); mk("▼ TURUN",66,function(h) dnH=h end)
end
function G.Physics:SetFly(v)
	G.State.FlyOn=v; local _,h,r=G.Core:GetChar(); togglePad(v)
	if v and h and r then
		h.PlatformStand=true; fAtt=Instance.new("Attachment",r)
		lVel=G.Core:New("LinearVelocity",{Attachment0=fAtt,MaxForce=math.huge,RelativeTo=Enum.ActuatorRelativeTo.World},r)
		aOri=G.Core:New("AlignOrientation",{Attachment0=fAtt,Mode=Enum.OrientationAlignmentMode.OneAttachment,MaxTorque=math.huge,Responsiveness=30},r)
		G.Core:Bind("Fly",R.RenderStepped,function() local cam=workspace.CurrentCamera; if not cam or not lVel or not aOri then return end; local d=Vector3.zero; if h.MoveDirection.Magnitude>0 then local fl=Vector3.new(cam.CFrame.LookVector.X,0,cam.CFrame.LookVector.Z); local pt=fl.Magnitude>0 and h.MoveDirection:Dot(fl.Unit) or 0; d=h.MoveDirection+Vector3.new(0,cam.CFrame.LookVector.Y*pt,0) end; if upH or U:IsKeyDown(Enum.KeyCode.Space) then d=d+Vector3.yAxis end; if dnH or U:IsKeyDown(Enum.KeyCode.LeftControl) then d=d-Vector3.yAxis end; if d.Magnitude>0 then d=d.Unit end; lVel.VectorVelocity=lVel.VectorVelocity:Lerp(d*G.State.FlySpeed,0.3); aOri.CFrame=cam.CFrame end)
	else G.Core:Unbind("Fly"); if h then h.PlatformStand=false end; if lVel then lVel:Destroy(); lVel=nil end; if aOri then aOri:Destroy(); aOri=nil end; if fAtt then fAtt:Destroy(); fAtt=nil end end
end
function G.Physics:SetNoclip(v) G.State.Noclip=v; if v then G.Core:Bind("Nc",R.Stepped,function() local c=LP.Character; if c then for _,p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") and p.CanCollide then p.CanCollide=false end end end end) else G.Core:Unbind("Nc") end end
function G.Physics:SetLowGrav(v) G.State.LowGrav=v; workspace.Gravity=v and 45 or 196.2 end
function G.Physics:SetSpin(v) G.State.SpinOn=v; if v then G.Core:Bind("Spn",R.Heartbeat,function() local _,_,r=G.Core:GetChar(); if r then r.AssemblyAngularVelocity=Vector3.new(0,65,0) end end) else G.Core:Unbind("Spn"); local _,_,r=G.Core:GetChar(); if r then r.AssemblyAngularVelocity=Vector3.zero end end end
U.JumpRequest:Connect(function() if G.State.InfJump then local _,h=G.Core:GetChar(); if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end end end)
local safeCF,blkPart,blkIdx,hookTarget,wayCF=nil,nil,1,nil,nil
function G.Combat:SetGod(v) G.State.GodMode=v; if v then G.Core:Bind("God",R.Heartbeat,function() local _,h=G.Core:GetChar(); if h then h:SetStateEnabled(Enum.HumanoidStateType.Dead,false); if h.Health<h.MaxHealth then h.Health=h.MaxHealth end end end) else G.Core:Unbind("God"); local _,h=G.Core:GetChar(); if h then h:SetStateEnabled(Enum.HumanoidStateType.Dead,true) end end end
function G.Combat:SetAntiVoid(v) G.State.AntiVoid=v; if v then G.Core:Bind("AV",R.Heartbeat,function() local _,h,r=G.Core:GetChar(); if r and h then if r.Position.Y>(workspace.FallenPartsDestroyHeight+35) and h.FloorMaterial~=Enum.Material.Air then safeCF=r.CFrame elseif r.Position.Y<=(workspace.FallenPartsDestroyHeight+15) and safeCF then r.AssemblyLinearVelocity=Vector3.zero; r.CFrame=safeCF+Vector3.new(0,5,0) end end end) else G.Core:Unbind("AV") end end
function G.Combat:SetClickTP(v)
	G.State.ClickTP=v
	if v then G.Core:Bind("TP",U.TouchTapInWorld,function(pos,gpe) if gpe then return end; local cam=workspace.CurrentCamera; local c,_,r=G.Core:GetChar(); if cam and r and c then local ray=cam:ViewportPointToRay(pos.X,pos.Y); local pr=RaycastParams.new(); pr.FilterDescendantsInstances={c}; pr.FilterType=Enum.RaycastFilterType.Exclude; local hit=workspace:Raycast(ray.Origin,ray.Direction*1500,pr); if hit then r.AssemblyLinearVelocity=Vector3.zero; r.CFrame=CFrame.new(hit.Position+Vector3.new(0,3.5,0)); G.Live:Log("Tap-TP Executed") end end end)
	else G.Core:Unbind("TP") end
end
function G.Combat:SetBlinkKill(v)
	G.State.BlinkKill=v; local c,h,r=G.Core:GetChar(); if blkPart then blkPart:Destroy(); blkPart=nil end
	if c then for _,x in ipairs(c:GetDescendants()) do if x:IsA("BasePart") and x~=r then x.Transparency=v and 1 or 0 elseif x:IsA("Decal") then x.Transparency=v and 1 or 0 end end end
	if v and r and h then
		blkPart=G.Core:New("Part",{Name="BlinkBlk",Size=Vector3.new(6,6,6),Material=Enum.Material.Neon,Color=G.Theme.Glow,CanCollide=true,Massless=true},c); G.Core:New("WeldConstraint",{Part0=r,Part1=blkPart},blkPart); local tm=0
		G.Core:Bind("BK",R.Heartbeat,function(dt) local _,_,mr=G.Core:GetChar(); if not mr then return end; mr.AssemblyAngularVelocity=Vector3.new(999,999,999); mr.AssemblyLinearVelocity=Vector3.new(0,-999,0); tm=tm+dt; if tm>=0.08 then tm=0; local ls=P:GetPlayers(); if #ls>1 then blkIdx=(blkIdx%#ls)+1; local t=ls[blkIdx]; if t~=LP and t.Character then local tr=t.Character:FindFirstChild("HumanoidRootPart"); local th=t.Character:FindFirstChildOfClass("Humanoid"); if tr and th and th.Health>0 then mr.CFrame=tr.CFrame; tr.AssemblyLinearVelocity=Vector3.new(0,-5000,0) end end end end end)
	else G.Core:Unbind("BK"); if r then r.AssemblyAngularVelocity=Vector3.zero; r.AssemblyLinearVelocity=Vector3.zero end end
end
function G.Combat:CycleTarget()
	local list={}
	for _,p in ipairs(P:GetPlayers()) do if p~=LP then table.insert(list,p) end end
	if #list==0 then hookTarget=nil; return "None" end
	local idx=table.find(list,hookTarget) or 0
	hookTarget=list[(idx%#list)+1]
	G.Live:Log("Target: "..hookTarget.Name)
	return hookTarget.Name
end
function G.Combat:ReleaseAll()
	G.State.BringAll=false; G.State.HookOn=false
	G.Core:Unbind("BA"); G.Core:Unbind("Hk")
	G.UI:Notify("NOTIF","All Hooks Released — Super Smooth Success")
	G.Live:Log("All Hooks Released")
end
function G.Combat:SetBringAll(v)
	G.State.BringAll=v
	if v then
		G.Live:Log("Hook All Active")
		G.Core:Bind("BA",R.Heartbeat,function()
			local _,_,mr=G.Core:GetChar(); if not mr then return end
			for i,p in ipairs(P:GetPlayers()) do
				if p~=LP and p.Character then
					local tr=p.Character:FindFirstChild("HumanoidRootPart")
					if tr then tr.AssemblyLinearVelocity=Vector3.zero; tr.CFrame=mr.CFrame*CFrame.new((i%3-1)*2.5,0,-5) end
				end
			end
		end)
	else G.Core:Unbind("BA"); G.Live:Log("Hook All Off") end
end
function G.Combat:SetHook(v)
	G.State.HookOn=v
	if not v then G.Core:Unbind("Hk"); G.Live:Log("Selected Hook Off"); return end
	if not hookTarget or not hookTarget.Parent then self:CycleTarget() end
	if not hookTarget then G.UI:Notify("NOTIF","No Player Found"); return end
	G.Live:Log("Hooking: "..hookTarget.Name)
	G.Core:Bind("Hk",R.Heartbeat,function()
		local _,_,r=G.Core:GetChar(); if not r or not hookTarget or not hookTarget.Character then return end
		local tr=hookTarget.Character:FindFirstChild("HumanoidRootPart")
		if tr then tr.AssemblyLinearVelocity=Vector3.zero; tr.CFrame=r.CFrame*CFrame.new(0,0,-4.5) end
	end)
end
function G.World:SaveWP() local _,_,r=G.Core:GetChar(); if r then wayCF=r.CFrame; G.UI:Notify("NOTIF","Waypoint Saved") end end
function G.World:LoadWP() local _,_,r=G.Core:GetChar(); if r and wayCF then r.AssemblyLinearVelocity=Vector3.zero; r.CFrame=wayCF; G.UI:Notify("NOTIF","Teleported") end end
function G.World:TPNearest() local _,_,mr=G.Core:GetChar(); if not mr then return end; local nr,bd=nil,math.huge; for _,p in ipairs(P:GetPlayers()) do if p~=LP and p.Character then local tr=p.Character:FindFirstChild("HumanoidRootPart"); if tr then local d=(tr.Position-mr.Position).Magnitude; if d<bd then bd=d; nr=p end end end end; if nr and nr.Character then local tr=nr.Character:FindFirstChild("HumanoidRootPart"); if tr then mr.AssemblyLinearVelocity=Vector3.zero; mr.CFrame=tr.CFrame*CFrame.new(0,0,3); G.UI:Notify("NOTIF","TP -> "..nr.Name) end end end
function G.World:SetFOV(v) G.State.FOV=v; local c=workspace.CurrentCamera; if c then c.FieldOfView=v end end
PP.PromptButtonHoldBegan:Connect(function(p) if G.State.InstantInteract then pcall(function() fireproximityprompt(p) end) end end)
LP.Idled:Connect(function() if G.State.AntiAFK then pcall(function() V:CaptureController(); V:ClickButton2(Vector2.zero) end) end end)
function G.Visual:SetESP(v)
	G.State.EspOn=v; local function ap(p) if p==LP or not p.Character then return end; local o=p.Character:FindFirstChild("GUIU_ESP"); if v and not o then G.Core:New("Highlight",{Name="GUIU_ESP",FillColor=G.Theme.Acc,OutlineColor=G.Theme.Glow,FillTransparency=0.65,OutlineTransparency=0},p.Character) elseif not v and o then o:Destroy() end end
	for _,p in ipairs(P:GetPlayers()) do ap(p) end; if v then G.Core:Bind("ESP",R.Heartbeat,function() for _,p in ipairs(P:GetPlayers()) do if p~=LP and p.Character and not p.Character:FindFirstChild("GUIU_ESP") then ap(p) end end end) else G.Core:Unbind("ESP") end
end
function G.Visual:SetFB(v) G.State.FullBright=v; if v then G.Core:Bind("FB",R.RenderStepped,function() L.ClockTime=14; L.FogEnd=100000; L.GlobalShadows=false end) else G.Core:Unbind("FB") end end
function G.Optimizer:SetHDR(v)
	G.State.UltraGfx=v; local cc,bl=L:FindFirstChild("GUIU_CC"),L:FindFirstChild("GUIU_BL")
	if v then L.Brightness,L.ExposureCompensation,L.EnvironmentDiffuseScale,L.EnvironmentSpecularScale=2.4,0.15,1,1; if not cc then G.Core:New("ColorCorrectionEffect",{Name="GUIU_CC",Brightness=0.03,Contrast=0.18,Saturation=0.22},L) end; if not bl then G.Core:New("BloomEffect",{Name="GUIU_BL",Intensity=0.35,Size=18,Threshold=1.15},L) end else if cc then cc:Destroy() end; if bl then bl:Destroy() end end
end
function G.Optimizer:SetHUD(v)
	G.State.HudOn=v; local sg=G.Core.Parent:FindFirstChild("ZevoxHub_UI"); if not sg then return end; local oh=sg:FindFirstChild("GUIU_HUD"); if oh then oh:Destroy() end
	if v then local hd=G.Core:New("Frame",{Name="GUIU_HUD",Size=UDim2.new(0,175,0,26),Position=UDim2.new(0.5,-87,0,6),BackgroundColor3=G.Theme.Side},sg); G.Core:New("UICorner",{CornerRadius=UDim.new(1,0)},hd); G.Core:New("UIStroke",{Color=G.Theme.Acc,Thickness=1},hd); local lb=G.Core:New("TextLabel",{Size=UDim2.new(1,0,1,0),BackgroundTransparency=1,TextColor3=G.Theme.Glow,Font=Enum.Font.GothamBold,TextSize=11,Text="FPS: 60 | PING: 0 ms"},hd); local fr,tm=0,0; G.Core:Bind("HUD",R.RenderStepped,function(dt) fr=fr+1; tm=tm+dt; if tm>=0.5 then local pg=0; pcall(function() pg=math.floor(S.Network.ServerStatsItem["Data Ping"]:GetValue()) end); lb.Text=string.format("FPS: %d | PING: %d ms",math.floor(fr/tm),pg); fr,tm=0,0 end end) else G.Core:Unbind("HUD") end
end
function G.Config:Save() pcall(function() if typeof(writefile)=="function" then writefile("ZevoxHub_Pro.json",H:JSONEncode(G.State)) end end) end
function G.Config:Load() local ok=false; pcall(function() if typeof(isfile)=="function" and typeof(readfile)=="function" and isfile("ZevoxHub_Pro.json") then local d=H:JSONDecode(readfile("ZevoxHub_Pro.json")); if type(d)=="table" then for k,v in pairs(d) do if G.State[k]~=nil then G.State[k]=v end end; ok=true end end end); return ok end
local logs,logLbl={},nil; function G.Live:Log(m) table.insert(logs,1,string.format("[%s] %s",os.date("%H:%M:%S"),m)); if #logs>5 then table.remove(logs) end; if logLbl then logLbl.Text=table.concat(logs,"\n") end end
function G.UI:Notify(t,d) local sg=G.Core.Parent:FindFirstChild("ZevoxHub_UI"); if not sg then return end; local ts=G.Core:New("Frame",{Size=UDim2.new(0,224,0,44),Position=UDim2.new(1,20,0,12),BackgroundColor3=G.Theme.Side},sg); G.Core:New("UICorner",{CornerRadius=UDim.new(0,8)},ts); G.Core:New("UIStroke",{Color=G.Theme.Glow,Thickness=1.2},ts); G.Core:New("TextLabel",{Size=UDim2.new(1,-16,0,16),Position=UDim2.new(0,10,0,4),BackgroundTransparency=1,Text=t,TextColor3=G.Theme.Glow,TextXAlignment=Enum.TextXAlignment.Left,Font=Enum.Font.GothamBold,TextSize=10},ts); G.Core:New("TextLabel",{Size=UDim2.new(1,-16,0,16),Position=UDim2.new(0,10,0,21),BackgroundTransparency=1,Text=d,TextColor3=G.Theme.Txt,TextXAlignment=Enum.TextXAlignment.Left,Font=Enum.Font.Gotham,TextSize=10},ts); G.Core:Tween(ts,0.35,{Position=UDim2.new(1,-236,0,12)}); task.delay(2,function() if ts and ts.Parent then local o=G.Core:Tween(ts,0.3,{Position=UDim2.new(1,20,0,12)}); o.Completed:Wait(); ts:Destroy() end end) end
function G.UI:Drag(o,h) local dr,di,ds,sp=false,nil,Vector3.zero,UDim2.new(); h.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then dr,ds,sp=true,i.Position,o.Position; i.Changed:Connect(function() if i.UserInputState==Enum.UserInputState.End then dr=false end end) end end); h.InputChanged:Connect(function(i) if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseMovement then di=i end end); U.InputChanged:Connect(function(i) if i==di and dr then local d=i.Position-ds; o.Position=UDim2.new(sp.X.Scale,sp.X.Offset+d.X,sp.Y.Scale,sp.Y.Offset+d.Y) end end) end
function G.UI:Toggle(pg,txt,def,cb) local st=def; local h=G.Core:New("Frame",{Size=UDim2.new(1,-6,0,38),BackgroundColor3=G.Theme.Elem},pg); G.Core:New("UICorner",{CornerRadius=UDim.new(0,8)},h); G.Core:New("TextLabel",{Size=UDim2.new(0.7,0,1,0),Position=UDim2.new(0,12,0,0),BackgroundTransparency=1,Text=txt,TextColor3=G.Theme.Txt,TextXAlignment=Enum.TextXAlignment.Left,Font=Enum.Font.GothamMedium,TextSize=12},h); local b=G.Core:New("TextButton",{Size=UDim2.new(0,44,0,22),Position=UDim2.new(1,-54,0.5,-11),Text="",BackgroundColor3=st and G.Theme.Acc or Color3.fromRGB(28,38,66)},h); G.Core:New("UICorner",{CornerRadius=UDim.new(1,0)},b); local k=G.Core:New("Frame",{Size=UDim2.new(0,16,0,16),BackgroundColor3=G.Theme.Txt,Position=st and UDim2.new(1,-19,0.5,-8) or UDim2.new(0,3,0.5,-8)},b); G.Core:New("UICorner",{CornerRadius=UDim.new(1,0)},k); b.MouseButton1Click:Connect(function() st=not st; G.Core:Tween(b,0.22,{BackgroundColor3=st and G.Theme.Acc or Color3.fromRGB(28,38,66)}); G.Core:Tween(k,0.22,{Position=st and UDim2.new(1,-19,0.5,-8) or UDim2.new(0,3,0.5,-8)}); G.UI:Notify("NOTIF",txt..(st and " — Super Smooth Success" or " — Success Off")); cb(st); G.Config:Save(); G.Live:Log(txt..(st and " [ON]" or " [OFF]")) end) end
function G.UI:Slider(pg,txt,mn,mx,def,cb) local h=G.Core:New("Frame",{Size=UDim2.new(1,-6,0,48),BackgroundColor3=G.Theme.Elem},pg); G.Core:New("UICorner",{CornerRadius=UDim.new(0,8)},h); G.Core:New("TextLabel",{Size=UDim2.new(0.65,0,0,22),Position=UDim2.new(0,12,0,4),BackgroundTransparency=1,Text=txt,TextColor3=G.Theme.Txt,TextXAlignment=Enum.TextXAlignment.Left,Font=Enum.Font.GothamMedium,TextSize=12},h); local vl=G.Core:New("TextLabel",{Size=UDim2.new(0.25,0,0,22),Position=UDim2.new(0.75,-12,0,4),BackgroundTransparency=1,Text=tostring(def),TextColor3=G.Theme.Glow,TextXAlignment=Enum.TextXAlignment.Right,Font=Enum.Font.GothamBold,TextSize=12},h); local bg=G.Core:New("Frame",{Size=UDim2.new(1,-24,0,10),Position=UDim2.new(0,12,0,30),BackgroundColor3=Color3.fromRGB(12,18,36)},h); G.Core:New("UICorner",{CornerRadius=UDim.new(1,0)},bg); local fl=G.Core:New("Frame",{Size=UDim2.new(math.clamp((def-mn)/(mx-mn),0,1),0,1,0),BackgroundColor3=G.Theme.Glow},bg); G.Core:New("UICorner",{CornerRadius=UDim.new(1,0)},fl); local dr=false; local function up(i) local p=math.clamp((i.Position.X-bg.AbsolutePosition.X)/bg.AbsoluteSize.X,0,1); local v=math.floor(mn+(mx-mn)*p); fl.Size,vl.Text=UDim2.new(p,0,1,0),tostring(v); cb(v) end; bg.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then dr=true; up(i) end end); U.InputChanged:Connect(function(i) if dr and (i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseMovement) then up(i) end end); U.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then dr=false; G.Config:Save() end end) end
function G.UI:Btn(pg,txt,dg,cb) local b=G.Core:New("TextButton",{Size=UDim2.new(1,-6,0,36),Text=txt,BackgroundColor3=dg and Color3.fromRGB(48,16,30) or G.Theme.Elem,TextColor3=dg and Color3.fromRGB(251,113,133) or G.Theme.Glow,Font=Enum.Font.GothamBold,TextSize=12},pg); G.Core:New("UICorner",{CornerRadius=UDim.new(0,8)},b); b.MouseButton1Click:Connect(cb) end
function G.Window:Init()
	local hc=G.Config:Load(); local old=G.Core.Parent:FindFirstChild("ZevoxHub_UI"); if old then old:Destroy() end
	local sg=G.Core:New("ScreenGui",{Name="ZevoxHub_UI",ResetOnSpawn=false,ZIndexBehavior=Enum.ZIndexBehavior.Sibling},G.Core.Parent)
	local fb=G.Core:New("TextButton",{Size=UDim2.new(0,50,0,50),Position=UDim2.new(0.03,0,0.18,0),BackgroundColor3=G.Theme.Bg,Text="Z",TextColor3=G.Theme.Glow,Font=Enum.Font.GothamBlack,TextSize=18},sg)
	G.Core:New("UICorner",{CornerRadius=UDim.new(1,0)},fb); G.Core:New("UIStroke",{Color=G.Theme.Glow,Thickness=1.8},fb); G.UI:Drag(fb,fb)
	local mf=G.Core:New("Frame",{Size=UDim2.new(0,445,0,285),Position=UDim2.new(0.5,-222,0.5,-142),BackgroundColor3=G.Theme.Bg,ClipsDescendants=true},sg)
	G.Core:New("UICorner",{CornerRadius=UDim.new(0,12)},mf); G.Core:New("UIStroke",{Color=G.Theme.Acc,Thickness=1.2},mf)
	local sb=G.Core:New("Frame",{Size=UDim2.new(0,126,1,0),BackgroundColor3=G.Theme.Side,BorderSizePixel=0},mf); G.UI:Drag(mf,sb)
	G.Core:New("TextLabel",{Size=UDim2.new(1,0,0,36),BackgroundTransparency=1,Text="  ZEVOX HUB",TextXAlignment=Enum.TextXAlignment.Left,TextColor3=G.Theme.Glow,Font=Enum.Font.GothamBlack,TextSize=13},sb)
	G.Core:New("TextLabel",{Size=UDim2.new(1,0,0,14),Position=UDim2.new(0,0,0,25),BackgroundTransparency=1,Text="   --Hyper-profesional-modern--",TextXAlignment=Enum.TextXAlignment.Left,TextColor3=G.Theme.Sub,Font=Enum.Font.Gotham,TextSize=8},sb)
	local tc=G.Core:New("Frame",{Size=UDim2.new(1,-14,1,-50),Position=UDim2.new(0,7,0,44),BackgroundTransparency=1},sb); G.Core:New("UIListLayout",{Padding=UDim.new(0,5)},tc)
	local ca=G.Core:New("Frame",{Size=UDim2.new(1,-136,1,-14),Position=UDim2.new(0,131,0,7),BackgroundTransparency=1},mf); local op=true; fb.MouseButton1Click:Connect(function() op=not op; mf.Visible=op end)
	local pgs,tbs={},{}
	local function tab(nm)
		local tb=G.Core:New("TextButton",{Size=UDim2.new(1,0,0,30),BackgroundColor3=G.Theme.Acc,BackgroundTransparency=1,Text=nm,TextColor3=G.Theme.Sub,Font=Enum.Font.GothamSemibold,TextSize=11},tc); G.Core:New("UICorner",{CornerRadius=UDim.new(0,7)},tb)
		local pg=G.Core:New("ScrollingFrame",{Size=UDim2.new(1,0,1,0),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=2,AutomaticCanvasSize=Enum.AutomaticSize.Y,CanvasSize=UDim2.new(0,0,0,0),Visible=false},ca); G.Core:New("UIListLayout",{Padding=UDim.new(0,6)},pg); table.insert(pgs,pg); table.insert(tbs,tb)
		tb.MouseButton1Click:Connect(function() for i,p in ipairs(pgs) do p.Visible=(p==pg); tbs[i].BackgroundTransparency=(p==pg) and 0.15 or 1; tbs[i].TextColor3=(p==pg) and G.Theme.Glow or G.Theme.Sub end end)
		if #pgs==1 then pg.Visible=true; tb.BackgroundTransparency=0.15; tb.TextColor3=G.Theme.Glow end; return pg
	end
	local mP,aP,wP,oP=tab("Movement"),tab("Combat & Action"),tab("World & Player"),tab("Visual & Live")
	G.UI:Toggle(mP,"Super Speed Lock",G.State.SpeedOn,function(v) G.Physics:SetSpeed(v) end); G.UI:Slider(mP,"WalkSpeed (Boost)",16,500,G.State.WalkSpeed,function(v) G.State.WalkSpeed=v end)
	G.UI:Toggle(mP,"Smooth Fly (Naik/Turun)",G.State.FlyOn,function(v) G.Physics:SetFly(v) end); G.UI:Slider(mP,"Fly Speed",20,500,G.State.FlySpeed,function(v) G.State.FlySpeed=v end)
	G.UI:Toggle(mP,"Infinite Jump",G.State.InfJump,function(v) G.State.InfJump=v end); G.UI:Toggle(mP,"Noclip",G.State.Noclip,function(v) G.Physics:SetNoclip(v) end)
	G.UI:Toggle(mP,"Low Gravity (Moon)",G.State.LowGrav,function(v) G.Physics:SetLowGrav(v) end); G.UI:Toggle(mP,"SpinBot Character",G.State.SpinOn,function(v) G.Physics:SetSpin(v) end)
	G.UI:Toggle(aP,"God Mode",G.State.GodMode,function(v) G.Combat:SetGod(v) end); G.UI:Toggle(aP,"Anti-Void Protection",G.State.AntiVoid,function(v) G.Combat:SetAntiVoid(v) end)
	G.UI:Toggle(aP,"Tap / Touch TP",G.State.ClickTP,function(v) G.Combat:SetClickTP(v) end); G.UI:Toggle(aP,"Blink Kill (All Player)",G.State.BlinkKill,function(v) G.Combat:SetBlinkKill(v) end)
	G.UI:Toggle(aP,"Bring All (Hook All)",G.State.BringAll,function(v) G.Combat:SetBringAll(v) end)
	local selBtn=G.Core:New("TextButton",{Size=UDim2.new(1,-6,0,36),Text="Target Hook: [Tap to Select]",BackgroundColor3=G.Theme.Elem,TextColor3=G.Theme.Glow,Font=Enum.Font.GothamBold,TextSize=12},aP); G.Core:New("UICorner",{CornerRadius=UDim.new(0,8)},selBtn)
	selBtn.MouseButton1Click:Connect(function() local nm=G.Combat:CycleTarget(); selBtn.Text="Target Hook: "..nm end)
	G.UI:Toggle(aP,"Hook Selected Player",G.State.HookOn,function(v) G.Combat:SetHook(v) end); G.UI:Btn(aP,"Release All Hook (Lepas)",true,function() G.Combat:ReleaseAll() end)
	G.UI:Toggle(aP,"Instant Interact (Auto E)",G.State.InstantInteract,function(v) G.State.InstantInteract=v end); G.UI:Toggle(aP,"Anti-AFK Protection",G.State.AntiAFK,function(v) G.State.AntiAFK=v end)
	G.UI:Btn(wP,"Teleport to Nearest Player",false,function() G.World:TPNearest() end); G.UI:Btn(wP,"Save Current Waypoint",false,function() G.World:SaveWP() end)
	G.UI:Btn(wP,"Load Saved Waypoint",false,function() G.World:LoadWP() end); G.UI:Slider(wP,"Camera FOV (Zoom)",30,120,G.State.FOV,function(v) G.World:SetFOV(v) end)
	G.UI:Toggle(oP,"Player Glow ESP",G.State.EspOn,function(v) G.Visual:SetESP(v) end); G.UI:Toggle(oP,"FullBright (Map Terang)",G.State.FullBright,function(v) G.Visual:SetFB(v) end)
	G.UI:Toggle(oP,"Ultra HDR Graphics",G.State.UltraGfx,function(v) G.Optimizer:SetHDR(v) end); G.UI:Toggle(oP,"FPS & Ping HUD",G.State.HudOn,function(v) G.Optimizer:SetHUD(v) end)
	local lb=G.Core:New("Frame",{Size=UDim2.new(1,-6,0,62),BackgroundColor3=G.Theme.Elem},oP); G.Core:New("UICorner",{CornerRadius=UDim.new(0,8)},lb)
	logLbl=G.Core:New("TextLabel",{Size=UDim2.new(1,-12,1,-8),Position=UDim2.new(0,6,0,4),BackgroundTransparency=1,TextColor3=G.Theme.Sub,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,Font=Enum.Font.Code,TextSize=10},lb)
	if G.State.SpeedOn then G.Physics:SetSpeed(true) end; if G.State.AntiVoid then G.Combat:SetAntiVoid(true) end; if G.State.GodMode then G.Combat:SetGod(true) end
	G.Live:Log(hc and "Config Loaded — Super Smooth Success" or "Zevox Hub Ready — Super Smooth Success"); G.UI:Notify("NOTIF","Super Smooth Success")
end
task.defer(function() G.Window:Init() end)
