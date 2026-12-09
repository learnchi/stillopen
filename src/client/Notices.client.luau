-- StarterPlayer > StarterPlayerScriptsのLocalScript「Notices」に配置します。
-- 読むだけの機能なので、プロンプトと画面は各プレーヤー側で作ります。
local Players = game:GetService("Players")
local LocalizationService = game:GetService("LocalizationService")
local GuiService = game:GetService("GuiService")
local ContextActionService = game:GetService("ContextActionService")
local player = Players.LocalPlayer

-- 動作確認時はこのLocalScriptのString属性LocaleOverrideにjaまたはenを設定できます。
-- 未設定ならRobloxの表示言語を使用します。未対応の言語は英語で表示します。
local translations = {
	ja = {
		read = "読む", notice = "張り紙", close = "閉じる",
		EntranceClosed = {
			title = "閉館のお知らせ",
			body = "本日は閉館いたしました。\n通用口からお帰りください。",
		},
		ServiceExitInstructions = {
			title = "従業員の皆様へ",
			body = "退出前に、館内の照明をすべて消してください。\n\n各所のブレーカーを落として、全館の消灯をご確認ください。\nすべての照明が消えると、通用口の錠が開きます。",
		},
	},
	en = {
		read = "Read", notice = "Notice", close = "Close",
		EntranceClosed = {
			title = "The mall is closed",
			body = "The mall is now closed.\nPlease leave through the service exit.",
		},
		ServiceExitInstructions = {
			title = "Notice to staff",
			body = "Please turn off all lights in the mall before leaving.\n\Turn off the breakers throughout the building and check that all lights are off.\nThe service exit will unlock once all lights have been turned off.",
		},
	},
}

local function language()
	local locale = script:GetAttribute("LocaleOverride")
	if type(locale) ~= "string" or locale == "" then
		locale = LocalizationService.RobloxLocaleId
	end
	return translations[locale:lower():match("^[a-z]+")] or translations.en
end

local function create(className, properties, parent)
	local object = Instance.new(className)
	for key, value in properties do object[key] = value end
	object.Parent = parent
	return object
end

local gui = create("ScreenGui", {
	Name = "NoticePopup", ResetOnSpawn = false, Enabled = false,
	DisplayOrder = 20, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	AutoLocalize = false,
}, player:WaitForChild("PlayerGui"))
local backdrop = create("TextButton", {
	Name = "Backdrop", Size = UDim2.fromScale(1, 1), Text = "",
	BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.35,
	BorderSizePixel = 0, AutoButtonColor = false, Selectable = false,
	Modal = true,
}, gui)
local panel = create("Frame", {
	Name = "Paper", AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.9, 0.82),
	BackgroundColor3 = Color3.fromRGB(241, 230, 204), BorderSizePixel = 0,
	Active = true,
}, backdrop)
create("UISizeConstraint", { MaxSize = Vector2.new(720, 520) }, panel)
local title = create("TextLabel", {
	Name = "Title", Position = UDim2.new(0, 20, 0, 12),
	Size = UDim2.new(1, -40, 0, 48), BackgroundTransparency = 1,
	TextColor3 = Color3.fromRGB(42, 35, 28), Font = Enum.Font.GothamBold,
	TextSize = 26, TextWrapped = true, Text = "",
}, panel)
local scroll = create("ScrollingFrame", {
	Name = "BodyScroll", Position = UDim2.new(0, 20, 0, 72),
	Size = UDim2.new(1, -40, 1, -144), BackgroundTransparency = 1,
	BorderSizePixel = 0, ScrollBarThickness = 6,
	CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
	ScrollingDirection = Enum.ScrollingDirection.Y,
}, panel)
local body = create("TextLabel", {
	Name = "Body", Size = UDim2.new(1, -14, 0, 0),
	AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
	TextColor3 = Color3.fromRGB(42, 35, 28), Font = Enum.Font.Gotham,
	TextSize = 24, TextWrapped = true, RichText = false,
	TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
	Text = "",
}, scroll)
local closeButton = create("TextButton", {
	Name = "Close", AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -12), Size = UDim2.new(0.6, 0, 0, 44),
	BackgroundColor3 = Color3.fromRGB(65, 55, 43), TextColor3 = Color3.new(1, 1, 1),
	TextSize = 22, Font = Enum.Font.Gotham, Text = "", Selectable = true,
}, panel)

local prompts = {}
local currentNotice, previousSelection
local function setPromptsEnabled(enabled)
	for _, prompt in prompts do prompt.Enabled = enabled end
end
local function close()
	if not gui.Enabled then return end
	gui.Enabled = false
	currentNotice = nil
	ContextActionService:UnbindAction("CloseNotice")
	GuiService.SelectedObject = previousSelection and previousSelection.Parent and previousSelection or nil
	setPromptsEnabled(true)
end
local function refreshText()
	local text = language()
	for _, prompt in prompts do
		prompt.ActionText = text.read
		prompt.ObjectText = text.notice
	end
	if currentNotice then
		local content = text[currentNotice:GetAttribute("NoticeId")]
		if not content then close(); return end
		title.Text, body.Text, closeButton.Text = content.title, content.body, text.close
	end
end
local function open(part)
	if gui.Enabled or not language()[part:GetAttribute("NoticeId")] then return end
	currentNotice = part
	previousSelection = GuiService.SelectedObject
	refreshText()
	scroll.CanvasPosition = Vector2.zero
	gui.Enabled = true
	setPromptsEnabled(false)
	GuiService.SelectedObject = closeButton
	ContextActionService:BindAction("CloseNotice", function(_, state)
		if state == Enum.UserInputState.Begin then close() end
		return Enum.ContextActionResult.Sink
	end, false, Enum.KeyCode.Q, Enum.KeyCode.ButtonB)
end
closeButton.Activated:Connect(close)
player.CharacterRemoving:Connect(close)
script:GetAttributeChangedSignal("LocaleOverride"):Connect(refreshText)
LocalizationService:GetPropertyChangedSignal("RobloxLocaleId"):Connect(refreshText)

local mall = workspace:WaitForChild("Mall")
local function register(part)
	if not part:IsA("BasePart") or prompts[part] then return end
	local id = part:GetAttribute("NoticeId")
	if id == nil then return end
	if type(id) ~= "string" or type(translations.en[id]) ~= "table" then
		warn("Unknown NoticeId: " .. tostring(id))
		return
	end
	-- 現在の張り紙はローカル+Zが室内側。壁に埋まらない位置に操作表示を置きます。
	local attachment = create("Attachment", {
		Name = "NoticePromptAttachment", Position = Vector3.new(0, 0, part.Size.Z / 2 + 0.1),
	}, part)
	local text = language()
	local prompt = create("ProximityPrompt", {
		Name = "ReadNotice", ActionText = text.read, ObjectText = text.notice,
		AutoLocalize = false, KeyboardKeyCode = Enum.KeyCode.E,
		GamepadKeyCode = Enum.KeyCode.ButtonX, HoldDuration = 0,
		MaxActivationDistance = 12, RequiresLineOfSight = true, ClickablePrompt = true,
		Enabled = not gui.Enabled,
	}, attachment)
	prompts[part] = prompt
	prompt.Triggered:Connect(function() open(part) end)
end
mall.DescendantAdded:Connect(register)
mall.DescendantRemoving:Connect(function(part)
	local prompt = prompts[part]
	if not prompt then return end
	if currentNotice == part then close() end
	prompts[part] = nil
	prompt.Parent:Destroy()
end)
for _, part in mall:GetDescendants() do register(part) end
