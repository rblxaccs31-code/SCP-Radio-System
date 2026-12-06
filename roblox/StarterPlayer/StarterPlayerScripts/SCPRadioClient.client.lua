-- SCP Radio System | StarterPlayer/StarterPlayerScripts/SCPRadioClient.client.lua
-- Receives server-approved announcements and displays a facility-wide overlay.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")

local player = Players.LocalPlayer
local remote = ReplicatedStorage:WaitForChild("SCPRadioBroadcast")

local COLORS = {
	ROUTINE = Color3.fromRGB(205, 213, 216),
	CAUTION = Color3.fromRGB(235, 180, 65),
	WARNING = Color3.fromRGB(240, 116, 55),
	CRITICAL = Color3.fromRGB(226, 48, 58),
}

-- Optional: put an audio asset ID here, e.g. "rbxassetid://123456789".
-- The asset must be usable by your experience.
local ALERT_SOUND_ID = ""

local gui = Instance.new("ScreenGui")
gui.Name = "SCPRadioAnnouncement"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 100
gui.Parent = player:WaitForChild("PlayerGui")

local shade = Instance.new("Frame")
shade.Name = "Shade"
shade.Size = UDim2.fromScale(1, 1)
shade.BackgroundColor3 = Color3.fromRGB(3, 5, 7)
shade.BackgroundTransparency = 1
shade.Visible = false
shade.Parent = gui

local panel = Instance.new("Frame")
panel.AnchorPoint = Vector2.new(0.5, 0.5)
panel.Position = UDim2.fromScale(0.5, 0.44)
panel.Size = UDim2.new(0.88, 0, 0, 270)
panel.BackgroundColor3 = Color3.fromRGB(12, 15, 17)
panel.BackgroundTransparency = 0.08
panel.BorderSizePixel = 0
panel.Parent = shade

local sizeLimit = Instance.new("UISizeConstraint")
sizeLimit.MaxSize = Vector2.new(760, 300)
sizeLimit.MinSize = Vector2.new(280, 230)
sizeLimit.Parent = panel

local stroke = Instance.new("UIStroke")
stroke.Color = COLORS.CRITICAL
stroke.Thickness = 2
stroke.Transparency = 0.15
stroke.Parent = panel

local padding = Instance.new("UIPadding")
padding.PaddingTop = UDim.new(0, 22)
padding.PaddingBottom = UDim.new(0, 18)
padding.PaddingLeft = UDim.new(0, 22)
padding.PaddingRight = UDim.new(0, 22)
padding.Parent = panel

local emblem = Instance.new("TextLabel")
emblem.BackgroundTransparency = 1
emblem.Size = UDim2.new(1, 0, 0, 52)
emblem.Font = Enum.Font.GothamBlack
emblem.Text = "◉"
emblem.TextColor3 = COLORS.CRITICAL
emblem.TextSize = 42
emblem.Parent = panel

local classification = Instance.new("TextLabel")
classification.BackgroundTransparency = 1
classification.Position = UDim2.fromOffset(0, 58)
classification.Size = UDim2.new(1, 0, 0, 20)
classification.Font = Enum.Font.GothamBold
classification.Text = "INCOMING TRANSMISSION"
classification.TextColor3 = COLORS.CRITICAL
classification.TextSize = 11
classification.Parent = panel

local title = Instance.new("TextLabel")
title.BackgroundTransparency = 1
title.Position = UDim2.fromOffset(0, 84)
title.Size = UDim2.new(1, 0, 0, 38)
title.Font = Enum.Font.GothamBlack
title.Text = "FACILITY ANNOUNCEMENT"
title.TextColor3 = Color3.fromRGB(245, 247, 248)
title.TextScaled = true
title.Parent = panel

local message = Instance.new("TextLabel")
message.BackgroundTransparency = 1
message.Position = UDim2.fromOffset(0, 130)
message.Size = UDim2.new(1, 0, 0, 76)
message.Font = Enum.Font.Gotham
message.Text = ""
message.TextColor3 = Color3.fromRGB(215, 222, 225)
message.TextSize = 17
message.TextWrapped = true
message.Parent = panel

local footer = Instance.new("TextLabel")
footer.BackgroundTransparency = 1
footer.AnchorPoint = Vector2.new(0, 1)
footer.Position = UDim2.new(0, 0, 1, 0)
footer.Size = UDim2.new(1, 0, 0, 20)
footer.Font = Enum.Font.GothamMedium
footer.Text = "SITE ADMINISTRATION"
footer.TextColor3 = Color3.fromRGB(125, 139, 145)
footer.TextSize = 10
footer.Parent = panel

local activeTween
local announcementNumber = 0

local function showAnnouncement(data)
	if typeof(data) ~= "table" then
		return
	end

	announcementNumber += 1
	local thisAnnouncement = announcementNumber
	local level = tostring(data.level or "ROUTINE")
	local accent = COLORS[level] or COLORS.ROUTINE

	stroke.Color = accent
	emblem.TextColor3 = accent
	classification.TextColor3 = accent
	classification.Text = "INCOMING TRANSMISSION  /  " .. level
	title.Text = tostring(data.title or "FACILITY ANNOUNCEMENT")
	message.Text = tostring(data.message or "")
	footer.Text = tostring(data.sender or "SITE ADMINISTRATION")

	shade.Visible = true
	shade.BackgroundTransparency = 1
	panel.Position = UDim2.fromScale(0.5, 0.40)
	if activeTween then
		activeTween:Cancel()
	end

	TweenService:Create(shade, TweenInfo.new(0.25), {
		BackgroundTransparency = 0.28,
	}):Play()
	activeTween = TweenService:Create(panel, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Position = UDim2.fromScale(0.5, 0.5),
	})
	activeTween:Play()

	if ALERT_SOUND_ID ~= "" then
		local sound = Instance.new("Sound")
		sound.SoundId = ALERT_SOUND_ID
		sound.Volume = 0.7
		sound.Parent = SoundService
		sound:Play()
		sound.Ended:Connect(function()
			sound:Destroy()
		end)
	end

	task.delay(9, function()
		if announcementNumber ~= thisAnnouncement then
			return
		end
		local fade = TweenService:Create(shade, TweenInfo.new(0.35), {
			BackgroundTransparency = 1,
		})
		fade:Play()
		fade.Completed:Wait()
		if announcementNumber == thisAnnouncement then
			shade.Visible = false
		end
	end)
end

remote.OnClientEvent:Connect(showAnnouncement)
