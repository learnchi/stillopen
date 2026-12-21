-- StarterPlayer/StarterPlayerScriptsのLocalScript「Announcements」に配置します。
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalizationService = game:GetService("LocalizationService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local Messages = require(ReplicatedStorage:WaitForChild("AnnouncementMessages"))
local event = ReplicatedStorage:WaitForChild("MallAnnouncement")

local gui = Instance.new("ScreenGui")
gui.Name = "MallAnnouncements"
gui.ResetOnSpawn = false
gui.DisplayOrder = 30
gui.AutoLocalize = false
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

local label = Instance.new("TextLabel")
label.Name = "Subtitle"
label.AnchorPoint = Vector2.new(0.5, 1)
label.Position = UDim2.fromScale(0.5, 0.87)
label.Size = UDim2.fromScale(0.8, 0.12)
label.BackgroundTransparency = 1
label.TextColor3 = Color3.new(1, 1, 1)
label.TextStrokeTransparency = 1
label.Font = Enum.Font.Gotham
label.TextScaled = true
label.TextWrapped = true
label.TextXAlignment = Enum.TextXAlignment.Center
label.TextYAlignment = Enum.TextYAlignment.Center
label.AutoLocalize = false
label.Visible = false
label.Parent = gui
local textSize = Instance.new("UITextSizeConstraint")
textSize.MinTextSize = 14
textSize.MaxTextSize = 26
textSize.Parent = label

local displayedId, displayedLocale
local latestSequence = 0
local active
local function receive(packet)
	if type(packet) ~= "table" or type(packet.sequence) ~= "number"
		or type(packet.startsAt) ~= "number" or type(packet.id) ~= "string" then return end
	local entry = Messages[packet.id]
	if type(entry) ~= "table" or packet.sequence <= latestSequence then return end
	latestSequence = packet.sequence
	active = packet
end
local function receiveLatest()
	local encoded = event:GetAttribute("Latest")
	if type(encoded) ~= "string" then return end
	local ok, packet = pcall(HttpService.JSONDecode, HttpService, encoded)
	if ok then receive(packet) end
end
event.OnClientEvent:Connect(receive)
event:GetAttributeChangedSignal("Latest"):Connect(receiveLatest)
receiveLatest()

RunService.RenderStepped:Connect(function()
	if not active then return end
	local id, elapsed = Messages.GetCurrent(active.id, workspace:GetServerTimeNow() - active.startsAt)
	local entry = Messages[id]
	if elapsed < 0 then label.Visible = false; return end
	if elapsed >= entry.duration + entry.fadeDuration then
		label.Visible = false
		active = nil
		return
	end
	local locale = script:GetAttribute("LocaleOverride")
	if type(locale) ~= "string" or locale == "" then locale = LocalizationService.RobloxLocaleId end
	if id ~= displayedId or locale ~= displayedLocale then
		local text, auto = Messages.GetText(id, locale)
		gui.AutoLocalize = auto
		label.AutoLocalize = auto
		label.Text = text
		displayedId, displayedLocale = id, locale
	end
	label.TextTransparency = if elapsed < entry.duration then 0 else (elapsed - entry.duration) / entry.fadeDuration
	label.Visible = true
end)
