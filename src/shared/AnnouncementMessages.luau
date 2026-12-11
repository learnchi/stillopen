-- ReplicatedStorageのModuleScript「AnnouncementMessages」に配置します。
-- メッセージを増やすときはIDと翻訳をここへ追加します。
local Messages = {
	AllLightsOff = {
		duration = 4,
		fadeDuration = 1.5,
		translations = {
			ja = "全館消灯しました",
			en = "All lights in the mall have been turned off.",
		},
	},
}

function Messages.GetText(id, locale)
	local entry = Messages[id]
	assert(type(entry) == "table", "字幕IDが見つかりません: " .. tostring(id))
	local language = string.lower(locale):match("^[a-z]+")
	return entry.translations[language] or entry.translations.en
end

return Messages
