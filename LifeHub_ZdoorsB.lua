local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
HidingPlaces = {
    ["Wardrobe"]="Closet", ["Rooms_Locker"]="Locker", ["Rooms_Locker_Fridge"]="Fridge",
    ["Locker_Large"]="Locker", ["Backdoor_Wardrobe"]="Closet", ["Bed"]="Bed",
    ["Double_Bed"]="Double Bed", ["Toolshed"]="Closet", ["RetroWardrobe"]="Closet",
    ["CircularVent"]="Vent",
}
Closets = {}
Interactions = {}
Stored = {}
IsMoving = false

function GetNearestHidingSpot()
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return nil end
    local closest, closestDist = nil, math.huge
    for _, spot in ipairs(Closets) do
        if spot.Parent and spot.PrimaryPart then
            local hidden = spot:FindFirstChild("HiddenPlayer", true)
            if not (hidden and hidden.Value) then
                local dist = (spot.PrimaryPart.Position - root.Position).Magnitude
                if dist < closestDist then closestDist = dist closest = spot end
            end
        end
    end
    return closest
end
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local UserInputService = game:GetService("UserInputService")
local PathfindingService = game:GetService("PathfindingService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Debris = game:GetService("Debris")
local ProximityPromptService = game:GetService("ProximityPromptService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
repeat task.wait() until game:IsLoaded()
if game:GetService("Players").LocalPlayer:GetAttribute("LeafLoaded") then
if getgenv().Library then
getgenv().Library:Notify("Leaf Hub 『 Already Loaded 』",4)
else
print("Leaf Hub 『 Already Loaded 』")
end
return end
game:GetService("Players").LocalPlayer:SetAttribute("LeafLoaded",true)
local LibraryName = 'Leaf Hub'
repeat task.wait() until LocalPlayer.Character
getgenv().ScriptLibrary = "Obsidian"
local repo = "https://raw.githubusercontent.com/deividcomsono/Obsidian/refs/heads/main/"

-- Unload instance cũ (nếu có)
pcall(function()
	if getgenv().Library and getgenv().Library.Unload then
		getgenv().Library:Unload()
	end
end)
getgenv().Library = nil

-- LUÔN load Library mới (giống Nova / Abysall)
local Library = loadstring(game:HttpGet(repo .. "Library.lua"))()
getgenv().Library = Library

if not Library then
	error("[Leaf] Không load được Obsidian Library")
end

pcall(function()
	Library.Scheme.Font = Font.fromEnum(Enum.Font.GothamMedium)
end)
Library.ForceCheckbox = false
Library.Scheme.AccentColor = Color3.fromRGB(40, 220, 160)
Library.Scheme.BackgroundColor = Color3.fromRGB(12, 18, 16)
Library.Scheme.MainColor = Color3.fromRGB(22, 32, 28)
Library.Scheme.OutlineColor = Color3.fromRGB(40, 70, 60)
Library.Scheme.FontColor = Color3.fromRGB(230, 255, 245)
if Library.UpdateColorsUsingRegistry then
	Library:UpdateColorsUsingRegistry()
elseif Library.UpdateColors then
	Library:UpdateColors()
end
local ThemeManager, SaveManager
pcall(function() ThemeManager = loadstring(game:HttpGet(repo .. 'addons/ThemeManager.lua'))() end)
pcall(function() SaveManager = loadstring(game:HttpGet(repo .. 'addons/SaveManager.lua'))() end)
local okEsp, ESPLibrary = pcall(function()
    return loadstring(game:HttpGet("https://raw.githubusercontent.com/TheHunterSolo1/Scripts/main/ESPLibrary"))()
end)
if not okEsp or type(ESPLibrary) ~= "table" then
    warn("[Leaf] ESPLibrary fail:", ESPLibrary)
    ESPLibrary = {
        AddESP = function() end, RemoveESP = function() end, Unload = function() end,
        SetShowDistance = function() end, SetTracers = function() end, SetRainbow = function() end,
        SetESPMode = function() end, SetFont = function() end, SetRenderingSpeed = function() end,
    }
end
if SaveManager then
local oldSave = SaveManager.Save
SaveManager.Save = function(self, name)
if Library.KeybindFrame then
local pos = Library.KeybindFrame.Position
local data = { pos.X.Scale, pos.X.Offset, pos.Y.Scale, pos.Y.Offset }
getgenv().LeafHub_KeybindPos = data
pcall(function()
if writefile and self.Folder then
writefile(self.Folder .. '/settings/' .. name .. '_keybindpos.json', HttpService:JSONEncode(data))
end
end)
end
return oldSave(self, name)
end
local oldLoad = SaveManager.Load
SaveManager.Load = function(self, name)
local result = oldLoad(self, name)
pcall(function()
if isfile and self.Folder and isfile(self.Folder .. '/settings/' .. name .. '_keybindpos.json') then
local data = HttpService:JSONDecode(readfile(self.Folder .. '/settings/' .. name .. '_keybindpos.json'))
if data and Library.KeybindFrame then
Library.KeybindFrame.Position = UDim2.new(data[1], data[2], data[3], data[4])
getgenv().LeafHub_KeybindPos = data
end
end
end)
return result
end
end
local Options = Library.Options
local Toggles = Library.Toggles
local Connections = {}
local AlmaConnection = nil
local DroneConnection = nil
local DroneWalkedIntoParents = {}
local AntiNoiseConnection = nil
local AntiMonumentConnection = nil
local LEAF_LOGO_URL = "https://raw.githubusercontent.com/nguyenthienanbinh2012-pixel/Leaf-Hub-Logo/refs/heads/main/Screenshot_2026-11-15-06-15-37-22_96b26121e545231a3c569311a54cda96.jpg"
local LeafLogoAsset = nil
pcall(function()
	if writefile and getcustomasset and isfile then
		local path = "LeafHub_Logo.jpg"
		if not isfile(path) then
			writefile(path, game:HttpGet(LEAF_LOGO_URL))
		end
		LeafLogoAsset = getcustomasset(path)
	end
end)

local Window = Library:CreateWindow({
	Title = "Leaf Hub",
	Icon = LeafLogoAsset or "leaf",
	IconSize = UDim2.fromOffset(47, 47),
	Center = true,
	ToggleKeybind = Enum.KeyCode.RightControl,
	AutoShow = true,
	NotifySide = "Right",
	ShowCustomCursor = false,
	Footer = "https://discord.gg/3eHTX99Zz | Leaf-Hub",
	CornerRadius = 12,
})
Window.MainFrame.Size = UDim2.fromOffset(690, 300)
Window:SetSidebarWidth(165)
if Library.KeybindFrame then
if getgenv().LeafHub_KeybindPos then
local p = getgenv().LeafHub_KeybindPos
Library.KeybindFrame.Position = UDim2.new(p[1], p[2], p[3], p[4])
end
table.insert(Connections, Library.KeybindFrame:GetPropertyChangedSignal("Position"):Connect(function()
local pos = Library.KeybindFrame.Position
getgenv().LeafHub_KeybindPos = { pos.X.Scale, pos.X.Offset, pos.Y.Scale, pos.Y.Offset }
end))
end
task.defer(function()
	task.wait()
	pcall(function()
		if Library.SetDPIScale then
			Library:SetDPIScale(95)
		end
	end)
end)
local Notifying = "Library"
local PlaySound = true
local function Notify(txt, duration)
Library:Notify(txt, duration)
if PlaySound then
local Sound = Instance.new("Sound", game:GetService("SoundService"))
Sound.SoundId = "rbxassetid://101511361468852"
Sound.PlaybackSpeed = 0.77
Sound.Volume = 5
Sound:Play()
game:GetService("Debris"):AddItem(Sound, 3)
end
end
function AddESP(part,txt,color)
ESPLibrary:AddESP({
Object = part, Text = txt, Color = color })
end
function AddEntityESP(part,txt,color)
if part:IsA("Model") then
while not part.PrimaryPart do
for _, v in pairs(part:GetChildren()) do
if v:IsA("BasePart") then
part.PrimaryPart = v
end
end
task.wait()
end
if part.PrimaryPart then
part.PrimaryPart.Transparency = 0.99
end
if not part:FindFirstChildOfClass("Humanoid") then
Instance.new("Humanoid",part)
end
end
if part.Name == "FigureRig" or part.Name == "FigureRagdoll" then
part:WaitForChild("Root").Size = Vector3.new(0.001, 0.001, 0.001)
end
ESPLibrary:AddESP({
Object = part, Text = txt, Color =  color, })
end
function GetLibraryCode()
local CodeLength = game.ReplicatedStorage.GameData.Floor.Value == "Fools" and 10 or 5
local Slot = table.create(CodeLength, "_")
local Paper
for _, plr in pairs(Players:GetPlayers()) do
local char = plr.Character
if char then
Paper = char:FindFirstChild("LibraryHintPaper") or char:FindFirstChild("LibraryHintPaperHard") or
plr.Backpack:FindFirstChild("LibraryHintPaper") or plr.Backpack:FindFirstChild("LibraryHintPaperHard")
if Paper then break end
end
end
if not Paper then return table.concat(Slot) end
local Hints = LocalPlayer.PlayerGui.PermUI.Hints:GetChildren()
for _, i in pairs(Paper.UI:GetChildren()) do
if i:IsA("ImageLabel") and i.Name ~= "Image" then
local Pos = tonumber(i.Name)
if Pos and Slot[Pos] then
for _, v in pairs(Hints) do
if v.Name == "Icon" and v.ImageRectOffset.X == i.ImageRectOffset.X then
local Label = v:FindFirstChild("TextLabel")
if Label then
Slot[Pos] = Label.Text
end
break
end
end
end
end
end
return table.concat(Slot)
end
if workspace:FindFirstChild("Lobby") then
local Tabs = {
Main = Window:AddTab('Game',"earth"),
Settings = Window:AddTab('Settings',"settings"),
}
local Tp = Tabs.Main:AddLeftGroupbox("Teleport")
Tp:AddLabel('Main menu appears after teleport', true)
local function FastElevator(dest, settings)
local Event = game:GetService("ReplicatedStorage"):FindFirstChild("RemotesFolder") and game:GetService("ReplicatedStorage").RemotesFolder:FindFirstChild("CreateElevator")
if Event then
Event:FireServer({
Mods = {},
Settings = settings or {},
Destination = dest,
FriendsOnly = false,
MaxPlayers = "1"
})
end
end
Tp:AddButton("Teleport to Hotel", function() FastElevator("Hotel") end)
Tp:AddButton("Teleport to Mines", function() FastElevator("Mines") end)
Tp:AddButton("Teleport to Rooms (PRICE)", function() FastElevator("Rooms") end)
Tp:AddButton("Teleport to Backdoors", function() FastElevator("Backdoor") end)
Tp:AddButton("Teleport to Outdoors (FREE)", function() FastElevator("Garden") end)
Tp:AddButton("Teleport to Retro Mode", function() FastElevator("Retro") end)
Tp:AddButton("Teleport to Super Hard Mode", function() FastElevator("SuperHardMode") end)
Tp:AddButton("Teleport to Endless", function() FastElevator("Endless") end)
Tp:AddButton("Teleport to Rush Mode", function() FastElevator("Fools26") end)
Tp:AddButton("Teleport to Battle Mode", function() FastElevator("Party") end)
Tp:AddButton("Teleport to Chaos", function() FastElevator("Curated", { youtube = "", twitch = "" }) end)
Tp:AddButton("Teleport to Daily Run", function() FastElevator("Daily") end)
Tp:AddButton("Teleport to Cringles Workshop", function() FastElevator("CringlesWorkshop") end)
Tp:AddButton("Teleport to Trick Or Treat", function() FastElevator("Halloween25") end)
Tp:AddButton("Teleport to Hotel-", function() FastElevator("BeforePlus") end)
local GameBox = Tabs.Main:AddRightGroupbox("Game", "circle")

GameBox:AddSlider("GameSpeed", {
    Text = "Speed",
    Min = 1,
    Max = 90,
    Default = 16,
    Rounding = 0,
    Compact = true,
    Callback = function(Value)
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then hum.WalkSpeed = Value end
    end,
})

GameBox:AddSlider("GameFlySpeed", {
    Text = "Fly",
    Min = 1,
    Max = 90,
    Default = 16,
    Rounding = 0,
    Compact = true,
})

GameBox:AddToggle("GameNoClip", {
    Text = "No Clip",
    Default = false,
    Tooltip = "Xuyên tường",
})

GameBox:AddToggle("GameRestore", {
    Text = "Khôi phục",
    Default = false,
    Tooltip = "Reset Speed / Fly / NoClip về mặc định",
})

GameBox:AddDivider()

GameBox:AddButton("Remeber Code", function()
    if getgenv().LeafRedeemingCodes then return end
    getgenv().LeafRedeemingCodes = true
    local codes = {
        "67","54","41","CHEDDAR BALLS","XQC","PENGUINZ0","KREEKCRAFT",
        "ISHOWSPEED","DANTDM","KUBZ SCOUTS","FIND THE TROLLFACES",
        "THINKNOODLES","W","RAGDOLL UNIVERSE","RAGDOLL MAYHEM",
        "BIJUU MIKE","8BITRYAN","SCREECHSUCKS","LORE",
        "ABCDEFGHIJKLMNOPQRSTUVWXYZ","3rd","LAZYDEVS",
        "RAGDOLL COMBAT","VOCAB HAVOC","PATHSWAP","JUMP OVER THE BRICK"
    }
    local ShopCode = ReplicatedStorage:FindFirstChild("RemotesFolder")
        and ReplicatedStorage.RemotesFolder:FindFirstChild("ShopCode")
    if not ShopCode then
        Notify("Auto Enter Code: Không tìm thấy ShopCode remote", 4)
        getgenv().LeafRedeemingCodes = false
        return
    end
    Notify("Redeeming " .. #codes .. " codes...", 4)
    for _, code in ipairs(codes) do
        ShopCode:FireServer(code)
        task.wait(5.1)
    end
    getgenv().LeafRedeemingCodes = false
end)

GameBox:AddDivider()

local TitleLoopLabel = GameBox:AddLabel("Title Loop")
if TitleLoopLabel then
    pcall(function()
        local lbl = TitleLoopLabel.TextLabel or TitleLoopLabel.Object
        if lbl and lbl:IsA("TextLabel") then
            lbl.TextColor3 = Color3.fromRGB(0, 255, 0)
            lbl.RichText = true
            lbl.Text = '<font color="rgb(0,255,0)">Title Loop</font>'
        end
    end)
end

GameBox:AddToggle("GameTitleLoop", {
    Text = "Title Loop",
    Default = false,
    Tooltip = "Giúp Chuyển các danh hiệu",
})

GameBox:AddSlider("GameTitleLoopSpeed", {
    Text = "Tốc độ lặp",
    Min = 0.1,
    Max = 2,
    Default = 0.1,
    Rounding = 2,
    Compact = true,
})

-- ===== LOGIC =====
local GameConns = {}
local GameFlyBV = nil
local LastTitleChange = tick()
local PrevTitleBadge = nil
local OrigSpeed = 16

local FlexRemote = ReplicatedStorage:FindFirstChild("RemotesFolder")
    and ReplicatedStorage.RemotesFolder:FindFirstChild("FlexAchievement")

GameConns.Fly = RunService.RenderStepped:Connect(function()
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum then return end

    if Toggles.GameNoClip and Toggles.GameNoClip.Value then
        for _, p in ipairs(char:GetDescendants()) do
            if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end
        end
    end

    local flySpeed = Options.GameFlySpeed and Options.GameFlySpeed.Value or 16
    if flySpeed > 16 and not (Toggles.GameRestore and Toggles.GameRestore.Value) then
        if not GameFlyBV or GameFlyBV.Parent ~= hrp then
            if GameFlyBV then GameFlyBV:Destroy() end
            GameFlyBV = Instance.new("BodyVelocity")
            GameFlyBV.Name = "GameFlyBV"
            GameFlyBV.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
            GameFlyBV.Velocity = Vector3.zero
            GameFlyBV.Parent = hrp
        end
        local cam = workspace.CurrentCamera
        local move = Vector3.zero
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then move += cam.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then move -= cam.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then move -= cam.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then move += cam.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.new(0, 1, 0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then move -= Vector3.new(0, 1, 0) end
        GameFlyBV.Velocity = move.Magnitude > 0 and move.Unit * flySpeed or Vector3.zero
        hum.PlatformStand = true
    else
        if GameFlyBV then GameFlyBV:Destroy() GameFlyBV = nil end
        if hum.PlatformStand then hum.PlatformStand = false end
    end
end)

if Toggles.GameRestore then
    Toggles.GameRestore:OnChanged(function(v)
        if not v then return end
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then
            hum.WalkSpeed = OrigSpeed
            hum.PlatformStand = false
        end
        if GameFlyBV then GameFlyBV:Destroy() GameFlyBV = nil end
        if char then
            for _, p in ipairs(char:GetDescendants()) do
                if p:IsA("BasePart") then p.CanCollide = true end
            end
        end
        if Options.GameSpeed then Options.GameSpeed:SetValue(OrigSpeed) end
        if Options.GameFlySpeed then Options.GameFlySpeed:SetValue(16) end
        if Toggles.GameNoClip then Toggles.GameNoClip:SetValue(false) end
        Toggles.GameRestore:SetValue(false)
    end)
end

GameConns.Title = RunService.Heartbeat:Connect(function()
    if not (Toggles.GameTitleLoop and Toggles.GameTitleLoop.Value) then return end
    local delay = Options.GameTitleLoopSpeed and Options.GameTitleLoopSpeed.Value or 0.1
    if tick() - LastTitleChange < delay then return end

    local plrGui = LocalPlayer.PlayerGui
    local mainUI = plrGui:FindFirstChild("MainUI")
    local lobbyFrame = mainUI and mainUI:FindFirstChild("LobbyFrame")
    local ach = lobbyFrame and lobbyFrame:FindFirstChild("Achievements")
    local list = ach and ach:FindFirstChild("List")
    if not list then return end

    local badges = {}
    for _, f in ipairs(list:GetChildren()) do
        if f:IsA("ImageButton") and f.ImageTransparency == 0 then
            table.insert(badges, f.Name)
        end
    end
    if #badges == 0 then return end

    local badge = badges[math.random(1, #badges)]
    if badge == PrevTitleBadge and #badges > 1 then
        while true do
            local nb = badges[math.random(1, #badges)]
            if nb ~= PrevTitleBadge then badge = nb break end
            task.wait()
        end
    end

    for _, f in ipairs(list:GetChildren()) do
        if f:IsA("ImageButton") and f.ImageTransparency == 0 and f:FindFirstChild("Icons") then
            local star = f.Icons:FindFirstChild("Star")
            if star then star.Visible = false end
        end
    end

    if FlexRemote then FlexRemote:FireServer(badge) end
    PrevTitleBadge = badge

    local bf = list:FindFirstChild(badge)
    if bf and bf:FindFirstChild("Icons") and bf.Icons:FindFirstChild("Star") then
        bf.Icons.Star.Visible = true
    end
    LastTitleChange = tick()
end)

table.insert(Connections, GameConns.Fly)
table.insert(Connections, GameConns.Title)
local MenuGroup = Tabs.Settings:AddLeftGroupbox('UI Settings')
local UtilityBox = Tabs.Settings:AddRightGroupbox('Hub Utilities')
-- ===== Mobile Buttons =====
local MobileBox = Tabs.Settings:AddLeftGroupbox("Mobile Buttons", "smartphone")
local LeafMobileGui = nil
local LeafMobileBtns = {} -- name -> {frame, toggleName}
local LeafMobileLocked = {}

local MOBILE_BTNS = {
	{ id = "ThirdPerson", label = "Third Person", toggle = "ThirdPerson" },
	{ id = "Velocity", label = "Manip Velocity", toggle = "AntiCheatMani" }, -- Velocity/Pivot
	{ id = "Immortal", label = "Immortal", toggle = "Immortal" },
	{ id = "Freecam", label = "Freecam", toggle = "Freecam" },
	{ id = "Fly", label = "Fly", toggle = "Flight" },
}

local function LeafMobilePlayClick()
	pcall(function()
		local s = Instance.new("Sound")
		s.SoundId = "rbxassetid://6895079853"
		s.Volume = 10
		s.Parent = game:GetService("SoundService")
		s:Play()
		task.delay(2, function() s:Destroy() end)
	end)
end

local function LeafMobileSetVisual(inner, on)
	inner.BackgroundColor3 = on and Color3.fromRGB(40, 200, 120) or Color3.fromRGB(12, 14, 18)
end

local function LeafMobileDestroy()
	if LeafMobileGui then
		LeafMobileGui:Destroy()
		LeafMobileGui = nil
	end
	table.clear(LeafMobileBtns)
end

local function LeafMobileBuild()
	LeafMobileDestroy()
	local pg = LocalPlayer:FindFirstChild("PlayerGui")
	if not pg then return end
	local sg = Instance.new("ScreenGui")
	sg.Name = "LeafMobileButtons"
	sg.ResetOnSpawn = false
	sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	sg.Parent = pg
	LeafMobileGui = sg

	local startY = 0.35
	for i, info in ipairs(MOBILE_BTNS) do
		local holder = Instance.new("Frame")
		holder.Name = info.id
		holder.Size = UDim2.fromOffset(72, 72)
		holder.Position = UDim2.new(0.85, 0, startY + (i - 1) * 0.12, 0)
		holder.BackgroundColor3 = Color3.fromRGB(40, 160, 180) -- viền xanh lam-lá
		holder.BorderSizePixel = 0
		holder.Parent = sg
		Instance.new("UICorner", holder).CornerRadius = UDim.new(1, 0)
		local stroke = Instance.new("UIStroke", holder)
		stroke.Color = Color3.fromRGB(60, 200, 190)
		stroke.Thickness = 2

		local inner = Instance.new("TextButton")
		inner.Name = "Btn"
		inner.Size = UDim2.new(1, -8, 1, -8)
		inner.Position = UDim2.fromOffset(4, 4)
		inner.BackgroundColor3 = Color3.fromRGB(12, 14, 18)
		inner.Text = info.label
		inner.TextWrapped = true
		inner.TextColor3 = Color3.new(1, 1, 1)
		inner.Font = Enum.Font.GothamBold
		inner.TextSize = 11
		inner.AutoButtonColor = false
		inner.Parent = holder
		Instance.new("UICorner", inner).CornerRadius = UDim.new(1, 0)

		-- sync visual
		local function sync()
			local t = Toggles[info.toggle]
			LeafMobileSetVisual(inner, t and t.Value)
		end
		sync()

		-- drag (không bấm nhầm khi kéo)
		local dragging, dragStart, startPos, moved = false, nil, nil, false
		holder.InputBegan:Connect(function(inp)
			if LeafMobileLocked[info.id] then return end
			if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1 then
				dragging = true
				moved = false
				dragStart = inp.Position
				startPos = holder.Position
			end
		end)
		holder.InputChanged:Connect(function(inp)
			if not dragging or LeafMobileLocked[info.id] then return end
			if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseMovement then
				local d = inp.Position - dragStart
				if d.Magnitude > 12 then moved = true end
				holder.Position = UDim2.new(
					startPos.X.Scale, startPos.X.Offset + d.X,
					startPos.Y.Scale, startPos.Y.Offset + d.Y
				)
			end
		end)
		holder.InputEnded:Connect(function(inp)
			if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1 then
				dragging = false
			end
		end)

		inner.MouseButton1Click:Connect(function()
			if moved then return end
			local t = Toggles[info.toggle]
			if not t then return end
			t:SetValue(not t.Value)
			LeafMobileSetVisual(inner, t.Value)
			LeafMobilePlayClick()
		end)

		LeafMobileBtns[info.id] = { holder = holder, inner = inner, toggle = info.toggle }
	end
end

MobileBox:AddToggle("MobileButtons", {
	Text = "Mobile Buttons",
	Default = false,
	Tooltip = "KeyBinds Cho mobile",
	Callback = function(Value)
		if Value then LeafMobileBuild() else LeafMobileDestroy() end
	end,
})

MobileBox:AddDropdown("LockMobileButtons", {
	Text = "Lock Button",
	Values = { "None", "ThirdPerson", "Velocity", "Immortal", "Freecam", "Fly" },
	Default = "None",
	Multi = true,
	Callback = function(Value)
		table.clear(LeafMobileLocked)
		if type(Value) == "table" then
			for k, on in pairs(Value) do
				if on and k ~= "None" then LeafMobileLocked[k] = true end
			end
		end
	end,
})
MenuGroup:AddLabel("Menu bind"):AddKeyPicker("MenuKeybind", { Default = "RightShift", NoUI = true, Text = "Menu keybind" })
Library.ToggleKeybind = Options.MenuKeybind
MenuGroup:AddToggle("ShowKeybinds", { Text = "Show Keybinds Overlay", Default = false }):OnChanged(function()
Library.KeybindFrame.Visible = Toggles.ShowKeybinds and Toggles.ShowKeybinds.Value
end)
MenuGroup:AddToggle("ShowCustomCursor", {
Text = "Custom Cursor",
Default = true,
Callback = function(Value)
Library.ShowCustomCursor = Value
end,
})
MenuGroup:AddDivider()
MenuGroup:AddToggle('PlayNotifySound',{
Text = "Play Notification Sound",
Default = true,
Callback = function(Value)
PlaySound = Value
end
})
MenuGroup:AddDropdown("NotificationSide", {
Values = { "Left", "Right" },
Default = "Right",
Text = "Notification Side",
Callback = function(Value)
Library:SetNotifySide(Value)
end,
})
MenuGroup:AddButton('Test Notification',function()
Notify("Hello World-Test",2)
end)
MenuGroup:AddDropdown("Library", {
Values = { "Obsidian", "Linoria" },
Default = 1,
Text = "Library",
Callback = function(Value)
getgenv().ScriptLibrary = tostring(Value)
Notify('Please Unload Script and Execute Again to Take Effect',4)
end,
})
MenuGroup:AddDivider()
MenuGroup:AddDropdown("DPIDropdown", {
Values = { "50%", "75%", "100%", "125%", "150%", "175%", "200%" },
Default = "100%",
Text = "DPI Scale",
Callback = function(Value)
Value = Value:gsub("%%", "")
local DPI = tonumber(Value)
Library:SetDPIScale(DPI)
end,
})
UtilityBox:AddButton({
Text = "Unload Hub",
Func = function()
LocalPlayer:SetAttribute("LeafLoaded", nil)
if Library.KeybindFrame then
local pos = Library.KeybindFrame.Position
getgenv().LeafHub_KeybindPos = { pos.X.Scale, pos.X.Offset, pos.Y.Scale, pos.Y.Offset }
end
for _, con in pairs(Connections) do con:Disconnect() end
Library:Unload()
ESPLibrary:Unload()
end
})
if ThemeManager then
ThemeManager:SetLibrary(Library)
ThemeManager:SetFolder("LeafHub")
end
if SaveManager then
SaveManager:SetLibrary(Library)
SaveManager:IgnoreThemeSettings()
SaveManager:SetIgnoreIndexes({'MenuKeybind'})
SaveManager:SetFolder("LeafHub/DOORSLOBBY")
SaveManager:BuildConfigSection(Tabs['Settings'])
end
if ThemeManager then
	ThemeManager:ApplyToTab(Tabs['Settings'])
end
Notify("Successfully Loaded for Game |  DOORS Lobby ",4)
else
local function GetDistanceToPlayer(Pos)
local DisA = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") and LocalPlayer.Character:FindFirstChild("HumanoidRootPart").Position or workspace.CurrentCamera and workspace.CurrentCamera.CFrame.Position or Vector3.new(0, 0, 0)
local Dis = (DisA - Pos).Magnitude
return Dis
end
local PathFolder = Instance.new("Folder",workspace)
PathFolder.Name = "PathFolder"
function PathTo(Pos)
local Character = LocalPlayer.Character
local Root = Character and Character:FindFirstChild("HumanoidRootPart")
local Humanoid = Character and Character:FindFirstChild("Humanoid")
if not Root or not Humanoid then return end
local p = PathfindingService:CreatePath({
AgentRadius = 2,
AgentHeight = 5,
AgentCanJump = true,
WaypointSpacing = 2,
AgentCanSprint = false,
AgentMaxSlope = 45,
AgentJumpHeight = 0
})
local AdjustedPos = Pos and Pos +Vector3.new(0, 0, 1)
p:ComputeAsync(Root.Position, AdjustedPos)
if  p.Status ~= Enum.PathStatus.Success then return end
for _, waypoint in ipairs(p:GetWaypoints()) do
if not (Toggles.AutoRooms and Toggles.AutoRooms.Value) or Library.Unloaded then break end
local Dist = (Root.Position - waypoint.Position).Magnitude
if Dist >= 2 then
Humanoid:MoveTo(waypoint.Position)
Humanoid.MoveToFinished:Wait()
end
end
end
InfCrucfixTable = {
RushMoving = 90,
AmbushMoving = 140,
A60 = 110,
A120 = 99,
GlitchRush = 110,
GlitchAmbush = 160,
}
local Firepp = fireproximityprompt
local Require = require
local ReplicateSignal = replicatesignal or (typeof(replicatesignal) == "function" and replicatesignal)
local FireTouch = firetouchinterest
local HookMeta = hookmetamethod
local IsNetworkOwner = isnetworkowner
local function LeafHasNet(part)
	local ok = false
	pcall(function()
		if isnetworkowner and part and isnetworkowner(part) then ok = true end
	end)
	return ok
end

local function LeafFindFigures(maxDist, root, roomWhitelist)
	local list = {}
	if not root then return list end
	local rooms = workspace:FindFirstChild("CurrentRooms")
	if rooms then
		for _, room in ipairs(rooms:GetChildren()) do
			local n = tonumber(room.Name)
			if roomWhitelist and (not n or not roomWhitelist[n]) then continue end
			for _, name in ipairs({ "FigureRig", "FigureRagdoll", "Figure" }) do
				local m = room:FindFirstChild(name, true)
				if m then
					local p = m.PrimaryPart or m:FindFirstChild("HumanoidRootPart") or m:FindFirstChildWhichIsA("BasePart")
					if p and (not maxDist or (p.Position - root.Position).Magnitude <= maxDist) then
						table.insert(list, m)
					end
				end
			end
		end
	end
	return list
end
local ItemDisplayNames = {
["Bandage"] = "Bandage",
["Flashlight"] = "Flash light",
["Battery"] = "Battery",
["BatteryPack"] = "Battery Pack",
["SkeletonKey"] = "Skeleton Key",
["Crucifix"] = "Crucifix",
["Straplight"] = "Strap Light",
["Lockpick"] = "Lockpick",
["Bulklight"] = "Bulk Light",
["Vitamins"] = "Vitamin",
["Shears"] = "Shears",
["LaserPointer"] = "Laser Pointer",
["Candle"] = "Candle",
["Smoothie"] = "Smoothie",
["StarJug"] = "Jug of Bottle",
["StardustPickup"] = "Stardust",
["ChestBoxLocked"] = "Locked Chest",
["ChestBox"] = "Chest",
["Chest_Vine"] = "Chest Vine",
["Toolbox_Locked"] = "Locked Toolbox",
["Toolshed_Small"] = "Toolshed",
["TimerLever"] = "Lever",
["HolyGrenade"] = "Holy Grenade",
["ShieldMini"] = "Mini Shield",
["ShieldBig"] = "Big Shield",
["CrucifixWall"] = "Crucifix",
["Glowsticks"] = "Glow Sticks",
["BandagePack"] = "Bandage Pack",
["AlarmClock"] = "Alarm Clock",
["MouseHole"] = "Louie Mouse",
["StarVial"] = "Star Vial",
["StarBottle"] = "Star Bottle",
["Compass"] = "Compass",
["Lantern"] = "Lantern",
["KeyIron"] = "Iron Key",
["GoldGun"] = "Golden Gun",
["Candy"] = "Candy",
["WaterPump"] = "Water Pump",
["VineGuillotine"] = "Vine Lever",
["Shakelight"] = "Shake Light",
["LibraryHintPaper"] = "Hint Paper",
["LotusPetalPickup"] = "Lotus Petal",
}
local GameData = ReplicatedStorage:WaitForChild("GameData", 10)
local Floor = GameData and GameData:WaitForChild("Floor", 5)
local LatestRoom = GameData and GameData:WaitForChild("LatestRoom", 5)

local mainUI = LocalPlayer:WaitForChild("PlayerGui", 10)
	and LocalPlayer.PlayerGui:WaitForChild("MainUI", 10)
local initiator = mainUI and mainUI:FindFirstChild("Initiator")
local MainGame = initiator and initiator:WaitForChild("Main_Game", 10)
local RemoteListener = MainGame and MainGame:FindFirstChild("RemoteListener")

local RemotesFolder = ReplicatedStorage:FindFirstChild("RemotesFolder") or ReplicatedStorage:FindFirstChild("EntityInfo")
local MotorReplication = RemotesFolder and RemotesFolder:FindFirstChild("MotorReplication")
-- không :WaitForChild() mãi nếu nil
local params = RaycastParams.new()
params.FilterDescendantsInstances = {LocalPlayer.Character}
local  SeekPath = Instance.new("Folder",workspace)
SeekPath.Name = "SeekPath"
local SeekPathFolder = workspace:FindFirstChild("LeafSeekPath") or Instance.new("Folder")
SeekPathFolder.Name = "LeafSeekPath"
SeekPathFolder.Parent = workspace

local LeafSeekBeams = {}   -- Hotel
local LeafMineBeams = {}   -- Mines
local LeafEyeBeams = {}    -- Outdoors
local LeafPrevSeekNode = nil
local LeafPrevMineNode = nil
local LeafPrevEyeNode = nil

local function LeafClearBeams(list, folder)
	for _, b in ipairs(list) do
		pcall(function() if b then b:Destroy() end end)
	end
	table.clear(list)
	if folder then folder:ClearAllChildren() end
end

local function LeafMakePathBeam(light, prevNodeRef, beamList, color, width)
	-- light = SeekGuidingLight / Path node
	if not light or light:GetAttribute("LeafHighlighted") then return prevNodeRef end
	light:SetAttribute("LeafHighlighted", true)

	local node = Instance.new("Part")
	node.Size = Vector3.one
	node.Transparency = 1
	node.Anchored = true
	node.CanCollide = false
	node.CFrame = light:IsA("BasePart") and light.CFrame or light:GetPivot()
	node.Name = "LeafPathNode"
	node.Parent = SeekPathFolder

	local prev = prevNodeRef or node
	local beam = Instance.new("Beam")
	beam.Color = ColorSequence.new(color)
	beam.FaceCamera = true
	beam.Width0 = width
	beam.Width1 = width
	beam.Brightness = 8
	beam.LightInfluence = 0
	beam.LightEmission = 0.2
	beam.Segments = 20
	beam.TextureSpeed = 0
	beam.Transparency = NumberSequence.new(0)
	beam.Parent = SeekPathFolder

	local a0 = Instance.new("Attachment", node)
	local a1 = Instance.new("Attachment", prev)
	beam.Attachment0 = a0
	beam.Attachment1 = a1
	table.insert(beamList, beam)
	return node
end

local function LeafDefaultPathColor()
	return Color3.fromRGB(40, 220, 160)
end

local function LeafDefaultWidth()
	return 0.12
	end
function FixBridge(v)
for _, i in pairs(v:GetChildren()) do
if i.Name == "PlayerBarrier" and i.Rotation.X == 180 then
local Barrier = i:Clone()
Barrier.CFrame = CFrame.new(i.Position.X, i.Position.Y, i.Position.Z)
Barrier.CFrame = Barrier.CFrame * CFrame.new(0, -7, 0)
Barrier.Size = Vector3.new(40, 0.1, 40)
Barrier.Transparency = 0.5
Barrier.Color = Color3.new(0.5, 0, 0.5)
Barrier.Material = "ForceField"
Barrier.Parent = v
Barrier.Name = "BridgeBarrier"
Barrier.Anchored = true
Barrier.CanCollide = true
end
end
end
if Require and MainGame and typeof(MainGame) == "Instance" then
	pcall(function()
		RequiredMainGame = require(MainGame)
	end)
	end
local getcons = getconnections or get_signal_cons or get_relative_connections
if getcons then
for _, con in pairs(getcons(LocalPlayer.Idled)) do
if con.Disable then
con:Disable()
end
end
end
table.insert(Connections, LocalPlayer.CharacterAdded:Connect(function()
	task.wait(1.5)
	local char = LocalPlayer.Character
	if not char then return end

	local ui = LocalPlayer:FindFirstChild("PlayerGui")
	local mainUI = ui and ui:FindFirstChild("MainUI")
	local init = mainUI and mainUI:FindFirstChild("Initiator")
	MainGame = init and init:WaitForChild("Main_Game", 10)
	if not MainGame then return end

	RemoteListener = MainGame:FindFirstChild("RemoteListener")
	pcall(function()
		if Require and MainGame then
			RequiredMainGame = require(MainGame)
		end
	end)

	if params then
		params.FilterDescendantsInstances = { char }
	end

	if Toggles and Toggles.NoScenes and Toggles.NoScenes.Value and RemoteListener then
		local Cutscene = RemoteListener:FindFirstChild("Cutscenes")
			or RemoteListener:FindFirstChild("Cutscenes_")
		if Cutscene then Cutscene.Name = "Cutscenes_" end
	end

	if Toggles and Toggles.Jamming and Toggles.Jamming.Value then
		pcall(function()
			if ReplicatedStorage:FindFirstChild("LiveModifiers")
				and ReplicatedStorage.LiveModifiers:FindFirstChild("Jammin") then
				local Jam = LocalPlayer.PlayerGui.MainUI.Initiator.Main_Game.Health.Jam
				Jam.Playing = false
				game:GetService("SoundService").Main.Jamming.Enabled = false
			end
		end)
	end

	if Toggles and Toggles.Godmode and Toggles.Godmode.Value
		and RemotesFolder and RemotesFolder.Name ~= "RemotesFolder" then
		pcall(function()
			if char:FindFirstChild("Collision") then
				char.Collision.Position -= Vector3.new(0, 4, 0)
			end
		end)
	end

	if Toggles and Toggles.Dread and Toggles.Dread.Value then
		local Dread = LocalPlayer:FindFirstChild("Dread", true)
			or LocalPlayer:FindFirstChild("_Dread", true)
		if Dread then Dread.Name = "_Dread" end
	end

	if Toggles and Toggles.Halt and Toggles.Halt.Value and ClientModules then
		local Shade = ClientModules.EntityModules:FindFirstChild("Shade", true)
			or ClientModules.EntityModules:FindFirstChild("_Shade", true)
		if Shade then Shade.Name = "_Shade" end
	end
end))
-- ===== BOOT-SAFE (cam + move) =====
pcall(function()
	Library.ShowCustomCursor = false
	UserInputService.MouseIconEnabled = true
	UserInputService.MouseBehavior = Enum.MouseBehavior.Default
	local cam = workspace.CurrentCamera
	local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
	if cam then
		cam.CameraType = Enum.CameraType.Custom
		if hum then cam.CameraSubject = hum end
	end
	if hum then
		hum.PlatformStand = false
		hum.AutoRotate = true
	end
end)
pcall(function()
	if Control then
		require(LocalPlayer.PlayerScripts.PlayerModule):GetControls().GetMoveVector = Control
	end
end)
task.defer(function()
	task.wait(0.3)
	for _, n in ipairs({
		"AutoMinecart", "AntiCheatMani", "Flight", "SpectateEntityToggle",
		"AutoTrapWithPlayer", "MinecraftCartFlatten", "FarmGlitchCube",
	}) do
		if Toggles[n] and Toggles[n].Value then
			pcall(function() Toggles[n]:SetValue(false) end)
		end
	end
	local r = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
	if r then
		for _, n in ipairs({"VelocityMani", "FlightVelocity", "GameFlyBV", "LeafGlitchBV"}) do
			local x = r:FindFirstChild(n)
			if x then x:Destroy() end
		end
	end
end)
-- ===== hết BOOT-SAFE =====
local Tabs = {
	Info = Window:AddTab("Info", "crown"),
	Main = Window:AddTab("Player", "user"),
	Bypass = Window:AddTab("Bypass", "lock-keyhole"),
	Visuals = Window:AddTab("Visuals", "monitor"),
	Floor = Window:AddTab({ Name = "Floor", Icon = "building", SubTabs = true }),
	Other = Window:AddTab("Other", "drama"),
	Settings = Window:AddTab("Settings", "settings"),
	}
-- ===== Tab Info =====
local ChangeLogBox = Tabs.Info:AddLeftGroupbox("Change Logs", "scroll-text")
ChangeLogBox:AddLabel(
	'<font color="rgb(50,255,80)">Leaf 54: Người Điều hành Leaf Hub và là người Chủ đứng đầu</font>',
	true
)
ChangeLogBox:AddLabel(
	'<font color="rgb(255,160,40)">Anxin54: Tên gọi khác trong công cuộc làm Raw</font>',
	true
)
ChangeLogBox:AddLabel('<font color="rgb(200,200,200)">23/11/2026 Update:</font>', true)
ChangeLogBox:AddLabel('<font color="rgb(50,255,80)">+Kill player Kill Players With Chairs</font>', true)
ChangeLogBox:AddLabel('<font color="rgb(50,255,80)">+Kill Player With Figure</font>', true)
ChangeLogBox:AddLabel('<font color="rgb(50,255,80)">+God mode Figure[MethodsV2]</font>', true)
ChangeLogBox:AddLabel('<font color="rgb(50,255,80)">+Auto Damage Figure</font>', true)
ChangeLogBox:AddLabel('<font color="rgb(50,255,80)">+Anti Sally[FE]</font>', true)
ChangeLogBox:AddLabel('<font color="rgb(50,255,80)">+Anti Haste[Client, failure rate]</font>', true)

local ExecBox = Tabs.Info:AddRightGroupbox("Executor Check", "cpu")
do
	local execName, execVer = "Unknown", "?"
	pcall(function()
		if identifyexecutor then
			local a, b = identifyexecutor()
			execName = tostring(a or "Unknown")
			execVer = tostring(b or "?")
		elseif getexecutorname then
			execName = tostring(getexecutorname())
		end
	end)
	ExecBox:AddLabel(
		string.format('<font color="rgb(255,60,60)">Executor: %s</font>  <font color="rgb(200,200,200)">%s</font>', execName, execVer),
		true
	)

	local checks = {
		{ "getgenv", getgenv },
		{ "fireproximityprompt", fireproximityprompt or Firepp },
		{ "firetouchinterest", firetouchinterest },
		{ "isnetworkowner", isnetworkowner },
		{ "hookmetamethod", hookmetamethod },
		{ "getnamecallmethod", getnamecallmethod },
		{ "setclipboard", setclipboard },
		{ "writefile", writefile },
		{ "readfile", readfile },
		{ "isfile", isfile },
		{ "getconnections", getconnections },
		{ "sethiddenproperty", sethiddenproperty },
		{ "setsimulationradius", setsimulationradius },
		{ "gethui", gethui },
		{ "cloneref", cloneref },
		{ "getcustomasset", getcustomasset },
		{ "Drawing", Drawing },
		{ "newcclosure", newcclosure },
		{ "checkcaller", checkcaller },
		{ "getgc", getgc },
	}
	local okCount, total = 0, #checks
	for _, c in ipairs(checks) do
		local ok = c[2] ~= nil
		if ok then okCount += 1 end
		local reason = ok and "" or " — thiếu trên executor"
		ExecBox:AddLabel(
			string.format("%s %s%s", ok and "✅" or "❌", c[1], reason),
			true
		)
	end
	local ratio = okCount / total
	end
local PrankBox = Tabs.Other:AddLeftGroupbox("Prank","wand-sparkles")
local TwerkAnim = Instance.new("Animation")
TwerkAnim.AnimationId = "rbxassetid://12874447851"
local TwerkTrack = nil

local function SetupTwerk()
	local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
	if not hum then return end
	pcall(function()
		TwerkTrack = hum:LoadAnimation(TwerkAnim)
		if TwerkTrack then
			TwerkTrack.Looped = true
		end
	end)
end

PrankBox:AddToggle("WastefulToolOthers", {
	Text = "Wasteful Tool Other people",
	Default = false,
	Risky = true,
	Tooltip = "Làm hao tổn item phụ kiện người khác lên Sever,Có thể không hoạt động với các bản nâng cấp!",
}):AddKeyPicker("WastefulToolOthersKey", {
	Default = "V",
	Mode = "Hold",
	Text = "Wasteful Tool Others",
	SyncToggleState = false,
})

task.defer(function()
	task.wait(0.5)
	pcall(function()
		local t = Toggles.WastefulToolOthers
		if not t then return end
		local lbl = t.TextLabel or (t.Object and t.Object:FindFirstChildWhichIsA("TextLabel", true))
		if lbl then
			lbl.RichText = true
			lbl.Text = '<font color="rgb(255,20,147)">Wasteful Tool Other people</font>'
		end
	end)
end)

PrankBox:AddToggle("UpsideDown", {
	Text = "Character upside down",
	Default = false,
	Tooltip = "làm nhân vật bạn ĐI BẰNG ĐẦU",
	Callback = function(Value)
		local char = LocalPlayer.Character
		local coll = char and char:FindFirstChild("Collision")
		if not coll then return end
		local rot = coll.Rotation
		if Value then
			coll.Rotation = Vector3.new(rot.X, rot.Y, -90)
		else
			coll.Rotation = Vector3.new(rot.X, rot.Y, 0)
		end
	end,
})

PrankBox:AddToggle("DanceTwerk", {
	Text = "Dance Twerk",
	Default = false,
	Tooltip = "Nhảy điệu nhảy hài hước",
	Callback = function(Value)
		if Value then
			SetupTwerk()
			if TwerkTrack then
				pcall(function() TwerkTrack:Play() end)
			end
		else
			if TwerkTrack then
				pcall(function() TwerkTrack:Stop() end)
			end
		end
	end,
})

-- Giữ twerk khi respawn
table.insert(Connections, LocalPlayer.CharacterAdded:Connect(function()
	task.wait(1)
	if Toggles.DanceTwerk and Toggles.DanceTwerk.Value then
		SetupTwerk()
		if TwerkTrack then pcall(function() TwerkTrack:Play() end) end
	end
	if Toggles.UpsideDown and Toggles.UpsideDown.Value then
		local coll = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Collision")
		if coll then
			local rot = coll.Rotation
			coll.Rotation = Vector3.new(rot.X, rot.Y, -90)
		end
	end
end))
local BringBox = Tabs.Other:AddLeftGroupbox("Bring","magnet")
-- Helpers Bring / Orbit (Drops folder = item game đã drop)
local isBringDropsRunning = false
local OrbitDroppedItemsConnection = nil
local OrbitDroppedItemsAngle = 0
local OrbitDroppedItemsLastTeleport = 0
local OrbitDroppedItemsPauseUntil = 0

local function SafeTeleportDropItem(dropItem, targetCFrame)
	if not dropItem or not dropItem.Parent then return end
	pcall(function()
		if dropItem.PivotTo then
			dropItem:PivotTo(targetCFrame)
		elseif dropItem:IsA("BasePart") then
			dropItem.CFrame = targetCFrame
		else
			local main = dropItem:FindFirstChild("Handle")
				or dropItem.PrimaryPart
				or dropItem:FindFirstChildWhichIsA("BasePart")
			if main then
				main.CFrame = targetCFrame
			end
		end
	end)
end

local function BringDroppedItems()
	if isBringDropsRunning then return end
	isBringDropsRunning = true
	pcall(function()
		local dropsFolder = workspace:FindFirstChild("Drops")
		local char = LocalPlayer.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if not dropsFolder or not root then return end
		local dropItems = dropsFolder:GetChildren()
		if #dropItems == 0 then
			if Notify then Notify("No dropped items in Drops", 2) end
			return
		end
		-- Trước mặt player, không đâm vào body
		local safeFront = root.CFrame * CFrame.new(0, -1.8, -3.0)
		local count = 0
		for _, dropItem in ipairs(dropItems) do
			if dropItem and dropItem.Parent then
				local jitter = Vector3.new(
					math.random(-8, 8) * 0.12,
					0.1,
					math.random(-8, 8) * 0.12
				)
				SafeTeleportDropItem(dropItem, CFrame.new(safeFront.Position + jitter))
				count = count + 1
				if count % 25 == 0 then
					task.wait()
				end
			end
		end
		if Notify then Notify("Brought " .. tostring(count) .. " dropped items", 2) end
	end)
	isBringDropsRunning = false
end

BringBox:AddButton({
	Text = "Bring Item Dropped",
	Func = function()
		task.spawn(BringDroppedItems)
	end,
})
-- Tooltip: gán nếu library hỗ trợ sau khi tạo button; hoặc dùng AddLabel:
BringBox:AddLabel("Bring: chỉ item trong workspace.Drops (item game đã drop)", true)

BringBox:AddToggle("OrbitDroppedItems", {
	Text = "Orbit Item",
	Default = false,
	Tooltip = "Giúp Xoay Item xung quanh người chơi",
	Callback = function(Value)
		if OrbitDroppedItemsConnection then
			OrbitDroppedItemsConnection:Disconnect()
			OrbitDroppedItemsConnection = nil
		end
		if not Value then return end
		OrbitDroppedItemsAngle = 0
		OrbitDroppedItemsLastTeleport = tick()
		OrbitDroppedItemsPauseUntil = 0
		OrbitDroppedItemsConnection = RunService.Heartbeat:Connect(function(dt)
			local char = LocalPlayer.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			local dropsFolder = workspace:FindFirstChild("Drops")
			if not root or not dropsFolder then return end
			local height = (Options.OrbitDroppedItemsHeight and Options.OrbitDroppedItemsHeight.Value) or 2
			local distance = (Options.OrbitDroppedItemsDistance and Options.OrbitDroppedItemsDistance.Value) or 6
			local speed = (Options.OrbitDroppedItemsSpeed and Options.OrbitDroppedItemsSpeed.Value) or 1
			local now = tick()
			local list = {}
			for _, obj in ipairs(dropsFolder:GetChildren()) do
				if obj:IsA("Model") or obj:IsA("BasePart") then
					list[#list + 1] = obj
				end
			end
			local count = #list
			if count == 0 then return end
			-- Mỗi 10s kéo về gần để chống despawn
			if now - OrbitDroppedItemsLastTeleport >= 10 then
				OrbitDroppedItemsLastTeleport = now
				OrbitDroppedItemsPauseUntil = now + 2
				local safeCenter = root.CFrame * CFrame.new(0, -1.8, -2.5)
				for _, obj in ipairs(list) do
					local jitter = Vector3.new(math.random(-6, 6) * 0.1, 0.1, math.random(-6, 6) * 0.1)
					SafeTeleportDropItem(obj, CFrame.new(safeCenter.Position + jitter))
				end
			end
			if now < OrbitDroppedItemsPauseUntil then return end
			OrbitDroppedItemsAngle = OrbitDroppedItemsAngle + dt * speed
			for i, obj in ipairs(list) do
				local ang = OrbitDroppedItemsAngle + ((i - 1) / count) * math.pi * 2
				local offset = Vector3.new(
					math.cos(ang) * distance,
					height,
					math.sin(ang) * distance
				)
				local pos = root.Position + offset
				if obj:IsA("Model") then
					pcall(function() obj:PivotTo(CFrame.new(pos)) end)
				else
					pcall(function() obj.CFrame = CFrame.new(pos) end)
				end
			end
		end)
	end,
})

BringBox:AddSlider("OrbitDroppedItemsHeight", {
	Text = "Orbit Height",
	Default = 2,
	Min = -20,
	Max = 20,
	Rounding = 1,
	Compact = false,
	Tooltip = "Chiều cao orbit item quanh player",
})
BringBox:AddSlider("OrbitDroppedItemsDistance", {
	Text = "Orbit Distance",
	Default = 6,
	Min = 1,
	Max = 20,
	Rounding = 1,
	Compact = false,
})
BringBox:AddSlider("OrbitDroppedItemsSpeed", {
	Text = "Orbit Speed",
	Default = 1,
	Min = 0.1,
	Max = 5,
	Rounding = 1,
	Compact = false,
})
-- ===== Kill with Chair — BodyPosition x8 =====
local KillChairConn = nil
local KillChairForces = {} -- BodyPosition instances

local CHAIR_PART_NAMES = {
	"Collider", "ColliderRampFront", "ColliderWheels", "Seat",
	"Arms", "Base", "Metal", "PromptBlocker",
}

local function KillChairCleanup()
	for _, bp in ipairs(KillChairForces) do
		pcall(function()
			if bp and bp.Parent then bp:Destroy() end
		end)
	end
	table.clear(KillChairForces)
	if KillChairConn then
		if typeof(KillChairConn) == "RBXScriptConnection" then
			KillChairConn:Disconnect()
		else
			task.cancel(KillChairConn)
		end
		KillChairConn = nil
	end
end

BringBox:AddDropdown("KillChairTarget", {
	Text = "Kill Chair Target",
	Default = "Nearest",
	Values = { "Nearest" },
})

task.spawn(function()
	task.wait(0.5)
	local function refresh()
		local vals = { "Nearest" }
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr == LocalPlayer then
				table.insert(vals, "★ YOU (cẩn thận): " .. plr.Name)
			else
				table.insert(vals, plr.Name)
			end
		end
		if Options.KillChairTarget and Options.KillChairTarget.SetValues then
			Options.KillChairTarget:SetValues(vals)
		end
	end
	refresh()
	Players.PlayerAdded:Connect(refresh)
	Players.PlayerRemoving:Connect(refresh)
end)

BringBox:AddToggle("KillPlayerWithChair", {
	Text = "Kill the player With a Chair",
	Default = false,
	Risky = true,
	Tooltip = "Giết người chơi khác bằng ghế,Chỉ hoạt động Floor Achiever",
	Callback = function(Value)
		KillChairCleanup()
		if not Value then return end

		local floorVal = Floor and Floor.Value
		if floorVal ~= "Achiever" and floorVal ~= "The Achiever" and floorVal ~= "Achiver" then
			if Notify then Notify("Kill Chair: chỉ Floor Achiever!", 3) end
			if Toggles.KillPlayerWithChair then Toggles.KillPlayerWithChair:SetValue(false) end
			return
		end

		KillChairConn = RunService.Heartbeat:Connect(function()
			if not (Toggles.KillPlayerWithChair and Toggles.KillPlayerWithChair.Value) then
				KillChairCleanup()
				return
			end

			local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
			if not myRoot then return end

			local sel = Options.KillChairTarget and Options.KillChairTarget.Value or "Nearest"
			local targetPlr = nil
			if sel == "Nearest" or sel == "" then
				local best, bd = nil, 325
				for _, plr in ipairs(Players:GetPlayers()) do
					if plr ~= LocalPlayer then
						local r = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
						if r then
							local d = (r.Position - myRoot.Position).Magnitude
							if d < bd then best, bd = plr, d end
						end
					end
				end
				targetPlr = best
			else
				local name = string.gsub(sel, "^★ YOU %(cẩn thận%): ", "")
				targetPlr = Players:FindFirstChild(name)
			end
			if not targetPlr or not targetPlr.Character then return end
			local tHum = targetPlr.Character:FindFirstChildOfClass("Humanoid")
			local tRoot = targetPlr.Character:FindFirstChild("HumanoidRootPart")
			if not tHum or not tRoot then return end
			if tHum.Health <= 0 then
				if Notify then Notify("Kill Player: " .. targetPlr.Name .. " Success! ✅", 4) end
				pcall(function()
					local s = Instance.new("Sound", game:GetService("SoundService"))
					s.SoundId = "rbxassetid://4612375233"
					s.Volume = 5
					s:Play()
					task.delay(2, function() s:Destroy() end)
				end)
				Toggles.KillPlayerWithChair:SetValue(false)
				KillChairCleanup()
				return
			end

			-- Mọi ghế có Prompt (không giới hạn khoảng cách)
			local chairs = {}
			local function scan(parent)
				if not parent then return end
				for _, d in ipairs(parent:GetDescendants()) do
					if d:IsA("Model") then
						local n = string.lower(d.Name)
						if string.find(n, "chair", 1, true) then
							local pr = d:FindFirstChildWhichIsA("ProximityPrompt", true)
							if pr then table.insert(chairs, d) end
						end
					end
				end
			end
			scan(workspace)
			local rooms = workspace:FindFirstChild("CurrentRooms")
			if rooms then scan(rooms) end
			if #chairs == 0 then return end

			local fire = Firepp or fireproximityprompt
			local targetPos = tRoot.Position

			for i = 1, math.min(3, #chairs) do
				local chair = chairs[i]
				local pr = chair:FindFirstChildWhichIsA("ProximityPrompt", true)
				if fire and pr then
					for _ = 1, 5 do pcall(fire, pr) end
				end

				local used = {}
				for _, partName in ipairs(CHAIR_PART_NAMES) do
					local part = chair:FindFirstChild(partName, true)
					if part and part:IsA("BasePart") and not used[part] then
						used[part] = true
						part.Anchored = false
						local bp = part:FindFirstChild("LeafChairForce")
						if not bp then
							bp = Instance.new("BodyPosition")
							bp.Name = "LeafChairForce"
							bp.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
							bp.P = 1e5
							bp.D = 1e3
							bp.Parent = part
							table.insert(KillChairForces, bp)
						end
						-- offset lệch nhẹ mỗi part → dao động mạnh
						local ox = (math.random() - 0.5) * 12
						local oy = (math.random() - 0.5) * 8
						local oz = (math.random() - 0.5) * 12
						bp.Position = targetPos + Vector3.new(ox, oy, oz)
					end
				end
				-- fallback: mọi BasePart nếu thiếu tên
				if next(used) == nil then
					for _, part in ipairs(chair:GetDescendants()) do
						if part:IsA("BasePart") and not used[part] then
							used[part] = true
							part.Anchored = false
							local bp = part:FindFirstChild("LeafChairForce") or Instance.new("BodyPosition")
							bp.Name = "LeafChairForce"
							bp.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
							bp.P = 1e5
							bp.Parent = part
							table.insert(KillChairForces, bp)
							bp.Position = targetPos + Vector3.new(math.random(-6, 6), math.random(-4, 4), math.random(-6, 6))
							if #KillChairForces >= 8 then break end
						end
					end
				end
			end
		end)
	end,
})

task.defer(function()
	task.wait(0.4)
	pcall(function()
		local t = Toggles.KillPlayerWithChair
		if not t then return end
		local lbl = t.TextLabel or (t.Object and t.Object:FindFirstChildWhichIsA("TextLabel", true))
		if lbl then
			lbl.RichText = true
			lbl.TextSize = math.max(10, (lbl.TextSize or 14) - 1)
			lbl.Text = '<font color="rgb(255,40,40)">Kill the player With a Chair</font>'
		end
	end)
end)

task.spawn(function()
	while task.wait(1) do
		local t = Toggles.KillPlayerWithChair
		if not t or not t.SetDisabled then continue end
		local floorVal = Floor and Floor.Value
		local ok = (floorVal == "Achiever" or floorVal == "The Achiever" or floorVal == "Achiver")
		t:SetDisabled(not ok)
		if not ok and t.Value then t:SetValue(false) end
	end
end)
-- ===== Bring Drawers =====
local BringDrawerConn = nil
local BroughtDrawers = {}
local cachedRoom, cachedNextRoom = nil, nil
local lastRoomNum = nil
local cachedDrawers = {}
local cachedDrawerRoom = nil

local function LeafGetCurrentRooms()
	local currentRooms = workspace:FindFirstChild("CurrentRooms")
	if not currentRooms then return nil, nil end
	local roomNum = tonumber(LocalPlayer:GetAttribute("CurrentRoom"))
	if not roomNum then
		local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
		if not hrp then return nil, nil end
		local closestRoom, closestDist = nil, math.huge
		for _, room in ipairs(currentRooms:GetChildren()) do
			if room:IsA("Model") then
				local ok, piv = pcall(function() return room:GetPivot() end)
				if ok and piv then
					local d = (piv.Position - hrp.Position).Magnitude
					if d < closestDist then
						closestDist = d
						closestRoom = room
					end
				end
			end
		end
		if closestRoom then roomNum = tonumber(closestRoom.Name) end
	end
	if roomNum and roomNum ~= lastRoomNum then
		lastRoomNum = roomNum
		cachedRoom = currentRooms:FindFirstChild(tostring(roomNum))
		cachedNextRoom = currentRooms:FindFirstChild(tostring(roomNum + 1))
	end
	return cachedRoom, cachedNextRoom
end

local function LeafFindAllDrawers(maxDist)
	local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
	if not hrp then return {} end
	local currentRoom, nextRoom = LeafGetCurrentRooms()
	if not currentRoom then return {} end
	if currentRoom ~= cachedDrawerRoom then
		cachedDrawerRoom = currentRoom
		cachedDrawers = {}
		local function scanRoom(room)
			if not room then return end
			for _, o in ipairs(room:GetDescendants()) do
				if o:IsA("Model") and o.Name:find("Drawer") then
					local dMain = o:FindFirstChild("Main")
					if dMain and dMain:IsA("BasePart") then
						local activatePrompt
						local knobs = o:FindFirstChild("Knobs")
						if knobs then
							for _, p in ipairs(knobs:GetDescendants()) do
								if p:IsA("ProximityPrompt") and p.Name:find("Activate") then
									activatePrompt = p
									break
								end
							end
						end
						if activatePrompt then
							table.insert(cachedDrawers, {
								model = o,
								main = dMain,
								activatePrompt = activatePrompt,
								origCF = dMain.CFrame,
								origAnch = dMain.Anchored,
							})
						end
					end
				end
			end
		end
		scanRoom(currentRoom)
		scanRoom(nextRoom)
	end
	local list = {}
	for _, dr in ipairs(cachedDrawers) do
		if not BroughtDrawers[dr.model]
			and dr.model.Parent
			and dr.main and dr.main.Parent
			and dr.activatePrompt and dr.activatePrompt.Parent
			and dr.activatePrompt.Enabled
		then
			local d = (dr.main.Position - hrp.Position).Magnitude
			if d <= maxDist then
				dr.dist = d
				table.insert(list, dr)
			end
		end
	end
	table.sort(list, function(a, b) return a.dist < b.dist end)
	return list
end

local function LeafBringOneDrawer(dr)
	local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
	if not hrp then return false end
	if not dr.main or not dr.main.Parent then return false end
	if not dr.activatePrompt or not dr.activatePrompt.Parent then return false end
	if not dr.activatePrompt.Enabled then return true end

	local origCF = dr.main.CFrame
	local origAnch = dr.main.Anchored
	local fire = Firepp or fireproximityprompt

	dr.main.Anchored = false
	local start = tick()
	local promptOffTime = nil
	local looted = false
	while tick() - start < 0.5 do
		if not (Toggles.BringDrawers and Toggles.BringDrawers.Value) then break end
		local cf = hrp.CFrame * CFrame.new(0, 0.75, -0.5)
		dr.main.CFrame = cf
		dr.main.AssemblyLinearVelocity = Vector3.zero
		dr.main.AssemblyAngularVelocity = Vector3.zero
		if dr.activatePrompt and dr.activatePrompt.Parent then
			dr.activatePrompt.Enabled = true
			if fire then pcall(fire, dr.activatePrompt) end
		end
		local hasLoot = false
		for _, d in ipairs(dr.model:GetDescendants()) do
			if (d.Name == "GoldLive" or d.Name == "SpawnPile") and d:IsA("BasePart") then
				hasLoot = true
				d.CFrame = hrp.CFrame * CFrame.new(0, 0, -0.5)
			end
		end
		if dr.activatePrompt and not dr.activatePrompt.Enabled then
			if not promptOffTime then promptOffTime = tick() end
			if tick() - promptOffTime > 0.2 and not hasLoot then
				looted = true
				break
			end
		end
		task.wait()
	end

	local startCF = dr.main.CFrame
	for i = 1, 10 do
		if not dr.main or not dr.main.Parent then break end
		dr.main.CFrame = startCF:Lerp(origCF, i / 10)
		task.wait(1 / 60)
	end
	if dr.main and dr.main.Parent then
		dr.main.CFrame = origCF
		dr.main.AssemblyLinearVelocity = Vector3.zero
		dr.main.AssemblyAngularVelocity = Vector3.zero
		dr.main.Anchored = origAnch
	end
	if dr.activatePrompt and dr.activatePrompt.Parent then
		dr.activatePrompt.Enabled = true
	end
	return looted
end

BringBox:AddToggle("BringDrawers", {
	Text = "Bring Drawers",
	Default = false,
	Tooltip = "Mang ngăn kéo đến vị trí người chơi",
	Callback = function(Value)
		if BringDrawerConn then
			task.cancel(BringDrawerConn)
			BringDrawerConn = nil
		end
		if not Value then
			BroughtDrawers = {}
			cachedDrawerRoom = nil
			lastRoomNum = nil
			return
		end
		BroughtDrawers = {}
		cachedDrawerRoom = nil
		lastRoomNum = nil
		BringDrawerConn = task.spawn(function()
			while Toggles.BringDrawers and Toggles.BringDrawers.Value do
				local maxDist = (Options.BringDrawersRange and Options.BringDrawersRange.Value) or 45
				local drawers = LeafFindAllDrawers(maxDist)
				for _, dr in ipairs(drawers) do
					if not (Toggles.BringDrawers and Toggles.BringDrawers.Value) then break end
					local ok = pcall(LeafBringOneDrawer, dr)
					if ok then
						BroughtDrawers[dr.model] = true
					end
				end
				task.wait(0.05)
			end
		end)
	end,
})

BringBox:AddSlider("BringDrawersRange", {
	Text = "Bring Drawers Range",
	Default = 45,
	Min = 10,
	Max = 80,
	Rounding = 0,
	Suffix = " studs",
})
-- ===== hết Bring Drawers =====
local BringItemNames = {
	Key = true, KeyObtain = true,
	Vitamin = true, Vitamins = true,
	Lockpick = true, LockPick = true,
	Crucifix = true, SkeletonKey = true,
	Candle = true, Lighter = true, Flashlight = true, Shakelight = true,
	Battery = true, Bandage = true, AlarmClock = true,
}
local LeafBrought = {} -- [Instance] = {canCollide=..., massless=..., anchored=...}

BringBox:AddToggle("BringItem", {
	Text = "Bring Item",
	Default = false,
	Tooltip = "Bring Các Item trong phạm vi game cho phép",
	Callback = function(Value)
		if not Value then
			for obj, old in pairs(LeafBrought) do
				pcall(function()
					if obj and obj.Parent and obj:IsA("BasePart") then
						obj.CanCollide = old.canCollide
						obj.Massless = old.massless
						obj.Anchored = old.anchored
					end
				end)
			end
			table.clear(LeafBrought)
		end
	end,
})
local DestroyBox = Tabs.Other:AddRightGroupbox("Destroy", "bomb")

-- Hạ TV xuống void (Abysall Under Map Y=-120) — CHỮ ĐỎ
local function LeafLowerTV(tv)
	if not tv or not tv.Parent then return end
	pcall(function()
		for _, p in ipairs(tv:GetDescendants()) do
			if p:IsA("BasePart") then
				p.Anchored = true
				p.CanCollide = false
			end
		end
		local pivot = tv:GetPivot()
		tv:PivotTo(CFrame.new(pivot.Position.X, -120, pivot.Position.Z))
	end)
end

-- Lật TV (Abysall Rotate & Lift Orientation 0,180,180)
local function LeafOverthrowTV(tv)
	if not tv or not tv.Parent then return end
	pcall(function()
		for _, p in ipairs(tv:GetDescendants()) do
			if p:IsA("BasePart") then
				p.Anchored = true
				p.Orientation = Vector3.new(0, 180, 180)
			end
		end
		local pivot = tv:GetPivot()
		tv:PivotTo(pivot * CFrame.Angles(0, math.rad(180), math.rad(180)) * CFrame.new(0, 2, 0))
	end)
end

local function LeafFindNoiseTVs()
	local list = {}
	local function add(m)
		if m and m:IsA("Model") then
			local n = m.Name
			if n == "TV_Stand" or n == "Noise_TV" or n == "NoiseTV" then
				table.insert(list, m)
			end
		end
	end
	local misc = workspace:FindFirstChild("Misc")
	if misc then for _, c in ipairs(misc:GetChildren()) do add(c) end end
	for _, c in ipairs(workspace:GetChildren()) do add(c) end
	local char = LocalPlayer.Character
	if char then
		for _, t in ipairs(char:GetChildren()) do
			if t:IsA("Tool") then add(t) end
		end
	end
	return list
end

DestroyBox:AddToggle("LowerPositionTV", {
	Text = "Lower Position TV",
	Default = false,
	Risky = true,
	Tooltip = "Hạ TV Noise xuống Y=-120 Under Map",
	Callback = function(Value)
		if not Value then return end
		for _, tv in ipairs(LeafFindNoiseTVs()) do
			LeafLowerTV(tv)
		end
	end,
})
task.defer(function()
	task.wait(0.4)
	pcall(function()
		local t = Toggles.LowerPositionTV
		if not t then return end
		local lbl = t.TextLabel or (t.Object and t.Object:FindFirstChildWhichIsA("TextLabel", true))
		if lbl then
			lbl.RichText = true
			lbl.Text = '<font color="rgb(255,40,40)">Lower Position TV</font>'
		end
	end)
end)

DestroyBox:AddToggle("BypassOverthrowTV", {
	Text = "Bypass Overthrow TV",
	Default = false,
	Tooltip = "Lật TV Noise Orientation",
	Callback = function(Value)
		if not Value then return end
		for _, tv in ipairs(LeafFindNoiseTVs()) do
			LeafOverthrowTV(tv)
		end
	end,
})
-- Teleport Entity: trước mặt entity 7.85 studs (double confirm)
local LeafTpEntityArmed = false
DestroyBox:AddButton({
	Text = "Teleport Entity",
	Func = function()
		if not LeafTpEntityArmed then
			LeafTpEntityArmed = true
			if Notify then Notify("Bạn chắc chắn?", 3) end
			task.delay(3, function() LeafTpEntityArmed = false end)
			return
		end
		LeafTpEntityArmed = false
		local char = LocalPlayer.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if not root then return end
		local names = {
			"RushMoving","AmbushMoving","BackdoorRush","A60","A120",
			"GlitchRush","GlitchAmbush","BashMoving","FrozenAmbush",
		}
		local best, bestD = nil, math.huge
		for _, n in ipairs(names) do
			local m = workspace:FindFirstChild(n)
			if m then
				local p = m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart")
				if p then
					local d = (p.Position - root.Position).Magnitude
					if d < bestD then bestD, best = d, p end
				end
			end
		end
		if not best then
			if Notify then Notify("Không thấy entity", 2) end
			return
		end
		-- dự đoán phía trước (LookVector * tốc độ ước lượng)
		local look = best.CFrame.LookVector
		local vel = best.AssemblyLinearVelocity
		if vel.Magnitude > 1 then look = vel.Unit end
		local target = best.Position + look * 7.85
		char:PivotTo(CFrame.new(target, target + look))
	end,
})
task.defer(function()
	task.wait(0.4)
	pcall(function()
		-- Obsidian button label đỏ (nếu có TextLabel trong group)
		for _, d in ipairs((DestroyBox.Container or DestroyBox.Object or Instance.new("Folder")):GetDescendants()) do
			if d:IsA("TextLabel") and d.Text == "Teleport Entity" then
				d.RichText = true
				d.Text = '<font color="rgb(255,40,40)">Teleport Entity</font>'
			end
		end
	end)
end)

local OtherMainBox = Tabs.Other:AddRightGroupbox("Other-Main", "bomb")
OtherMainBox:AddToggle("DisableTimothyDamage", {
	Text = "Disable Hit Damage Of Timothy",
	Default = false,
	Risky = true,
	Tooltip = "Xoá sổ Timothy,Dame",
	Callback = function(Value)
		local folders = {
			ReplicatedStorage:FindFirstChild("ClientModules"),
			ReplicatedStorage:FindFirstChild("ModulesClient"),
		}
		for _, folder in ipairs(folders) do
			if folder then
				local sp = folder:FindFirstChild("SpiderJumpscare", true)
					or folder:FindFirstChild("_SpiderJumpscare", true)
				if sp then
					sp.Name = Value and "_SpiderJumpscare" or "SpiderJumpscare"
				end
			end
		end
	end,
})
-- ===== namecall: CHỈ 1 LẦN =====
if typeof(hookmetamethod) == "function" then
	local oldNc
	oldNc = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
		if Library and Library.Unloaded then
			return oldNc(self, ...)
		end
		local ok, method = pcall(getnamecallmethod)
		if not ok or not method then
			return oldNc(self, ...)
		end
		if method == "FireServer" or method == "InvokeServer" then
			local n = self and self.Name
			if n == "ClutchHeartbeat" and Toggles.AutoHeartbeat and Toggles.AutoHeartbeat.Value then
				return oldNc(self, true)
			end
			if method == "FireServer" and n == "Crouch" and Toggles.FigureHearing and Toggles.FigureHearing.Value then
				return oldNc(self, true, true)
			end
			if Toggles.DisableTimothyDamage and Toggles.DisableTimothyDamage.Value and n then
				local ln = string.lower(tostring(n))
				if ln:find("timothy") or ln:find("spider") then
					return nil
				end
			end
			if method == "FireServer" and n == "MotorReplication" then
				local eyesOn = Toggles.EyesDamage and Toggles.EyesDamage.Value
				local lookOn = Toggles.LookmanDamage and Toggles.LookmanDamage.Value
				local hasEyes = workspace:FindFirstChild("Eyes")
					or workspace:FindFirstChild("Lookman")
					or workspace:FindFirstChild("EyesRushMode")
				local hasLook = workspace:FindFirstChild("BackdoorLookman")
					or workspace:FindFirstChild("Lookman")
				if (eyesOn and hasEyes) or (lookOn and hasLook) then
					local fv = Floor and Floor.Value
					if fv == "Fools" or fv == "OldHotel" then
						return oldNc(self, 0, -65, 0, false)
					end
					return oldNc(self, -650)
				end
			end
		end
		return oldNc(self, ...)
	end))
	end
task.defer(function()
	task.wait(0.4)
	pcall(function()
		local t = Toggles.DisableTimothyDamage
		if not t then return end
		local lbl = t.TextLabel or (t.Object and t.Object:FindFirstChildWhichIsA("TextLabel", true))
		if lbl then
			lbl.RichText = true
			lbl.TextSize = math.max(10, (lbl.TextSize or 14) - 1)
			lbl.Text = '<font color="rgb(255,40,40)">Disable Hit Damage Of Timothy</font>'
		end
	end)
end)

local PlayerBox = Tabs.Main:AddLeftGroupbox('Body','person-standing')
local GameBox = Tabs.Main:AddLeftGroupbox('Game Management','gamepad-2')
local SubFloors = Tabs.Floor:AddSubTab("Floors", "building")
local SubExploit = Tabs.Floor:AddSubTab("Exploit", "biohazard")
local SubSpawn = Tabs.Floor:AddSubTab("Spawn", "rbxassetid://11287256504")
-- ===== SPAWN SUBTAB (client-only) =====
local SpawnEntityBox = SubSpawn:AddLeftGroupbox("Entities", "ghost")
local SpawnItemBox = SubSpawn:AddRightGroupbox("Items", "package")

local LeafEntityCreator = nil
local function LeafGetEntityCreator()
	if LeafEntityCreator then return LeafEntityCreator end
	local ok, mod = pcall(function()
		return loadstring(game:HttpGet("https://raw.githubusercontent.com/RegularVynixu/Utilities/main/Doors%20Entity%20Spawner/Source.lua"))()
	end)
	if ok and mod then
		LeafEntityCreator = mod
		return mod
	end
	if Notify then Notify("Entity Spawner load fail", 4) end
	return nil
end

local function LeafMainGame()
	local ui = LocalPlayer.PlayerGui:FindFirstChild("MainUI")
	local init = ui and ui:FindFirstChild("Initiator")
	return init and init:FindFirstChild("Main_Game")
end

local function LeafCurrentRoom()
	local rooms = workspace:FindFirstChild("CurrentRooms")
	if not rooms then return nil end
	local n = LocalPlayer:GetAttribute("CurrentRoom") or (LatestRoom and LatestRoom.Value)
	return rooms:FindFirstChild(tostring(n)) or rooms:FindFirstChild(tostring(game.ReplicatedStorage.GameData.LatestRoom.Value))
end

local function LeafTagClient(inst)
	if not inst then return end
	pcall(function()
		inst:SetAttribute("LeafClientSpawn", true)
		inst:SetAttribute("LeafFakeItem", true)
	end)
end

-- ===== Spawn A-60 (1 click) =====
SpawnEntityBox:AddButton({
	Text = "Spawn A-60",
	Func = function()
		local Creator = LeafGetEntityCreator()
		if not Creator then return end
		local entity = Creator.createEntity({
			CustomName = "A-60",
			Model = "rbxassetid://11367941314",
			Speed = 290,
			DelayTime = 3.2,
			HeightOffset = 0,
			CanKill = false,
			KillRange = 40,
			BreakLights = true,
			FlickerLights = { true, 2 },
			Cycles = { Min = 1, Max = 1, WaitTime = 1 },
			CamShake = { true, { 4, 18, 0.1, 1 }, 90 },
			Jumpscare = { false, {} },
			CustomDialog = { "A-60 (client)" },
		})
		Creator.runEntity(entity)
		if Notify then Notify("Spawned A-60 (client)", 3) end
	end,
})

-- ===== Spawn A-60 HardCode [Kill] — chữ đỏ + double-click =====
local A60HardLast = 0
SpawnEntityBox:AddButton({
	Text = "Spawn A-60 HardCode[Kill]",
	Func = function()
		local now = tick()
		if now - A60HardLast > 1.3 then
			A60HardLast = now
			if Notify then Notify("Bạn chắc chắn? Bấm lần 2 để spawn A-60 HardCode", 2) end
			return
		end
		A60HardLast = 0

		local Creator = LeafGetEntityCreator()
		if not Creator then return end
		local entity = Creator.createEntity({
			CustomName = "A-60 Hard",
			Model = "rbxassetid://11367941314",
			Speed = 380,
			DelayTime = 2.5,
			HeightOffset = 0,
			CanKill = true,
			KillRange = 55,
			BreakLights = true,
			FlickerLights = { true, 3 },
			Cycles = { Min = 3, Max = 5, WaitTime = 1.2 },
			CamShake = { true, { 7, 22, 0.08, 1.4 }, 120 },
			Jumpscare = {
				true,
				{
					Image1 = "rbxassetid://11287256504",
					Image2 = "rbxassetid://11287256504",
					Shake = true,
					Sound1 = { 10483790459, { Volume = 0.8 } },
					Sound2 = { 10483837590, { Volume = 1 } },
					Flashing = { true, Color3.fromRGB(255, 40, 40) },
					Tease = { true, Min = 2, Max = 4 },
				},
			},
			CustomDialog = { "A-60 HardCode (client kill)" },
		})
		Creator.runEntity(entity)
		if Notify then Notify("A-60 HardCode spawned (client)", 3) end
	end,
})
task.defer(function()
	task.wait(0.5)
	pcall(function()
		for _, d in ipairs(game:GetService("CoreGui"):GetDescendants()) do
			if d:IsA("TextLabel") and d.Text == "Spawn A-60 HardCode[Kill]" then
				d.RichText = true
				d.Text = '<font color="rgb(255,40,40)">Spawn A-60 HardCode[Kill]</font>'
				break
			end
		end
	end)
end)

-- ===== Depth / Eyes / Screech / Timothy =====
SpawnEntityBox:AddButton({
	Text = "Spawn Depth",
	Func = function()
		-- Depth ≈ Glitch module (client)
		pcall(function()
			local mg = LeafMainGame()
			local room = LeafCurrentRoom()
			if not mg or not room then error("no room") end
			require(ReplicatedStorage.ClientModules.EntityModules.Glitch).stuff(require(mg), room)
		end)
		if Notify then Notify("Spawn Depth", 3) end
	end,
})

SpawnEntityBox:AddButton({
	Text = "Spawn Eyes",
	Func = function()
		pcall(function()
			local EntitySpawner = loadstring(game:HttpGet("https://raw.githubusercontent.com/dreadmania/Scripts/main/Spawner_V2.lua"))()
			EntitySpawner:Spawn("Eyes", { Damage = 0, Speed = 160, Time = 3 })
		end)
		if Notify then Notify("Spawn Eyes (client)", 3) end
	end,
})

SpawnEntityBox:AddButton({
	Text = "Spawn Screech",
	Func = function()
		pcall(function()
			local mg = LeafMainGame()
			local room = LeafCurrentRoom()
			local mod = LocalPlayer.PlayerGui.MainUI.Initiator.Main_Game.RemoteListener.Modules.Screech
				or game.StarterGui.MainUI.Initiator.Main_Game.RemoteListener.Modules.Screech
			require(mod)(require(mg), room)
		end)
		if Notify then Notify("Spawn Screech (client)", 3) end
	end,
})

SpawnEntityBox:AddButton({
	Text = "Spawn Timothy",
	Func = function()
		pcall(function()
			local a = LeafMainGame()
			local rooms = workspace.CurrentRooms
			local drawer = rooms["0"] and rooms["0"]:FindFirstChild("Assets")
			drawer = drawer and drawer:FindFirstChild("Dresser")
			drawer = drawer and drawer:FindFirstChild("DrawerContainer")
			if not drawer then
				for _, d in ipairs(rooms:GetDescendants()) do
					if d.Name == "DrawerContainer" then drawer = d break end
				end
			end
			require(a.RemoteListener.Modules.SpiderJumpscare)(require(a), drawer, 0.2)
		end)
		if Notify then Notify("Spawn Timothy (client)", 3) end
	end,
})

-- Label xanh lam
SpawnEntityBox:AddLabel(
	'<font color="rgb(80,180,255)">Các spawn / item chỉ ảo phía client — server & người khác không thấy. Crucifix chỉ hoạt động với Entity Ảo do mình sinh ra!</font>',
	true
)

-- ===== Give items (client tools + attribute) =====
local function LeafGiveFromUrl(url, name)
	local ok, err = pcall(function()
		loadstring(game:HttpGet(url))()
	end)
	task.defer(function()
		task.wait(0.4)
		for _, t in ipairs(LocalPlayer.Backpack:GetChildren()) do
			if t:IsA("Tool") then LeafTagClient(t) end
		end
		local c = LocalPlayer.Character
		if c then
			for _, t in ipairs(c:GetChildren()) do
				if t:IsA("Tool") then LeafTagClient(t) end
			end
		end
	end)
	if Notify then
		Notify((ok and "Give " or "Fail ") .. (name or "") .. (ok and " (client)" or (": " .. tostring(err))), 3)
	end
end

SpawnItemBox:AddButton({
	Text = "Give Crucifix",
	Func = function()
		pcall(function()
			loadstring(game:HttpGet("https://raw.githubusercontent.com/Fazedrab/Utilities-1/main/Crucifix"))()
		end)
		task.defer(function()
			task.wait(0.5)
			for _, t in ipairs(LocalPlayer.Backpack:GetChildren()) do
				if t:IsA("Tool") and string.lower(t.Name):find("crucifix") then
					LeafTagClient(t)
					t:SetAttribute("LeafFakeCrucifix", true)
				end
			end
		end)
		if Notify then Notify("Give Crucifix Success!", 3) end
	end,
})

SpawnItemBox:AddButton({
	Text = "Give Devil's Crucifix",
	Func = function()
		LeafGiveFromUrl("https://pastebin.com/raw/0uiXgttf", "Devil's Crucifix")
		task.defer(function()
			task.wait(0.5)
			for _, t in ipairs(LocalPlayer.Backpack:GetChildren()) do
				if t:IsA("Tool") then t:SetAttribute("LeafFakeCrucifix", true) LeafTagClient(t) end
			end
		end)
	end,
})

SpawnItemBox:AddButton({
	Text = "Give Among Us Crucifix",
	Func = function()
		LeafGiveFromUrl("https://pastebin.com/raw/jE1CawS0", "Among Us Crucifix")
		task.defer(function()
			task.wait(0.5)
			for _, t in ipairs(LocalPlayer.Backpack:GetChildren()) do
				if t:IsA("Tool") then t:SetAttribute("LeafFakeCrucifix", true) LeafTagClient(t) end
			end
		end)
	end,
})

SpawnItemBox:AddButton({
	Text = "Give Halloween Crucifix",
	Func = function()
		LeafGiveFromUrl("https://raw.githubusercontent.com/Mye123/MyeWareHub/main/Halloween%20Crucifix", "Halloween Crucifix")
		task.defer(function()
			task.wait(0.5)
			for _, t in ipairs(LocalPlayer.Backpack:GetChildren()) do
				if t:IsA("Tool") then t:SetAttribute("LeafFakeCrucifix", true) LeafTagClient(t) end
			end
		end)
	end,
})

SpawnItemBox:AddButton({
	Text = "Give Flashlight",
	Func = function()
		pcall(function()
			local shadow = game:GetObjects("rbxassetid://6219027765")[1]
			shadow.Name = "Flashlight"
			LeafTagClient(shadow)
			shadow:SetAttribute("LeafFakeItem", true)
			shadow.Parent = LocalPlayer.Backpack
		end)
		if Notify then Notify("Flashlight (client)", 3) end
	end,
})

SpawnItemBox:AddButton({
	Text = "Give Candle",
	Func = function()
		pcall(function()
			local candle = game:GetObjects("rbxassetid://8249489496")[1]
			candle.Name = "Candle"
			LeafTagClient(candle)
			candle:SetAttribute("LeafFakeItem", true)
			candle.Parent = LocalPlayer.Backpack
		end)
		if Notify then Notify("Candle (client)", 3) end
	end,
})

-- Infinite Crucifix [Client] — chỉ tool có LeafFakeCrucifix
local InfFakeCrucConn = nil
SpawnItemBox:AddToggle("InfiniteCrucifixClient", {
	Text = "infinite Crucifix[Client]",
	Default = false,
	Risky = true,
	Tooltip = "Vô hạn thánh giá ẢO phía client — không tác dụng với thánh giá thật server",
	Callback = function(Value)
		if InfFakeCrucConn then
			InfFakeCrucConn:Disconnect()
			InfFakeCrucConn = nil
		end
		if not Value then return end
		local hadFake = false
		InfFakeCrucConn = LocalPlayer.Backpack.ChildRemoved:Connect(function(child)
			if not (Toggles.InfiniteCrucifixClient and Toggles.InfiniteCrucifixClient.Value) then return end
			if not child:IsA("Tool") then return end
			-- chỉ hồi crucifix ẢO
			if child:GetAttribute("LeafFakeCrucifix") ~= true and child:GetAttribute("LeafClientSpawn") ~= true then
				return
			end
			if not string.lower(child.Name):find("crucifix") and not string.lower(child.Name):find("cross") then
				-- vẫn cho qua nếu đã tag fake
				if child:GetAttribute("LeafFakeCrucifix") ~= true then return end
			end
			task.delay(0.25, function()
				if not (Toggles.InfiniteCrucifixClient and Toggles.InfiniteCrucifixClient.Value) then return end
				-- tránh spam: chỉ 1 tool fake cùng lúc
				for _, t in ipairs(LocalPlayer.Backpack:GetChildren()) do
					if t:IsA("Tool") and t:GetAttribute("LeafFakeCrucifix") then return end
				end
				local c = LocalPlayer.Character
				if c then
					for _, t in ipairs(c:GetChildren()) do
						if t:IsA("Tool") and t:GetAttribute("LeafFakeCrucifix") then return end
					end
				end
				pcall(function()
					loadstring(game:HttpGet("https://raw.githubusercontent.com/Fazedrab/Utilities-1/main/Crucifix"))()
				end)
				task.wait(0.35)
				for _, t in ipairs(LocalPlayer.Backpack:GetChildren()) do
					if t:IsA("Tool") and not t:GetAttribute("LeafFakeCrucifix") then
						-- tag tool mới nhất trông như crucifix
						if string.lower(t.Name):find("crucifix") or string.lower(t.Name):find("cross") or true then
							t:SetAttribute("LeafFakeCrucifix", true)
							LeafTagClient(t)
							break
						end
					end
				end
			end)
		end)
		-- Character tool removed (khi cầm dùng)
		local function hookChar(char)
			char.ChildRemoved:Connect(function(child)
				if child:IsA("Tool") and (child:GetAttribute("LeafFakeCrucifix") or child:GetAttribute("LeafClientSpawn")) then
					-- fire same as backpack
					pcall(function()
						LocalPlayer.Backpack.ChildRemoved:Fire(child) -- có thể không fire được; fallback delay
					end)
					task.delay(0.25, function()
						if not (Toggles.InfiniteCrucifixClient and Toggles.InfiniteCrucifixClient.Value) then return end
						pcall(function()
							loadstring(game:HttpGet("https://raw.githubusercontent.com/Fazedrab/Utilities-1/main/Crucifix"))()
						end)
						task.wait(0.35)
						for _, t in ipairs(LocalPlayer.Backpack:GetChildren()) do
							if t:IsA("Tool") then
								t:SetAttribute("LeafFakeCrucifix", true)
								LeafTagClient(t)
								break
							end
						end
					end)
				end
			end)
		end
		if LocalPlayer.Character then hookChar(LocalPlayer.Character) end
		LocalPlayer.CharacterAdded:Connect(hookChar)
	end,
})
task.defer(function()
	task.wait(0.5)
	pcall(function()
		local t = Toggles.InfiniteCrucifixClient
		if not t then return end
		local lbl = t.TextLabel or (t.Object and t.Object:FindFirstChildWhichIsA("TextLabel", true))
		if lbl then
			lbl.RichText = true
			lbl.Text = '<font color="rgb(255,40,40)">infinite Crucifix[Client]</font>'
		end
	end)
end)

SpawnItemBox:AddButton({
	Text = "Delete Item Client",
	Func = function()
		local bp = LocalPlayer.Backpack
		local tool = bp:FindFirstChildWhichIsA("Tool")
		if not tool and LocalPlayer.Character then
			tool = LocalPlayer.Character:FindFirstChildWhichIsA("Tool")
		end
		if tool then
			local name = tool.Name
			tool:Destroy()
			if Notify then Notify("Deleted client tool: " .. name, 3) end
		else
			if Notify then Notify("Không có Tool trong kho", 3) end
		end
	end,
})

local HotelFloor = SubFloors:AddLeftGroupbox("Hotel", "hotel")
local MinesFloor = SubFloors:AddRightGroupbox("Mines", "pickaxe")
local FoolsFloor = SubFloors:AddRightGroupbox("Fools", "ghost")
local RoomsFloor = SubFloors:AddLeftGroupbox("Rooms", "door-open")
local RetroFloor = SubFloors:AddLeftGroupbox("Retro", "clock")
local OutdoorsFloor = SubFloors:AddRightGroupbox("Outdoors", "trees")
-- ===== Outdoors =====
local function LeafIsOutdoors()
	local fv = Floor and Floor.Value
	return fv == "Outdoors" or fv == "Garden" or fv == "The Outdoors"
end

local MandrakeConn = nil
local MandrakeDone = {}
OutdoorsFloor:AddToggle("RemoveMandrake", {
	Text = "Remove Mandrake",
	Default = false,
	Tooltip = "Xoá sổ Mandrake",
	Callback = function(Value)
		if MandrakeConn then task.cancel(MandrakeConn) MandrakeConn = nil end
		if not Value then return end
		MandrakeConn = task.spawn(function()
			while Toggles.RemoveMandrake and Toggles.RemoveMandrake.Value do
				if LeafIsOutdoors() then
					local roots = {}
					local rooms = workspace:FindFirstChild("CurrentRooms")
					if rooms then table.insert(roots, rooms) end
					local live = workspace:FindFirstChild("LiveEntities")
					if live then table.insert(roots, live) end
					-- chỉ children workspace tên khớp — tránh GetDescendants cả map
					for _, ch in ipairs(workspace:GetChildren()) do
						if string.lower(ch.Name):find("mandrake") then
							table.insert(roots, ch)
						end
					end
					for _, root in ipairs(roots) do
						local list = root:IsA("Model") and { root } or root:GetChildren()
						for _, o in ipairs(list) do
							if MandrakeDone[o] then continue end
							local n = string.lower(o.Name)
							if n:find("mandrake") then
								MandrakeDone[o] = true
								pcall(function()
									for _, p in ipairs(o:GetDescendants()) do
										if p:IsA("BasePart") then
											p.CanCollide = false
											p.CanTouch = false
										end
										if string.lower(p.Name):find("trigger") and not p.Name:find("Disable_") then
											p.Name = "Disable_" .. p.Name
										end
									end
									local pp = o.PrimaryPart or o:FindFirstChildWhichIsA("BasePart")
									if pp and o:IsA("Model") then
										o:PivotTo(CFrame.new(pp.Position.X, -299, pp.Position.Z))
									elseif pp then
										pp.CFrame = CFrame.new(pp.Position.X, -299, pp.Position.Z)
									end
								end)
							end
						end
					end
				end
				task.wait(0.75) -- tránh lag
			end
		end)
	end,
})

-- Delete Eyestalk (đỏ)
local EyestalkConn = nil
OutdoorsFloor:AddToggle("DeleteEyestalk", {
	Text = "Delete Eyestalk",
	Default = false,
	Risky = true,
	Tooltip = "Risk!,Cố thử xoá Trigger EyesTalk có tỉ lệ thất bại cao!",
	Callback = function(Value)
		if EyestalkConn then task.cancel(EyestalkConn) EyestalkConn = nil end
		if not Value then return end
		EyestalkConn = task.spawn(function()
			while Toggles.DeleteEyestalk and Toggles.DeleteEyestalk.Value do
				if not LeafIsOutdoors() then task.wait(0.5) continue end
				local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
				if not root then task.wait(0.3) continue end
				local rooms = workspace:FindFirstChild("CurrentRooms")
				if not rooms then task.wait(0.4) continue end
				for _, d in ipairs(rooms:GetDescendants()) do
					local n = string.lower(d.Name)
					if n:find("eyestalk") or n:find("eye_stalk") or n:find("eyestalktrigger") then
						local trigger = d:IsA("BasePart") and d or d:FindFirstChildWhichIsA("BasePart")
						if not trigger then continue end
						-- bước chạm
						pcall(function()
							if firetouchinterest then
								firetouchinterest(root, trigger, 0)
								task.wait(0.05)
								firetouchinterest(root, trigger, 1)
							end
						end)
						task.wait(0.2)
						local activated = trigger:GetAttribute("Activated") or trigger:GetAttribute("Used")
						if not activated then
							local t0 = tick()
		while tick()-t0 < 3 and Toggles.DeleteEyestalk and Toggles.DeleteEyestalk.Value do
								pcall(function()
									if d:IsA("Model") then
										d:PivotTo(root.CFrame)
									else
										trigger.CFrame = root.CFrame
									end
								end)
								task.wait(0.1)
							end
						end
						-- vẫn chưa: tắt collide + void khi gần
						if (trigger.Position - root.Position).Magnitude < 25 then
							trigger.CanCollide = false
							trigger.CanTouch = false
							trigger.CFrame = CFrame.new(trigger.Position.X, -2999, trigger.Position.Z)
							task.wait(3)
							if trigger.Position.Y < -1000 then
								if Notify then Notify("Delete Eyestalk: Success!", 3) end
								pcall(function()
									local s = Instance.new("Sound", game:GetService("SoundService"))
									s.SoundId = "rbxassetid://4612375233"
									s.Volume = 5
									s:Play()
									task.delay(2, function() s:Destroy() end)
								end)
							end
						end
					end
				end
				task.wait(0.5)
			end
		end)
	end,
})
task.defer(function()
	task.wait(0.4)
	pcall(function()
		local t = Toggles.DeleteEyestalk
		if not t then return end
		local lbl = t.TextLabel or (t.Object and t.Object:FindFirstChildWhichIsA("TextLabel", true))
		if lbl then
			lbl.RichText = true
			lbl.Text = '<font color="rgb(255,40,40)">Delete Eyestalk</font>'
		end
	end)
end)

local BrambleGodConn = nil
local BrambleBoosted = false
OutdoorsFloor:AddToggle("GodModeBramble", {
	Text = "God Mode Bramble",
	Default = false,
	Risky = true,
	Tooltip = "Bất tử trước Bramble",
	Callback = function(Value)
		if BrambleGodConn then task.cancel(BrambleGodConn) BrambleGodConn = nil end
		if not Value then
			if BrambleBoosted then
				local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
				if hum then hum.HipHeight = hum.HipHeight - 17.5 end
				BrambleBoosted = false
			end
			return
		end
		BrambleGodConn = task.spawn(function()
			while Toggles.GodModeBramble and Toggles.GodModeBramble.Value do
				local char = LocalPlayer.Character
				local root = char and char:FindFirstChild("HumanoidRootPart")
				local hum = char and char:FindFirstChildOfClass("Humanoid")
				local near = false
				if root and LeafIsOutdoors() then
					for _, o in ipairs(workspace:GetChildren()) do
						if string.lower(o.Name):find("bramble") then
							local p = o.PrimaryPart or o:FindFirstChildWhichIsA("BasePart")
							if p and (p.Position - root.Position).Magnitude <= 25 then
								near = true
								break
							end
						end
					end
					local rooms = workspace:FindFirstChild("CurrentRooms")
					if rooms and not near then
						for _, o in ipairs(rooms:GetDescendants()) do
							if string.lower(o.Name):find("bramble") and o:IsA("BasePart") then
								if (o.Position - root.Position).Magnitude <= 25 then
									near = true
									break
								end
							end
						end
					end
				end
				if hum then
					if near and not BrambleBoosted then
						hum.HipHeight = hum.HipHeight + 17.5
						BrambleBoosted = true
					elseif not near and BrambleBoosted then
						hum.HipHeight = hum.HipHeight - 17.5
						BrambleBoosted = false
					end
				end
				task.wait(0.2)
			end
		end)
	end,
})
task.defer(function()
	task.wait(0.4)
	pcall(function()
		local t = Toggles.GodModeBramble
		if not t then return end
		local lbl = t.TextLabel or (t.Object and t.Object:FindFirstChildWhichIsA("TextLabel", true))
		if lbl then
			lbl.RichText = true
			lbl.Text = '<font color="rgb(255,40,40)">God Mode Bramble</font>'
		end
	end)
end)

-- Delete Bramble (button)
OutdoorsFloor:AddButton({
	Text = "Delete Bramble",
	Func = function()
		if not LeafIsOutdoors() then
			if Notify then Notify("Delete Bramble: không phải Outdoors", 3) end
			return
		end
		local function handle(model)
			local part = model:IsA("BasePart") and model
				or model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart")
			if not part then return end
			local hasNet = false
			pcall(function()
				if isnetworkowner and isnetworkowner(part) then hasNet = true end
			end)
			if hasNet then
				pcall(function()
					if model:IsA("Model") then
						model:PivotTo(CFrame.new(-29999, -29999, -29999))
					else
						part.CFrame = CFrame.new(-29999, -29999, -29999)
					end
				end)
			else
				task.wait(2.5)
				pcall(function()
					for _, p in ipairs(model:GetDescendants()) do
						if p:IsA("BasePart") then p.CanCollide = false p.CanTouch = false end
					end
					part.CFrame = CFrame.new(-2999, -4999, -1999)
				end)
			end
			task.delay(5, function()
				if part and part.Position.Y < -1000 then
					if Notify then Notify("Delete Bramble: Success!", 3) end
				end
			end)
		end
		for _, o in ipairs(workspace:GetChildren()) do
			if string.lower(o.Name):find("bramble") then handle(o) end
		end
		local rooms = workspace:FindFirstChild("CurrentRooms")
		if rooms then
			for _, o in ipairs(rooms:GetDescendants()) do
				if string.lower(o.Name):find("bramble") and (o:IsA("Model") or o:IsA("BasePart")) then
					handle(o)
				end
			end
		end
	end,
})
OutdoorsFloor:AddToggle("ShowEyestalkPath", {
	Text = "Show Eyestalk Path",
	Default = false,
	Tooltip = "Hiển thị Path đúng của Màn chạy Eyestalk",
	Callback = function(Value)
		LeafClearBeams(LeafEyeBeams, nil)
		LeafPrevEyeNode = nil
		if not Value then return end
		local col = LeafDefaultPathColor()
		local w = LeafDefaultWidth()
		local rooms = workspace:FindFirstChild("CurrentRooms")
		if not rooms then return end
		for _, d in ipairs(rooms:GetDescendants()) do
			local n = string.lower(d.Name)
			if d:IsA("BasePart") and (n:find("eyestalk") or n:find("guiding") or n == "seekguidinglight") then
				d:SetAttribute("LeafHighlighted", nil)
				LeafPrevEyeNode = LeafMakePathBeam(d, LeafPrevEyeNode, LeafEyeBeams, col, w)
			end
		end
	end,
})

local TargetBox = SubExploit:AddLeftGroupbox("Target", "crosshair")
TargetBox:AddToggle("AutoTrapWithPlayer", {	Text = "Auto Trap With Player",
	Default = false,
	Risky = true,
	Tooltip = "Gây va chạm cạm bẫy với người chơi khác, có thể không hoạt động!",
	Callback = function(Value)
		AutoTrapCleanup()
		if not Value then return end

		AutoTrapConn = RunService.Heartbeat:Connect(function()
			if not (Toggles.AutoTrapWithPlayer and Toggles.AutoTrapWithPlayer.Value) then
				AutoTrapCleanup()
				return
			end

			local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
			if not myRoot then return end

			-- target player
			local sel = Options.AutoTrapPlayer and Options.AutoTrapPlayer.Value or "Nearest"
			local targetPlr = nil
			if sel == "Nearest" or sel == "" then
				local best, bd = nil, 500
				for _, plr in ipairs(Players:GetPlayers()) do
					if plr ~= LocalPlayer then
						local r = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
						if r then
							local d = (r.Position - myRoot.Position).Magnitude
							if d < bd then best, bd = plr, d end
						end
					end
				end
				targetPlr = best
			else
				targetPlr = Players:FindFirstChild(sel)
			end
			if not targetPlr or not targetPlr.Character then return end
			local tRoot = targetPlr.Character:FindFirstChild("HumanoidRootPart")
				or targetPlr.Character:FindFirstChild("LowerTorso")
				or targetPlr.Character:FindFirstChild("Torso")
			if not tRoot then return end
			local footPos = tRoot.Position - Vector3.new(0, 1.5, 0)

			-- types selected
			local types = Options.AutoTrapTypes and Options.AutoTrapTypes.Value or {}
			local want = {}
			if typeof(types) == "table" then
				for k, v in pairs(types) do
					if v == true then want[string.lower(tostring(k))] = true end
					if typeof(k) == "number" and typeof(v) == "string" then
						want[string.lower(v)] = true
					end
				end
			end
			if next(want) == nil then
				want.snare = true
				want.gloomegg = true
			end

			local function matchName(n)
				n = string.lower(n)
				if want.snare and n:find("snare") then return true end
											if (want.gloomegg or want["gloom egg"] or want.gloomeggs) and n:find("gloom") then return true end
				if (want.killbrick or want["kill brick"]) and (n:find("kill") or n:find("damage")) then return true end
				return false
			end

			-- collect entities
			local list = {}
			local function scan(parent)
				if not parent then return end
				for _, d in ipairs(parent:GetDescendants()) do
					if d:IsA("Model") or d:IsA("BasePart") then
						if matchName(d.Name) then
							local part = d:IsA("BasePart") and d
								or d.PrimaryPart or d:FindFirstChildWhichIsA("BasePart")
							if part then
								local dist = (part.Position - myRoot.Position).Magnitude
								table.insert(list, { inst = d, part = part, dist = dist })
							end
						end
					end
				end
			end
			scan(workspace:FindFirstChild("CurrentRooms"))
			scan(workspace)

			table.sort(list, function(a, b) return a.dist < b.dist end)

			local maxN = math.min(5, #list)
			for i = 1, maxN do
				local e = list[i]
				local part = e.part
				pcall(function()
					if e.inst:IsA("Model") and e.inst.PivotTo then
						e.inst:PivotTo(CFrame.new(footPos))
					else
						part.CFrame = CFrame.new(footPos)
					end
					-- hitbox 5,5,5
					local hb = part:FindFirstChild("LeafTrapHitbox")
					if not hb then
						hb = Instance.new("Part")
						hb.Name = "LeafTrapHitbox"
						hb.Size = Vector3.new(5, 5, 5)
						hb.Transparency = 0.7
						hb.CanCollide = true
						hb.Anchored = true
						hb.Material = Enum.Material.ForceField
						hb.Color = Color3.fromRGB(255, 50, 50)
						hb.Parent = part
						table.insert(AutoTrapHitboxes, hb)
					end
					hb.CFrame = CFrame.new(footPos)
				end)

				if (part.Position - footPos).Magnitude < 4 then
					if Notify then
						Notify("Auto Trap: Success → " .. targetPlr.Name, 2)
					end
				end
			end
		end)
	end,
})

task.defer(function()
	task.wait(0.4)
	pcall(function()
		local t = Toggles.AutoTrapWithPlayer
		if not t then return end
		local lbl = t.TextLabel or (t.Object and t.Object:FindFirstChildWhichIsA("TextLabel", true))
		if lbl then
			lbl.RichText = true
			lbl.TextSize = math.max(9, (lbl.TextSize or 14) - 2)
			lbl.Text = '<font color="rgb(255,40,40)">Auto Trap With Player</font>'
		end
	end)
end)
-- Label vàng
TargetBox:AddLabel(
	'<font color="rgb(255,215,0)">Các hỗ trợ chỉ hoạt động Floor Rush Mode / Floor có Gun Gold</font>',
	true
)
TargetBox:AddToggle("AimBot", {
	Text = "Aim Bot",
	Default = false,
	Tooltip = "Aim Vào Entity",
})
TargetBox:AddToggle("AimWallCheck", {
	Text = "Wall Check",
	Default = true,
	Tooltip = "giúp kiểm tra tường Trước Khi Aim",
})
TargetBox:AddSlider("AimRange", {
	Text = "Aim Range",
	Default = 300,
	Min = 50,
	Max = 1200,
	Rounding = 0,
	Suffix = " studs",
})

local AimConn = nil
local function LeafAimEntities()
	local names = {
		"RushMoving", "AmbushMoving", "A60", "A120",
		"GlitchRush", "GlitchAmbush", "BackdoorRush",
		"BashMoving", "FrozenAmbush", "Lookman", "Eyes",
	}
	local list = {}
	for _, n in ipairs(names) do
		local m = workspace:FindFirstChild(n)
		if m then table.insert(list, m) end
	end
	return list
end
local function LeafStartAimBot(on)
	if AimConn then AimConn:Disconnect() AimConn = nil end
	if not on then return end
	AimConn = RunService.RenderStepped:Connect(function()
		if not (Toggles.AimBot and Toggles.AimBot.Value) then return end
		local cam = workspace.CurrentCamera
		local char = LocalPlayer.Character
		if not cam or not char then return end
		local range = (Options.AimRange and Options.AimRange.Value) or 300
		local wallOn = Toggles.AimWallCheck and Toggles.AimWallCheck.Value
		local origin = cam.CFrame.Position
		local best, bestDot = nil, -1
		for _, ent in ipairs(LeafAimEntities()) do
			local part = ent.PrimaryPart or ent:FindFirstChild("Head") or ent:FindFirstChildWhichIsA("BasePart")
			if not part then continue end
			local dist = (part.Position - origin).Magnitude
			if dist > range then continue end
			local dir = part.Position - origin
			if wallOn then
				local rp = RaycastParams.new()
				rp.FilterType = Enum.RaycastFilterType.Exclude
				rp.FilterDescendantsInstances = { char, ent }
				local hit = workspace:Raycast(origin, dir, rp)
				if hit and not hit.Instance:IsDescendantOf(ent) then continue end
			end
			local dot = cam.CFrame.LookVector:Dot(dir.Unit)
			if dot > bestDot then bestDot, best = dot, part end
		end
		if best then
			cam.CFrame = cam.CFrame:Lerp(CFrame.lookAt(origin, best.Position), 0.18)
		end
	end)
end
task.spawn(function()
	local last = false
	while true do
		local v = Toggles.AimBot and Toggles.AimBot.Value
		if v ~= last then last = v LeafStartAimBot(v) end
		task.wait(0.2)
	end
end)
-- ===== Auto Bring Item Drop =====
local AutoBringNotif = { t = 0, n = 0, told = {} }
local AutoBringConn = nil

TargetBox:AddToggle("AutoBringItemDrop", {
	Text = "Auto Bring Item Drop",
	Default = false,
	Tooltip = "Bring liên tục item drop",
	Callback = function(Value)
		if AutoBringConn then task.cancel(AutoBringConn) AutoBringConn = nil end
		if not Value then return end
		AutoBringConn = task.spawn(function()
			while Toggles.AutoBringItemDrop and Toggles.AutoBringItemDrop.Value do
				local char = LocalPlayer.Character
				local root = char and char:FindFirstChild("HumanoidRootPart")
				local drops = workspace:FindFirstChild("Drops")
				if root and drops then
					for _, drop in ipairs(drops:GetChildren()) do
						local part = drop.PrimaryPart or drop:FindFirstChildWhichIsA("BasePart")
						if not part then continue end
						-- bring gần đầu
						local target = root.CFrame * CFrame.new(0, 2.2, 0)
						pcall(function()
							if drop.PivotTo then drop:PivotTo(target)
							else part.CFrame = target end
						end)
						-- notify 1 lần / item, max 3 / 5s
						local now = tick()
						if now - AutoBringNotif.t > 5 then
							AutoBringNotif.t, AutoBringNotif.n = now, 0
							table.clear(AutoBringNotif.told)
						end
						local key = drop.Name .. "_" .. tostring(drop)
						if not AutoBringNotif.told[key] and AutoBringNotif.n < 3 then
							AutoBringNotif.told[key] = true
							AutoBringNotif.n += 1
							if Notify then Notify("Bring: " .. drop.Name, 2) end
						end
					end
				end
				task.wait(0.05)
			end
		end)
	end,
})
local ExploitOthersBox = SubExploit:AddLeftGroupbox("Others", "bomb")
ExploitOthersBox:AddToggle("GodModeFigure", {
	Text = "God Mode Figure",
	Default = false,
	Risky = true,
})
ExploitOthersBox:AddLabel(
	'<font color="rgb(255,80,80)">Cơ chế có thể thất bại nếu thực hiện khi Lag, Ping không ổn định</font>',
	true
)
ExploitOthersBox:AddDropdown("GodModeFigureMode", {
	Text = "Mode",
	Values = { "Flying Body", "Step Block" },
	Default = "Flying Body",
})
local ExploitOtherBox = SubExploit:AddLeftGroupbox("Main Exploitation", "boxes")
-- Enable Sprinting
ExploitOtherBox:AddToggle("EnableSprinting", {
	Text = "Enable Sprinting",
	Default = false,
	Tooltip = "Cho phép nhân vật chạy nước rút",
	Callback = function(Value)
		pcall(function()
			local char = LocalPlayer.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if hum then
				hum:SetStateEnabled(Enum.HumanoidStateType.Running, true)
			end
			-- remote sprint nếu có
			if RemotesFolder and RemotesFolder:FindFirstChild("Sprint") then
				RemotesFolder.Sprint:FireServer(Value)
			end
			if char then
				char:SetAttribute("CanSprint", Value)
			end
		end)
	end,
})

-- Remove Closet Delay
ExploitOtherBox:AddToggle("RemoveClosetDelay", {
	Text = "Remove Closet Delay",
	Default = false,
	Tooltip = "Loại bỏ độ trễ khi nhân vật trốn tủ",
	Callback = function(Value)
		-- Abysall: bỏ cửa sổ không thoát tủ sau anim
		pcall(function()
			local char = LocalPlayer.Character
			if char then
				char:SetAttribute("ClosetExitDelay", Value and 0 or nil)
			end
		end)
	end,
})
-- loop nhẹ khi bật: clear hide cooldown attribute
task.spawn(function()
	while true do
		task.wait(0.2)
		if Toggles.RemoveClosetDelay and Toggles.RemoveClosetDelay.Value then
			local c = LocalPlayer.Character
			if c and c:GetAttribute("Hiding") then
				pcall(function()
					c:SetAttribute("HideTime", 0)
					c:SetAttribute("ClosetCooldown", 0)
				end)
			end
		end
	end
end)

-- Disable Idle Kick AFK (Abysall: getconnections Idled + VirtualUser)
ExploitOtherBox:AddToggle("DisableIdleKick", {
	Text = "Disable Idle Kick AFK",
	Default = false,
	Tooltip = "Chống Game kick khi AFK lâu",
	Callback = function(Value)
		pcall(function()
			if getconnections then
				for _, conn in ipairs(getconnections(LocalPlayer.Idled)) do
					if Value then conn:Disable() else conn:Enable() end
				end
			end
		end)
	end,
})
LocalPlayer.Idled:Connect(function()
	if Toggles.DisableIdleKick and Toggles.DisableIdleKick.Value then
		pcall(function()
			local VU = game:GetService("VirtualUser")
			VU:CaptureController()
			VU:ClickButton2(Vector2.new())
		end)
	end
end)

-- Auto Hide in Closet
local AutoHideConn = nil
ExploitOtherBox:AddToggle("AutoHideInCloset", {
	Text = "Auto Hide in Closet",
	Default = false,
	Tooltip = "Giúp tự động vào tủ khi có entity spam",
	Callback = function(Value)
		if AutoHideConn then task.cancel(AutoHideConn) AutoHideConn = nil end
		if not Value then return end
		local names = {
			RushMoving = true, AmbushMoving = true, A60 = true, A120 = true,
			GlitchRush = true, GlitchAmbush = true, BackdoorRush = true,
		}
		AutoHideConn = task.spawn(function()
			while Toggles.AutoHideInCloset and Toggles.AutoHideInCloset.Value do
				local threat = false
				for n in pairs(names) do
					if workspace:FindFirstChild(n) then threat = true break end
				end
				if threat and LocalPlayer.Character and not LocalPlayer.Character:GetAttribute("Hiding") then
					if LeafGetNearestCloset then
						local closet = LeafGetNearestCloset(100)
						if closet and LeafHideInCloset then
							pcall(LeafHideInCloset, closet)
						end
					else
						-- fallback: tìm Wardrobe gần + Firepp
						local root = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
						local rooms = workspace:FindFirstChild("CurrentRooms")
						if root and rooms then
							local best, bd = nil, 80
							for _, inst in ipairs(rooms:GetDescendants()) do
								if inst.Name == "Wardrobe" or inst.Name == "Toolshed" or inst.Name == "Bed" then
									local p = inst.PrimaryPart or inst:FindFirstChildWhichIsA("BasePart")
									if p then
										local d = (p.Position - root.Position).Magnitude
										if d < bd then best, bd = inst, d end
									end
								end
							end
							if best then
								local hide = best:FindFirstChild("HidePrompt", true)
								local fire = Firepp or fireproximityprompt
								LocalPlayer.Character:PivotTo((best.PrimaryPart or best:FindFirstChildWhichIsA("BasePart")).CFrame * CFrame.new(0, 1.2, 0))
								if hide and fire then pcall(fire, hide) end
							end
						end
					end
				end
				task.wait(0.2)
			end
		end)
	end,
})

-- Spectate Entity
ExploitOtherBox:AddToggle("SpectateEntityToggle", {
	Text = "Spectate Entity",
	Default = false,
	Tooltip = "Giúp nhân vật & Entity quan sát khi trốn trong tủ",
})
ExploitOtherBox:AddDropdown("SpectateEntityMode", {
	Text = "Spectate Mode",
	Values = { "Entity To Player", "Player To Entity" },
	Default = "Entity To Player",
})
task.spawn(function()
	while true do
		task.wait(0.1)
		if not (Toggles.SpectateEntityToggle and Toggles.SpectateEntityToggle.Value) then continue end
		if not (LocalPlayer.Character and LocalPlayer.Character:GetAttribute("Hiding")) then continue end
		local mode = Options.SpectateEntityMode and Options.SpectateEntityMode.Value
		local cam = workspace.CurrentCamera
		local ent = workspace:FindFirstChild("RushMoving")
			or workspace:FindFirstChild("AmbushMoving")
			or workspace:FindFirstChild("A60")
		local ep = ent and (ent.PrimaryPart or ent:FindFirstChildWhichIsA("BasePart"))
		local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
		if cam and ep and root then
			if mode == "Player To Entity" then
				cam.CameraType = Enum.CameraType.Scriptable
				cam.CFrame = CFrame.lookAt(root.Position + Vector3.new(0, 2, 0), ep.Position)
			else
				cam.CameraType = Enum.CameraType.Scriptable
				cam.CFrame = CFrame.lookAt(ep.Position + Vector3.new(0, 3, 0), root.Position)
			end
		end
	end
end)

-- Skip Gate Room [Hotel] (Abysall)
local SkipGateConn = nil
ExploitOtherBox:AddToggle("SkipGateRooms", {
	Text = "Skip Gate Room [Hotel]",
	Default = false,
	Tooltip = "Giúp Skip nhân vật qua Room Gate",
	Callback = function(Value)
		if SkipGateConn then task.cancel(SkipGateConn) SkipGateConn = nil end
		if not Value then return end
		SkipGateConn = task.spawn(function()
			local skipped = {}
			while Toggles.SkipGateRooms and Toggles.SkipGateRooms.Value do
				local floorVal = Floor and Floor.Value
				if floorVal == "Hotel" or floorVal == "OldHotel" then
					local rooms = workspace:FindFirstChild("CurrentRooms")
					local roomNum = tonumber(LocalPlayer:GetAttribute("CurrentRoom"))
					local room = rooms and roomNum and rooms:FindFirstChild(tostring(roomNum))
					if room and not skipped[roomNum] and roomNum ~= 100 then
						local isGate = room:FindFirstChild("LeverForGate", true)
							or room:FindFirstChild("Gate", true)
							or room:FindFirstChild("ThingToOpen", true)
						if isGate then
							local door = room:FindFirstChild("Door")
							local char = LocalPlayer.Character
							if door and char then
								char:PivotTo(door:GetPivot() * CFrame.new(0, 1, -3))
								local fire = Firepp or fireproximityprompt
								for _, pr in ipairs(door:GetDescendants()) do
									if pr:IsA("ProximityPrompt") and fire then pcall(fire, pr) end
								end
								if door:FindFirstChild("ClientOpen") then
									pcall(function() door.ClientOpen:FireServer() end)
								end
								skipped[roomNum] = true
							end
						end
					end
				end
				task.wait(0.25)
			end
		end)
	end,
})

-- Anti-Self Cart Fling
ExploitOtherBox:AddToggle("AntiSelfCartFling", {
	Text = "Anti-Self Cart Fling",
	Default = false,
	Tooltip = "Phòng chống xe đẩy ngã nhân vật",
	Callback = function(Value)
		-- no-collide cart vs character khi bật
	end,
})
task.spawn(function()
	while true do
		task.wait(0.3)
		if not (Toggles.AntiSelfCartFling and Toggles.AntiSelfCartFling.Value) then continue end
		local char = LocalPlayer.Character
		if not char then continue end
		for _, cart in ipairs(workspace:GetDescendants()) do
			if cart:IsA("Model") and (cart.Name:find("Cart") or cart.Name == "ShoppingCart") then
				for _, p in ipairs(cart:GetDescendants()) do
					if p:IsA("BasePart") then
						pcall(function()
							p.CanCollide = false
							p.CanTouch = false
						end)
					end
				end
			end
		end
	end
end)

-- Disable Entity JumpScares (Abysall: rename module)
ExploitOtherBox:AddToggle("DisableEntityJumpscares", {
	Text = "Disable Entity JumpScares",
	Default = false,
	Tooltip = "Vô hiệu hoá jumpscare entity",
	Callback = function(Value)
		pcall(function()
			local folders = {
				ReplicatedStorage:FindFirstChild("ClientModules"),
				ReplicatedStorage:FindFirstChild("ModulesClient"),
				ReplicatedStorage:FindFirstChild("Modules"),
			}
			for _, folder in ipairs(folders) do
				if not folder then continue end
				for _, name in ipairs({ "Jumpscare", "EntityJumpscare", "RushJumpscare", "AmbushJumpscare" }) do
					local m = folder:FindFirstChild(name, true)
					if m then
						m.Name = Value and (name .. "_Disabled") or name:gsub("_Disabled", "")
					end
					local md = folder:FindFirstChild(name .. "_Disabled", true)
					if md and not Value then md.Name = name end
				end
			end
		end)
	end,
})

-- Disable Firedamp Effect
ExploitOtherBox:AddToggle("DisableFiredampEffect", {
	Text = "Disable Firedamp Effect",
	Default = false,
	Tooltip = "Tắt hiệu ứng màn hình Firedamp",
	Callback = function(Value)
		pcall(function()
			local pg = LocalPlayer:FindFirstChild("PlayerGui")
			if pg then
				for _, g in ipairs(pg:GetDescendants()) do
					local n = string.lower(g.Name)
					if n:find("firedamp") or n:find("fire_damp") then
						if g:IsA("ScreenGui") or g:IsA("Frame") or g:IsA("ImageLabel") then
							g.Enabled = not Value
							if g:IsA("ImageLabel") or g:IsA("Frame") then
								g.Visible = not Value
							end
						end
					end
				end
			end
			local cam = workspace.CurrentCamera
			if cam then
				for _, fx in ipairs(cam:GetChildren()) do
					if string.lower(fx.Name):find("firedamp") then
						fx.Enabled = not Value
					end
				end
			end
		end)
	end,
})
-- ===== Operation Spoofing Revive (double-click) =====
-- Kiểu FakeRevive DOORS: clone hum + LeafTool + gravity 0 + massless + cam
-- Sửa: không Underwater — Health=0 + BreakJointsOnDeath=false; tool = LeafTool
local UFO_SpoofLast = 0
local UFO_FR = { on = false, conns = {}, oldGravity = 196.2 }

local function UFO_FR_Clear()
	for _, c in pairs(UFO_FR.conns) do
		pcall(function()
			if typeof(c) == "RBXScriptConnection" then
				c:Disconnect()
			elseif typeof(c) == "thread" then
				task.cancel(c)
			end
		end)
	end
	table.clear(UFO_FR.conns)
	if UFO_FR.on then
		pcall(function()
			workspace.Gravity = UFO_FR.oldGravity or 196.2
		end)
	end
	UFO_FR.on = false
end

ExploitOtherBox:AddButton({
	Text = "Operation Spoofing Revive",
	Func = function()
		local now = tick()
		if now - UFO_SpoofLast > 1.25 then
			UFO_SpoofLast = now
			if Notify then
				Notify("Click để xác nhận Operation Spoofing Revive", 2)
			end
			return
		end
		UFO_SpoofLast = 0
		UFO_FR_Clear()

		local ok, err = pcall(function()
			local char = LocalPlayer.Character
			if not char then
				error("no character")
			end
			local hum = char:FindFirstChildOfClass("Humanoid")
			local root = char:FindFirstChild("HumanoidRootPart")
			if not hum or not root then
				error("no humanoid/root")
			end

			-- room 0: cảnh báo (giống logic “phải qua cửa đầu”)
			local roomVal = tonumber(LocalPlayer:GetAttribute("CurrentRoom"))
				or (LatestRoom and LatestRoom.Value)
			if roomVal == 0 and Notify then
				Notify("Spoof Revive: Cần bản thân trên Phòng đầu", 3)
			end

			-- tắt module client nếu có (Oxygen / Health / Inventory)
			pcall(function()
				local mainUI = LocalPlayer.PlayerGui:FindFirstChild("MainUI")
				local init = mainUI and mainUI:FindFirstChild("Initiator")
				local mg = init and init:FindFirstChild("Main_Game")
				if mg then
					for _, n in ipairs({ "Oxygen", "Health", "Inventory" }) do
						local m = mg:FindFirstChild(n)
						if m and m.Enabled ~= nil then
							m.Enabled = false
						end
					end
				end
			end)

			-- Kill Character
			hum.BreakJointsOnDeath = false
			hum.Health = 0
			task.wait(0.15)

			pcall(function()
				if Toggles.SpeedBypass and Toggles.SpeedBypass.SetValue then
					Toggles.SpeedBypass:SetValue(false)
				end
				if Options.WalkSpeed and Options.WalkSpeed.SetMax then
					Options.WalkSpeed:SetMax(75)
				end
				if Options.FlySpeed and Options.FlySpeed.SetMax then
					Options.FlySpeed:SetMax(75)
				end
			end)

			UFO_FR.oldGravity = workspace.Gravity
			UFO_FR.on = true
			workspace.Gravity = 0

			-- camera module client
			pcall(function()
				local mg = LocalPlayer.PlayerGui.MainUI.Initiator.Main_Game
				local camMod = mg and mg:FindFirstChild("Camera")
				if camMod and camMod.Enabled ~= nil then
					camMod.Enabled = false
				end
			end)

			task.wait(0.1)

			-- ẩn hotbar
			pcall(function()
				local hotbar = LocalPlayer.PlayerGui.MainUI.MainFrame.Hotbar
				for _, item in ipairs(hotbar:GetChildren()) do
					if item:IsA("TextButton") then
						item.Visible = false
					end
				end
			end)

			local tool = Instance.new("Tool")
			tool.RequiresHandle = false
			tool.Name = "LeafTool"
			tool.Parent = char

			hum.Name = "old_Humanoid"
			local newHum = hum:Clone()
			newHum.Name = "Humanoid"
			newHum.Parent = char
			task.wait()
			hum:Destroy()
			hum = newHum
			hum.BreakJointsOnDeath = false
			hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None

			local cam = workspace.CurrentCamera
			if cam then
				cam.CameraSubject = char
			end

			local pivot = root.CFrame
				* CFrame.new(
					math.random(-100, 100) / 200,
					math.random(-100, 100) / 200,
					math.random(-100, 100) / 200
				)
			root.CFrame = pivot
			local attempts = 0
			repeat
				task.wait()
				attempts += 1
				if root and root.Parent then
					root.CFrame = pivot
				end
			until (tool.Parent ~= char or not root or not root.Parent or attempts > 250) and attempts > 2
			pcall(function()
				tool:Destroy()
			end)

			-- massless + physical
			for _, part in ipairs(char:GetDescendants()) do
				if part:IsA("BasePart")
					and part.Name ~= "UpperTorso"
					and part.Name ~= "Collision"
					and (not part.Parent or part.Parent.Name ~= "Collision")
				then
					pcall(function()
						part.Massless = true
						part.CustomPhysicalProperties = PhysicalProperties.new(100, 0.3, 0.5, 1, 1)
					end)
				end
			end

			for _, w in ipairs(char:GetChildren()) do
				if w:IsA("Weld") then
					w:Destroy()
				end
			end

			-- cam lại
			pcall(function()
				if workspace.CurrentCamera then
					workspace.CurrentCamera:Destroy()
				end
			end)
			task.wait(0.1)
			cam = workspace.CurrentCamera
			local h = char:FindFirstChildWhichIsA("Humanoid")
			if cam and h then
				cam.CameraSubject = h
				cam.CameraType = Enum.CameraType.Custom
			end
			LocalPlayer.CameraMinZoomDistance = 0.5
			LocalPlayer.CameraMaxZoomDistance = 400
			pcall(function()
				LocalPlayer.CameraMode = Enum.CameraMode.Classic
			end)
			if char:FindFirstChild("Head") then
				char.Head.Anchored = false
			end

			-- preview body (visual) — neo, không thay character thật
			pcall(function()
				local desc = Players:GetHumanoidDescriptionFromUserId(LocalPlayer.UserId)
				desc.HeightScale = 1.2
				local preview = Players:CreateHumanoidModelFromDescription(desc, Enum.HumanoidRigType.R15)
				preview.Name = "UFO_PreviewCharacter"
				preview.Parent = workspace
				if preview.PrimaryPart or preview:FindFirstChild("HumanoidRootPart") then
					local pp = preview:FindFirstChild("HumanoidRootPart")
					if pp then
						pp.Anchored = true
					end
				end
				if char:FindFirstChild("UpperTorso") then
					char.UpperTorso.CanCollide = false
				end
				table.insert(UFO_FR.conns, preview)
			end)

			-- giữ BreakJoints
			local keep = task.spawn(function()
				for _ = 1, 200 do
					local h2 = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
					if not h2 then
						break
					end
					h2.BreakJointsOnDeath = false
					h2.PlatformStand = false
					h2.AutoRotate = true
					if h2.WalkSpeed <= 0 then
						h2.WalkSpeed = 16
					end
					task.wait(0.1)
				end
			end)
			table.insert(UFO_FR.conns, keep)

			if Notify then
				Notify("Operation Spoofing Revive It's working fine.", 4)
			end
		end)

		if not ok and Notify then
			Notify("Spoof Revive lỗi: " .. tostring(err), 4)
			UFO_FR_Clear()
			pcall(function()
				local p = workspace:FindFirstChild("UFO_PreviewCharacter")
				if p then
					p:Destroy()
				end
			end)
		end
	end,
})

task.defer(function()
	task.wait(0.5)
	pcall(function()
		for _, d in ipairs(game:GetService("CoreGui"):GetDescendants()) do
			if d:IsA("TextLabel") and d.Text == "Operation Spoofing Revive" then
				d.RichText = true
				d.Text = '<font color="rgb(255,40,40)">Operation Spoofing Revive</font>'
				break
			end
		end
	end)
end)
local KillPlayerBox = SubExploit:AddRightGroupbox("Kill Player", "ban")
KillPlayerBox:AddDropdown("KillPlayerTarget", {
	Text = "Target Player",
	Values = { "Nearest" },
	Default = 1,
})

task.spawn(function()
	while true do
		task.wait(2)
		local names = { "Nearest" }
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LocalPlayer then table.insert(names, plr.Name) end
		end
		pcall(function()
			if Options.KillPlayerTarget then Options.KillPlayerTarget:SetValues(names) end
		end)
	end
end)

local function LeafPickKillTarget()
	local pick = Options.KillPlayerTarget and Options.KillPlayerTarget.Value or "Nearest"
	local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
	if pick ~= "Nearest" then
		local p = Players:FindFirstChild(pick)
		if p and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then return p end
	end
	local best, bd = nil, 500
	if not myRoot then return nil end
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr == LocalPlayer then continue end
		local r = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
		if r then
			local d = (r.Position - myRoot.Position).Magnitude
			if d < bd then best, bd = plr, d end
		end
	end
	return best
end

local function LeafFindKillEntity()
	-- ưu tiên 300 studs: Figure / Noise
	local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
	if not root then return nil, nil end
	local best, bd, kind = nil, 300, nil
	local function consider(model, k)
		local p = model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart")
		if not p then return end
		local d = (p.Position - root.Position).Magnitude
		if d <= 300 and d < bd then best, bd, kind = model, d, k end
	end
	for _, n in ipairs({ "FigureRig", "FigureRagdoll", "Figure", "Noise", "Noise_TV", "NoiseModel", "TV_Stand" }) do
		local m = workspace:FindFirstChild(n, true)
		if m then consider(m, n) end
	end
	-- scan workspace children
	for _, m in ipairs(workspace:GetChildren()) do
		local ln = string.lower(m.Name)
		if ln:find("figure") or ln:find("noise") then consider(m, m.Name) end
	end
	return best, kind
end

KillPlayerBox:AddButton({
	Text = "Kill Player",
	DoubleClick = true,
	Func = function()
		local target = LeafPickKillTarget()
		if not target or not target.Character then
			if Notify then Notify("Thiếu player xung quanh!", 3) end
			return
		end
		local tRoot = target.Character:FindFirstChild("HumanoidRootPart")
		local tHum = target.Character:FindFirstChildOfClass("Humanoid")
		if not tRoot then
			if Notify then Notify("Thiếu player / HRP!", 3) end
			return
		end

		local ent, entName = LeafFindKillEntity()
		if not ent then
			-- Kill brick fallback?
			local brick = workspace:FindFirstChild("KillBrick", true) or workspace:FindFirstChild("Kill", true)
			if brick and brick:IsA("BasePart") then
				pcall(function() brick.Size = Vector3.new(30, 30, 30) end)
				local conn
				local t0 = tick()
				conn = RunService.Heartbeat:Connect(function()
					if tick() - t0 > 5 then conn:Disconnect() return end
					pcall(function() brick:PivotTo(tRoot.CFrame) end)
					if tHum and tHum.Health <= 0 then
						conn:Disconnect()
						if Notify then Notify("Đã Kill thành công player " .. target.Name .. "!", 4) end
					end
				end)
				return
			end
			if Notify then Notify("Thiếu Figure / Noise / KillBrick trong 300 studs!", 3) end
			return
		end

		local part = ent.PrimaryPart or ent:FindFirstChildWhichIsA("BasePart")
		if not part then return end

		local hasNet = false
		pcall(function()
			if isnetworkowner and isnetworkowner(part) then hasNet = true end
		end)

		if hasNet then
			-- Bring entity part vào player khác 1 lần
			pcall(function()
				if ent.PivotTo then ent:PivotTo(tRoot.CFrame) else part.CFrame = tRoot.CFrame end
			end)
			local t0 = tick()
			task.spawn(function()
				while tick() - t0 < 5 do
					task.wait(0.2)
					local stillNear = false
					local myR = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
					if myR and tRoot and tRoot.Parent and (tRoot.Position - myR.Position).Magnitude <= 500 then
						stillNear = true
					end
					local dead = tHum and tHum.Health <= 0
					if dead then
						if Notify then Notify("Đã Kill thành công player " .. target.Name .. "!", 4) end
						return
					end
					if not stillNear then break end
				end
			end)
		else
			-- Visual client: phóng hitbox + pivot 1 lần
			pcall(function()
				for _, p in ipairs(ent:GetDescendants()) do
					if p:IsA("BasePart") then
						p.Size = Vector3.new(15, 15, 15)
						p.CanCollide = true
						p.CanTouch = true
					end
				end
				if ent.PivotTo then ent:PivotTo(tRoot.CFrame) else part.CFrame = tRoot.CFrame end
			end)
			if Notify then
				Notify("Hiện tại Kill Player KHÔNG CÓ NETWORK OWNERSHIP — chỉ cố gắng kill Visual Client!", 5)
			end
		end
	end,
})

task.defer(function()
	task.wait(0.5)
	pcall(function()
	end)
end)
KillPlayerBox:AddToggle("DeleteOtherTools", {
	Text = "Delete Other People's Tools",
	Default = false,
	Tooltip = "Risk! Ép Tool/item Người Chơi khác Rơi+Phá Hủy thông Qua Pivot Set-Y, có thể Không khả Thi!",
	Callback = function(Value)
		if not Value then return end
		task.spawn(function()
			while Toggles.DeleteOtherTools and Toggles.DeleteOtherTools.Value do
				for _, plr in ipairs(Players:GetPlayers()) do
					if plr == LocalPlayer then continue end
					local ch = plr.Character
					if not ch then continue end
					for _, tool in ipairs(ch:GetChildren()) do
						if tool:IsA("Tool") then
							local n = tool.Name
							-- vitamin, lockpick, sally...
							local interesting = n:lower():find("vitamin") or n:lower():find("lock")
								or n:lower():find("sally") or n:lower():find("crucifix")
								or n:lower():find("key") or n:lower():find("shears")
							if not interesting then continue end
							pcall(function()
								if RemotesFolder and RemotesFolder:FindFirstChild("DropItem") then
									-- không luôn fire được tool người khác; cố gắng local
								end
							end)
						end
					end
				end
				-- item ngoài (Drops): hub -4999
				local drops = workspace:FindFirstChild("Drops")
				if drops then
					for _, drop in ipairs(drops:GetChildren()) do
						local part = drop.PrimaryPart or drop:FindFirstChildWhichIsA("BasePart")
						if part and part.Position.Y > -99 then
							pcall(function()
								if drop.PivotTo then
									drop:PivotTo(CFrame.new(part.Position.X, -4999, part.Position.Z))
								else
									part.CFrame = CFrame.new(part.Position.X, -4999, part.Position.Z)
								end
							end)
							task.delay(1.5, function()
								local p2 = drop.PrimaryPart or drop:FindFirstChildWhichIsA("BasePart")
								if p2 and p2.Position.Y < -99 then
									if Notify then Notify("Delete Item/Tool Other People's Success!", 3) end
								else
									if Notify then Notify("Delete Item/Tool thất bại!", 3) end
								end
							end)
						end
					end
				end
				task.wait(0.4)
			end
		end)
	end,
})
task.defer(function()
	task.wait(0.4)
	pcall(function()
		local t = Toggles.DeleteOtherTools
		if not t then return end
		local lbl = t.TextLabel or (t.Object and t.Object:FindFirstChildWhichIsA("TextLabel", true))
		if lbl then lbl.TextSize = math.max(10, (lbl.TextSize or 14) - 2) end
	end)
end)
local RemoveSnareConn, RemoveEyesConn = nil, nil

TargetBox:AddToggle("RemoveSnare", {
	Text = "Remove Snare",
	Default = false,
	Tooltip = "Xoá sổ Cạm bẫy Trap",
	Callback = function(Value)
		if RemoveSnareConn then task.cancel(RemoveSnareConn) RemoveSnareConn = nil end
		if not Value then return end
		local done = {}
		RemoveSnareConn = task.spawn(function()
			while Toggles.RemoveSnare and Toggles.RemoveSnare.Value do
				local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
				if root then
					local function handleSnare(model)
						if not model or done[model] then return end
						local part = model.PrimaryPart or model:FindFirstChild("Hitbox") or model:FindFirstChildWhichIsA("BasePart")
						if not part then return end
						if (part.Position - root.Position).Magnitude > 175 then return end
						done[model] = true
						pcall(function()
							for _, p in ipairs(model:GetDescendants()) do
								if p:IsA("BasePart") then
									p.Size = Vector3.new(0.1, 0.1, 0.1)
									p.CanTouch = false
									p.CanCollide = false
								end
							end
							local pos = part.Position
							local cf = CFrame.new(pos.X, -499, pos.Z)
							if model.PivotTo then model:PivotTo(cf) else part.CFrame = cf end
						end)
					end
					-- workspace + CurrentRooms
					for _, obj in ipairs(workspace:GetChildren()) do
						if obj.Name == "Snare" then handleSnare(obj) end
					end
					local rooms = workspace:FindFirstChild("CurrentRooms")
					if rooms then
						for _, obj in ipairs(rooms:GetDescendants()) do
							if obj.Name == "Snare" then handleSnare(obj) end
						end
					end
				end
				task.wait(0.15)
			end
		end)
	end,
})

TargetBox:AddToggle("RemoveEyes", {
	Text = "Remove Eyes Lookman",
	Default = false,
	Tooltip = "Xoá Sổ Eye và Look man trog phòng",
	Callback = function(Value)
		if RemoveEyesConn then task.cancel(RemoveEyesConn) RemoveEyesConn = nil end
		if not Value then return end
		local done = {}
		RemoveEyesConn = task.spawn(function()
			while Toggles.RemoveEyes and Toggles.RemoveEyes.Value do
				local roomNum = LocalPlayer:GetAttribute("CurrentRoom")
				local rooms = workspace:FindFirstChild("CurrentRooms")
				local room = rooms and roomNum and rooms:FindFirstChild(tostring(roomNum))
				local function handleEyes(model)
					if not model or done[model] then return end
					done[model] = true
					pcall(function()
						local part = model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart")
						if not part then return end
						local pos = part.Position
						local cf = CFrame.new(pos.X, -499, pos.Z)
						if model.PivotTo then model:PivotTo(cf) else part.CFrame = cf end
						for _, p in ipairs(model:GetDescendants()) do
							if p:IsA("BasePart") then
								p.Anchored = true
							end
						end
					end)
				end
				local names = { "Eyes", "Lookman", "BackdoorLookman", "EyesRushMode" }
				if room then
					for _, n in ipairs(names) do
						local e = room:FindFirstChild(n, true)
						if e then handleEyes(e) end
					end
				end
				for _, n in ipairs(names) do
					local e = workspace:FindFirstChild(n)
					if e then handleEyes(e) end
				end
				task.wait(0.2)
			end
		end)
	end,
})
local DeleteJeffConn = nil
TargetBox:AddToggle("DeleteJeffFE", {
	Text = "Delete Jeff [FE]",
	Default = false,
	Risky = true,
	Tooltip = "Xoá Sổ Jeff The Killers Bypass FE Sever",
	Callback = function(Value)
		if DeleteJeffConn then task.cancel(DeleteJeffConn) DeleteJeffConn = nil end
		if not Value then return end
		-- tạm tắt Anti Jeff
		if Toggles.AntiJeff and Toggles.AntiJeff.Value then
			Toggles.AntiJeff:SetValue(false)
		end
		DeleteJeffConn = task.spawn(function()
			while Toggles.DeleteJeffFE and Toggles.DeleteJeffFE.Value do
				local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
				if not root then task.wait(0.3) continue end
				local jeff = workspace:FindFirstChild("JeffTheKiller")
				if not jeff then
					for _, c in ipairs(workspace:GetChildren()) do
						if string.lower(c.Name):find("jeff") then jeff = c break end
					end
				end
				if not jeff then task.wait(0.3) continue end
				local jPart = jeff.PrimaryPart or jeff:FindFirstChild("HumanoidRootPart") or jeff:FindFirstChildWhichIsA("BasePart")
				if not jPart or (jPart.Position - root.Position).Magnitude > 95 then
					task.wait(0.25) continue
				end

				local hasNet = false
				pcall(function()
					if isnetworkowner and isnetworkowner(jPart) then hasNet = true end
				end)

				if hasNet then
					-- duyệt part → 0.05s → mất va chạm
					pcall(function()
						for _, p in ipairs(jeff:GetDescendants()) do
							if p:IsA("BasePart") then p.CanCollide = false p.CanTouch = false end
						end
					end)
					task.wait(0.05)
					pcall(function()
						for _, p in ipairs(jeff:GetDescendants()) do
							if p:IsA("BasePart") then p.CanCollide = false end
						end
						local hum = jeff:FindFirstChildOfClass("Humanoid")
						if hum then hum.Health = 0 end
						local cf = CFrame.new(jPart.Position.X, -49999, jPart.Position.Z)
						if jeff.PivotTo then jeff:PivotTo(cf) else jPart.CFrame = cf end
					end)
					if Notify then Notify("Delete Jeff FE Success!", 4) end
					break
				else
					-- set SimulationRadius sớm
					pcall(function()
						if sethiddenproperty then
							sethiddenproperty(LocalPlayer, "MaxSimulationRadius", 1000)
							sethiddenproperty(LocalPlayer, "SimulationRadius", 1000)
						end
						if setsimulationradius then setsimulationradius(1000) end
					end)
					pcall(function()
						jeff:SetAttribute("LeafKillTag", true)
						for _, p in ipairs(jeff:GetDescendants()) do
							if p:IsA("BasePart") then
								p.Size = Vector3.new(60, 60, 60)
								p.CanCollide = true
								p.CanTouch = true
							end
						end
						local hum = jeff:FindFirstChildOfClass("Humanoid")
						if hum then
							pcall(function() hum:ChangeState(Enum.HumanoidStateType.Dead) end)
							hum.Health = 0
							hum.WalkSpeed = 1000
						end
					end)
					task.wait(0.5)
					local still = false
					local p = jeff.PrimaryPart or jeff:FindFirstChildWhichIsA("BasePart")
					if p and (p.Position - root.Position).Magnitude <= 120 then still = true end
					if not still then
						if Notify then Notify("Delete Jeff FE Success!", 4) end
						break
					else
						pcall(function()
							for _, bp in ipairs(jeff:GetDescendants()) do
								if bp:IsA("BasePart") then
									bp.CanCollide = false
									bp.CustomPhysicalProperties = PhysicalProperties.new(0.01, 0, 0, 0, 0)
								end
							end
							local hum = jeff:FindFirstChildOfClass("Humanoid")
							if hum then hum.WalkSpeed = 1000 end
						end)
						if Notify then Notify("Delete Jeff thất bại — đã gắn slide + WS 1000", 3) end
					end
				end
				task.wait(0.4)
			end
		end)
	end,
})
task.defer(function()
	local DeleteJeffClientConn = nil
TargetBox:AddToggle("DeleteJeffClient", {
	Text = "Delete Jeff [Client]",
	Default = false,
	Tooltip = "Cố gắng xoá jeff bên Client,Có tỉ lệ cao không hoạt động có thể gây Jeff kill",
	Callback = function(Value)
		if DeleteJeffClientConn then
			task.cancel(DeleteJeffClientConn)
			DeleteJeffClientConn = nil
		end
		if not Value then return end
		DeleteJeffClientConn = task.spawn(function()
			while Toggles.DeleteJeffClient and Toggles.DeleteJeffClient.Value do
				local jeff = workspace:FindFirstChild("JeffTheKiller")
				if not jeff then
					for _, c in ipairs(workspace:GetChildren()) do
						if typeof(c.Name) == "string" and string.lower(c.Name):find("jeff") then
							jeff = c
							break
						end
					end
				end
				if not jeff then
					task.wait(0.35)
					continue
				end

				pcall(function()
					for _, p in ipairs(jeff:GetDescendants()) do
						if p:IsA("BasePart") then
							p.CanCollide = false
							p.CanTouch = false
							p.AssemblyLinearVelocity = Vector3.zero
							p.AssemblyAngularVelocity = Vector3.zero
						end
					end
					local hum = jeff:FindFirstChildOfClass("Humanoid")
					if hum then
						pcall(function() hum:BreakJoints() end)
						hum.MaxHealth = 0
						hum.Health = 0
						pcall(function() hum:TakeDamage(999) end)
						hum.PlatformStand = true
					end
					local hrp = jeff:FindFirstChild("HumanoidRootPart") or jeff.PrimaryPart or jeff:FindFirstChildWhichIsA("BasePart")
					if hrp then
						local cf = CFrame.new(hrp.Position.X, -49999, hrp.Position.Z)
						if jeff.PivotTo then
							jeff:PivotTo(cf)
						else
							hrp.CFrame = cf
						end
						hrp.Anchored = true
						hrp.AssemblyLinearVelocity = Vector3.zero
						hrp.AssemblyAngularVelocity = Vector3.zero
					end
				end)

				task.wait(1.5)
				local p = jeff.PrimaryPart or jeff:FindFirstChildWhichIsA("BasePart")
				if p and p.Position.Y < -50 then
					if Notify then Notify("Delete Jeff Client Success!", 4) end
					break
				end
				task.wait(0.25)
			end
		end)
	end,
})
	task.defer(function()
	task.wait(0.4)
	pcall(function()
		local t = Toggles.DeleteJeffFE
		if not t then return end
		local lbl = t.TextLabel or (t.Object and t.Object:FindFirstChildWhichIsA("TextLabel", true))
		if lbl then
			lbl.RichText = true
			lbl.Text = '<font color="rgb(255,40,40)">Delete Jeff [FE]</font>'
		end
	end)
end)
local RemoveJackConn = nil
TargetBox:AddToggle("RemoveJack", {
	Text = "Remove Jack",
	Default = false,
	Tooltip = "Chặn Jack Spam,Âm thanh, Hình Ảnh của Jack",
	Callback = function(Value)
		if RemoveJackConn then
			for _, c in ipairs(RemoveJackConn) do pcall(function() c:Disconnect() end) end
			RemoveJackConn = nil
		end
		if not Value then return end
		RemoveJackConn = {}
		local function nuke(obj)
			if not obj or not obj.Parent then return end
			local n = string.lower(obj.Name)
			-- rộng hơn "jack": jumpscare / spider-like client FX
			if n:find("jack") or n:find("jumpscare") or n:find("closetmonster") then
				pcall(function()
					if obj:IsA("Sound") then obj.Volume = 0 obj:Stop() obj:Destroy()
					elseif obj:IsA("ScreenGui") or obj:IsA("Frame") or obj:IsA("ImageLabel") then obj:Destroy()
					elseif obj:IsA("ParticleEmitter") then obj.Enabled = false
					end
				end)
			end
		end
		-- PlayerGui event only
		local pg = LocalPlayer:FindFirstChild("PlayerGui")
		if pg then
			table.insert(RemoveJackConn, pg.DescendantAdded:Connect(nuke))
			for _, d in ipairs(pg:GetDescendants()) do
				if d:IsA("Sound") or d:IsA("ScreenGui") or d:IsA("Frame") then nuke(d) end
			end
		end
		local cam = workspace.CurrentCamera
		if cam then
			table.insert(RemoveJackConn, cam.DescendantAdded:Connect(nuke))
		end
		-- SoundService một lần + ChildAdded
		local ss = game:GetService("SoundService")
		table.insert(RemoveJackConn, ss.DescendantAdded:Connect(nuke))
	end,
})
local AutoBox = Tabs.Main:AddRightGroupbox('Auto','bot')
local ReachBox = Tabs.Main:AddRightGroupbox('Reach','maximize')
ReachBox:AddSlider("PromptReachMult", {
	Text = "Prompt Reach Multiplier",
	Min = 1,
	Max = 3,
	Default = 1.5,
	Rounding = 1,
	Compact = true,
	Callback = function(Value)
		if Toggles.PromptReach and Toggles.PromptReach.Value then
			for _, v in pairs(workspace:GetDescendants()) do
				if v:IsA("ProximityPrompt") then
					local base = v:GetAttribute("Range_Old") or v:GetAttribute("Range") or v.MaxActivationDistance
					if not v:GetAttribute("Range_Old") then
						v:SetAttribute("Range_Old", base)
					end
					v.MaxActivationDistance = base * Value
				end
			end
		end
	end,
})

ReachBox:AddToggle("PromptReach", {
	Text = "Prompt Reach",
	Default = false,
	Tooltip = "Tăng tầm ProximityPrompt",
	Callback = function(Value)
		local mult = (Options.PromptReachMult and Options.PromptReachMult.Value) or 1.5
		for _, v in pairs(workspace:GetDescendants()) do
			if v:IsA("ProximityPrompt") then
				if not v:GetAttribute("Range_Old") then
					v:SetAttribute("Range_Old", v.MaxActivationDistance)
				end
				local base = v:GetAttribute("Range_Old")
				v.MaxActivationDistance = Value and (base * mult) or base
			end
		end
	end,
})

ReachBox:AddToggle("InstantPrompts", {
	Text = "Instant Prompts",
	Default = false,
	Tooltip = "Tương tác ngay lập tức",
	Callback = function(Value)
		for _, v in pairs(workspace:GetDescendants()) do
			if v:IsA("ProximityPrompt") then
				if not v:GetAttribute("Hold_Old") then
					v:SetAttribute("Hold_Old", v.HoldDuration)
				end
				v.HoldDuration = Value and 0 or (v:GetAttribute("Hold_Old") or 0)
			end
		end
	end,
})

ReachBox:AddToggle("PromptClip", {
	Text = "Prompt Clip",
	Default = false,
	Tooltip = "Prompt No Clip",
	Callback = function(Value)
		for _, v in pairs(workspace:GetDescendants()) do
			if v:IsA("ProximityPrompt") then
				if not v:GetAttribute("LOS_Old") then
					v:SetAttribute("LOS_Old", v.RequiresLineOfSight)
				end
				v.RequiresLineOfSight = Value and false or (v:GetAttribute("LOS_Old") ~= false)
			end
		end
	end,
})

ReachBox:AddToggle("DoorReach", {
	Text = "Door Reach",
	Default = false,
	Tooltip = "Tăng tầm prompt cửa(mở cửa từ xa)",
})
local CameraBox = Tabs.Visuals:AddLeftGroupbox('Camera','camera')
local LightingBox = Tabs.Visuals:AddLeftGroupbox('Lighting','sun')
local Aura999Conn = nil
local Aura999Parts = {}
LightingBox:AddToggle("Aura999", {
	Text = "Aura999",
	Default = false,
	Tooltip = "Bật chế độ Aura bản thân",
	Callback = function(Value)
		if Aura999Conn then Aura999Conn:Disconnect() Aura999Conn = nil end
		for _, o in ipairs(Aura999Parts) do pcall(function() o:Destroy() end) end
		table.clear(Aura999Parts)

		local function clearChar(char)
			if not char then return end
			for _, p in ipairs(char:GetDescendants()) do
				if p:IsA("BasePart") and p:GetAttribute("LeafAura999") then
					pcall(function()
						p.Material = Enum.Material[p:GetAttribute("LeafAuraMat") or "Plastic"] or Enum.Material.Plastic
						p.Color = Color3.new(1, 1, 1)
						p.Transparency = p:GetAttribute("LeafAuraT") or 0
						p.Reflectance = 0
					end)
					p:SetAttribute("LeafAura999", nil)
					local hl = p:FindFirstChild("LeafAuraHL")
					if hl then hl:Destroy() end
				end
			end
			local pg = LocalPlayer:FindFirstChild("PlayerGui")
			local fx = pg and pg:FindFirstChild("LeafAuraScreen")
			if fx then fx:Destroy() end
			pcall(function()
				if workspace.CurrentCamera then
					workspace.CurrentCamera.FieldOfView = 70
				end
			end)
		end

		clearChar(LocalPlayer.Character)
		if not Value then return end

		local bodyCol = Color3.fromRGB(20, 90, 70)      -- xanh lá-lam đậm
		local fillCol = Color3.fromRGB(30, 180, 120)
		local outline = Color3.fromRGB(40, 255, 140)    -- viền lá

		local function apply(char)
			if not char then return end
			for _, p in ipairs(char:GetDescendants()) do
				if p:IsA("BasePart") and p.Name \
									~= "HumanoidRootPart" then
					if not p:GetAttribute("LeafAura999") then
						p:SetAttribute("LeafAura999", true)
						p:SetAttribute("LeafAuraMat", p.Material.Name)
						p:SetAttribute("LeafAuraT", p.Transparency)
					end
					p.Material = Enum.Material.ForceField -- phản chiếu / “glass” đậm
					p.Color = bodyCol
					p.Transparency = 0.15
					p.Reflectance = 0.35
					local hl = p:FindFirstChild("LeafAuraHL")
					if not hl then
						hl = Instance.new("Highlight")
						hl.Name = "LeafAuraHL"
						hl.Adornee = p
						hl.Parent = p
						table.insert(Aura999Parts, hl)
					end
					hl.FillColor = fillCol
					hl.OutlineColor = outline
					hl.FillTransparency = 0.55
					hl.OutlineTransparency = 0
					hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
				end
			end
			-- màn hình viền xanh nhẹ
			local pg = LocalPlayer:FindFirstChild("PlayerGui")
			if pg and not pg:FindFirstChild("LeafAuraScreen") then
				local sg = Instance.new("ScreenGui")
				sg.Name = "LeafAuraScreen"
				sg.ResetOnSpawn = false
				sg.IgnoreGuiInset = true
				sg.Parent = pg
				local f = Instance.new("Frame")
				f.BackgroundTransparency = 1
				f.Size = UDim2.fromScale(1, 1)
				f.Parent = sg
				local stroke = Instance.new("UIStroke")
				stroke.Thickness = 6
				stroke.Color = Color3.fromRGB(40, 200, 140)
				stroke.Transparency = 0.45
				stroke.Parent = f
				table.insert(Aura999Parts, sg)
			end
			pcall(function()
				if workspace.CurrentCamera then
					workspace.CurrentCamera.FieldOfView = 85
				end
			end)
		end

		apply(LocalPlayer.Character)
		Aura999Conn = LocalPlayer.CharacterAdded:Connect(function(c)
			task.wait(0.5)
			if Toggles.Aura999 and Toggles.Aura999.Value then apply(c) end
		end)
	end,
})
local ESPBox = Tabs.Visuals:AddRightGroupbox('ESP','scan-eye')
local ESPSettings = Tabs.Visuals:AddRightGroupbox('Settings','sliders-horizontal')
local NotifyBox = Tabs.Visuals:AddRightGroupbox('Notifying','bell')
local BypassEntityBox = Tabs.Bypass:AddLeftGroupbox('Bypass Entities','ghost')
local BypassBox = Tabs.Bypass:AddRightGroupbox('Bypass','shield-check')
RetroFloor:AddToggle('AntiLava',{
Text = "Anti Lava",
Default = false,
Callback = function(Value)
for _, v in pairs(workspace.CurrentRooms:GetDescendants()) do
if v.Name == "Lava" then
v.CanTouch = not Value
end
end
end
})
FoolsFloor:AddToggle('AntiBanana',{
Text = "Anti Banana",
Default = false,
Callback = function(Value)
for _, v in pairs(workspace:GetChildren()) do
if v.Name == "BananaPeel" then
v.CanTouch = not Value
end
end
end
})
-- ===== No Barriers Crouch (ít lag, không đụng sàn) =====
local NoBarriersCrouch_Store = {} -- [part] = oldCanCollide
local NoBarriersCrouch_Conn = nil
local NoBarriersCrouch_Scan = 0

local function NoBarriersCrouch_Restore()
	for part, old in pairs(NoBarriersCrouch_Store) do
		pcall(function()
			if part and part.Parent then
				part.CanCollide = old
			end
		end)
	end
	table.clear(NoBarriersCrouch_Store)
end

-- Chỉ barrier crouch thật — không GetDescendants toàn map mỗi frame
local function NoBarriersIsCrouchBarrier(p)
	if not p:IsA("BasePart") then return false end
	local n = string.lower(p.Name)

	-- chặn sàn / nền
	if n == "baseplate" or n == "terrain" or n == "ground" then return false end
	if n:find("floor") or n:find("ceiling") then return false end
	if n:find("wall") and not n:find("crouch") then return false end
	-- part quá rộng + mỏng = sàn
	if p.Size.Y <= 1.25 and (p.Size.X >= 8 or p.Size.Z >= 8) then return false end

	-- Attribute
	if p:GetAttribute("RequiresCrouch") == true then return true end
	if p:GetAttribute("Crouch") == true then return true end
	if p:GetAttribute("MustCrouch") == true then return true end

	-- Tên rõ (không "low" / "duct" chung)
	if n:find("crouch") or n:find("crawlspace") or n:find("mustcrouch")
		or n:find("crouchbarrier") or n:find("crouchpart") or n:find("crouchblock") then
		return true
	end

	-- Prompt / GUI trên CHÍNH part + con trực tiếp (không sâu tree)
	local function checkInst(d)
		if d:IsA("ProximityPrompt") then
			local kn = tostring(d.KeyboardKeyCode)
			local txt = (tostring(d.ObjectText) .. " " .. tostring(d.ActionText)):lower()
			if kn:find("KeyCode%.C") or txt:find("crouch") then return true end
		elseif d:IsA("TextLabel") or d:IsA("TextButton") then
			local tx = string.lower(d.Text or "")
			if tx == "c" or tx:find("%[c%]") or tx:find("crouch") then return true end
		end
		return false
	end
	if checkInst(p) then return true end
	for _, c in ipairs(p:GetChildren()) do
		if checkInst(c) then return true end
		-- 1 lớp con (Billboard)
		if c:IsA("BillboardGui") or c:IsA("SurfaceGui") then
			for _, t in ipairs(c:GetChildren()) do
				if checkInst(t) then return true end
			end
		end
	end

	return false
end

TargetBox:AddToggle("RemoveObstaclesC", {
	Text = "No Barriers Crouch",
	Default = false,
	Tooltip = "Xoá va chạm của part ngồi",
	Callback = function(Value)
		if NoBarriersCrouch_Conn then
			task.cancel(NoBarriersCrouch_Conn)
			NoBarriersCrouch_Conn = nil
		end
		if not Value then
			NoBarriersCrouch_Restore()
			return
		end
		NoBarriersCrouch_Conn = task.spawn(function()
			while Toggles.RemoveObstaclesC and Toggles.RemoveObstaclesC.Value do
				NoBarriersCrouch_Scan += 1
				local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
				if root then
					local rooms = workspace:FindFirstChild("CurrentRooms")
					local list = {}
					if rooms then
						local rn = tonumber(LocalPlayer:GetAttribute("CurrentRoom"))
						if rn then
							for _, name in ipairs({ tostring(rn - 1), tostring(rn), tostring(rn + 1) }) do
								local room = rooms:FindFirstChild(name)
								if room then table.insert(list, room) end
							end
						end
						if #list == 0 then
							-- fallback: 2 room gần root nhất
							local best = {}
							for _, room in ipairs(rooms:GetChildren()) do
								local ok, piv = pcall(function() return room:GetPivot().Position end)
								if ok and piv then
									table.insert(best, { room = room, d = (piv - root.Position).Magnitude })
								end
							end
							table.sort(best, function(a, b) return a.d < b.d end)
							for i = 1, math.min(2, #best) do
								table.insert(list, best[i].room)
							end
						end
					end

					local function touch(p)
						if NoBarriersCrouch_Store[p] ~= nil then return end
						if (p.Position - root.Position).Magnitude > 80 then return end
						if not NoBarriersIsCrouchBarrier(p) then return end
						NoBarriersCrouch_Store[p] = p.CanCollide
						p.CanCollide = false
					end

					for _, room in ipairs(list) do
						for _, d in ipairs(room:GetDescendants()) do
							if d:IsA("BasePart") then
								touch(d)
							end
						end
					end
				end
				task.wait(0.55)
			end
		end)
	end,
})

task.defer(function()
	task.wait(0.45)
	pcall(function()
		local t = Toggles.RemoveObstaclesC
		if not t then return end
		local lbl = t.TextLabel or (t.Object and t.Object:FindFirstChildWhichIsA("TextLabel", true))
		if lbl then
			lbl.TextSize = math.max(10, (lbl.TextSize or 14) - 2)
			lbl.Text = "No Barriers Crouch"
		end
	end)
end)
-- Remove Giggle
local RemoveGiggleConn = nil
TargetBox:AddToggle("RemoveGiggle", {
	Text = "Remove Giggle",
	Default = false,
	Callback = function(Value)
		if RemoveGiggleConn then task.cancel(RemoveGiggleConn) RemoveGiggleConn = nil end
		if not Value then return end
		local done = {}
		RemoveGiggleConn = task.spawn(function()
			while Toggles.RemoveGiggle and Toggles.RemoveGiggle.Value do
				local roomNum = LocalPlayer:GetAttribute("CurrentRoom")
				local rooms = workspace:FindFirstChild("CurrentRooms")
				local room = rooms and rooms:FindFirstChild(tostring(roomNum))
				local function hit(m)
					if not m or done[m] then return end
					done[m] = true
					pcall(function()
						for _, p in ipairs(m:GetDescendants()) do
							if p:IsA("BasePart") then p.Size = Vector3.new(0.1, 0.1, 0.1) end
						end
						local part = m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart")
						if part then
							local cf = CFrame.new(part.Position.X, -99, part.Position.Z)
							if m.PivotTo then m:PivotTo(cf) else part.CFrame = cf end
						end
					end)
				end
				if room then
					for _, o in ipairs(room:GetDescendants()) do
						if o.Name == "Giggle" or o.Name == "GiggleCeiling" then hit(o) end
					end
				end
				task.wait(0.2)
			end
		end)
	end,
})

-- Delete Grumble
local GrumbleCount = 0
local DeleteGrumbleConn = nil
TargetBox:AddToggle("DeleteGrumble", {
	Text = "Delete Grumble",
	Default = false,
	Callback = function(Value)
		if DeleteGrumbleConn then
			if typeof(DeleteGrumbleConn) == "RBXScriptConnection" then DeleteGrumbleConn:Disconnect()
			else task.cancel(DeleteGrumbleConn) end
			DeleteGrumbleConn = nil
		end
		if not Value then return end
		local elevating = {}
		DeleteGrumbleConn = RunService.Heartbeat:Connect(function()
			if not (Toggles.DeleteGrumble and Toggles.DeleteGrumble.Value) then return end
			local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
			if not root then return end
			for _, m in ipairs(workspace:GetChildren()) do
				if not (m.Name == "Grumble" or m.Name:find("Grumble")) then continue end
				if m.Name:find("Queen") then continue end
				local part = m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart")
				if not part or (part.Position - root.Position).Magnitude > 60 then continue end
				local hasNet = false
				pcall(function() if isnetworkowner and isnetworkowner(part) then hasNet = true end end)
				if not elevating[m] then
					elevating[m] = { t0 = tick(), baseY = part.Position.Y }
					pcall(function()
						for _, p in ipairs(m:GetDescendants()) do
							if p:IsA("BasePart") then
								p.CanCollide = false
								p.Size = Vector3.new(1, 1, 1)
							end
						end
					end)
				end
				local info = elevating[m]
				local y = info.baseY + 6.5
				pcall(function()
					part.CFrame = CFrame.new(part.Position.X, y, part.Position.Z)
				end)
				if hasNet and (tick() - info.t0) >= 1 then
					pcall(function()
						if m.PivotTo then m:PivotTo(CFrame.new(part.Position.X, -1000, part.Position.Z)) end
					end)
					task.delay(6, function()
						local p2 = m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart")
						local r2 = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
						if not p2 or not r2 or (p2.Position - r2.Position).Magnitude > 100 then
							GrumbleCount += 1
							if Notify then Notify(string.format("Delete Grumble Success %02d", GrumbleCount), 3) end
						end
					end)
					elevating[m] = nil
				end
				-- không net: không dừng, cứ elevate
			end
		end)
	end,
})

-- Delete Queen Grumble [FE] button đỏ
TargetBox:AddButton({
	Text = "Delete Queen Grumble [FE]",
	DoubleClick = true,
	Func = function()
		local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
		if not root then return end
		local queen = nil
		for _, m in ipairs(workspace:GetChildren()) do
			if m.Name:find("Queen") and m.Name:find("Grumble") then queen = m break end
			if m.Name == "QueenGrumble" or m.Name == "GrumbleQueen" then queen = m break end
		end
		if not queen then
			if Notify then Notify("Không phát hiện thấy Queen Grumble!", 3) end
			return
		end
		local part = queen.PrimaryPart or queen:FindFirstChildWhichIsA("BasePart")
		if not part or (part.Position - root.Position).Magnitude > 150 then
			if Notify then Notify("Không phát hiện thấy Queen Grumble (≤150)!", 3) end
			return
		end
		pcall(function()
			for _, p in ipairs(queen:GetDescendants()) do
				if p:IsA("BasePart") then p.CanCollide = false end
			end
			if queen.ScaleTo then queen:ScaleTo(0.15) end -- thu nhỏ model
			for _, p in ipairs(queen:GetDescendants()) do
				if p:IsA("BasePart") then p.Size = Vector3.new(5, 5, 5) end
			end
		end)
		local hasNet = false
		pcall(function() if isnetworkowner and isnetworkowner(part) then hasNet = true end end)
		if hasNet then
			pcall(function()
				if queen.PivotTo then queen:PivotTo(CFrame.new(part.Position.X, -29999, part.Position.Z)) end
			end)
		else
			pcall(function()
				if sethiddenproperty then
					sethiddenproperty(LocalPlayer, "SimulationRadius", 1000)
					sethiddenproperty(LocalPlayer, "MaxSimulationRadius", 1000)
				end
				if setsimulationradius then setsimulationradius(1000) end
			end)
			local y = -20000 - math.random(0, 10000)
			pcall(function()
				if queen.PivotTo then queen:PivotTo(CFrame.new(part.Position.X, y, part.Position.Z)) end
			end)
		end
		local t0 = tick()
		local conn
		conn = RunService.Heartbeat:Connect(function()
			if tick() - t0 > 3.5 then conn:Disconnect() return end
			local p2 = queen.PrimaryPart or queen:FindFirstChildWhichIsA("BasePart")
			local r2 = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
			if p2 and r2 and (p2.Position - r2.Position).Magnitude <= 100 then
				local yy = -20000 - math.random(0, 10000)
				pcall(function()
					if queen.PivotTo then queen:PivotTo(CFrame.new(p2.Position.X, yy, p2.Position.Z)) end
				end)
			end
			if p2 and p2.Position.Y < -500 then
				conn:Disconnect()
				if Notify then Notify("Delete Queen Grumble Success!!!", 4) end
			end
		end)
	end,
})
task.defer(function()
	task.wait(0.45)
	pcall(function()
		for _, b in pairs(Buttons or {}) do
			if typeof(b) == "table" and b.Text and tostring(b.Text):find("Queen Grumble") then
				local lbl = b.TextLabel or (b.Object and b.Object:FindFirstChildWhichIsA("TextLabel", true))
				if lbl then
					lbl.RichText = true
					lbl.Text = '<font color="rgb(255,40,40)">Delete Queen Grumble [FE]</font>'
				end
			end
		end
	end)
end)
local DeleteFigMineConn = nil
MinesFloor:AddToggle("DeleteFigureMine", {
	Text = "Delete Figure Mine",
	Default = false,
	Risky = true,
	Tooltip = "Xoá Figure khỏi sever The Mine,Có thể thất bại",
	Callback = function(Value)
		if DeleteFigMineConn then task.cancel(DeleteFigMineConn) DeleteFigMineConn = nil end
		if not Value then return end
		DeleteFigMineConn = task.spawn(function()
			local t0 = tick()
			while Toggles.DeleteFigureMine and Toggles.DeleteFigureMine.Value do
				local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
				local figs = LeafFindFigures(400, root, nil) -- mines: không whitelist hotel
				-- ưu tiên workspace Figure
				for _, n in ipairs({ "FigureRig", "FigureRagdoll", "Figure" }) do
					local m = workspace:FindFirstChild(n)
					if m then table.insert(figs, m) end
				end
				for _, fig in ipairs(figs) do
					local part = fig.PrimaryPart or fig:FindFirstChild("HumanoidRootPart") or fig:FindFirstChildWhichIsA("BasePart")
					if not part then continue end
					if LeafHasNet(part) then
						pcall(function()
							part.Position = Vector3.new(-49999, -49999, -49999)
						end)
					else
						pcall(function()
							for _, p in ipairs(fig:GetDescendants()) do
								if p:IsA("BasePart") then
									p.CanCollide = false
									p.AssemblyLinearVelocity = Vector3.zero
									p.AssemblyAngularVelocity = Vector3.zero
								end
							end
							local coll = fig:FindFirstChild("Collision", true)
								or (LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("CollisionClone"))
							if coll and coll:IsA("BasePart") then
								coll.Size = Vector3.new(1, 1, 1)
							end
							for _, d in ipairs(fig:GetDescendants()) do
								local ln = string.lower(d.Name)
								if ln:find("trigger") then
									if d:IsA("BasePart") then
										d.CanTouch = false
										d.CanCollide = false
									end
								end
							end
						end)
					end
				end
				if tick() - t0 >= 5 then
					local ok = false
					for _, fig in ipairs(figs) do
						local p = fig.PrimaryPart or fig:FindFirstChildWhichIsA("BasePart")
						if p and p.Position.Y < -1000 then ok = true break end
					end
					if ok and Notify then Notify("Delete Figure Success!!", 4) end
					t0 = tick()
				end
				task.wait(0.2)
			end
		end)
	end,
})
task.defer(function()
	task.wait(0.4)
	pcall(function()
		local t = Toggles.DeleteFigureMine
		if not t then return end
		local lbl = t.TextLabel or (t.Object and t.Object:FindFirstChildWhichIsA("TextLabel", true))
		if lbl then
			lbl.RichText = true
			lbl.Text = '<font color="rgb(255,40,40)">Delete Figure Mine</font>'
		end
	end)
end)
-- Remove Kill Brick [FE]
local RemoveKBConn = nil
TargetBox:AddToggle("RemoveKillBrickFE", {
	Text = "Remove Kill Brick [FE]",
	Default = false,
	Tooltip = "Giúp loại bỏ Trigger Kill Bricks — có thể không hoạt động!",
	Callback = function(Value)
		if RemoveKBConn then task.cancel(RemoveKBConn) RemoveKBConn = nil end
		if not Value then return end
		RemoveKBConn = task.spawn(function()
			while Toggles.RemoveKillBrickFE and Toggles.RemoveKillBrickFE.Value do
				local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
				if root then
					for _, inst in ipairs(workspace:GetDescendants()) do
						if inst.Name == "KillBrick" or inst.Name == "Kill" or inst.Name:find("KillBrick") then
							local p = inst:IsA("BasePart") and inst or inst:FindFirstChildWhichIsA("BasePart")
							if p and (p.Position - root.Position).Magnitude <= 350 then
								pcall(function()
									p.CanCollide = false
									p.CanTouch = false
									p.Size = Vector3.new(1, 1, 1)
									p.CFrame = CFrame.new(p.Position.X, -1000, p.Position.Z)
								end)
								task.delay(5, function()
									if p and p.Position.Y < -100 then
										if Notify then Notify("Loại Bỏ Kill Brick Thành Công!", 3) end
									end
								end)
							end
						end
					end
				end
				task.wait(0.4)
			end
		end)
	end,
})
FoolsFloor:AddToggle('AntiJeff',{
Text = "Anti Jeff",
Default = false,
Callback = function(Value)
local v = workspace:FindFirstChild("JeffTheKiller")
if v.Name == "JeffTheKiller" then
repeat task.wait() until v.PrimaryPart and isnetworkowner(v.PrimaryPart)
for _, i in pairs(v:GetChildren()) do
if i:IsA("BasePart") then
i.CanTouch = Value and false or true
end
end
v.Humanoid.Health = Value and 0 or 100
end
end
})
GameBox:AddButton({
Text = "Revive",
DoubleClick = true,
Func = function()
RemotesFolder.Revive:FireServer()
end
})
GameBox:AddButton({
Text = "Play Again",
DoubleClick = true,
Func = function()
RemotesFolder.PlayAgain:FireServer()
end
})
local Pressed = false
GameBox:AddButton({
Text = "Reset",
DoubleClick = true,
Func = function()
Pressed = not Pressed
if not Pressed then
if RemotesFolder:FindFirstChild("Underwater") then
RemotesFolder.Underwater:FireServer(false)
end
return
end
if ReplicateSignal then
replicatesignal(LocalPlayer.Kill)
else
Notify("Double Click to stop", 5)
task.spawn(function()
while Pressed and LocalPlayer:GetAttribute("Alive") ~= false do
if RemotesFolder:FindFirstChild("Underwater") then
RemotesFolder.Underwater:FireServer(true)
end
task.wait()
end
if RemotesFolder:FindFirstChild("Underwater") then
RemotesFolder.Underwater:FireServer(false)
end
Pressed = false
end)
end
end
})
GameBox:AddButton({
Text = "Lobby",
DoubleClick = true,
Func = function()
RemotesFolder.Lobby:FireServer()
end
})
-- Teleport Void (Abysall Debug Void ≈ Y -120)
BypassBox:AddButton({
	Text = "Teleport Void",
	Func = function()
		local char = LocalPlayer.Character
		if not char then return end
		local pivot = char:GetPivot()
		-- Pivot + Vector3 Y âm
		char:PivotTo(pivot + Vector3.new(0, -120, 0))
	end,
})

-- helpers Next Door
local function getNextClosedDoor()
	local char = LocalPlayer.Character
	if not char then return nil end
	local GameData = ReplicatedStorage:FindFirstChild("GameData")
	if not GameData then return nil end
	local LR = GameData:FindFirstChild("LatestRoom")
	if not LR then return nil end
	local startRoom = LR.Value
	local bestDoor, bestNumber = nil, math.huge
	local rooms = workspace:FindFirstChild("CurrentRooms")
	if not rooms then return nil end
	for _, room in ipairs(rooms:GetChildren()) do
		local roomNum = tonumber(room.Name)
		if roomNum and roomNum ~= 100 and roomNum >= startRoom and roomNum < bestNumber then
			local door = room:FindFirstChild("Door")
			if door and door:IsA("Model") then
				local openAttr = door:GetAttribute("Open")
				if openAttr == false or openAttr == nil then
					bestNumber = roomNum
					bestDoor = door
				end
			end
		end
	end
	return bestDoor, bestNumber
end

BypassBox:AddButton({
	Text = "Teleport To Next Door",
	Func = function()
		local door = getNextClosedDoor()
		local char = LocalPlayer.Character
		if door and char then
			char:PivotTo(door:GetPivot() * CFrame.new(0, -1, 0))
		end
	end,
})
BypassBox:AddButton({
	Text = "Teleport Paradise",
	Func = function()
		local char = LocalPlayer.Character
		if not char then return end
		char:PivotTo(CFrame.new(93535509864777744550000000000, 50, 0))
	end,
})

BypassBox:AddDropdown("TeleportPlayerTarget", {
	Text = "Teleport Player Target",
	Values = { "Nearest" },
	Default = "Nearest",
})
task.spawn(function()
	while task.wait(2) do
		if not Options.TeleportPlayerTarget then break end
		local names = { "Nearest" }
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LocalPlayer then table.insert(names, plr.Name) end
		end
		pcall(function() Options.TeleportPlayerTarget:SetValues(names) end)
	end
end)

BypassBox:AddButton({
	Text = "Teleport Player",
	Func = function()
		local char = LocalPlayer.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if not root then return end
		local pick = Options.TeleportPlayerTarget and Options.TeleportPlayerTarget.Value or "Nearest"
		local targetPlr = nil
		if pick ~= "Nearest" then
			targetPlr = Players:FindFirstChild(pick)
		end
		if not targetPlr then
			local best, bestD = nil, math.huge
			for _, plr in ipairs(Players:GetPlayers()) do
				if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
					local d = (plr.Character.HumanoidRootPart.Position - root.Position).Magnitude
					if d < bestD then bestD, best = d, plr end
				end
			end
			targetPlr = best
		end
		if targetPlr and targetPlr.Character then
			local tRoot = targetPlr.Character:FindFirstChild("HumanoidRootPart")
			if tRoot then
				char:PivotTo(tRoot.CFrame * CFrame.new(0, 0, 3))
			end
		end
	end,
})
local TpNextDoorConnection = nil
BypassBox:AddToggle("TpNextDoor", {
	Text = "Auto TP Next Door",
	Default = false,
	Tooltip = "Liên tục TP tới cửa chưa mở kế tiếp (Abysall)",
	Callback = function(Value)
		if TpNextDoorConnection then
			task.cancel(TpNextDoorConnection)
			TpNextDoorConnection = nil
		end
		if not Value then return end
		TpNextDoorConnection = task.spawn(function()
			while Toggles.TpNextDoor and Toggles.TpNextDoor.Value do
				local door = getNextClosedDoor()
				local char = LocalPlayer.Character
				if door and char then
					char:PivotTo(door:GetPivot() * CFrame.new(0, -1, 0))
				end
				task.wait(0.15)
			end
			TpNextDoorConnection = nil
		end)
	end,
})
FoolsFloor:AddToggle('InfRevive',{
Text = "Infinite Revive",
Default = false
})
FoolsFloor:AddToggle('DeleteSeekFE',{
Text = "Delete Seek (FE)",
Default = false,
Callback = function(Value)
if Value then
for _, v in pairs(workspace.CurrentRooms:GetDescendants()) do
if v.Name == "TriggerEventCollision" then
Notify("Deleting Seek",3)
for _, i  in pairs(v:GetChildren()) do
if i.Name == "Collision" then
if FireTouch then
firetouchinterest(LocalPlayer.Character.HumanoidRootPart, i, 0)
end
end
end
task.wait(0.5)
if v:FindFirstChild("Collision") then
Notify("Failed to remove Seek", 3)
else
Notify("Deleted Seek Successfully", 3)
end
end
end
end
end
})
local DeleteFigFoolsConn = nil
FoolsFloor:AddToggle("DeleteFigureFools", {
	Text = "Delete Figure Fools",
	Default = false,
	Tooltip = "Cố Gắng Kill Figure Void và Trigger,có thể thất bại",
	Callback = function(Value)
		if DeleteFigFoolsConn then
			if typeof(DeleteFigFoolsConn) == "RBXScriptConnection" then
				DeleteFigFoolsConn:Disconnect()
			else
				task.cancel(DeleteFigFoolsConn)
			end
			DeleteFigFoolsConn = nil
		end
		if not Value then return end
		local allow = { [50] = true, [100] = true }
		local tMark = tick()
		DeleteFigFoolsConn = task.spawn(function()
			while Toggles.DeleteFigureFools and Toggles.DeleteFigureFools.Value do
				local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
				if not root then task.wait(0.3) continue end
				local figs = LeafFindFigures(300, root, allow)
				for _, fig in ipairs(figs) do
					-- không bắt buộc net: luôn tắt collide + thu size
					pcall(function()
						for _, p in ipairs(fig:GetDescendants()) do
							if p:IsA("BasePart") then
								p.CanCollide = false
								p.CanTouch = false
							end
						end
						local coll = fig:FindFirstChild("Collision", true) or fig:FindFirstChild("Hitbox", true)
						if coll and coll:IsA("BasePart") then
							coll.Size = Vector3.new(1, 1, 1)
						end
					end)
					local part = fig.PrimaryPart or fig:FindFirstChildWhichIsA("BasePart")
					-- khi CÓ net: spam random position
					task.spawn(function()
						local guard = 0
						while Toggles.DeleteFigureFools and Toggles.DeleteFigureFools.Value and part and part.Parent and guard < 200 do
							if LeafHasNet(part) then
								pcall(function()
									part.Position = Vector3.new(
										math.random(-29999, 29999),
										math.random(-29999, 29999),
										math.random(-29999, 29999)
									)
								end)
							else
								break
							end
							guard += 1
							task.wait()
						end
					end)
				end

				-- Bước 2 song song: vô hiệu trigger + neo part gần figure
				local rooms = workspace:FindFirstChild("CurrentRooms")
				if rooms then
					for _, rn in ipairs({ "50", "100" }) do
						local room = rooms:FindFirstChild(rn)
						if room then
							for _, d in ipairs(room:GetDescendants()) do
								local n = string.lower(d.Name)
								if n:find("trigger") or n:find("figure") and (n:find("hit") or n:find("kill") or n:find("collision")) then
									pcall(function()
										if d:IsA("BasePart") then
											d.CanTouch = false
											d.CanCollide = false
										elseif d:IsA("ProximityPrompt") then
											d.Enabled = false
										end
									end)
								end
							end
						end
					end
				end
				for _, fig in ipairs(figs) do
					local fp = fig.PrimaryPart or fig:FindFirstChildWhichIsA("BasePart")
					if not fp or not root then continue end
					if (fp.Position - root.Position).Magnitude > 200 then continue end
					local best, bd = nil, 30
					local room = fp:FindFirstAncestorOfClass("Model")
					local scope = room and room.Parent or workspace
					for _, p in ipairs(scope:GetDescendants()) do
						if p:IsA("BasePart") and not p:IsDescendantOf(fig) then
							local d = (p.Position - fp.Position).Magnitude
							if d < bd then best, bd = p, d end
						end
					end
					if best then
						pcall(function()
							best.Anchored = true
							best.CFrame = fp.CFrame
						end)
					end
				end

				if tick() - tMark >= 3 then
					local still = false
					for _, fig in ipairs(figs) do
						local p = fig.PrimaryPart or fig:FindFirstChildWhichIsA("BasePart")
						if p and root and (p.Position - root.Position).Magnitude < 100 then
							still = true
							break
						end
					end
					if still and Notify then Notify("Delete Figure Fools: thất bại!", 3) end
					tMark = tick()
				end
				task.wait(0.25)
			end
		end)
	end,
})
RetroFloor:AddToggle('AntiWall',{
Text = "Anti SeekWall",
Default = false,
Callback = function(Value)
for _, v in pairs(workspace.CurrentRooms:GetDescendants()) do
if v.Name == "ScaryWall" then
for _, i in pairs(v:GetChildren()) do
if i:IsA("BasePart") then
i.CanTouch = not Value
end
end
end
end
end
})
RetroFloor:AddToggle('RealBridge',{
Text = "Show Real Bridge",
Default = false,
Callback = function(Value)
for _, v in pairs(workspace.CurrentRooms:GetDescendants()) do
if v.Name == "Bridge" then
if v.CanCollide == false then
v.Transparency = Value and 1 or 0
end
end
end
end
})
local Figures = {}
MinesFloor:AddToggle('DeleteFigureFE',{
Text = "Delete Figure (FE)",
Default = false,
Callback = function(Value)
for _, v in pairs(workspace.CurrentRooms:GetDescendants()) do
if v.Name == "FigureRig" or v.Name == "FigureRagdoll" then
table.insert(Figures,v)
end
end
end
})
MinesFloor:AddToggle("ShowSeekPathMine", {
	Text = "Show Seek Path [Mine]",
	Default = false,
	Tooltip = "Tạo Path dây nối đến hướng đi đúng Seek",
	Callback = function(Value)
		LeafClearBeams(LeafMineBeams, nil)
		LeafPrevMineNode = nil
		if not Value then return end
		local fv = Floor and Floor.Value
		if not (fv == "Mines" or fv == "Mine") then
			if Notify then Notify("Show Path Mine: chỉ The Mines", 3) end
			Toggles.ShowSeekPathMine:SetValue(false)
			return
		end
		local col = LeafDefaultPathColor()
		local w = LeafDefaultWidth()
		local rooms = workspace:FindFirstChild("CurrentRooms")
		if not rooms then return end
		for _, d in ipairs(rooms:GetDescendants()) do
			if d.Name == "SeekGuidingLight" and d:IsA("BasePart") then
				d:SetAttribute("LeafHighlighted", nil)
				LeafPrevMineNode = LeafMakePathBeam(d, LeafPrevMineNode, LeafMineBeams, col, w)
			end
		end
	end,
})
-- vô hiệu khi không Mines
task.spawn(function()
	while task.wait(1) do
		local t = Toggles.ShowSeekPathMine
		if t and t.SetDisabled then
			local fv = Floor and Floor.Value
			local ok = fv == "Mines" or fv == "Mine"
			t:SetDisabled(not ok)
			if not ok and t.Value then t:SetValue(false) end
		end
	end
end)
MinesFloor:AddToggle('FixBrokenBridge',{
Text = "Auto Fix BrokenBridge",
Default = false,
Callback = function(Value)
if Value then
for _, v in pairs(workspace.CurrentRooms:GetDescendants()) do
if v.Name == "Bridge" then
FixBridge(v)
end
end
else
for _, v in pairs(workspace.CurrentRooms:GetDescendants()) do
if v.Name == "BridgeBarrier" then
v:Destroy()
end
end
end
end
})
local DuckBoards = {}
local Nodes = {}
local Control
if Require then
	local ok, controls = pcall(function()
		return require(LocalPlayer.PlayerScripts.PlayerModule):GetControls()
	end)
	if ok and controls and controls.GetMoveVector then
		Control = controls.GetMoveVector
	end
    end
MinesFloor:AddToggle('AutoMinecart',{
Text = "Auto Minecart",
Risky = true,
Default = false,
Callback = function(Value)
if Value then
for _, v in workspace.CurrentRooms:GetDescendants() do
if v.Name == "DuckBoard" then
table.insert(DuckBoards, v)
end
if string.find(v.Name, "MinecartNode") then
table.insert(Nodes, v)
end
end
else
if Control then
	require(LocalPlayer.PlayerScripts.PlayerModule):GetControls().GetMoveVector = Control
end
table.clear(DuckBoards)
end
end
})
local Anchors = {}
MinesFloor:AddToggle('AutoAnchorSolver',{
Text = "Auto Anchor Solver",
Default = false,
Callback = function(Value)
if Value then
for _, v in pairs(workspace.CurrentRooms:GetDescendants()) do
if v.Name == "MinesAnchor" then
table.insert(Anchors,v)
end
end
end
end
})
MinesFloor:AddToggle('AntiSeekFlood',{
Text = "Anti Seek Flood",
Default = false,
Callback = function(Value)
for _, v in pairs(workspace.CurrentRooms:GetDescendants()) do
if v.Name == "SeekFloodline" then
v.CanCollide = Value
end
end
end
})
MinesFloor:AddButton({
	Text = "Complete Dam Seek",
	Func = function()
		pcall(function()
			local rooms = workspace:FindFirstChild("CurrentRooms")
			if not rooms then return end
			for _, v in ipairs(rooms:GetDescendants()) do
				if v.Name == "TriggerEventCollision" or v.Name:find("Seek") then
					local coll = v:FindFirstChild("Collision")
					local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
					if coll and root and (FireTouch or firetouchinterest) then
						local ft = FireTouch or firetouchinterest
						ft(root, coll, 0)
						task.wait()
						ft(root, coll, 1)
					end
				end
			end
			if Notify then Notify("Complete Dam Seek fired", 3) end
		end)
	end,
})

MinesFloor:AddToggle("TeleportMinecraft", {
	Text = "Teleport Minecraft",
	Default = false,
	Risky = true,
	Tooltip = "Tự động dịch chuyển đến đích khi ngồi trên xe Minecraft,Có thể gây Chết,Mất xe",
	Callback = function(Value)
		if not Value then return end
		task.spawn(function()
			task.wait(1)
			pcall(function()
				local rooms = workspace:FindFirstChild("CurrentRooms")
				for _, d in ipairs((rooms or workspace):GetDescendants()) do
					if d.Name:find("Minecraft") or d.Name:find("Minecart") and d.Name:find("End") then
						local p = d.PrimaryPart or d:FindFirstChildWhichIsA("BasePart")
						local char = LocalPlayer.Character
						if p and char then
							char:PivotTo(p.CFrame * CFrame.new(0, 3, 0))
							break
						end
					end
				end
			end)
		end)
	end,
})
task.defer(function()
	task.wait(0.35)
	pcall(function()
		local t = Toggles.TeleportMinecraft
		if not t then return end
		local lbl = t.TextLabel or (t.Object and t.Object:FindFirstChildWhichIsA("TextLabel", true))
		if lbl then
			lbl.RichText = true
			lbl.Text = '<font color="rgb(255,40,40)">Teleport Minecraft</font>'
		end
	end)
end)

local AntiPipeGapConn = nil
local AntiPipeGapStore = {} -- [part] = {CanTouch, CanCollide}

MinesFloor:AddToggle("AntiPipeGap", {
	Text = "Anti Pipe-Gap",
	Default = false,
	Tooltip = "Chống Kill brick Khe ống Mine",
	Callback = function(Value)
		if AntiPipeGapConn then
			task.cancel(AntiPipeGapConn)
			AntiPipeGapConn = nil
		end
		if not Value then
			for part, data in pairs(AntiPipeGapStore) do
				pcall(function()
					if part and part.Parent then
						part.CanTouch = data.CanTouch
						part.CanCollide = data.CanCollide
					end
				end)
			end
			table.clear(AntiPipeGapStore)
			return
		end
		AntiPipeGapConn = task.spawn(function()
			while Toggles.AntiPipeGap and Toggles.AntiPipeGap.Value do
				local rooms = workspace:FindFirstChild("CurrentRooms")
				local roots = { workspace }
				if rooms then table.insert(roots, rooms) end
				for _, root in ipairs(roots) do
					for _, d in ipairs(root:GetDescendants()) do
						if d:IsA("BasePart") then
							local n = string.lower(d.Name)
							local isGap = n:find("pipe") or n:find("gap") or n:find("kill")
								or n:find("void") or n:find("fall") or n:find("damage")
							-- part mỏng / trigger kiểu khe
							local thin = d.Size.Y < 2 or d.Size.X < 3 or d.Size.Z < 3
							if isGap or (thin and d.CanTouch and not d.Anchored) then
								if not AntiPipeGapStore[d] then
									AntiPipeGapStore[d] = {
										CanTouch = d.CanTouch,
										CanCollide = d.CanCollide,
									}
								end
								d.CanTouch = false
								d.CanCollide = false
							end
						end
					end
				end
				task.wait(0.4)
			end
		end)
	end,
})
-- ===== Auto Bypass The Ladder =====
local AutoLadderConn = nil
MinesFloor:AddToggle("AutoBypassLadder", {
	Text = "Auto Bypass The Ladder",
	Default = false,
	Risky = true,
	Tooltip = "Tự động Bypass Anti-Cheat khi thang ở gần phạm vi",
	Callback = function(Value)
		if AutoLadderConn then
			task.cancel(AutoLadderConn)
			AutoLadderConn = nil
		end
		if not Value then return end

		AutoLadderConn = task.spawn(function()
			local done = {}
			while Toggles.AutoBypassLadder and Toggles.AutoBypassLadder.Value do
				local char = LocalPlayer.Character
				local root = char and char:FindFirstChild("HumanoidRootPart")
				local hum = char and char:FindFirstChildOfClass("Humanoid")
				if not root or not hum then
					task.wait(0.3)
					continue
				end

				local best, bestDist, bestPrompt = nil, 225, nil
				local function scan(parent)
					if not parent then return end
					for _, d in ipairs(parent:GetDescendants()) do
						local n = string.lower(d.Name)
						if n:find("ladder") then
							local part = d:IsA("BasePart") and d
								or (d:IsA("Model") and (d.PrimaryPart or d:FindFirstChildWhichIsA("BasePart")))
							local pr = d:FindFirstChildWhichIsA("ProximityPrompt", true)
							if part and pr and not done[d] then
								local dist = (part.Position - root.Position).Magnitude
								if dist <= 225 and dist < bestDist then
									best, bestDist, bestPrompt = part, dist, pr
								end
							end
						end
					end
				end
				scan(workspace:FindFirstChild("CurrentRooms"))
				scan(workspace)

				if best and bestPrompt then
					local oldCF = root.CFrame
					local oldVel = root.AssemblyLinearVelocity
					local oldAng = root.AssemblyAngularVelocity
					local fire = Firepp or fireproximityprompt

					-- Pivot tới thang (lặp 0.1s đến khi gần)
					for _ = 1, 40 do
						if not (Toggles.AutoBypassLadder and Toggles.AutoBypassLadder.Value) then break end
						char:PivotTo(best.CFrame * CFrame.new(0, 1, 2))
						root.AssemblyLinearVelocity = Vector3.zero
						root.AssemblyAngularVelocity = Vector3.zero
						if (root.Position - best.Position).Magnitude < 6 then break end
						task.wait(0.1)
					end
					root.AssemblyLinearVelocity = Vector3.zero
					root.AssemblyAngularVelocity = Vector3.zero

					if fire then
						pcall(fire, bestPrompt)
					end

					pcall(function()
						hum:ChangeState(Enum.HumanoidStateType.Climbing)
						hum:SetStateEnabled(Enum.HumanoidStateType.Climbing, true)
					end)
					task.wait(0.25)
					pcall(function()
						hum:SetStateEnabled(Enum.HumanoidStateType.Climbing, false)
						hum:ChangeState(Enum.HumanoidStateType.Freefall)
					end)

					-- Về chỗ cũ + khôi phục velocity
					char:PivotTo(oldCF)
					root.AssemblyLinearVelocity = oldVel
					root.AssemblyAngularVelocity = oldAng

					done[best.Parent or best] = true
					if Notify then Notify("Auto Bypass Ladder: Success!", 3) end
					pcall(function()
						local s = Instance.new("Sound", game:GetService("SoundService"))
						s.SoundId = "rbxassetid://4612375233"
						s.Volume = 5
						s:Play()
						task.delay(2, function() s:Destroy() end)
					end)
					task.wait(0.5)
				else
					task.wait(0.35)
				end
			end
		end)
	end,
})

task.defer(function()
	task.wait(0.4)
	pcall(function()
		local t = Toggles.AutoBypassLadder
		if not t then return end
		local lbl = t.TextLabel or (t.Object and t.Object:FindFirstChildWhichIsA("TextLabel", true))
		if lbl then
			lbl.RichText = true
			lbl.Text = '<font color="rgb(255,40,40)">Auto Bypass The Ladder</font>'
		end
	end)
end)
-- ===== Mines Cart tools =====
local function LeafIsMinesFloor()
	local fv = Floor and Floor.Value
	return fv == "Mines" or fv == "Mine" or fv == "The Mines"
end

local function LeafMinesDisableLoop()
	task.spawn(function()
		while task.wait(1) do
			for _, name in ipairs({ "DestroyTheCart", "MinecraftCartFlatten", "NonDamagingCart" }) do
				local t = Toggles[name]
				if t and t.SetDisabled then
					local ok = LeafIsMinesFloor()
					t:SetDisabled(not ok)
					if not ok and t.Value then t:SetValue(false) end
				end
			end
		end
	end)
end
LeafMinesDisableLoop()

local function LeafInSeekChase()
	-- không quét trong màn Seek / Seek 2
	if workspace:FindFirstChild("SeekMoving") or workspace:FindFirstChild("SeekMoving2") then
		return true
	end
	local rooms = workspace:FindFirstChild("CurrentRooms")
	local n = tonumber(LocalPlayer:GetAttribute("CurrentRoom"))
	if rooms and n then
		local room = rooms:FindFirstChild(tostring(n))
		if room and (room:FindFirstChild("SeekTrigger", true) or room:GetAttribute("Seek")) then
			return true
		end
	end
	return false
end

local function LeafFindCarts()
	local list = {}
	if LeafInSeekChase() then return list end
	local function add(m)
		if not m then return end
		local n = string.lower(m.Name)
		if not (n:find("cart") or n:find("minecart") or n:find("minecraft")) then return end
		if n:find("seek") then return end
		local part = m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart")
		if part then table.insert(list, m) end
	end
	local rooms = workspace:FindFirstChild("CurrentRooms")
	if rooms then
		for _, d in ipairs(rooms:GetDescendants()) do
			if d:IsA("Model") then add(d) end
		end
	end
	for _, d in ipairs(workspace:GetChildren()) do
		if d:IsA("Model") then add(d) end
	end
	return list
end

-- 1) Destroy The Cart
local DestroyCartConn = nil
MinesFloor:AddToggle("DestroyTheCart", {
	Text = "Destroy The Cart",
	Default = false,
	Tooltip = "Phá hủy xe đẩy Minecraft(không hoạt động màn Seek)",
	Callback = function(Value)
		if DestroyCartConn then task.cancel(DestroyCartConn) DestroyCartConn = nil end
		if not Value then return end
		if not LeafIsMinesFloor() then
			if Notify then Notify("Destroy Cart: chỉ The Mines!", 3) end
			Toggles.DestroyTheCart:SetValue(false)
			return
		end
		DestroyCartConn = task.spawn(function()
			while Toggles.DestroyTheCart and Toggles.DestroyTheCart.Value do
				if LeafIsMinesFloor() and not LeafInSeekChase() then
					for _, cart in ipairs(LeafFindCarts()) do
						pcall(function()
							for _, p in ipairs(cart:GetDescendants()) do
								if p:IsA("BasePart") then
									p.AssemblyLinearVelocity = Vector3.zero
									p.AssemblyAngularVelocity = Vector3.zero
								end
							end
							local pp = cart.PrimaryPart or cart:FindFirstChildWhichIsA("BasePart")
							if pp then
								cart:PivotTo(CFrame.new(pp.Position.X, -10000, pp.Position.Z))
							end
						end)
						task.spawn(function()
							task.wait(5)
							local pp = cart.PrimaryPart or cart:FindFirstChildWhichIsA("BasePart")
							if pp and pp.Position.Y < -500 then
								if Notify then Notify("Destroy The Cart: Success!", 3) end
								pcall(function()
									local s = Instance.new("Sound", game:GetService("SoundService"))
									s.SoundId = "rbxassetid://4612375233"
									s.Volume = 5
									s:Play()
									task.delay(2, function() s:Destroy() end)
								end)
							end
						end)
					end
				end
				task.wait(0.35)
			end
		end)
	end,
})

-- 2) Minecraft Cart Flatten (đỏ)
local FlattenCartConn = nil
MinesFloor:AddDropdown("CartFlattenTarget", {
	Text = "Cart Flatten Target",
	Default = "Nearest",
	Values = { "Nearest" },
})
task.spawn(function()
	task.wait(0.5)
	local function refresh()
		local vals = { "Nearest" }
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LocalPlayer then table.insert(vals, plr.Name) end
		end
		if Options.CartFlattenTarget and Options.CartFlattenTarget.SetValues then
			Options.CartFlattenTarget:SetValues(vals)
		end
	end
	refresh()
	Players.PlayerAdded:Connect(refresh)
	Players.PlayerRemoving:Connect(refresh)
end)

MinesFloor:AddToggle("MinecraftCartFlatten", {
	Text = "Minecraft Cart Flatten",
	Default = false,
	Risky = true,
	Tooltip = "Troll người khác thông qua xe đẩy Minecraft",
	Callback = function(Value)
		if FlattenCartConn then
			FlattenCartConn:Disconnect()
			FlattenCartConn = nil
		end
		if not Value then return end
		if not LeafIsMinesFloor() then
			if Notify then Notify("Cart Flatten: chỉ The Mines!", 3) end
			Toggles.MinecraftCartFlatten:SetValue(false)
			return
		end
		FlattenCartConn = RunService.Heartbeat:Connect(function()
			if not (Toggles.MinecraftCartFlatten and Toggles.MinecraftCartFlatten.Value) then return end
			if not LeafIsMinesFloor() then return end

			local sel = Options.CartFlattenTarget and Options.CartFlattenTarget.Value or "Nearest"
			local target = nil
			local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
			if sel == "Nearest" or sel == "" then
				local best, bd = nil, 1e9
				for _, plr in ipairs(Players:GetPlayers()) do
					if plr ~= LocalPlayer then
						local r = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
						if r and myRoot then
							local d = (r.Position - myRoot.Position).Magnitude
							if d < bd then best, bd = plr, d end
						elseif r and not myRoot then
							best = plr
						end
					end
				end
				target = best
			else
				target = Players:FindFirstChild(sel)
			end
			if not target or not target.Character then
				Toggles.MinecraftCartFlatten:SetValue(false)
				return
			end
			local head = target.Character:FindFirstChild("Head")
				or target.Character:FindFirstChild("UpperTorso")
				or target.Character:FindFirstChild("Torso")
				or target.Character:FindFirstChild("HumanoidRootPart")
			if not head then return end
			local dest = head.Position - Vector3.new(0, 1.5, 0)

			for _, cart in ipairs(LeafFindCarts()) do
				pcall(function()
					for _, p in ipairs(cart:GetDescendants()) do
						if p:IsA("BasePart") then
							p.AssemblyLinearVelocity = Vector3.zero
							p.AssemblyAngularVelocity = Vector3.zero
						end
					end
					cart:PivotTo(CFrame.new(dest))
				end)
			end
		end)
	end,
})

task.defer(function()
	task.wait(0.4)
	pcall(function()
		local t = Toggles.MinecraftCartFlatten
		if not t then return end
		local lbl = t.TextLabel or (t.Object and t.Object:FindFirstChildWhichIsA("TextLabel", true))
		if lbl then
			lbl.RichText = true
			lbl.Text = '<font color="rgb(255,40,40)">Minecraft Cart Flatten</font>'
		end
	end)
end)

-- 3) Non-damaging Cart (≤10 studs)
local NonDmgCartConn = nil
local NonDmgRenamed = {}
MinesFloor:AddToggle("NonDamagingCart", {
	Text = "Non-damaging Cart",
	Default = false,
	Tooltip = "Vô hiệu hoá sát thương xe đẩy Minecraft",
	Callback = function(Value)
		if NonDmgCartConn then task.cancel(NonDmgCartConn) NonDmgCartConn = nil end
		if not Value then return end
		if not LeafIsMinesFloor() then
			Toggles.NonDamagingCart:SetValue(false)
			return
		end
		NonDmgCartConn = task.spawn(function()
			while Toggles.NonDamagingCart and Toggles.NonDamagingCart.Value do
				local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
				if root and LeafIsMinesFloor() then
					for _, cart in ipairs(LeafFindCarts()) do
						local pp = cart.PrimaryPart or cart:FindFirstChildWhichIsA("BasePart")
						if pp and (pp.Position - root.Position).Magnitude <= 10 then
							pcall(function()
								for _, p in ipairs(cart:GetDescendants()) do
									if p:IsA("BasePart") then
										p.CanCollide = false
										p.CanTouch = false
									end
									local ln = string.lower(p.Name)
									if ln:find("damage") or ln:find("damger") or ln:find("kill") or ln:find("hurt") then
										if not string.find(p.Name, "Disable_", 1, true) then
											p.Name = "Disable_" .. p.Name
											NonDmgRenamed[p] = true
										end
									end
								end
							end)
						end
					end
				end
				task.wait(0.25)
			end
		end)
	end,
})
RoomsFloor:AddToggle('AutoRooms',{
Text = "Auto A-1000",
Default = false,
Callback = function(Value)
if not Value then
PathFolder:ClearAllChildren()
if LocalPlayer.Character then
LocalPlayer.Character.Collision.Size = Vector3.new(5.5,3,3)
LocalPlayer.Character.Humanoid:MoveTo(LocalPlayer.Character.HumanoidRootPart.Position)
PathActive = false
end
end
end
})
if (getrawmetatable or debug.getmetatable) and (setreadonly or make_writeable) and newcclosure then
local getmt = getrawmetatable or debug.getmetatable
local setro = setreadonly or (make_writeable and function(t, b) if b then make_writeable(t) else make_readonly(t) end end)
local mt = getmt(game)
local oldIndex = mt.__index
setro(mt, false)
mt.__index = newcclosure(function(t, k)
if not checkcaller() and k == "MoveDirection" and t:IsA("Humanoid") then
local char = LocalPlayer.Character
if char and Toggles.AutoRooms and Toggles.AutoRooms.Value and not char:GetAttribute("Hiding") then
return Vector3.new(0, 0, 1)
end
end
return oldIndex(t, k)
end)
setro(mt, true)
end
RoomsFloor:AddToggle('IgnoreA60',{
Text = "Ignore A-60",
})
ESPSettings:AddToggle('ShowDistance',{
Text = "Show ESP Distance",
Default = true,
Callback = function(Value)
ESPLibrary:SetShowDistance(Value)
end
})
ESPSettings:AddToggle('ShowTracers',{
Text = "Show ESP Tracers",
Default = false,
Callback = function(Value)
ESPLibrary:SetTracers(Value)
end
})
ESPSettings:AddToggle('ShowRainbow',{
Text = "Show ESP Rainbow",
Default = false,
Callback = function(Value)
ESPLibrary:SetRainbow(Value)
end
})
ESPSettings:AddDropdown("SetESPMode", {
Text = "Set ESP Mode",
Values = {"Highlight/Text", "Text", "Highlight"},
Default = 1,
Multi = false,
Callback = function(Value)
ESPLibrary:SetESPMode(Value)
end
})
ESPSettings:AddDropdown("SetFont", {
Text = "Set Font",
Values = {
"Legacy", "Arial", "ArialBold", "SourceSans", "SourceSansBold",
"SourceSansLight", "SourceSansItalic", "Bodoni", "Garamond",
"Cartoon", "Code", "Highway", "SciFi", "Arcade", "Fantasy",
"Antique", "Gotham", "GothamMedium", "GothamBold", "GothamBlack",
"AmaticSC", "Bangers", "Creepster", "DenkOne", "FredokaOne",
"IndieFlower", "LuckiestGuy", "Michroma", "Nunito", "Oswald",
"PatrickHand", "PermanentMarker", "Roboto", "RobotoCondensed",
"RobotoMono", "Sarpanch", "SpecialElite", "TitilliumWeb", "Ubuntu"
},
Default = "Cartoon",
Multi = false,
Callback = function(Value)
ESPLibrary:SetFont(Value)
end
})
task.spawn(function()
task.wait(0.1)
ESPLibrary:SetTracers(false)
ESPLibrary:SetFont("Gotham")
pcall(function()
	if ESPLibrary.SetTextSize then ESPLibrary:SetTextSize(14) end
	if ESPLibrary.SetScale then ESPLibrary:SetScale(false) end
end)
end)
PlayerBox:AddSlider("MovementSpeed", {
Text = "Movement Speed",
Default = 15,
Min = 15,
Max = 21,
Rounding = 1,
Compact = false,
Callback = function(Value)
end,
Tooltip = "Walking Speed",
})
PlayerBox:AddToggle('EnableMovementSpeed',{
Text = "Enable Movement Speed",
Default = false,
Callback = function(Value)
if not Value then
LocalPlayer.Character.Humanoid.WalkSpeed = 15
end
end
})
PlayerBox:AddSlider("ClimbingSpeed", {
Text = "Climbing Speed",
Default = 15,
Min = 15,
Max = 100,
Rounding = 1,
Compact = false,
Callback = function(Value)
end,
Tooltip = "Climbing Speed",
})
PlayerBox:AddToggle('EnableClimbingSpeed',{
Text = "Climbing Speed",
Default = false,
Callback = function(Value)
if not Value then
LocalPlayer.Character.Humanoid.WalkSpeed = 15
end
end
})
PlayerBox:AddDivider()
local OldAccel
PlayerBox:AddToggle('NoAcc',{
Text = "No Acceleration ",
Tooltip = "Giúp nhân vật bỏ Qua ma sát Roblox",
Default = false,
Callback = function(Value)
if Value then
OldAccel = LocalPlayer.Character.HumanoidRootPart.CustomPhysicalProperties
else
if OldAccel then
LocalPlayer.Character.HumanoidRootPart.CustomPhysicalProperties = OldAccel
OldAccel = nil
end
end
end
})
PlayerBox:AddToggle('NoClip',{
Text = "No Clip",
Default = false,
Tooltip = "You Can Move Through Wall",
Callback = function(Value)
if not Value then
for _, v in pairs(LocalPlayer.Character:GetChildren()) do
if not v.Name == "CollisionClone" then
if v:IsA("BasePart") then
v.CanCollide  = true
end
end
end
end
end
}):AddKeyPicker("NoclipKeybind", {
Default = "N", 	SyncToggleState = true,
Mode ="Toggle" , 
Text = "No Clip", 	NoUI = false, 
Callback = function(Value)
end,
ChangedCallback = function(NewKey, NewModifiers)
end,
})
PlayerBox:AddToggle('Flight',{
Text = "Flight",
Default = false,
Callback = function(Value)
if not Value then
if LocalPlayer.Character.HumanoidRootPart:FindFirstChild("FlightVelocity") then
LocalPlayer.Character.HumanoidRootPart:FindFirstChild("FlightVelocity"):Destroy()
end
end
end
}):AddKeyPicker("FlightKeybind", {
Default = "F", 	SyncToggleState = true,
Mode ="Toggle" , 
Text = "Flight", 	NoUI = false, 
Callback = function(Value)
end,
ChangedCallback = function(NewKey, NewModifiers)
end,
})
PlayerBox:AddSlider("FlightSpeed", {
Text = "Flight Speed",
Default = 15,
Min = 15,
Max = 21,
Rounding = 1,
Compact = false,
Callback = function(Value)
end,
Tooltip = "Tốc độ bay của nhân vật",
})
PlayerBox:AddToggle('EnableJump',{
Text = "Enable Jumping",
Default = false,
Tooltip = "Cho phép nhân vật nhảy",
Callback = function(Value)
if not Value then
LocalPlayer.Character:SetAttribute("CanJump",false)
end
end
})
PlayerBox:AddToggle('InstaInteract',{
Text = "Instant Interact",
Default = false,
Tooltip = "Giúp tương tác Roblox Ngay lập tức",
Callback = function(Value)
if Value then
for _, v in ipairs(workspace:GetDescendants()) do
if v:IsA("ProximityPrompt") then
v:SetAttribute("Duration",v.HoldDuration)
v.HoldDuration = 0
end
end
else
for _, v in ipairs(workspace:GetDescendants()) do
if v:IsA("ProximityPrompt") then
v.HoldDuration = v:GetAttribute("Duration") or 0
end
end
end
end
})
local NoAnimConn = nil
PlayerBox:AddToggle("NoAnimationCharacter", {
	Text = "No Animation Character",
	Default = false,
	Tooltip = "Giúp làm nhân vật không hoạt ảnh, vào tủ animation có thể nhanh hơn",
	Callback = function(Value)
		if NoAnimConn then
			NoAnimConn:Disconnect()
			NoAnimConn = nil
		end
		local function stopAll(char)
			if not char then return end
			local hum = char:FindFirstChildOfClass("Humanoid")
			if not hum then return end
			pcall(function()
				for _, t in ipairs(hum:GetPlayingAnimationTracks()) do
					t:Stop(0)
					t:AdjustSpeed(0)
				end
			end)
			local animator = hum:FindFirstChildOfClass("Animator")
			if animator then
				pcall(function()
					for _, t in ipairs(animator:GetPlayingAnimationTracks()) do
						t:Stop(0)
					end
				end)
			end
		end
		if not Value then return end
		stopAll(LocalPlayer.Character)
		NoAnimConn = RunService.Heartbeat:Connect(function()
			if not (Toggles.NoAnimationCharacter and Toggles.NoAnimationCharacter.Value) then return end
			stopAll(LocalPlayer.Character)
		end)
	end,
})
task.defer(function()
	task.wait(0.35)
	pcall(function()
		local t = Toggles.NoAnimationCharacter
		if not t then return end
		local lbl = t.TextLabel or (t.Object and t.Object:FindFirstChildWhichIsA("TextLabel", true))
		if lbl then lbl.TextSize = math.max(10, (lbl.TextSize or 14) - 1) end
	end)
end)
PlayerBox:AddToggle('InfJump',{
Text = "Infinite Jump",
Default = false
})
if UserInputService.KeyboardEnabled then
local d = false
table.insert(Connections, UserInputService.JumpRequest:Connect(function()
if Toggles.InfJump.Value and not d and LocalPlayer.Character then
d = true
LocalPlayer.Character.Humanoid:ChangeState(Enum.HumanoidStateType.Jumping, true)
task.wait(0.1)
d = false
end
end))
elseif UserInputService.TouchEnabled then
table.insert(Connections, LocalPlayer.CharacterAdded:Connect(function()
task.wait(1)
if LocalPlayer.PlayerGui.MainUI.MainFrame.MobileButtons:FindFirstChild("JumpButton") then
table.insert(Connections, LocalPlayer.PlayerGui.MainUI.MainFrame.MobileButtons.JumpButton.MouseButton1Click:Connect(function()
if Toggles.InfJump.Value and LocalPlayer.Character then
LocalPlayer.Character.Humanoid:ChangeState(Enum.HumanoidStateType.Jumping, true)
end
end))
end
end))
if LocalPlayer.PlayerGui.MainUI.MainFrame.MobileButtons:FindFirstChild("JumpButton") then
table.insert(Connections, LocalPlayer.PlayerGui.MainUI.MainFrame.MobileButtons.JumpButton.MouseButton1Click:Connect(function()
if Toggles.InfJump.Value and LocalPlayer.Character then
LocalPlayer.Character.Humanoid:ChangeState(Enum.HumanoidStateType.Jumping, true)
end
end))
end
end
PlayerBox:AddToggle("EnableJumpPower", {
	Text = "JumpPower",
	Default = false,
	Tooltip = "Cho phép nhân vật nhảy mạnh hơn",
})
PlayerBox:AddSlider("JumpPowerValue", {
	Text = "Jump Power",
	Default = 5,
	Min = 0,
	Max = 50,
	Rounding = 0,
})
PlayerBox:AddToggle('Godmode',{
	Text = "Position Spoof",
	Default = false,
	Tooltip = "Làm Server thấy character dưới đất Né Va Chạm Entity",
	Risky = true,
	Callback = function(Value)
		local char = LocalPlayer.Character
		if not char then return end
		local root = char:FindFirstChild("HumanoidRootPart")
		local hum = char:FindFirstChildOfClass("Humanoid")
		local floorVal = Floor and Floor.Value
		-- không spoof trên Fools / OldHotel bằng offset này
		if floorVal == "Fools" or floorVal == "OldHotel" then
			return
		end
		if root and hum then
			if Value then
				root.CFrame = root.CFrame * CFrame.new(0, -2.346, 0)
				hum.HipHeight = 0.05
				if RemotesFolder and RemotesFolder:FindFirstChild("Crouch") then
					RemotesFolder.Crouch:FireServer(true, true)
				end
			else
				root.CFrame = root.CFrame * CFrame.new(0, 2.346, 0)
				hum.HipHeight = 2.396
			end
		end
	end
}):AddKeyPicker("GodmodeKeybind", {
	Default = "G",
	SyncToggleState = true,
	Mode = "Toggle",
	Text = "Position Spoof",
	NoUI = false,
	Callback = function() end,
	ChangedCallback = function() end,
})
getgenv().LeafAutoSpoofed = false
getgenv().LeafLastMonsterAround = false

local SpoofMonstersList = {
	RushMoving = true, AmbushMoving = true, BackdoorRush = true,
	A60 = true, A120 = true, GlitchRush = true, GlitchAmbush = true,
	BashMoving = true, DronesStampede = true, Scribbles = true,
	CustomEntity = true, FrozenAmbush = true,
}

local function IsSpoofMonsterAround()
	for _, child in ipairs(workspace:GetChildren()) do
		if SpoofMonstersList[child.Name] then return true end
	end
	local live = workspace:FindFirstChild("LiveEntities")
	if live then
		for _, child in ipairs(live:GetChildren()) do
			if SpoofMonstersList[child.Name] then return true end
		end
	end
	return false
end
local function LeafApplyImmortal(char, enabled)
	if not char then return end
	local humanoid = char:FindFirstChildOfClass("Humanoid")
	local collision = char:FindFirstChild("Collision")
	local crouch = collision and collision:FindFirstChild("CollisionCrouch")
	local lowerTorso = char:FindFirstChild("LowerTorso")
	local rootJoint = lowerTorso and lowerTorso:FindFirstChild("Root")
	if humanoid then
		humanoid.HipHeight = enabled and 0.09 or 2.0
	end
	if collision and collision:IsA("BasePart") then
		collision.Size = enabled and Vector3.new(1, 1, 1) or Vector3.new(5.5, 3, 3)
	end
	if crouch and crouch:IsA("BasePart") then
		crouch.Size = enabled and Vector3.new(1, 1, 1) or Vector3.new(5.5, 3, 3)
	end
	if rootJoint then
		rootJoint.C1 = enabled and CFrame.new(0, -2.3, 0) or CFrame.new(0, 0, 0)
	end
	if RemotesFolder and RemotesFolder:FindFirstChild("Crouch") then
		pcall(function()
			RemotesFolder.Crouch:FireServer(enabled and true or false)
		end)
	end
end

PlayerBox:AddToggle("Immortal", {
	Text = "Immortal",
	Default = false,
	Risky = true,
	Tooltip = "God hitbox| Position Spoof v2.",
	Callback = function(Value)
		if Value then
			-- bật Immortal → tắt Position Spoof
			if Toggles.Godmode and Toggles.Godmode.Value then
				Toggles.Godmode:SetValue(false)
			end
			LeafApplyImmortal(LocalPlayer.Character, true)
		else
			LeafApplyImmortal(LocalPlayer.Character, false)
			local char = LocalPlayer.Character
			if char and char:GetAttribute("Hiding") ~= true then
				pcall(function()
					char:PivotTo(char:GetPivot() * CFrame.new(0, 4, 0))
				end)
			end
		end
	end,
}):AddKeyPicker("ImmortalKeybind", {
	Default = "I",
	SyncToggleState = true,
	Mode = "Toggle",
	Text = "Immortal",
	NoUI = false,
})

task.defer(function()
	task.wait(0.45)
	pcall(function()
		local t = Toggles.Immortal
		if not t then return end
		local lbl = t.TextLabel or (t.Object and t.Object:FindFirstChildWhichIsA("TextLabel", true))
		if lbl then
			lbl.RichText = true
			lbl.Text = '<font color="rgb(0,220,255)">Immortal</font>'
		end
	end)
end)

PlayerBox:AddToggle("AutoPositionSpoof", {
	Text = "Auto Position Spoof",
	Default = false,
	Tooltip = "Tự bật Position Spoof theo chế độ Luôn Luôn|có thực thể nguy hiểm",
})

PlayerBox:AddDropdown("AutoPositionSpoofMode", {
	Text = "Auto Spoof Mode",
	Values = { "Always On", "Entity Spam" },
	Default = "Entity Spam",
})
local PromptIgnore = {
	HidePrompt = true,
	ClimbPrompt = true,
	PropPrompt = true,
	InteractPrompt = true,
	RiftPrompt = true,
	StarRiftPrompt = true,
	NoHidingLilBro = true,
	AnimatePrompt = true,
	RevivePrompt = true,
	EnterPrompt = true,
	DialoguePrompt = true,
	DonatePrompt = true,
	ToolEventPrompt = true,
	SeatPrompt = true,
	SitPrompt = true,
	ChairPrompt = true,
	}
Interactions = {}
local AutoInteractCooldowns = {}
local SpoofRayParams = RaycastParams.new()
SpoofRayParams.FilterType = Enum.RaycastFilterType.Exclude

AutoBox:AddToggle("AutoInteract",{
Text = "Auto Interact",
Default = false,
Tooltip = "Automatically interacts with nearby prompts",
Callback = function(Value)
	table.clear(Interactions)
	table.clear(AutoInteractCooldowns)
	if Value and workspace:FindFirstChild("CurrentRooms") then
		for _, v in ipairs(workspace.CurrentRooms:GetDescendants()) do
			if v:IsA("ProximityPrompt") then
				local parent = v.Parent
				if parent and not PromptIgnore[v.Name]
					and parent.Name ~= "Padlock"
					and not parent:GetAttribute("JeffShop") then
					table.insert(Interactions, v)
				end
			end
		end
	end
end
}):AddKeyPicker("AutoInteractKeybind", {
Default = "R",
SyncToggleState = true,
Mode = Library.IsMobile and "Toggle" or "Hold",
Text = "Auto Interact",
NoUI = false,
Callback = function(Value)
end,
ChangedCallback = function(NewKey, NewModifiers)
end,
})

AutoBox:AddSlider("AutoInteractDelay", {
Text = "Auto Interact Delay",
Default = 0.06,
Min = 0.03,
Max = 0.25,
Rounding = 2,
Compact = false,
Callback = function(Value)
end,
})
AutoBox:AddSlider("AutoInteractreach", {
Text = "Auto Interact Range",
Default = 12,
Min = 7,
Max = 20,
Rounding = 1,
Compact = false,
Callback = function(Value)
end,
})

local GlitchFarmProgress = 0
local GlitchFarmRoom = nil
local GlitchFarmActive = false

AutoBox:AddToggle("FarmGlitchCube", {
	Text = "Farm Glitch Cube",
	Default = false,
	Risky = true,
	Tooltip = "Kéo Nhân Vật Mạnh để Glitch Entity Xuất Hiện Để Farm Glitch Cube",
	Callback = function(Value)
	GlitchFarmActive = Value and true or false
	local char = LocalPlayer.Character
	if not Value then
		GlitchFarmProgress = 0
		if char then
			for _, p in ipairs(char:GetDescendants()) do
				if p:IsA("BasePart") then
					p.CanCollide = true
				end
			end
			local root = char:FindFirstChild("HumanoidRootPart")
			if root then
				local bv = root:FindFirstChild("LeafGlitchBV")
				if bv then bv:Destroy() end
			end
		end
		if Notify then Notify("Farm Glitch: ĐÃ DỪNG", 3) end
		return
	end
	if Notify then Notify("Farm Glitch: Bắt Đầu Farm", 3) end
end,
})
AutoBox:AddDivider()
AutoBox:AddToggle('AutoLibraryCode',{
Text = "Auto Library Code",
Default = false,
})
AutoBox:AddToggle('BruteForceLibCode',{
Text = "Bruteforce Library Code",
Default = false,
})
AutoBox:AddToggle('AutoHeartbeat',{
Text = "Auto Heartbeat Minigame",
Default = false
})
local function Breaker(part)
local label = part:WaitForChild("SurfaceGui"):WaitForChild("Frame"):WaitForChild("Code")
local function run()
task.wait(0.05)
if not (Toggles.AutoBreaker and Toggles.AutoBreaker.Value) then return end
local target = tonumber(label.Text)
if target then
for _, v in part:GetChildren() do
if v.Name == "BreakerSwitch" and v:GetAttribute("ID") == target then
local trans = part:WaitForChild("SurfaceGui"):WaitForChild("Frame"):WaitForChild("Code"):WaitForChild("Frame").BackgroundTransparency
local pc = v:FindFirstChild("PrismaticConstraint")
local light = v:FindFirstChild("Light")
local sound = v:FindFirstChild("Sound")
if trans == 0 then
if v:GetAttribute("Enabled") then return end
v:SetAttribute("Enabled", true)
if pc then pc.TargetPosition = -0.2 end
if light then
light.Material = Enum.Material.Neon
local spark = light:FindFirstChild("Spark", true)
if spark then spark:Emit(1) end
end
if sound then sound:Play() end
elseif trans == 1 then
if not v:GetAttribute("Enabled") then return end
v:SetAttribute("Enabled", false)
if pc then pc.TargetPosition = 0.2 end
if light then light.Material = Enum.Material.Glass end
if sound then sound:Play() end
end
break
end
end
end
end
label:GetPropertyChangedSignal("Text"):Connect(run)
run()
end
AutoBox:AddDropdown("BreakerMode", {
	Text = "Breaker Mode",
	Values = { "Legit", "Exploit" },
	Default = "Legit",
})

AutoBox:AddToggle("AutoBreaker", {
	Text = "Auto Breaker Box",
	Default = false,
	Tooltip = "Hoàn thành hộp cầu chì theo Methods:Hợp lệ:Khai thác Hian lận",
	Callback = function(Value)
		if not Value then return end
		task.spawn(function()
			local cachedBreaker, lastSeenCode = nil, nil
			local roundSeen, tracked = {}, {}
			while Toggles.AutoBreaker and Toggles.AutoBreaker.Value do
				local mode = Options.BreakerMode and Options.BreakerMode.Value or "Legit"
				local rooms = workspace:FindFirstChild("CurrentRooms")
				local roomNum = tonumber(LocalPlayer:GetAttribute("CurrentRoom"))
				if not rooms or (roomNum ~= 50 and roomNum ~= 100) then
					task.wait(0.5)
					continue
				end
				local room = rooms:FindFirstChild(tostring(roomNum))
				if not cachedBreaker or not cachedBreaker.Parent then
					cachedBreaker = room and room:FindFirstChild("ElevatorBreaker", true)
				end
				if mode == "Exploit" and cachedBreaker then
					Breaker(cachedBreaker)
					task.wait(0.15)
					continue
				end
				-- LEGIT: SurfaceGui Code
				if cachedBreaker then
					local gui = cachedBreaker:FindFirstChildWhichIsA("SurfaceGui", true)
					local codeLabel = gui and (gui:FindFirstChild("Code", true) or gui:FindFirstChild("TextLabel", true))
					local currentText = codeLabel and (codeLabel.Text or codeLabel:FindFirstChild("Text") and codeLabel.Text)
					if typeof(currentText) == "string" and currentText ~= lastSeenCode then
						lastSeenCode = currentText
						local num = tonumber(currentText)
						if num and num >= 1 and num <= 10 then
							roundSeen[num] = true
							tracked[num] = true
							-- bật switch ID = num (FireServer + local visual)
							pcall(function()
								for _, sw in ipairs(cachedBreaker:GetDescendants()) do
									if sw.Name == "BreakerSwitch" and sw:GetAttribute("ID") == num then
										local re = sw:FindFirstChildWhichIsA("RemoteEvent", true)
										if re then re:FireServer(num, true) end
										local cd = sw:FindFirstChildWhichIsA("ClickDetector", true)
										if cd and fireclickdetector then fireclickdetector(cd) end
										local pr = sw:FindFirstChildWhichIsA("ProximityPrompt", true)
										if pr and (Firepp or fireproximityprompt) then
											(Firepp or fireproximityprompt)(pr)
										end
									end
								end
							end)
						elseif currentText:find("??") then
							for i = 1, 10 do
								if not roundSeen[i] then
									-- missingNumber = i
									pcall(function()
										for _, sw in ipairs(cachedBreaker:GetDescendants()) do
											if sw.Name == "BreakerSwitch" and sw:GetAttribute("ID") == i then
												local re = sw:FindFirstChildWhichIsA("RemoteEvent", true)
												if re then re:FireServer(i, true) end
											end
										end
									end)
									break
								end
							end
						elseif currentText:find("POWER ON") or currentText == "..." then
							table.clear(roundSeen)
							table.clear(tracked)
						end
					end
				end
				task.wait(0.08)
			end
		end)
	end,
})
local AutoElevConn = nil
AutoBox:AddToggle("AutoElevatorBreaker", {
	Text = "Auto Elevator Breaker",
	Default = false,
	Tooltip = "Tự động lên thang máy khi Làm hộp Cầu chỉ-Hỗ Trợ Đến thang máy nhanh hơn",
	Callback = function(Value)
		if AutoElevConn then task.cancel(AutoElevConn) AutoElevConn = nil end
		if not Value then return end
		AutoElevConn = task.spawn(function()
			if not (Toggles.AutoBreaker and Toggles.AutoBreaker.Value) then
				if Notify then Notify("Bật Auto Breaker Box trước!", 3) end
				Toggles.AutoElevatorBreaker:SetValue(false)
				return
			end
			local savedDmg = Toggles.AutoDamageFigure and Toggles.AutoDamageFigure.Value
			if savedDmg then Toggles.AutoDamageFigure:SetValue(false) end
			local tries = 0
			while Toggles.AutoElevatorBreaker and Toggles.AutoElevatorBreaker.Value and tries < 15 do
				local rooms = workspace:FindFirstChild("CurrentRooms")
				local roomNum = tonumber(LocalPlayer:GetAttribute("CurrentRoom"))
				local room = rooms and rooms:FindFirstChild(tostring(roomNum or 100))
				local elev = room and (room:FindFirstChild("Elevator", true) or room:FindFirstChild("ElevatorDoor", true))
				local part = elev and (elev:IsA("BasePart") and elev or elev:FindFirstChildWhichIsA("BasePart"))
				local char = LocalPlayer.Character
				if part and char then
					char:PivotTo(part.CFrame * CFrame.new(0, 2, 0))
					local r = char:FindFirstChild("HumanoidRootPart")
					if r and (r.Position - part.Position).Magnitude < 10 then
						if Notify then Notify("Auto Elevator: đã lên!", 3) end
						break
					end
				end
				tries += 1
				task.wait(0.12)
			end
			if tries >= 15 and Notify then
				Notify("Auto Elevator Breaker: thất bại!", 4)
				Toggles.AutoElevatorBreaker:SetValue(false)
			end
			if savedDmg and Toggles.AutoDamageFigure then
				Toggles.AutoDamageFigure:SetValue(true)
			end
		end)
	end,
})
local OldFogEnd
LightingBox:AddToggle('NoFog',{
Text = "No Fog",
Default = false,
Tooltip = "Xoá Sương Mù Game",
Callback = function(Value)
if not Value then
for _, v in pairs(Lighting:GetChildren()) do
if v:IsA("Atmosphere") then
v.Density = 0.94
end
end
end
if Value then
OldFogEnd = Lighting.FogEnd
else
if OldFogEnd then
Lighting.FogEnd = OldFogEnd
OldFogEnd = nil
end
end
end
})
LightingBox:AddToggle('FullBright',{
Text = "Fullbright",
Default = false,
Tooltip = "Make you see in darkness",
Callback = function(Value)
if not Value then
Lighting.Ambient = Color3.fromRGB(0, 0, 0)
Lighting.GlobalShadows = true
for _, v in pairs(workspace.CurrentRooms:GetChildren()) do
v:SetAttribute("Ambient", v:GetAttribute("OldAmbient"))
end
end
end
})
for _, v in pairs(workspace.CurrentRooms:GetDescendants()) do
    if HidingPlaces[v.Name] then
        table.insert(Closets, v)
    end
	end
local SuperFpsCache = { effects = {}, parts = {} }

local function LeafApplySuperSmooth(on)
	local lgt = Lighting
	for _, eff in ipairs(lgt:GetChildren()) do
		if eff:IsA("DepthOfFieldEffect") or eff:IsA("SunRaysEffect") or eff:IsA("BloomEffect")
			or eff:IsA("ColorCorrectionEffect") or eff:IsA("BlurEffect") then
			if on then
				if SuperFpsCache.effects[eff] == nil then SuperFpsCache.effects[eff] = eff.Enabled end
				eff.Enabled = false
			else
				if SuperFpsCache.effects[eff] ~= nil then eff.Enabled = SuperFpsCache.effects[eff] end
			end
		end
	end
	local function opt(p)
		if not p:IsA("BasePart") then return end
		if on then
			if not SuperFpsCache.parts[p] then
				SuperFpsCache.parts[p] = { Material = p.Material, CastShadow = p.CastShadow, Reflectance = p.Reflectance }
			end
			p.Material = Enum.Material.Plastic
			p.CastShadow = false
			p.Reflectance = 0
		else
			local o = SuperFpsCache.parts[p]
			if o then
				p.Material = o.Material
				p.CastShadow = o.CastShadow
				p.Reflectance = o.Reflectance
			end
		end
	end
	if on then
		local cr = workspace:FindFirstChild("CurrentRooms")
		if cr then
			for _, room in ipairs(cr:GetChildren()) do
				for _, d in ipairs(room:GetDescendants()) do opt(d) end
			end
		end
	else
		for p, o in pairs(SuperFpsCache.parts) do
			if p and p.Parent then
				p.Material = o.Material
				p.CastShadow = o.CastShadow
				p.Reflectance = o.Reflectance
			end
		end
		table.clear(SuperFpsCache.parts)
	end
end

LightingBox:AddToggle("SuperSmoothGraphics", {
	Text = "Super Smooth Graphics",
	Default = false,
	Tooltip = "Giảm Đồ Hoạ Triệt Để game Super FPS",
	Callback = function(Value)
		if Value and Toggles.AntiLag and Toggles.AntiLag.Value then
			Toggles.AntiLag:SetValue(false)
		end
		LeafApplySuperSmooth(Value)
	end,
})
task.defer(function()
	task.wait(0.4)
	pcall(function()
		local t = Toggles.SuperSmoothGraphics
		if not t then return end
		local lbl = t.TextLabel or (t.Object and t.Object:FindFirstChildWhichIsA("TextLabel", true))
		if lbl then
			lbl.RichText = true
			lbl.TextSize = (lbl.TextSize or 14) - 1
			lbl.Text = '<font color="rgb(50,205,50)">Super Smooth Graphics</font>'
		end
	end)
end)
ESPHooks = {}
task.spawn(function()
local DoorColor         = Color3.fromRGB(120, 255, 120)
local ItemsColor        = Color3.fromRGB(255, 80, 200)
local HidingPlaceColor  = Color3.fromRGB(255, 255, 255)
local LeverColor        = Color3.fromRGB(150, 150, 150)
local BookColor         = Color3.fromRGB(0, 50, 180)
local BreakerColor      = Color3.fromRGB(0, 50, 180)
local GoldColor         = Color3.fromRGB(255, 255, 0)
local LadderColor       = Color3.fromRGB(0, 191, 255)
local FuseColor         = Color3.fromRGB(255, 170, 0)
local EntityColor       = Color3.new(1, 0, 0)
local DoorActiveESP = {}
local DoorRoomCache = {}
local DoorStringCache = {}
local function RemoveDoorESP(part)
if part and DoorActiveESP[part] then
DoorActiveESP[part] = nil
ESPLibrary:RemoveESP(part)
end
end
local function AddDoorESP(part, txt, color, roomNum)
if not part then return end
local data = DoorActiveESP[part]
if data and data.text == txt then return end
if data then ESPLibrary:RemoveESP(part) end
DoorActiveESP[part] = { text = txt, room = roomNum }
if roomNum then
local bucket = DoorRoomCache[roomNum]
if not bucket then bucket = {} DoorRoomCache[roomNum] = bucket end
table.insert(bucket, part)
end
AddESP(part, txt, color)
end
local function CleanOldDoorRooms(currentRoomNum)
currentRoomNum = tonumber(currentRoomNum) or 0
for roomNum, parts in pairs(DoorRoomCache) do
if roomNum < currentRoomNum or roomNum > (currentRoomNum + 1) then
for i = 1, #parts do RemoveDoorESP(parts[i]) end
DoorRoomCache[roomNum] = nil
end
end
end
local function ClearAllDoorESP()
for part in pairs(DoorActiveESP) do
ESPLibrary:RemoveESP(part)
end
table.clear(DoorActiveESP)
table.clear(DoorRoomCache)
table.clear(DoorStringCache)
end
local function ProcessRoomDoors(roomFolder, roomNum)
if not roomFolder then return end
local doorModel = roomFolder:FindFirstChild("Door")
if doorModel then
local doorPart = doorModel:FindFirstChild("Door")
if doorPart then
local roomID = doorModel:GetAttribute("RoomID") or doorPart:GetAttribute("RoomID") or tostring(roomNum)
local cached = DoorStringCache[roomID]
if not cached then
cached = "Door " .. tostring(roomID)
DoorStringCache[roomID] = cached
end
AddDoorESP(doorPart, cached, DoorColor, roomNum)
local boards = doorPart:FindFirstChild("CrossBoards")
if boards then AddDoorESP(boards, "", DoorColor, roomNum) end
end
end
for _, v in ipairs(roomFolder:GetDescendants()) do
if v.Name == "KeyObtain" then
AddDoorESP(v, "Key", DoorColor, roomNum)
elseif v.Name == "ElectrialKeyObtain" then
AddDoorESP(v, "Electrical Key", DoorColor, roomNum)
end
end
end
local function UpdateDoorESP()
if not (Toggles.Door and Toggles.Door.Value) then return end
local currentRoomNum = tonumber(LocalPlayer:GetAttribute("CurrentRoom")) or 0
CleanOldDoorRooms(currentRoomNum)
local rooms = workspace:FindFirstChild("CurrentRooms")
if not rooms then return end
ProcessRoomDoors(rooms:FindFirstChild(tostring(currentRoomNum)), currentRoomNum)
ProcessRoomDoors(rooms:FindFirstChild(tostring(currentRoomNum + 1)), currentRoomNum + 1)
end
local ObjectiveActiveESP = {}
local ObjectiveRoomCache = {}
local ObjectiveStringCache = {}
local function RemoveObjectiveESP(part)
if part and ObjectiveActiveESP[part] then
ObjectiveActiveESP[part] = nil
ESPLibrary:RemoveESP(part)
end
end
local function AddObjectiveESP(part, txt, color, roomNum)
if not part then return end
local data = ObjectiveActiveESP[part]
if data and data.text == txt then return end
if data then ESPLibrary:RemoveESP(part) end
ObjectiveActiveESP[part] = { text = txt, room = roomNum }
if roomNum then
local bucket = ObjectiveRoomCache[roomNum]
if not bucket then bucket = {} ObjectiveRoomCache[roomNum] = bucket end
table.insert(bucket, part)
end
AddESP(part, txt, color)
end
local function CleanOldObjectiveRooms(currentRoomNum)
currentRoomNum = tonumber(currentRoomNum) or 0
for roomNum, parts in pairs(ObjectiveRoomCache) do
if roomNum < currentRoomNum or roomNum > (currentRoomNum + 1) then
for i = 1, #parts do RemoveObjectiveESP(parts[i]) end
ObjectiveRoomCache[roomNum] = nil
end
end
end
local function ClearAllObjectiveESP()
for part in pairs(ObjectiveActiveESP) do
ESPLibrary:RemoveESP(part)
end
table.clear(ObjectiveActiveESP)
table.clear(ObjectiveRoomCache)
table.clear(ObjectiveStringCache)
end
local function ProcessRoomObjectives(roomFolder, roomNum)
if not roomFolder then return end
for _, v in ipairs(roomFolder:GetDescendants()) do
local itemName = Items[v.Name]
if itemName then
local cached = ObjectiveStringCache[itemName]
if not cached then
cached = itemName
ObjectiveStringCache[itemName] = cached
end
AddObjectiveESP(v, cached, ItemsColor, roomNum)
elseif v.Name == "MinesAnchor" then
local sign = v:FindFirstChild("Sign")
local label = sign and sign:FindFirstChild("TextLabel")
local text = label and label.Text or ""
local key = "Anchor " .. text
local cached = ObjectiveStringCache[key]
if not cached then
cached = key
ObjectiveStringCache[key] = cached
end
AddObjectiveESP(v, cached, ItemsColor, roomNum)
end
end
end
local function UpdateObjectiveESP()
if not (Toggles.Objective and Toggles.Objective.Value) then return end
local currentRoomNum = tonumber(LocalPlayer:GetAttribute("CurrentRoom")) or 0
CleanOldObjectiveRooms(currentRoomNum)
local rooms = workspace:FindFirstChild("CurrentRooms")
if not rooms then return end
ProcessRoomObjectives(rooms:FindFirstChild(tostring(currentRoomNum)), currentRoomNum)
ProcessRoomObjectives(rooms:FindFirstChild(tostring(currentRoomNum + 1)), currentRoomNum + 1)
end
local HidingPlaceActiveESP = {}
local HidingPlaceRoomCache = {}
local HidingPlaceStringCache = {}
local function RemoveHidingPlaceESP(part)
if part and HidingPlaceActiveESP[part] then
HidingPlaceActiveESP[part] = nil
ESPLibrary:RemoveESP(part)
end
end
local function AddHidingPlaceESP(part, txt, color, roomNum)
if not part then return end
local data = HidingPlaceActiveESP[part]
if data and data.text == txt then return end
if data then ESPLibrary:RemoveESP(part) end
HidingPlaceActiveESP[part] = { text = txt, room = roomNum }
if roomNum then
local bucket = HidingPlaceRoomCache[roomNum]
if not bucket then bucket = {} HidingPlaceRoomCache[roomNum] = bucket end
table.insert(bucket, part)
end
AddESP(part, txt, color)
end
local function CleanOldHidingPlaceRooms(currentRoomNum)
currentRoomNum = tonumber(currentRoomNum) or 0
for roomNum, parts in pairs(HidingPlaceRoomCache) do
if roomNum < currentRoomNum or roomNum > (currentRoomNum + 1) then
for i = 1, #parts do RemoveHidingPlaceESP(parts[i]) end
HidingPlaceRoomCache[roomNum] = nil
end
end
end
local function ClearAllHidingPlaceESP()
for part in pairs(HidingPlaceActiveESP) do
ESPLibrary:RemoveESP(part)
end
table.clear(HidingPlaceActiveESP)
table.clear(HidingPlaceRoomCache)
table.clear(HidingPlaceStringCache)
end
local function ProcessRoomHidingPlaces(roomFolder, roomNum)
if not roomFolder then return end
for _, v in ipairs(roomFolder:GetDescendants()) do
local name = HidingPlaces[v.Name]
if name then
local cached = HidingPlaceStringCache[name]
if not cached then
cached = name
HidingPlaceStringCache[name] = cached
end
AddHidingPlaceESP(v, cached, HidingPlaceColor, roomNum)
end
end
end
local function UpdateHidingPlaceESP()
if not (Toggles.HidingPlace and Toggles.HidingPlace.Value) then return end
local currentRoomNum = tonumber(LocalPlayer:GetAttribute("CurrentRoom")) or 0
CleanOldHidingPlaceRooms(currentRoomNum)
local rooms = workspace:FindFirstChild("CurrentRooms")
if not rooms then return end
ProcessRoomHidingPlaces(rooms:FindFirstChild(tostring(currentRoomNum)), currentRoomNum)
ProcessRoomHidingPlaces(rooms:FindFirstChild(tostring(currentRoomNum + 1)), currentRoomNum + 1)
end
local GateLeverActiveESP = {}
local GateLeverRoomCache = {}
local GateLeverStringCache = {}
local function RemoveGateLeverESP(part)
if part and GateLeverActiveESP[part] then
GateLeverActiveESP[part] = nil
ESPLibrary:RemoveESP(part)
end
end
local function AddGateLeverESP(part, txt, color, roomNum)
if not part then return end
local data = GateLeverActiveESP[part]
if data and data.text == txt then return end
if data then ESPLibrary:RemoveESP(part) end
GateLeverActiveESP[part] = { text = txt, room = roomNum }
if roomNum then
local bucket = GateLeverRoomCache[roomNum]
if not bucket then bucket = {} GateLeverRoomCache[roomNum] = bucket end
table.insert(bucket, part)
end
AddESP(part, txt, color)
end
local function CleanOldGateLeverRooms(currentRoomNum)
currentRoomNum = tonumber(currentRoomNum) or 0
for roomNum, parts in pairs(GateLeverRoomCache) do
if roomNum < currentRoomNum or roomNum > (currentRoomNum + 1) then
for i = 1, #parts do RemoveGateLeverESP(parts[i]) end
GateLeverRoomCache[roomNum] = nil
end
end
end
local function ClearAllGateLeverESP()
for part in pairs(GateLeverActiveESP) do
ESPLibrary:RemoveESP(part)
end
table.clear(GateLeverActiveESP)
table.clear(GateLeverRoomCache)
table.clear(GateLeverStringCache)
end
local function ProcessRoomGateLevers(roomFolder, roomNum)
if not roomFolder then return end
local cached = GateLeverStringCache["Lever"]
if not cached then
cached = "Gate Lever"
GateLeverStringCache["Lever"] = cached
end
for _, v in ipairs(roomFolder:GetDescendants()) do
if v.Name == "LeverForGate" then
AddGateLeverESP(v, cached, LeverColor, roomNum)
end
end
end
local function UpdateGateLeverESP()
if not (Toggles.GateLever and Toggles.GateLever.Value) then return end
local currentRoomNum = tonumber(LocalPlayer:GetAttribute("CurrentRoom")) or 0
CleanOldGateLeverRooms(currentRoomNum)
local rooms = workspace:FindFirstChild("CurrentRooms")
if not rooms then return end
ProcessRoomGateLevers(rooms:FindFirstChild(tostring(currentRoomNum)), currentRoomNum)
ProcessRoomGateLevers(rooms:FindFirstChild(tostring(currentRoomNum + 1)), currentRoomNum + 1)
end
local BookActiveESP = {}
local BookRoomCache = {}
local BookStringCache = {}
local function RemoveBookESP(part)
if part and BookActiveESP[part] then
BookActiveESP[part] = nil
ESPLibrary:RemoveESP(part)
end
end
local function AddBookESP(part, txt, color, roomNum)
if not part then return end
local data = BookActiveESP[part]
if data and data.text == txt then return end
if data then ESPLibrary:RemoveESP(part) end
BookActiveESP[part] = { text = txt, room = roomNum }
if roomNum then
local bucket = BookRoomCache[roomNum]
if not bucket then bucket = {} BookRoomCache[roomNum] = bucket end
table.insert(bucket, part)
end
AddESP(part, txt, color)
end
local function CleanOldBookRooms(currentRoomNum)
currentRoomNum = tonumber(currentRoomNum) or 0
for roomNum, parts in pairs(BookRoomCache) do
if roomNum < currentRoomNum or roomNum > (currentRoomNum + 1) then
for i = 1, #parts do RemoveBookESP(parts[i]) end
BookRoomCache[roomNum] = nil
end
end
end
local function ClearAllBookESP()
for part in pairs(BookActiveESP) do
ESPLibrary:RemoveESP(part)
end
table.clear(BookActiveESP)
table.clear(BookRoomCache)
table.clear(BookStringCache)
end
local function ProcessRoomBooks(roomFolder, roomNum)
if not roomFolder then return end
if (tonumber(roomNum) or 0) ~= 50 then return end
local cached = BookStringCache["Book"]
if not cached then
cached = "Library Book"
BookStringCache["Book"] = cached
end
for _, v in ipairs(roomFolder:GetDescendants()) do
if v.Name == "LiveHintBook" then
AddBookESP(v, cached, BookColor, roomNum)
end
end
end
local function UpdateBookESP()
if not (Toggles.Books and Toggles.Books.Value) then return end
local currentRoomNum = tonumber(LocalPlayer:GetAttribute("CurrentRoom")) or 0
CleanOldBookRooms(currentRoomNum)
local rooms = workspace:FindFirstChild("CurrentRooms")
if not rooms then return end
ProcessRoomBooks(rooms:FindFirstChild(tostring(currentRoomNum)), currentRoomNum)
ProcessRoomBooks(rooms:FindFirstChild(tostring(currentRoomNum + 1)), currentRoomNum + 1)
end
local BreakerActiveESP = {}
local BreakerRoomCache = {}
local BreakerStringCache = {}
local function RemoveBreakerESP(part)
if part and BreakerActiveESP[part] then
BreakerActiveESP[part] = nil
ESPLibrary:RemoveESP(part)
end
end
local function AddBreakerESP(part, txt, color, roomNum)
if not part then return end
local data = BreakerActiveESP[part]
if data and data.text == txt then return end
if data then ESPLibrary:RemoveESP(part) end
BreakerActiveESP[part] = { text = txt, room = roomNum }
if roomNum then
local bucket = BreakerRoomCache[roomNum]
if not bucket then bucket = {} BreakerRoomCache[roomNum] = bucket end
table.insert(bucket, part)
end
AddESP(part, txt, color)
end
local function CleanOldBreakerRooms(currentRoomNum)
currentRoomNum = tonumber(currentRoomNum) or 0
for roomNum, parts in pairs(BreakerRoomCache) do
if roomNum < currentRoomNum or roomNum > (currentRoomNum + 1) then
for i = 1, #parts do RemoveBreakerESP(parts[i]) end
BreakerRoomCache[roomNum] = nil
end
end
end
local function ClearAllBreakerESP()
for part in pairs(BreakerActiveESP) do
ESPLibrary:RemoveESP(part)
end
table.clear(BreakerActiveESP)
table.clear(BreakerRoomCache)
table.clear(BreakerStringCache)
end
local function ProcessRoomBreakers(roomFolder, roomNum)
if not roomFolder then return end
if (tonumber(roomNum) or 0) ~= 100 then return end
local cached = BreakerStringCache["Breaker"]
if not cached then
cached = "Breaker"
BreakerStringCache["Breaker"] = cached
end
for _, v in ipairs(roomFolder:GetDescendants()) do
if v.Name == "LiveBreakerPolePickup" then
AddBreakerESP(v, cached, BreakerColor, roomNum)
end
end
end
local function UpdateBreakerESP()
if not (Toggles.Breakers and Toggles.Breakers.Value) then return end
local currentRoomNum = tonumber(LocalPlayer:GetAttribute("CurrentRoom")) or 0
CleanOldBreakerRooms(currentRoomNum)
local rooms = workspace:FindFirstChild("CurrentRooms")
if not rooms then return end
ProcessRoomBreakers(rooms:FindFirstChild(tostring(currentRoomNum)), currentRoomNum)
ProcessRoomBreakers(rooms:FindFirstChild(tostring(currentRoomNum + 1)), currentRoomNum + 1)
end
local GoldActiveESP = {}
local GoldRoomCache = {}
local GoldStringCache = {}
local function RemoveGoldESP(part)
if part and GoldActiveESP[part] then
GoldActiveESP[part] = nil
ESPLibrary:RemoveESP(part)
end
end
local function AddGoldESP(part, txt, color, roomNum)
if not part then return end
local data = GoldActiveESP[part]
if data and data.text == txt then return end
if data then ESPLibrary:RemoveESP(part) end
GoldActiveESP[part] = { text = txt, room = roomNum }
if roomNum then
local bucket = GoldRoomCache[roomNum]
if not bucket then bucket = {} GoldRoomCache[roomNum] = bucket end
table.insert(bucket, part)
end
AddESP(part, txt, color)
end
local function CleanOldGoldRooms(currentRoomNum)
currentRoomNum = tonumber(currentRoomNum) or 0
for roomNum, parts in pairs(GoldRoomCache) do
if roomNum < currentRoomNum or roomNum > (currentRoomNum + 1) then
for i = 1, #parts do RemoveGoldESP(parts[i]) end
GoldRoomCache[roomNum] = nil
end
end
end
local function ClearAllGoldESP()
for part in pairs(GoldActiveESP) do
ESPLibrary:RemoveESP(part)
end
table.clear(GoldActiveESP)
table.clear(GoldRoomCache)
table.clear(GoldStringCache)
end
local function ProcessRoomGold(roomFolder, roomNum)
if not roomFolder then return end
for _, v in ipairs(roomFolder:GetDescendants()) do
if v.Name == "GoldPile" then
local value = tonumber(v:GetAttribute("GoldValue")) or 0
local cached = GoldStringCache[value]
if not cached then
cached = "Gold " .. tostring(value)
GoldStringCache[value] = cached
end
AddGoldESP(v, cached, GoldColor, roomNum)
end
end
end
local function UpdateGoldESP()
if not (Toggles.Gold and Toggles.Gold.Value) then return end
local currentRoomNum = tonumber(LocalPlayer:GetAttribute("CurrentRoom")) or 0
CleanOldGoldRooms(currentRoomNum)
local rooms = workspace:FindFirstChild("CurrentRooms")
if not rooms then return end
ProcessRoomGold(rooms:FindFirstChild(tostring(currentRoomNum)), currentRoomNum)
ProcessRoomGold(rooms:FindFirstChild(tostring(currentRoomNum + 1)), currentRoomNum + 1)
end
local LadderActiveESP = {}
local LadderRoomCache = {}
local LadderStringCache = {}
local function RemoveLadderESP(part)
if part and LadderActiveESP[part] then
LadderActiveESP[part] = nil
ESPLibrary:RemoveESP(part)
end
end
local function AddLadderESP(part, txt, color, roomNum)
if not part then return end
local data = LadderActiveESP[part]
if data and data.text == txt then return end
if data then ESPLibrary:RemoveESP(part) end
LadderActiveESP[part] = { text = txt, room = roomNum }
if roomNum then
local bucket = LadderRoomCache[roomNum]
if not bucket then bucket = {} LadderRoomCache[roomNum] = bucket end
table.insert(bucket, part)
end
AddESP(part, txt, color)
end
local function CleanOldLadderRooms(currentRoomNum)
currentRoomNum = tonumber(currentRoomNum) or 0
for roomNum, parts in pairs(LadderRoomCache) do
if roomNum < currentRoomNum or roomNum > (currentRoomNum + 1) then
for i = 1, #parts do RemoveLadderESP(parts[i]) end
LadderRoomCache[roomNum] = nil
end
end
end
local function ClearAllLadderESP()
for part in pairs(LadderActiveESP) do
ESPLibrary:RemoveESP(part)
end
table.clear(LadderActiveESP)
table.clear(LadderRoomCache)
table.clear(LadderStringCache)
end
local function ProcessRoomLadders(roomFolder, roomNum)
if not roomFolder then return end
local cached = LadderStringCache["Ladder"]
if not cached then
cached = "Ladder"
LadderStringCache["Ladder"] = cached
end
for _, v in ipairs(roomFolder:GetDescendants()) do
if v.Name == "Ladder" then
AddLadderESP(v, cached, LadderColor, roomNum)
end
end
end
local function UpdateLadderESP()
if not (Toggles.Ladder and Toggles.Ladder.Value) then return end
local currentRoomNum = tonumber(LocalPlayer:GetAttribute("CurrentRoom")) or 0
CleanOldLadderRooms(currentRoomNum)
local rooms = workspace:FindFirstChild("CurrentRooms")
if not rooms then return end
ProcessRoomLadders(rooms:FindFirstChild(tostring(currentRoomNum)), currentRoomNum)
ProcessRoomLadders(rooms:FindFirstChild(tostring(currentRoomNum + 1)), currentRoomNum + 1)
end
local FuseActiveESP = {}
local FuseRoomCache = {}
local FuseStringCache = {}
local function RemoveFuseESP(part)
if part and FuseActiveESP[part] then
FuseActiveESP[part] = nil
ESPLibrary:RemoveESP(part)
end
end
local function AddFuseESP(part, txt, color, roomNum)
if not part then return end
local data = FuseActiveESP[part]
if data and data.text == txt then return end
if data then ESPLibrary:RemoveESP(part) end
FuseActiveESP[part] = { text = txt, room = roomNum }
if roomNum then
local bucket = FuseRoomCache[roomNum]
if not bucket then bucket = {} FuseRoomCache[roomNum] = bucket end
table.insert(bucket, part)
end
AddESP(part, txt, color)
end
local function CleanOldFuseRooms(currentRoomNum)
currentRoomNum = tonumber(currentRoomNum) or 0
for roomNum, parts in pairs(FuseRoomCache) do
if roomNum < currentRoomNum or roomNum > (currentRoomNum + 1) then
for i = 1, #parts do RemoveFuseESP(parts[i]) end
FuseRoomCache[roomNum] = nil
end
end
end
local function ClearAllFuseESP()
for part in pairs(FuseActiveESP) do
ESPLibrary:RemoveESP(part)
end
table.clear(FuseActiveESP)
table.clear(FuseRoomCache)
table.clear(FuseStringCache)
end
local function ProcessRoomFuses(roomFolder, roomNum)
if not roomFolder then return end
for _, v in ipairs(roomFolder:GetDescendants()) do
local n = v.Name
if n == "FuseObtain" then
AddFuseESP(v, "Fuse", FuseColor, roomNum)
elseif n == "MinesGenerator" then
AddFuseESP(v, "Generator", FuseColor, roomNum)
elseif n == "MinesGateButton" then
AddFuseESP(v, "Gate Button", FuseColor, roomNum)
end
end
end
local function UpdateFuseESP()
if not (Toggles.Fuse and Toggles.Fuse.Value) then return end
local currentRoomNum = tonumber(LocalPlayer:GetAttribute("CurrentRoom")) or 0
CleanOldFuseRooms(currentRoomNum)
local rooms = workspace:FindFirstChild("CurrentRooms")
if not rooms then return end
ProcessRoomFuses(rooms:FindFirstChild(tostring(currentRoomNum)), currentRoomNum)
ProcessRoomFuses(rooms:FindFirstChild(tostring(currentRoomNum + 1)), currentRoomNum + 1)
end
local EntityNear = {
["Snare"] = "Snare",
["MandrakeLive"] = "Man Drake",
["Mandrake"] = "Man Drake",
["JeffTheKiller"] = "Jeff",
["Eyes"] = "Eyes",
["Lookman"] = "Eyes",
["BackdoorLookman"] = "Lookman",
}
local EntityCurrent = {
["FigureRig"] = "Figure",
["FigureRagdoll"] = "Figure",
["Groundskeeper"] = "Ground Keeper",
["LiveEntityBramble"] = "Bramble",
}
local EntityGlobal = {
["RushMoving"] = "Rush",
["AmbushMoving"] = "Ambush",
["A60"] = "A-60",
["A120"] = "A-120",
["GlitchRush"] = "Glitch Rush",
["GlitchAmbush"] = "Glitch Ambush",
["BackdoorRush"] = "Blitz",
}
local EntityRoom150 = {
["GrumbleRig"] = "Grumble",
}
local EntityAll = {}
for k, v in pairs(EntityNear) do EntityAll[k] = v end
for k, v in pairs(EntityCurrent) do EntityAll[k] = v end
for k, v in pairs(EntityGlobal) do EntityAll[k] = v end
for k, v in pairs(EntityRoom150) do EntityAll[k] = v end
EntityAll["DoorFake"] = "Dupe"
EntityAll["GiggleCeiling"] = "Giggle"
local EntityActiveESP = {}
local EntityRoomCache = {}
local EntityStringCache = {}
local function PrepareEntity(part)
if not part then return false end
if part:IsA("Model") then
if not part.PrimaryPart then
local base = part:FindFirstChildWhichIsA("BasePart")
if not base then return false end
part.PrimaryPart = base
end
pcall(function() part.PrimaryPart.Transparency = 0.99 end)
if not part:FindFirstChildOfClass("Humanoid") then
Instance.new("Humanoid", part)
end
end
if part.Name == "FigureRig" or part.Name == "FigureRagdoll" then
local root = part:FindFirstChild("Root")
if root then root.Size = Vector3.new(0.001, 0.001, 0.001) end
end
return true
end
local function RemoveEntityESP(part)
if part and EntityActiveESP[part] then
EntityActiveESP[part] = nil
ESPLibrary:RemoveESP(part)
end
end
local function AddEntityESP(part, txt, color, roomNum)
if not part then return end
local data = EntityActiveESP[part]
if data and data.text == txt then return end
if data then ESPLibrary:RemoveESP(part) end
if not PrepareEntity(part) then return end
local cached = EntityStringCache[txt]
if not cached then
cached = txt
EntityStringCache[txt] = cached
end
EntityActiveESP[part] = { text = cached, room = roomNum }
if roomNum then
local bucket = EntityRoomCache[roomNum]
if not bucket then bucket = {} EntityRoomCache[roomNum] = bucket end
table.insert(bucket, part)
end
AddESP(part, cached, color)
end
local function CleanOldEntityRooms(currentRoomNum)
currentRoomNum = tonumber(currentRoomNum) or 0
for roomNum, parts in pairs(EntityRoomCache) do
if roomNum < currentRoomNum or roomNum > (currentRoomNum + 1) then
for i = 1, #parts do RemoveEntityESP(parts[i]) end
EntityRoomCache[roomNum] = nil
end
end
end
local function ClearAllEntityESP()
for part in pairs(EntityActiveESP) do
ESPLibrary:RemoveESP(part)
end
table.clear(EntityActiveESP)
table.clear(EntityRoomCache)
table.clear(EntityStringCache)
end
local function ProcessRoomEntities(roomFolder, roomNum)
if not roomFolder then return end
roomNum = tonumber(roomNum) or 0
local currentRoomNum = tonumber(LocalPlayer:GetAttribute("CurrentRoom")) or 0
local isCurrent = (roomNum == currentRoomNum)
for _, v in ipairs(roomFolder:GetDescendants()) do
local n = v.Name
local label = EntityNear[n]
if label then
if n ~= "Snare" or v:FindFirstChild("Hitbox") then
AddEntityESP(v, label, EntityColor, roomNum)
end
elseif n == "DoorFake" then
if v.Parent and v.Parent.Name == "SideroomDupe" then
local fake = v:FindFirstChild("Door")
if fake then AddEntityESP(fake, "Dupe", EntityColor, roomNum) end
end
elseif n == "GiggleCeiling" then
if v:FindFirstChild("Hitbox") then
AddEntityESP(v, "Giggle", EntityColor, roomNum)
end
elseif isCurrent then
label = EntityCurrent[n]
if label then
AddEntityESP(v, label, EntityColor, roomNum)
elseif EntityRoom150[n] and currentRoomNum == 150 then
AddEntityESP(v, EntityRoom150[n], EntityColor, roomNum)
end
end
end
end
local function UpdateEntityESP()
if not (Toggles.Entity and Toggles.Entity.Value) then return end
local currentRoomNum = tonumber(LocalPlayer:GetAttribute("CurrentRoom")) or 0
for part in pairs(EntityActiveESP) do
if not part.Parent then RemoveEntityESP(part) end
end
CleanOldEntityRooms(currentRoomNum)
local rooms = workspace:FindFirstChild("CurrentRooms")
if rooms then
ProcessRoomEntities(rooms:FindFirstChild(tostring(currentRoomNum)), currentRoomNum)
ProcessRoomEntities(rooms:FindFirstChild(tostring(currentRoomNum + 1)), currentRoomNum + 1)
end
for _, v in ipairs(workspace:GetChildren()) do
local n = v.Name
local label = EntityGlobal[n]
if label then
AddEntityESP(v, label, EntityColor, nil)
else
label = EntityNear[n]
if label then
AddEntityESP(v, label, EntityColor, currentRoomNum)
end
end
end
end
local NotifiedEntities = {}
local NotifyNames = {
["RushMoving"] = "Rush",
["AmbushMoving"] = "Ambush",
["A60"] = "A-60",
["A120"] = "A-120",
["GlitchRush"] = "Glitch Rush",
["GlitchAmbush"] = "Glitch Ambush",
["Eyes"] = "Eyes",
["Lookman"] = "Eyes",
["BackdoorRush"] = "Blitz",
["BackdoorLookman"] = "Lookman",
["JeffTheKiller"] = "Jeff",
}
local NotifyOptionKey = {
["RushMoving"] = "Rush",
["AmbushMoving"] = "Ambush",
["A60"] = "A-60",
["A120"] = "A-120",
["GlitchRush"] = "GlitchRush",
["GlitchAmbush"] = "GlitchAmbush",
["Eyes"] = "Eyes",
["Lookman"] = "Eyes",
["BackdoorRush"] = "Blitz",
["BackdoorLookman"] = "Lookman",
["JeffTheKiller"] = "Jeff",
}
local function CheckAndNotifyEntity(entity)
if not entity then return end
if NotifiedEntities[entity] then return end
if not (Toggles.NotifySpawn and Toggles.NotifySpawn.Value) then return end
local key = NotifyOptionKey[entity.Name]
if not key then return end
local selected = Options.Notify and Options.Notify.Value
if type(selected) ~= "table" or not selected[key] then return end
NotifiedEntities[entity] = true
local con
con = entity.AncestryChanged:Connect(function(_, parent)
if not parent then
NotifiedEntities[entity] = nil
if con then con:Disconnect() con = nil end
end
end)
table.insert(Connections, con)
Notify(NotifyNames[entity.Name] .. " has Spawned", 5)
end
local function ScanNotifyEntities()
if not (Toggles.NotifySpawn and Toggles.NotifySpawn.Value) then return end
for _, v in ipairs(workspace:GetChildren()) do
if NotifyOptionKey[v.Name] then
CheckAndNotifyEntity(v)
end
end
end
local function UpdateAllESP()
UpdateDoorESP()
UpdateObjectiveESP()
UpdateHidingPlaceESP()
UpdateGateLeverESP()
UpdateBookESP()
UpdateBreakerESP()
UpdateGoldESP()
UpdateLadderESP()
UpdateFuseESP()
UpdateEntityESP()
end
local function ClearAllESP()
ClearAllDoorESP()
ClearAllObjectiveESP()
ClearAllHidingPlaceESP()
ClearAllGateLeverESP()
ClearAllBookESP()
ClearAllBreakerESP()
ClearAllGoldESP()
ClearAllLadderESP()
ClearAllFuseESP()
ClearAllEntityESP()
table.clear(NotifiedEntities)
end
ESPHooks.UpdateAll = UpdateAllESP
ESPHooks.ClearAll = ClearAllESP
ESPHooks.ScanNotify = ScanNotifyEntities
ESPHooks.CheckNotify = CheckAndNotifyEntity
ESPBox:AddToggle('Door', {
Text = "Door",
Default = false,
Callback = function(Value)
if Value then task.defer(UpdateDoorESP) else ClearAllDoorESP() end
end
}):AddColorPicker("ColorPicker2", {
Default = DoorColor,
Title = "Door ESP Color",
Callback = function(Value)
DoorColor = Value
if Toggles.Door and Toggles.Door.Value then
ClearAllDoorESP()
task.defer(UpdateDoorESP)
end
end,
})
ESPBox:AddToggle('Objective', {
Text = "Objective",
Default = false,
Callback = function(Value)
if Value then task.defer(UpdateObjectiveESP) else ClearAllObjectiveESP() end
end
}):AddColorPicker("ColorPicker3", {
Default = ItemsColor,
Title = "Objective ESP Color",
Callback = function(Value)
ItemsColor = Value
if Toggles.Objective and Toggles.Objective.Value then
ClearAllObjectiveESP()
task.defer(UpdateObjectiveESP)
end
end,
})
ESPBox:AddToggle('HidingPlace', {
Text = "Hiding Place",
Default = false,
Callback = function(Value)
if Value then task.defer(UpdateHidingPlaceESP) else ClearAllHidingPlaceESP() end
end
}):AddColorPicker("ColorPicker3", {
Default = HidingPlaceColor,
Title = "Hiding Place ESP Color",
Callback = function(Value)
HidingPlaceColor = Value
if Toggles.HidingPlace and Toggles.HidingPlace.Value then
ClearAllHidingPlaceESP()
task.defer(UpdateHidingPlaceESP)
end
end,
})
ESPBox:AddToggle('GateLever', {
Text = "Gate Lever",
Default = false,
Callback = function(Value)
if Value then task.defer(UpdateGateLeverESP) else ClearAllGateLeverESP() end
end
}):AddColorPicker("ColorPicker3", {
Default = LeverColor,
Title = "Gate Lever ESP Color",
Callback = function(Value)
LeverColor = Value
if Toggles.GateLever and Toggles.GateLever.Value then
ClearAllGateLeverESP()
task.defer(UpdateGateLeverESP)
end
end,
})
ESPBox:AddToggle('Books', {
Text = "Library Book",
Default = false,
Callback = function(Value)
if Value then task.defer(UpdateBookESP) else ClearAllBookESP() end
end
}):AddColorPicker("ColorPicker3", {
Default = BookColor,
Title = "Library ESP Color",
Callback = function(Value)
BookColor = Value
if Toggles.Books and Toggles.Books.Value then
ClearAllBookESP()
task.defer(UpdateBookESP)
end
end,
})
ESPBox:AddToggle('Breakers', {
Text = "Breaker",
Default = false,
Callback = function(Value)
if Value then task.defer(UpdateBreakerESP) else ClearAllBreakerESP() end
end
}):AddColorPicker("ColorPicker3", {
Default = BreakerColor,
Title = "Breaker ESP Color",
Callback = function(Value)
BreakerColor = Value
if Toggles.Breakers and Toggles.Breakers.Value then
ClearAllBreakerESP()
task.defer(UpdateBreakerESP)
end
end,
})
ESPBox:AddToggle('Gold', {
Text = "Gold",
Default = false,
Callback = function(Value)
if Value then task.defer(UpdateGoldESP) else ClearAllGoldESP() end
end
}):AddColorPicker("ColorPicker3", {
Default = GoldColor,
Title = "Gold ESP Color",
Callback = function(Value)
GoldColor = Value
if Toggles.Gold and Toggles.Gold.Value then
ClearAllGoldESP()
task.defer(UpdateGoldESP)
end
end,
})
ESPBox:AddToggle('Entity', {
Text = "Entity",
Default = false,
Callback = function(Value)
if Value then task.defer(UpdateEntityESP) else ClearAllEntityESP() end
end
}):AddColorPicker("ColorPicker3", {
Default = EntityColor,
Title = "Entity ESP Color",
Callback = function(Value)
EntityColor = Value
if Toggles.Entity and Toggles.Entity.Value then
ClearAllEntityESP()
task.defer(UpdateEntityESP)
end
end,
})
ESPBox:AddToggle('Ladder', {
Text = "Ladder",
Default = false,
Callback = function(Value)
if Value then task.defer(UpdateLadderESP) else ClearAllLadderESP() end
end
}):AddColorPicker("ColorPickerLadder", {
Default = LadderColor,
Title = "Ladder ESP Color",
Callback = function(Value)
LadderColor = Value
if Toggles.Ladder and Toggles.Ladder.Value then
ClearAllLadderESP()
task.defer(UpdateLadderESP)
end
end,
})
ESPBox:AddToggle('Fuse', {
Text = "Fuse",
Default = false,
Callback = function(Value)
if Value then task.defer(UpdateFuseESP) else ClearAllFuseESP() end
end
}):AddColorPicker("ColorPickerFuse", {
Default = FuseColor,
Title = "Fuse ESP Color",
Callback = function(Value)
FuseColor = Value
if Toggles.Fuse and Toggles.Fuse.Value then
ClearAllFuseESP()
task.defer(UpdateFuseESP)
end
end,
})
local ESPWatch = {
["Door"] = UpdateDoorESP,
["KeyObtain"] = UpdateDoorESP,
["ElectrialKeyObtain"] = UpdateDoorESP,
["MinesAnchor"] = UpdateObjectiveESP,
["LeverForGate"] = UpdateGateLeverESP,
["LiveHintBook"] = UpdateBookESP,
["LiveBreakerPolePickup"] = UpdateBreakerESP,
["GoldPile"] = UpdateGoldESP,
["Ladder"] = UpdateLadderESP,
["FuseObtain"] = UpdateFuseESP,
["MinesGenerator"] = UpdateFuseESP,
["MinesGateButton"] = UpdateFuseESP,
}
table.insert(Connections, LocalPlayer:GetAttributeChangedSignal("CurrentRoom"):Connect(function()
task.defer(UpdateAllESP)
task.defer(ScanNotifyEntities)
end))
table.insert(Connections, workspace.DescendantAdded:Connect(function(v)
local n = v.Name
local fn = ESPWatch[n]
if fn then task.defer(fn) end
if Items[n] then task.defer(UpdateObjectiveESP) end
if HidingPlaces[n] then task.defer(UpdateHidingPlaceESP) end
if EntityAll[n] then
task.defer(UpdateEntityESP)
if NotifyOptionKey[n] then CheckAndNotifyEntity(v) end
end
end))
table.insert(Connections, workspace.ChildAdded:Connect(function(v)
local n = v.Name
if EntityAll[n] then
task.defer(UpdateEntityESP)
if NotifyOptionKey[n] then CheckAndNotifyEntity(v) end
end
end))
table.insert(Connections, workspace.ChildRemoved:Connect(function(v)
if EntityAll[v.Name] then
RemoveEntityESP(v)
end
end))
end)
CameraBox:AddSlider("FOV", {
Text = "FOV",
Default = 80,
Min = 70,
Max = 140,
Rounding = 1,
Compact = false,
Callback = function(Value)
end,
Tooltip = "Field of View",
})
CameraBox:AddDivider()
CameraBox:AddToggle('ThirdPerson',{
Text = "Third Person",
Default = false
}):AddKeyPicker("ThirdpersonKeybind", {
Default = "T", 	SyncToggleState = true,
Mode = "Toggle", 
Text = "Third Person", 	NoUI = false, 
Callback = function(Value)
end,
ChangedCallback = function(NewKey, NewModifiers)
end,
})
CameraBox:AddSlider("X", {
Text = "X",
Default = 0,
Min = -10,
Max = 10,
Rounding = 1,
Compact = false,
Callback = function(Value)
end,
Tooltip = "X",
})
CameraBox:AddSlider("Y", {
Text = "Y",
Default = 0,
Min = -10,
Max = 10,
Rounding = 1,
Compact = false,
Callback = function(Value)
end,
Tooltip = "Y",
})
CameraBox:AddSlider("Z", {
Text = "Z",
Default = 7,
Min = -10,
Max = 15,
Rounding = 1,
Compact = false,
Callback = function(Value)
end,
Tooltip = "Z",
})
CameraBox:AddToggle('NoCamShake',{
Text = "No Camera Shake",
Tooltip = "giúp nhân vật bỏ qua Rung lắc của Thực thể",
Disabled = not require and true or false,
})
local OldMinZoom = LocalPlayer.CameraMinZoomDistance
local OldMaxZoom  = LocalPlayer.CameraMaxZoomDistance
CameraBox:AddToggle('Freecam',{
Text = "Freecam",
Default = false,
Callback = function(Value)
if not Value then
local fcPart = workspace:FindFirstChild("FreecamPart")
if fcPart then
fcPart:Destroy()
local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
if root then root.Anchored = false end
LocalPlayer.CameraMinZoomDistance = LocalPlayer:GetAttribute("fc_om") or 0.5
LocalPlayer.CameraMaxZoomDistance = LocalPlayer:GetAttribute("fc_ox") or 128
end
end
end
}):AddKeyPicker("FreecamKeybind", {
Default = "B", 	SyncToggleState = true,
Mode ="Toggle" , 
Text = "Freecam", 	NoUI = false, 
Callback = function(Value)
end,
ChangedCallback = function(NewKey, NewModifiers)
end,
})
CameraBox:AddToggle('NoScenes',{
	Text = "No Cutscenes",
	Default = false,
	Tooltip = "Tắt Cảnh Animation không cần thiết",
	Callback = function(Value)
		pcall(function()
			local rl = RemoteListener
			if not rl and LocalPlayer.PlayerGui:FindFirstChild("MainUI") then
				local mg = LocalPlayer.PlayerGui.MainUI.Initiator:FindFirstChild("Main_Game")
				rl = mg and mg:FindFirstChild("RemoteListener")
			end
			if not rl then return end
			local cut = rl:FindFirstChild("Cutscenes") or rl:FindFirstChild("Cutscenes_")
			if cut then
				cut.Name = Value and "Cutscenes_" or "Cutscenes"
			end
		end)
	end
})
NotifyBox:AddDropdown("Notify", {
Values = { "Rush","Ambush","GlitchRush","GlitchAmbush","A-60","A-120","Eyes","Blitz","Lookman","Jeff"},
Default = 1, 	Multi = true, 
Text = "Choose to Notify",
Callback = function(Value)
end,
})
-- ===== Show Distance Entity =====
local DistEntityGui = nil
local DistEntityConn = nil

local DIST_DANGER = { -- dòng đỏ (mạnh)
	RushMoving = "Rush", AmbushMoving = "Ambush", A60 = "A-60", A120 = "A-120",
	GlitchRush = "Glitch Rush", GlitchAmbush = "Glitch Ambush",
	BackdoorRush = "Blitz", SeekMoving = "Seek", FigureRig = "Figure",
	FigureRagdoll = "Figure", Figure = "Figure", JeffTheKiller = "Jeff",
}
local DIST_SOFT = { -- dòng xanh (yếu hơn)
	Eyes = "Eyes", Lookman = "Lookman", Screech = "Screech", Snare = "Snare",
	Sally = "Sally", GloomEgg = "GloomEgg",
}

local function LeafDistEntity_EnsureGui()
	if DistEntityGui and DistEntityGui.Parent then return DistEntityGui end
	local pg = LocalPlayer:FindFirstChild("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui")
	local sg = Instance.new("ScreenGui")
	sg.Name = "LeafDistEntity"
	sg.ResetOnSpawn = false
	sg.IgnoreGuiInset = true
	sg.Parent = pg

	local holder = Instance.new("Frame")
	holder.Name = "Holder"
	holder.BackgroundTransparency = 1
	holder.Size = UDim2.fromScale(1, 0)
	holder.Position = UDim2.new(0.5, 0, 0, 12)
	holder.AnchorPoint = Vector2.new(0.5, 0)
	holder.AutomaticSize = Enum.AutomaticSize.Y
	holder.Parent = sg

	local lay = Instance.new("UIListLayout")
	lay.FillDirection = Enum.FillDirection.Vertical
	lay.HorizontalAlignment = Enum.HorizontalAlignment.Center
	lay.Padding = UDim.new(0, 2)
	lay.Parent = holder

	DistEntityGui = sg
	return sg
end

local function LeafDistEntity_MakeLabel(text, danger, textSize)
	local lbl = Instance.new("TextLabel")
	lbl.BackgroundTransparency = 1
	lbl.Size = UDim2.fromOffset(400, textSize + 8)
	lbl.Font = Enum.Font.Cartoon
	lbl.TextSize = textSize
	lbl.Text = text
	lbl.TextColor3 = danger and Color3.fromRGB(255, 45, 45) or Color3.fromRGB(50, 255, 120)
	lbl.TextStrokeTransparency = 0
	lbl.TextStrokeColor3 = Color3.new(1, 1, 1)
	lbl.TextXAlignment = Enum.TextXAlignment.Center
	-- bóng nhẹ
	local s = Instance.new("UIStroke")
	s.Thickness = 1.2
	s.Color = Color3.new(1, 1, 1)
	s.Parent = lbl
	return lbl
end

NotifyBox:AddToggle("ShowDistanceEntity", {
	Text = "Show Distance Entity",
	Default = false,
	Tooltip = "Hiển thị Đo khoảng cách Entity",
	Callback = function(Value)
		if DistEntityConn then DistEntityConn:Disconnect() DistEntityConn = nil end
		if DistEntityGui then DistEntityGui:Destroy() DistEntityGui = nil end
		if not Value then return end

		local sg = LeafDistEntity_EnsureGui()
		local holder = sg:FindFirstChild("Holder")

		DistEntityConn = RunService.RenderStepped:Connect(function()
			if not (Toggles.ShowDistanceEntity and Toggles.ShowDistanceEntity.Value) then return end
			local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
			if not holder then return end
			for _, c in ipairs(holder:GetChildren()) do
				if c:IsA("TextLabel") then c:Destroy() end
			end
			local size = (Options.DistanceEntityTextSize and Options.DistanceEntityTextSize.Value) or 22
			if not root then
				LeafDistEntity_MakeLabel("Thực thể:0", true, size).Parent = holder
				return
			end

			local rows = {}
			local function push(name, dist, danger)
				table.insert(rows, { name = name, dist = dist, danger = danger })
			end

			for _, v in ipairs(workspace:GetChildren()) do
				local dn = DIST_DANGER[v.Name]
				local sn = DIST_SOFT[v.Name]
				local part = v:IsA("Model") and (v.PrimaryPart or v:FindFirstChild("HumanoidRootPart") or v:FindFirstChildWhichIsA("BasePart"))
				if not part and v:IsA("BasePart") then part = v end
				if part and (dn or sn) then
					local d = (part.Position - root.Position).Magnitude
					push(dn or sn, d, dn ~= nil)
				end
			end
			-- rooms soft entities
			local rooms = workspace:FindFirstChild("CurrentRooms")
			if rooms then
				for _, d in ipairs(rooms:GetDescendants()) do
					if d:IsA("Model") then
						local sn = DIST_SOFT[d.Name] or DIST_DANGER[d.Name]
						if sn then
							local p = d.PrimaryPart or d:FindFirstChildWhichIsA("BasePart")
							if p then
								push(sn, (p.Position - root.Position).Magnitude, DIST_DANGER[d.Name] ~= nil)
							end
						end
					end
				end
			end

			table.sort(rows, function(a, b) return a.dist < b.dist end)
			if #rows == 0 then
				LeafDistEntity_MakeLabel("Thực thể:0", true, size).Parent = holder
			else
				for i = 1, math.min(3, #rows) do
					local r = rows[i]
					local meters = math.floor(r.dist + 0.5)
					LeafDistEntity_MakeLabel(
						string.format("Thực thể:%s[%dm]", r.name, meters),
						r.danger,
						size
					).Parent = holder
				end
			end
		end)
	end,
})

NotifyBox:AddSlider("DistanceEntityTextSize", {
	Text = "Distance Entity Text Size",
	Default = 22,
	Min = 14,
	Max = 45,
	Rounding = 0,
})
NotifyBox:AddToggle('NotifySpawn',{
Text = "Notify Entity",
Default = false,
Tooltip = "Notify Entity In Spawn",
Callback = function(Value)
if Value and ESPHooks and ESPHooks.ScanNotify then
task.defer(ESPHooks.ScanNotify)
end
end
})
local FakeScreech = Instance.new("RemoteEvent",RemotesFolder)
FakeScreech.Name = "Screech_"
local FakeA90 = Instance.new("RemoteEvent",RemotesFolder)
FakeA90.Name = "A90_"
local gotToggled = false
local gotToggled2 = false
BypassEntityBox:AddToggle('Screech',{
Text = "Anti Screech Damage",
Default = false,
Callback = function(Value)
if Value then
gotToggled = true
RemotesFolder.Screech.Name = "Screech_"
FakeScreech.Name = "Screech"
else
if gotToggled then
RemotesFolder["Screech_"].Name = "Screech"
FakeScreech.Name = "Screech_"
end
end
end
})
BypassEntityBox:AddToggle('A90',{
Text = "Anti A90 Damage",
Default = false,
Callback = function(Value)
if Value then
gotToggled2 = true
RemotesFolder.A90.Name = "A90_"
FakeA90.Name = "A90"
else
if gotToggled2 then
RemotesFolder["A90_"].Name = "A90"
FakeA90.Name = "A90_"
end
end
end
})
BypassEntityBox:AddToggle('Dread',{
Text = "Anti Dread",
Default = false,
Callback = function(Value)
if Value then
local Dread = LocalPlayer:FindFirstChild("Dread",true) or LocalPlayer:FindFirstChild("_Dread",true)
if Dread then
Dread.Name = "_Dread"
end
else
local Dread = LocalPlayer:FindFirstChild("Dread",true) or LocalPlayer:FindFirstChild("_Dread",true)
if Dread then
Dread.Name = "Dread"
end
end
end
})
BypassEntityBox:AddToggle('Halt',{
Text = "Anti Halt",
Default = false,
Callback = function(Value)
if Value then
local Dread = ClientModules.EntityModules:FindFirstChild("Shade",true) or ClientModules.EntityModules:FindFirstChild("_Shade",true)
if Dread then
Dread.Name = "_Shade"
end
else
local Dread = ClientModules.EntityModules:FindFirstChild("Shade",true) or ClientModules.EntityModules:FindFirstChild("_Shade",true)
if Dread then
Dread.Name = "Shade"
end
end
end
})
BypassEntityBox:AddToggle('Jamming',{
Text = "Anti Jammimg",
Default = false,
Callback = function(Value)
if  ReplicatedStorage:FindFirstChild("LiveModifiers") and ReplicatedStorage:FindFirstChild("LiveModifiers"):FindFirstChild("Jammin") then
local Jam = LocalPlayer.PlayerGui.MainUI.Initiator:FindFirstChild("Main_Game").Health.Jam
Jam.Playing = not Value
local Jamming = game:GetService("SoundService").Main.Jamming
Jamming.Enabled =  not Value
end
end
})
local Surge = Instance.new("RemoteEvent",ReplicatedStorage)
Surge.Name = "SurgeRemote"
BypassEntityBox:AddToggle('BypassSurgeDamage',{
Text = "Anti Surge Damage",
Default = false,
Callback = function(Value)
if Value then
if RemotesFolder:FindFirstChild("SurgeRemote") then
RemotesFolder.SurgeRemote.Parent = ReplicatedStorage
Surge.Parent = RemotesFolder
end
else
if RemotesFolder:FindFirstChild("SurgeRemote") then
ReplicatedStorage.SurgeRemote.Parent = RemotesFolder
Surge.Parent = ReplicatedStorage
end
end
end
})
BypassEntityBox:AddToggle('Snare',{
Text = "Anti Snare",
Default = false,
Callback = function(Value)
for _, v in pairs(workspace.CurrentRooms:GetDescendants()) do
if   v.Name == "Snare" then
local wait = 0
repeat task.wait(0.01) wait = wait  + 0.01 until wait > 2 or v:FindFirstChild("Hitbox")
if v:FindFirstChild("Hitbox") then
v.Hitbox.CanTouch = not Value
end
end
end
end
})
BypassEntityBox:AddToggle('Giggle',{
Text = "Anti Giggle",
Default = false,
Callback = function(Value)
for _, v in pairs(workspace.CurrentRooms:GetDescendants()) do
if   v.Name == "GiggleCeiling" then
local wait = 0
repeat task.wait(0.01) wait = wait  + 0.01 until wait > 2 or v:FindFirstChild("Hitbox")
if v:FindFirstChild("Hitbox") then
v.Hitbox.CanTouch = not Value
end
end
end
end
})
BypassEntityBox:AddToggle('Dupe',{
Text = "Anti Dupe",
Default = false,
Callback = function(Value)
for _, v in pairs(workspace.CurrentRooms:GetDescendants()) do
if v.Name == "DoorFake"  and v.Parent.Name == "SideroomDupe" then
v:WaitForChild("Hidden",9e9).CanTouch = not Value
end
end
end
})
BypassBox:AddToggle('BypassSpeed',{
Text = "Speed Bypass",
Default = false,
Callback  = function(Value)
Options.MovementSpeed:SetMax(Value and 75 or 21)
Options.FlightSpeed:SetMax(Value and 75 or 21)
end
})
BypassBox:AddDivider()
BypassBox:AddDropdown("AntiCheatManiMethod", {
Values = { "Velocity", "Anticheat" },
Default = 1,
Text = "Manipulation Method",
Callback = function(Value)
end,
})
BypassBox:AddToggle('AntiCheatMani',{
Text = "Manipulation",
Default = false,
Callback = function(Value)
if not Value then
if LocalPlayer.Character.HumanoidRootPart:FindFirstChild("VelocityMani") then
LocalPlayer.Character.HumanoidRootPart:FindFirstChild("VelocityMani"):Destroy()
end
if Toggles.NoClip and Toggles.NoClip.Value then
Toggles.NoClip:SetValue(false)
end
end
end
}):AddKeyPicker("AntiCheatMan", {
Default = "V", 	SyncToggleState = true,
Mode = Library.IsMobile and "Toggle" or "Hold",  
Text = " Manipulation", 	NoUI = false, 
Callback = function(Value)
print("[cb] Keybind clicked!", Value)
end,
ChangedCallback = function(NewKey, NewModifiers)
end,
})
-- ===== Phase Axial =====
local PhaseAxialConn = nil
local PhaseAxialParts = {} -- [part] = oldCanCollide

local function PhaseAxialRestoreCollide()
	for p, old in pairs(PhaseAxialParts) do
		pcall(function()
			if p and p.Parent then
				p.CanCollide = old
			end
		end)
	end
	table.clear(PhaseAxialParts)
end

local function PhaseAxialMuteConflicts(on)
	-- tắt AntiCheat Pivot/Velocity, Speed, Fly + mobile manip
	if on then
		if Toggles.AntiCheatMani and Toggles.AntiCheatMani.Value then
			Toggles.AntiCheatMani:SetValue(false)
		end
		if Toggles.Flight and Toggles.Flight.Value then
			Toggles.Flight:SetValue(false)
		end
		if Toggles.EnableMovementSpeed and Toggles.EnableMovementSpeed.Value then
			Toggles.EnableMovementSpeed:SetValue(false)
		end
		if Toggles.BypassSpeed and Toggles.BypassSpeed.Value then
			Toggles.BypassSpeed:SetValue(false)
		end
		if Toggles.MobileButtons and Toggles.MobileButtons.Value then
			-- không bắt buộc tắt GUI mobile; vô hiệu manip trên mobile bằng tắt AntiCheatMani + Flight
		end
		-- xóa VelocityMani nếu còn
		pcall(function()
			local r = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
			local bv = r and r:FindFirstChild("VelocityMani")
			if bv then bv:Destroy() end
		end)
	end
end

BypassBox:AddToggle("PhaseAxial", {
	Text = "Phase Axial",
	Default = false,
	Tooltip = "Phase nhân vật di chuyển theo trục.",
	Callback = function(Value)
		if PhaseAxialConn then
			PhaseAxialConn:Disconnect()
			PhaseAxialConn = nil
		end
		PhaseAxialRestoreCollide()
		if not Value then
			return
		end

		PhaseAxialMuteConflicts(true)

		PhaseAxialConn = game:GetService("RunService").Heartbeat:Connect(function(dt)
			if not (Toggles.PhaseAxial and Toggles.PhaseAxial.Value) then
				return
			end
			-- luôn ép conflict tắt
			if Toggles.AntiCheatMani and Toggles.AntiCheatMani.Value then
				Toggles.AntiCheatMani:SetValue(false)
			end
			if Toggles.Flight and Toggles.Flight.Value then
				Toggles.Flight:SetValue(false)
			end
			if Toggles.EnableMovementSpeed and Toggles.EnableMovementSpeed.Value then
				Toggles.EnableMovementSpeed:SetValue(false)
			end

			local char = LocalPlayer.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local root = char and char:FindFirstChild("HumanoidRootPart")
			if not hum or not root then
				return
			end

			-- chỉ khi nhân vật đang di chuyển
			local moving = hum.MoveDirection.Magnitude > 0.05
				or (root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude > 0.5
			if not moving then
				PhaseAxialRestoreCollide()
				return
			end

			if hum.WalkSpeed ~= 2.5 then
				hum.WalkSpeed = 2.5
			end

			-- tắt va chạm cơ thể (giống velocity anticheat style)
			for _, p in ipairs(char:GetChildren()) do
				if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then
					if PhaseAxialParts[p] == nil then
						PhaseAxialParts[p] = p.CanCollide
					end
					p.CanCollide = false
				end
			end
			local coll = char:FindFirstChild("Collision")
			if coll and coll:IsA("BasePart") then
				if PhaseAxialParts[coll] == nil then
					PhaseAxialParts[coll] = coll.CanCollide
				end
				coll.CanCollide = false
				local crouch = coll:FindFirstChild("CollisionCrouch")
				if crouch and crouch:IsA("BasePart") then
					if PhaseAxialParts[crouch] == nil then
						PhaseAxialParts[crouch] = crouch.CanCollide
					end
					crouch.CanCollide = false
				end
			end

			-- hướng đi = hướng camera (cả nhìn xuống → có thể lún)
			local cam = workspace.CurrentCamera
			if not cam then
				return
			end
			local look = cam.CFrame.LookVector
			-- không flatten Y: nhìn đất thì có thành phần Y âm
			if look.Magnitude < 1e-3 then
				return
			end
			look = look.Unit
			local speed = 2.5
			root.AssemblyLinearVelocity = look * speed
			-- giữ MoveDirection game không kéo lại ngang
			pcall(function()
				hum:Move(Vector3.zero, false)
			end)
		end)
	end,
})
task.spawn(function()
while task.wait() do
if Library.Unloaded then break end
if Toggles.BypassSpeed and Toggles.BypassSpeed.Value then
if CollisionClone then
CollisionClone.Massless = true
end
RemotesFolder.Crouch:FireServer(true, true)
end
end
end)
table.insert(Connections,workspace.ChildAdded:Connect(function(v)
if Toggles.AntiBanana and Toggles.AntiBanana.Value then
if v.Name == "BananaPeel" then
v.CanTouch = false
end
end
if Toggles.AntiJeff and Toggles.AntiJeff.Value then
if v.Name == "JeffTheKiller" then
repeat task.wait() until v.PrimaryPart and isnetworkowner(v.PrimaryPart)
for _, i in pairs(v:GetChildren()) do
if i:IsA("BasePart") then
i.CanTouch = false
end
end
v.Humanoid.Health = 0
end
end
end))
-- Anti Alma (Abysall: destroy Alma khi spawn)
BypassEntityBox:AddToggle("AntiAlma", {
	Text = "Anti Alma",
	Default = false,
	Tooltip = "Xóa Alma khi spawn",
	Callback = function(Value)
		if AlmaConnection then AlmaConnection:Disconnect() AlmaConnection = nil end
		if not Value then return end
		for _, c in ipairs(workspace:GetChildren()) do
			if c.Name == "Alma" then pcall(function() c:Destroy() end) end
		end
		AlmaConnection = workspace.ChildAdded:Connect(function(child)
if child.Name == "Alma" and Toggles.AntiAlma and Toggles.AntiAlma.Value then
				pcall(function() child:Destroy() end)
			end
		end)
	end,
})

-- Anti Drone (Abysall: nhấc WalkedInto khỏi Drones)
BypassEntityBox:AddToggle("AntiDrone", {
	Text = "Anti Drone",
	Default = false,
	Tooltip = "Chặn Drones tấn WalkedInto",
	Callback = function(Value)
		local RS = ReplicatedStorage
		local function ProcessDrones(drones)
			local WalkedInto = drones:FindFirstChild("WalkedInto") or drones:WaitForChild("WalkedInto", 2)
			if WalkedInto and not DroneWalkedIntoParents[WalkedInto] then
				DroneWalkedIntoParents[WalkedInto] = drones
				WalkedInto.Parent = RS
			end
		end
		if Value then
			for _, child in ipairs(workspace:GetChildren()) do
				if child.Name == "Drones" then ProcessDrones(child) end
			end
			if DroneConnection then DroneConnection:Disconnect() end
			DroneConnection = workspace.ChildAdded:Connect(function(child)
				if child.Name == "Drones" then ProcessDrones(child) end
			end)
		else
			for WalkedInto, originalParent in pairs(DroneWalkedIntoParents) do
				if WalkedInto and WalkedInto.Parent and originalParent and originalParent.Parent then
					WalkedInto.Parent = originalParent
				end
			end
			table.clear(DroneWalkedIntoParents)
			if DroneConnection then DroneConnection:Disconnect() DroneConnection = nil end
		end
	end,
})

-- Anti Noise (notify + đánh dấu; phá TV nằm ở group Destroy)
BypassEntityBox:AddToggle("AntiNoise", {
	Text = "Anti Noise",
	Default = false,
	Tooltip = "Bật kèm Destroy TV (Lower / Overthrow) khi cầm TV Noise",
})

-- Anti Monument (Outdoor: tắt CanTouch hitbox)
BypassEntityBox:AddToggle("AntiMonument", {
	Text = "Anti Monument",
	Default = false,
	Tooltip = "Tắt CanTouch MonumentEntity",
	Callback = function(Value)
		if AntiMonumentConnection then AntiMonumentConnection:Disconnect() AntiMonumentConnection = nil end
		local function Apply(obj)
			if obj.Name ~= "MonumentEntity" and obj.Name ~= "Monument" then return end
			for _, p in ipairs(obj:GetDescendants()) do
				if p:IsA("BasePart") then p.CanTouch = not Value end
			end
		end
		for _, c in ipairs(workspace:GetChildren()) do Apply(c) end
		if Value then
			AntiMonumentConnection = workspace.ChildAdded:Connect(Apply)
		end
	end,
})

-- Anti Currents / Electric Water (Abysall Water-style đơn giản)
BypassEntityBox:AddToggle("AntiCurrents", {
	Text = "Anti Currents",
	Default = false,
	Tooltip = "Tắt CanTouch nước điện / current",
	Callback = function(Value)
		local rooms = workspace:FindFirstChild("CurrentRooms")
		if not rooms then return end
		for _, room in ipairs(rooms:GetChildren()) do
			local water = room:FindFirstChild("Water")
			if water then
				for _, p in ipairs(water:GetDescendants()) do
					if p:IsA("BasePart") then
						p.CanTouch = not Value
					end
				end
				if water:IsA("BasePart") then water.CanTouch = not Value end
			end
			for _, p in ipairs(room:GetDescendants()) do
				if p.Name == "ElectricWater" or p.Name == "Current" or p.Name == "Currents" then
					if p:IsA("BasePart") then p.CanTouch = not Value end
				end
			end
		end
	end,
})

-- Anti Vacuum (FakeDoor / SideroomSpace)
BypassEntityBox:AddToggle("AntiVacuum", {
	Text = "Anti Vacuum",
	Default = false,
	Tooltip = "Chặn Tương tác Vacuum touch",
	Callback = function(Value)
		local rooms = workspace:FindFirstChild("CurrentRooms")
		if not rooms then return end
		for _, obj in ipairs(rooms:GetDescendants()) do
			if obj.Name == "FakeDoor" or obj.Name == "DoorFake" then
				local hidden = obj:FindFirstChild("Hidden")
				if hidden then hidden.CanTouch = not Value end
				local lock = obj:FindFirstChild("Lock")
				if lock and lock:FindFirstChild("UnlockPrompt") then
					lock.UnlockPrompt.Enabled = not Value
				end
			elseif obj.Name == "SideroomSpace" then
				local coll = obj:FindFirstChild("Collision")
				if coll then
					coll.CanTouch = not Value
					coll.CanCollide = false
				end
			end
		end
	end,
})
BypassEntityBox:AddToggle("SemiGod", {
	Text = "Semi God",
	Default = false,
	Tooltip = "chỉ Tránh Ảnh hưởng Từ thực thể nhỏ không Hoàn Toàn Godmode",
	Callback = function(Value)
	local list = {
		"Screech", "A90", "Dread", "Halt", "Jamming",
		"BypassSurgeDamage", "Snare", "Giggle", "Dupe",
		"EyesDamage", "LookmanDamage", "GloomEggDamage",
		"FigureHearing", "AntiLag",
		"AntiBanana", "AntiJeff", "AntiLava", "AntiWall", "AntiSeekFlood",
		"AntiAlma", "AntiDrone", "AntiNoise", "AntiMonument",
		"AntiCurrents", "AntiVacuum",
		"LowerPositionTV",
		"AntiHaste", "AntiSally",
		"AntiPipeGap",
		"DisableEntityJumpScares", "DisableFiredampEffect",
		"RemoveClosetDelay", "DisableIdleKickAFK",
		}
	for _, name in ipairs(list) do
		if Toggles[name] then
			pcall(function()
				Toggles[name]:SetValue(Value and true or false)
			end)
		end
	end
end,
})
task.defer(function()
	task.wait(0.4)
	pcall(function()
		local t = Toggles.SemiGod
		if not t then return end
		local lbl = t.TextLabel or (t.Object and t.Object:FindFirstChildWhichIsA("TextLabel", true))
		if lbl then
			lbl.RichText = true
			lbl.Text = '<font color="rgb(255,215,0)">Semi God</font>'
		end
	end)
end)
-- Virtual collision Figure (3 cơ chế ghép nguyên bản)
BypassEntityBox:AddToggle("VirtualCollisionFigure", {
	Text = "Virtual collision Figure",
	Default = false,
	Risky = true,
	Tooltip = "Làm Va Chạm Ảo Hitbox Part khi va chạm Figure Lên sever|Tránh Figure Va chạm",
	Callback = function(Value)
		local char = LocalPlayer.Character
		if not char then return end
		local Collision = char:FindFirstChild("Collision")
		local RootPart = char:FindFirstChild("HumanoidRootPart")
		local Humanoid = char:FindFirstChildOfClass("Humanoid")
		if not Collision or not RootPart or not Humanoid then return end

		-- figure gần nhất
		local figure = nil
		for _, name in ipairs({ "FigureRig", "FigureRagdoll", "Figure" }) do
			local f = workspace:FindFirstChild(name)
			if f then figure = f break end
		end
		if not figure then
			for _, obj in ipairs(workspace:GetChildren()) do
				if obj.Name == "FigureRig" or obj.Name == "FigureRagdoll" or obj.Name == "Figure" then
					figure = obj
					break
				end
			end
		end

		-- Script table giả (map LatestRoom + Collision) — chỉ để đoạn gốc chạy đúng tên
		local Script = {
			LatestRoom = LatestRoom,
			Collision = Collision,
		}
		shared.Humanoid = Humanoid

		if Value then
			-- ===== ACTIVATE: 3 đoạn nguyên văn =====

			-- [ĐOẠN 1] — nâng Collision +200 (1 lần lúc bật
			Collision.Position = RootPart.Position + Vector3.new(0, 200, 0)

			-- [ĐOẠN 2] Floor Fools — GIỮ BUG `or` (luôn return sớm)
			if figure then
				if Script.LatestRoom.Value ~= 50 or Script.LatestRoom.Value ~= 100 then
					-- return sớm theo bug gốc — không chạy for
				else
					for _, v in pairs(figure:GetDescendants()) do
						if v:IsA("BasePart") then
							if not v:GetAttribute("Clip") then v:SetAttribute("Clip", v.CanCollide) end
							v.CanTouch = false
							task.spawn(function()
								repeat task.wait() until (Script.LatestRoom.Value == 50 or Script.LatestRoom.Value == 100)
								task.wait(5)
								v.CanCollide = false
							end)
						end
					end
				end
			end

			-- [ĐOẠN 3] mspaint GodmodeNoclipBypassFools (bật)
			shared.Humanoid.HipHeight = 3.01
			task.wait()
			Script.Collision.Position = Script.Collision.Position - Vector3.new(0, 8, 0)
			task.wait()
			shared.Humanoid.HipHeight = 3
		else
			-- ===== DEACTIVATE: đảo đoạn 3 + khôi phục Clip =====
			shared.Humanoid.HipHeight = 3.01
			task.wait()
			Script.Collision.Position = Script.Collision.Position + Vector3.new(0, 8, 0)
			task.wait()
			shared.Humanoid.HipHeight = 3

			if figure then
				for _, v in pairs(figure:GetDescendants()) do
					if v:IsA("BasePart") then
						if v:GetAttribute("Clip") ~= nil then
							v.CanCollide = v:GetAttribute("Clip")
							v.CanTouch = true
						end
					end
				end
			end
		end
	end,
})
task.defer(function()
	task.wait(0.4)
	pcall(function()
		local t = Toggles.VirtualCollisionFigure
		if not t then return end
		local lbl = t.TextLabel or (t.Object and t.Object:FindFirstChildWhichIsA("TextLabel", true))
		if lbl then
			lbl.RichText = true
			lbl.Text = '<font color="rgb(255,20,147)">Virtual collision Figure</font>'
		end
	end)
end)
end)
BypassEntityBox:AddToggle('EyesDamage',{
Text = "Anti Eyes Damage",
Default = false
})
BypassEntityBox:AddToggle('LookmanDamage',{
Text = "Anti Lookman Damage",
Default = false
})
BypassEntityBox:AddToggle('GloomEggDamage',{
Text = "Anti Gloom Egg",
Default = false,
Callback = function(Value)
for _, v in pairs(workspace.CurrentRooms:GetDescendants()) do
if v.Name == "GloomEgg" then
for _, i in pairs(v:GetChildren()) do
if i:IsA("BasePart")  then
i.CanTouch = not Value
end
end
end
end
end
})
HotelFloor:AddToggle('NotifyLibraryCode',{
Text = "Notify Library Code",
Default = false,
})
HotelFloor:AddToggle('SeekObf',{
Text = "Anti Seek Obstacles",
Default = false,
Callback = function(Value)
for _, v in pairs(workspace.CurrentRooms:GetDescendants()) do
if v.Name == "Seek_Arm" or v.Name == "ChandelierObstruction" then
for _, i in pairs(v:GetChildren()) do
if i:IsA("BasePart") then
i.CanTouch = not Value
end
end
end
end
end
})
HotelFloor:AddButton({
	Text = "Complete Cringle",
	Func = function()
		pcall(function()
			-- Workshop / cringle objectives: fire prompts + doors
			local fire = Firepp or fireproximityprompt
			for _, d in ipairs(workspace:GetDescendants()) do
				if string.lower(d.Name):find("cringle") or d.Name:find("Workshop") then
					for _, pr in ipairs(d:GetDescendants()) do
						if pr:IsA("ProximityPrompt") and fire then pcall(fire, pr) end
					end
				end
			end
			if Notify then Notify("Complete Cringle fired", 3) end
		end)
	end,
})
-- ===== Auto Hotel (Abysall-style) =====
local AutoHotelConnection, AutoHotelSeekConnection = nil, nil
local AutoHotelEntityNames = {
	RushMoving = true, AmbushMoving = true, A60 = true, A120 = true,
	GlitchRush = true, GlitchAmbush = true, BackdoorRush = true,
	BashMoving = true, Scribbles = true,
}
local AutoHotelProcessedRooms = {}

local function AutoHotelIsEntityPresent()
	for _, c in ipairs(workspace:GetChildren()) do
		if AutoHotelEntityNames[c.Name] then return true end
	end
	return false
end

local function AutoHotelWaitForEntities(sec)
	task.wait(sec or 3)
	while AutoHotelIsEntityPresent() and Toggles.AutoHotel and Toggles.AutoHotel.Value do
		task.wait(0.15)
	end
end

local function AutoHotelGetNextDoor()
	local gd = ReplicatedStorage:FindFirstChild("GameData")
	local lr = gd and gd:FindFirstChild("LatestRoom")
	local rooms = workspace:FindFirstChild("CurrentRooms")
	if not lr or not rooms then return nil end
	local startN = tonumber(lr.Value) or 0
	local bestDoor, bestN = nil, math.huge
	for _, room in ipairs(rooms:GetChildren()) do
		local n = tonumber(room.Name)
		if n and n >= startN and n < bestN and n ~= 100 then
			local door = room:FindFirstChild("Door")
			if door and not door:GetAttribute("Opened") then
				bestN, bestDoor = n, door
			end
		end
	end
	return bestDoor, bestN
end

HotelFloor:AddToggle("AutoHotel", {
	Text = "Auto Hotel",
	Default = false,
	Risky = true,
	Tooltip = "Risk!Tự hoàn thành khách sạn,có thể lỗi!!",
	Callback = function(Value)
		if AutoHotelConnection then task.cancel(AutoHotelConnection) AutoHotelConnection = nil end
		if AutoHotelSeekConnection then task.cancel(AutoHotelSeekConnection) AutoHotelSeekConnection = nil end
		table.clear(AutoHotelProcessedRooms)
		if not Value then return end

		AutoHotelConnection = task.spawn(function()
			while Toggles.AutoHotel and Toggles.AutoHotel.Value do
				local char = LocalPlayer.Character
				local root = char and char:FindFirstChild("HumanoidRootPart")
				if not root then task.wait(0.2) continue end
				if AutoHotelIsEntityPresent() then
					AutoHotelWaitForEntities(2)
					continue
				end
				local rooms = workspace:FindFirstChild("CurrentRooms")
				local roomNum = tonumber(LocalPlayer:GetAttribute("CurrentRoom")) or 0
				local room = rooms and rooms:FindFirstChild(tostring(roomNum))
				if room and char then
					local door = room:FindFirstChild("Door")
					if door and door:FindFirstChild("Lock") then
						local hasKey = LocalPlayer.Backpack:FindFirstChild("Key") or char:FindFirstChild("Key")
						if not hasKey then
							for _, d in ipairs(room:GetDescendants()) do
								if d.Name == "KeyObtain" or (d.Name == "Key" and d:IsA("Model")) then
									char:PivotTo(d:GetPivot() * CFrame.new(0, 1, 0))
									task.wait(0.12)
									local fire = Firepp or fireproximityprompt
									for _, pr in ipairs(d:GetDescendants()) do
										if pr:IsA("ProximityPrompt") and fire then pcall(fire, pr) end
									end
									break
								end
							end
						end
					end
				end
				local door, num = AutoHotelGetNextDoor()
				if door and num and not AutoHotelProcessedRooms[num] then
					local dpart = door:FindFirstChild("Door") or door:FindFirstChildWhichIsA("BasePart")
					if dpart then
						char:PivotTo(dpart.CFrame * CFrame.new(0, 0, 2))
						task.wait(0.15)
						local fire = Firepp or fireproximityprompt
						for _, pr in ipairs(door:GetDescendants()) do
							if pr:IsA("ProximityPrompt") and fire then pcall(fire, pr) end
						end
						if door:FindFirstChild("ClientOpen") then
							pcall(function() door.ClientOpen:FireServer() end)
						end
						AutoHotelProcessedRooms[num] = true
					end
				end
				task.wait(0.2)
			end
		end)

		AutoHotelSeekConnection = task.spawn(function()
			local lastTrig = nil
			while Toggles.AutoHotel and Toggles.AutoHotel.Value do
				local rooms = workspace:FindFirstChild("CurrentRooms")
				if rooms then
					for _, Room in ipairs(rooms:GetChildren()) do
						local Num = tonumber(Room.Name)
						if Num and Num ~= lastTrig then
							local Trigger = Room:FindFirstChild("TriggerEventCollision")
								or Room:FindFirstChild("TriggerEventCollision", true)
							if Trigger then
								lastTrig = Num
								AutoHotelWaitForEntities(8)
							end
						end
					end
				end
				task.wait(0.2)
			end
		end)
	end,
})
HotelFloor:AddToggle("DeleteSeekHotelFE", {
	Text = "Delete Seek Hotel [FE]",
	Default = false,
	Risky = true,
	Tooltip = "Xoá Trigger của Seek trong Hotel,áp dụng Màn chạy 1,2,Có tỉ lệ không Hoạt Động",
	Callback = function(Value)
		if not Value then return end
		task.spawn(function()
			local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
			if not root then
				if Notify then Notify("Delete Seek Hotel thất bại", 3) end
				return
			end
			local rooms = workspace:FindFirstChild("CurrentRooms")
			if not rooms then return end
			for _, v in pairs(rooms:GetDescendants()) do
				if v.Name ~= "TriggerEventCollision" then continue end
				if Notify then Notify("Deleting Seek (Hotel)...", 2) end
				local coll = v:FindFirstChild("Collision")
				if not coll then
					pcall(function() coll = v.ChildAdded:Wait() end)
				end
				if not coll or not coll:IsA("BasePart") then continue end

				pcall(function()
					if FireTouch or firetouchinterest then
						local ft = FireTouch or firetouchinterest
						ft(root, coll, 0)
						task.wait()
						ft(root, coll, 1)
					end
				end)
				task.wait(0.1)

				-- Bước 2: phóng to NGANG (X/Z), giữ Y
				local oldSize = coll.Size
				pcall(function()
					coll.Size = Vector3.new(120, oldSize.Y, 120)
				end)

				-- Pivot về player 3 lần
				for i = 1, 15 do
					pcall(function()
						coll.CFrame = root.CFrame
					end)
					task.wait(0.01)
				end

				pcall(function() coll.Size = oldSize end)

				task.spawn(function()
					task.wait(5.3)
					if not v.Parent then
						if Notify then Notify("Delete Trigger Seek Success!", 4) end
						return
					end
					if v:FindFirstChild("Collision") then
						if Notify then Notify("Delete Trigger Seek thất bại!", 4) end
					else
						if Notify then Notify("Delete Trigger Seek Success!", 4) end
					end
				end)
			end
		end)
	end,
})
task.defer(function()
	task.wait(0.5)
	pcall(function()
		local t = Toggles.AutoHotel
		if not t then return end
		local lbl = t.TextLabel or (t.Object and t.Object:FindFirstChildWhichIsA("TextLabel", true))
		if lbl then
			lbl.RichText = true
			lbl.Text = '<font color="rgb(255,40,40)">Auto Hotel</font>'
		end
	end)
end)
-- ===== Auto Complete Library (room 50) =====
local AutoLibConn = nil
HotelFloor:AddToggle("AutoCompleteLibrary", {
	Text = "Auto Complete Library",
	Default = false,
	Tooltip = "Giúp tự hoàn thành màn giải Puzzle 50 Hotel",
	Callback = function(Value)
		if AutoLibConn then task.cancel(AutoLibConn) AutoLibConn = nil end
		if not Value then return end
		AutoLibConn = task.spawn(function()
			local ok, err = pcall(function()
				local function toggleOn()
					return Toggles.AutoCompleteLibrary and Toggles.AutoCompleteLibrary.Value
				end

				-- chờ vào room 50
				while toggleOn() and tonumber(LocalPlayer:GetAttribute("CurrentRoom")) ~= 50 do
					task.wait(0.3)
				end
				if not toggleOn() then return end

				local rooms = workspace:FindFirstChild("CurrentRooms")
				if not rooms then
					if Notify then Notify("Library: không có CurrentRooms", 3) end
					return
				end
				local room50 = rooms:WaitForChild("50", 15)
				if not room50 then
					if Notify then Notify("Library: room 50 chưa load", 3) end
					return
				end

				local books = {}
				local function collect()
					for _, d in ipairs(room50:GetDescendants()) do
						if d.Name == "LiveHintBook" and not table.find(books, d) then
							table.insert(books, d)
						end
					end
				end

				local function hasPaper()
					local c = LocalPlayer.Character
					return (c and c:FindFirstChild("LibraryHintPaper", true))
						or LocalPlayer.Backpack:FindFirstChild("LibraryHintPaper", true)
				end

				local fire = Firepp or fireproximityprompt
				local t0 = tick()
				while toggleOn() and not hasPaper() and (tick() - t0) < 60 do
					collect()
					for _, book in ipairs(books) do
						if not toggleOn() then return end
						if not book.Parent then continue end
						local part = book.PrimaryPart or book:FindFirstChildWhichIsA("BasePart")
						local char = LocalPlayer.Character
						if part and char then
							char:PivotTo(part.CFrame * CFrame.new(0, 2, 0))
							task.wait(0.15)
							for _, pr in ipairs(book:GetDescendants()) do
								if pr:IsA("ProximityPrompt") and fire then
									pcall(fire, pr)
								end
							end
						end
						task.wait(0.15)
					end
					-- paper / pad trong room
					for _, d in ipairs(room50:GetDescendants()) do
						if d.Name == "LibraryHintPaper" or d.Name == "HintPaper" then
							local pr = d:FindFirstChildWhichIsA("ProximityPrompt", true)
							if pr and fire then pcall(fire, pr) end
						end
					end
					task.wait(0.3)
				end

				if hasPaper() then
					if Notify then Notify("Auto Complete Library: hoàn thành!", 4) end
				else
					if Notify then Notify("Auto Complete Library: hết thời gian / chưa có paper", 4) end
				end
			end)
			if not ok then
				warn("[AutoLibrary]", err)
				if Notify then Notify("Library lỗi: " .. tostring(err), 5) end
			end
		end)
	end,
})

-- ===== Auto Complete Electrical (room 100) =====
local AutoElecConn = nil
HotelFloor:AddToggle("AutoCompleteElectrical", {
	Text = "Auto Complete Electrical Box",
	Default = false,
	Risky = true,
	Tooltip = "Risk! Tự hoàn thành puzzle cửa 100 Hotel — có thể lỗi!",
	Callback = function(Value)
		if AutoElecConn then task.cancel(AutoElecConn) AutoElecConn = nil end
		if not Value then return end
		AutoElecConn = task.spawn(function()
			local ok, err = pcall(function()
				local function toggleOn()
					return Toggles.AutoCompleteElectrical and Toggles.AutoCompleteElectrical.Value
				end
				local function getRoot()
					local c = LocalPlayer.Character
					local h = c and c:FindFirstChildOfClass("Humanoid")
					if c and h and h.Health > 0 then
						return c:FindFirstChild("HumanoidRootPart"), c
					end
					return nil, nil
				end

				local roomNum = tonumber(LocalPlayer:GetAttribute("CurrentRoom"))
				if roomNum ~= 100 then
					if Notify then Notify("Không hỗ trợ — không phải cửa 100!", 3) end
					return
				end

				local rooms = workspace:FindFirstChild("CurrentRooms")
				if not rooms then return end
				local room = rooms:WaitForChild("100", 10)
				if not room then
					if Notify then Notify("Room 100 chưa load", 3) end
					return
				end

				local fire = Firepp or fireproximityprompt
				local fuseErr = {}

				local function nearestPrompt(filterFn)
					local root = getRoot()
					if not root then return nil, 1e9 end
					local best, bd = nil, 1e9
					for _, pr in ipairs(room:GetDescendants()) do
						if pr:IsA("ProximityPrompt") and not fuseErr[pr] and (not filterFn or filterFn(pr)) then
							local parent = pr.Parent
							if not parent then continue end
							local ad = parent:IsA("BasePart") and parent or parent:FindFirstChildWhichIsA("BasePart")
							if ad then
								local d = (ad.Position - root.Position).Magnitude
								if d < bd then best, bd = pr, d end
							end
						end
					end
					return best, bd
				end

				-- Fuse / box
				for _ = 1, 12 do
					if not toggleOn() then return end
					local root, char = getRoot()
					if not root then return end

					local pr, dist = nearestPrompt(function(p)
						local n = string.lower(p.Name .. (p.Parent and p.Parent.Name or ""))
						return n:find("fuse") or n:find("electrical") or n:find("box") or n:find("switch")
					end)
					if not pr then break end

					local parent = pr.Parent
					if not parent then
						fuseErr[pr] = true
						continue
					end
					local ad = parent:IsA("BasePart") and parent or parent:FindFirstChildWhichIsA("BasePart")
					if not ad then
						fuseErr[pr] = true
						continue
					end

					if dist > 50 then
						fuseErr[pr] = true
					else
						local tries = 0
						while pr.Parent and tries < 25 do
							root, char = getRoot()
							if not root or not char then return end
							char:PivotTo(ad.CFrame * CFrame.new(0, 2, 0))
							if fire then pcall(fire, pr) end
							task.wait(0.12)
							tries += 1
							if not pr.Parent or not pr:IsDescendantOf(workspace) then break end
						end
						if pr.Parent and tries >= 25 then
							pcall(function() pr:SetAttribute("FuseErrorInteract", true) end)
							fuseErr[pr] = true
						end
					end
					task.wait(0.15)
				end

				-- Lever + lùi sau character
				do
					local lever = nearestPrompt(function(p)
						local n = string.lower(p.Name .. (p.Parent and p.Parent.Name or ""))
						return n:find("lever") or n:find("pull") or n:find("switch")
					end)
					if lever and lever.Parent then
						local adOk, ad = pcall(function()
							local p = lever.Parent
							return p:IsA("BasePart") and p or p:FindFirstChildWhichIsA("BasePart")
						end)
						if adOk and ad then
							local root, char = getRoot()
							if root and char then
								local look = root.CFrame.LookVector
								char:PivotTo(CFrame.new(root.Position - look * 8, root.Position))
								task.wait(0.1)
								char:PivotTo(ad.CFrame * CFrame.new(0, 2, 0))
								if fire then pcall(fire, lever) end
								for _ = 1, 20 do
									local r, c = getRoot()
									if not r or not c then break end
									local lv = r.CFrame.LookVector
									c:PivotTo(CFrame.new(r.Position - lv * 6, r.Position - lv * 8))
									task.wait(0.1)
								end
							end
						end
					end
				end

				-- Figure ≤25 → bay gần trần (không phụ thuộc Toggles.Flight bắt buộc)
				local figureNames = { FigureRig = true, FigureRagdoll = true, Figure = true }
				local function getFigurePart()
					for _, child in ipairs(workspace:GetChildren()) do
						if figureNames[child.Name] then
							return child.PrimaryPart or child:FindFirstChildWhichIsA("BasePart")
						end
					end
					return nil
				end
				local function figureNear(dist)
					local r = getRoot()
					local p = getFigurePart()
					return r and p and (p.Position - r.Position).Magnitude <= dist
				end

				if figureNear(25) then
					if Toggles.Flight then
						pcall(function() Toggles.Flight:SetValue(true) end)
					end
					for _ = 1, 40 do
						local r, c = getRoot()
						if not r or not c then break end
						local rp = RaycastParams.new()
						rp.FilterType = Enum.RaycastFilterType.Exclude
						local filter = { c }
						local fp = getFigurePart()
						if fp and fp.Parent then table.insert(filter, fp.Parent) end
						rp.FilterDescendantsInstances = filter
						local hit = workspace:Raycast(r.Position, Vector3.new(0, 80, 0), rp)
						local y
						if hit then
							local inst = hit.Instance
							local half = (inst and inst.Size and inst.Size.Y or 2) / 2
							y = hit.Position.Y - half - 3
						else
							y = r.Position.Y + 20
						end
						c:PivotTo(CFrame.new(r.Position.X, y, r.Position.Z))
						r.AssemblyLinearVelocity = Vector3.zero
						if not figureNear(25) then break end
						task.wait(0.05)
					end
					if Toggles.Flight then
						pcall(function() Toggles.Flight:SetValue(false) end)
					end
				end

				-- Key + cửa + breaker
				local root, char = getRoot()
				if root and char then
					for _, d in ipairs(room:GetDescendants()) do
						if d.Name == "Key" or d.Name == "ElectricalKey" or (typeof(d.Name) == "string" and d.Name:find("Key")) then
							local pr = d:FindFirstChildWhichIsA("ProximityPrompt", true)
							local part = d:IsA("BasePart") and d or d:FindFirstChildWhichIsA("BasePart")
							if part then
								char:PivotTo(part.CFrame * CFrame.new(0, 2, 0))
								if pr and fire then pcall(fire, pr) end
							end
						end
					end
					local door = room:FindFirstChild("Door")
					if door then
						char:PivotTo(door:GetPivot() * CFrame.new(0, 1, 2))
						for _, pr in ipairs(door:GetDescendants()) do
							if pr:IsA("ProximityPrompt") and fire then pcall(fire, pr) end
						end
					end
					for _, pr in ipairs(room:GetDescendants()) do
						if pr:IsA("ProximityPrompt") and pr.Parent then
							local n = string.lower(pr.Name .. pr.Parent.Name)
							if n:find("break") or n:find("electric") or n:find("fuse") then
								local ad = pr.Parent:IsA("BasePart") and pr.Parent or pr.Parent:FindFirstChildWhichIsA("BasePart")
								if ad then
									char:PivotTo(ad.CFrame * CFrame.new(0, 2, 0))
									if fire then pcall(fire, pr) end
								end
							end
						end
					end
				end

				-- Elevator
				local elev = room:FindFirstChild("Elevator", true) or room:FindFirstChild("ElevatorDoor", true)
				local okElev = false
				if elev then
					local part = elev:IsA("BasePart") and elev or elev:FindFirstChildWhichIsA("BasePart")
					for _ = 1, 25 do
						local r, c = getRoot()
						if part and r and c then
							c:PivotTo(part.CFrame * CFrame.new(0, 2, 0))
							local elevPr = elev:FindFirstChildWhichIsA("ProximityPrompt", true)
							if elevPr and fire then pcall(fire, elevPr) end
							if (r.Position - part.Position).Magnitude < 8 then
								okElev = true
								break
							end
						end
						task.wait(0.08)
					end
				end
				if not okElev then
					if Notify then Notify("Cooldown!! Auto Hoàn Thành Thất bại!", 5) end
				else
					if Notify then Notify("Đã lên thang máy — chờ win!", 4) end
				end
			end)
			if not ok then
				warn("[AutoElectrical]", err)
				if Notify then Notify("Electrical lỗi: " .. tostring(err), 5) end
			end
		end)
	end,
})
local DeleteFigHotelConn = nil
HotelFloor:AddToggle("DeleteFigureHotels", {
	Text = "Delete Figure Hotels",
	Default = false,
	Tooltip = "Cố gắng kill Figure Void và Vô hiệu hoá Hitbox,Có thể thất bại Cao",
	Callback = function(Value)
		if DeleteFigHotelConn then task.cancel(DeleteFigHotelConn) DeleteFigHotelConn = nil end
		if not Value then return end
		local allow = { [49] = true, [50] = true, [51] = true, [99] = true, [100] = true }
		DeleteFigHotelConn = task.spawn(function()
			while Toggles.DeleteFigureHotels and Toggles.DeleteFigureHotels.Value do
				local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
				if root then
					for _, fig in ipairs(LeafFindFigures(250, root, allow)) do
						local part = fig.PrimaryPart or fig:FindFirstChild("HumanoidRootPart") or fig:FindFirstChildWhichIsA("BasePart")
						if not part then continue end
						if LeafHasNet(part) then
							pcall(function()
								part.Position = Vector3.new(-49999, -49999, -49999)
							end)
						else
							pcall(function()
								for _, p in ipairs(fig:GetDescendants()) do
									if p:IsA("BasePart") then
										p.CanCollide = false
										p.CanTouch = false
									end
								end
								local coll = fig:FindFirstChild("Collision", true) or fig:FindFirstChild("Hitbox", true)
								if coll and coll:IsA("BasePart") then
									coll.Size = Vector3.new(1, 1, 1)
								end
							end)
						end
					end
				end
				task.wait(0.35) -- quét nhẹ
			end
		end)
	end,
})
task.defer(function()
	task.wait(0.35)
	pcall(function()
		local t = Toggles.DeleteFigureHotels
		if not t then return end
		local lbl = t.TextLabel or (t.Object and t.Object:FindFirstChildWhichIsA("TextLabel", true))
		if lbl then lbl.TextSize = math.max(10, (lbl.TextSize or 14) - 1) end
	end)
end)
local AutoDmgFigConn = nil
HotelFloor:AddToggle("AutoDamageFigure", {
	Text = "Auto Damage Figure",
	Default = false,
	Risky = true,
	Tooltip = "Chủ động Đập Figure nếu có cơ Hội, Yêu cầu Networks OwnerShip Luôn có!",
	Callback = function(Value)
		if AutoDmgFigConn then task.cancel(AutoDmgFigConn) AutoDmgFigConn = nil end
		if not Value then return end

		-- tạm tắt GodModeFigure / Delete Figure*
		local saved = {}
		local function pauseRelated(on)
			for _, name in ipairs({
				"GodModeFigure", "DeleteFigureHotels", "DeleteFigureFools",
				"DeleteFigureMine", "DeleteFigureFE",
			}) do
				local t = Toggles[name]
				if t then
					if on then
						saved[name] = t.Value
						if t.Value then t:SetValue(false) end
					else
						if saved[name] then t:SetValue(true) end
					end
				end
			end
		end
		pauseRelated(true)

		AutoDmgFigConn = task.spawn(function()
			local function getRoot()
				local c = LocalPlayer.Character
				local h = c and c:FindFirstChildOfClass("Humanoid")
				if c and h and h.Health > 0 then
					return c:FindFirstChild("HumanoidRootPart"), c
				end
				return nil, nil
			end
			local function findFigure()
				local root = getRoot()
				if not root then return nil end
				local allow = { [49] = true, [50] = true, [51] = true, [99] = true, [100] = true }
				local list = LeafFindFigures and LeafFindFigures(400, root, nil) or {}
				for _, n in ipairs({ "FigureRig", "FigureRagdoll", "Figure" }) do
					local m = workspace:FindFirstChild(n)
					if m then table.insert(list, m) end
				end
				return list[1]
			end
			local function getFigPart(fig)
				return fig and (fig.PrimaryPart or fig:FindFirstChild("HumanoidRootPart") or fig:FindFirstChildWhichIsA("BasePart"))
			end

			local fig = findFigure()
			if not fig then
				if Notify then Notify("Auto Damage Figure: không có Figure — dừng", 3) end
				pauseRelated(false)
				if Toggles.AutoDamageFigure then Toggles.AutoDamageFigure:SetValue(false) end
				return
			end

			local fire = Firepp or fireproximityprompt
			local roomNum = tonumber(LocalPlayer:GetAttribute("CurrentRoom")) or 0

			-- Phòng 49–50: tìm Clock
			if roomNum == 49 or roomNum == 50 then
				local rooms = workspace:FindFirstChild("CurrentRooms")
				local room = rooms and rooms:FindFirstChild(tostring(roomNum))
				local hasClock = LocalPlayer.Backpack:FindFirstChild("AlarmClock")
					or LocalPlayer.Backpack:FindFirstChild("Clock")
					or (LocalPlayer.Character and (LocalPlayer.Character:FindFirstChild("AlarmClock") or LocalPlayer.Character:FindFirstChild("Clock")))
				if not hasClock and room then
					for _, d in ipairs(room:GetDescendants()) do
						local n = string.lower(d.Name)
						if n:find("clock") or n:find("alarm") then
							local part = d:IsA("BasePart") and d or d:FindFirstChildWhichIsA("BasePart")
							local pr = d:FindFirstChildWhichIsA("ProximityPrompt", true)
							local _, char = getRoot()
							if part and char then
								char:PivotTo(part.CFrame * CFrame.new(0, 2, 0))
								task.wait(0.15)
								if pr and fire then pcall(fire, pr) end
							end
						end
					end
					task.wait(0.4)
				end
				-- có clock + đang 49 → TP room 50
				hasClock = LocalPlayer.Backpack:FindFirstChild("AlarmClock")
					or LocalPlayer.Backpack:FindFirstChild("Clock")
					or (LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("AlarmClock"))
				if hasClock and roomNum == 49 then
					local rooms = workspace:FindFirstChild("CurrentRooms")
					local r50 = rooms and rooms:FindFirstChild("50")
					local door = r50 and r50:FindFirstChild("Door")
					local _, char = getRoot()
					if door and char then
						char:PivotTo(door:GetPivot() * CFrame.new(0, 1, 2))
						for _, pr in ipairs(door:GetDescendants()) do
							if pr:IsA("ProximityPrompt") and fire then pcall(fire, pr) end
						end
					end
					task.wait(0.5)
				end
			end

			-- Bay trên đầu Figure 3–5 studs + dùng / drop clock
			local flyConn
			local done = false
			flyConn = RunService.Heartbeat:Connect(function()
				if done or not (Toggles.AutoDamageFigure and Toggles.AutoDamageFigure.Value) then
					if flyConn then flyConn:Disconnect() end
					return
				end
				local root, char = getRoot()
				fig = findFigure()
				local fp = getFigPart(fig)
				if not root or not char or not fp then return end
				local off = 3 + (tick() % 2) -- 3–5
				char:PivotTo(CFrame.new(fp.Position + Vector3.new(0, off, 0)))
				root.AssemblyLinearVelocity = Vector3.zero

				local clock = LocalPlayer.Backpack:FindFirstChild("AlarmClock")
					or LocalPlayer.Backpack:FindFirstChild("Clock")
					or char:FindFirstChild("AlarmClock")
					or char:FindFirstChild("Clock")
				if clock and clock:IsA("Tool") then
					pcall(function()
						local hum = char:FindFirstChildOfClass("Humanoid")
						if hum then hum:EquipTool(clock) end
						clock:Activate()
					end)
					task.defer(function()
						-- nếu còn trong kho → drop; bring dưới chân (trên figure 2 studs từ offset)
						task.wait(0.2)
						local drop = workspace:FindFirstChild("AlarmClock") or workspace:FindFirstChild("Clock")
						if not drop then
							pcall(function()
								if RemotesFolder and RemotesFolder:FindFirstChild("DropItem") then
									RemotesFolder.DropItem:FireServer()
								end
							end)
						end
					end)
				end
				-- bring clock dropped dưới chân player (cao hơn figure \~2)
				for _, d in ipairs(workspace:GetChildren()) do
					if d.Name == "AlarmClock" or d.Name == "Clock" then
						local p = d.PrimaryPart or d:FindFirstChildWhichIsA("BasePart")
						if p then
							pcall(function()
								p.CFrame = CFrame.new(fp.Position + Vector3.new(0, 2, 0))
							end)
						end
					end
				end
			end)

			task.wait(2)
			local part = getFigPart(findFigure())
			local hasNet = part and LeafHasNet and LeafHasNet(part)

			if hasNet and part then
				-- raycast đất, bay 20 studs từ đất, void figure
				local root, char = getRoot()
				if root and char then
					local rp = RaycastParams.new()
					rp.FilterType = Enum.RaycastFilterType.Exclude
					rp.FilterDescendantsInstances = { char, findFigure() }
					local hit = workspace:Raycast(root.Position, Vector3.new(0, -50, 0), rp)
					local groundY = hit and hit.Position.Y or (root.Position.Y - 5)
					char:PivotTo(CFrame.new(root.Position.X, groundY + 20, root.Position.Z))
				end
				pcall(function()
					part.Position = Vector3.new(-49999, -49999, -49999)
				end)
				task.wait(5)
				local p2 = getFigPart(findFigure())
				if p2 and p2.Position.Y < -1000 then
					if Notify then Notify("Damage Figure Success!", 4) end
				else
					if Notify then Notify("Damage Figure: void chưa đủ", 3) end
				end
			else
				-- chờ net 15s
				local t0 = tick()
				while tick() - t0 < 15 and Toggles.AutoDamageFigure and Toggles.AutoDamageFigure.Value do
					part = getFigPart(findFigure())
					if part and LeafHasNet and LeafHasNet(part) then
						pcall(function()
							part.Position = Vector3.new(-49999, -49999, -49999)
						end)
						task.wait(5)
						if Notify then Notify("Damage Figure Success!", 4) end
						done = true
						break
					end
					task.wait(0.3)
				end
				if not done then
					-- pivot ra xa 120 studs + đất
					local root, char = getRoot()
					local fp = getFigPart(findFigure())
					if root and char and fp then
						local dir = (root.Position - fp.Position)
						if dir.Magnitude < 1 then dir = Vector3.new(1, 0, 0) end
						dir = dir.Unit * 120
						local target = fp.Position + dir
						local rp = RaycastParams.new()
						rp.FilterDescendantsInstances = { char }
						local hit = workspace:Raycast(target + Vector3.new(0, 30, 0), Vector3.new(0, -80, 0), rp)
						local y = hit and hit.Position.Y + 3 or target.Y
						char:PivotTo(CFrame.new(target.X, y, target.Z))
					end
					if Notify then Notify("Auto Damage Figure: thất bại (no network 15s)", 4) end
					if Toggles.AutoDamageFigure then Toggles.AutoDamageFigure:SetValue(false) end
				end
			end

			done = true
			if flyConn then flyConn:Disconnect() end
			pauseRelated(false) -- khôi phục GodMode / Delete Figure
		end)
	end,
})
task.defer(function()
	task.wait(0.4)
	pcall(function()
		local t = Toggles.AutoDamageFigure
		if not t then return end
		local lbl = t.TextLabel or (t.Object and t.Object:FindFirstChildWhichIsA("TextLabel", true))
		if lbl then
			lbl.RichText = true
			lbl.Text = '<font color="rgb(255,40,40)">Auto Damage Figure</font>'
		end
	end)
end)
-- ===== Show Seek Path [Hotel] =====
HotelFloor:AddToggle("ShowSeekPathHotel", {
	Text = "Show Seek Path",
	Default = false,
	Tooltip = "Dây Seek Hotel Nối đúng",
})
-- ColorPicker gắn toggle (Obsidian)
pcall(function()
	Toggles.ShowSeekPathHotel:AddColorPicker("ShowSeekPathColor", {
		Text = "Seek Path Color",
		Default = Color3.fromRGB(40, 220, 160),
	})
end)
HotelFloor:AddSlider("ShowSeekPathWidth", {
	Text = "Seek Path Thickness",
	Default = 12,
	Min = 5,
	Max = 40,
	Rounding = 0,
	Suffix = " (x0.01)",
})

local function LeafRefreshHotelSeekPath()
	LeafClearBeams(LeafSeekBeams, nil)
	for _, c in ipairs(SeekPathFolder:GetChildren()) do
		if c.Name == "LeafPathNode" then c:Destroy() end
	end
	LeafPrevSeekNode = nil
	if not (Toggles.ShowSeekPathHotel and Toggles.ShowSeekPathHotel.Value) then return end
	local col = (Options.ShowSeekPathColor and Options.ShowSeekPathColor.Value) or LeafDefaultPathColor()
	local w = ((Options.ShowSeekPathWidth and Options.ShowSeekPathWidth.Value) or 12) / 100
	local rooms = workspace:FindFirstChild("CurrentRooms")
	if not rooms then return end
	-- sort theo khoảng cách tới player để nối tuần tự, đỡ gãy khi cua
	local lights = {}
	for _, d in ipairs(rooms:GetDescendants()) do
		if d.Name == "SeekGuidingLight" and d:IsA("BasePart") then
			table.insert(lights, d)
		end
	end
	local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
	if root then
		table.sort(lights, function(a, b)
			return (a.Position - root.Position).Magnitude < (b.Position - root.Position).Magnitude
		end)
	end
	-- nối theo thứ tự xuất hiện trong room (Name / order) nếu có
	table.sort(lights, function(a, b)
		local ra, rb = a:FindFirstAncestorOfClass("Model"), b:FindFirstAncestorOfClass("Model")
		local na = tonumber(ra and ra.Name) or 0
		local nb = tonumber(rb and rb.Name) or 0
		if na ~= nb then return na < nb end
		return a.Position.Z < b.Position.Z
	end)
	for _, light in ipairs(lights) do
		light:SetAttribute("LeafHighlighted", nil) -- cho phép tạo lại
		LeafPrevSeekNode = LeafMakePathBeam(light, LeafPrevSeekNode, LeafSeekBeams, col, w)
	end
end

if Toggles.ShowSeekPathHotel then
	Toggles.ShowSeekPathHotel:OnChanged(function()
		LeafRefreshHotelSeekPath()
	end)
end
if Options.ShowSeekPathColor then
	Options.ShowSeekPathColor:OnChanged(function()
		local col = Options.ShowSeekPathColor.Value
		for _, b in ipairs(LeafSeekBeams) do
			b.Color = ColorSequence.new(col)
		end
	end)
end
if Options.ShowSeekPathWidth then
	Options.ShowSeekPathWidth:OnChanged(function(v)
		local w = (v or 12) / 100
		for _, b in ipairs(LeafSeekBeams) do
			b.Width0 = w
			b.Width1 = w
		end
	end)
end

-- khi có light mới
table.insert(Connections, workspace.DescendantAdded:Connect(function(v)
	if v.Name ~= "SeekGuidingLight" then return end
	if not (Toggles.ShowSeekPathHotel and Toggles.ShowSeekPathHotel.Value) then return end
	task.defer(function()
		local col = (Options.ShowSeekPathColor and Options.ShowSeekPathColor.Value) or LeafDefaultPathColor()
		local w = ((Options.ShowSeekPathWidth and Options.ShowSeekPathWidth.Value) or 12) / 100
		LeafPrevSeekNode = LeafMakePathBeam(v, LeafPrevSeekNode, LeafSeekBeams, col, w)
	end)
end))
BypassEntityBox:AddToggle('FigureHearing',{
Text = "Anti Figure Hearing",
Default = false,
Callback = function(Value)
if not Value then
RemotesFolder.Crouch:FireServer(false)
else
RemotesFolder.Crouch:FireServer(true)
end
end
})
BypassEntityBox:AddToggle('AntiLag',{
Text = "Anti Lag ",
Default = false,
Tooltip = "Giảm đồ hoạ thành Plastic tránh Tụt FPS",
Callback = function(Value)
if Value then
for _, v in workspace.CurrentRooms:GetDescendants() do
if v:IsA("BasePart") then
v:SetAttribute("Mat", v.Material)
v.Material = "Plastic"
end
end
else
for _, v in workspace.CurrentRooms:GetDescendants() do
if v:IsA("BasePart") then
if v:GetAttribute("Mat") then
v.Material = v:GetAttribute("Mat") or "Plastic"
end
end
end
end
end
})
local HasteHookConn = nil
BypassEntityBox:AddToggle("AntiHaste", {
	Text = "Anti Haste",
	Default = false,
	Risky = true,
	Tooltip = "Phòng chống haste",
	Callback = function(Value)
		if HasteHookConn then
			task.cancel(HasteHookConn)
			HasteHookConn = nil
		end
		if not Value then
			-- khôi phục tên module nếu còn
			pcall(function()
				local folders = {
					ReplicatedStorage:FindFirstChild("ClientModules"),
					ReplicatedStorage:FindFirstChild("ModulesClient"),
					ReplicatedStorage:FindFirstChild("Modules"),
				}
				for _, folder in ipairs(folders) do
					if not folder then continue end
					for _, d in ipairs(folder:GetDescendants()) do
						local ln = string.lower(d.Name)
						if ln == "haste_disabled" or ln == "haste_disabled" then
							d.Name = "Haste"
						elseif ln:find("haste") and ln:find("disabled") then
							d.Name = d.Name:gsub("_?[Dd]isabled", ""):gsub("haste_disabled", "Haste")
						end
					end
				end
			end)
			return
		end

		HasteHookConn = task.spawn(function()
			while Toggles.AntiHaste and Toggles.AntiHaste.Value do
				pcall(function()
					-- 1) Workspace entity: Haste / haste → haste_disabled
					local function disableEnt(obj)
						if not obj or not obj.Parent then return end
						local ln = string.lower(obj.Name)
						if ln:find("haste") and not ln:find("disabled") then
							obj.Name = "haste_disabled"
						end
					end
					disableEnt(workspace:FindFirstChild("Haste"))
					disableEnt(workspace:FindFirstChild("HasteEntity"))
					for _, c in ipairs(workspace:GetChildren()) do
						local ln = string.lower(c.Name)
						if ln:find("haste") and not ln:find("disabled") then
							c.Name = "haste_disabled"
						end
					end
					-- rooms
					local rooms = workspace:FindFirstChild("CurrentRooms")
					if rooms then
						for _, d in ipairs(rooms:GetDescendants()) do
							local ln = string.lower(d.Name)
							if (ln == "haste" or ln:find("haste")) and not ln:find("disabled") then
								if d:IsA("Model") or d:IsA("Folder") or d:IsA("BasePart") then
									d.Name = "haste_disabled"
								end
							end
						end
					end

					-- 2) Module Haste: rename + Destroy (kiểu Anti Dead / Shade_Disabled)
					local folders = {
						ReplicatedStorage:FindFirstChild("ClientModules"),
						ReplicatedStorage:FindFirstChild("ModulesClient"),
						ReplicatedStorage:FindFirstChild("Modules"),
					}
					for _, folder in ipairs(folders) do
						if not folder then continue end
						local em = folder:FindFirstChild("EntityModules") or folder:FindFirstChild("Entity")
						local roots = { folder, em }
						for _, root in ipairs(roots) do
							if not root then continue end
							for _, d in ipairs(root:GetDescendants()) do
								local ln = string.lower(d.Name)
								if ln == "haste" or (ln:find("haste") and not ln:find("disabled") and not ln:find("clock")) then
									pcall(function()
										d.Name = "haste_disabled"
									end)
									-- destroy module script nếu là ModuleScript / LocalScript
									if d:IsA("ModuleScript") or d:IsA("LocalScript") then
										pcall(function() d:Destroy() end)
									end
								end
							end
						end
					end
				end)
				task.wait(0.35)
			end
		end)
	end,
})
task.defer(function()
	task.wait(0.45)
	pcall(function()
		local t = Toggles.AntiHaste
		if not t then return end
		local lbl = t.TextLabel or (t.Object and t.Object:FindFirstChildWhichIsA("TextLabel", true))
		if lbl then
			lbl.RichText = true
			lbl.Text = '<font color="rgb(255,40,40)">Anti Haste</font>'
		end
	end)
end)
local AntiSallyConn = nil
local SallyToyAlign = nil -- AlignPosition cleanup

local function SallyToyCleanup()
	if SallyToyAlign then
		pcall(function()
			if SallyToyAlign.Destroy then SallyToyAlign:Destroy() end
		end)
		SallyToyAlign = nil
	end
	-- xóa attachment / force cũ
	pcall(function()
		for _, inst in ipairs(workspace:GetDescendants()) do
			if inst.Name == "LeafPowerForceDisable" or inst.Name == "LeafSallyAtt0" or inst.Name == "LeafSallyAtt1" then
				inst:Destroy()
			end
		end
	end)
end

BypassEntityBox:AddToggle("AntiSally", {
	Text = "Anti Sally",
	Default = false,
	Risky = true,
	Tooltip = "Rename sally_disabled; 2s còn trong 125 studs → Pivot -29999; SallyToy AlignPosition đầu +2.5",
	Callback = function(Value)
		if AntiSallyConn then
			if typeof(AntiSallyConn) == "RBXScriptConnection" then
				AntiSallyConn:Disconnect()
			else
				task.cancel(AntiSallyConn)
			end
			AntiSallyConn = nil
		end
		SallyToyCleanup()
		if not Value then return end

		local firstSeen = nil

		AntiSallyConn = RunService.Heartbeat:Connect(function()
			if not (Toggles.AntiSally and Toggles.AntiSally.Value) then return end

			local char = LocalPlayer.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			local head = char and (char:FindFirstChild("Head") or root)
			if not root or not head then return end

			-- 1) Rename Sally → sally_disabled
			local function markSally(obj)
				if not obj or not obj.Parent then return end
				local ln = string.lower(obj.Name)
				if ln:find("sally") and not ln:find("disabled") and not ln:find("toy") then
					obj.Name = "sally_disabled"
				end
			end
			markSally(workspace:FindFirstChild("Sally"))
			markSally(workspace:FindFirstChild("SallyRig"))
			markSally(workspace:FindFirstChild("SallyMoving"))
			for _, c in ipairs(workspace:GetChildren()) do
				local ln = string.lower(c.Name)
				if ln:find("sally") and not ln:find("disabled") and not ln:find("toy") then
					c.Name = "sally_disabled"
				end
			end

			-- tìm sally (kể cả đã rename)
			local sally = workspace:FindFirstChild("sally_disabled")
				or workspace:FindFirstChild("Sally")
				or workspace:FindFirstChild("SallyRig")
			if not sally then
				for _, c in ipairs(workspace:GetChildren()) do
					local ln = string.lower(c.Name)
					if ln:find("sally") and not ln:find("toy") then
						sally = c
						break
					end
				end
			end

			if sally then
				local sp = sally.PrimaryPart or sally:FindFirstChild("HumanoidRootPart") or sally:FindFirstChildWhichIsA("BasePart")
				if sp then
					local dist = (sp.Position - root.Position).Magnitude
					if dist <= 125 then
						if not firstSeen then firstSeen = tick() end
						-- sau 2s vẫn trong 125 → Pivot -29999 mỗi frame
						if tick() - firstSeen >= 2 then
							pcall(function()
								if sally.PivotTo then
									sally:PivotTo(CFrame.new(sp.Position.X, -29999, sp.Position.Z))
								else
									sp.CFrame = CFrame.new(sp.Position.X, -29999, sp.Position.Z)
									sp.AssemblyLinearVelocity = Vector3.zero
								end
							end)
						end
					else
						firstSeen = nil
					end
				end
			else
				firstSeen = nil
			end

			-- 2) Sally Toy → AlignPosition bám đầu +2.5
			local toy = char:FindFirstChild("SallyToy")
				or LocalPlayer.Backpack:FindFirstChild("SallyToy")
				or workspace:FindFirstChild("SallyToy")
			if not toy then
				for _, t in ipairs(char:GetChildren()) do
					if t:IsA("Tool") and string.lower(t.Name):find("sally") then toy = t break end
				end
			end
			if not toy then
				for _, t in ipairs(LocalPlayer.Backpack:GetChildren()) do
					if t:IsA("Tool") and string.lower(t.Name):find("sally") then toy = t break end
				end
			end

			if toy then
				local part = toy:IsA("BasePart") and toy
					or toy:FindFirstChild("Handle")
					or toy:FindFirstChildWhichIsA("BasePart")
				if part then
					-- cleanup cũ nếu part đổi
					if not part:FindFirstChild("LeafPowerForceDisable") then
						SallyToyCleanup()
						local att0 = Instance.new("Attachment")
						att0.Name = "LeafSallyAtt0"
						att0.Parent = part
						local att1 = Instance.new("Attachment")
						att1.Name = "LeafSallyAtt1"
						att1.Parent = head
						local ap = Instance.new("AlignPosition")
						ap.Name = "LeafPowerForceDisable"
						ap.Attachment0 = att0
						ap.Attachment1 = att1
						ap.Mode = Enum.PositionAlignmentMode.TwoAttachment
						ap.Responsiveness = 200
						ap.MaxForce = 1000000
						ap.MaxVelocity = 1000
						ap.RigidityEnabled = true
						ap.Parent = part
						SallyToyAlign = ap
					end
					-- mỗi frame: mục tiêu đầu + 2.5 (TwoAttachment dùng att1 offset)
					local att1 = head:FindFirstChild("LeafSallyAtt1")
					if att1 then
						att1.Position = Vector3.new(0, 2.5, 0) -- local offset trên Head
					end
				end
			end
		end)
	end,
})
PlayerColor = Color3.fromRGB(150, 150, 150)
ESPBox:AddToggle('Player', {
Text = "Player",
Default = false,
Callback = function(Value)
for _, v in pairs(Players:GetPlayers()) do
if v ~= LocalPlayer and v.Character then
ESPLibrary:RemoveESP(v.Character)
if Value then
local hum = v.Character:FindFirstChildOfClass("Humanoid")
if hum and hum.Health > 0 then
AddESP(v.Character, v.Name .. " [" .. math.floor((hum.Health / hum.MaxHealth) * 100) .. "%]", PlayerColor)
end
end
end
end
end
}):AddColorPicker("ColorPicker99", {
Default = PlayerColor,
Title = "Player ESP Color",
Callback = function(Value)
PlayerColor = Value
Toggles.Player:SetValue(false)
Toggles.Player:SetValue(true)
end,
})
BypassBox:AddDivider()
BypassBox:AddToggle("InfCrucifix", {
	Text = "Infinite Crucifix",
	Default = false,
	Tooltip = "Risky! Bạn Có thể chết Hoặc mất Crucifix.Yêu cầu FPS trên 35 Ping ổn định.",
	Risky = true,
})

do
	local InfCrucifixDropTable = {
		RushMoving   = 54,
		AmbushMoving = 67,
		A60          = 70,
		GlitchRush   = 120,
		GlitchAmbush = 155,
		A120         = 75,
	}

	local InfCrucifixConnection = nil

	local function LeafInfCrucifixOnChanged(Value)
		if InfCrucifixConnection then
			InfCrucifixConnection:Disconnect()
			InfCrucifixConnection = nil
		end

		if not Value then
			return
		end

		local InfCrucifixRaycastParams = RaycastParams.new()
		InfCrucifixRaycastParams.FilterType = Enum.RaycastFilterType.Blacklist

		InfCrucifixConnection = RunService.RenderStepped:Connect(function()
if not (Toggles.InfCrucifix and Toggles.InfCrucifix.Value) then
				if InfCrucifixConnection then
					InfCrucifixConnection:Disconnect()
					InfCrucifixConnection = nil
				end
				return
			end

			local InfCrucifixCharacter = LocalPlayer.Character
			if not InfCrucifixCharacter then
				return
			end

			local InfCrucifixCollision = InfCrucifixCharacter:FindFirstChild("CollisionPart")
				or InfCrucifixCharacter:FindFirstChild("Collision")
				or InfCrucifixCharacter:FindFirstChild("HumanoidRootPart")
			if not InfCrucifixCollision then
				return
			end

			InfCrucifixRaycastParams.FilterDescendantsInstances = { InfCrucifixCharacter }

			for _, InfCrucifixEntity in ipairs(workspace:GetChildren()) do
				local InfCrucifixMaxDistance = InfCrucifixDropTable[InfCrucifixEntity.Name]
				if not InfCrucifixMaxDistance or not InfCrucifixEntity.PrimaryPart then
					continue
				end

				InfCrucifixEntity.PrimaryPart.CanCollide = true
				InfCrucifixEntity.PrimaryPart.CanQuery = true

				local InfCrucifixOrigin = InfCrucifixCollision.Position
				local InfCrucifixDirection = InfCrucifixEntity.PrimaryPart.Position - InfCrucifixOrigin
				local InfCrucifixRayResult = workspace:Raycast(InfCrucifixOrigin, InfCrucifixDirection, InfCrucifixRaycastParams)

				if not InfCrucifixRayResult or not InfCrucifixRayResult.Instance:IsDescendantOf(InfCrucifixEntity) then
					continue
				end

				local InfCrucifixDistance = (InfCrucifixCollision.Position - InfCrucifixEntity.PrimaryPart.Position).Magnitude
				if InfCrucifixDistance >= InfCrucifixMaxDistance then
					continue
				end

				local InfCrucifixTool = InfCrucifixCharacter:FindFirstChildOfClass("Tool")
				if not InfCrucifixTool or InfCrucifixTool.Name ~= "Crucifix" then
					continue
				end

				task.spawn(function()
					local remotes = RemotesFolder
					if remotes and remotes:FindFirstChild("DropItem") then
						remotes.DropItem:FireServer(InfCrucifixTool)
					end
					task.wait(0.54)
					local InfCrucifixDrops = workspace:FindFirstChild("Drops")
					if not InfCrucifixDrops then
						return
					end

					local InfCrucifixDropped = InfCrucifixDrops:FindFirstChild("Crucifix")
					if not InfCrucifixDropped then
						return
					end

					local InfCrucifixPrompt = InfCrucifixDropped:FindFirstChildOfClass("ProximityPrompt")
					local fire = Firepp or fireproximityprompt
					if InfCrucifixPrompt and fire then
						fire(InfCrucifixPrompt)
					end
				end)
				task.wait(0.6)
			end
		end)
	end

	pcall(function()
		if Toggles.InfCrucifix.OnChanged then
			Toggles.InfCrucifix:OnChanged(LeafInfCrucifixOnChanged)
		end
	end)
	task.defer(function()
		task.wait(0.2)
		if Toggles.InfCrucifix and Toggles.InfCrucifix.Value then
			LeafInfCrucifixOnChanged(true)
		end
	end)
	end
BypassBox:AddDivider()
local Stored = {}
local Names = {
Lock = true,
ChestBoxLocked = true,
Cellar = true,
Chest_Vine = true,
CuttableVines = true,
SkullLock = true,
Toolbox_Locked = true,
Lock1 = true,
Lock2 = true,
}
local function IsInfItemTarget(prompt)
if not prompt or not prompt:IsA("ProximityPrompt") then return false end
if prompt.Name == "FusesPrompt" then return true end
local parent = prompt.Parent
if not parent then return false end
local parentName = parent.Name
local grandParentName = parent.Parent and parent.Parent.Name
if Names[parentName] or (grandParentName and Names[grandParentName]) then return true end
if grandParentName == "Locker_Small_Locked" then return true end
return false
end
local function RestorePrompt(Prompt)
if not Prompt then return end
if Prompt.Parent then
local ExistingPrompt = Prompt.Parent:FindFirstChild("InfPrompt")
if ExistingPrompt then
ExistingPrompt:Destroy()
end
end
Prompt:SetAttribute("InfItems", nil)
Prompt:SetAttribute("Tool", nil)
Prompt:SetAttribute("InfTime", nil)
Prompt.Enabled = true
Prompt.ClickablePrompt = true
end
local function InfPrompt(Prompt)
local Char = LocalPlayer.Character
if not Char then return end
local RootPart = Char:FindFirstChild("HumanoidRootPart")
if not RootPart then return end
local Tool = Char:FindFirstChild("Lockpick") or Char:FindFirstChild("SkeletonKey") or Char:FindFirstChild("Shears")
local Name = Tool and Tool.Name
local TargetPart = Prompt.Parent and (Prompt.Parent:IsA("BasePart") and Prompt.Parent or Prompt.Parent:FindFirstChildWhichIsA("BasePart"))
local Dist = TargetPart and GetDistanceToPlayer(TargetPart.Position) or 999
if Tool and Dist <= (Prompt.MaxActivationDistance + 5) then
if Prompt:GetAttribute("InfItems") and Prompt:GetAttribute("Tool") ~= Name then
RestorePrompt(Prompt)
end
if Prompt:GetAttribute("InfItems") then
local startTime = Prompt:GetAttribute("InfTime") or 0
if (tick() - startTime > 8) or (Dist > Prompt.MaxActivationDistance + 7) then
RestorePrompt(Prompt)
end
return
end
if not Prompt:GetAttribute("InfItems") then
Prompt.Enabled = false
Prompt:SetAttribute("InfItems", true)
Prompt:SetAttribute("Tool", Name)
Prompt:SetAttribute("InfTime", tick())
Prompt.ClickablePrompt = false
local Clone = Prompt:Clone()
Clone.Name = "InfPrompt"
Clone.MaxActivationDistance = Prompt.MaxActivationDistance
Clone.Parent = Prompt.Parent
Clone.Enabled = true
Clone.ClickablePrompt = true
local Con, ConEnded
local function Cleanup()
if Con then Con:Disconnect() end
if ConEnded then ConEnded:Disconnect() end
RestorePrompt(Prompt)
end
ConEnded = Clone.PromptButtonHoldEnded:Connect(function()
task.delay(0.15, function()
if Clone and Clone.Parent then
Cleanup()
end
end)
end)
Con = Clone.Triggered:Connect(function()
if ConEnded then ConEnded:Disconnect() end
if Con then Con:Disconnect() end
if Clone and Clone.Parent then Clone:Destroy() end
if Char:FindFirstChild(Name) then
task.spawn(function()
local Drop = nil
local StartTime = tick()
repeat
RemotesFolder.DropItem:FireServer(Tool)
task.wait(0.01)
local ClosestDist = 15
if workspace:FindFirstChild("Drops") then
for _, v in ipairs(workspace.Drops:GetChildren()) do
if v.Name == Name then
local d = GetDistanceToPlayer(v:GetPivot().Position)
if d < ClosestDist then
ClosestDist = d
Drop = v
end
end
end
end
until Drop or not Char:FindFirstChild(Name) or (tick() - StartTime) > 2.5
local firePromptFunc = Firepp or fireproximityprompt
if Name == "Shears" then
if firePromptFunc then firePromptFunc(Prompt) end
if Drop then
local DropPrompt = Drop:FindFirstChildWhichIsA("ProximityPrompt", true)
if DropPrompt and firePromptFunc then firePromptFunc(DropPrompt) end
end
else
if Drop then
local DropPrompt = Drop:FindFirstChildWhichIsA("ProximityPrompt", true)
if DropPrompt and firePromptFunc then firePromptFunc(DropPrompt) end
end
if firePromptFunc then firePromptFunc(Prompt) end
end
RestorePrompt(Prompt)
end)
else
RestorePrompt(Prompt)
end
end)
end
else
if Prompt:GetAttribute("InfItems") then
RestorePrompt(Prompt)
end
end
end
BypassBox:AddLabel("If Infinite Items doesn't work with Auto-Interact (R), it will work with the default game bind (E). Just keep tapping it",true)
BypassBox:AddToggle('InfItems',{
Text = "Infinite Items",
Callback = function(Value)
if Value then
for _, v in pairs(workspace.CurrentRooms:GetDescendants()) do
if IsInfItemTarget(v) then
table.insert(Stored, v)
end
end
else
for _, Prompt in pairs(workspace.CurrentRooms:GetDescendants()) do
if Prompt:IsA("ProximityPrompt") and Prompt:GetAttribute("InfItems") then
RestorePrompt(Prompt)
end
end
table.clear(Stored)
end
end
})
local InfParams = RaycastParams.new()
InfParams.FilterType = Enum.RaycastFilterType.Exclude
local AutoInteract = 0
local AutoLibrary = 0
local AutoAnchorSolver  = 0
local NotifyCode = 0
local InfItemsDelay = 0
local PlayerESP = 0
local DoorReach = 0
table.insert(Connections,RunService.RenderStepped:Connect(function(dt)
AutoInteract += dt
NotifyCode += dt
AutoAnchorSolver += dt
InfItemsDelay += dt
PlayerESP += dt
AutoLibrary += dt
DoorReach += dt
local isAlive = LocalPlayer:GetAttribute("Alive")
if not isAlive then
	if Toggles.InfRevive and Toggles.InfRevive.Value and RemotesFolder then
		pcall(function() RemotesFolder.Revive:FireServer() end)
	end
	if CollisionClone then CollisionClone = nil end
	-- KHÔNG return — vẫn chạy phần dưới nếu còn Character
end

if Camera ~= workspace.CurrentCamera then
	Camera = workspace.CurrentCamera
end

local char = LocalPlayer.Character
local hum = char and char:FindFirstChildOfClass("Humanoid")
local root = char and char:FindFirstChild("HumanoidRootPart")

if isAlive ~= false and char and hum then
	if not char:GetAttribute("Climbing") and Toggles.EnableMovementSpeed and Toggles.EnableMovementSpeed.Value then
		hum.WalkSpeed = Options.MovementSpeed.Value
	elseif char:GetAttribute("Climbing") and Toggles.EnableClimbingSpeed and Toggles.EnableClimbingSpeed.Value then
		hum.WalkSpeed = Options.ClimbingSpeed.Value
	end
end

if Toggles.ThirdPerson and Toggles.ThirdPerson.Value and Camera then
	local x = (Options.X and Options.X.Value) or 2
	local y = (Options.Y and Options.Y.Value) or 0
	local z = (Options.Z and Options.Z.Value) or 6
	Camera.CFrame = Camera.CFrame * CFrame.new(x, y, z)
end

if char then
for _, v in pairs(char:GetChildren()) do
if v:IsA("Accessory") then
local handle = v:FindFirstChild("Handle")
if handle then
(Toggles.ThirdPerson and Toggles.ThirdPerson.Value) and 0 or 1
end
end
end
Camera.FieldOfView = Options.FOV.Value
if Toggles.Freecam.Value then
local char = LocalPlayer.Character
local hum = char and char:FindFirstChild("Humanoid")
local root = char and char:FindFirstChild("HumanoidRootPart")
if root and not root.Anchored then root.Anchored = true end
if not workspace:FindFirstChild("FreecamPart") then
local part = Instance.new("Part")
part.Name = "FreecamPart"
part.Size = Vector3.new(0.01, 0.01, 0.01)
part.Transparency = 1
part.CanCollide = false
part.Anchored = true
part.CFrame = Camera.CFrame
part.Parent = workspace
LocalPlayer:SetAttribute("fc_om", LocalPlayer.CameraMinZoomDistance)
LocalPlayer:SetAttribute("fc_ox", LocalPlayer.CameraMaxZoomDistance)
LocalPlayer.CameraMinZoomDistance = 0
LocalPlayer.CameraMaxZoomDistance = 0
local rx, ry, rz = Camera.CFrame:ToOrientation()
LocalPlayer:SetAttribute("fc_p", math.deg(rx))
LocalPlayer:SetAttribute("fc_y", math.deg(ry))
end
local fcPart = workspace:FindFirstChild("FreecamPart")
local curCam = Camera
if fcPart and curCam then
local delta = UserInputService:GetMouseDelta()
local sensitivity = UserInputService.KeyboardEnabled and 0.3 or 0.6
local pitch = (LocalPlayer:GetAttribute("fc_p") or 0) - (delta.Y * sensitivity)
local yaw = (LocalPlayer:GetAttribute("fc_y") or 0) - (delta.X * sensitivity)
pitch = math.clamp(pitch, -80, 80)
LocalPlayer:SetAttribute("fc_p", pitch)
LocalPlayer:SetAttribute("fc_y", yaw)
fcPart.CFrame = CFrame.new(fcPart.Position) * CFrame.fromOrientation(math.rad(pitch), math.rad(yaw), 0)
curCam.CFrame = fcPart.CFrame
curCam.Focus = curCam.CFrame * CFrame.new(0, 0, -10)
if hum and hum.MoveDirection.Magnitude > 0 then
local speed = 75
local moveVec = hum.MoveDirection
local localMove = curCam.CFrame:VectorToObjectSpace(moveVec)
local finalMove = (curCam.CFrame.RightVector * localMove.X) + (curCam.CFrame.LookVector * -localMove.Z)
fcPart.Position = fcPart.Position + (finalMove * speed * dt)
end
end
end
if Toggles.DeleteFigureFE and Toggles.DeleteFigureFE.Value and Figures then
for _, v in pairs(Figures) do
local Root = v:FindFirstChild("Root")
if not IsNetworkOwner then
Notify("Xin lỗi Bạn! executor không hỗ trợ Delete Figure Vì isnetworkowner", 5)
Toggles.DeleteFigureFE:SetValue(false)
end
if Root and isnetworkowner(Root) then
if Root:FindFirstChild("BodyForce") then
Root.BodyForce.Force = Vector3.new(0, -50000, 0)
else
Root:PivotTo(CFrame.new(0, -50000, 0))
end
for _, part in pairs(v:GetDescendants()) do
if part:IsA("BasePart") and part.CanCollide then
part.CanCollide = false
part.Anchored = false
end
end
if Root.Position.Y < -1000 and not v:GetAttribute("Deleted") then
Notify("Deleted Figure Successfully", 4)
v:SetAttribute("Deleted", true)
end
end
end
end
if Toggles.AutoAnchorSolver.Value and LatestRoom.Value == 50 and AutoAnchorSolver > 0.5  then
AutoAnchorSolver = 0
local Hint = LocalPlayer.PlayerGui.MainUI:FindFirstChild("AnchorHintFrame")
if Anchors and Hint and Hint.Visible then
local ID = Hint.AnchorCode.Text
for _, v in pairs(Anchors) do
if v:FindFirstChild("Sign") and v.Sign.TextLabel.Text == ID then
local Code = Hint.Code.Text
local Note = v:FindFirstChild("Note")
local NoteText = Note and Note.SurfaceGui.TextLabel.Text or ""
local Mod = tonumber(string.match(NoteText, "%d+")) or 0
local Final = ""
for i = 1, #Code do
local Digit = tonumber(string.sub(Code, i, i)) or 0
local Res = string.find(NoteText, "+") and (Digit + Mod) % 10 or (Digit - Mod) % 10
Final = Final .. tostring(Res < 0 and Res + 10 or Res)
end
local Dis = (LocalPlayer.Character.HumanoidRootPart.Position - v:GetPivot().Position).Magnitude
if Dis < 20 then
local AnchorRemote = v:FindFirstChildOfClass("RemoteFunction")
if AnchorRemote then
AnchorRemote:InvokeServer(tostring(Code))
end
Notify("Anchor " .. Final, 1)
end
end
end
end
end
if Toggles.AutoMinecart.Value and Camera:FindFirstChild("MinecartRig") then
if LatestRoom.Value < 49 then
if not LocalPlayer:GetAttribute("NotifyMinecart") then
Notify("[Auto Minecart] DONT MOVE", 5)
LocalPlayer:SetAttribute("NotifyMinecart", true)
end
local Root = LocalPlayer.Character.HumanoidRootPart
local ClosestDuckDist = math.huge
for _, v in pairs(DuckBoards) do
local Dist = GetDistanceToPlayer(v:GetPivot().Position)
if Dist < ClosestDuckDist then
ClosestDuckDist = Dist
end
end
if RequiredMainGame.crouching ~= (ClosestDuckDist < 30) then
RequiredMainGame.crouching = (ClosestDuckDist < 30)
end
local CurrentNode = nil
local MinDist = math.huge
for _, Node in pairs(Nodes) do
if Node:GetAttribute("ForceConnect") then
local Dist = (Root.Position - Node.Position).Magnitude
if Dist < MinDist then
MinDist = Dist
CurrentNode = Node
end
end
end
if CurrentNode then
local CurrentNum = tonumber(string.match(CurrentNode.Name, "%d+"))
if CurrentNum then
local Node1
for _, Node in pairs(Nodes) do
if Node.Name == "MinecartNode" .. tostring(CurrentNum + 3) then
Node1 = Node
break
end
end
if Node1 then
local DistToNode = GetDistanceToPlayer(CurrentNode.Position)
if DistToNode > 30 then
require(LocalPlayer.PlayerScripts.PlayerModule):GetControls().GetMoveVector = function()
return Vector3.new(0, 0, -1)
end
else
local DirectionToNode = (CurrentNode.Position - Node1.Position).Unit
local Dot = DirectionToNode:Dot(CurrentNode.CFrame.RightVector)
require(LocalPlayer.PlayerScripts.PlayerModule):GetControls().GetMoveVector = function()
if Dot > 0.15 then
return Vector3.new(1, 0, 0)
elseif Dot < -0.15 then
return Vector3.new(1, 0, 0)
end
return Vector3.new(0, 0, -1)
end
end
end
end
end
elseif LatestRoom.Value >= 50 then
if LocalPlayer:GetAttribute("NotifyMinecart") then
Notify("[Auto Minecart] YOU CAN MOVE", 5)
LocalPlayer:SetAttribute("NotifyMinecart", false)
end
Toggles.AutoMinecart:SetValue(false)
require(LocalPlayer.PlayerScripts.PlayerModule):GetControls().GetMoveVector = Control
end
end
if Toggles.InfItems and Toggles.InfItems.Value and InfItemsDelay > 0.15 then
InfItemsDelay = 0
for _, Prompt in pairs(Stored) do
InfPrompt(Prompt)
end
end
if Toggles.NotifyLibraryCode.Value and NotifyCode >  5 then
NotifyCode = 0
local Code = GetLibraryCode()
if Code and LatestRoom.Value == 50 then
Notify("Code " .. Code)
end
end
if Toggles.Flight and Toggles.Flight.Value then
if not LocalPlayer.Character.HumanoidRootPart:FindFirstChild("FlightVelocity") then
local Velocity = Instance.new("BodyVelocity", LocalPlayer.Character.HumanoidRootPart)
Velocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
Velocity.Velocity = Vector3.zero
Velocity.Name = "FlightVelocity"
Velocity.P = math.huge
end
if OldAccel then
LocalPlayer.Character.HumanoidRootPart.CustomPhysicalProperties = OldAccel
end
local moveDir = LocalPlayer.Character.Humanoid.MoveDirection
local flatLook = Camera.CFrame.LookVector * Vector3.new(1, 0, 1)
if flatLook.Magnitude < 0.001 then
flatLook = Camera.CFrame.UpVector * Vector3.new(1, 0, 1) * math.sign(-Camera.CFrame.LookVector.Y)
end
local flatCam = CFrame.lookAt(Vector3.zero, flatLook)
local localInput = flatCam:VectorToObjectSpace(moveDir)
LocalPlayer.Character.HumanoidRootPart:FindFirstChild("FlightVelocity").Velocity = Camera.CFrame:VectorToWorldSpace(localInput) * Options.FlightSpeed.Value
end
	-- ===== Auto Position Spoof (Always On / Entity Spam) =====
if Toggles.AutoPositionSpoof and Toggles.AutoPositionSpoof.Value then
	local mode = "Entity Spam"
	if Options.AutoPositionSpoofMode and Options.AutoPositionSpoofMode.Value then
		mode = Options.AutoPositionSpoofMode.Value
	end
	if mode == "Always On" then
		if Toggles.Godmode and not Toggles.Godmode.Value then
			Toggles.Godmode:SetValue(true)
		end
		getgenv().LeafAutoSpoofed = true
	else
		local monsterAround = IsSpoofMonsterAround()
		if monsterAround and not getgenv().LeafLastMonsterAround then
			getgenv().LeafLastMonsterAround = true
			getgenv().LeafAutoSpoofed = true
			if Toggles.Godmode and not Toggles.Godmode.Value then
				Toggles.Godmode:SetValue(true)
			end
		elseif (not monsterAround) and getgenv().LeafLastMonsterAround then
			getgenv().LeafLastMonsterAround = false
			if getgenv().LeafAutoSpoofed and Toggles.Godmode and Toggles.Godmode.Value then
				Toggles.Godmode:SetValue(false)
			end
			getgenv().LeafAutoSpoofed = false
		end
	end
end
if Toggles.Immortal and Toggles.Immortal.Value then
	if LeafApplyImmortal then
		LeafApplyImmortal(LocalPlayer.Character, true)
	end
end
if (Toggles.AntiNoise and Toggles.AntiNoise.Value)
	or (Toggles.LowerPositionTV and Toggles.LowerPositionTV.Value)
	or (Toggles.BypassOverthrowTV and Toggles.BypassOverthrowTV.Value) then
	local char = LocalPlayer.Character
	if char then
		for _, child in ipairs(char:GetChildren()) do
			if child:IsA("Tool") or child:IsA("Model") then
				local n = child.Name
				if n == "TV_Stand" or n == "Noise_TV" or n == "NoiseTV" or n == "TV" then
					if Toggles.LowerPositionTV and Toggles.LowerPositionTV.Value then
						LeafLowerTV(child)
					elseif Toggles.BypassOverthrowTV and Toggles.BypassOverthrowTV.Value then
						LeafOverthrowTV(child)
					elseif Toggles.AntiNoise and Toggles.AntiNoise.Value then
						LeafLowerTV(child) -- mặc định hạ void khi Anti Noise
					end
				end
			end
		end
	end
end
if Toggles.Godmode and Toggles.Godmode.Value then
	local char = LocalPlayer.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local coll = char and char:FindFirstChild("Collision")
	local collPart = char and char:FindFirstChild("CollisionPart")
	local floorVal = Floor and Floor.Value
	local isFool = (floorVal == "Fools" or floorVal == "OldHotel")
	-- CollisionClone
	if char and not char:FindFirstChild("CollisionClone") then
		local src = char:FindFirstChild("CollisionPart") or coll
		if src then
			local clone = src:Clone()
			clone.Name = "CollisionClone"
			clone.CanCollide = false
			clone.Anchored = false
			clone.Parent = char
			if clone:FindFirstChild("CollisionCrouch") then
				clone.CollisionCrouch:Destroy()
			end
		end
	end
	local clone = char and char:FindFirstChild("CollisionClone")

	if not isFool and root and hum then
		-- giữ hip thấp
		if hum.HipHeight ~= 0.05 then
			hum.HipHeight = 0.05
		end
		-- C1 offset
		if char:FindFirstChild("LowerTorso") and char.LowerTorso:FindFirstChild("Root") then
			local orig = getgenv().LeafOriginalC1 or CFrame.new()
			char.LowerTorso.Root.C1 = orig * CFrame.new(0, -2.346, 0)
		end
		-- Collision Y spoof
		local SpoofY = 2.328
		if coll then
			coll.Position = root.Position + Vector3.new(0, SpoofY, 0)
			coll.CanCollide = false
			if coll:FindFirstChild("CollisionCrouch") then
				coll.CollisionCrouch.Position = root.Position + Vector3.new(0, 1.328, 0)
				coll.CollisionCrouch.CanCollide = false
			end
		end
		if collPart then
			collPart.Position = root.Position + Vector3.new(0, SpoofY, 0)
		end
		if clone then
			clone.Position = root.Position + Vector3.new(0, SpoofY, 0)
			clone.CanCollide = false
		end
	elseif isFool and root and coll then
		-- Fools: SpoofOffset kiểu entity  — chỉ đẩy Collision cao nếu cần
		coll.CanCollide = false
	end
-- Virtual collision Figure — [ĐOẠN 1] mỗi frame khi bật (Abysall)
if Toggles.VirtualCollisionFigure and Toggles.VirtualCollisionFigure.Value then
	local char = LocalPlayer.Character
	local RootPart = char and char:FindFirstChild("HumanoidRootPart")
	local Collision = char and char:FindFirstChild("Collision")
	if RootPart and Collision then
		Collision.Position = RootPart.Position + Vector3.new(0, 200, 0)
	end
end
end
if not LocalPlayer.Character:FindFirstChild("CollisionClone") then
if LocalPlayer.Character:FindFirstChild("CollisionPart") then
CollisionClone = LocalPlayer.Character.CollisionPart:Clone()
CollisionClone.Parent = LocalPlayer.Character
CollisionClone.Name = "CollisionClone"
CollisionClone.RootPriority = 127
CollisionClone.Anchored = false
CollisionClone.CanCollide = false
if CollisionClone:FindFirstChild("CollisionCrouch") then
CollisionClone:FindFirstChild("CollisionCrouch"):Destroy()
end
end
end
-- God Mode Figure
if Toggles.GodModeFigure and Toggles.GodModeFigure.Value then
	local mode = (Options.GodModeFigureMode and Options.GodModeFigureMode.Value) or "Flying Body"
	local char = LocalPlayer.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local figNear, figDist = false, 999
	if root then
		for _, n in ipairs({ "FigureRig", "FigureRagdoll", "Figure" }) do
			local m = workspace:FindFirstChild(n, true)
			local p = m and (m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart"))
			if p then
				local d = (p.Position - root.Position).Magnitude
				if d < figDist then figDist = d end
				if d <= (mode == "Step Block" and 31 or 25) then figNear = true end
			end
		end
	end
	if mode == "Flying Body" then
		if figNear and root then
			local targetY = root.Position.Y -- giữ offset +11 từ lúc phát hiện
			if not getgenv().LeafGodFigY then
				getgenv().LeafGodFigY = root.Position.Y + 11
			end
			char:PivotTo(CFrame.new(root.Position.X, getgenv().LeafGodFigY, root.Position.Z))
			root.AssemblyLinearVelocity = Vector3.zero
			root.AssemblyAngularVelocity = Vector3.zero
			if Toggles.Flight and not Toggles.Flight.Value then
				-- optional: không bắt buộc bật toggle Flight
			end
		else
			getgenv().LeafGodFigY = nil
		end
	else
		-- Step Block
		local part = workspace:FindFirstChild("LeafGodFigBlock")
		if not part then
			part = Instance.new("Part")
			part.Name = "LeafGodFigBlock"
			part.Anchored = true
			part.CanCollide = true
			part.Material = Enum.Material.Glass
			part.Color = Color3.fromRGB(50, 205, 50)
			part.Transparency = 0.35
			part.Size = Vector3.new(6, 1, 6)
			part.Parent = workspace
		end
		if figNear and root then
			if not getgenv().LeafGodFigBlockY then
				getgenv().LeafGodFigBlockY = root.Position.Y
			end
			local base = getgenv().LeafGodFigBlockY
			local elev = math.min(13, (getgenv().LeafGodFigElev or 0) + 6.5 * (dt or 0.016))
			getgenv().LeafGodFigElev = elev
			part.Transparency = 0.35
			part.CanCollide = true
			part.Position = Vector3.new(root.Position.X, base + elev - 0.5, root.Position.Z)
		else
			getgenv().LeafGodFigElev = 0
			getgenv().LeafGodFigBlockY = nil
			if part then
				part.Transparency = 1
				part.CanCollide = false
				part.Position = Vector3.new(0, -500, 0)
			end
		end
	end
end
if not HookMeta then
if Toggles.FigureHearing and Toggles.FigureHearing.Value then
if RemotesFolder:FindFirstChild("Crouch") then
RemotesFolder.Crouch:FireServer(true)
end
end
end
if Toggles.AutoLibraryCode.Value then
if LatestRoom.Value == 50 then
local Code = GetLibraryCode()
if Code then
if Toggles.BruteForceLibCode.Value and string.find(Code, "_") then
local Bruted = ""
for i = 1, #Code do
local char = string.sub(Code, i, i)
Bruted ..= (char == "_" and math.random(0, 9) or char)
end
Code = Bruted
end
PL:FireServer(Code)
end
end
end
if Toggles.DoorReach and Toggles.DoorReach.Value and DoorReach > 0.15 then
	DoorReach = 0
	local Rooms = workspace:FindFirstChild("CurrentRooms")
	local Room = Rooms and Rooms:FindFirstChild(tostring(tonumber(LatestRoom.Value) or 0))
	local Door = Room and Room:FindFirstChild("Door")
	if Door then
		for _, p in ipairs(Door:GetDescendants()) do
			if p:IsA("ProximityPrompt") then
				if not p:GetAttribute("DoorRange_Old") then
					p:SetAttribute("DoorRange_Old", p.MaxActivationDistance)
				end
				p.MaxActivationDistance = math.max(p:GetAttribute("DoorRange_Old") * 2.5, 30)
			end
		end
		local doorPart = Door:FindFirstChild("Door")
		if doorPart and Door.Parent and Door.Parent.Name ~= "101" and GetDistanceToPlayer(doorPart.Position) < 30 then
			if Door:FindFirstChild("ClientOpen") then
				Door.ClientOpen:FireServer()
			end
		end
	end
end
if Toggles.NoAcc and Toggles.NoAcc.Value then
if not (Toggles.Flight and Toggles.Flight.Value) then
		if LocalPlayer.Character.HumanoidRootPart.CustomPhysicalProperties ~= PhysicalProperties.new(100, 0.1, 0.1, 0.1, 0.1) then
			LocalPlayer.Character.HumanoidRootPart.CustomPhysicalProperties = PhysicalProperties.new(100, 0.1, 0.1, 0.1, 0.1)
		end
	end
end
if Toggles.EnableJump and Toggles.EnableJump.Value then
	if not LocalPlayer.Character:GetAttribute("CanJump") then
		LocalPlayer.Character:SetAttribute("CanJump", true)
	end
end
if (Toggles.AutoInteract and Toggles.AutoInteract.Value)
	or (Options.AutoInteractKeybind and Options.AutoInteractKeybind:GetState()) then
	AutoInteract = AutoInteract + (dt or 0.016)
	local interactDelay = (Options.AutoInteractDelay and Options.AutoInteractDelay.Value) or 0.06
	if AutoInteract >= interactDelay then
		AutoInteract = 0
		local char = LocalPlayer.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local fireppFunc = Firepp or fireproximityprompt
		if root and fireppFunc then
			local hrpPos = root.Position
			local reachDist = (Options.AutoInteractreach and Options.AutoInteractreach.Value) or 12
			local function tryPrompt(prompt)
				if not prompt or not prompt:IsA("ProximityPrompt") then return end
				if PromptIgnore[prompt.Name] then return end
				local parent = prompt.Parent
				if not parent then return end
				if parent.Name == "SeatPart" or parent.Name == "Seat" or parent.Name == "Chair"
					or parent:IsA("Seat") or parent:IsA("VehicleSeat") then return end
				if parent.Name == "Padlock" or parent:GetAttribute("JeffShop") then return end
				if parent.Name == "KeyObtainFake" or parent.Name == "Mandrake" then return end
				if parent.Name == "GoldPile" and Floor and Floor.Value == "Fools" then return end
				if prompt:GetAttribute("InfItems") and prompt.Name ~= "InfPrompt" then return end
				local last = AutoInteractCooldowns[prompt]
				if last and (tick() - last) < 0.12 then return end
				local targetPart = parent:IsA("BasePart") and parent
					or (parent:IsA("Model") and (parent.PrimaryPart or parent:FindFirstChildWhichIsA("BasePart")))
				if not targetPart then return end
				if (hrpPos - targetPart.Position).Magnitude > reachDist then return end
				-- boost range tạm
				if not prompt:GetAttribute("LeafMaxOld") then
					prompt:SetAttribute("LeafMaxOld", prompt.MaxActivationDistance)
				end
				prompt.MaxActivationDistance = math.max(prompt.MaxActivationDistance, reachDist + 2)
				prompt.RequiresLineOfSight = false
				pcall(function()
					-- hold để prompt HoldDuration
					fireppFunc(prompt)
					if typeof(fireppFunc) == "function" then
						pcall(fireppFunc, prompt, true) -- một số executor: (prompt, hold)
					end
				end)
				AutoInteractCooldowns[prompt] = tick()
			end
			local rooms = workspace:FindFirstChild("CurrentRooms")
			if rooms then
				for _, prompt in ipairs(rooms:GetDescendants()) do
					tryPrompt(prompt)
				end
			end
			-- prompt gần nhân vật (item trên người / drops)
			if char then
				for _, prompt in ipairs(char:GetDescendants()) do
					tryPrompt(prompt)
				end
			end
			local drops = workspace:FindFirstChild("Drops")
			if drops then
				for _, prompt in ipairs(drops:GetDescendants()) do
					tryPrompt(prompt)
				end
			end
		end
	end
end
-- Bring Item (bám đầu, không delay)
if Toggles.BringItem and Toggles.BringItem.Value then
	local char = LocalPlayer.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if root then
		local headCF = root.CFrame * CFrame.new(0, 2.75, 0)
		local function isPickupModel(obj)
			if not obj or not obj:IsA("Model") then return false end
			if not BringItemNames[obj.Name] then return false end
			-- phải có prompt nhặt (tránh model map trùng tên)
			if not obj:FindFirstChildWhichIsA("ProximityPrompt", true) then return false end
			return true
		end
		local function bringOne(obj)
			if not isPickupModel(obj) then return end
			local part = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
			if not part then return end
			if (part.Position - root.Position).Magnitude > 14.5 then return end
			pcall(function()
				for _, p in ipairs(obj:GetDescendants()) do
					if p:IsA("BasePart") then
						if not LeafBrought[p] then
							LeafBrought[p] = {
								canCollide = p.CanCollide,
								massless = p.Massless,
								anchored = p.Anchored,
							}
						end
						p.CanCollide = false
						p.Massless = true
						p.AssemblyLinearVelocity = Vector3.zero
						p.AssemblyAngularVelocity = Vector3.zero
					end
				end
				obj:PivotTo(headCF)
			end)
		end
		local drops = workspace:FindFirstChild("Drops")
		if drops then
			for _, it in ipairs(drops:GetChildren()) do bringOne(it) end
		end
		local rooms = workspace:FindFirstChild("CurrentRooms")
		local room = rooms and rooms:FindFirstChild(tostring(LocalPlayer:GetAttribute("CurrentRoom") or ""))
		if room then
			for _, it in ipairs(room:GetChildren()) do -- GetChildren: không duyệt mọi part
				bringOne(it)
				-- item thường nằm trong Assets/Props 1 tầng
				if it:IsA("Folder") or it:IsA("Model") then
					for _, ch in ipairs(it:GetChildren()) do
						bringOne(ch)
					end
				end
			end
		end
	end
end
if Toggles.FarmGlitchCube and Toggles.FarmGlitchCube.Value and GlitchFarmActive then
	local char = LocalPlayer.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not root then
		-- không return khỏi RenderStepped — chỉ bỏ farm frame này
	else
		local spam = false
		for _, n in ipairs({"RushMoving","AmbushMoving","A60","A120","GlitchRush","GlitchAmbush","BackdoorRush"}) do
			local ent = workspace:FindFirstChild(n)
			if ent then
				local pp = ent.PrimaryPart or ent:FindFirstChildWhichIsA("BasePart")
				if pp and (pp.Position - root.Position).Magnitude < 90 then
					spam = true
					break
				end
			end
		end
		if spam then
			if Notify then Notify("Farm Glitch: ENTITY GẦN — TẮT", 4) end
			Toggles.FarmGlitchCube:SetValue(false)
		else
			for _, name in ipairs({"Collision", "CollisionPart", "CollisionClone"}) do
				local p = char:FindFirstChild(name)
				if p and p:IsA("BasePart") then p.CanCollide = false end
			end
			-- BodyVelocity (không BodyGyro)
			local bv = root:FindFirstChild("LeafGlitchBV")
			if not bv or not bv:IsA("BodyVelocity") then
				if bv then bv:Destroy() end
				bv = Instance.new("BodyVelocity")
				bv.Name = "LeafGlitchBV"
				bv.MaxForce = Vector3.new(1e5, 1e4, 1e5)
				bv.P = 5000
				bv.Parent = root
			end
			local right = root.CFrame.RightVector
			bv.Velocity = Vector3.new(right.X * 90, 12, right.Z * 90)
			-- backup CFrame nếu BV bị nuốt
			root.CFrame = root.CFrame + Vector3.new(right.X * 1.2, 0.05, right.Z * 1.2)
			if hum then hum.PlatformStand = false end
		end
	end
end

-- Wasteful Tool Others (Leaf Spam Other Tools)
do
	local wasteOn = Toggles.WastefulToolOthers and Toggles.WastefulToolOthers.Value
	local keyOn = Options.WastefulToolOthersKey and Options.WastefulToolOthersKey:GetState()
	if wasteOn or keyOn then
		for _, plr in pairs(Players:GetPlayers()) do
			if plr ~= LocalPlayer then
				pcall(function()
					if plr:FindFirstChild("Backpack") then
						for _, tool in pairs(plr.Backpack:GetChildren()) do
							if tool:IsA("Tool") then
								local re = tool:FindFirstChildOfClass("RemoteEvent")
								if re then
									re:FireServer()
								end
							end
						end
					end
					if plr.Character then
						local toolRemote = plr.Character:FindFirstChild("Remote", true)
						if toolRemote and toolRemote:IsA("RemoteEvent") then
							toolRemote:FireServer()
						end
					end
				end)
			end
		end
	end
end
-- Giữ Upside Down mỗi frame (game có thể reset Rotation)
-- Upside Down (ép mỗi frame)
if Toggles.UpsideDown and Toggles.UpsideDown.Value then
	local char = LocalPlayer.Character
	local coll = char and char:FindFirstChild("Collision")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if coll then
		local rot = coll.Rotation
		coll.Rotation = Vector3.new(rot.X, rot.Y, -90)
	end
	if root then
		local pos = root.Position
		local look = root.CFrame.LookVector * Vector3.new(1, 0, 1)
		if look.Magnitude < 0.05 then look = Vector3.new(0, 0, -1) else look = look.Unit end
		root.CFrame = CFrame.lookAt(pos, pos + look) * CFrame.Angles(math.rad(180), 0, 0)
	end
end
do
	local eyesOn = Toggles.EyesDamage and Toggles.EyesDamage.Value
	local lookOn = Toggles.LookmanDamage and Toggles.LookmanDamage.Value
	if (eyesOn or lookOn) and MotorReplication then
		local hasEyes = workspace:FindFirstChild("Eyes")
			or workspace:FindFirstChild("Lookman")
			or workspace:FindFirstChild("EyesRushMode")
		local hasLook = workspace:FindFirstChild("BackdoorLookman")
			or workspace:FindFirstChild("Lookman")
		local need = (eyesOn and hasEyes) or (lookOn and hasLook)
		if need then
			local hiding = LocalPlayer.Character and LocalPlayer.Character:GetAttribute("Hiding")
			if not hiding then
				pcall(function()
					local floorVal = Floor and Floor.Value
					if floorVal == "Fools" or floorVal == "OldHotel" then
						MotorReplication:FireServer(0, -65, 0, false)
					elseif RemotesFolder and RemotesFolder.Name ~= "RemotesFolder" then
						MotorReplication:FireServer(0, -650, 0, false)
					else
						MotorReplication:FireServer(-650)
					end
				end)
			end
		end
	end
end
if Toggles.Screech and Toggles.Screech.Value then
	local cam = workspace.CurrentCamera
	if cam then
		local sc = cam:FindFirstChild("Screech")
		if sc then pcall(function() sc:Destroy() end) end
	end
end
if Toggles.FullBright and Toggles.FullBright.Value then
if Lighting.Ambient ~= Color3.new(1, 1, 1) then
Lighting.Ambient = Color3.new(1, 1, 1)
end
local FBRooms = workspace:FindFirstChild("CurrentRooms")
local FBNum = tonumber(LocalPlayer:GetAttribute("CurrentRoom")) or 0
local FBRoom = FBRooms and FBRooms:FindFirstChild(tostring(FBNum))
if FBRoom then
if not FBRoom:GetAttribute("OldAmbient") then
FBRoom:SetAttribute("OldAmbient", FBRoom:GetAttribute("Ambient"))
end
if FBRoom:GetAttribute("Ambient") ~= Color3.new(1, 1, 1) then
FBRoom:SetAttribute("Ambient", Color3.new(1, 1, 1))
end
end
if (tonumber(LatestRoom.Value) or 0) < 100 then
local FBNext = FBRooms and FBRooms:FindFirstChild(tostring(FBNum + 1))
if FBNext then
if not FBNext:GetAttribute("OldAmbient") then
FBNext:SetAttribute("OldAmbient", FBNext:GetAttribute("Ambient"))
end
if FBNext:GetAttribute("Ambient") ~= Color3.new(1, 1, 1) then
FBNext:SetAttribute("Ambient", Color3.new(1, 1, 1))
end
end
end
end
if Toggles.AntiCheatMani.Value and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
if Options.AntiCheatManiMethod.Value == "Velocity" then
if not (Toggles.NoClip and Toggles.NoClip.Value) then
Toggles.NoClip:SetValue(true)
end
local BodyVelocity = LocalPlayer.Character.HumanoidRootPart:FindFirstChild("VelocityMani") or Instance.new("BodyVelocity", LocalPlayer.Character.HumanoidRootPart)
local LookingVector = LocalPlayer.Character.HumanoidRootPart.CFrame.LookVector * 2
BodyVelocity.Velocity = Vector3.new(LookingVector.X, LookingVector.Y, LookingVector.Z)
BodyVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
BodyVelocity.Name = "VelocityMani"
else
local currentPivot = LocalPlayer.Character:GetPivot()
LocalPlayer.Character:PivotTo(currentPivot  * CFrame.new(0, 0, 10000))
end
end
if Options.AutoInteractKeybind and Options.AutoInteractKeybind:GetState() and Toggles.AutoInteract and not Toggles.AutoInteract.Value then
	Toggles.AutoInteract:SetValue(true)
end
if Options.AutoInteractKeybind and not Options.AutoInteractKeybind:GetState() and Toggles.AutoInteract and Toggles.AutoInteract.Value then
	Toggles.AutoInteract:SetValue(false)
end

if Options.NoclipKeybind and Options.NoclipKeybind:GetState() and Toggles.NoClip and not Toggles.NoClip.Value then
	Toggles.NoClip:SetValue(true)
end
if Options.NoclipKeybind and not Options.NoclipKeybind:GetState() and Toggles.NoClip and Toggles.NoClip.Value then
	Toggles.NoClip:SetValue(false)
end

if Options.ThirdpersonKeybind and Options.ThirdpersonKeybind:GetState() and Toggles.ThirdPerson and not Toggles.ThirdPerson.Value then
	Toggles.ThirdPerson:SetValue(true)
end
if Options.ThirdpersonKeybind and not Options.ThirdpersonKeybind:GetState() and Toggles.ThirdPerson and Toggles.ThirdPerson.Value then
	Toggles.ThirdPerson:SetValue(false)
end

if Options.AntiCheatMan and Options.AntiCheatMan:GetState() and Toggles.AntiCheatMani and not Toggles.AntiCheatMani.Value then
	Toggles.AntiCheatMani:SetValue(true)
end
if Options.AntiCheatMan and not Options.AntiCheatMan:GetState() and Toggles.AntiCheatMani and Toggles.AntiCheatMani.Value then
	Toggles.AntiCheatMani:SetValue(false)
end
if Toggles.NoClip and Toggles.NoClip.Value then
for _, v in ipairs(LocalPlayer.Character:GetChildren()) do
if v:IsA("BasePart") and v.Name ~= "CollisionClone" and v.CanCollide then
v.CanCollide = false
end
end
if LocalPlayer.Character:FindFirstChild("Collision") then
LocalPlayer.Character.Collision.CanCollide = false
if LocalPlayer.Character.Collision:FindFirstChild("CollisionCrouch") then
LocalPlayer.Character.Collision.CollisionCrouch.CanCollide = false
end
end
end
if not (Toggles.NoClip and Toggles.NoClip.Value) then
for _, v in pairs(LocalPlayer.Character:GetChildren()) do
if v.Name ~= "CollisionClone" and v.Name ~= "Collision" then
if v:IsA("BasePart") and not v.CanCollide then
v.CanCollide = true
end
end
end
if LocalPlayer.Character:FindFirstChild("Collision") then
LocalPlayer.Character.Collision.CanCollide = (LocalPlayer.Character.Collision.CollisionGroup == "PlayerCrouching" and false or LocalPlayer.Character.Collision.CollisionGroup ~= "PlayerCrouching" and true)
if LocalPlayer.Character.Collision:FindFirstChild("CollisionCrouch") then
LocalPlayer.Character.Collision.CollisionCrouch.CanCollide = LocalPlayer.Character.Collision.CanCollide
end
end
end
end
end))
table.insert(Connections, RunService.RenderStepped:Connect(function()
if Toggles.AutoRooms.Value then
if IsMoving then return end
if Toggles.IgnoreA60.Value and not Toggles.Godmode.Value then
Toggles.Godmode:SetValue(true)
Notify("Godmode Enabled Automatically For Ignore A-60", 5)
end
LocalPlayer.Character.Collision.Size = Vector3.new(1, 1, 3)
local DangerousEntity = workspace:FindFirstChild("A120") or workspace:FindFirstChild("GlitchRush") or workspace:FindFirstChild("GlitchAmbush")
local A60 = workspace:FindFirstChild("A60")
local ShouldHide = false
if DangerousEntity and DangerousEntity.PrimaryPart and DangerousEntity.PrimaryPart.Position.Y > -4 then
ShouldHide = true
elseif A60 and A60.PrimaryPart and A60.PrimaryPart.Position.Y > -4 then
if not (Toggles.IgnoreA60 and Toggles.IgnoreA60.Value) then
ShouldHide = true
end
end
if ShouldHide then
local Closet = GetNearestHidingSpot()
if Closet then
Closet.Base.CanCollide = false
PathTo(Closet.Base.Position)
if not LocalPlayer.Character.CollisionPart.Anchored then
fireproximityprompt(Closet.HidePrompt)
end
end
else
LocalPlayer.Character:SetAttribute("Hiding", false)
local CurrentRoom = workspace.CurrentRooms:FindFirstChild(tostring(LatestRoom.Value))
if CurrentRoom then
local TargetDoor = CurrentRoom:FindFirstChild("Door")
if TargetDoor and TargetDoor:FindFirstChild("Door") then
PathTo(TargetDoor.Door.Position)
end
end
end
end
end))
table.insert(Connections,workspace.DescendantAdded:Connect(function(v)
local timeout = 0
repeat task.wait(0.03) timeout += 0.03 until v.Parent or timeout > 0.5
if v.Parent then
if v.Parent:FindFirstChildOfClass("Humanoid") then return end
if (v.Name == "Candle" and v.Parent.Name == "Candle" or v.Parent.Parent and v.Parent.Parent.Name == "Candle") then return end
if  HidingPlaces[v.Name] then
table.insert(Closets, v)
end
if Toggles.AntiLag.Value then
if v:IsA("BasePart") then
v:SetAttribute("Mat", v.Material)
v.Material = "Plastic"
end
end
if Toggles.InfItems.Value then
if IsInfItemTarget(v) then
table.insert(Stored, v)
end
end
if Toggles.DeleteSeekFE.Value then
if v.Name == "TriggerEventCollision" then
Notify("Deleting Seek", 3)
local Part = v:FindFirstChild("Collision") or v.ChildAdded:Wait()
if Part then
Notify("DONT OPEN NEXT DOOR", 1)
task.wait(0.1)
for _, Item in pairs(v:GetChildren()) do
if Item.Name == "Collision" then
if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
if FireTouch then
firetouchinterest(LocalPlayer.Character.HumanoidRootPart, Item, 0)
task.wait()
firetouchinterest(LocalPlayer.Character.HumanoidRootPart, Item, 1)
end
end
end
end
task.wait(0.5)
local Success = true
for _, Item in pairs(v:GetChildren()) do
if Item.Name == "Collision" then
Success = false
break
end
end
if Success then
Notify("Deleted Seek Successfully Open Next Door", 3)
else
Notify("Failed To Delete Seek Open Next Door", 3)
end
end
end
end
if Toggles.SeekObf.Value then
if v.Name == "Seek_Arm" or v.Name == "ChandelierObstruction" then
for _, i in pairs(v:GetChildren()) do
if i:IsA("BasePart") then
i.CanTouch = false
end
end
end
end
if Toggles.AutoMinecart.Value then
if v.Name == "DuckBoard" then
table.insert(DuckBoards, v)
end
if string.find(v.Name, "MinecartNode") then
table.insert(Nodes, v)
end
end
if Toggles.AntiSeekFlood.Value then
if v.Name == "SeekFloodline" then
v.CanCollide = true
end
end
if Toggles.ShowPath.Value then
if v.Name == "SeekGuidingLight" then
ShowSeekPath(v)
end
end
if Toggles.DeleteFigureFE.Value then
if v.Name == "FigureRig" or v.Name == "FigureRagdoll" then
table.insert(Figures,v)
end
end
if Toggles.PromptClip and Toggles.PromptClip.Value then
if v:IsA("ProximityPrompt") then
v:SetAttribute("Clip", v.RequiresLineOfSight)
v.RequiresLineOfSight = false
end
end
if Toggles.AutoBreaker.Value then
if v.Name == "ElevatorBreaker" then
Breaker(v)
end
end
if Toggles.PromptReach and Toggles.PromptReach.Value then
if v:IsA("ProximityPrompt") then
v:SetAttribute("Range", v.MaxActivationDistance)
v.MaxActivationDistance = v.MaxActivationDistance * 2
end
end
if Toggles.Snare.Value then
if  v.Name == "Snare" then
local wait = 0
repeat task.wait(0.01) wait = wait  + 0.01 until wait > 1 or v:FindFirstChild("Hitbox")
if v:FindFirstChild("Hitbox") then
v.Hitbox.CanTouch = false
end
end
end
if Toggles.AntiLava.Value then
if v.Name == "Lava" then
v.CanTouch = false
end
end
if Toggles.AntiWall.Value then
if v.Name == "ScaryWall" then
for _, i in pairs(v:GetChildren()) do
if i:IsA("BasePart") then
i.CanTouch = false
end
end
end
end
if Toggles.RealBridge.Value then
if v.Name == "Bridge" then
if v.CanCollide == false then
v.Transparency = 1
end
end
end
if Toggles.Dupe.Value then
if v.Name == "DoorFake"  and v.Parent.Name == "SideroomDupe" then
v:WaitForChild("Hidden",9e9).CanTouch = false
end
end
if Toggles.FixBrokenBridge.Value then
if v.Name == "Bridge" then
FixBridge(v)
end
end
if Toggles.AutoAnchorSolver.Value then
if v.Name == "MinesAnchor" then
table.insert(Anchors,v)
end
end
if Toggles.GloomEggDamage.Value then
if v.Name == "GloomEgg" then
repeat task.wait() until v:FindFirstChildWhichIsA("BasePart")
for _, i in pairs(v:GetChildren()) do
if i:IsA("BasePart")  then
i.CanTouch = false
end
end
end
end
if v:IsA("ProximityPrompt") then
if not (PromptIgnore[v.Name] or  v.Parent.Name == "Padlock" or  v.Parent:GetAttribute("JeffShop"))  or v.Parent.Parent.Name == "RetroWardrobe" then
table.insert(Interactions, v)
end
end
if Toggles.Giggle.Value then
if   v.Name == "GiggleCeiling" then
repeat task.wait() until v:FindFirstChild("Hitbox")
v.Hitbox.CanTouch = false
end
end
if v:IsA("ProximityPrompt") then
if Toggles.InstaInteract.Value then
v:SetAttribute("Duration",v.HoldDuration)
v.HoldDuration = 0
end
end
end
end))
table.insert(Connections,workspace.DescendantRemoving:Connect(function(v)
if Toggles.AutoInteract.Value then
for i, g in pairs(Interactions) do
if g ==  v then
table.remove(Interactions, i)
break
end
end
end
for i, g in pairs(Closets) do
if v == g then
table.remove(Closets, i)
end
end
for i, k in pairs(Stored) do
if v == k then
table.remove(Stored, i)
end
end
end))
task.spawn(function()
local MenuGroup = Tabs.Settings:AddLeftGroupbox('UI Settings')
local UtilityBox = Tabs.Settings:AddRightGroupbox('Hub Utilities')
MenuGroup:AddLabel("Menu bind"):AddKeyPicker("MenuKeybind", { Default = "RightShift", NoUI = true, Text = "Menu keybind" })
Library.ToggleKeybind = Options.MenuKeybind
MenuGroup:AddToggle("ShowKeybinds", { Text = "Show Keybinds Overlay", Default = false }):OnChanged(function()
Library.KeybindFrame.Visible = Toggles.ShowKeybinds and Toggles.ShowKeybinds.Value
end)
MenuGroup:AddToggle("ShowCustomCursor", {
Text = "Custom Cursor",
Default = true,
Callback = function(Value)
Library.ShowCustomCursor = Value
end,
})
MenuGroup:AddDivider()
MenuGroup:AddToggle('PlayNotifySound',{
Text = "Play Notification Sound",
Default = true,
Callback = function(Value)
PlaySound = Value
end
})
MenuGroup:AddDropdown("NotificationSide", {
Values = { "Left", "Right" },
Default = "Right",
Text = "Notification Side",
Callback = function(Value)
Library:SetNotifySide(Value)
end,
})
MenuGroup:AddButton('Test Notification',function()
Notify("Hello World",2)
end)
MenuGroup:AddDropdown("Library", {
Values = { "Obsidian", "Linoria" },
Default = 1,
Text = "Library",
Callback = function(Value)
getgenv().ScriptLibrary = tostring(Value)
Notify('Please Unload Script and Execute Again to Take Effect',4)
end,
})
MenuGroup:AddDropdown("RenderESPSpeed", {
Values = { "10", "30", "60", "90", "120","144", "240"},
Default = Library.IsMobile and 2 or 6,
Text = "ESP Rendering Speed",
Callback = function(Value)
ESPLibrary:SetRenderingSpeed(Value)
end,
})
MenuGroup:AddDivider()
MenuGroup:AddDropdown("DPIDropdown", {
	Values = { "50%", "75%", "100%", "125%", "150%", "175%", "200%" },  -- bỏ "95%"
	Default = "100%",
	Text = "DPI Scale",
	Callback = function(Value)
		Value = Value:gsub("%%", "")
		Library:SetDPIScale(tonumber(Value))
	end,
})
-- ===== Show Watermark [Beta] =====
local LeafWmLabel = nil
local LeafWmConn = nil
local LeafWmFrameCount, LeafWmFrameTime, LeafWmFPS = 0, 0, 60
local LeafWmCachedPingStat = nil

local FLOOR_META = {
	Hotel = { color = "rgb(80,180,255)", icon = "hotel" },
	Hotels = { color = "rgb(80,180,255)", icon = "hotel" },
	Mines = { color = "rgb(180,140,80)", icon = "pickaxe" },
	Mine = { color = "rgb(180,140,80)", icon = "pickaxe" },
	Outdoors = { color = "rgb(80,220,120)", icon = "trees" },
	Backdoor = { color = "rgb(160,120,255)", icon = "clock" },
	OldHotel = { color = "rgb(120,160,200)", icon = "building-2" },
	Achiever = { color = "rgb(255,180,80)", icon = "graduation-cap" },
	Achiver = { color = "rgb(255,180,80)", icon = "graduation-cap" },
	Stairwell = { color = "rgb(200,200,120)", icon = "stairs" },
	Fools = { color = "rgb(255,100,100)", icon = "brick-wall" },
}

local function LeafGetFPSColor(fps)
	if fps >= 45 then return "rgb(50,220,90)" end
	if fps >= 30 then return "rgb(255,200,40)" end
	return "rgb(255,60,60)"
end

local function LeafGetPingColor(ms)
	if ms <= 80 then return "rgb(50,220,90)" end
	if ms <= 150 then return "rgb(255,200,40)" end
	return "rgb(255,60,60)"
end

local function LeafGetRealPing()
	local ping = 0
	pcall(function()
		local stats = game:GetService("Stats")
		local net = stats:FindFirstChild("Network")
		local ssi = net and net:FindFirstChild("ServerStatsItem")
		if not LeafWmCachedPingStat and ssi then
			LeafWmCachedPingStat = ssi:FindFirstChild("Data Ping")
		end
		if LeafWmCachedPingStat and LeafWmCachedPingStat.GetValue then
			ping = LeafWmCachedPingStat:GetValue()
		end
	end)
	if not ping or ping <= 0 then
		pcall(function()
			ping = (LocalPlayer:GetNetworkPing() or 0) * 1000
		end)
	end
	return math.max(1, math.floor(ping))
end

local function LeafFloorLabel()
	local fv = "?"
	pcall(function()
		fv = tostring(Floor and Floor.Value or ReplicatedStorage.GameData.Floor.Value)
	end)
	local meta = FLOOR_META[fv] or { color = "rgb(160,200,255)", icon = "layers" }
	return fv, meta.color, meta.icon
end

MenuGroup:AddToggle("ShowWatermarkBeta", {
	Text = "Show Watermark [Beta]",
	Default = false,
	Tooltip = "Player | Floor | FPS | Ping Đo chỉ số",
	Callback = function(Value)
		if LeafWmConn then
			LeafWmConn:Disconnect()
			LeafWmConn = nil
		end
		if LeafWmLabel then
			pcall(function()
				if LeafWmLabel.Destroy then LeafWmLabel:Destroy() end
			end)
			LeafWmLabel = nil
		end
		if not Value then return end

		local logoIcon = LeafLogoAsset or ""
		LeafWmLabel = Library:AddDraggableLabel({
			Text = "Leaf Hub",
			Icon = logoIcon,
			IconPosition = "left",
		})

		LeafWmFrameCount, LeafWmFrameTime, LeafWmFPS = 0, 0, 60
		local lastUi = 0

		LeafWmConn = RunService.RenderStepped:Connect(function(dt)
			LeafWmFrameCount += 1
			LeafWmFrameTime += dt
			if LeafWmFrameTime >= 1 then
				LeafWmFPS = math.clamp(math.floor(LeafWmFrameCount / LeafWmFrameTime), 1, 999)
				LeafWmFrameCount = 0
				LeafWmFrameTime = 0
			end
			if tick() - lastUi < 1 then return end
			lastUi = tick()

			local ping = LeafGetRealPing()
			local floorName, floorColor = LeafFloorLabel()
			local fpsC = LeafGetFPSColor(LeafWmFPS)
			local pingC = LeafGetPingColor(ping)
			local name = LocalPlayer.DisplayName or LocalPlayer.Name

			-- RichText: tên | Floor màu | FPS màu | Ping màu
			local text = string.format(
				'<font color="rgb(230,255,245)">%s</font> | <font color="%s">Floor: %s</font> | <font color="%s">FPS: %d</font> | <font color="%s">Ping: %dms</font>',
				name,
				floorColor,
				floorName,
				fpsC,
				LeafWmFPS,
				pingC,
				ping
			)
			pcall(function()
				if LeafWmLabel.SetText then
					LeafWmLabel:SetText(text)
				end
				if LeafWmLabel.SetIcon and logoIcon ~= "" then
					LeafWmLabel:SetIcon(logoIcon)
				end
			end)
		end)
	end,
})
UtilityBox:AddButton({
Text = "Unload Hub",
Func = function()
LocalPlayer:SetAttribute("LeafLoaded", nil)
for _, con in pairs(Connections) do con:Disconnect() end
if ESPHooks and ESPHooks.ClearAll then
ESPHooks.ClearAll()
end
local Dread = LocalPlayer:FindFirstChild("Dread",true) or LocalPlayer:FindFirstChild("_Dread",true)
if Dread then
Dread.Name = "Dread"
end
local Dread = ClientModules.EntityModules:FindFirstChild("Shade",true) or ClientModules.EntityModules:FindFirstChild("_Shade",true)
if Dread then
Dread.Name = "Shade"
end
FakeA90:Destroy()
FakeScreech:Destroy()
if ReplicatedStorage:FindFirstChild("Screech") then
ReplicatedStorage:FindFirstChild("Screech").Parent = RemotesFolder
end
local getcons = getconnections or get_signal_cons or get_relative_connections
if getcons then
for _, con in pairs(getcons(LocalPlayer.Idled)) do
if con.Enable then
con:Enable()
end
end
end
local fcPart = workspace:FindFirstChild("FreecamPart")
if fcPart then
fcPart:Destroy()
local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
if root then root.Anchored = false end
LocalPlayer.CameraMinZoomDistance = LocalPlayer:GetAttribute("fc_om") or 0.5
LocalPlayer.CameraMaxZoomDistance = LocalPlayer:GetAttribute("fc_ox") or 128
end
if ReplicatedStorage:FindFirstChild("A90") then
ReplicatedStorage:FindFirstChild("A90").Parent = RemotesFolder
end
for _, v in pairs(workspace:GetDescendants()) do
if v:IsA("BasePart") then
v.CanTouch = true
end
if v.Name == "BridgeBarrier" then
v:Destroy()
end
end
if LocalPlayer.Character then
LocalPlayer.Character.Humanoid.WalkSpeed = 16
LocalPlayer.Character:SetAttribute("CanJump",false)
for _, v in pairs(LocalPlayer.Character:GetChildren()) do
if not (v.Name == "CollisionClone") and v:IsA("BasePart") then
v.CanCollide  = true
end
end
if OldAccel then
LocalPlayer.Character.HumanoidRootPart.CustomPhysicalProperties = OldAccel
OldAccel = nil
end
end
for _, v in ipairs(workspace:GetDescendants()) do
if v:IsA("ProximityPrompt") then
v.HoldDuration = v:GetAttribute("Duration") or
v.HoldDuration
end
end
if OldFogEnd then
Lighting.FogEnd = OldFogEnd
OldFogEnd = nil
end
for _, v in pairs(Lighting:GetChildren()) do
if v:IsA("Atmosphere") then
v.Density = 0.94
end
end
if LocalPlayer.Character.HumanoidRootPart:FindFirstChild("VelocityMani") then
LocalPlayer.Character.HumanoidRootPart:FindFirstChild("VelocityMani"):Destroy()
end
Lighting.Ambient = Color3.fromRGB(0, 0, 0)
Lighting.GlobalShadows = true
for _, v in pairs(workspace.CurrentRooms:GetChildren()) do
v:SetAttribute("Ambient", v:GetAttribute("OldAmbient") and v:GetAttribute("OldAmbient") or Color3.new(0, 0, 0))
end
FakeScreech:Destroy()
FakeA90:Destroy()
task.wait()
if RemotesFolder:FindFirstChild("A90_") then
RemotesFolder:FindFirstChild("A90_").Name = "A90"
end
if RemotesFolder:FindFirstChild("Screech_") then
local Cutscene = RemoteListener:FindFirstChild("Cutscenes") or RemoteListener:FindFirstChild("Cutscenes_")
Cutscene.Name = "Cutscenes"
RemotesFolder:FindFirstChild("Screech_").Name = "Screech"
end
for _, v in pairs(workspace:GetDescendants()) do
if v:IsA("ProximityPrompt") then
v.MaxActivationDistance = v:GetAttribute("Range") or v.MaxActivationDistance
end
if v.Name == "SeekFloodline" then
v.CanCollide = false
end
end
for _, Prompt in pairs(workspace.CurrentRooms:GetDescendants()) do
if Prompt:IsA("ProximityPrompt") and Prompt:GetAttribute("InfItems") then
RestorePrompt(Prompt)
end
end
for _, v in workspace.CurrentRooms:GetDescendants() do
if v:IsA("BasePart") then
if v:GetAttribute("Mat") then
v.Material = v:GetAttribute("Mat") or "Plastic"
end
end
end
if CollisionClone then
CollisionClone:Destroy()
CollisionClone = nil
end
for _, v in pairs(workspace:GetDescendants()) do
if v:IsA("ProximityPrompt") then
v.RequiresLineOfSight = v:GetAttribute("Clip") or true
end
end
if PathFolder then
PathFolder:Destroy()
end
if LocalPlayer.Character then
LocalPlayer.Character.Humanoid:MoveTo(LocalPlayer.Character.HumanoidRootPart.Position)
LocalPlayer.Character.LowerTorso.Root.C1 = CFrame.new(Vector3.new(0, 0, 0))
end
if LocalPlayer.Character.HumanoidRootPart:FindFirstChild("FlightVelocity") then
LocalPlayer.Character.HumanoidRootPart:FindFirstChild("FlightVelocity"):Destroy()
end
if RemotesFolder:FindFirstChild("Crouch") then
RemotesFolder.Crouch:FireServer(false)
end
if LocalPlayer.Character then
LocalPlayer.Character.Collision.Position = LocalPlayer.Character.HumanoidRootPart.Position
LocalPlayer.Character.Humanoid.HipHeight =2.4
if RemotesFolder.Name ~= "RemotesFolder" then
LocalPlayer.Character.Collision.Position = LocalPlayer.Character.HumanoidRootPart.Position
end
end
if GodmodeFolder then Folder:Destroy()
end
if LocalPlayer.Character then
for _, v in pairs(LocalPlayer.Character:GetChildren()) do
if v.Name ~= "CollisionClone"  and v.Name ~= "Collision" and v.Name ~= "HumanoidRootPart" and v.Name ~= "CollisionPart" then
if v:IsA("BasePart") then
v.Transparency = 0
end
end
end
end
if  ReplicatedStorage:FindFirstChild("LiveModifiers") and ReplicatedStorage:FindFirstChild("LiveModifiers"):FindFirstChild("Jammin") then
local Jam = LocalPlayer.PlayerGui.MainUI.Initiator:FindFirstChild("Main_Game").Health.Jam
Jam.Playing = true
local Jamming = game:GetService("SoundService").Main.Jamming
Jamming.Enabled =  true
end
if Library.KeybindFrame then
local pos = Library.KeybindFrame.Position
getgenv().LeafHub_KeybindPos = { pos.X.Scale, pos.X.Offset, pos.Y.Scale, pos.Y.Offset }
end
Library:Unload()
ESPLibrary:Unload()
ShouldStop = true
end
})
end)
if ThemeManager then
ThemeManager:SetLibrary(Library)
ThemeManager:SetFolder("LeafHub")
end
if SaveManager then
SaveManager:SetLibrary(Library)
SaveManager:IgnoreThemeSettings()
SaveManager:SetIgnoreIndexes({'MenuKeybind'})
SaveManager:SetFolder("LeafHub/DOORSLOBBY")
SaveManager:BuildConfigSection(Tabs['Settings'])
end
if ThemeManager then
ThemeManager:ApplyToTab(Tabs['Settings'])
end
Notify("Successfully Loaded for Game |  DOORS ",4)
end
task.defer(function()
	task.wait(1)
	pcall(function()
		local pm = LocalPlayer:FindFirstChild("PlayerScripts")
			and LocalPlayer.PlayerScripts:FindFirstChild("PlayerModule")
		if not pm then return end
		local controls = require(pm):GetControls()
		if not controls then return end
		-- backup gốc nếu chưa có
		if not getgenv().LeafOriginalGetMoveVector and controls.GetMoveVector then
			getgenv().LeafOriginalGetMoveVector = controls.GetMoveVector
		end
		local orig = getgenv().LeafOriginalGetMoveVector
		if orig then
			controls.GetMoveVector = orig
			Control = orig
		end
		local cam = workspace.CurrentCamera
		local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
		if cam then
			cam.CameraType = Enum.CameraType.Custom
			if hum then cam.CameraSubject = hum end
		end
		UserInputService.MouseBehavior = Enum.MouseBehavior.Default
	end)
end)
