-- SCP Radio System | ServerScriptService/SCPRadioServer.server.lua
-- Add your Roblox UserId to ADMIN_USER_IDS before testing broadcasts.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextService = game:GetService("TextService")

local ADMIN_USER_IDS = {
	-- [123456789] = true, -- Replace with your Roblox UserId.
}

local COMMAND_PREFIX = "!announce"
local MAX_MESSAGE_LENGTH = 400
local COOLDOWN_SECONDS = 5
local lastBroadcast = {}

local remote = ReplicatedStorage:FindFirstChild("SCPRadioBroadcast")
if not remote then
	remote = Instance.new("RemoteEvent")
	remote.Name = "SCPRadioBroadcast"
	remote.Parent = ReplicatedStorage
end

local VALID_LEVELS = {
	ROUTINE = true,
	CAUTION = true,
	WARNING = true,
	CRITICAL = true,
}

local function isAdmin(player)
	return ADMIN_USER_IDS[player.UserId] == true
end

local function broadcast(player, level, message)
	level = string.upper(level or "ROUTINE")
	if not VALID_LEVELS[level] then
		return
	end

	message = string.gsub(message or "", "^%s*(.-)%s*$", "%1")
	if message == "" or #message > MAX_MESSAGE_LENGTH then
		return
	end

	local now = os.clock()
	if lastBroadcast[player.UserId] and now - lastBroadcast[player.UserId] < COOLDOWN_SECONDS then
		return
	end
	lastBroadcast[player.UserId] = now

	-- Filter user-generated text before displaying it to other players.
	local ok, filtered = pcall(function()
		local result = TextService:FilterStringAsync(message, player.UserId)
		return result:GetNonChatStringForBroadcastAsync()
	end)
	if not ok or not filtered or filtered == "" then
		warn("[SCP Radio] Message filtering failed; broadcast cancelled.")
		return
	end

	remote:FireAllClients({
		title = level == "CRITICAL" and "EMERGENCY BROADCAST" or "FACILITY ANNOUNCEMENT",
		message = filtered,
		level = level,
		sender = player.DisplayName .. " / SITE ADMINISTRATION",
		timestamp = os.time(),
	})
end

local function onPlayerAdded(player)
	player.Chatted:Connect(function(rawMessage)
		if not isAdmin(player) then
			return
		end

		local level, message = string.match(rawMessage, "^!announce%s+(%w+)%s+(.+)$")
		if level and message then
			broadcast(player, level, message)
			return
		end

		local simpleMessage = string.match(rawMessage, "^!announce%s+(.+)$")
		if simpleMessage then
			broadcast(player, "ROUTINE", simpleMessage)
		end
	end)
end

Players.PlayerAdded:Connect(onPlayerAdded)
for _, player in ipairs(Players:GetPlayers()) do
	onPlayerAdded(player)
end

print("[SCP Radio] Server ready. Authorized admins can use !announce.")
