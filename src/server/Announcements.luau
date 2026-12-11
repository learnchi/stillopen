-- ServerScriptServiceのModuleScript「Announcements」に配置します。
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Messages = require(ReplicatedStorage:WaitForChild("AnnouncementMessages"))
local event = Instance.new("RemoteEvent")
event.Name = "MallAnnouncement"
event.Parent = ReplicatedStorage
local Announcements = {}
local sequence = 0

-- サーバーからだけ配信します。クライアントからの送信要求は受け付けません。
function Announcements.Broadcast(id)
	local entry = Messages[id]
	assert(type(entry) == "table" and entry.translations, "字幕IDが見つかりません: " .. tostring(id))
	sequence += 1
	local packet = {
		id = id,
		sequence = sequence,
		startsAt = workspace:GetServerTimeNow() + 0.25,
	}
	-- 起動中のクライアントも表示期間内なら受け取れるよう、最新の通知を保持します。
	event:SetAttribute("Latest", game:GetService("HttpService"):JSONEncode(packet))
	event:FireAllClients(packet)
	return packet
end

return Announcements
