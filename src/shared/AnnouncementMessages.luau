-- ReplicatedStorageのModuleScript「AnnouncementMessages」に配置します。
-- メッセージを増やすときはIDと翻訳をここへ追加します。
local Messages = {
	AllLightsOff = {
		duration = 2,
		fadeDuration = 1,
		nextId = "ServiceExitUnlocked",
		translations = {
			ja = "全館消灯を確認しました。",
			en = "All lights in the mall are confirmed off.",
		},
	},
	ServiceExitUnlocked = {
		duration = 4,
		fadeDuration = 1.5,
		translations = {
			ja = "通用口の錠が解除されました。",
			en = "The service exit has been unlocked.",
		},
	},
}

-- 配信が遅れて届いた場合も、全員が同じ時刻に次の字幕へ切り替えます。
function Messages.GetCurrent(id, elapsed)
	local entry = Messages[id]
	local totalDuration = entry.duration + entry.fadeDuration
	if entry.nextId and elapsed >= totalDuration then
		return entry.nextId, elapsed - totalDuration
	end
	return id, elapsed
end

function Messages.GetText(id, locale)
	local entry = Messages[id]
	assert(type(entry) == "table", "字幕IDが見つかりません: " .. tostring(id))
	local language = string.lower(locale):match("^[a-z]+")
	local text = entry.translations[language]
	-- 第2戻り値は英語原文にRobloxの自動翻訳を適用するかどうか。
	return text or entry.translations.en, text == nil
end

return Messages
