local _={}
local __=function(...)return string.char(...)end
local ___=table.concat

local g=game
local gs=g.GetService

local P=gs(g,"Players")
local R=gs(g,"RunService")
local W=gs(g,"Workspace")
local RS=gs(g,"ReplicatedStorage")

local F=___({114,98,120,97,115,115,101,116,105,100,58,47,47,56,57,55,52,54,57,51,56,54,50,51,50,48,55})
local J=___({114,98,120,97,115,115,101,116,105,100,58,47,47,55,54,54,57,51,51,55,50,51,48,55,57,53,56})

-- sons
local function A(c)
	local r=c:FindFirstChild("HumanoidRootPart")
	if not r then return end
	for _,s in ipairs(r:GetChildren()) do
		if s:IsA("Sound") then
			if s.Name=="Running" then
				s.SoundId=F
				s.Volume=0.3
			elseif s.Name=="Jumping" then
				s.SoundId=J
				s.Volume=0.3
			end
		end
	end
end

for _,v in ipairs(W:GetChildren()) do
	if v:IsA("Model") and v:FindFirstChild("HumanoidRootPart") then
		A(v)
	end
end

W.ChildAdded:Connect(function(c)
	task.wait(1)
	A(c)
end)

-- GUI
local L=P.LocalPlayer
local G=Instance.new("ScreenGui",L:WaitForChild("PlayerGui"))
G.Name="FTF_MASTER_GUI"
G.ResetOnSpawn=false

local E=false
local O={}

local function H(o,c)
	if o:FindFirstChild("ESP_HIGHLIGHT") then return end
	local h=Instance.new("Highlight")
	h.Name="ESP_HIGHLIGHT"
	h.FillColor=c
	h.OutlineColor=c
	h.FillTransparency=0.6
	h.OutlineTransparency=0.1
	h.Parent=o
	table.insert(O,o)
end

local function ON()
	for _,p in ipairs(P:GetPlayers()) do
		if p~=L and p.Character then
			H(p.Character,Color3.fromRGB(255,0,0))
		end
	end
	for _,m in ipairs(W:GetDescendants()) do
		if m:IsA("Model") then
			local n=m.Name:lower()
			if n:find("door") or n:find("exit") then
				H(m,Color3.fromRGB(255,220,0))
			end
		end
	end
end

local function OFF()
	for _,o in ipairs(O) do
		if o:FindFirstChild("ESP_HIGHLIGHT") then
			o.ESP_HIGHLIGHT:Destroy()
		end
	end
	O={}
end

-- PC progress + Get Up
local function C(p)
	if p>=1 then return Color3.fromRGB(0,255,0) end
	if p<0.5 then
		return Color3.fromRGB(255,255*p*2,255*p*2)
	else
		return Color3.fromRGB(255,255-((p-0.5)*2*255),0)
	end
end

local function S(pc)
	if pc:FindFirstChild("ProgressBar") then return end

	local b=Instance.new("BillboardGui",pc)
	b.Name="ProgressBar"
	b.Size=UDim2.new(0,160,0,16)
	b.StudsOffset=Vector3.new(0,2.6,0)
	b.AlwaysOnTop=true
	b.Enabled=E

	local bg=Instance.new("Frame",b)
	bg.Size=UDim2.new(1,0,1,0)
	bg.BackgroundColor3=Color3.fromRGB(0,0,0)

	local bar=Instance.new("Frame",bg)
	bar.Size=UDim2.new(0,0,1,0)

	local t=Instance.new("TextLabel",bg)
	t.Size=UDim2.new(1,0,1,0)
	t.BackgroundTransparency=1
	t.TextScaled=true
	t.Font=Enum.Font.SciFi
	t.TextColor3=Color3.new(1,1,1)

	local hl=Instance.new("Highlight",pc)
	hl.Name="ComputerHighlight"
	hl.Enabled=E

	local s=0

	R.Heartbeat:Connect(function()
		if not E then return end
		local h=0
		for _,p in ipairs(pc:GetChildren()) do
			if p:IsA("BasePart") and p.Name:match("ComputerTrigger") then
				for _,x in ipairs(p:GetTouchingParts()) do
					local pl=P:GetPlayerFromCharacter(x.Parent)
					if pl then
						local m=pl:FindFirstChild("TempPlayerStatsModule")
						if m then
							h=math.max(h,m.ActionProgress.Value)
						end
					end
				end
			end
		end
		s=math.max(s,h)
		bar.Size=UDim2.new(s,0,1,0)
		bar.BackgroundColor3=C(s)
		if s>=1 then
			t.Text="COMPLETED"
			hl.FillColor=Color3.fromRGB(0,255,0)
		else
			t.Text=math.floor(s*100).."%"
		end
	end)
end

task.spawn(function()
	local l
	while true do
		local c=tostring(RS.CurrentMap.Value)
		if c~=l then
			l=c
			local m=W:FindFirstChild(c)
			if m then
				for _,o in ipairs(m:GetChildren()) do
					if o.Name=="ComputerTable" then
						S(o)
					end
				end
			end
		end
		task.wait(1)
	end
end)

-- botão
local B=Instance.new("TextButton",G)
B.Size=UDim2.new(0,120,0,60)
B.Position=UDim2.new(0,10,0,10)
B.BackgroundColor3=Color3.fromRGB(25,25,25)
B.BorderSizePixel=0
B.Text="OFF"
B.TextScaled=true
B.Font=Enum.Font.GothamBold
B.TextColor3=Color3.fromRGB(255,80,80)

B.MouseButton1Click:Connect(function()
	E=not E
	if E then
		B.Text="ON"
		B.TextColor3=Color3.fromRGB(80,255,80)
		ON()
	else
		B.Text="OFF"
		B.TextColor3=Color3.fromRGB(255,80,80)
		OFF()
	end
	for _,d in ipairs(W:GetDescendants()) do
		if d:IsA("BillboardGui") and d.Name=="ProgressBar" then
			d.Enabled=E
		elseif d:IsA("Highlight") and d.Name=="ComputerHighlight" then
			d.Enabled=E
		end
	end
end)

print("✔ SCRIPT OFUSCADO | GET UP + PC PROGRESS OK")
