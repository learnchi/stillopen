-- ReplicatedStorageのModuleScript「EscapeSettings」に配置します。
local Settings = {
	GlowDuration = 2,
	WhiteoutDuration = 1.5,
	TextDelay = 0.5,
	TextFadeDuration = 0.75,
	TextHoldDuration = 4,
	DisconnectGrace = 0.5,
	ClientStartTimeout = 20,
	Translations = {
		ja = { title = "退館しました", message = "ご来店ありがとうございました。" },
		en = { title = "You have left the mall", message = "Thank you for visiting." },
	},
}

function Settings.GetDuration()
	return Settings.GlowDuration + Settings.WhiteoutDuration + Settings.TextDelay
		+ Settings.TextFadeDuration + Settings.TextHoldDuration
end

function Settings.GetText(locale)
	local language = string.lower(locale or "en"):match("^[a-z]+")
	return Settings.Translations[language] or Settings.Translations.en
end

return Settings
