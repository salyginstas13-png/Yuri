local WindUI
for _,u in ipairs({"https://github.com/Footagesus/WindUI/releases/latest/download/main.lua","https://raw.githubusercontent.com/Footagesus/WindUI/main/dist/main.lua"}) do local ok,lib=pcall(function() return loadstring(game:HttpGet(u))() end) if ok and type(lib)=="table" then WindUI=lib break end end
if not WindUI then return end

local Players,RunService,Lighting,Stats,HttpService,ReplicatedStorage,TweenService,UIS,CoreGui=game:GetService("Players"),game:GetService("RunService"),game:GetService("Lighting"),game:GetService("Stats"),game:GetService("HttpService"),game:GetService("ReplicatedStorage"),game:GetService("TweenService"),game:GetService("UserInputService"),game:GetService("CoreGui")
local LP,PLACE_ID=Players.LocalPlayer,126509999114328
if getgenv and getgenv().ProHubCleanup then pcall(getgenv().ProHubCleanup) end

local alive,conns=true,{}
local function bind(s,f) local c=s:Connect(f) table.insert(conns,c) return c end
local function make(cls,p,par) local i=Instance.new(cls) for k,v in pairs(p) do i[k]=v end if par then i.Parent=par end return i end
local function getRoot(c) return c and (c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("Torso") or c:FindFirstChild("UpperTorso") or c.PrimaryPart or c:FindFirstChildWhichIsA("BasePart")) end
local function parseCol(c,fb)
	if typeof(c)=="Color3" then return c end
	if type(c)=="table" then
		if typeof(c.Color)=="Color3" then return c.Color end if typeof(c.Value)=="Color3" then return c.Value end if typeof(c[1])=="Color3" then return c[1] end
		local r,g,b=c.R or c.r,c.G or c.g,c.B or c.b
		if type(r)=="number" and type(g)=="number" and type(b)=="number" then return (r>1 or g>1 or b>1) and Color3.fromRGB(r,g,b) or Color3.new(r,g,b) end
	end
	return fb
end

local hudParent=(function()
	if type(gethui)=="function" then local ok,u=pcall(gethui) if ok and typeof(u)=="Instance" then return u end end
	local ok=pcall(function() local p=Instance.new("Folder") p.Parent=CoreGui p:Destroy() end)
	return ok and CoreGui or LP:WaitForChild("PlayerGui")
end)()
for _,r in ipairs({hudParent,CoreGui,LP:FindFirstChild("PlayerGui")}) do if r then for _,n in ipairs({"ProHubEspOverlay"}) do local o=r:FindFirstChild(n) if o then o:Destroy() end end end end

local execName=(function()
	for _,fn in ipairs({identifyexecutor,getexecutorname,get_executor_name}) do
		if type(fn)=="function" then local ok,n=pcall(fn) if ok and type(n)=="string" and n~="" then local t=n:match("^%s*(.-)%s*$") return t:lower():find("arceus",1,true) and "Arceus X" or t end end
	end
	return "Unknown"
end)()

local WHITE=Color3.fromRGB(255,255,255)
local st={showComments=false,notifications=true,fpsBoost=false,fullbright=false,noFog=false,customFov=false,fov=70,magicCircle=false,magicCircleColor=WHITE,aura=false,auraColor=WHITE,jumpCircle=false,jumpCircleColor=WHITE,worldTint=false,worldTintColor=WHITE,espBox=false,espStyle="Corner",espColor=WHITE,espOpacity=100,espFill=false,espHealth=true,espNames=false,espDistance=false,espMaxDist=500,espLines=false,lineColor=WHITE,lineThickness=1.5,lineOpacity=85,lootEsp=false,lootColor=WHITE,lootLines=false,lootLineColor=WHITE,autoPlant=false,autoFarmTrees=false,fly=false,flySpeed=60,walkSpeed=16,jumpPower=50,infJump=false,noclip=false}

pcall(function()
	if type(hookmetamethod)=="function" then
		local oldIdx
		oldIdx=hookmetamethod(game,"__index",function(self,k)
			if not checkcaller() and typeof(self)=="Instance" and self:IsA("Humanoid") and LP.Character and self:IsDescendantOf(LP.Character) then
				if k=="WalkSpeed" and st.walkSpeed~=16 then return 16 end
				if k=="JumpPower" and st.jumpPower~=50 then return 50 end
				if k=="PlatformStand" and st.fly then return false end
			end
			return oldIdx(self,k)
		end)
	end
end)

pcall(function() WindUI:AddTheme({Name="ProHubDark",Accent="#FFFFFF",Dialog="#0A0A0D",Outline="#22222A",Text="#F2F2F7",Placeholder="#8A8A98",Background="#07070A",Button="#131318",Icon="#FFFFFF"}) end)
local Window=WindUI:CreateWindow({Title="ProHub",Icon="zap",Author="99 Nights In The Forest",Folder="ProHub",Size=UDim2.fromOffset(560,400),MinSize=Vector2.new(440,300),Transparent=true,Theme="ProHubDark",SideBarWidth=160,HasOutline=true})
pcall(function() Window:EditOpenButton({Title="ProHub",Icon="zap",CornerRadius=UDim.new(1,0),StrokeThickness=1.5,Color=ColorSequence.new(Color3.fromRGB(8,8,10),Color3.fromRGB(18,18,22)),OnlyMobile=false,Enabled=true,Draggable=true}) end)
local function notify(m,d) if st.notifications then pcall(function() WindUI:Notify({Title="ProHub",Content=m,Duration=d or 2}) end) end end

local MainTab,CombatTab,VisualsTab,MiscTab,PlayerTab,SettingsTab=Window:Tab({Title="Main",Icon="house"}),Window:Tab({Title="Combat",Icon="swords"}),Window:Tab({Title="Visuals",Icon="eye"}),Window:Tab({Title="Misc",Icon="layers"}),Window:Tab({Title="Player",Icon="user"}),Window:Tab({Title="Settings",Icon="settings"})

local regItems,cfgControls={},{}
local function findCard(t)
	local roots={CoreGui,LP:FindFirstChild("PlayerGui")}
	if type(gethui)=="function" then local ok,h=pcall(gethui) if ok and typeof(h)=="Instance" then table.insert(roots,1,h) end end
	for _,r in ipairs(roots) do if r then for _,o in ipairs(r:GetDescendants()) do if o:IsA("TextLabel") and o.Text==t then local cur=o.Parent while cur and cur.Parent do if cur.Parent:IsA("ScrollingFrame") then return cur,o end cur=cur.Parent end end end end end
end
local function updateCard(it)
	local el=it.elem pcall(function() if el.SetTitle then el:SetTitle(it.title) end end) if not it.desc then return end
	if st.showComments then pcall(function() if el.SetDesc then el:SetDesc(it.desc) end end) end
	local card,lbl=it.card,it.lbl if not card or not card.Parent then card,lbl=findCard(it.title) it.card,it.lbl=card,lbl end if not card then return end
	local usc=card:FindFirstChildOfClass("UISizeConstraint") if it.minY==nil then it.minY=usc and usc.MinSize.Y or 0 it.auto=card.AutomaticSize it.sz=card.Size end
	local uiD=type(el)=="table" and type(el.UIElements)=="table" and el.UIElements.Desc or nil
	if typeof(uiD)=="Instance" and uiD:IsA("TextLabel") then uiD.Visible=st.showComments
	else for _,d in ipairs(card:GetDescendants()) do if d:IsA("TextLabel") and d~=lbl and not d:FindFirstAncestorWhichIsA("GuiButton") and (d.Text=="" or d.Text==it.desc) then d.Visible=st.showComments end end end
	if st.showComments then if usc then usc.MinSize=Vector2.new(usc.MinSize.X,it.minY) end card.AutomaticSize,card.Size=it.auto,it.sz
	else if usc then usc.MinSize=Vector2.new(usc.MinSize.X,0) end card.AutomaticSize=Enum.AutomaticSize.Y end
end
local function reg(e,t,d) table.insert(regItems,{elem=e,title=t,desc=d}) end
local function refreshUI() for _,it in ipairs(regItems) do updateCard(it) end end
local function numVal(v,fb) return type(v)=="number" and v or (type(v)=="table" and tonumber(v.Value or v.Default or v.Current) or fb) end
local function addTog(tab,k,t,d,def,fn,noCfg)
	local el=tab:Toggle({Title=t,Value=def,Callback=function(v) local b=v and true or false if k then st[k]=b end if fn then fn(b) end end}) reg(el,t,d)
	if k and not noCfg then cfgControls[k]={kind="bool",get=function() return st[k] end,set=function(v) st[k]=v pcall(function() el:Set(v) end) if fn then fn(v) end end} end return el
end
local function addSld(tab,k,t,d,mn,mx,df,sp,fn)
	local el=tab:Slider({Title=t,Step=sp,Value={Min=mn,Max=mx,Default=df},Callback=function(v) local n=numVal(v,df) st[k]=n if fn then fn(n) end end}) reg(el,t,d)
	cfgControls[k]={kind="num",get=function() return st[k] end,set=function(v) st[k]=v pcall(function() el:Set(v) end) if fn then fn(v) end end} return el
end
local function addCol(tab,k,t,d,dc)
	local el=tab:Colorpicker({Title=t,Default=dc,Value=dc,Callback=function(c) st[k]=parseCol(c,st[k]) end}) reg(el,t,d)
	cfgControls[k]={kind="col",get=function() return {r=st[k].R,g=st[k].G,b=st[k].B} end,set=function(v) local c=Color3.new(v.r,v.g,v.b) st[k]=c pcall(function() if el.Set then el:Set(c) elseif el.SetValue then el:SetValue(c) end end) end} return el
end
local function addDrp(tab,k,t,d,vals,df,fn)
	local el=tab:Dropdown({Title=t,Values=vals,Value=df,Callback=function(v) local p=type(v)=="table" and (v.Value or v[1]) or v if type(p)=="string" and p~="" then if k then st[k]=p end if fn then fn(p) end end end})
	pcall(function() if el.Set then el:Set(df) end end) reg(el,t,d)
	if k then cfgControls[k]={kind="str",get=function() return st[k] end,set=function(v) st[k]=v pcall(function() el:Set(v) end) if fn then fn(v) end end} end return el
end
local function addBtn(tab,t,d,fn) local el=tab:Button({Title=t,Callback=fn}) reg(el,t,d) return el end

-- Main Tab
local ExecutorInfo=MainTab:Paragraph({Title="Executor Info",Desc="Executor: "..execName})
local PlayerInfo=MainTab:Paragraph({Title="Player Info",Desc=string.format("Account Age: %d days",LP.AccountAge)})
local lastOnline=tostring(#Players:GetPlayers())
local PlaceInfo=MainTab:Paragraph({Title="Place Info",Desc="99 Nights Online: "..lastOnline})
local ServerInfo=MainTab:Paragraph({Title="Server Info",Desc=string.format("Online: %d/%d",#Players:GetPlayers(),Players.MaxPlayers)})
local PingInfo=MainTab:Paragraph({Title="Ping Info",Desc="Ping: 0 ms"})
local FpsInfo=MainTab:Paragraph({Title="Fps Info",Desc="FPS: 60"})
local MatchInfo=MainTab:Paragraph({Title="Match Info",Desc="Day: 0"})

-- Visuals Engine
local fpsCache={active=false,q=nil,sh=Lighting.GlobalShadows,sf=Lighting.ShadowSoftness,w=nil,ef=setmetatable({},{__mode="k"}),sd=setmetatable({},{__mode="k"}),pe=setmetatable({},{__mode="k"})}
local function isProHub(o)
	if not o then return true end if o.Name:find("ProHub",1,true) then return true end
	local p=o.Parent while p and p~=workspace and p~=game do if p.Name:find("ProHub",1,true) then return true end p=p.Parent end return false
end
local function boostObj(o)
	if not st.fpsBoost or isProHub(o) then return end
	if o:IsA("BasePart") then if fpsCache.sd[o]==nil then fpsCache.sd[o]=o.CastShadow end o.CastShadow=false
	elseif o:IsA("ParticleEmitter") or o:IsA("Trail") or o:IsA("Beam") or o:IsA("Smoke") or o:IsA("Fire") or o:IsA("Sparkles") then if fpsCache.ef[o]==nil then fpsCache.ef[o]=o.Enabled end o.Enabled=false end
end
bind(workspace.DescendantAdded,function(o) if alive and st.fpsBoost then boostObj(o) end end)

local function setFpsBoost(on)
	st.fpsBoost=on local tr=workspace:FindFirstChildOfClass("Terrain")
	if on then
		if not fpsCache.active then fpsCache.active=true fpsCache.sh,fpsCache.sf=Lighting.GlobalShadows,Lighting.ShadowSoftness pcall(function() fpsCache.q=settings().Rendering.QualityLevel end) if tr then fpsCache.w={ws=tr.WaterWaveSize,sp=tr.WaterWaveSpeed,wr=tr.WaterReflectance,wt=tr.WaterTransparency} end end
		Lighting.GlobalShadows,Lighting.ShadowSoftness=false,0 pcall(function() settings().Rendering.QualityLevel=Enum.QualityLevel.Level01 end)
		if tr then tr.WaterWaveSize,tr.WaterWaveSpeed,tr.WaterReflectance,tr.WaterTransparency=0,0,0,0 if type(sethiddenproperty)=="function" then pcall(sethiddenproperty,tr,"Decoration",false) end end
		for _,p in ipairs(Lighting:GetChildren()) do if p:IsA("PostEffect") and not p.Name:find("ProHub",1,true) then if fpsCache.pe[p]==nil then fpsCache.pe[p]=p.Enabled end p.Enabled=false end end
		task.spawn(function() local all=workspace:GetDescendants() for i=1,#all do if not st.fpsBoost then break end boostObj(all[i]) if i%800==0 then task.wait() end end end)
	elseif fpsCache.active then
		fpsCache.active=false if not st.fullbright then Lighting.GlobalShadows,Lighting.ShadowSoftness=fpsCache.sh,fpsCache.sf end
		if fpsCache.q then pcall(function() settings().Rendering.QualityLevel=fpsCache.q end) end
		if tr and fpsCache.w then tr.WaterWaveSize,tr.WaterWaveSpeed,tr.WaterReflectance,tr.WaterTransparency=fpsCache.w.ws,fpsCache.w.sp,fpsCache.w.wr,fpsCache.w.wt if type(sethiddenproperty)=="function" then pcall(sethiddenproperty,tr,"Decoration",true) end end
		for p,w in pairs(fpsCache.pe) do if p and p.Parent then p.Enabled=w end end for e,w in pairs(fpsCache.ef) do if e and e.Parent then e.Enabled=w end end for s,w in pairs(fpsCache.sd) do if s and s.Parent then s.CastShadow=w end end
		table.clear(fpsCache.pe) table.clear(fpsCache.ef) table.clear(fpsCache.sd)
	end
end

local origLight={b=Lighting.Brightness,t=Lighting.ClockTime,s=Lighting.GlobalShadows,a=Lighting.Ambient,o=Lighting.OutdoorAmbient}
local function setFullbright(on)
	st.fullbright=on
	if on then origLight={b=Lighting.Brightness,t=Lighting.ClockTime,s=Lighting.GlobalShadows,a=Lighting.Ambient,o=Lighting.OutdoorAmbient} Lighting.Brightness,Lighting.ClockTime,Lighting.GlobalShadows=2,14,false Lighting.Ambient,Lighting.OutdoorAmbient=Color3.fromRGB(178,178,178),Color3.fromRGB(178,178,178)
	else Lighting.Brightness,Lighting.ClockTime,Lighting.GlobalShadows,Lighting.Ambient,Lighting.OutdoorAmbient=origLight.b,origLight.t,st.fpsBoost and false or origLight.s,origLight.a,origLight.o end
end

local origFog,origAtm={e=Lighting.FogEnd,s=Lighting.FogStart},setmetatable({},{__mode="k"})
local function setNoFog(on)
	st.noFog=on
	if on then origFog={e=Lighting.FogEnd,s=Lighting.FogStart} Lighting.FogEnd,Lighting.FogStart=100000,0 for _,v in ipairs(Lighting:GetChildren()) do if v:IsA("Atmosphere") then if origAtm[v]==nil then origAtm[v]=v.Density end v.Density=0 end end
	else Lighting.FogEnd,Lighting.FogStart=origFog.e,origFog.s for a,d in pairs(origAtm) do if a and a.Parent then a.Density=d end end table.clear(origAtm) end
end

local origFov=(workspace.CurrentCamera and workspace.CurrentCamera.FieldOfView) or 70
local function setCustomFov(on) st.customFov=on local cam=workspace.CurrentCamera if cam then if on then origFov=cam.FieldOfView cam.FieldOfView=st.fov else cam.FieldOfView=origFov end end end
local function clearTint() for _,n in ipairs({"ProHubColorCorrection","ProHubBloom"}) do local o=Lighting:FindFirstChild(n) if o then o:Destroy() end end end
local function removeMagicCircle(c) local r=getRoot(c) if not r then return end local mc=r:FindFirstChild("ProHub_MagicCircle") if mc then mc:Destroy() end for _,ch in ipairs(r:GetChildren()) do if ch:IsA("Attachment") and (ch.Name:sub(1,10)=="ProHub_Out" or ch.Name:sub(1,9)=="ProHub_In") then ch:Destroy() end end end

local function spawnJumpCircle()
	local ch=LP.Character local hrp=getRoot(ch) if not hrp then return end
	local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Exclude rp.FilterDescendantsInstances={ch}
	local res=workspace:Raycast(hrp.Position,Vector3.new(0,-6,0),rp) local pos=res and res.Position or (hrp.Position-Vector3.new(0,2.8,0)) local col=st.jumpCircleColor
	pcall(function()
		local p=make("Part",{Name="ProHub_JumpRing",Anchored=true,CanCollide=false,CanQuery=false,CanTouch=false,Transparency=1,Size=Vector3.new(1,0.05,1),CFrame=CFrame.new(pos+Vector3.new(0,0.06,0))},workspace)
		for _,fc in ipairs({Enum.NormalId.Top,Enum.NormalId.Bottom}) do
			local sg=make("SurfaceGui",{Face=fc,CanvasSize=Vector2.new(256,256),LightInfluence=0},p)
			local fr=make("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),Size=UDim2.fromScale(0.88,0.88),BackgroundColor3=col,BackgroundTransparency=0.74},sg) make("UICorner",{CornerRadius=UDim.new(1,0)},fr)
			local s=make("UIStroke",{Color=col,Thickness=7,Transparency=0.05},fr)
			TweenService:Create(fr,TweenInfo.new(0.55),{BackgroundTransparency=1}):Play() TweenService:Create(s,TweenInfo.new(0.55),{Transparency=1,Thickness=1}):Play()
		end
		TweenService:Create(p,TweenInfo.new(0.55,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Size=Vector3.new(8.2,0.05,8.2)}):Play()
		task.delay(0.6,function() if p and p.Parent then p:Destroy() end end)
	end)
end

local auraObjs={}
local function clearAura() for _,v in ipairs(auraObjs) do pcall(function() v:Destroy() end) end table.clear(auraObjs) end
local function ensureAura(ch)
	local hrp,head=getRoot(ch),ch and ch:FindFirstChild("Head") if not hrp or not head or (hrp:FindFirstChild("ProHub_AuraLight") and ch:FindFirstChild("ProHub_AuraFloor")) then return end
	clearAura() local ac=st.auraColor local acL,acB=ac:Lerp(Color3.new(1,1,1),0.35),ac:Lerp(Color3.new(1,1,1),0.65)
	pcall(function()
		table.insert(auraObjs,make("PointLight",{Name="ProHub_AuraLight",Color=ac,Brightness=2.5,Range=11,Enabled=not st.jumpCircle},hrp))
		local fp=make("Part",{Name="ProHub_AuraFloor",Anchored=false,CanCollide=false,CanQuery=false,Massless=true,Transparency=1,Size=Vector3.new(6.8,0.05,6.8),CFrame=hrp.CFrame*CFrame.new(0,-2.85,0)},ch) make("WeldConstraint",{Part0=hrp,Part1=fp},fp)
		for _,fc in ipairs({Enum.NormalId.Top,Enum.NormalId.Bottom}) do
			local fsg=make("SurfaceGui",{Face=fc,CanvasSize=Vector2.new(320,320),LightInfluence=0},fp)
			local gl=make("Frame",{Name="AuraGlow",AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),Size=UDim2.fromScale(0.65,0.65),BackgroundColor3=ac,BackgroundTransparency=0.62,Visible=not st.jumpCircle},fsg) make("UICorner",{CornerRadius=UDim.new(1,0)},gl)
			for i=1,4 do
				local sc=0.94-(i-1)*0.19 local r=make("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),Size=UDim2.fromScale(sc,sc),BackgroundTransparency=1},fsg) make("UICorner",{CornerRadius=UDim.new(1,0)},r)
				local rs=make("UIStroke",{Thickness=7-i,Color=acL},r) make("UIGradient",{Color=ColorSequence.new(ac,Color3.new(1,1,1)),Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(0.45,0.15),NumberSequenceKeypoint.new(0.8,0.75),NumberSequenceKeypoint.new(1,0.95)})},rs)
			end
		end
		table.insert(auraObjs,fp)
		local hp=make("Part",{Name="ProHub_AuraHalo",Anchored=false,CanCollide=false,CanQuery=false,Massless=true,Transparency=1,Size=Vector3.new(3.1,0.05,3.1),CFrame=head.CFrame*CFrame.new(0,1.15,0)*CFrame.Angles(math.rad(15),0,math.rad(-15))},ch) make("WeldConstraint",{Part0=head,Part1=hp},hp)
		for _,fc in ipairs({Enum.NormalId.Top,Enum.NormalId.Bottom}) do
			local hsg=make("SurfaceGui",{Face=fc,AlwaysOnTop=false,CanvasSize=Vector2.new(240,240),LightInfluence=0},hp)
			for i=1,2 do
				local sc=i==1 and 0.84 or 0.72 local hr=make("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),Size=UDim2.fromScale(sc,sc),BackgroundTransparency=1},hsg) make("UICorner",{CornerRadius=UDim.new(1,0)},hr)
				local hs=make("UIStroke",{Thickness=i==1 and 8 or 4,Color=i==1 and acB or ac},hr) make("UIGradient",{Color=ColorSequence.new(ac,Color3.new(1,1,1)),Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(0.7,0.1),NumberSequenceKeypoint.new(1,0.65)})},hs)
			end
		end
		table.insert(auraObjs,hp)
	end)
end

local EspGui=make("ScreenGui",{Name="ProHubEspOverlay",ResetOnSpawn=false,IgnoreGuiInset=true,ZIndexBehavior=Enum.ZIndexBehavior.Sibling},hudParent)
local EspFolder,LinesFolder=make("Folder",{Name="Boxes"},EspGui),make("Folder",{Name="Lines"},EspGui)
local LootBoxesFolder,LootLinesFolder=make("Folder",{Name="LootBoxes"},EspGui),make("Folder",{Name="LootLines"},EspGui)
local espEntries,lineEntries,lootBoxEntries,lootLineEntries,trackedMobs,origHumNames={},{},{},{},{},setmetatable({},{__mode="k"})

local function isPlrChar(o)
	for _,p in ipairs(Players:GetPlayers()) do if p.Character and (o==p.Character or o:IsDescendantOf(p.Character)) then return true end end
	return false
end

local function getMainPart(o)
	if not o then return nil end
	if o:IsA("BasePart") then return o end
	if o:IsA("Model") then return o.PrimaryPart or o:FindFirstChild("HumanoidRootPart") or o:FindFirstChild("Handle") or o:FindFirstChildWhichIsA("BasePart",true) end
end

local lootKw={"chest","crate","supply","drop","gift","present","safe","locker","log","wood","plank","stick","branch","scrap","iron","metal","coin","gold","gem","diamond","ruby","bandage","medkit","heal","ammo","rifle","revolver","gun","pistol","shotgun","spear","axe","sword","katana","machete","meat","steak","ribs","berry","berries","carrot","mushroom","fuel","coal","canister","oil","barrel","biofuel","sapling","bag","sack","flashlight","lantern","key"}
local lootEx={"campfire","bonfire","mainfire","grinder","recycler","scrapper","bench","tree","sapling_tree","wall","door","floor","roof","house","cabin","fence","sign","baseplate","terrain","hitbox","skybox","textbox","chatbox","water","grass","leaf","leaves"}

local function isLootTarget(o)
	if not o or (not o:IsA("Model") and not o:IsA("BasePart")) or isPlrChar(o) or isProHub(o) then return false end
	if o:IsA("Model") and o:FindFirstChildOfClass("Humanoid") then return false end
	local low=o.Name:lower()
	for _,x in ipairs(lootEx) do if low:find(x,1,true) then return false end end
	for _,k in ipairs(lootKw) do if low:find(k,1,true) then
		local bp=getMainPart(o)
		return bp~=nil and bp.Parent~=nil
	end end
	return false
end

local trackedLoot={}
local function regLoot(o)
	if isLootTarget(o) and not trackedLoot[o] then
		trackedLoot[o]=true
		o.AncestryChanged:Connect(function(_,p)
			if not p then
				trackedLoot[o]=nil
				if lootBoxEntries[o] then lootBoxEntries[o]:Destroy() lootBoxEntries[o]=nil end
				if lootLineEntries[o] then lootLineEntries[o]:Destroy() lootLineEntries[o]=nil end
			end
		end)
	end
end

local lastLootScan=0
local function scanLoot()
	local now=os.clock()
	if (now-lastLootScan)<1.1 then return end
	lastLootScan=now
	local itemsFld=workspace:FindFirstChild("Items")
	if itemsFld then
		for _,o in ipairs(itemsFld:GetChildren()) do regLoot(o) end
		for _,o in ipairs(itemsFld:GetDescendants()) do if o:IsA("Model") then regLoot(o) end end
	end
	for _,o in ipairs(workspace:GetChildren()) do
		if o.Name~="Map" and o.Name~="Characters" and o.Name~="Terrain" and o.Name~="Camera" then regLoot(o) end
	end
	local mapFld=workspace:FindFirstChild("Map")
	if mapFld then
		for _,o in ipairs(mapFld:GetDescendants()) do
			if o:IsA("Model") then
				local nl=o.Name:lower()
				if nl:find("chest",1,true) or nl:find("crate",1,true) or nl:find("supply",1,true) or nl:find("gift",1,true) or nl:find("present",1,true) then
					regLoot(o)
				end
			end
		end
	end
end

local function clearLootVisuals()
	for _,f in pairs(lootBoxEntries) do if f and f.Parent then f:Destroy() end end
	for _,l in pairs(lootLineEntries) do if l and l.Parent then l:Destroy() end end
	table.clear(lootBoxEntries)
	table.clear(lootLineEntries)
end

local function updateLootVisuals(cam,cPos,o2D,lTr)
	if not st.lootEsp and not st.lootLines then
		if next(lootBoxEntries)~=nil or next(lootLineEntries)~=nil then clearLootVisuals() end
		return
	end
	if not cam then return end
	scanLoot()

	for obj in pairs(trackedLoot) do
		if not obj or not obj.Parent then
			trackedLoot[obj]=nil
			if lootBoxEntries[obj] then lootBoxEntries[obj]:Destroy() lootBoxEntries[obj]=nil end
			if lootLineEntries[obj] then lootLineEntries[obj]:Destroy() lootLineEntries[obj]=nil end
		else
			local bp=getMainPart(obj)
			local dist=bp and (bp.Position-cPos).Magnitude or 9e9
			local sp,onS=bp and cam:WorldToViewportPoint(bp.Position) or Vector3.new(0,0,-1),false
			if bp then _,onS=cam:WorldToViewportPoint(bp.Position) end

			local bFrm=lootBoxEntries[obj]
			if st.lootEsp and bp and dist<=st.espMaxDist and onS and sp.Z>0.1 then
				if not bFrm or not bFrm.Parent then
					bFrm=make("Frame",{BackgroundTransparency=1,BorderSizePixel=0,ZIndex=2},LootBoxesFolder)
					make("UICorner",{CornerRadius=UDim.new(0,4)},bFrm)
					make("UIStroke",{Thickness=1.35,Transparency=0.15},bFrm)
					make("TextLabel",{AnchorPoint=Vector2.new(0.5,1),Position=UDim2.new(0.5,0,0,-2),Size=UDim2.fromOffset(140,13),BackgroundTransparency=1,TextColor3=Color3.new(1,1,1),TextStrokeColor3=Color3.fromRGB(10,10,14),TextStrokeTransparency=0.35,Font=Enum.Font.GothamBold,TextSize=9,ZIndex=4},bFrm)
					lootBoxEntries[obj]=bFrm
				end
				local extY=obj:IsA("Model") and math.clamp(obj:GetExtentsSize().Y,1.2,5.5) or math.clamp(bp.Size.Y,1.2,4.5)
				local topSp=cam:WorldToViewportPoint(bp.Position+Vector3.new(0,extY*0.5,0))
				local botSp=cam:WorldToViewportPoint(bp.Position-Vector3.new(0,extY*0.5,0))
				local h=math.max(12,math.abs(botSp.Y-topSp.Y))
				local w=math.max(12,h*0.85)
				bFrm.Position,bFrm.Size,bFrm.Visible=UDim2.fromOffset(sp.X-w*0.5,math.min(topSp.Y,botSp.Y)),UDim2.fromOffset(w,h),true
				local strk=bFrm:FindFirstChildOfClass("UIStroke")
				if strk then strk.Color=st.lootColor end
				local lbl=bFrm:FindFirstChildOfClass("TextLabel")
				if lbl then lbl.Text=obj.Name:gsub("_"," ").." ["..math.floor(dist).."m]" end
			elseif bFrm then
				bFrm.Visible=false
			end

			local lFrm=lootLineEntries[obj]
			if st.lootLines and bp and dist<=st.espMaxDist and onS and sp.Z>0.1 then
				if not lFrm or not lFrm.Parent then
					lFrm=make("Frame",{AnchorPoint=Vector2.new(0.5,0.5),BorderSizePixel=0,ZIndex=1},LootLinesFolder)
					lootLineEntries[obj]=lFrm
				end
				local t2=Vector2.new(sp.X,sp.Y) local dl=t2-o2D
				lFrm.Position,lFrm.Size,lFrm.Rotation=UDim2.fromOffset((o2D.X+t2.X)*0.5,(o2D.Y+t2.Y)*0.5),UDim2.fromOffset(dl.Magnitude,st.lineThickness),math.deg(math.atan2(dl.Y,dl.X))
				lFrm.BackgroundColor3,lFrm.BackgroundTransparency,lFrm.Visible=st.lootLineColor,lTr,true
			elseif lFrm then
				lFrm.Visible=false
			end
		end
	end
end

local function cleanupEsp(k) if espEntries[k] and espEntries[k].root then espEntries[k].root:Destroy() end espEntries[k]=nil if lineEntries[k] then lineEntries[k]:Destroy() end lineEntries[k]=nil end
local function regMob(m)
	if not m or not m:IsA("Model") or m==LP.Character or trackedMobs[m] or Players:GetPlayerFromCharacter(m) then return end
	local h=m:FindFirstChildOfClass("Humanoid") if h and h.Health>0 then trackedMobs[m]=true m.AncestryChanged:Connect(function(_,p) if not p then trackedMobs[m]=nil cleanupEsp(m) end end) end
end
local function scanMobs()
	for _,fn in ipairs({"Characters","Enemies","NPCs","Mobs"}) do local f=workspace:FindFirstChild(fn) if f then for _,ch in ipairs(f:GetChildren()) do regMob(ch) end end end
	for _,ch in ipairs(workspace:GetChildren()) do regMob(ch) end
end
scanMobs() task.spawn(function() while alive do task.wait(1.2) if st.espBox or st.espLines then pcall(scanMobs) end end end)
local function restoreNicks() for h,p in pairs(origHumNames) do if h and h.Parent then pcall(function() h.DisplayDistanceType,h.HealthDisplayType=p.D,p.H end) end end table.clear(origHumNames) end

local function getEspBox(k,txt)
	local e=espEntries[k] if e and e.root and e.root.Parent then return e end
	local root=make("Frame",{BackgroundTransparency=1,BorderSizePixel=0,Visible=false,ZIndex=3},EspFolder)
	local fill=make("Frame",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,BorderSizePixel=0,ZIndex=3},root) local fc=make("UICorner",{},fill)
	local out=make("Frame",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,BorderSizePixel=0,Visible=false,ZIndex=4},root) local oc=make("UICorner",{},out) local os=make("UIStroke",{Thickness=1.5},out)
	local corners={}
	for idx,d in ipairs({{Vector2.new(0,0),UDim2.fromScale(0,0),true},{Vector2.new(0,0),UDim2.fromScale(0,0),false},{Vector2.new(1,0),UDim2.fromScale(1,0),true},{Vector2.new(1,0),UDim2.fromScale(1,0),false},{Vector2.new(0,1),UDim2.fromScale(0,1),true},{Vector2.new(0,1),UDim2.fromScale(0,1),false},{Vector2.new(1,1),UDim2.fromScale(1,1),true},{Vector2.new(1,1),UDim2.fromScale(1,1),false}}) do
		corners[idx]={f=make("Frame",{AnchorPoint=d[1],Position=d[2],BorderSizePixel=0,ZIndex=5},root),h=d[3]}
	end
	local hpBg=make("Frame",{AnchorPoint=Vector2.new(1,0),Position=UDim2.new(0,-4,0,0),Size=UDim2.new(0,3,1,0),BackgroundColor3=Color3.fromRGB(12,12,16),BackgroundTransparency=0.3,BorderSizePixel=0,ZIndex=4},root) make("UICorner",{CornerRadius=UDim.new(1,0)},hpBg)
	local hpFill=make("Frame",{AnchorPoint=Vector2.new(0,1),Position=UDim2.fromScale(0,1),Size=UDim2.fromScale(1,1),BorderSizePixel=0,ZIndex=5},hpBg) make("UICorner",{CornerRadius=UDim.new(1,0)},hpFill)
	local nLbl=make("TextLabel",{AnchorPoint=Vector2.new(0.5,1),Position=UDim2.new(0.5,0,0,-3),Size=UDim2.fromOffset(160,14),BackgroundTransparency=1,Text=txt,TextColor3=Color3.new(1,1,1),TextStrokeColor3=Color3.fromRGB(10,10,14),TextStrokeTransparency=0.35,Font=Enum.Font.GothamBold,TextSize=10,ZIndex=6},root)
	local dLbl=make("TextLabel",{AnchorPoint=Vector2.new(0.5,0),Position=UDim2.new(0.5,0,1,3),Size=UDim2.fromOffset(120,13),BackgroundTransparency=1,TextColor3=Color3.fromRGB(220,220,230),TextStrokeColor3=Color3.fromRGB(10,10,14),TextStrokeTransparency=0.35,Font=Enum.Font.GothamBold,TextSize=9,Visible=false,ZIndex=6},root)
	e={root=root,fill=fill,fc=fc,out=out,oc=oc,os=os,corners=corners,hpBg=hpBg,hpFill=hpFill,nLbl=nLbl,dLbl=dLbl} espEntries[k]=e return e
end
bind(Players.PlayerRemoving,cleanupEsp)

local function drawEntity(k,ch,dName,isPlr,cam,cPos,hideN,sTr,fTr,isC,rad,o2D,lTr)
	local hum,hrp=ch and ch:FindFirstChildOfClass("Humanoid"),getRoot(ch)
	if isPlr and hum then
		if hideN then
			if not origHumNames[hum] then origHumNames[hum]={D=hum.DisplayDistanceType,H=hum.HealthDisplayType} end
			if hum.DisplayDistanceType~=Enum.HumanoidDisplayDistanceType.None then hum.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None end
			if hum.HealthDisplayType~=Enum.HumanoidHealthDisplayType.AlwaysOff then hum.HealthDisplayType=Enum.HumanoidHealthDisplayType.AlwaysOff end
		elseif origHumNames[hum] then local p=origHumNames[hum] pcall(function() hum.DisplayDistanceType,hum.HealthDisplayType=p.D,p.H end) origHumNames[hum]=nil end
	end
	local ok=hum and hum.Health>0 and hrp local dist=ok and (hrp.Position-cPos).Magnitude or 9e9
	if st.espBox then
		local e=espEntries[k]
		if ok and dist<=st.espMaxDist then
			local head=ch:FindFirstChild("Head") local hh=math.clamp(ch:GetExtentsSize().Y*0.52,1.0,3.1)
			local tW=(head and head~=hrp) and (head.Position+Vector3.new(0,head.Size.Y*0.5+0.3,0)) or (hrp.Position+Vector3.new(0,hh,0))
			local tSp,onT=cam:WorldToViewportPoint(tW) local bSp,onB=cam:WorldToViewportPoint(hrp.Position-Vector3.new(0,hh,0))
			if (onT or onB) and tSp.Z>0.1 and bSp.Z>0.1 then
				e=getEspBox(k,dName) local h=math.max(14,math.abs(bSp.Y-tSp.Y)) local w=math.max(11,h*(isPlr and 0.58 or 0.72))
				e.root.Position,e.root.Size,e.root.Visible=UDim2.fromOffset((tSp.X+bSp.X)*0.5-w*0.5,math.min(tSp.Y,bSp.Y)),UDim2.fromOffset(w,h),true
				e.fill.BackgroundColor3,e.fill.BackgroundTransparency,e.fc.CornerRadius=st.espColor,fTr,rad e.out.Visible=not isC
				if not isC then e.oc.CornerRadius,e.os.Color,e.os.Transparency=rad,st.espColor,sTr end
				local sl=math.clamp(math.floor(w*0.28),4,16)
				for _,c in ipairs(e.corners) do c.f.Visible=isC if isC then c.f.BackgroundColor3,c.f.BackgroundTransparency,c.f.Size=st.espColor,sTr,c.h and UDim2.fromOffset(sl,1.5) or UDim2.fromOffset(1.5,sl) end end
				e.hpBg.Visible=st.espHealth if st.espHealth then local fr=math.clamp(hum.Health/math.max(hum.MaxHealth,1),0,1) e.hpFill.Size,e.hpFill.BackgroundColor3=UDim2.fromScale(1,fr),Color3.fromHSV(fr*0.33,0.85,0.95) end
				e.nLbl.Visible=st.espNames if st.espNames then e.nLbl.Text=dName end e.dLbl.Visible=st.espDistance if st.espDistance then e.dLbl.Text=tostring(math.floor(dist)).."M" end
			elseif e and e.root then e.root.Visible=false end
		elseif e and e.root then e.root.Visible=false end
	end
	if st.espLines then
		local ln=lineEntries[k]
		if ok and dist<=st.espMaxDist then
			local sp,onS=cam:WorldToViewportPoint(hrp.Position)
			if onS and sp.Z>0.1 then
				if not ln or not ln.Parent then ln=make("Frame",{AnchorPoint=Vector2.new(0.5,0.5),BorderSizePixel=0,ZIndex=2},LinesFolder) lineEntries[k]=ln end
				local t2=Vector2.new(sp.X,sp.Y) local dl=t2-o2D
				ln.Position,ln.Size,ln.Rotation=UDim2.fromOffset((o2D.X+t2.X)*0.5,(o2D.Y+t2.Y)*0.5),UDim2.fromOffset(dl.Magnitude,st.lineThickness),math.deg(math.atan2(dl.Y,dl.X))
				ln.BackgroundColor3,ln.BackgroundTransparency,ln.Visible=st.lineColor,lTr,true
			elseif ln then ln.Visible=false end
		elseif ln then ln.Visible=false end
	end
end

local lastJC,wasAir,mcAng=0,false,0
local mcRay=RaycastParams.new() mcRay.FilterType=Enum.RaycastFilterType.Exclude

local function updateVisuals(dt)
	local cam=workspace.CurrentCamera
	if st.fpsBoost then Lighting.GlobalShadows,Lighting.ShadowSoftness=false,0 end
	if st.fullbright then Lighting.Brightness,Lighting.ClockTime,Lighting.GlobalShadows,Lighting.Ambient,Lighting.OutdoorAmbient=2,14,false,Color3.fromRGB(178,178,178),Color3.fromRGB(178,178,178) end
	if st.noFog then Lighting.FogEnd=100000 for _,v in ipairs(Lighting:GetChildren()) do if v:IsA("Atmosphere") then if origAtm[v]==nil then origAtm[v]=v.Density end v.Density=0 end end end
	if st.customFov and cam and math.abs(cam.FieldOfView-st.fov)>0.1 then cam.FieldOfView=st.fov end
	if st.worldTint then
		local cc=Lighting:FindFirstChild("ProHubColorCorrection") or make("ColorCorrectionEffect",{Name="ProHubColorCorrection",Saturation=0.18,Contrast=0.08},Lighting) cc.Enabled,cc.TintColor=true,st.worldTintColor
		local bl=Lighting:FindFirstChild("ProHubBloom") or make("BloomEffect",{Name="ProHubBloom",Intensity=0.45,Size=22,Threshold=1.15},Lighting) bl.Enabled=true
	else clearTint() end

	local myHum=LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
	if myHum then
		local s=myHum:GetState() local air=(s==Enum.HumanoidStateType.Jumping or s==Enum.HumanoidStateType.Freefall or myHum.FloorMaterial==Enum.Material.Air)
		if wasAir and not air and st.jumpCircle and (tick()-lastJC)>0.15 then lastJC=tick() spawnJumpCircle() end wasAir=air
	end

	local hrp=getRoot(LP.Character)
	if st.magicCircle and hrp then
		local mc=hrp:FindFirstChild("ProHub_MagicCircle")
		if not mc then
			mc=make("Folder",{Name="ProHub_MagicCircle"},hrp) local oa,ia={},{}
			for i=1,20 do oa[i]=hrp:FindFirstChild("ProHub_Out"..i) or make("Attachment",{Name="ProHub_Out"..i},hrp) ia[i]=hrp:FindFirstChild("ProHub_In"..i) or make("Attachment",{Name="ProHub_In"..i},hrp) end
			local function bm(a,b,w) make("Beam",{Name="ProHub_MCBeam",Attachment0=a,Attachment1=b,Width0=w,Width1=w,FaceCamera=true,LightEmission=1,Transparency=NumberSequence.new(0)},mc) end
			for i=1,20 do local n=(i==20) and 1 or (i+1) bm(oa[i],oa[n],0.18) bm(ia[i],ia[n],0.13) end
			bm(ia[1],ia[9],0.2) bm(ia[9],ia[17],0.2) bm(ia[17],ia[5],0.2) bm(ia[5],ia[13],0.2) bm(ia[13],ia[1],0.2)
		end
		local fOff=-2.85 if LP.Character then mcRay.FilterDescendantsInstances={LP.Character} local hit=workspace:Raycast(hrp.Position,Vector3.new(0,-6,0),mcRay) if hit then fOff=math.clamp(hit.Position.Y-hrp.Position.Y+0.08,-4.5,-2.0) end end
		mcAng=(mcAng+(dt or 0.016)*math.rad(55))%(math.pi*2)
		for i=1,20 do local a=mcAng+math.rad((i-1)*18) local o1,o2=hrp:FindFirstChild("ProHub_Out"..i),hrp:FindFirstChild("ProHub_In"..i) if o1 then o1.Position=Vector3.new(math.cos(a)*4.3,fOff,math.sin(a)*4.3) end if o2 then o2.Position=Vector3.new(math.cos(a)*3.65,fOff,math.sin(a)*3.65) end end
		local cs=ColorSequence.new(st.magicCircleColor) for _,b in ipairs(mc:GetChildren()) do if b:IsA("Beam") then b.Enabled,b.Color=true,cs end end
	elseif hrp then removeMagicCircle(LP.Character) end

	if st.aura and LP.Character then
		ensureAura(LP.Character) local ac=st.auraColor local acL,acB=ac:Lerp(Color3.new(1,1,1),0.35),ac:Lerp(Color3.new(1,1,1),0.65)
		local pl=hrp and hrp:FindFirstChild("ProHub_AuraLight") if pl then pl.Enabled,pl.Color=not st.jumpCircle,ac end
		for _,pn in ipairs({"ProHub_AuraFloor","ProHub_AuraHalo"}) do
			local ap=LP.Character:FindFirstChild(pn)
			if ap then for i,d in ipairs(ap:GetDescendants()) do if d:IsA("UIGradient") then d.Rotation,d.Color=(tick()*(150+i*40))%360,ColorSequence.new(ac,Color3.new(1,1,1)) elseif d:IsA("UIStroke") then d.Color=(pn=="ProHub_AuraHalo" and d.Thickness==8) and acB or acL elseif d.Name=="AuraGlow" then d.Visible,d.BackgroundColor3=not st.jumpCircle,ac end end end
		end
	elseif #auraObjs>0 then clearAura() end

	if not cam then return end
	local cPos,hideN=cam.CFrame.Position,st.espBox and st.espNames
	if not st.espBox then for _,e in pairs(espEntries) do if e.root then e.root.Visible=false end end if next(origHumNames)~=nil then restoreNicks() end end
	if not st.espLines then for _,l in pairs(lineEntries) do if l then l.Visible=false end end end
	local sTr,fTr=1-(math.clamp(st.espOpacity,0,100)/100),st.espFill and math.clamp(1-(st.espOpacity/100)*0.25,0.75,1) or 1
	local isC,rad=(st.espStyle=="Corner"),(st.espStyle=="Rounded") and UDim.new(0,6) or UDim.new(0,0)
	local o2D,lTr=Vector2.new(cam.ViewportSize.X*0.5,cam.ViewportSize.Y),1-(math.clamp(st.lineOpacity,0,100)/100)
	for _,p in ipairs(Players:GetPlayers()) do if p~=LP then drawEntity(p,p.Character,p.DisplayName,true,cam,cPos,hideN,sTr,fTr,isC,rad,o2D,lTr) end end
	for m in pairs(trackedMobs) do if m and m.Parent and m~=LP.Character then drawEntity(m,m,m.Name:gsub("_"," "),false,cam,cPos,false,sTr,fTr,isC,rad,o2D,lTr) else trackedMobs[m]=nil cleanupEsp(m) end end
	pcall(updateLootVisuals,cam,cPos,o2D,lTr)
end

-- Visuals Tab
local syncVis,MCTog,AuraTog=false,nil,nil
addTog(VisualsTab,"fpsBoost","Fps Boost","Maximizes FPS without altering textures",false,setFpsBoost)
MCTog=addTog(VisualsTab,"magicCircle","Magic Circle","Rotating magic pentagram circle under your feet",false,function(v) if syncVis then return end if v and st.aura then syncVis=true st.aura=false clearAura() if AuraTog then pcall(function() AuraTog:Set(false) end) end syncVis=false elseif not v then removeMagicCircle(LP.Character) end end)
addCol(VisualsTab,"magicCircleColor","Magic Circle Color","Sets Magic Circle color",WHITE)
AuraTog=addTog(VisualsTab,"aura","Aura","Floor rings, tilted halo, and glow light",false,function(v) if syncVis then return end if v then syncVis=true if st.magicCircle then st.magicCircle=false removeMagicCircle(LP.Character) if MCTog then pcall(function() MCTog:Set(false) end) end end syncVis=false else clearAura() end end)
addCol(VisualsTab,"auraColor","Aura Color","Sets Aura color",WHITE)
addTog(VisualsTab,"jumpCircle","Jump Circles","Expanding glowing ring on landing",false)
addCol(VisualsTab,"jumpCircleColor","Jump Circles Color","Sets Jump Circles color",WHITE)
addTog(VisualsTab,"worldTint","World Bloom & Tint","Applies soft bloom and world color tint",false,function(v) if not v then clearTint() end end)
addCol(VisualsTab,"worldTintColor","World Tint Color","Sets world lighting tint",WHITE)
addTog(VisualsTab,"espBox","ESP Box","Boxes around players and mobs",false,function(v) if not v then restoreNicks() end end)
addDrp(VisualsTab,"espStyle","Box Style","Corner, Full, or Rounded ESP box",{"Corner","Full","Rounded"},"Corner")
addCol(VisualsTab,"espColor","Box Color","Sets ESP box color",WHITE)
addSld(VisualsTab,"espOpacity","Box Opacity","ESP box opacity",10,100,100,1)
addTog(VisualsTab,"espFill","Fill Box","Subtle fill inside ESP boxes",false)
addTog(VisualsTab,"espHealth","Health Bar","Health bar next to ESP box",true)
addTog(VisualsTab,"espNames","Show Names","Shows player and mob names",false,function(v) if not v then restoreNicks() end end)
addTog(VisualsTab,"espDistance","Show Distance","Shows distance in meters",false)
addTog(VisualsTab,"espLines","ESP Lines","Tracer lines to players and mobs",false)
addCol(VisualsTab,"lineColor","Line Color","Sets tracer line color",WHITE)
addSld(VisualsTab,"lineThickness","Line Thickness","Tracer line thickness",1,5,1.5,0.5)
addSld(VisualsTab,"lineOpacity","Line Opacity","Tracer line opacity",10,100,85,1)
addTog(VisualsTab,"lootEsp","Loot ESP","Shows boxes and labels over chests and loot items",false,function(v) if not v then clearLootVisuals() end end)
addCol(VisualsTab,"lootColor","Loot ESP Color","Sets Loot ESP box color",WHITE)
addTog(VisualsTab,"lootLines","Lines Loot","Draws tracer lines from bottom of screen to chests and loot",false,function(v) if not v then clearLootVisuals() end end)
addCol(VisualsTab,"lootLineColor","Loot Lines Color","Sets Loot tracer line color",WHITE)
addSld(VisualsTab,"espMaxDist","ESP Max Distance","Max render distance for ESP boxes and lines",50,2000,500,25)
addTog(VisualsTab,"fullbright","Fullbright","Brightens the entire map",false,setFullbright)
addTog(VisualsTab,"noFog","No Fog","Removes distance fog",false,setNoFog)
addTog(VisualsTab,"customFov","Custom Fov","Enables custom FOV",false,setCustomFov)
addSld(VisualsTab,"fov","Fov","Camera field of view",50,120,70,1,function(v) if st.customFov and workspace.CurrentCamera then workspace.CurrentCamera.FieldOfView=v end end)

-- Misc Tab (VoidWare Bring Iron To Recycler, Bring Wood/Fuel/Coins, Teleport To Nearest Chest, Auto Plant To You, Auto Farm Trees)
local bringBusy=false
local woodKw={"log","wood","plank","stick","branch","timber"}
local woodEx={"campfire","bonfire","mainfire","wall","bench","chest","tree","sapling","sign","fence","house","cabin","table","door","chair","plank_wall","floor","roof"}

local fuelKw={"fuel","coal","charcoal","canister","oil","barrel","biofuel","gas","jerry","pelt","skin","hide","cultist"}
local fuelEx={"campfire","bonfire","mainfire","log","wood","plank","stick","branch","timber","tree","sapling"}

local ironKw={"iron","scrap","bolt","metal","fan","radio","tyre","tire","engine","gear","spring","nail","microwave","washing","anvil","can","battery","wire","electronic","tech","ufo","satellite","fridge","toaster","lamp"}
local ironEx={"grinder","recycler","scrapper","bench","anvil_prop","campfire","bonfire","mainfire","wall","door","chest","tree","wood","log"}

local coinKw={"coin","coins","gold","gem","gems","diamond","ruby","emerald","cash","money","bill","token","star","ring","bracelet","necklace","crown","medal"}
local coinEx={"campfire","bonfire","mainfire","grinder","recycler","scrapper","wall","door","tree","wood","log","chest"}

local chestKw={"chest","crate","supply","drop","gift","present","safe","locker","vault"}
local chestEx={"hitbox","skybox","textbox","chatbox","tree","wood","log","campfire","bonfire","mainfire","grinder","recycler"}

local treeKw={"tree","pine","oak","birch","spruce","fir","redwood","willow","deadtree"}
local treeEx={"log","wood","plank","stick","branch","timber","sapling","seed","stump","chopped","fallen","bench","sign","house","cabin","campfire","bonfire","mainfire","wall","fence"}
local axeKw={"axe","hatchet","chainsaw","saw"}

local function findCampfireCFrame()
	local map=workspace:FindFirstChild("Map")
	local cg=map and map:FindFirstChild("Campground")
	local fire=(cg and (cg:FindFirstChild("MainFire") or cg:FindFirstChild("Campfire") or cg:FindFirstChild("Bonfire")))
		or workspace:FindFirstChild("MainFire",true) or workspace:FindFirstChild("Campfire",true) or workspace:FindFirstChild("Bonfire",true)
	if fire then
		if fire:IsA("BasePart") then return fire.CFrame,fire,fire end
		local zone=fire:FindFirstChild("InnerTouchZone",true) or fire:FindFirstChild("TouchZone",true) or fire:FindFirstChild("Center",true) or fire:FindFirstChild("FirePart",true)
		local pt=(zone and zone:IsA("BasePart")) and zone or getMainPart(fire)
		if pt then return pt.CFrame,pt,fire end
	end
	local r=getRoot(LP.Character)
	return r and r.CFrame or CFrame.new(0,10,0),r,nil
end

local function findRecyclerTarget()
	local map=workspace:FindFirstChild("Map")
	local cg=map and map:FindFirstChild("Campground")
	local rec=(cg and (cg:FindFirstChild("Grinder",true) or cg:FindFirstChild("Recycler",true) or cg:FindFirstChild("Scrapper",true) or cg:FindFirstChild("CraftingBench",true)))
		or workspace:FindFirstChild("Grinder",true) or workspace:FindFirstChild("Recycler",true) or workspace:FindFirstChild("Scrapper",true)
	if rec then
		local zone=rec:FindFirstChild("InnerTouchZone",true) or rec:FindFirstChild("TouchZone",true) or rec:FindFirstChild("DropZone",true) or rec:FindFirstChild("GrindZone",true) or rec:FindFirstChild("ScrapZone",true)
		if not zone then
			for _,d in ipairs(rec:GetDescendants()) do
				if d:IsA("BasePart") and (d.Name:lower():find("touch",1,true) or d.Name:lower():find("drop",1,true) or d.Name:lower():find("zone",1,true)) then zone=d break end
			end
		end
		local zp=(zone and zone:IsA("BasePart")) and zone or getMainPart(rec)
		local pos=zp and zp.Position or (rec:IsA("Model") and rec:GetBoundingBox().Position or rec.Position)
		return CFrame.new(pos),zp,rec
	end
	local cf,zp,stObj=findCampfireCFrame()
	return cf*CFrame.new(12,0,0),zp,stObj
end

local function matchesFilter(o,kw,ex)
	if not o or (not o:IsA("Model") and not o:IsA("BasePart")) or isPlrChar(o) or isProHub(o) then return false end
	if o:IsA("BasePart") and o.Anchored then return false end
	if o:IsA("Model") then
		local hm=o:FindFirstChildOfClass("Humanoid")
		if hm and hm.Health>0 then return false end
		local bp=getMainPart(o)
		if not bp or bp.Anchored then return false end
	end
	local low=o.Name:lower()
	for _,x in ipairs(ex) do if low:find(x,1,true) then return false end end
	for _,k in ipairs(kw) do if low:find(k,1,true) then return true end end
	return false
end

local function collectMatchingItems(kw,ex)
	local matched,seen={},{}
	local itemsFld=workspace:FindFirstChild("Items")
	if itemsFld then
		for _,o in ipairs(itemsFld:GetChildren()) do
			if not seen[o] and matchesFilter(o,kw,ex) then seen[o]=true table.insert(matched,o) end
		end
		for _,o in ipairs(itemsFld:GetDescendants()) do
			if o:IsA("Model") and not seen[o] and matchesFilter(o,kw,ex) then seen[o]=true table.insert(matched,o) end
		end
	end
	for _,cont in ipairs({workspace:FindFirstChild("Characters"),workspace}) do
		if cont then
			for _,o in ipairs(cont:GetChildren()) do
				if not seen[o] and matchesFilter(o,kw,ex) then seen[o]=true table.insert(matched,o) end
			end
		end
	end
	return matched
end

-- VoidWare-Style Bring All Iron To Recycler
local function bringIronToRecyclerVoidWare()
	if bringBusy then return end
	bringBusy=true
	task.spawn(function()
		local targetCF,zonePart,stationObj=findRecyclerTarget()
		local matched=collectMatchingItems(ironKw,ironEx)
		if #matched==0 then bringBusy=false notify("No iron found") return end

		local remFolder=ReplicatedStorage:FindFirstChild("RemoteEvents")
		local startDrag=remFolder and (remFolder:FindFirstChild("RequestStartDraggingItem") or remFolder:FindFirstChild("StartDraggingItem"))
		local stopDrag=remFolder and (remFolder:FindFirstChild("StopDraggingItem") or remFolder:FindFirstChild("RequestStopDraggingItem"))

		local recyclerRemotes={}
		if remFolder then
			for _,r in ipairs(remFolder:GetChildren()) do
				if r:IsA("RemoteEvent") then
					local rn=r.Name:lower()
					if rn:find("recycl",1,true) or rn:find("grind",1,true) or rn:find("scrap",1,true) then
						table.insert(recyclerRemotes,r)
					end
				end
			end
		end

		local myRoot=getRoot(LP.Character)
		local savedCF=myRoot and myRoot.CFrame or nil
		if myRoot then
			myRoot.AssemblyLinearVelocity,myRoot.AssemblyAngularVelocity=Vector3.zero,Vector3.zero
			myRoot.CFrame=CFrame.new(targetCF.Position+Vector3.new(0,3.5,5.5),targetCF.Position)
			task.wait(0.06)
		end

		local touchTargets={}
		if zonePart and zonePart:IsA("BasePart") then table.insert(touchTargets,zonePart) end
		if stationObj then
			for _,d in ipairs(stationObj:GetDescendants()) do
				if d:IsA("BasePart") and #touchTargets<6 then table.insert(touchTargets,d) end
			end
		end

		local count=0
		for idx,obj in ipairs(matched) do
			if obj and obj.Parent then
				count+=1
				local angle=(idx*2.39996)
				local rad=(idx%4)*0.35
				local dropPos=targetCF.Position+Vector3.new(math.cos(angle)*rad,2.4+((idx%5)*0.35),math.sin(angle)*rad)
				local dropCF=CFrame.new(dropPos)*CFrame.Angles(0,angle,0)
				local savedCol={}

				if startDrag and startDrag:IsA("RemoteEvent") then
					pcall(function() startDrag:FireServer(obj) end)
				end

				if obj:IsA("Model") then
					for _,bp in ipairs(obj:GetDescendants()) do
						if bp:IsA("BasePart") then
							savedCol[bp]=bp.CanCollide
							bp.CanCollide=true
							bp.AssemblyLinearVelocity=Vector3.new(0,-30,0)
							bp.AssemblyAngularVelocity=Vector3.zero
						end
					end
					pcall(function() obj:PivotTo(dropCF) end)
				elseif obj:IsA("BasePart") then
					savedCol[obj]=obj.CanCollide
					obj.CanCollide=true
					obj.CFrame=dropCF
					obj.AssemblyLinearVelocity=Vector3.new(0,-30,0)
					obj.AssemblyAngularVelocity=Vector3.zero
				end

				for _,rr in ipairs(recyclerRemotes) do
					pcall(function() rr:FireServer(obj) end)
					if stationObj then pcall(function() rr:FireServer(stationObj,obj) end) end
				end

				if type(firetouchinterest)=="function" then
					local mainBp=getMainPart(obj)
					if mainBp and mainBp.Parent then
						for _,zt in ipairs(touchTargets) do
							if zt and zt.Parent then
								pcall(function()
									firetouchinterest(mainBp,zt,0)
									firetouchinterest(mainBp,zt,1)
								end)
							end
						end
					end
				end

				task.wait(0.025)

				if stopDrag and stopDrag:IsA("RemoteEvent") and obj.Parent then
					pcall(function() stopDrag:FireServer(obj) end)
				end

				task.delay(0.3,function()
					for bp,was in pairs(savedCol) do if bp and bp.Parent then bp.CanCollide=was end end
				end)
			end
		end

		if stationObj then
			for _,d in ipairs(stationObj:GetDescendants()) do
				if d:IsA("ProximityPrompt") and type(fireproximityprompt)=="function" then pcall(fireproximityprompt,d) end
				if d:IsA("ClickDetector") and type(fireclickdetector)=="function" then pcall(fireclickdetector,d) end
			end
		end

		task.wait(0.12)
		if savedCF and myRoot and myRoot.Parent then
			myRoot.AssemblyLinearVelocity,myRoot.AssemblyAngularVelocity,myRoot.CFrame=Vector3.zero,Vector3.zero,savedCF
		end

		bringBusy=false
		notify("Brought iron to recycler: "..count)
	end)
end

local function bringItemsGeneric(getTargetFn,keywords,excludes,touchStation,doneLabel)
	if bringBusy then return end
	bringBusy=true
	task.spawn(function()
		local targetCF,zonePart,stationObj=getTargetFn()
		local matched=collectMatchingItems(keywords,excludes)
		if #matched==0 then bringBusy=false notify("No "..doneLabel:lower().." found") return end

		local remFolder=ReplicatedStorage:FindFirstChild("RemoteEvents")
		local startDrag=remFolder and (remFolder:FindFirstChild("RequestStartDraggingItem") or remFolder:FindFirstChild("StartDraggingItem"))
		local stopDrag=remFolder and (remFolder:FindFirstChild("StopDraggingItem") or remFolder:FindFirstChild("RequestStopDraggingItem"))

		local count=0
		for idx,obj in ipairs(matched) do
			if obj and obj.Parent then
				count+=1
				local offset=Vector3.new(((idx%5)-2)*0.9,2.2+math.floor(idx/5)*0.5,((math.floor(idx/5)%5)-2)*0.9)
				local dest=targetCF*CFrame.new(offset)
				if startDrag and startDrag:IsA("RemoteEvent") then pcall(function() startDrag:FireServer(obj) end) end
				if obj:IsA("Model") then
					pcall(function() obj:PivotTo(dest) end)
					for _,bp in ipairs(obj:GetDescendants()) do
						if bp:IsA("BasePart") then bp.AssemblyLinearVelocity,bp.AssemblyAngularVelocity=Vector3.zero,Vector3.zero end
					end
				elseif obj:IsA("BasePart") then
					obj.CFrame,obj.AssemblyLinearVelocity,obj.AssemblyAngularVelocity=dest,Vector3.zero,Vector3.zero
				end
				if stopDrag and stopDrag:IsA("RemoteEvent") then pcall(function() stopDrag:FireServer(obj) end) end

				if touchStation then
					local myRoot=getRoot(LP.Character)
					local bp=getMainPart(obj)
					if type(firetouchinterest)=="function" and bp then
						if zonePart and zonePart:IsA("BasePart") then pcall(function() firetouchinterest(bp,zonePart,0) firetouchinterest(bp,zonePart,1) end) end
						if myRoot then pcall(function() firetouchinterest(myRoot,bp,0) firetouchinterest(myRoot,bp,1) end) end
					end
					for _,d in ipairs(obj:GetDescendants()) do
						if d:IsA("ProximityPrompt") and type(fireproximityprompt)=="function" then pcall(fireproximityprompt,d) end
					end
				end
			end
		end

		if touchStation and stationObj then
			for _,d in ipairs(stationObj:GetDescendants()) do
				if d:IsA("ProximityPrompt") and type(fireproximityprompt)=="function" then pcall(fireproximityprompt,d) end
			end
		end

		bringBusy=false
		notify(doneLabel..": "..count)
	end)
end

-- Teleport To Nearest Chest
local function teleportToNearestChest()
	local myRoot=getRoot(LP.Character)
	if not myRoot then return end
	local bestPart,bestDist=nil,math.huge
	local seen={}

	local function checkChest(o)
		if not o or seen[o] or isPlrChar(o) or isProHub(o) then return end
		if o:IsA("Model") or o:IsA("BasePart") then
			local low=o.Name:lower()
			for _,x in ipairs(chestEx) do if low:find(x,1,true) then return end end
			for _,k in ipairs(chestKw) do
				if low:find(k,1,true) then
					local bp=getMainPart(o)
					if bp and bp.Parent then
						seen[o]=true
						local d=(bp.Position-myRoot.Position).Magnitude
						if d<bestDist then bestDist,bestPart=d,bp end
					end
					return
				end
			end
		end
	end

	local itemsFld=workspace:FindFirstChild("Items")
	if itemsFld then
		for _,o in ipairs(itemsFld:GetChildren()) do checkChest(o) end
		for _,o in ipairs(itemsFld:GetDescendants()) do if o:IsA("Model") then checkChest(o) end end
	end
	for _,o in ipairs(workspace:GetChildren()) do checkChest(o) end
	local mapFld=workspace:FindFirstChild("Map")
	if mapFld then
		for _,o in ipairs(mapFld:GetDescendants()) do if o:IsA("Model") then checkChest(o) end end
	end

	if bestPart then
		myRoot.AssemblyLinearVelocity,myRoot.AssemblyAngularVelocity=Vector3.zero,Vector3.zero
		local goalPos=bestPart.Position+Vector3.new(0,3.2,4.5)
		myRoot.CFrame=CFrame.lookAt(goalPos,bestPart.Position)
		for _,d in ipairs(bestPart.Parent:GetDescendants()) do
			if d:IsA("ProximityPrompt") and type(fireproximityprompt)=="function" then pcall(fireproximityprompt,d) end
		end
		notify("Teleported to nearest chest")
	else
		notify("No chest found")
	end
end

-- Auto Farm Trees (Scans map on toggle, teleports to tree, automatically chops it)
local function isChoppableTree(o)
	if not o or not o:IsA("Model") or isPlrChar(o) or isProHub(o) then return false end
	if o:FindFirstChildOfClass("Humanoid") then return false end
	if o:GetAttribute("Chopped")==true or o:GetAttribute("Cut")==true or o:GetAttribute("Dead")==true then return false end
	local low=o.Name:lower()
	for _,x in ipairs(treeEx) do if low:find(x,1,true) then return false end end
	local isTree=false
	for _,k in ipairs(treeKw) do if low:find(k,1,true) then isTree=true break end end
	if not isTree then return false end
	local hp=o:GetAttribute("Health") or o:GetAttribute("HP") or o:GetAttribute("TreeHealth")
	if type(hp)=="number" and hp<=0 then return false end
	local trunk=o:FindFirstChild("Trunk") or o:FindFirstChild("Stem") or o:FindFirstChild("Hitbox") or getMainPart(o)
	return trunk~=nil and trunk.Anchored
end

local function getTreeChopPart(tree)
	return tree:FindFirstChild("Trunk") or tree:FindFirstChild("Stem") or tree:FindFirstChild("Hitbox") or getMainPart(tree)
end

local function equipAxeForFarm(char,hum)
	local cur=char:FindFirstChildOfClass("Tool")
	if cur then
		local nl=cur.Name:lower()
		for _,k in ipairs(axeKw) do if nl:find(k,1,true) then return cur end end
	end
	local bp=LP:FindFirstChildOfClass("Backpack")
	if bp then
		for _,t in ipairs(bp:GetChildren()) do
			if t:IsA("Tool") then
				local nl=t.Name:lower()
				for _,k in ipairs(axeKw) do
					if nl:find(k,1,true) then
						pcall(function() hum:EquipTool(t) end)
						return t
					end
				end
			end
		end
	end
	return cur
end

local function findNearestMapTree(fromPos)
	local bestTree,bestPart,bestDist=nil,nil,math.huge
	local seen={}
	local function scanCont(cont)
		if not cont then return end
		for _,o in ipairs(cont:GetChildren()) do
			if not seen[o] and isChoppableTree(o) then
				local tp=getTreeChopPart(o)
				if tp and tp.Parent then
					seen[o]=true
					local d=(tp.Position-fromPos).Magnitude
					if d<bestDist then
						bestDist,bestTree,bestPart=d,o,tp
					end
				end
			end
		end
	end

	local map=workspace:FindFirstChild("Map")
	for _,fld in ipairs({
		map and map:FindFirstChild("Foliage"),
		map and map:FindFirstChild("Trees"),
		map and map:FindFirstChild("Forest"),
		map,
		workspace:FindFirstChild("Foliage"),
		workspace:FindFirstChild("Trees"),
		workspace:FindFirstChild("Items"),
		workspace
	}) do
		scanCont(fld)
	end
	return bestTree,bestPart
end

local function chopSingleTreeStep(tree,tp,char,hum,myRoot)
	local tool=equipAxeForFarm(char,hum)
	local remFld=ReplicatedStorage:FindFirstChild("RemoteEvents")
	local dmgRem=remFld and (remFld:FindFirstChild("ToolDamageObject") or remFld:FindFirstChild("DamageObject") or remFld:FindFirstChild("HitObject") or remFld:FindFirstChild("ChopTree"))

	if tool then pcall(function() tool:Activate() end) end
	if dmgRem then
		if dmgRem:IsA("RemoteEvent") then
			pcall(function()
				dmgRem:FireServer(tree,tool,1,tp.CFrame)
				dmgRem:FireServer(tree,tp)
				dmgRem:FireServer(tree)
			end)
		elseif dmgRem:IsA("RemoteFunction") then
			task.spawn(function() pcall(function() dmgRem:InvokeServer(tree,tool,1,tp.CFrame) end) end)
		end
	end
	if type(firetouchinterest)=="function" and tool then
		local hd=tool:FindFirstChild("Handle") or tool:FindFirstChildWhichIsA("BasePart")
		if hd and hd.Parent then
			pcall(function()
				firetouchinterest(hd,tp,0)
				firetouchinterest(hd,tp,1)
				firetouchinterest(myRoot,tp,0)
				firetouchinterest(myRoot,tp,1)
			end)
		end
	end
end

local farmTreesBusy=false
local function runAutoFarmTreesLoop()
	if farmTreesBusy then return end
	farmTreesBusy=true
	task.spawn(function()
		while alive and st.autoFarmTrees do
			local char=LP.Character
			local hum=char and char:FindFirstChildOfClass("Humanoid")
			local myRoot=getRoot(char)
			if char and hum and hum.Health>0 and myRoot then
				local tree,tp=findNearestMapTree(myRoot.Position)
				if tree and tp then
					local standPos=tp.Position+Vector3.new(0,0,4.5)
					myRoot.AssemblyLinearVelocity,myRoot.AssemblyAngularVelocity=Vector3.zero,Vector3.zero
					myRoot.CFrame=CFrame.lookAt(standPos,tp.Position)

					local attempts=0
					while alive and st.autoFarmTrees and tree.Parent and tp.Parent and attempts<35 do
						attempts+=1
						local hp=tree:GetAttribute("Health") or tree:GetAttribute("HP") or tree:GetAttribute("TreeHealth")
						if type(hp)=="number" and hp<=0 then break end
						if (tp.Position-myRoot.Position).Magnitude>10 then
							myRoot.CFrame=CFrame.lookAt(tp.Position+Vector3.new(0,0,4.5),tp.Position)
						end
						pcall(chopSingleTreeStep,tree,tp,char,hum,myRoot)
						task.wait(0.14)
					end
				else
					task.wait(0.6)
				end
			end
			task.wait(0.15)
		end
		farmTreesBusy=false
	end)
end

-- Auto Plant To You
local lastPlantTick=0
local lastPlantPos=nil
local plantRay=RaycastParams.new()
plantRay.FilterType=Enum.RaycastFilterType.Exclude

local function runAutoPlantToYou()
	local char=LP.Character
	local hum=char and char:FindFirstChildOfClass("Humanoid")
	local myRoot=getRoot(char)
	if not char or not hum or hum.Health<=0 or not myRoot then return end

	local now=os.clock()
	if (now-lastPlantTick)<0.18 then return end

	local curPos=myRoot.Position
	if lastPlantPos and (curPos-lastPlantPos).Magnitude<2.4 then return end

	local bp=LP:FindFirstChildOfClass("Backpack")
	local saplingTool=nil
	for _,cont in ipairs({char,bp}) do
		if cont then
			for _,t in ipairs(cont:GetChildren()) do
				if t:IsA("Tool") and t.Name:lower():find("sapling",1,true) then
					saplingTool=t
					break
				end
			end
		end
		if saplingTool then break end
	end

	local worldSapling=nil
	if not saplingTool then
		local itemsFld=workspace:FindFirstChild("Items")
		for _,cont in ipairs({itemsFld,workspace}) do
			if cont then
				for _,o in ipairs(cont:GetChildren()) do
					if (o:IsA("Model") or o:IsA("BasePart")) and o.Name:lower():find("sapling",1,true) then
						worldSapling=o
						break
					end
				end
			end
			if worldSapling then break end
		end
	end

	if not saplingTool and not worldSapling then return end

	plantRay.FilterDescendantsInstances={char}
	local hit=workspace:Raycast(curPos,Vector3.new(0,-8,0),plantRay)
	local groundPos=hit and hit.Position or (curPos-Vector3.new(0,3,0))
	local plantCF=CFrame.new(groundPos)

	lastPlantTick=now
	lastPlantPos=curPos

	local rem=ReplicatedStorage:FindFirstChild("RemoteEvents")
	local plantRemotes={}
	if rem then
		for _,r in ipairs(rem:GetChildren()) do
			if r:IsA("RemoteEvent") and r.Name:lower():find("plant",1,true) then
				table.insert(plantRemotes,r)
			end
		end
	end

	if saplingTool then
		pcall(function()
			if saplingTool.Parent~=char then hum:EquipTool(saplingTool) end
			saplingTool:Activate()
			for _,r in ipairs(saplingTool:GetDescendants()) do
				if r:IsA("RemoteEvent") then
					r:FireServer(groundPos)
					r:FireServer(plantCF)
				end
			end
			for _,pr in ipairs(plantRemotes) do
				pr:FireServer(saplingTool,groundPos)
				pr:FireServer(groundPos)
				pr:FireServer(plantCF)
			end
		end)
	elseif worldSapling then
		local sDrag=rem and (rem:FindFirstChild("RequestStartDraggingItem") or rem:FindFirstChild("StartDraggingItem"))
		local eDrag=rem and (rem:FindFirstChild("StopDraggingItem") or rem:FindFirstChild("RequestStopDraggingItem"))
		pcall(function()
			if sDrag and sDrag:IsA("RemoteEvent") then sDrag:FireServer(worldSapling) end
			if worldSapling:IsA("Model") then
				worldSapling:PivotTo(CFrame.new(groundPos+Vector3.new(0,0.4,0)))
			elseif worldSapling:IsA("BasePart") then
				worldSapling.CFrame=CFrame.new(groundPos+Vector3.new(0,0.4,0))
			end
			for _,pr in ipairs(plantRemotes) do
				pr:FireServer(worldSapling,groundPos)
				pr:FireServer(groundPos)
			end
			for _,d in ipairs(worldSapling:GetDescendants()) do
				if d:IsA("ProximityPrompt") and type(fireproximityprompt)=="function" then fireproximityprompt(d) end
			end
			if eDrag and eDrag:IsA("RemoteEvent") then eDrag:FireServer(worldSapling) end
		end)
	end
end

task.spawn(function()
	while alive do
		if st.autoPlant then
			pcall(runAutoPlantToYou)
			task.wait(0.08)
		else
			task.wait(0.25)
		end
	end
end)

addTog(MiscTab,"autoFarmTrees","Auto Farm Trees","Scans the map, teleports to trees, and automatically chops them",false,function(v)
	if v then runAutoFarmTreesLoop() end
end)

addTog(MiscTab,"autoPlant","Auto Plant To You","Automatically plants saplings under your feet as you walk",false,function(v)
	if v then lastPlantPos=nil end
end)

addBtn(MiscTab,"Teleport To Nearest Chest","Teleports you to the nearest chest on the map",teleportToNearestChest)

addBtn(MiscTab,"Bring All Coins","Brings all coins and valuables to you",function()
	bringItemsGeneric(function()
		local r=getRoot(LP.Character)
		return r and r.CFrame or CFrame.new(0,10,0),r,nil
	end,coinKw,coinEx,true,"Brought coins")
end)

addBtn(MiscTab,"Bring All Wood In Bonfire","Brings all wood/logs to the campfire",function()
	bringItemsGeneric(findCampfireCFrame,woodKw,woodEx,true,"Brought wood")
end)

addBtn(MiscTab,"Bring All Fuel To Campfire","Brings all fuel into the campfire",function()
	bringItemsGeneric(findCampfireCFrame,fuelKw,fuelEx,true,"Brought fuel")
end)

addBtn(MiscTab,"Bring All Iron To Recycler","VoidWare-style bring all iron and scrap into the recycler",bringIronToRecyclerVoidWare)

-- Player Tab
local flyBV,flyBG=nil,nil
local function stopFly() if flyBV then flyBV:Destroy() flyBV=nil end if flyBG then flyBG:Destroy() flyBG=nil end local h=LP.Character and LP.Character:FindFirstChildOfClass("Humanoid") if h then h.PlatformStand=false end end
local function updateFly()
	local c=LP.Character local r,h,cam=getRoot(c),c and c:FindFirstChildOfClass("Humanoid"),workspace.CurrentCamera
	if not st.fly or not c or not r or not h or not cam then if flyBV or flyBG then stopFly() end return end
	h.PlatformStand=true
	if not flyBV or flyBV.Parent~=r then if flyBV then flyBV:Destroy() end flyBV=make("BodyVelocity",{Name="ProHub_FlyBV",MaxForce=Vector3.new(1e9,1e9,1e9)},r) end
	if not flyBG or flyBG.Parent~=r then if flyBG then flyBG:Destroy() end flyBG=make("BodyGyro",{Name="ProHub_FlyBG",MaxTorque=Vector3.new(1e9,1e9,1e9),P=9e4},r) end
	flyBG.CFrame=cam.CFrame local md,cf=h.MoveDirection,cam.CFrame
	local fl=Vector3.new(cf.LookVector.X,0,cf.LookVector.Z) fl=fl.Magnitude>1e-4 and fl.Unit or Vector3.new(0,0,-1)
	local fr=Vector3.new(cf.RightVector.X,0,cf.RightVector.Z) fr=fr.Magnitude>1e-4 and fr.Unit or Vector3.new(1,0,0)
	local dir=md.Magnitude>0.05 and (cf.LookVector*md:Dot(fl)+cf.RightVector*md:Dot(fr)) or Vector3.zero
	local up=((UIS:IsKeyDown(Enum.KeyCode.Space) or h.Jump) and st.flySpeed) or (UIS:IsKeyDown(Enum.KeyCode.LeftControl) and -st.flySpeed) or 0
	flyBV.Velocity=(dir.Magnitude>0 and dir.Unit*st.flySpeed or Vector3.zero)+Vector3.new(0,up,0)
end
local function restoreCol() local c=LP.Character if not c then return end for _,pt in ipairs(c:GetDescendants()) do if pt:IsA("BasePart") and (pt.Name=="Torso" or pt.Name=="UpperTorso" or pt.Name=="LowerTorso" or pt.Name=="HumanoidRootPart" or pt.Name=="Head") then pt.CanCollide=true end end end

addTog(PlayerTab,"fly","Fly","Smooth directional flight",false,function(v) if not v then stopFly() end end)
addSld(PlayerTab,"flySpeed","Fly Speed","Flight movement speed",15,300,60,5)
addSld(PlayerTab,"walkSpeed","WalkSpeed","Character walking speed",16,250,16,1,function(v) local h=LP.Character and LP.Character:FindFirstChildOfClass("Humanoid") if h then h.WalkSpeed=v end end)
addSld(PlayerTab,"jumpPower","Jump Power","Character jump power",50,300,50,1,function(v) local h=LP.Character and LP.Character:FindFirstChildOfClass("Humanoid") if h then h.UseJumpPower=true h.JumpPower=v end end)
addTog(PlayerTab,"infJump","Infinity Jump","Jump repeatedly in mid-air",false)
addTog(PlayerTab,"noclip","Noclip","Walk through walls and objects",false,function(v) if not v then restoreCol() end end)

bind(UIS.JumpRequest,function() if alive and st.infJump then local h=LP.Character and LP.Character:FindFirstChildOfClass("Humanoid") if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end end end)
bind(RunService.Stepped,function() if alive and st.noclip and LP.Character then for _,pt in ipairs(LP.Character:GetDescendants()) do if pt:IsA("BasePart") and pt.CanCollide then pt.CanCollide=false end end end end)
bind(LP.CharacterAdded,function(c) local h=c:WaitForChild("Humanoid",5) if h then h.WalkSpeed,h.UseJumpPower,h.JumpPower=st.walkSpeed,true,st.jumpPower end end)

-- Settings & Config System
addTog(SettingsTab,"notifications","Script Notifications","Enables popup notifications",true)
addTog(SettingsTab,"showComments","Show Comments On Functions","Shows descriptions under functions",false,refreshUI)

local cfgFolder,memCfgs="ProHub_99Nights",{}
local hasW,hasR,hasIf,hasDel,hasLs=type(writefile)=="function",type(readfile)=="function",type(isfile)=="function",type(delfile)=="function",type(listfiles)=="function"
local function ensureDir() if type(makefolder)=="function" and type(isfolder)=="function" then pcall(function() if not isfolder(cfgFolder) then makefolder(cfgFolder) end end) end end ensureDir()
local function cleanN(s) return type(s)=="string" and (s:gsub('[\\/:*?"<>|%.]',""):match("^%s*(.-)%s*$") or "") or "" end
local function wJson(fn,t) local ok,enc=pcall(function() return HttpService:JSONEncode(t) end) if not ok then return false end memCfgs[fn]=enc if hasW then ensureDir() pcall(function() writefile(cfgFolder.."/"..fn..".json",enc) end) end return true end
local function rJson(fn) local raw=memCfgs[fn] if not raw and hasR and hasIf then local p=cfgFolder.."/"..fn..".json" local ok,ex=pcall(isfile,p) if ok and ex then local rOk,txt=pcall(readfile,p) if rOk then raw,memCfgs[fn]=txt,txt end end end if not raw then return nil end local ok,dec=pcall(function() return HttpService:JSONDecode(raw) end) return (ok and type(dec)=="table") and dec or nil end
local function listCfgs()
	local out,seen={},{} local function add(n) local s=cleanN(n) if s~="" and not seen[s] then seen[s]=true table.insert(out,s) end end
	if hasLs then ensureDir() local ok,fs=pcall(listfiles,cfgFolder) if ok and type(fs)=="table" then for _,f in ipairs(fs) do local b=tostring(f):match("([^/\\]+)%.json$") if b and b:sub(1,4)=="cfg_" then add(b:sub(5)) end end end end
	for k in pairs(memCfgs) do if k:sub(1,4)=="cfg_" then add(k:sub(5)) end end if #out==0 then table.insert(out,"default") end table.sort(out) return out
end

local meta=rJson("_meta") or {auto=false,sel="default"} local selCfg=cleanN(meta.sel) if selCfg=="" then selCfg="default" end local autoLoad=meta.auto==true
local function saveMeta() wJson("_meta",{auto=autoLoad,sel=selCfg}) end
local CfgDrop
local function applyCfg(name,isAuto)
	local t=cleanN(name) if t=="" then return end local data=rJson("cfg_"..t) if not data then if not isAuto then notify("Config not found: "..t) end return end
	syncVis=true
	for k,c in pairs(cfgControls) do local v=data[k] if v~=nil and ((c.kind=="bool" and type(v)=="boolean") or (c.kind=="num" and type(v)=="number") or (c.kind=="str" and type(v)=="string") or (c.kind=="col" and type(v)=="table" and type(v.r)=="number")) then c.set(v) end end
	if st.aura then st.magicCircle=false if MCTog then pcall(function() MCTog:Set(false) end) end end
	syncVis=false refreshUI() selCfg=t saveMeta() notify((isAuto and "Auto-loaded config: " or "Loaded config: ")..t)
end

reg(SettingsTab:Input({Title="Config Name",Placeholder="default",Callback=function(txt) local t=cleanN(txt) if t~="" then selCfg=t end end}),"Config Name","Enter config name")
CfgDrop=addDrp(SettingsTab,nil,"Select Config","Choose existing config",listCfgs(),selCfg,function(v) local t=cleanN(v) if t~="" then selCfg=t saveMeta() end end)
local function refDrop() local l=listCfgs() pcall(function() if CfgDrop.Refresh then CfgDrop:Refresh(l) end end) end

addBtn(SettingsTab,"Save Config","Saves current settings",function() local t=cleanN(selCfg) if t=="" then t="default" end selCfg=t local snap={} for k,c in pairs(cfgControls) do snap[k]=c.get() end if wJson("cfg_"..t,snap) then saveMeta() refDrop() notify("Saved config: "..t) end end)
addBtn(SettingsTab,"Load Config","Loads selected config",function() applyCfg(selCfg,false) end)
addBtn(SettingsTab,"Delete Config","Deletes selected config",function() local t=cleanN(selCfg) if t=="" then return end memCfgs["cfg_"..t]=nil if hasDel and hasIf then pcall(function() local p=cfgFolder.."/cfg_"..t..".json" if isfile(p) then delfile(p) end end) end selCfg=listCfgs()[1] or "default" saveMeta() refDrop() notify("Deleted config: "..t) end)
addBtn(SettingsTab,"Refresh Configs","Updates config list",function() refDrop() notify("Configs refreshed") end)
addTog(SettingsTab,nil,"Auto Load Config","Auto-loads config on startup",autoLoad,function(v) autoLoad=v saveMeta() end,true)
if autoLoad then task.defer(function() applyCfg(selCfg,true) end) end

-- Telemetry & Place ID 126509999114328 Updater
local cachedDayLbl=nil
local function parseDay(v) if type(v)=="number" then return tostring(math.floor(v)) end if type(v)=="string" then return v:match("[Dd]ay%s*:?%s*(%d+)") or v:match("^(%d+)$") end end
local function getMatchDay()
	for _,c in ipairs({workspace,ReplicatedStorage}) do for _,a in ipairs({"Day","CurrentDay","Days"}) do local r=parseDay(c:GetAttribute(a)) if r then return r end end end
	for _,ch in ipairs(ReplicatedStorage:GetChildren()) do if ch:IsA("ValueBase") and (ch.Name=="Day" or ch.Name=="CurrentDay" or ch.Name=="Days") then local r=parseDay(ch.Value) if r then return r end end end
	if cachedDayLbl and cachedDayLbl.Parent then local r=parseDay(cachedDayLbl.Text) if r then return r end
	else local pg=LP:FindFirstChild("PlayerGui") if pg then for _,o in ipairs(pg:GetDescendants()) do if o:IsA("TextLabel") and o.Visible then local n=o.Text:match("^[Dd]ay%s*:?%s*(%d+)$") or o.Text:match("^День%s*:?%s*(%d+)$") if n then cachedDayLbl=o return n end end end end end
	return "0"
end

local univId=nil
task.spawn(function()
	while alive do
		if not univId then
			local ok,raw=pcall(function() return game:HttpGet("https://apis.roblox.com/universes/v1/places/"..tostring(PLACE_ID).."/universe") end)
			if ok and type(raw)=="string" then local dOk,dec=pcall(function() return HttpService:JSONDecode(raw) end) if dOk and type(dec)=="table" and type(dec.universeId)=="number" then univId=dec.universeId end end
			if not univId and game.GameId and game.GameId>0 then univId=game.GameId end
		end
		if univId and univId>0 then
			local ok,raw=pcall(function() return game:HttpGet("https://games.roblox.com/v1/games?universeIds="..tostring(univId)) end)
			if ok and type(raw)=="string" then local dOk,dec=pcall(function() return HttpService:JSONDecode(raw) end) if dOk and type(dec)=="table" and dec.data and dec.data[1] and type(dec.data[1].playing)=="number" then lastOnline=tostring(dec.data[1].playing) end end
		else lastOnline=tostring(#Players:GetPlayers()) end
		pcall(function() PlaceInfo:SetDesc("99 Nights Online: "..lastOnline) end) task.wait(10)
	end
end)

local frames,elapsed=0,0
bind(RunService.RenderStepped,function(dt)
	if not alive then return end
	pcall(updateVisuals,dt) pcall(updateFly)
	local h=LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
	if h then if st.walkSpeed~=16 and h.WalkSpeed~=st.walkSpeed then h.WalkSpeed=st.walkSpeed end if st.jumpPower~=50 then h.UseJumpPower=true if h.JumpPower~=st.jumpPower then h.JumpPower=st.jumpPower end end end
	frames+=1 elapsed+=dt
	if elapsed>=0.5 then
		local fps=math.floor(frames/elapsed+0.5) local ok,pV=pcall(function() return math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue()) end) local ping=(ok and pV) or math.floor(LP:GetNetworkPing()*1000)
		frames,elapsed=0,0
		pcall(function() ExecutorInfo:SetDesc("Executor: "..execName) PlayerInfo:SetDesc(string.format("Account Age: %d days",LP.AccountAge)) PlaceInfo:SetDesc("99 Nights Online: "..lastOnline) ServerInfo:SetDesc(string.format("Online: %d/%d",#Players:GetPlayers(),Players.MaxPlayers)) PingInfo:SetDesc(string.format("Ping: %d ms",ping)) FpsInfo:SetDesc(string.format("FPS: %d",fps)) MatchInfo:SetDesc("Day: "..getMatchDay()) end)
	end
end)

if getgenv then
	getgenv().ProHubCleanup=function()
		alive=false stopFly()
		if st.fpsBoost then setFpsBoost(false) end
		clearAura() clearLootVisuals() removeMagicCircle(LP.Character) clearTint() restoreNicks() restoreCol()
		if st.fullbright then setFullbright(false) end if st.noFog then setNoFog(false) end if st.customFov then setCustomFov(false) end
		for _,c in ipairs(conns) do if c.Connected then c:Disconnect() end end
		if EspGui and EspGui.Parent then EspGui:Destroy() end
		pcall(function() Window:Destroy() end)
	end
end
