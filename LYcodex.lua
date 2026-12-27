if IY_LOADED and not _G.IY_DEBUG then
	-- error("Infinite Yield is already running!", 0)
	return
end

pcall(function() getgenv().IY_LOADED = true end)
if not game:IsLoaded() then game.Loaded:Wait() end

currentVersion = "6.5"

function missing(t, f, fallback)
	if type(f) == t then return f end
	return fallback
end

cloneref = missing("function", cloneref, function(...) return ... end)
gethui = missing("function", gethui or get_hidden_gui)
syn = missing("table", syn)
syn_protect_gui = missing("function", syn and syn.protect_gui)
sethidden =  missing("function", sethiddenproperty or set_hidden_property or set_hidden_prop)
gethidden =  missing("function", gethiddenproperty or get_hidden_property or get_hidden_prop)
queueteleport =  missing("function", queue_on_teleport or (syn and syn.queue_on_teleport) or (fluxus and fluxus.queue_on_teleport))
httprequest =  missing("function", request or http_request or (syn and syn.request) or (http and http.request) or (fluxus and fluxus.request))
everyClipboard = missing("function", setclipboard or toclipboard or set_clipboard or (Clipboard and Clipboard.set))
firetouchinterest = missing("function", firetouchinterest)
waxwritefile, waxreadfile = writefile, readfile
writefile = missing("function", waxwritefile) and function(file, data, safe)
	if safe == true then return pcall(waxwritefile, file, data) end
	waxwritefile(file, data)
end
readfile = missing("function", waxreadfile) and function(file, safe)
	if safe == true then return pcall(waxreadfile, file) end
	return waxreadfile(file)
end
isfile = missing("function", isfile, readfile and function(file)
	local success, result = pcall(function()
		return readfile(file)
	end)
	return success and result ~= nil and result ~= ""
end)
makefolder = missing("function", makefolder)
isfolder = missing("function", isfolder)
waxgetcustomasset = missing("function", getcustomasset or getsynasset)
hookfunction = missing("function", hookfunction)
hookmetamethod = missing("function", hookmetamethod)
getnamecallmethod = missing("function", getnamecallmethod or get_namecall_method)
checkcaller = missing("function", checkcaller, function() return false end)
newcclosure = missing("function", newcclosure, function(f, ...) return f(...) end)
getgc = missing("function", getgc or get_gc_objects)
setthreadidentity = missing("function", setthreadidentity or (syn and syn.set_thread_identity) or syn_context_set or setthreadcontext)
replicatesignal = missing("function", replicatesignal)
getconnections = missing("function", getconnections or get_signal_cons)

Services = setmetatable({}, {
	__index = function(self, name)
		local success, cache = pcall(function()
			return cloneref(game:GetService(name))
		end)
		if success then
			rawset(self, name, cache)
			return cache
		else
			error("Invalid Service: " .. tostring(name))
		end
	end
})

Players = Services.Players
UserInputService = Services.UserInputService
TweenService = Services.TweenService
HttpService = Services.HttpService
ExperienceService = Services.ExperienceService
MarketplaceService = Services.MarketplaceService
RunService = Services.RunService
TeleportService = Services.TeleportService
StarterGui = Services.StarterGui
GuiService = Services.GuiService
Lighting = Services.Lighting
ContextActionService = Services.ContextActionService
ReplicatedStorage = Services.ReplicatedStorage
GroupService = Services.GroupService
PathService = Services.PathfindingService
SoundService = Services.SoundService
Teams = Services.Teams
StarterPlayer = Services.StarterPlayer
InsertService = Services.InsertService
ChatService = Services.Chat
ProximityPromptService = Services.ProximityPromptService
ContentProvider = Services.ContentProvider
StatsService = Services.Stats
MaterialService = Services.MaterialService
AvatarEditorService = Services.AvatarEditorService
TextService = Services.TextService
TextChatService = Services.TextChatService
CaptureService = Services.CaptureService
VoiceChatService = Services.VoiceChatService
SocialService = Services.SocialService
LogService = Services.LogService

PlayerGui = cloneref(Players.LocalPlayer:FindFirstChildWhichIsA("PlayerGui"))
COREGUI = Services.CoreGui or PlayerGui
IYMouse = cloneref(Players.LocalPlayer:GetMouse())
PlaceId, JobId = game.PlaceId, game.JobId
xpcall(function()
	IsOnMobile = table.find({Enum.Platform.Android, Enum.Platform.IOS}, UserInputService:GetPlatform())
end, function()
	IsOnMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
end)
isLegacyChat = TextChatService.ChatVersion == Enum.ChatVersion.LegacyChatService
--[[rcdEnabled = select(2, pcall(function()
    return gethidden(workspace, "RejectCharacterDeletions") ~= Enum.RejectCharacterDeletions.Disabled
end)) or false]]

-- xylex & europa
local iyassets = {
	["infiniteyield/assets/bindsandplugins.png"] = "rbxassetid://5147695474",
	["infiniteyield/assets/close.png"] = "rbxassetid://5054663650",
	["infiniteyield/assets/editaliases.png"] = "rbxassetid://5147488658",
	["infiniteyield/assets/editkeybinds.png"] = "rbxassetid://129697930",
	["infiniteyield/assets/edittheme.png"] = "rbxassetid://4911962991",
	["infiniteyield/assets/editwaypoints.png"] = "rbxassetid://5147488592",
	["infiniteyield/assets/imgstudiopluginlogo.png"] = "rbxassetid://4113050383",
	["infiniteyield/assets/logo.png"] = "rbxassetid://1352543873",
	["infiniteyield/assets/minimize.png"] = "rbxassetid://2406617031",
	["infiniteyield/assets/pin.png"] = "rbxassetid://6234691350",
	["infiniteyield/assets/reference.png"] = "rbxassetid://3523243755",
	["infiniteyield/assets/settings.png"] = "rbxassetid://1204397029",
	["infiniteyield/assets/scrollbar.png"] = "rbxassetid://75024581433929"
}

local function getcustomasset(asset)
	if waxgetcustomasset then
		local success, result = pcall(function()
			return waxgetcustomasset(asset)
		end)
		if success and result ~= nil and result ~= "" then
			return result
		end
	end
	return iyassets[asset]
end

if makefolder and isfolder and writefile and isfile then
	pcall(function() -- current executors have a bad filesystem don't blame me
		local assets = "https://raw.githubusercontent.com/infyiff/backup/refs/heads/main/"
		for _, folder in {"infiniteyield", "infiniteyield/assets"} do
			if not isfolder(folder) then
				makefolder(folder)
			end
		end
		for path in iyassets do
			if not isfile(path) and path ~= 'infiniteyield/assets/scrollbar.png' then
				writefile(path, game:HttpGet((path:gsub("infiniteyield/", assets))))
			end
		end
		-- certain phones still have the assets appear in your gallery regardless of a .nomedia file
		if IsOnMobile then writefile("infiniteyield/assets/.nomedia", "") end
	end)
end

ScaledHolder = Instance.new("Frame")
Scale = Instance.new("UIScale")
Holder = Instance.new("Frame")
Title = Instance.new("TextLabel")
Dark = Instance.new("Frame")
Cmdbar = Instance.new("TextBox")
CMDsF = Instance.new("ScrollingFrame")
cmdListLayout = Instance.new("UIListLayout")
SettingsButton = Instance.new("ImageButton")
ColorsButton = Instance.new("ImageButton")
Settings = Instance.new("Frame")
Prefix = Instance.new("TextLabel")
PrefixBox = Instance.new("TextBox")
Keybinds = Instance.new("TextLabel")
StayOpen = Instance.new("TextLabel")
Button = Instance.new("Frame")
On = Instance.new("TextButton")
Positions = Instance.new("TextLabel")
EventBind = Instance.new("TextLabel")
Plugins = Instance.new("TextLabel")
Example = Instance.new("TextButton")
Notification = Instance.new("Frame")
Title_2 = Instance.new("TextLabel")
Text_2 = Instance.new("TextLabel")
CloseButton = Instance.new("TextButton")
CloseImage = Instance.new("ImageLabel")
PinButton = Instance.new("TextButton")
PinImage = Instance.new("ImageLabel")
Tooltip = Instance.new("Frame")
Title_3 = Instance.new("TextLabel")
Description = Instance.new("TextLabel")
IntroBackground = Instance.new("Frame")
Logo = Instance.new("ImageLabel")
Credits = Instance.new("TextBox")
KeybindsFrame = Instance.new("Frame")
Close = Instance.new("TextButton")
Add = Instance.new("TextButton")
Delete = Instance.new("TextButton")
Holder_2 = Instance.new("ScrollingFrame")
Example_2 = Instance.new("Frame")
Text_3 = Instance.new("TextLabel")
Delete_2 = Instance.new("TextButton")
KeybindEditor = Instance.new("Frame")
background_2 = Instance.new("Frame")
Dark_3 = Instance.new("Frame")
Directions = Instance.new("TextLabel")
BindTo = Instance.new("TextButton")
TriggerLabel = Instance.new("TextLabel")
BindTriggerSelect = Instance.new("TextButton")
Add_2 = Instance.new("TextButton")
Toggles = Instance.new("ScrollingFrame")
ClickTP  = Instance.new("TextLabel")
Select = Instance.new("TextButton")
ClickDelete = Instance.new("TextLabel")
Select_2 = Instance.new("TextButton")
Cmdbar_2 = Instance.new("TextBox")
Cmdbar_3 = Instance.new("TextBox")
CreateToggle = Instance.new("TextLabel")
Button_2 = Instance.new("Frame")
On_2 = Instance.new("TextButton")
shadow_2 = Instance.new("Frame")
PopupText_2 = Instance.new("TextLabel")
Exit_2 = Instance.new("TextButton")
ExitImage_2 = Instance.new("ImageLabel")
PositionsFrame = Instance.new("Frame")
Close_3 = Instance.new("TextButton")
Delete_5 = Instance.new("TextButton")
Part = Instance.new("TextButton")
Holder_4 = Instance.new("ScrollingFrame")
Example_4 = Instance.new("Frame")
Text_5 = Instance.new("TextLabel")
Delete_6 = Instance.new("TextButton")
TP = Instance.new("TextButton")
AliasesFrame = Instance.new("Frame")
Close_2 = Instance.new("TextButton")
Delete_3 = Instance.new("TextButton")
Holder_3 = Instance.new("ScrollingFrame")
Example_3 = Instance.new("Frame")
Text_4 = Instance.new("TextLabel")
Delete_4 = Instance.new("TextButton")
Aliases = Instance.new("TextLabel")
PluginsFrame = Instance.new("Frame")
Close_4 = Instance.new("TextButton")
Add_3 = Instance.new("TextButton")
Holder_5 = Instance.new("ScrollingFrame")
Example_5 = Instance.new("Frame")
Text_6 = Instance.new("TextLabel")
Delete_7 = Instance.new("TextButton")
PluginEditor = Instance.new("Frame")
background_3 = Instance.new("Frame")
Dark_2 = Instance.new("Frame")
Img = Instance.new("ImageButton")
AddPlugin = Instance.new("TextButton")
FileName = Instance.new("TextBox")
About = Instance.new("TextLabel")
Directions_2 = Instance.new("TextLabel")
shadow_3 = Instance.new("Frame")
PopupText_3 = Instance.new("TextLabel")
Exit_3 = Instance.new("TextButton")
ExitImage_3 = Instance.new("ImageLabel")
AliasHint = Instance.new("TextLabel")
PluginsHint = Instance.new("TextLabel")
PositionsHint = Instance.new("TextLabel")
ToPartFrame = Instance.new("Frame")
background_4 = Instance.new("Frame")
ChoosePart = Instance.new("TextButton")
CopyPath = Instance.new("TextButton")
Directions_3 = Instance.new("TextLabel")
Path = Instance.new("TextLabel")
shadow_4 = Instance.new("Frame")
PopupText_5 = Instance.new("TextLabel")
Exit_4 = Instance.new("TextButton")
ExitImage_5 = Instance.new("ImageLabel")
logs = Instance.new("Frame")
shadow = Instance.new("Frame")
Hide = Instance.new("TextButton")
ImageLabel = Instance.new("ImageLabel")
PopupText = Instance.new("TextLabel")
Exit = Instance.new("TextButton")
ImageLabel_2 = Instance.new("ImageLabel")
background = Instance.new("Frame")
chat = Instance.new("Frame")
Clear = Instance.new("TextButton")
SaveChatlogs = Instance.new("TextButton")
Toggle = Instance.new("TextButton")
scroll_2 = Instance.new("ScrollingFrame")
join = Instance.new("Frame")
Toggle_2 = Instance.new("TextButton")
Clear_2 = Instance.new("TextButton")
scroll_3 = Instance.new("ScrollingFrame")
listlayout = Instance.new("UIListLayout",scroll_3)
selectChat = Instance.new("TextButton")
selectJoin = Instance.new("TextButton")

function randomString()
	local length = math.random(10,20)
	local array = {}
	for i = 1, length do
		array[i] = string.char(math.random(32, 126))
	end
	return table.concat(array)
end

PARENT = nil
MAX_DISPLAY_ORDER = 1.7976931348623157e308
if gethui then
    local Main = Instance.new("ScreenGui")
    Main.Name = randomString()
    Main.ResetOnSpawn = false
    Main.DisplayOrder = MAX_DISPLAY_ORDER
    Main.Parent = gethui()
    PARENT = Main
elseif (not is_sirhurt_closure) and syn_protect_gui then
    local Main = Instance.new("ScreenGui")
    Main.Name = randomString()
    Main.ResetOnSpawn = false
    Main.DisplayOrder = MAX_DISPLAY_ORDER
    syn_protect_gui(Main)
    Main.Parent = COREGUI
    PARENT = Main
elseif COREGUI:FindFirstChild("RobloxGui") then
    PARENT = COREGUI.RobloxGui
else
    local Main = Instance.new("ScreenGui")
    Main.Name = randomString()
    Main.ResetOnSpawn = false
    Main.DisplayOrder = MAX_DISPLAY_ORDER
    Main.Parent = COREGUI
    PARENT = Main
end

shade1 = {}
shade2 = {}
shade3 = {}
text1 = {}
text2 = {}
scroll = {}

ScaledHolder.Name = randomString()
ScaledHolder.Size = UDim2.fromScale(1, 1)
ScaledHolder.BackgroundTransparency = 1
ScaledHolder.Parent = PARENT
Scale.Name = randomString()

Holder.Name = randomString()
Holder.Parent = ScaledHolder
Holder.Active = true
Holder.BackgroundColor3 = Color3.fromRGB(46, 46, 47)
Holder.BorderSizePixel = 0
Holder.Position = UDim2.new(1, -250, 1, -220)
Holder.Size = UDim2.new(0, 250, 0, 220)
Holder.ZIndex = 10
table.insert(shade2,Holder)

Title.Name = "Title"
Title.Parent = Holder
Title.Active = true
Title.BackgroundColor3 = Color3.fromRGB(36,36,37)
Title.BorderSizePixel = 0
Title.Size = UDim2.new(0, 250, 0, 20)
Title.Font = Enum.Font.SourceSans
Title.TextSize = 18
Title.Text = "Infinite Yield FE v" .. currentVersion

do
	local emoji = ({
		["01 01"] = "🎆",
		["02 14"] = "💝",
		["03 17"] = "☘️",
		[(function(Year)
			local A = math.floor(Year/100)
			local B = math.floor((13+8*A)/25)
			local C = (15-B+A-math.floor(A/4))%30
			local D = (4+A-math.floor(A/4))%7
			local E = (19*(Year%19)+C)%30
			local F = (2*(Year%4)+4*(Year%7)+6*E+D)%7
			local G = (22+E+F)
			if E == 29 and F == 6 then
				return "04 19"
			elseif E == 28 and F == 6 then
				return "04 18"
			elseif 31 < G then
				return ("04 %02d"):format(G-31)
			end
			return ("03 %02d"):format(G)
		end)(tonumber(os.date"%Y"))] = "🥚",
		["10 31"] = "🎃",
		["12 25"] = "🎄"
	})[os.date("%m %d")]
	if emoji then
		Title.Text = ("%s %s %s"):format(emoji, Title.Text, emoji)
	end
end

Title.TextColor3 = Color3.new(1, 1, 1)
Title.ZIndex = 10
table.insert(shade1,Title)
table.insert(text1,Title)

Dark.Name = "Dark"
Dark.Parent = Holder
Dark.Active = true
Dark.BackgroundColor3 = Color3.fromRGB(36, 36, 37)
Dark.BorderSizePixel = 0
Dark.Position = UDim2.new(0, 0, 0, 45)
Dark.Size = UDim2.new(0, 250, 0, 175)
Dark.ZIndex = 10
table.insert(shade1,Dark)

Cmdbar.Name = "Cmdbar"
Cmdbar.Parent = Holder
Cmdbar.BackgroundTransparency = 1
Cmdbar.BorderSizePixel = 0
Cmdbar.Position = UDim2.new(0, 5, 0, 20)
Cmdbar.Size = UDim2.new(0, 240, 0, 25)
Cmdbar.Font = Enum.Font.SourceSans
Cmdbar.TextSize = 18
Cmdbar.TextXAlignment = Enum.TextXAlignment.Left
Cmdbar.TextColor3 = Color3.new(1, 1, 1)
Cmdbar.Text = ""
Cmdbar.ZIndex = 10
Cmdbar.PlaceholderText = "Command Bar"

CMDsF.Name = "CMDs"
CMDsF.Parent = Holder
CMDsF.BackgroundTransparency = 1
CMDsF.BorderSizePixel = 0
CMDsF.Position = UDim2.new(0, 5, 0, 45)
CMDsF.Size = UDim2.new(0, 245, 0, 175)
CMDsF.ScrollBarImageColor3 = Color3.fromRGB(78,78,79)
CMDsF.BottomImage = "rbxasset://textures/ui/Scroll/scroll-middle.png"
CMDsF.CanvasSize = UDim2.new(0, 0, 0, 0)
CMDsF.MidImage = "rbxasset://textures/ui/Scroll/scroll-middle.png"
CMDsF.ScrollBarThickness = 8
CMDsF.TopImage = "rbxasset://textures/ui/Scroll/scroll-middle.png"
CMDsF.VerticalScrollBarInset = 'Always'
CMDsF.ZIndex = 10
table.insert(scroll,CMDsF)

cmdListLayout.Parent = CMDsF

SettingsButton.Name = "SettingsButton"
SettingsButton.Parent = Holder
SettingsButton.BackgroundTransparency = 1
SettingsButton.Position = UDim2.new(0, 230, 0, 0)
SettingsButton.Size = UDim2.new(0, 20, 0, 20)
SettingsButton.Image = getcustomasset("infiniteyield/assets/settings.png")
SettingsButton.ZIndex = 10

ReferenceButton = Instance.new("ImageButton")
ReferenceButton.Name = "ReferenceButton"
ReferenceButton.Parent = Holder
ReferenceButton.BackgroundTransparency = 1
ReferenceButton.Position = UDim2.new(0, 212, 0, 2)
ReferenceButton.Size = UDim2.new(0, 16, 0, 16)
ReferenceButton.Image = getcustomasset("infiniteyield/assets/reference.png")
ReferenceButton.ZIndex = 10

Settings.Name = "Settings"
Settings.Parent = Holder
Settings.Active = true
Settings.BackgroundColor3 = Color3.fromRGB(36, 36, 37)
Settings.BorderSizePixel = 0
Settings.Position = UDim2.new(0, 0, 0, 220)
Settings.Size = UDim2.new(0, 250, 0, 175)
Settings.ZIndex = 10
table.insert(shade1,Settings)

SettingsHolder = Instance.new("ScrollingFrame")
SettingsHolder.Name = "Holder"
SettingsHolder.Parent = Settings
SettingsHolder.BackgroundTransparency = 1
SettingsHolder.BorderSizePixel = 0
SettingsHolder.Size = UDim2.new(1,0,1,0)
SettingsHolder.ScrollBarImageColor3 = Color3.fromRGB(78,78,79)
SettingsHolder.BottomImage = "rbxasset://textures/ui/Scroll/scroll-middle.png"
SettingsHolder.CanvasSize = UDim2.new(0, 0, 0, 235)
SettingsHolder.MidImage = "rbxasset://textures/ui/Scroll/scroll-middle.png"
SettingsHolder.ScrollBarThickness = 8
SettingsHolder.TopImage = "rbxasset://textures/ui/Scroll/scroll-middle.png"
SettingsHolder.VerticalScrollBarInset = 'Always'
SettingsHolder.ZIndex = 10
table.insert(scroll,SettingsHolder)

Prefix.Name = "Prefix"
Prefix.Parent = SettingsHolder
Prefix.BackgroundColor3 = Color3.fromRGB(46, 46, 47)
Prefix.BorderSizePixel = 0
Prefix.BackgroundTransparency = 1
Prefix.Position = UDim2.new(0, 5, 0, 5)
Prefix.Size = UDim2.new(1, -10, 0, 20)
Prefix.Font = Enum.Font.SourceSans
Prefix.TextSize = 14
Prefix.Text = "Prefix"
Prefix.TextColor3 = Color3.new(1, 1, 1)
Prefix.TextXAlignment = Enum.TextXAlignment.Left
Prefix.ZIndex = 10
table.insert(shade2,Prefix)
table.insert(text1,Prefix)

PrefixBox.Name = "PrefixBox"
PrefixBox.Parent = Prefix
PrefixBox.BackgroundColor3 = Color3.fromRGB(78, 78, 79)
PrefixBox.BorderSizePixel = 0
PrefixBox.Position = UDim2.new(1, -20, 0, 0)
PrefixBox.Size = UDim2.new(0, 20, 0, 20)
PrefixBox.Font = Enum.Font.SourceSansBold
PrefixBox.TextSize = 14
PrefixBox.Text = ''
PrefixBox.TextColor3 = Color3.new(0, 0, 0)
PrefixBox.ZIndex = 10
table.insert(shade3,PrefixBox)
table.insert(text2,PrefixBox)

function makeSettingsButton(name,iconID,off)
	local button = Instance.new("TextButton")
	button.BackgroundColor3 = Color3.fromRGB(46, 46, 47)
	button.BorderSizePixel = 0
	button.Position = UDim2.new(0,0,0,0)
	button.Size = UDim2.new(1,0,0,25)
	button.Text = ""
	button.ZIndex = 10
	local icon = Instance.new("ImageLabel")
	icon.Name = "Icon"
	icon.Parent = button
	icon.Position = UDim2.new(0,5,0,5)
	icon.Size = UDim2.new(0,16,0,16)
	icon.BackgroundTransparency = 1
	icon.Image = iconID
	icon.ZIndex = 10
	if off then
		icon.ScaleType = Enum.ScaleType.Crop
		icon.ImageRectSize = Vector2.new(16,16)
		icon.ImageRectOffset = Vector2.new(off,0)
	end
	local label = Instance.new("TextLabel")
	label.Name = "ButtonLabel"
	label.Parent = button
	label.BackgroundTransparency = 1
	label.Text = name
	label.Position = UDim2.new(0,28,0,0)
	label.Size = UDim2.new(1,-28,1,0)
	label.Font = Enum.Font.SourceSans
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextSize = 14
	label.ZIndex = 10
	label.TextXAlignment = Enum.TextXAlignment.Left
	table.insert(shade2,button)
	table.insert(text1,label)
	return button
end

ColorsButton = makeSettingsButton("Edit Theme",getcustomasset("infiniteyield/assets/edittheme.png"))
ColorsButton.Position = UDim2.new(0, 5, 0, 55)
ColorsButton.Size = UDim2.new(1, -10, 0, 25)
ColorsButton.Name = "Colors"
ColorsButton.Parent = SettingsHolder

Keybinds = makeSettingsButton("Edit Keybinds",getcustomasset("infiniteyield/assets/editkeybinds.png"))
Keybinds.Position = UDim2.new(0, 5, 0, 85)
Keybinds.Size = UDim2.new(1, -10, 0, 25)
Keybinds.Name = "Keybinds"
Keybinds.Parent = SettingsHolder

Aliases = makeSettingsButton("Edit Aliases",getcustomasset("infiniteyield/assets/editaliases.png"))
Aliases.Position = UDim2.new(0, 5, 0, 115)
Aliases.Size = UDim2.new(1, -10, 0, 25)
Aliases.Name = "Aliases"
Aliases.Parent = SettingsHolder

StayOpen.Name = "StayOpen"
StayOpen.Parent = SettingsHolder
StayOpen.BackgroundColor3 = Color3.fromRGB(46, 46, 47)
StayOpen.BorderSizePixel = 0
StayOpen.BackgroundTransparency = 1
StayOpen.Position = UDim2.new(0, 5, 0, 30)
StayOpen.Size = UDim2.new(1, -10, 0, 20)
StayOpen.Font = Enum.Font.SourceSans
StayOpen.TextSize = 14
StayOpen.Text = "Keep Menu Open"
StayOpen.TextColor3 = Color3.new(1, 1, 1)
StayOpen.TextXAlignment = Enum.TextXAlignment.Left
StayOpen.ZIndex = 10
table.insert(shade2,StayOpen)
table.insert(text1,StayOpen)

Button.Name = "Button"
Button.Parent = StayOpen
Button.BackgroundColor3 = Color3.fromRGB(78, 78, 79)
Button.BorderSizePixel = 0
Button.Position = UDim2.new(1, -20, 0, 0)
Button.Size = UDim2.new(0, 20, 0, 20)
Button.ZIndex = 10
table.insert(shade3,Button)

On.Name = "On"
On.Parent = Button
On.BackgroundColor3 = Color3.fromRGB(150, 150, 151)
On.BackgroundTransparency = 1
On.BorderSizePixel = 0
On.Position = UDim2.new(0, 2, 0, 2)
On.Size = UDim2.new(0, 16, 0, 16)
On.Font = Enum.Font.SourceSans
On.FontSize = Enum.FontSize.Size14
On.Text = ""
On.TextColor3 = Color3.new(0, 0, 0)
On.ZIndex = 10

Positions = makeSettingsButton("Edit/Goto Waypoints",getcustomasset("infiniteyield/assets/editwaypoints.png"))
Positions.Position = UDim2.new(0, 5, 0, 145)
Positions.Size = UDim2.new(1, -10, 0, 25)
Positions.Name = "Waypoints"
Positions.Parent = SettingsHolder

EventBind = makeSettingsButton("Edit Event Binds",getcustomasset("infiniteyield/assets/bindsandplugins.png"),759)
EventBind.Position = UDim2.new(0, 5, 0, 205)
EventBind.Size = UDim2.new(1, -10, 0, 25)
EventBind.Name = "EventBinds"
EventBind.Parent = SettingsHolder

Plugins = makeSettingsButton("Manage Plugins",getcustomasset("infiniteyield/assets/bindsandplugins.png"),743)
Plugins.Position = UDim2.new(0, 5, 0, 175)
Plugins.Size = UDim2.new(1, -10, 0, 25)
Plugins.Name = "Plugins"
Plugins.Parent = SettingsHolder

Example.Name = "Example"
Example.Parent = Holder
Example.BackgroundTransparency = 1
Example.BorderSizePixel = 0
Example.Size = UDim2.new(0, 190, 0, 20)
Example.Visible = false
Example.Font = Enum.Font.SourceSans
Example.TextSize = 18
Example.Text = "Example"
Example.TextColor3 = Color3.new(1, 1, 1)
Example.TextXAlignment = Enum.TextXAlignment.Left
Example.ZIndex = 10
table.insert(text1,Example)

Notification.Name = randomString()
Notification.Parent = ScaledHolder
Notification.BackgroundColor3 = Color3.fromRGB(36, 36, 37)
Notification.BorderSizePixel = 0
Notification.Position = UDim2.new(1, -500, 1, 20)
Notification.Size = UDim2.new(0, 250, 0, 100)
Notification.ZIndex = 10
table.insert(shade1,Notification)

Title_2.Name = "Title"
Title_2.Parent = Notification
Title_2.BackgroundColor3 = Color3.fromRGB(46, 46, 47)
Title_2.BorderSizePixel = 0
Title_2.Size = UDim2.new(0, 250, 0, 20)
Title_2.Font = Enum.Font.SourceSans
Title_2.TextSize = 14
Title_2.Text = "Notification Title"
Title_2.TextColor3 = Color3.new(1, 1, 1)
Title_2.ZIndex = 10
table.insert(shade2,Title_2)
table.insert(text1,Title_2)

Text_2.Name = "Text"
Text_2.Parent = Notification
Text_2.BackgroundTransparency = 1
Text_2.BorderSizePixel = 0
Text_2.Position = UDim2.new(0, 5, 0, 25)
Text_2.Size = UDim2.new(0, 240, 0, 75)
Text_2.Font = Enum.Font.SourceSans
Text_2.TextSize = 16
Text_2.Text = "Notification Text"
Text_2.TextColor3 = Color3.new(1, 1, 1)
Text_2.TextWrapped = true
Text_2.ZIndex = 10
table.insert(text1,Text_2)

CloseButton.Name = "CloseButton"
CloseButton.Parent = Notification
CloseButton.BackgroundTransparency = 1
CloseButton.Position = UDim2.new(1, -20, 0, 0)
CloseButton.Size = UDim2.new(0, 20, 0, 20)
CloseButton.Text = ""
CloseButton.ZIndex = 10

CloseImage.Parent = CloseButton
CloseImage.BackgroundColor3 = Color3.new(1, 1, 1)
CloseImage.BackgroundTransparency = 1
CloseImage.Position = UDim2.new(0, 5, 0, 5)
CloseImage.Size = UDim2.new(0, 10, 0, 10)
CloseImage.Image = getcustomasset("infiniteyield/assets/close.png")
CloseImage.ZIndex = 10

PinButton.Name = "PinButton"
PinButton.Parent = Notification
PinButton.BackgroundTransparency = 1
PinButton.Size = UDim2.new(0, 20, 0, 20)
PinButton.ZIndex = 10
PinButton.Text = ""

PinImage.Parent = PinButton
PinImage.BackgroundColor3 = Color3.new(1, 1, 1)
PinImage.BackgroundTransparency = 1
PinImage.Position = UDim2.new(0, 3, 0, 3)
PinImage.Size = UDim2.new(0, 14, 0, 14)
PinImage.ZIndex = 10
PinImage.Image = getcustomasset("infiniteyield/assets/pin.png")

Tooltip.Name = randomString()
Tooltip.Parent = ScaledHolder
Tooltip.Active = true
Tooltip.BackgroundColor3 = Color3.fromRGB(36, 36, 37)
Tooltip.BackgroundTransparency = 0.1
Tooltip.BorderSizePixel = 0
Tooltip.Size = UDim2.new(0, 200, 0, 96)
Tooltip.Visible = false
Tooltip.ZIndex = 10
table.insert(shade1,Tooltip)

Title_3.Name = "Title"
Title_3.Parent = Tooltip
Title_3.BackgroundColor3 = Color3.fromRGB(46, 46, 47)
Title_3.BackgroundTransparency = 0.1
Title_3.BorderSizePixel = 0
Title_3.Size = UDim2.new(0, 200, 0, 20)
Title_3.Font = Enum.Font.SourceSans
Title_3.TextSize = 14
Title_3.Text = ""
Title_3.TextColor3 = Color3.new(1, 1, 1)
Title_3.TextTransparency = 0.1
Title_3.ZIndex = 10
table.insert(shade2,Title_3)
table.insert(text1,Title_3)

Description.Name = "Description"
Description.Parent = Tooltip
Description.BackgroundTransparency = 1
Description.BorderSizePixel = 0
Description.Size = UDim2.new(0,180,0,72)
Description.Position = UDim2.new(0,10,0,18)
Description.Font = Enum.Font.SourceSans
Description.TextSize = 16
Description.Text = ""
Description.TextColor3 = Color3.new(1, 1, 1)
Description.TextTransparency = 0.1
Description.TextWrapped = true
Description.ZIndex = 10
table.insert(text1,Description)

IntroBackground.Name = "IntroBackground"
IntroBackground.Parent = Holder
IntroBackground.Active = true
IntroBackground.BackgroundColor3 = Color3.fromRGB(36, 36, 37)
IntroBackground.BorderSizePixel = 0
IntroBackground.Position = UDim2.new(0, 0, 0, 45)
IntroBackground.Size = UDim2.new(0, 250, 0, 175)
IntroBackground.ZIndex = 10

Logo.Name = "Logo"
Logo.Parent = Holder
Logo.BackgroundTransparency = 1
Logo.BorderSizePixel = 0
Logo.Position = UDim2.new(0, 125, 0, 127)
Logo.Size = UDim2.new(0, 10, 0, 10)
Logo.Image = getcustomasset("infiniteyield/assets/logo.png")
Logo.ImageTransparency = 0
Logo.ZIndex = 10

Credits.Name = "Credits"
Credits.Parent = Holder
Credits.BackgroundTransparency = 1
Credits.BorderSizePixel = 0
Credits.Position = UDim2.new(0, 0, 0.9, 30)
Credits.Size = UDim2.new(0, 250, 0, 20)
Credits.Font = Enum.Font.SourceSansLight
Credits.FontSize = Enum.FontSize.Size14
Credits.Text = "Edge // Zwolf // Moon // Toon // Peyton // ATP"
Credits.TextColor3 = Color3.new(1, 1, 1)
Credits.ZIndex = 10

KeybindsFrame.Name = "KeybindsFrame"
KeybindsFrame.Parent = Settings
KeybindsFrame.Active = true
KeybindsFrame.BackgroundColor3 = Color3.fromRGB(36, 36, 37)
KeybindsFrame.BorderSizePixel = 0
KeybindsFrame.Position = UDim2.new(0, 0, 0, 175)
KeybindsFrame.Size = UDim2.new(0, 250, 0, 175)
KeybindsFrame.ZIndex = 10
table.insert(shade1,KeybindsFrame)

Close.Name = "Close"
Close.Parent = KeybindsFrame
Close.BackgroundColor3 = Color3.fromRGB(46, 46, 47)
Close.BorderSizePixel = 0
Close.Position = UDim2.new(0, 205, 0, 150)
Close.Size = UDim2.new(0, 40, 0, 20)
Close.Font = Enum.Font.SourceSans
Close.TextSize = 14
Close.Text = "Close"
Close.TextColor3 = Color3.new(1, 1, 1)
Close.ZIndex = 10
table.insert(shade2,Close)
table.insert(text1,Close)

Add.Name = "Add"
Add.Parent = KeybindsFrame
Add.BackgroundColor3 = Color3.fromRGB(46, 46, 47)
Add.BorderSizePixel = 0
Add.Position = UDim2.new(0, 5, 0, 150)
Add.Size = UDim2.new(0, 40, 0, 20)
Add.Font = Enum.Font.SourceSans
Add.TextSize = 14
Add.Text = "Add"
Add.TextColor3 = Color3.new(1, 1, 1)
Add.ZIndex = 10
table.insert(shade2,Add)
table.insert(text1,Add)

Delete.Name = "Delete"
Delete.Parent = KeybindsFrame
Delete.BackgroundColor3 = Color3.fromRGB(46, 46, 47)
Delete.BorderSizePixel = 0
Delete.Position = UDim2.new(0, 50, 0, 150)
Delete.Size = UDim2.new(0, 40, 0, 20)
Delete.Font = Enum.Font.SourceSans
Delete.TextSize = 14
Delete.Text = "Clear"
Delete.TextColor3 = Color3.new(1, 1, 1)
Delete.ZIndex = 10
table.insert(shade2,Delete)
table.insert(text1,Delete)

Holder_2.Name = "Holder"
Holder_2.Parent = KeybindsFrame
Holder_2.BackgroundTransparency = 1
Holder_2.BorderSizePixel = 0
Holder_2.Position = UDim2.new(0, 0, 0, 0)
Holder_2.Size = UDim2.new(0, 250, 0, 145)
Holder_2.ScrollBarImageColor3 = Color3.fromRGB(78,78,79)
Holder_2.BottomImage = "rbxasset://textures/ui/Scroll/scroll-middle.png"
Holder_2.CanvasSize = UDim2.new(0, 0, 0, 0)
Holder_2.MidImage = "rbxasset://textures/ui/Scroll/scroll-middle.png"
Holder_2.ScrollBarThickness = 0
Holder_2.TopImage = "rbxasset://textures/ui/Scroll/scroll-middle.png"
Holder_2.VerticalScrollBarInset = 'Always'
Holder_2.ZIndex = 10

Example_2.Name = "Example"
Example_2.Parent = KeybindsFrame
Example_2.BackgroundColor3 = Color3.fromRGB(46, 46, 47)
Example_2.BorderSizePixel = 0
Example_2.Size = UDim2.new(0, 10, 0, 20)
Example_2.Visible = false
Example_2.ZIndex = 10
table.insert(shade2,Example_2)

Text_3.Name = "Text"
Text_3.Parent = Example_2
Text_3.BackgroundColor3 = Color3.fromRGB(46, 46, 47)
Text_3.BorderSizePixel = 0
Text_3.Position = UDim2.new(0, 10, 0, 0)
Text_3.Size = UDim2.new(0, 240, 0, 20)
Text_3.Font = Enum.Font.SourceSans
Text_3.TextSize = 14
Text_3.Text = "nom"
Text_3.TextColor3 = Color3.new(1, 1, 1)
Text_3.TextXAlignment = Enum.TextXAlignment.Left
Text_3.ZIndex = 10
table.insert(shade2,Text_3)
table.insert(text1,Text_3)

Delete_2.Name = "Delete"
Delete_2.Parent = Text_3
Delete_2.BackgroundColor3 = Color3.fromRGB(78, 78, 79)
Delete_2.BorderSizePixel = 0
Delete_2.Position = UDim2.new(0, 200, 0, 0)
Delete_2.Size = UDim2.new(0, 40, 0, 20)
Delete_2.Font = Enum.Font.SourceSans
Delete_2.TextSize = 14
Delete_2.Text = "Delete"
Delete_2.TextColor3 = Color3.new(0, 0, 0)
Delete_2.ZIndex = 10
table.insert(shade3,Delete_2)
table.insert(text2,Delete_2)

KeybindEditor.Name = randomString()
KeybindEditor.Parent = ScaledHolder
KeybindEditor.Active = true
KeybindEditor.BackgroundTransparency = 1
KeybindEditor.Position = UDim2.new(0.5, -180, 0, -500)
KeybindEditor.Size = UDim2.new(0, 360, 0, 20)
KeybindEditor.ZIndex = 10

background_2.Name = "background"
background_2.Parent = KeybindEditor
background_2.Active = true
background_2.BackgroundColor3 = Color3.fromRGB(36, 36, 37)
background_2.BorderSizePixel = 0
background_2.Position = UDim2.new(0, 0, 0, 20)
background_2.Size = UDim2.new(0, 360, 0, 185)
background_2.ZIndex = 10
table.insert(shade1,background_2)

Dark_3.Name = "Dark"
Dark_3.Parent = background_2
Dark_3.Active = true
Dark_3.BackgroundColor3 = Color3.fromRGB(46, 46, 47)
Dark_3.BorderSizePixel = 0
Dark_3.Position = UDim2.new(0, 135, 0, 0)
Dark_3.Size = UDim2.new(0, 2, 0, 185)
Dark_3.ZIndex = 10
table.insert(shade2,Dark_3)

Directions.Name = "Directions"
Directions.Parent = background_2
Directions.BackgroundTransparency = 1
Directions.BorderSizePixel = 0
Directions.Position = UDim2.new(0, 10, 0, 15)
Directions.Size = UDim2.new(0, 115, 0, 90)
Directions.ZIndex = 10
Directions.Font = Enum.Font.SourceSans
Directions.Text = "Click the button below and press a key/mouse button. Then select what you want to bind it to."
Directions.TextColor3 = Color3.fromRGB(255, 255, 255)
Directions.TextSize = 14.000
Directions.TextWrapped = true
Directions.TextYAlignment = Enum.TextYAlignment.Top
table.insert(text1,Directions)

BindTo.Name = "BindTo"
BindTo.Parent = background_2
BindTo.BackgroundColor3 = Color3.fromRGB(46, 46, 47)
BindTo.BorderSizePixel = 0
BindTo.Position = UDim2.new(0, 10, 0, 95)
BindTo.Size = UDim2.new(0, 115, 0, 50)
BindTo.ZIndex = 10
BindTo.Font = Enum.Font.SourceSans
BindTo.Text = "Click to bind"
BindTo.TextColor3 = Color3.fromRGB(255, 255, 255)
BindTo.TextSize = 16.000
table.insert(shade2,BindTo)
table.insert(text1,BindTo)

TriggerLabel.Name = "TriggerLabel"
TriggerLabel.Parent = background_2
TriggerLabel.BackgroundTransparency = 1
TriggerLabel.Position = UDim2.new(0, 10, 0, 155)
TriggerLabel.Size = UDim2.new(0, 45, 0, 20)
TriggerLabel.ZIndex = 10
TriggerLabel.Font = Enum.Font.SourceSans
TriggerLabel.Text = "Trigger:"
TriggerLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
TriggerLabel.TextSize = 14.000
TriggerLabel.TextXAlignment = Enum.TextXAlignment.Left
table.insert(text1,TriggerLabel)

BindTriggerSelect.Name = "BindTo"
BindTriggerSelect.Parent = background_2
BindTriggerSelect.BackgroundColor3 = Color3.fromRGB(46, 46, 47)
BindTriggerSelect.BorderSizePixel = 0
BindTriggerSelect.Position = UDim2.new(0, 60, 0, 155)
BindTriggerSelect.Size = UDim2.new(0, 65, 0, 20)
BindTriggerSelect.ZIndex = 10
BindTriggerSelect.Font = Enum.Font.SourceSans
BindTriggerSelect.Text = "KeyDown"
BindTriggerSelect.TextColor3 = Color3.fromRGB(255, 255, 255)
BindTriggerSelect.TextSize = 16.000
table.insert(shade2,BindTriggerSelect)
table.insert(text1,BindTriggerSelect)

Add_2.Name = "Add"
Add_2.Parent = background_2
Add_2.BackgroundColor3 = Color3.fromRGB(46, 46, 47)
Add_2.BorderSizePixel = 0
Add_2.Position = UDim2.new(0, 310, 0, 35)
Add_2.Size = UDim2.new(0, 40, 0, 20)
Add_2.ZIndex = 10
Add_2.Font = Enum.Font.SourceSans
Add_2.Text = "Add"
Add_2.TextColor3 = Color3.fromRGB(255, 255, 255)
Add_2.TextSize = 14.000
table.insert(shade2,Add_2)
table.insert(text1,Add_2)

Toggles.Name = "Toggles"
Toggles.Parent = background_2
Toggles.BackgroundTransparency = 1
Toggles.BorderSizePixel = 0
Toggles.Position = UDim2.new(0, 150, 0, 125)
Toggles.Size = UDim2.new(0, 200, 0, 50)
Toggles.ZIndex = 10
Toggles.BottomImage = "rbxasset://textures/ui/Scroll/scroll-middle.png"
Toggles.CanvasSize = UDim2.new(0, 0, 0, 50)
Toggles.ScrollBarThickness = 8
Toggles.TopImage = "rbxasset://textures/ui/Scroll/scroll-middle.png"
Toggles.VerticalScrollBarInset = Enum.ScrollBarInset.Always
table.insert(scroll,Toggles)

ClickTP.Name = "Click TP (Hold Key & Click)"
ClickTP.Parent = Toggles
ClickTP.BackgroundColor3 = Color3.fromRGB(46, 46, 47)
ClickTP.BorderSizePixel = 0
ClickTP.Size = UDim2.new(0, 200, 0, 20)
ClickTP.ZIndex = 10
ClickTP.Font = Enum.Font.SourceSans
ClickTP.Text = "    Click TP (Hold Key & Click)"
ClickTP.TextColor3 = Color3.fromRGB(255, 255, 255)
ClickTP.TextSize = 14.000
ClickTP.TextXAlignment = Enum.TextXAlignment.Left
table.insert(shade2,ClickTP)
table.insert(text1,ClickTP)

Select.Name = "Select"
Select.Parent = ClickTP
Select.BackgroundColor3 = Color3.fromRGB(78, 78, 79)
Select.BorderSizePixel = 0
Select.Position = UDim2.new(0, 160, 0, 0)
Select.Size = UDim2.new(0, 40, 0, 20)
Select.ZIndex = 10
Select.Font = Enum.Font.SourceSans
Select.Text = "Add"
Select.TextColor3 = Color3.fromRGB(0, 0, 0)
Select.TextSize = 14.000
table.insert(shade3,Select)
table.insert(text2,Select)

ClickDelete.Name = "Click Delete (Hold Key & Click)"
ClickDelete.Parent = Toggles
ClickDelete.BackgroundColor3 = Color3.fromRGB(46, 46, 47)
ClickDelete.BorderSizePixel = 0
ClickDelete.Position = UDim2.new(0, 0, 0, 25)
ClickDelete.Size = UDim2.new(0, 200, 0, 20)
ClickDelete.ZIndex = 10
ClickDelete.Font = Enum.Font.SourceSans
ClickDelete.Text = "    Click Delete (Hold Key & Click)"
ClickDelete.TextColor3 = Color3.fromRGB(255, 255, 255)
ClickDelete.TextSize = 14.000
ClickDelete.TextXAlignment = Enum.TextXAlignment.Left
table.insert(shade2,ClickDelete)
table.insert(text1,ClickDelete)

Select_2.Name = "Select"
Select_2.Parent = ClickDelete
Select_2.BackgroundColor3 = Color3.fromRGB(78, 78, 79)
Select_2.BorderSizePixel = 0
Select_2.Position = UDim2.new(0, 160, 0, 0)
Select_2.Size = UDim2.new(0, 40, 0, 20)
Select_2.ZIndex = 10
Select_2.Font = Enum.Font.SourceSans
Select_2.Text = "Add"
Select_2.TextColor3 = Color3.fromRGB(0, 0, 0)
Select_2.TextSize = 14.000
table.insert(shade3,Select_2)
table.insert(text2,Select_2)

Cmdbar_2.Name = "Cmdbar_2"
Cmdbar_2.Parent = background_2
Cmdbar_2.BackgroundColor3 = Color3.fromRGB(46, 46, 47)
Cmdbar_2.BorderSizePixel = 0
Cmdbar_2.Position = UDim2.new(0, 150, 0, 35)
Cmdbar_2.Size = UDim2.new(0, 150, 0, 20)
Cmdbar_2.ZIndex = 10
Cmdbar_2.Font = Enum.Font.SourceSans
Cmdbar_2.PlaceholderText = "Command"
Cmdbar_2.Text = ""
Cmdbar_2.TextColor3 = Color3.fromRGB(255, 255, 255)
Cmdbar_2.TextSize = 14.000
Cmdbar_2.TextXAlignment = Enum.TextXAlignment.Left

Cmdbar_3.Name = "Cmdbar_3"
Cmdbar_3.Parent = background_2
Cmdbar_3.BackgroundColor3 = Color3.fromRGB(46, 46, 47)
Cmdbar_3.BorderSizePixel = 0
Cmdbar_3.Position = UDim2.new(0, 150, 0, 60)
Cmdbar_3.Size = UDim2.new(0, 150, 0, 20)
Cmdbar_3.ZIndex = 10
Cmdbar_3.Font = Enum.Font.SourceSans
Cmdbar_3.PlaceholderText = "Command 2"
Cmdbar_3.Text = ""
Cmdbar_3.TextColor3 = Color3.fromRGB(255, 255, 255)
Cmdbar_3.TextSize = 14.000
Cmdbar_3.TextXAlignment = Enum.TextXAlignment.Left

CreateToggle.Name = "CreateToggle"
CreateToggle.Parent = background_2
CreateToggle.BackgroundColor3 = Color3.fromRGB(46, 46, 47)
CreateToggle.BackgroundTransparency = 1
CreateToggle.BorderSizePixel = 0
CreateToggle.Position = UDim2.new(0, 152, 0, 10)
CreateToggle.Size = UDim2.new(0, 198, 0, 20)
CreateToggle.ZIndex = 10
CreateToggle.Font = Enum.Font.SourceSans
CreateToggle.Text = "Create Toggle"
CreateToggle.TextColor3 = Color3.fromRGB(255, 255, 255)
CreateToggle.TextSize = 14.000
CreateToggle.TextXAlignment = Enum.TextXAlignment.Left
table.insert(text1,CreateToggle)

Button_2.Name = "Button"
Button_2.Parent = CreateToggle
Button_2.BackgroundColor3 = Color3.fromRGB(78, 78, 79)
Button_2.BorderSizePixel = 0
Button_2.Position = UDim2.new(1, -20, 0, 0)
Button_2.Size = UDim2.new(0, 20, 0, 20)
Button_2.ZIndex = 10
table.insert(shade3,Button_2)

On_2.Name = "On"
On_2.Parent = Button_2
On_2.BackgroundColor3 = Color3.fromRGB(150, 150, 151)
On_2.BackgroundTransparency = 1
On_2.BorderSizePixel = 0
On_2.Position = UDim2.new(0, 2, 0, 2)
On_2.Size = UDim2.new(0, 16, 0, 16)
On_2.ZIndex = 10
On_2.Font = Enum.Font.SourceSans
On_2.Text = ""
On_2.TextColor3 = Color3.fromRGB(0, 0, 0)
On_2.TextSize = 14.000

shadow_2.Name = "shadow"
shadow_2.Parent = KeybindEditor
shadow_2.BackgroundColor3 = Color3.fromRGB(46, 46, 47)
shadow_2.BorderSizePixel = 0
shadow_2.Size = UDim2.new(0, 360, 0, 20)
shadow_2.ZIndex = 10
table.insert(shade2,shadow_2)

PopupText_2.Name = "PopupText_2"
PopupText_2.Parent = shadow_2
PopupText_2.BackgroundTransparency = 1
PopupText_2.Size = UDim2.new(1, 0, 0.949999988, 0)
PopupText_2.ZIndex = 10
PopupText_2.Font = Enum.Font.SourceSans
PopupText_2.Text = "Set Keybinds"
PopupText_2.TextColor3 = Color3.fromRGB(255, 255, 255)
PopupText_2.TextSize = 14.000
PopupText_2.TextWrapped = true
table.insert(text1,PopupText_2)

Exit_2.Name = "Exit_2"
Exit_2.Parent = shadow_2
Exit_2.BackgroundTransparency = 1
Exit_2.Position = UDim2.new(1, -20, 0, 0)
Exit_2.Size = UDim2.new(0, 20, 0, 20)
Exit_2.ZIndex = 10
Exit_2.Text = ""

ExitImage_2.Parent = Exit_2
ExitImage_2.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
ExitImage_2.BackgroundTransparency = 1
ExitImage_2.Position = UDim2.new(0, 5, 0, 5)
ExitImage_2.Size = UDim2.new(0, 10, 0, 10)
ExitImage_2.ZIndex = 10
ExitImage_2.Image = getcustomasset("infiniteyield/assets/close.png")

PositionsFrame.Name = "PositionsFrame"
PositionsFrame.Parent = Settings
PositionsFrame.Active = true
PositionsFrame.BackgroundColor3 = Color3.fromRGB(36, 36, 37)
PositionsFrame.BorderSizePixel = 0
PositionsFrame.Size = UDim2.new(0, 250, 0, 175)
PositionsFrame.Position = UDim2.new(0, 0, 0, 175)
PositionsFrame.ZIndex = 10
table.insert(shade1,PositionsFrame)

Close_3.Name = "Close"
Close_3.Parent = PositionsFrame
Close_3.BackgroundColor3 = Color3.fromRGB(46, 46, 47)
Close_3.BorderSizePixel = 0
Close_3.Position = UDim2.new(0, 205, 0, 150)
Close_3.Size = UDim2.new(0, 40, 0, 20)
Close_3.Font = Enum.Font.SourceSans
Close_3.TextSize = 14
Close_3.Text = "Close"
Close_3.TextColor3 = Color3.new(1, 1, 1)
Close_3.ZIndex = 10
table.insert(shade2,Close_3)
table.insert(text1,Close_3)

Delete_5.Name = "Delete"
Delete_5.Parent = PositionsFrame
Delete_5.BackgroundColor3 = Color3.fromRGB(46, 46, 47)
Delete_5.BorderSizePixel = 0
Delete_5.Position = UDim2.new(0, 50, 0, 150)
Delete_5.Size = UDim2.new(0, 40, 0, 20)
Delete_5.Font = Enum.Font.SourceSans
Delete_5.TextSize = 14
Delete_5.Text = "Clear"
Delete_5.TextColor3 = Color3.new(1, 1, 1)
Delete_5.ZIndex = 10
table.insert(shade2,Delete_5)
table.insert(text1,Delete_5)

Part.Name = "PartGoto"
Part.Parent = PositionsFrame
Part.BackgroundColor3 = Color3.fromRGB(46, 46, 47)
Part.BorderSizePixel = 0
Part.Position = UDim2.new(0, 5, 0, 150)
Part.Size = UDim2.new(0, 40, 0, 20)
Part.Font = Enum.Font.SourceSans
Part.TextSize = 14
Part.Text = "Part"
Part.TextColor3 = Color3.new(1, 1, 1)
Part.ZIndex = 10
table.insert(shade2,Part)
table.insert(text1,Part)

Holder_4.Name = "Holder"
Holder_4.Parent = PositionsFrame
Holder_4.BackgroundTransparency = 1
Holder_4.BorderSizePixel = 0
Holder_4.Position = UDim2.new(0, 0, 0, 0)
Holder_4.Selectable = false
Holder_4.Size = UDim2.new(0, 250, 0, 145)
Holder_4.ScrollBarImageColor3 = Color3.fromRGB(78,78,79)
Holder_4.BottomImage = "rbxasset://textures/ui/Scroll/scroll-middle.png"
Holder_4.CanvasSize = UDim2.new(0, 0, 0, 0)
Holder_4.MidImage = "rbxasset://textures/ui/Scroll/scroll-middle.png"
Holder_4.ScrollBarThickness = 0
Holder_4.TopImage = "rbxasset://textures/ui/Scroll/scroll-middle.png"
Holder_4.VerticalScrollBarInset = 'Always'
Holder_4.ZIndex = 10

Example_4.Name = "Example"
Example_4.Parent = PositionsFrame
Example_4.BackgroundColor3 = Color3.fromRGB(46, 46, 47)
Example_4.BorderSizePixel = 0
Example_4.Size = UDim2.new(0, 10, 0, 20)
Example_4.Visible = false
Example_4.Position = UDim2.new(0, 0, 0, -5)
Example_4.ZIndex = 10
table.insert(shade2,Example_4)

Text_5.Name = "Text"
Text_5.Parent = Example_4
Text_5.BackgroundColor3 = Color3.fromRGB(46, 46, 47)
Text_5.BorderSizePixel = 0
Text_5.Position = UDim2.new(0, 10, 0, 0)
Text_5.Size = UDim2.new(0, 240, 0, 20)
Text_5.Font = Enum.Font.SourceSans
Text_5.TextSize = 14
Text_5.Text = "Position"
Text_5.TextColor3 = Color3.new(1, 1, 1)
Text_5.TextXAlignment = Enum.TextXAlignment.Left
Text_5.ZIndex = 10
table.insert(shade2,Text_5)
table.insert(text1,Text_5)

Delete_6.Name = "Delete"
Delete_6.Parent = Text_5
Delete_6.BackgroundColor3 = Color3.fromRGB(78, 78, 79)
Delete_6.BorderSizePixel = 0
Delete_6.Position = UDim2.new(0, 200, 0, 0)
Delete_6.Size = UDim2.new(0, 40, 0, 20)
Delete_6.Font = Enum.Font.SourceSans
Delete_6.TextSize = 14
Delete_6.Text = "Delete"
Delete_6.TextColor3 = Color3.new(0, 0, 0)
Delete_6.ZIndex = 10
table.insert(shade3,Delete_6)
table.insert(text2,Delete_6)

TP.Name = "TP"
TP.Parent = Text_5
TP.BackgroundColor3 = Color3.fromRGB(78, 78, 79)
TP.BorderSizePixel = 0
TP.Position = UDim2.new(0, 155, 0, 0)
TP.Size = UDim2.new(0, 40, 0, 20)
TP.Font = Enum.Font.SourceSans
TP.TextSize = 14
TP.Text = "Goto"
TP.TextColor3 = Color3.new(0, 0, 0)
TP.ZIndex = 10
table.insert(shade3,TP)
table.insert(text2,TP)

AliasesFrame.Name = "AliasesFrame"
AliasesFrame.Parent = Settings
AliasesFrame.Active = true
AliasesFrame.BackgroundColor3 = Color3.fromRGB(36, 36, 37)
AliasesFrame.BorderSizePixel = 0
AliasesFrame.Position = UDim2.new(0, 0, 0, 175)
AliasesFrame.Size = UDim2.new(0, 250, 0, 175)
AliasesFrame.ZIndex = 10
table.insert(shade1,AliasesFrame)

Close_2.Name = "Close"
Close_2.Parent = AliasesFrame
Close_2.BackgroundColor3 = Color3.fromRGB(46, 46, 47)
Close_2.BorderSizePixel = 0
Close_2.Position = UDim2.new(0, 205, 0, 150)
Close_2.Size = UDim2.new(0, 40, 0, 20)
Close_2.Font = Enum.Font.SourceSans
Close_2.TextSize = 14
Close_2.Text = "Close"
Close_2.TextColor3 = Color3.new(1, 1, 1)
Close_2.ZIndex = 10
table.insert(shade2,Close_2)
table.insert(text1,Close_2)

Delete_3.Name = "Delete"
Delete_3.Parent = AliasesFrame
Delete_3.BackgroundColor3 = Color3.fromRGB(46, 46, 47)
Delete_3.BorderSizePixel = 0
Delete_3.Position = UDim2.new(0, 5, 0, 150)
Delete_3.Size = UDim2.new(0, 40, 0, 20)
Delete_3.Font = Enum.Font.SourceSans
Delete_3.TextSize = 14
Delete_3.Text = "Clear"
Delete_3.TextColor3 = Color3.new(1, 1, 1)
Delete_3.ZIndex = 10
table.insert(shade2,Delete_3)
table.insert(text1,Delete_3)

Holder_3.Name = "Holder"
Holder_3.Parent = AliasesFrame
Holder_3.BackgroundTransparency = 1
Holder_3.BorderSizePixel = 0
Holder_3.Position = UDim2.new(0, 0, 0, 0)
Holder_3.Size = UDim2.new(0, 250, 0, 145)
Holder_3.ScrollBarImageColor3 = Color3.fromRGB(78,78,79)
Holder_3.BottomImage = "rbxasset://textures/ui/Scroll/scroll-middle.png"
Holder_3.CanvasSize = UDim2.new(0, 0, 0, 0)
Holder_3.MidImage = "rbxasset://textures/ui/Scroll/scroll-middle.png"
Holder_3.ScrollBarThickness = 0
Holder_3.TopImage = "rbxasset://textures/ui/Scroll/scroll-middle.png"
Holder_3.VerticalScrollBarInset = 'Always'
Holder_3.ZIndex = 10

Example_3.Name = "Example"
Example_3.Parent = AliasesFrame
Example_3.BackgroundColor3 = Color3.fromRGB(46, 46, 47)
Example_3.BorderSizePixel = 0
Example_3.Size = UDim2.new(0, 10, 0, 20)
Example_3.Visible = false
Example_3.ZIndex = 10
table.insert(shade2,Example_3)

Text_4.Name = "Text"
Text_4.Parent = Example_3
Text_4.BackgroundColor3 = Color3.fromRGB(46, 46, 47)
Text_4.BorderSizePixel = 0
Text_4.Position = UDim2.new(0, 10, 0, 0)
Text_4.Size = UDim2.new(0, 240, 0, 20)
Text_4.Font = Enum.Font.SourceSans
Text_4.TextSize = 14
Text_4.Text = "honk"
Text_4.TextColor3 = Color3.new(1, 1, 1)
Text_4.TextXAlignment = Enum.TextXAlignment.Left
Text_4.ZIndex = 10
table.insert(shade2,Text_4)
table.insert(text1,Text_4)

Delete_4.Name = "Delete"
Delete_4.Parent = Text_4
Delete_4.BackgroundColor3 = Color3.fromRGB(78, 78, 79)
Delete_4.BorderSizePixel = 0
Delete_4.Position = UDim2.new(0, 200, 0, 0)
Delete_4.Size = UDim2.new(0, 40, 0, 20)
Delete_4.Font = Enum.Font.SourceSans
Delete_4.TextSize = 14
Delete_4.Text = "Delete"
Delete_4.TextColor3 = Color3.new(0, 0, 0)
Delete_4.ZIndex = 10
table.insert(shade3,Delete_4)
table.insert(text2,Delete_4)

PluginsFrame.Name = "PluginsFrame"
PluginsFrame.Parent = Settings
PluginsFrame.Active = true
PluginsFrame.BackgroundColor3 = Color3.fromRGB(36, 36, 37)
PluginsFrame.BorderSizePixel = 0
PluginsFrame.Position = UDim2.new(0, 0, 0, 175)
PluginsFrame.Size = UDim2.new(0, 250, 0, 175)
PluginsFrame.ZIndex = 10
table.insert(shade1,PluginsFrame)

Close_4.Name = "Close"
Close_4.Parent = PluginsFrame
Close_4.BackgroundColor3 = Color3.fromRGB(46, 46, 47)
Close_4.BorderSizePixel = 0
Close_4.Position = UDim2.new(0, 205, 0, 150)
Close_4.Size = UDim2.new(0, 40, 0, 20)
Close_4.Font = Enum.Font.SourceSans
Close_4.TextSize = 14
Close_4.Text = "Close"
Close_4.TextColor3 = Color3.new(1, 1, 1)
Close_4.ZIndex = 10
table.insert(shade2,Close_4)
table.insert(text1,Close_4)

Add_3.Name = "Add"
Add_3.Parent = PluginsFrame
Add_3.BackgroundColor3 = Color3.fromRGB(46, 46, 47)
Add_3.BorderSizePixel = 0
Add_3.Position = UDim2.new(0, 5, 0, 150)
Add_3.Size = UDim2.new(0, 40, 0, 20)
Add_3.Font = Enum.Font.SourceSans
Add_3.TextSize = 14
Add_3.Text = "Add"
Add_3.TextColor3 = Color3.new(1, 1, 1)
Add_3.ZIndex = 10
table.insert(shade2,Add_3)
table.insert(text1,Add_3)

Holder_5.Name = "Holder"
Holder_5.Parent = PluginsFrame
Holder_5.BackgroundTransparency = 1
Holder_5.BorderSizePixel = 0
Holder_5.Position = UDim2.new(0, 0, 0, 0)
Holder_5.Selectable = false
Holder_5.Size = UDim2.new(0, 250, 0, 145)
Holder_5.ScrollBarImageColor3 = Color3.fromRGB(78,78,79)
Holder_5.BottomImage = "rbxasset://textures/ui/Scroll/scroll-middle.png"
Holder_5.CanvasSize = UDim2.new(0, 0, 0, 0)
Holder_5.MidImage = "rbxasset://textures/ui/Scroll/scroll-middle.png"
Holder_5.ScrollBarThickness = 0
Holder_5.TopImage = "rbxasset://textures/ui/Scroll/scroll-middle.png"
Holder_5.VerticalScrollBarInset = 'Always'
Holder_5.ZIndex = 10

Example_5.Name = "Example"
Example_5.Parent = PluginsFrame
Example_5.BackgroundColor3 = Color3.fromRGB(46, 46, 47)
Example_5.BorderSizePixel = 0
Example_5.Size = UDim2.new(0, 10, 0, 20)
Example_5.Visible = false
Example_5.ZIndex = 10
table.insert(shade2,Example_5)

Text_6.Name = "Text"
Text_6.Parent = Example_5
Text_6.BackgroundColor3 = Color3.fromRGB(46, 46, 47)
Text_6.BorderSizePixel = 0
Text_6.Position = UDim2.new(0, 10, 0, 0)
Text_6.Size = UDim2.new(0, 240, 0, 20)
Text_6.Font = Enum.Font.SourceSans
Text_6.TextSize = 14
Text_6.Text = "F4 > Toggle Fly"
Text_6.TextColor3 = Color3.new(1, 1, 1)
Text_6.TextXAlignment = Enum.TextXAlignment.Left
Text_6.ZIndex = 10
table.insert(shade2,Text_6)
table.insert(text1,Text_6)

Delete_7.Name = "Delete"
Delete_7.Parent = Text_6
Delete_7.BackgroundColor3 = Color3.fromRGB(78, 78, 79)
Delete_7.BorderSizePixel = 0
Delete_7.Position = UDim2.new(0, 200, 0, 0)
Delete_7.Size = UDim2.new(0, 40, 0, 20)
Delete_7.Font = Enum.Font.SourceSans
Delete_7.TextSize = 14
Delete_7.Text = "Delete"
Delete_7.TextColor3 = Color3.new(0, 0, 0)
Delete_7.ZIndex = 10
table.insert(shade3,Delete_7)
table.insert(text2,Delete_7)

PluginEditor.Name = randomString()
PluginEditor.Parent = ScaledHolder
PluginEditor.BorderSizePixel = 0
PluginEditor.Active = true
PluginEditor.BackgroundTransparency = 1
PluginEditor.Position = UDim2.new(0.5, -180, 0, -500)
PluginEditor.Size = UDim2.new(0, 360, 0, 20)
PluginEditor.ZIndex = 10

background_3.Name = "background"
background_3.Parent = PluginEditor
background_3.Active = true
background_3.BackgroundColor3 = Color3.fromRGB(36, 36, 37)
background_3.BorderSizePixel = 0
background_3.Position = UDim2.new(0, 0, 0, 20)
background_3.Size = UDim2.new(0, 360, 0, 160)
background_3.ZIndex = 10
table.insert(shade1,background_3)

Dark_2.Name = "Dark"
Dark_2.Parent = background_3
Dark_2.Active = true
Dark_2.BackgroundColor3 = Color3.fromRGB(46, 46, 47)
Dark_2.BorderSizePixel = 0
Dark_2.Position = UDim2.new(0, 222, 0, 0)
Dark_2.Size = UDim2.new(0, 2, 0, 160)
Dark_2.ZIndex = 10
table.insert(shade2,Dark_2)

Img.Name = "Img"
Img.Parent = background_3
Img.BackgroundTransparency = 1
Img.Position = UDim2.new(0, 242, 0, 3)
Img.Size = UDim2.new(0, 100, 0, 95)
Img.Image = getcustomasset("infiniteyield/assets/imgstudiopluginlogo.png")
Img.ZIndex = 10

AddPlugin.Name = "AddPlugin"
AddPlugin.Parent = background_3
AddPlugin.BackgroundColor3 = Color3.fromRGB(46, 46, 47)
AddPlugin.BorderSizePixel = 0
AddPlugin.Position = UDim2.new(0, 235, 0, 100)
AddPlugin.Size = UDim2.new(0, 115, 0, 50)
AddPlugin.Font = Enum.Font.SourceSans
AddPlugin.TextSize = 14
AddPlugin.Text = "Add Plugin"
AddPlugin.TextColor3 = Color3.new(1, 1, 1)
AddPlugin.ZIndex = 10
table.insert(shade2,AddPlugin)
table.insert(text1,AddPlugin)

FileName.Name = "FileName"
FileName.Parent = background_3
FileName.BackgroundColor3 = Color3.fromRGB(46, 46, 47)
FileName.BorderSizePixel = 0
FileName.Position = UDim2.new(0.028, 0, 0.625, 0)
FileName.Size = UDim2.new(0, 200, 0, 50)
FileName.Font = Enum.Font.SourceSans
FileName.TextSize = 14
FileName.Text = "Plugin File Name"
FileName.TextColor3 = Color3.new(1, 1, 1)
FileName.ZIndex = 10
table.insert(shade2,FileName)
table.insert(text1,FileName)

About.Name = "About"
About.Parent = background_3
About.BackgroundTransparency = 1
About.BorderSizePixel = 0
About.Position = UDim2.new(0, 17, 0, 10)
About.Size = UDim2.new(0, 187, 0, 49)
About.Font = Enum.Font.SourceSans
About.TextSize = 14
About.Text = "Plugins are .iy files and should be located in the 'workspace' folder of your exploit."
About.TextColor3 = Color3.fromRGB(255, 255, 255)
About.TextWrapped = true
About.TextYAlignment = Enum.TextYAlignment.Top
About.ZIndex = 10
table.insert(text1,About)

Directions_2.Name = "Directions"
Directions_2.Parent = background_3
Directions_2.BackgroundTransparency = 1
Directions_2.BorderSizePixel = 0
Directions_2.Position = UDim2.new(0, 17, 0, 60)
Directions_2.Size = UDim2.new(0, 187, 0, 49)
Directions_2.Font = Enum.Font.SourceSans
Directions_2.TextSize = 14
Directions_2.Text = "Type the name of the plugin file you want to add below."
Directions_2.TextColor3 = Color3.fromRGB(255, 255, 255)
Directions_2.TextWrapped = true
Directions_2.TextYAlignment = Enum.TextYAlignment.Top
Directions_2.ZIndex = 10
table.insert(text1,Directions_2)

shadow_3.Name = "shadow"
shadow_3.Parent = PluginEditor
shadow_3.BackgroundColor3 = Color3.fromRGB(46, 46, 47)
shadow_3.BorderSizePixel = 0
shadow_3.Size = UDim2.new(0, 360, 0, 20)
shadow_3.ZIndex = 10
table.insert(shade2,shadow_3)

PopupText_3.Name = "PopupText"
PopupText_3.Parent = shadow_3
PopupText_3.BackgroundTransparency = 1
PopupText_3.Size = UDim2.new(1, 0, 0.95, 0)
PopupText_3.ZIndex = 10
PopupText_3.Font = Enum.Font.SourceSans
PopupText_3.TextSize = 14
PopupText_3.Text = "Add Plugins"
PopupText_3.TextColor3 = Color3.new(1, 1, 1)
PopupText_3.TextWrapped = true
table.insert(text1,PopupText_3)

Exit_3.Name = "Exit"
Exit_3.Parent = shadow_3
Exit_3.BackgroundTransparency = 1
Exit_3.Position = UDim2.new(1, -20, 0, 0)
Exit_3.Size = UDim2.new(0, 20, 0, 20)
Exit_3.Text = ""
Exit_3.ZIndex = 10

ExitImage_3.Parent = Exit_3
ExitImage_3.BackgroundColor3 = Color3.new(1, 1, 1)
ExitImage_3.BackgroundTransparency = 1
ExitImage_3.Position = UDim2.new(0, 5, 0, 5)
ExitImage_3.Size = UDim2.new(0, 10, 0, 10)
ExitImage_3.Image = getcustomasset("infiniteyield/assets/close.png")
ExitImage_3.ZIndex = 10

AliasHint.Name = "AliasHint"
AliasHint.Parent = AliasesFrame
AliasHint.BackgroundTransparency = 1
AliasHint.BorderSizePixel = 0
AliasHint.Position = UDim2.new(0, 25, 0, 40)
AliasHint.Size = UDim2.new(0, 200, 0, 50)
AliasHint.Font = Enum.Font.SourceSansItalic
AliasHint.TextSize = 16
AliasHint.Text = "Add aliases by using the 'addalias' command"
AliasHint.TextColor3 = Color3.new(1, 1, 1)
AliasHint.TextStrokeColor3 = Color3.new(1, 1, 1)
AliasHint.TextWrapped = true
AliasHint.ZIndex = 10
table.insert(text1,AliasHint)

PluginsHint.Name = "PluginsHint"
PluginsHint.Parent = PluginsFrame
PluginsHint.BackgroundTransparency = 1
PluginsHint.BorderSizePixel = 0
PluginsHint.Position = UDim2.new(0, 25, 0, 40)
PluginsHint.Size = UDim2.new(0, 200, 0, 50)
PluginsHint.Font = Enum.Font.SourceSansItalic
PluginsHint.TextSize = 16
PluginsHint.Text = "Download plugins from the IY Discord (discord.gg/78ZuWSq)"
PluginsHint.TextColor3 = Color3.new(1, 1, 1)
PluginsHint.TextStrokeColor3 = Color3.new(1, 1, 1)
PluginsHint.TextWrapped = true
PluginsHint.ZIndex = 10
table.insert(text1,PluginsHint)

PositionsHint.Name = "PositionsHint"
PositionsHint.Parent = PositionsFrame
PositionsHint.BackgroundTransparency = 1
PositionsHint.BorderSizePixel = 0
PositionsHint.Position = UDim2.new(0, 25, 0, 40)
PositionsHint.Size = UDim2.new(0, 200, 0, 70)
PositionsHint.Font = Enum.Font.SourceSansItalic
PositionsHint.TextSize = 16
PositionsHint.Text = "Use the 'swp' or 'setwaypoint' command to add a position using your character (NOTE: Part teleports will not save)"
PositionsHint.TextColor3 = Color3.new(1, 1, 1)
PositionsHint.TextStrokeColor3 = Color3.new(1, 1, 1)
PositionsHint.TextWrapped = true
PositionsHint.ZIndex = 10
table.insert(text1,PositionsHint)

ToPartFrame.Name = randomString()
ToPartFrame.Parent = ScaledHolder
ToPartFrame.Active = true
ToPartFrame.BackgroundTransparency = 1
ToPartFrame.Position = UDim2.new(0.5, -180, 0, -500)
ToPartFrame.Size = UDim2.new(0, 360, 0, 20)
ToPartFrame.ZIndex = 10

background_4.Name = "background"
background_4.Parent = ToPartFrame
background_4.Active = true
background_4.BackgroundColor3 = Color3.fromRGB(36, 36, 37)
background_4.BorderSizePixel = 0
background_4.Position = UDim2.new(0, 0, 0, 20)
background_4.Size = UDim2.new(0, 360, 0, 117)
background_4.ZIndex = 10
table.insert(shade1,background_4)

ChoosePart.Name = "ChoosePart"
ChoosePart.Parent = background_4
ChoosePart.BackgroundColor3 = Color3.fromRGB(46, 46, 47)
ChoosePart.BorderSizePixel = 0
ChoosePart.Position = UDim2.new(0, 100, 0, 55)
ChoosePart.Size = UDim2.new(0, 75, 0, 30)
ChoosePart.Font = Enum.Font.SourceSans
ChoosePart.TextSize = 14
ChoosePart.Text = "Select Part"
ChoosePart.TextColor3 = Color3.new(1, 1, 1)
ChoosePart.ZIndex = 10
table.insert(shade2,ChoosePart)
table.insert(text1,ChoosePart)

CopyPath.Name = "CopyPath"
CopyPath.Parent = background_4
CopyPath.BackgroundColor3 = Color3.fromRGB(46, 46, 47)
CopyPath.BorderSizePixel = 0
CopyPath.Position = UDim2.new(0, 185, 0, 55)
CopyPath.Size = UDim2.new(0, 75, 0, 30)
CopyPath.Font = Enum.Font.SourceSans
CopyPath.TextSize = 14
CopyPath.Text = "Copy Path"
CopyPath.TextColor3 = Color3.new(1, 1, 1)
CopyPath.ZIndex = 10
table.insert(shade2,CopyPath)
table.insert(text1,CopyPath)

Directions_3.Name = "Directions"
Directions_3.Parent = background_4
Directions_3.BackgroundTransparency = 1
Directions_3.BorderSizePixel = 0
Directions_3.Position = UDim2.new(0, 51, 0, 17)
Directions_3.Size = UDim2.new(0, 257, 0, 32)
Directions_3.Font = Enum.Font.SourceSans
Directions_3.TextSize = 14
Directions_3.Text = 'Click on a part and then click the "Select Part" button below to set it as a teleport location'
Directions_3.TextColor3 = Color3.new(1, 1, 1)
Directions_3.TextWrapped = true
Directions_3.TextYAlignment = Enum.TextYAlignment.Top
Directions_3.ZIndex = 10
table.insert(text1,Directions_3)

Path.Name = "Path"
Path.Parent = background_4
Path.BackgroundTransparency = 1
Path.BorderSizePixel = 0
Path.Position = UDim2.new(0, 0, 0, 94)
Path.Size = UDim2.new(0, 360, 0, 16)
Path.Font = Enum.Font.SourceSansItalic
Path.TextSize = 14
Path.Text = ""
Path.TextColor3 = Color3.new(1, 1, 1)
Path.TextScaled = true
Path.TextWrapped = true
Path.TextYAlignment = Enum.TextYAlignment.Top
Path.ZIndex = 10
table.insert(text1,Path)

shadow_4.Name = "shadow"
shadow_4.Parent = ToPartFrame
shadow_4.BackgroundColor3 = Color3.fromRGB(46, 46, 47)
shadow_4.BorderSizePixel = 0
shadow_4.Size = UDim2.new(0, 360, 0, 20)
shadow_4.ZIndex = 10
table.insert(shade2,shadow_4)

PopupText_5.Name = "PopupText"
PopupText_5.Parent = shadow_4
PopupText_5.BackgroundTransparency = 1
PopupText_5.Size = UDim2.new(1, 0, 0.95, 0)
PopupText_5.ZIndex = 10
PopupText_5.Font = Enum.Font.SourceSans
PopupText_5.TextSize = 14
PopupText_5.Text = "Teleport to Part"
PopupText_5.TextColor3 = Color3.new(1, 1, 1)
PopupText_5.TextWrapped = true
table.insert(text1,PopupText_5)

Exit_4.Name = "Exit"
Exit_4.Parent = shadow_4
Exit_4.BackgroundTransparency = 1
Exit_4.Position = UDim2.new(1, -20, 0, 0)
Exit_4.Size = UDim2.new(0, 20, 0, 20)
Exit_4.Text = ""
Exit_4.ZIndex = 10

ExitImage_5.Parent = Exit_4
ExitImage_5.BackgroundColor3 = Color3.new(1, 1, 1)
ExitImage_5.BackgroundTransparency = 1
ExitImage_5.Position = UDim2.new(0, 5, 0, 5)
ExitImage_5.Size = UDim2.new(0, 10, 0, 10)
ExitImage_5.Image = getcustomasset("infiniteyield/assets/close.png")
ExitImage_5.ZIndex = 10

logs.Name = randomString()
logs.Parent = ScaledHolder
logs.Active = true
logs.BackgroundTransparency = 1
logs.Position = UDim2.new(0, 0, 1, 10)
logs.Size = UDim2.new(0, 338, 0, 20)
logs.ZIndex = 10

shadow.Name = "shadow"
shadow.Parent = logs
shadow.BackgroundColor3 = Color3.new(0.180392, 0.180392, 0.184314)
shadow.BorderSizePixel = 0
shadow.Position = UDim2.new(0, 0, 0.00999999978, 0)
shadow.Size = UDim2.new(0, 338, 0, 20)
shadow.ZIndex = 10
table.insert(shade2,shadow)

Hide.Name = "Hide"
Hide.Parent = shadow
Hide.BackgroundTransparency = 1
Hide.Position = UDim2.new(1, -40, 0, 0)
Hide.Size = UDim2.new(0, 20, 0, 20)
Hide.ZIndex = 10
Hide.Text = ""

ImageLabel.Parent = Hide
ImageLabel.BackgroundColor3 = Color3.new(1, 1, 1)
ImageLabel.BackgroundTransparency = 1
ImageLabel.Position = UDim2.new(0, 3, 0, 3)
ImageLabel.Size = UDim2.new(0, 14, 0, 14)
ImageLabel.Image = getcustomasset("infiniteyield/assets/minimize.png")
ImageLabel.ZIndex = 10

PopupText.Name = "PopupText"
PopupText.Parent = shadow
PopupText.BackgroundTransparency = 1
PopupText.Size = UDim2.new(1, 0, 0.949999988, 0)
PopupText.ZIndex = 10
PopupText.Font = Enum.Font.SourceSans
PopupText.FontSize = Enum.FontSize.Size14
PopupText.Text = "Logs"
PopupText.TextColor3 = Color3.new(1, 1, 1)
PopupText.TextWrapped = true
table.insert(text1,PopupText)

Exit.Name = "Exit"
Exit.Parent = shadow
Exit.BackgroundTransparency = 1
Exit.Position = UDim2.new(1, -20, 0, 0)
Exit.Size = UDim2.new(0, 20, 0, 20)
Exit.ZIndex = 10
Exit.Text = ""

ImageLabel_2.Parent = Exit
ImageLabel_2.BackgroundColor3 = Color3.new(1, 1, 1)
ImageLabel_2.BackgroundTransparency = 1
ImageLabel_2.Position = UDim2.new(0, 5, 0, 5)
ImageLabel_2.Size = UDim2.new(0, 10, 0, 10)
ImageLabel_2.Image = getcustomasset("infiniteyield/assets/close.png")
ImageLabel_2.ZIndex = 10

background.Name = "background"
background.Parent = logs
background.Active = true
background.BackgroundColor3 = Color3.new(0.141176, 0.141176, 0.145098)
background.BorderSizePixel = 0
background.ClipsDescendants = true
background.Position = UDim2.new(0, 0, 1, 0)
background.Size = UDim2.new(0, 338, 0, 245)
background.ZIndex = 10

chat.Name = "chat"
chat.Parent = background
chat.Active = true
chat.BackgroundColor3 = Color3.new(0.141176, 0.141176, 0.145098)
chat.BorderSizePixel = 0
chat.ClipsDescendants = true
chat.Size = UDim2.new(0, 338, 0, 245)
chat.ZIndex = 10
table.insert(shade1,chat)

Clear.Name = "Clear"
Clear.Parent = chat
Clear.BackgroundColor3 = Color3.new(0.180392, 0.180392, 0.184314)
Clear.BorderSizePixel = 0
Clear.Position = UDim2.new(0, 5, 0, 220)
Clear.Size = UDim2.new(0, 50, 0, 20)
Clear.ZIndex = 10
Clear.Font = Enum.Font.SourceSans
Clear.FontSize = Enum.FontSize.Size14
Clear.Text = "Clear"
Clear.TextColor3 = Color3.new(1, 1, 1)
table.insert(shade2,Clear)
table.insert(text1,Clear)

SaveChatlogs.Name = "SaveChatlogs"
SaveChatlogs.Parent = chat
SaveChatlogs.BackgroundColor3 = Color3.new(0.180392, 0.180392, 0.184314)
SaveChatlogs.BorderSizePixel = 0
SaveChatlogs.Position = UDim2.new(0, 258, 0, 220)
SaveChatlogs.Size = UDim2.new(0, 75, 0, 20)
SaveChatlogs.ZIndex = 10
SaveChatlogs.Font = Enum.Font.SourceSans
SaveChatlogs.FontSize = Enum.FontSize.Size14
SaveChatlogs.Text = "Save To .txt"
SaveChatlogs.TextColor3 = Color3.new(1, 1, 1)
table.insert(shade2,SaveChatlogs)
table.insert(text1,SaveChatlogs)

Toggle.Name = "Toggle"
Toggle.Parent = chat
Toggle.BackgroundColor3 = Color3.new(0.180392, 0.180392, 0.184314)
Toggle.BorderSizePixel = 0
Toggle.Position = UDim2.new(0, 60, 0, 220)
Toggle.Size = UDim2.new(0, 66, 0, 20)
Toggle.ZIndex = 10
Toggle.Font = Enum.Font.SourceSans
Toggle.FontSize = Enum.FontSize.Size14
Toggle.Text = "Disabled"
Toggle.TextColor3 = Color3.new(1, 1, 1)
table.insert(shade2,Toggle)
table.insert(text1,Toggle)

scroll_2.Name = "scroll"
scroll_2.Parent = chat
scroll_2.BackgroundColor3 = Color3.new(0.180392, 0.180392, 0.184314)
scroll_2.BorderSizePixel = 0
scroll_2.Position = UDim2.new(0, 5, 0, 25)
scroll_2.Size = UDim2.new(0, 328, 0, 190)
scroll_2.ZIndex = 10
scroll_2.BottomImage = "rbxasset://textures/ui/Scroll/scroll-middle.png"
scroll_2.CanvasSize = UDim2.new(0, 0, 0, 10)
scroll_2.ScrollBarThickness = 8
scroll_2.TopImage = "rbxasset://textures/ui/Scroll/scroll-middle.png"
table.insert(scroll,scroll_2)
table.insert(shade2,scroll_2)

join.Name = "join"
join.Parent = background
join.Active = true
join.BackgroundColor3 = Color3.new(0.141176, 0.141176, 0.145098)
join.BorderSizePixel = 0
join.ClipsDescendants = true
join.Size = UDim2.new(0, 338, 0, 245)
join.Visible = false
join.ZIndex = 10
table.insert(shade1,join)

Toggle_2.Name = "Toggle"
Toggle_2.Parent = join
Toggle_2.BackgroundColor3 = Color3.new(0.180392, 0.180392, 0.184314)
Toggle_2.BorderSizePixel = 0
Toggle_2.Position = UDim2.new(0, 60, 0, 220)
Toggle_2.Size = UDim2.new(0, 66, 0, 20)
Toggle_2.ZIndex = 10
Toggle_2.Font = Enum.Font.SourceSans
Toggle_2.FontSize = Enum.FontSize.Size14
Toggle_2.Text = "Disabled"
Toggle_2.TextColor3 = Color3.new(1, 1, 1)
table.insert(shade2,Toggle_2)
table.insert(text1,Toggle_2)

Clear_2.Name = "Clear"
Clear_2.Parent = join
Clear_2.BackgroundColor3 = Color3.new(0.180392, 0.180392, 0.184314)
Clear_2.BorderSizePixel = 0
Clear_2.Position = UDim2.new(0, 5, 0, 220)
Clear_2.Size = UDim2.new(0, 50, 0, 20)
Clear_2.ZIndex = 10
Clear_2.Font = Enum.Font.SourceSans
Clear_2.FontSize = Enum.FontSize.Size14
Clear_2.Text = "Clear"
Clear_2.TextColor3 = Color3.new(1, 1, 1)
table.insert(shade2,Clear_2)
table.insert(text1,Clear_2)

scroll_3.Name = "scroll"
scroll_3.Parent = join
scroll_3.BackgroundColor3 = Color3.new(0.180392, 0.180392, 0.184314)
scroll_3.BorderSizePixel = 0
scroll_3.Position = UDim2.new(0, 5, 0, 25)
scroll_3.Size = UDim2.new(0, 328, 0, 190)
scroll_3.ZIndex = 10
scroll_3.BottomImage = "rbxasset://textures/ui/Scroll/scroll-middle.png"
scroll_3.CanvasSize = UDim2.new(0, 0, 0, 10)
scroll_3.ScrollBarThickness = 8
scroll_3.TopImage = "rbxasset://textures/ui/Scroll/scroll-middle.png"
table.insert(scroll,scroll_3)
table.insert(shade2,scroll_3)

selectChat.Name = "selectChat"
selectChat.Parent = background
selectChat.BackgroundColor3 = Color3.new(0.180392, 0.180392, 0.184314)
selectChat.BorderSizePixel = 0
selectChat.Position = UDim2.new(0, 5, 0, 5)
selectChat.Size = UDim2.new(0, 164, 0, 20)
selectChat.ZIndex = 10
selectChat.Font = Enum.Font.SourceSans
selectChat.FontSize = Enum.FontSize.Size14
selectChat.Text = "Chat Logs"
selectChat.TextColor3 = Color3.new(1, 1, 1)
table.insert(shade2,selectChat)
table.insert(text1,selectChat)

selectJoin.Name = "selectJoin"
selectJoin.Parent = background
selectJoin.BackgroundColor3 = Color3.new(0.305882, 0.305882, 0.309804)
selectJoin.BorderSizePixel = 0
selectJoin.Position = UDim2.new(0, 169, 0, 5)
selectJoin.Size = UDim2.new(0, 164, 0, 20)
selectJoin.ZIndex = 10
selectJoin.Font = Enum.Font.SourceSans
selectJoin.FontSize = Enum.FontSize.Size14
selectJoin.Text = "Join Logs"
selectJoin.TextColor3 = Color3.new(1, 1, 1)
table.insert(shade3,selectJoin)
table.insert(text1,selectJoin)

function create(data)
	local insts = {}
	for i,v in pairs(data) do insts[v[1]] = Instance.new(v[2]) end

	for _,v in pairs(data) do
		for prop,val in pairs(v[3]) do
			if type(val) == "table" then
				insts[v[1]][prop] = insts[val[1]]
			else
				insts[v[1]][prop] = val
			end
		end
	end

	return insts[1]
end

ViewportTextBox = (function()

	local funcs = {}
	funcs.Update = function(self)
		local cursorPos = self.TextBox.CursorPosition
		local text = self.TextBox.Text
		if text == "" then self.TextBox.Position = UDim2.new(0,2,0,0) return end
		if cursorPos == -1 then return end

		local cursorText = text:sub(1,cursorPos-1)
		local pos = nil
		local leftEnd = -self.TextBox.Position.X.Offset
		local rightEnd = leftEnd + self.View.AbsoluteSize.X

		local totalTextSize = TextService:GetTextSize(text,self.TextBox.TextSize,self.TextBox.Font,Vector2.new(999999999,100)).X
		local cursorTextSize = TextService:GetTextSize(cursorText,self.TextBox.TextSize,self.TextBox.Font,Vector2.new(999999999,100)).X

		if cursorTextSize > rightEnd then
			pos = math.max(-2,cursorTextSize - self.View.AbsoluteSize.X + 2)
		elseif cursorTextSize < leftEnd then
			pos = math.max(-2,cursorTextSize-2)
		elseif totalTextSize < rightEnd then
			pos = math.max(-2,totalTextSize - self.View.AbsoluteSize.X + 2)
		end

		if pos then
			self.TextBox.Position = UDim2.new(0,-pos,0,0)
			self.TextBox.Size = UDim2.new(1,pos,1,0)
		end
	end

	local mt = {}
	mt.__index = funcs

	local function convert(textbox)
		local obj = setmetatable({OffsetX = 0, TextBox = textbox},mt)

		local view = Instance.new("Frame")
		view.BackgroundTransparency = textbox.BackgroundTransparency
		view.BackgroundColor3 = textbox.BackgroundColor3
		view.BorderSizePixel = textbox.BorderSizePixel
		view.BorderColor3 = textbox.BorderColor3
		view.Position = textbox.Position
		view.Size = textbox.Size
		view.ClipsDescendants = true
		view.Name = textbox.Name
		view.ZIndex = 10
		textbox.BackgroundTransparency = 1
		textbox.Position = UDim2.new(0,4,0,0)
		textbox.Size = UDim2.new(1,-8,1,0)
		textbox.TextXAlignment = Enum.TextXAlignment.Left
		textbox.Name = "Input"
		table.insert(text1,textbox)
		table.insert(shade2,view)

		obj.View = view

		textbox.Changed:Connect(function(prop)
			if prop == "Text" or prop == "CursorPosition" or prop == "AbsoluteSize" then
				obj:Update()
			end
		end)

		obj:Update()

		view.Parent = textbox.Parent
		textbox.Parent = view

		return obj
	end

	return {convert = convert}
end)()

ViewportTextBox.convert(Cmdbar).View.ZIndex = 10
ViewportTextBox.convert(Cmdbar_2).View.ZIndex = 10
ViewportTextBox.convert(Cmdbar_3).View.ZIndex = 10

function writefileExploit()
	if writefile then
		return true
	end
end

function readfileExploit()
	if readfile then
		return true
	end
end

function isNumber(str)
	if tonumber(str) ~= nil or str == "inf" then
		return true
	end
end

function vtype(o, t)
	if o == nil then return false end
	if type(o) == "userdata" then return typeof(o) == t end
	return type(o) == t
end

function getRoot(char)
	if char and char:FindFirstChildOfClass("Humanoid") then
		return char:FindFirstChildOfClass("Humanoid").RootPart
	else
		return nil
	end
end

function tools(plr)
	if plr:FindFirstChildOfClass("Backpack"):FindFirstChildOfClass("Tool") or plr.Character:FindFirstChildOfClass("Tool") then
		return true
	end
end

function r15(plr)
	if plr.Character:FindFirstChildOfClass("Humanoid").RigType == Enum.HumanoidRigType.R15 then
		return true
	end
end

function breakVelocity()
    local V3 = Vector3.new(0, 0, 0)
    for _, v in ipairs(Players.LocalPlayer.Character:GetDescendants()) do
        if v:IsA("BasePart") then
            v.Velocity, v.RotVelocity = V3, V3
        end
    end
end

function toClipboard(txt)
	if everyClipboard then
		everyClipboard(tostring(txt)) -- some executor errored without tostring btw so dont call me out for this
		notify("Clipboard", "Copied to clipboard")
	else
		notify("Clipboard", "Your exploit doesn't have the ability to use the clipboard")
	end
end

function chatMessage(str)
	str = tostring(str)
	if not isLegacyChat then
		TextChatService.TextChannels.RBXGeneral:SendAsync(str)
	else
		ReplicatedStorage.DefaultChatSystemChatEvents.SayMessageRequest:FireServer(str, "All")
	end
end

function tryLoading(ls)
	local success, err = pcall(function()
    	loadstring(game:HttpGet(ls))()
	end)

	if not success then 
   		notify("Load Failed", "Error: " .. tostring(err)) 
	end
end

-- unused
function tryLoadingAsync(ls)
	local success, err = pcall(function()
    	loadstring(game:HttpGetAsync(ls))()
	end)

	if not success then 
   		notify("Load Failed", "Error: " .. tostring(err)) 
	end
end

function getHierarchy(obj)
	local fullname
	local period

	if string.find(obj.Name,' ') then
		fullname = '["'..obj.Name..'"]'
		period = false
	else
		fullname = obj.Name
		period = true
	end

	local getS = obj
	local parent = obj
	local service = ''

	if getS.Parent ~= game then
		repeat
			getS = getS.Parent
			service = getS.ClassName
		until getS.Parent == game
	end

	if parent.Parent ~= getS then
		repeat
			parent = parent.Parent
			if string.find(tostring(parent),' ') then
				if period then
					fullname = '["'..parent.Name..'"].'..fullname
				else
					fullname = '["'..parent.Name..'"]'..fullname
				end
				period = false
			else
				if period then
					fullname = parent.Name..'.'..fullname
				else
					fullname = parent.Name..''..fullname
				end
				period = true
			end
		until parent.Parent == getS
	elseif string.find(tostring(parent),' ') then
		fullname = '["'..parent.Name..'"]'
		period = false
	end

	if period then
		return 'game:GetService("'..service..'").'..fullname
	else
		return 'game:GetService("'..service..'")'..fullname
	end
end

AllWaypoints = {}

local cooldown = false
function writefileCooldown(name,data)
	task.spawn(function()
		if not cooldown then
			cooldown = true
			writefile(name, data, true)
		else
			repeat wait() until cooldown == false
			writefileCooldown(name,data)
		end
		wait(3)
		cooldown = false
	end)
end

function dragGUI(gui)
	task.spawn(function()
		local dragging
		local dragInput
		local dragStart = Vector3.new(0,0,0)
		local startPos
		local function update(input)
			local delta = input.Position - dragStart
			local Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
			TweenService:Create(gui, TweenInfo.new(.20), {Position = Position}):Play()
		end
		gui.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				dragStart = input.Position
				startPos = gui.Position

				input.Changed:Connect(function()
					if input.UserInputState == Enum.UserInputState.End then
						dragging = false
					end
				end)
			end
		end)
		gui.InputChanged:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
				dragInput = input
			end
		end)
		UserInputService.InputChanged:Connect(function(input)
			if input == dragInput and dragging then
				update(input)
			end
		end)
	end)
end

dragGUI(logs)
dragGUI(KeybindEditor)
dragGUI(PluginEditor)
dragGUI(ToPartFrame)

eventEditor = (function()
	local events = {}

	local function registerEvent(name,sets)
		events[name] = {
			commands = {},
			sets = sets or {}
		}
	end

	local onEdited = nil

	local function fireEvent(name,...)
		local args = {...}
		local event = events[name]
		if event then
			for i,cmd in pairs(event.commands) do
				local metCondition = true
				for idx,set in pairs(event.sets) do
					local argVal = args[idx]
					local cmdSet = cmd[2][idx]
					local condType = set.Type
					if condType == "Player" then
						if cmdSet == 0 then
							metCondition = metCondition and (tostring(Players.LocalPlayer) == argVal)
						elseif cmdSet ~= 1 then
							metCondition = metCondition and table.find(getPlayer(cmdSet,Players.LocalPlayer),argVal)
						end
					elseif condType == "String" then
						if cmdSet ~= 0 then
							metCondition = metCondition and string.find(argVal:lower(),cmdSet:lower())
						end
					elseif condType == "Number" then
						if cmdSet ~= 0 then
							metCondition = metCondition and tonumber(argVal)<=tonumber(cmdSet)
						end
					end
					if not metCondition then break end
				end

				if metCondition then
					pcall(task.spawn(function()
						local cmdStr = cmd[1]
						for count,arg in pairs(args) do
							cmdStr = cmdStr:gsub("%$"..count,arg)
						end
						if cmdStr:lower():match("plugin") then return end
						wait(cmd[3] or 0)
						execCmd(cmdStr)
					end))
				end
			end
		end
	end

	local main = create({
		{1,"Frame",{BackgroundColor3=Color3.new(0.14117647707462,0.14117647707462,0.14509804546833),BackgroundTransparency=1,BorderSizePixel=0,Name="EventEditor",Position=UDim2.new(0.5,-175,0,-500),Size=UDim2.new(0,350,0,20),ZIndex=10,}},
		{2,"Frame",{BackgroundColor3=currentShade2,BorderSizePixel=0,Name="TopBar",Parent={1},Size=UDim2.new(1,0,0,20),ZIndex=10,}},
		{3,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="Title",Parent={2},Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.95,0),Text="Event Editor",TextColor3=Color3.new(1,1,1),TextSize=14,TextXAlignment=Enum.TextXAlignment.Center,ZIndex=10,}},
		{4,"TextButton",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="Close",Parent={2},Position=UDim2.new(1,-20,0,0),Size=UDim2.new(0,20,0,20),Text="",TextColor3=Color3.new(1,1,1),TextSize=14,ZIndex=10,}},
		{5,"ImageLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Image=getcustomasset("infiniteyield/assets/close.png"),Parent={4},Position=UDim2.new(0,5,0,5),Size=UDim2.new(0,10,0,10),ZIndex=10,}},
		{6,"Frame",{BackgroundColor3=currentShade1,BorderSizePixel=0,Name="Content",Parent={1},Position=UDim2.new(0,0,0,20),Size=UDim2.new(1,0,0,202),ZIndex=10,}},
		{7,"ScrollingFrame",{BackgroundColor3=Color3.new(0.14117647707462,0.14117647707462,0.14509804546833),BackgroundTransparency=1,BorderColor3=Color3.new(0.15686275064945,0.15686275064945,0.15686275064945),BorderSizePixel=0,BottomImage="rbxasset://textures/ui/Scroll/scroll-middle.png",CanvasSize=UDim2.new(0,0,0,100),Name="List",Parent={6},Position=UDim2.new(0,5,0,5),ScrollBarImageColor3=Color3.new(0.30588236451149,0.30588236451149,0.3098039329052),ScrollBarThickness=8,Size=UDim2.new(1,-10,1,-10),TopImage="rbxasset://textures/ui/Scroll/scroll-middle.png",ZIndex=10,}},
		{8,"Frame",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Name="Holder",Parent={7},Size=UDim2.new(1,0,1,0),ZIndex=10,}},
		{9,"UIListLayout",{Parent={8},SortOrder=2,}},
		{10,"Frame",{BackgroundColor3=Color3.new(0.14117647707462,0.14117647707462,0.14509804546833),BackgroundTransparency=1,BorderColor3=Color3.new(0.3137255012989,0.3137255012989,0.3137255012989),BorderSizePixel=0,ClipsDescendants=true,Name="Settings",Parent={6},Position=UDim2.new(1,0,0,0),Size=UDim2.new(0,150,1,0),ZIndex=10,}},
		{11,"Frame",{BackgroundColor3=Color3.new(0.14117647707462,0.14117647707462,0.14509804546833),Name="Slider",Parent={10},Position=UDim2.new(0,-150,0,0),Size=UDim2.new(1,0,1,0),ZIndex=10,}},
		{12,"Frame",{BackgroundColor3=Color3.new(0.23529413342476,0.23529413342476,0.23529413342476),BorderColor3=Color3.new(0.3137255012989,0.3137255012989,0.3137255012989),BorderSizePixel=0,Name="Line",Parent={11},Size=UDim2.new(0,1,1,0),ZIndex=10,}},
		{13,"ScrollingFrame",{BackgroundColor3=Color3.new(0.14117647707462,0.14117647707462,0.14509804546833),BackgroundTransparency=1,BorderColor3=Color3.new(0.15686275064945,0.15686275064945,0.15686275064945),BorderSizePixel=0,BottomImage="rbxasset://textures/ui/Scroll/scroll-middle.png",CanvasSize=UDim2.new(0,0,0,100),Name="List",Parent={11},Position=UDim2.new(0,0,0,25),ScrollBarImageColor3=Color3.new(0.30588236451149,0.30588236451149,0.3098039329052),ScrollBarThickness=8,Size=UDim2.new(1,0,1,-25),TopImage="rbxasset://textures/ui/Scroll/scroll-middle.png",ZIndex=10,}},
		{14,"Frame",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Name="Holder",Parent={13},Size=UDim2.new(1,0,1,0),ZIndex=10,}},
		{15,"UIListLayout",{Parent={14},SortOrder=2,}},
		{16,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="Title",Parent={11},Size=UDim2.new(1,0,0,20),Text="Event Settings",TextColor3=Color3.new(1,1,1),TextSize=14,ZIndex=10,}},
		{17,"TextButton",{BackgroundColor3=Color3.new(0.14117647707462,0.14117647707462,0.14509804546833),BorderColor3=Color3.new(0.15686275064945,0.15686275064945,0.15686275064945),Font=3,Name="Close",BorderSizePixel=0,Parent={11},Position=UDim2.new(1,-20,0,0),Size=UDim2.new(0,20,0,20),Text="<",TextColor3=Color3.new(1,1,1),TextSize=18,ZIndex=10,}},
		{18,"Folder",{Name="Templates",Parent={10},}},
		{19,"Frame",{BackgroundColor3=Color3.new(0.19607844948769,0.19607844948769,0.19607844948769),BackgroundTransparency=1,BorderColor3=Color3.new(0.15686275064945,0.15686275064945,0.15686275064945),Name="Players",Parent={18},Position=UDim2.new(0,0,0,25),Size=UDim2.new(1,0,0,86),Visible=false,ZIndex=10,}},
		{20,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="Title",Parent={19},Size=UDim2.new(1,0,0,20),Text="Choose Players",TextColor3=Color3.new(1,1,1),TextSize=14,ZIndex=10,}},
		{21,"TextLabel",{BackgroundColor3=Color3.new(0.1803921610117,0.1803921610117,0.1843137294054),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="Any",Parent={19},Position=UDim2.new(0,5,0,42),Size=UDim2.new(1,-10,0,20),Text="Any Player",TextColor3=Color3.new(1,1,1),TextSize=14,TextXAlignment=0,ZIndex=10,}},
		{22,"Frame",{BackgroundColor3=Color3.new(0.30588236451149,0.30588236451149,0.3098039329052),BorderSizePixel=0,Name="Button",Parent={21},Position=UDim2.new(1,-20,0,0),Size=UDim2.new(0,20,0,20),ZIndex=10,}},
		{23,"TextButton",{BackgroundColor3=Color3.new(0.58823531866074,0.58823531866074,0.59215688705444),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="On",Parent={22},Position=UDim2.new(0,2,0,2),Size=UDim2.new(0,16,0,16),Text="",TextColor3=Color3.new(0,0,0),TextSize=14,ZIndex=10,}},
		{24,"TextLabel",{BackgroundColor3=Color3.new(0.1803921610117,0.1803921610117,0.1843137294054),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="Me",Parent={19},Position=UDim2.new(0,5,0,20),Size=UDim2.new(1,-10,0,20),Text="Me Only",TextColor3=Color3.new(1,1,1),TextSize=14,TextXAlignment=0,ZIndex=10,}},
		{25,"Frame",{BackgroundColor3=Color3.new(0.30588236451149,0.30588236451149,0.3098039329052),BorderSizePixel=0,Name="Button",Parent={24},Position=UDim2.new(1,-20,0,0),Size=UDim2.new(0,20,0,20),ZIndex=10,}},
		{26,"TextButton",{BackgroundColor3=Color3.new(0.58823531866074,0.58823531866074,0.59215688705444),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="On",Parent={25},Position=UDim2.new(0,2,0,2),Size=UDim2.new(0,16,0,16),Text="",TextColor3=Color3.new(0,0,0),TextSize=14,ZIndex=10,}},
		{27,"TextBox",{BackgroundColor3=Color3.new(0.1803921610117,0.1803921610117,0.1843137294054),BorderColor3=Color3.new(0.15686275064945,0.15686275064945,0.15686275064945),BorderSizePixel=0,ClearTextOnFocus=false,Font=3,Name="Custom",Parent={19},PlaceholderColor3=Color3.new(0.47058826684952,0.47058826684952,0.47058826684952),PlaceholderText="Custom Player Set",Position=UDim2.new(0,5,0,64),Size=UDim2.new(1,-35,0,20),Text="",TextColor3=Color3.new(1,1,1),TextSize=14,TextXAlignment=0,ZIndex=10,}},
		{28,"Frame",{BackgroundColor3=Color3.new(0.30588236451149,0.30588236451149,0.3098039329052),BorderSizePixel=0,Name="CustomButton",Parent={19},Position=UDim2.new(1,-25,0,64),Size=UDim2.new(0,20,0,20),ZIndex=10,}},
		{29,"TextButton",{BackgroundColor3=Color3.new(0.58823531866074,0.58823531866074,0.59215688705444),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="On",Parent={28},Position=UDim2.new(0,2,0,2),Size=UDim2.new(0,16,0,16),Text="",TextColor3=Color3.new(0,0,0),TextSize=14,ZIndex=10,}},
		{30,"Frame",{BackgroundColor3=Color3.new(0.19607844948769,0.19607844948769,0.19607844948769),BackgroundTransparency=1,BorderColor3=Color3.new(0.15686275064945,0.15686275064945,0.15686275064945),Name="Strings",Parent={18},Position=UDim2.new(0,0,0,25),Size=UDim2.new(1,0,0,64),Visible=false,ZIndex=10,}},
		{31,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="Title",Parent={30},Size=UDim2.new(1,0,0,20),Text="Choose String",TextColor3=Color3.new(1,1,1),TextSize=14,ZIndex=10,}},
		{32,"TextLabel",{BackgroundColor3=Color3.new(0.1803921610117,0.1803921610117,0.1843137294054),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="Any",Parent={30},Position=UDim2.new(0,5,0,20),Size=UDim2.new(1,-10,0,20),Text="Any String",TextColor3=Color3.new(1,1,1),TextSize=14,TextXAlignment=0,ZIndex=10,}},
		{33,"Frame",{BackgroundColor3=Color3.new(0.30588236451149,0.30588236451149,0.3098039329052),BorderSizePixel=0,Name="Button",Parent={32},Position=UDim2.new(1,-20,0,0),Size=UDim2.new(0,20,0,20),ZIndex=10,}},
		{34,"TextButton",{BackgroundColor3=Color3.new(0.58823531866074,0.58823531866074,0.59215688705444),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="On",Parent={33},Position=UDim2.new(0,2,0,2),Size=UDim2.new(0,16,0,16),Text="",TextColor3=Color3.new(0,0,0),TextSize=14,ZIndex=10,}},
		{54,"Frame",{BackgroundColor3=Color3.new(0.19607844948769,0.19607844948769,0.19607844948769),BackgroundTransparency=1,BorderColor3=Color3.new(0.15686275064945,0.15686275064945,0.15686275064945),Name="Numbers",Parent={18},Position=UDim2.new(0,0,0,25),Size=UDim2.new(1,0,0,64),Visible=false,ZIndex=10,}},
		{55,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="Title",Parent={54},Size=UDim2.new(1,0,0,20),Text="Choose String",TextColor3=Color3.new(1,1,1),TextSize=14,ZIndex=10,}},
		{56,"TextLabel",{BackgroundColor3=Color3.new(0.1803921610117,0.1803921610117,0.1843137294054),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="Any",Parent={54},Position=UDim2.new(0,5,0,20),Size=UDim2.new(1,-10,0,20),Text="Any Number",TextColor3=Color3.new(1,1,1),TextSize=14,TextXAlignment=0,ZIndex=10,}},
		{57,"Frame",{BackgroundColor3=Color3.new(0.30588236451149,0.30588236451149,0.3098039329052),BorderSizePixel=0,Name="Button",Parent={56},Position=UDim2.new(1,-20,0,0),Size=UDim2.new(0,20,0,20),ZIndex=10,}},
		{58,"TextButton",{BackgroundColor3=Color3.new(0.58823531866074,0.58823531866074,0.59215688705444),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="On",Parent={57},Position=UDim2.new(0,2,0,2),Size=UDim2.new(0,16,0,16),Text="",TextColor3=Color3.new(0,0,0),TextSize=14,ZIndex=10,}},
		{59,"TextBox",{BackgroundColor3=Color3.new(0.1803921610117,0.1803921610117,0.1843137294054),BorderColor3=Color3.new(0.15686275064945,0.15686275064945,0.15686275064945),BorderSizePixel=0,ClearTextOnFocus=false,Font=3,Name="Custom",Parent={54},PlaceholderColor3=Color3.new(0.47058826684952,0.47058826684952,0.47058826684952),PlaceholderText="Number",Position=UDim2.new(0,5,0,42),Size=UDim2.new(1,-35,0,20),Text="",TextColor3=Color3.new(1,1,1),TextSize=14,TextXAlignment=0,ZIndex=10,}},
		{60,"Frame",{BackgroundColor3=Color3.new(0.30588236451149,0.30588236451149,0.3098039329052),BorderSizePixel=0,Name="CustomButton",Parent={54},Position=UDim2.new(1,-25,0,42),Size=UDim2.new(0,20,0,20),ZIndex=10,}},
		{61,"TextButton",{BackgroundColor3=Color3.new(0.58823531866074,0.58823531866074,0.59215688705444),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="On",Parent={60},Position=UDim2.new(0,2,0,2),Size=UDim2.new(0,16,0,16),Text="",TextColor3=Color3.new(0,0,0),TextSize=14,ZIndex=10,}},
		{35,"TextBox",{BackgroundColor3=Color3.new(0.1803921610117,0.1803921610117,0.1843137294054),BorderColor3=Color3.new(0.15686275064945,0.15686275064945,0.15686275064945),BorderSizePixel=0,ClearTextOnFocus=false,Font=3,Name="Custom",Parent={30},PlaceholderColor3=Color3.new(0.47058826684952,0.47058826684952,0.47058826684952),PlaceholderText="Match String",Position=UDim2.new(0,5,0,42),Size=UDim2.new(1,-35,0,20),Text="",TextColor3=Color3.new(1,1,1),TextSize=14,TextXAlignment=0,ZIndex=10,}},
		{36,"Frame",{BackgroundColor3=Color3.new(0.30588236451149,0.30588236451149,0.3098039329052),BorderSizePixel=0,Name="CustomButton",Parent={30},Position=UDim2.new(1,-25,0,42),Size=UDim2.new(0,20,0,20),ZIndex=10,}},
		{37,"TextButton",{BackgroundColor3=Color3.new(0.58823531866074,0.58823531866074,0.59215688705444),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="On",Parent={36},Position=UDim2.new(0,2,0,2),Size=UDim2.new(0,16,0,16),Text="",TextColor3=Color3.new(0,0,0),TextSize=14,ZIndex=10,}},
		{38,"Frame",{BackgroundColor3=Color3.new(0.19607844948769,0.19607844948769,0.19607844948769),BackgroundTransparency=1,BorderColor3=Color3.new(0.15686275064945,0.15686275064945,0.15686275064945),Name="DelayEditor",Parent={18},Position=UDim2.new(0,0,0,25),Size=UDim2.new(1,0,0,24),Visible=false,ZIndex=10,}},
		{39,"TextBox",{BackgroundColor3=Color3.new(0.1803921610117,0.1803921610117,0.1843137294054),BorderColor3=Color3.new(0.15686275064945,0.15686275064945,0.15686275064945),BorderSizePixel=0,Font=3,Name="Secs",Parent={38},PlaceholderColor3=Color3.new(0.47058826684952,0.47058826684952,0.47058826684952),Position=UDim2.new(0,60,0,2),Size=UDim2.new(1,-65,0,20),Text="",TextColor3=Color3.new(1,1,1),TextSize=14,TextXAlignment=0,ZIndex=10,}},
		{40,"TextLabel",{BackgroundColor3=Color3.new(0.1803921610117,0.1803921610117,0.1843137294054),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="Label",Parent={39},Position=UDim2.new(0,-55,0,0),Size=UDim2.new(1,0,1,0),Text="Delay (s):",TextColor3=Color3.new(1,1,1),TextSize=14,TextXAlignment=0,ZIndex=10,}},
		{41,"Frame",{BackgroundColor3=currentShade1,BorderSizePixel=0,ClipsDescendants=true,Name="EventTemplate",Parent={6},Size=UDim2.new(1,0,0,20),Visible=false,ZIndex=10,}},
		{42,"TextButton",{BackgroundColor3=currentText1,BackgroundTransparency=1,Font=3,Name="Expand",Parent={41},Size=UDim2.new(0,20,0,20),Text=">",TextColor3=Color3.new(1,1,1),TextSize=18,ZIndex=10,}},
		{43,"TextLabel",{BackgroundColor3=currentText1,BackgroundTransparency=1,Font=3,Name="EventName",Parent={41},Position=UDim2.new(0,25,0,0),Size=UDim2.new(1,-25,0,20),Text="OnSpawn",TextColor3=Color3.new(1,1,1),TextSize=14,TextXAlignment=0,ZIndex=10,}},
		{44,"Frame",{BackgroundColor3=Color3.new(0.19607844948769,0.19607844948769,0.19607844948769),BorderSizePixel=0,BackgroundTransparency=1,ClipsDescendants=true,Name="Cmds",Parent={41},Position=UDim2.new(0,0,0,20),Size=UDim2.new(1,0,1,-20),ZIndex=10,}},
		{45,"Frame",{BackgroundColor3=Color3.new(0.14117647707462,0.14117647707462,0.14509804546833),BorderColor3=Color3.new(0.1803921610117,0.1803921610117,0.1843137294054),Name="Add",Parent={44},Position=UDim2.new(0,0,1,-20),Size=UDim2.new(1,0,0,20),ZIndex=10,}},
		{46,"TextBox",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,ClearTextOnFocus=false,Font=3,Parent={45},PlaceholderColor3=Color3.new(0.7843137383461,0.7843137383461,0.7843137383461),PlaceholderText="Add new command",Position=UDim2.new(0,5,0,0),Size=UDim2.new(1,-10,1,0),Text="",TextColor3=Color3.new(1,1,1),TextSize=14,TextXAlignment=0,ZIndex=10,}},
		{47,"Frame",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Name="Holder",Parent={44},Size=UDim2.new(1,0,1,-20),ZIndex=10,}},
		{48,"UIListLayout",{Parent={47},SortOrder=2,}},
		{49,"Frame",{currentShade1,BorderSizePixel=0,ClipsDescendants=true,Name="CmdTemplate",Parent={6},Size=UDim2.new(1,0,0,20),Visible=false,ZIndex=10,}},
		{50,"TextBox",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,ClearTextOnFocus=false,Font=3,Parent={49},PlaceholderColor3=Color3.new(1,1,1),Position=UDim2.new(0,5,0,0),Size=UDim2.new(1,-45,0,20),Text="a\\b\\c\\d",TextColor3=currentText1,TextSize=14,TextXAlignment=0,ZIndex=10,}},
		{51,"TextButton",{BackgroundColor3=currentShade1,BorderSizePixel=0,Font=3,Name="Delete",Parent={49},Position=UDim2.new(1,-20,0,0),Size=UDim2.new(0,20,0,20),Text="X",TextColor3=Color3.new(1,1,1),TextSize=18,ZIndex=10,}},
		{52,"TextButton",{BackgroundColor3=currentShade1,BorderSizePixel=0,Font=3,Name="Settings",Parent={49},Position=UDim2.new(1,-40,0,0),Size=UDim2.new(0,20,0,20),Text="",TextColor3=Color3.new(1,1,1),TextSize=18,ZIndex=10,}},
		{53,"ImageLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Image=getcustomasset("infiniteyield/assets/settings.png"),Parent={52},Position=UDim2.new(0,2,0,2),Size=UDim2.new(0,16,0,16),ZIndex=10,}},
	})
	main.Name = randomString()
	local mainFrame = main:WaitForChild("Content")
	local eventList = mainFrame:WaitForChild("List")
	local eventListHolder = eventList:WaitForChild("Holder")
	local cmdTemplate = mainFrame:WaitForChild("CmdTemplate")
	local eventTemplate = mainFrame:WaitForChild("EventTemplate")
	local settingsFrame = mainFrame:WaitForChild("Settings"):WaitForChild("Slider")
	local settingsTemplates = mainFrame.Settings:WaitForChild("Templates")
	local settingsList = settingsFrame:WaitForChild("List"):WaitForChild("Holder")
	table.insert(shade2,main.TopBar) table.insert(shade1,mainFrame) table.insert(shade2,eventTemplate)
	table.insert(text1,eventTemplate.EventName) table.insert(shade1,eventTemplate.Cmds.Add) table.insert(shade1,cmdTemplate)
	table.insert(text1,cmdTemplate.TextBox) table.insert(shade2,cmdTemplate.Delete) table.insert(shade2,cmdTemplate.Settings)
	table.insert(scroll,mainFrame.List) table.insert(shade1,settingsFrame) table.insert(shade2,settingsFrame.Line)
	table.insert(shade2,settingsFrame.Close) table.insert(scroll,settingsFrame.List) table.insert(shade2,settingsTemplates.DelayEditor.Secs)
	table.insert(text1,settingsTemplates.DelayEditor.Secs) table.insert(text1,settingsTemplates.DelayEditor.Secs.Label) table.insert(text1,settingsTemplates.Players.Title)
	table.insert(shade3,settingsTemplates.Players.CustomButton) table.insert(shade2,settingsTemplates.Players.Custom) table.insert(text1,settingsTemplates.Players.Custom)
	table.insert(shade3,settingsTemplates.Players.Any.Button) table.insert(shade3,settingsTemplates.Players.Me.Button) table.insert(text1,settingsTemplates.Players.Any)
	table.insert(text1,settingsTemplates.Players.Me) table.insert(text1,settingsTemplates.Strings.Title) table.insert(text1,settingsTemplates.Strings.Any)
	table.insert(shade3,settingsTemplates.Strings.Any.Button) table.insert(shade3,settingsTemplates.Strings.CustomButton) table.insert(text1,settingsTemplates.Strings.Custom)
	table.insert(shade2,settingsTemplates.Strings.Custom)
	table.insert(text1,settingsTemplates.Players.Me) table.insert(text1,settingsTemplates.Numbers.Title) table.insert(text1,settingsTemplates.Numbers.Any)
	table.insert(shade3,settingsTemplates.Numbers.Any.Button) table.insert(shade3,settingsTemplates.Numbers.CustomButton) table.insert(text1,settingsTemplates.Numbers.Custom)
	table.insert(shade2,settingsTemplates.Numbers.Custom)

	local tweenInf = TweenInfo.new(0.25,Enum.EasingStyle.Quart,Enum.EasingDirection.Out)

	local currentlyEditingCmd = nil

	settingsFrame:WaitForChild("Close").MouseButton1Click:Connect(function()
		settingsFrame:TweenPosition(UDim2.new(0,-150,0,0),Enum.EasingDirection.Out,Enum.EasingStyle.Quart,0.25,true)
	end)

	local function resizeList()
		local size = 0

		for i,v in pairs(eventListHolder:GetChildren()) do
			if v.Name == "EventTemplate" then
				size = size + 20
				if v.Expand.Rotation == 90 then
					size = size + 20*(1+(#events[v.EventName:GetAttribute("RawName")].commands or 0))
				end
			end
		end

		TweenService:Create(eventList,tweenInf,{CanvasSize = UDim2.new(0,0,0,size)}):Play()

		if size > eventList.AbsoluteSize.Y then
			eventListHolder.Size = UDim2.new(1,-8,1,0)
		else
			eventListHolder.Size = UDim2.new(1,0,1,0)
		end
	end

	local function resizeSettingsList()
		local size = 0

		for i,v in pairs(settingsList:GetChildren()) do
			if v:IsA("Frame") then
				size = size + v.AbsoluteSize.Y
			end
		end

		settingsList.Parent.CanvasSize = UDim2.new(0,0,0,size)

		if size > settingsList.Parent.AbsoluteSize.Y then
			settingsList.Size = UDim2.new(1,-8,1,0)
		else
			settingsList.Size = UDim2.new(1,0,1,0)
		end
	end

	local function setupCheckbox(button,callback)
		local enabled = button.On.BackgroundTransparency == 0

		local function update()
			button.On.BackgroundTransparency = (enabled and 0 or 1)
		end

		button.On.MouseButton1Click:Connect(function()
			enabled = not enabled
			update()
			if callback then callback(enabled) end
		end)

		return {
			Toggle = function(nocall) enabled = not enabled update() if not nocall and callback then callback(enabled) end end,
			Enable = function(nocall) if enabled then return end enabled = true update()if not nocall and callback then callback(enabled) end end,
			Disable = function(nocall) if not enabled then return end enabled = false update()if not nocall and callback then callback(enabled) end end,
			IsEnabled = function() return enabled end
		}
	end

	local function openSettingsEditor(event,cmd)
		currentlyEditingCmd = cmd

		for i,v in pairs(settingsList:GetChildren()) do if v:IsA("Frame") then v:Destroy() end end

		local delayEditor = settingsTemplates.DelayEditor:Clone()
		delayEditor.Secs.FocusLost:Connect(function()
			cmd[3] = tonumber(delayEditor.Secs.Text) or 0
			delayEditor.Secs.Text = cmd[3]
			if onEdited then onEdited() end
		end)
		delayEditor.Secs.Text = cmd[3]
		delayEditor.Visible = true
		table.insert(shade2,delayEditor.Secs)
		table.insert(text1,delayEditor.Secs)
		table.insert(text1,delayEditor.Secs.Label)
		delayEditor.Parent = settingsList

		for i,v in pairs(event.sets) do
			if v.Type == "Player" then
				local template = settingsTemplates.Players:Clone()
				template.Title.Text = v.Name or "Player"

				local me,any,custom

				me = setupCheckbox(template.Me.Button,function(on)
					if not on then return end
					any.Disable()
					custom.Disable()
					cmd[2][i] = 0
					if onEdited then onEdited() end
				end)

				any = setupCheckbox(template.Any.Button,function(on)
					if not on then return end
					me.Disable()
					custom.Disable()
					cmd[2][i] = 1
					if onEdited then onEdited() end
				end)

				local customTextBox = template.Custom
				custom = setupCheckbox(template.CustomButton,function(on)
					if not on then return end
					me.Disable()
					any.Disable()
					cmd[2][i] = customTextBox.Text
					if onEdited then onEdited() end
				end)

				ViewportTextBox.convert(customTextBox)
				customTextBox.FocusLost:Connect(function()
					if custom:IsEnabled() then
						cmd[2][i] = customTextBox.Text
						if onEdited then onEdited() end
					end
				end)

				local cVal = cmd[2][i]
				if cVal == 0 then
					me:Enable()
				elseif cVal == 1 then
					any:Enable()
				else
					custom:Enable()
					customTextBox.Text = cVal
				end

				template.Visible = true
				table.insert(text1,template.Title)
				table.insert(shade3,template.CustomButton)
				table.insert(shade3,template.Any.Button)
				table.insert(shade3,template.Me.Button)
				table.insert(text1,template.Any)
				table.insert(text1,template.Me)
				template.Parent = settingsList
			elseif v.Type == "String" then
				local template = settingsTemplates.Strings:Clone()
				template.Title.Text = v.Name or "String"

				local any,custom

				any = setupCheckbox(template.Any.Button,function(on)
					if not on then return end
					custom.Disable()
					cmd[2][i] = 0
					if onEdited then onEdited() end
				end)

				local customTextBox = template.Custom
				custom = setupCheckbox(template.CustomButton,function(on)
					if not on then return end
					any.Disable()
					cmd[2][i] = customTextBox.Text
					if onEdited then onEdited() end
				end)

				ViewportTextBox.convert(customTextBox)
				customTextBox.FocusLost:Connect(function()
					if custom:IsEnabled() then
						cmd[2][i] = customTextBox.Text
						if onEdited then onEdited() end
					end
				end)

				local cVal = cmd[2][i]
				if cVal == 0 then
					any:Enable()
				else
					custom:Enable()
					customTextBox.Text = cVal
				end

				template.Visible = true
				table.insert(text1,template.Title)
				table.insert(text1,template.Any)
				table.insert(shade3,template.Any.Button)
				table.insert(shade3,template.CustomButton)
				template.Parent = settingsList
			elseif v.Type == "Number" then
				local template = settingsTemplates.Numbers:Clone()
				template.Title.Text = v.Name or "Number"

				local any,custom

				any = setupCheckbox(template.Any.Button,function(on)
					if not on then return end
					custom.Disable()
					cmd[2][i] = 0
					if onEdited then onEdited() end
				end)

				local customTextBox = template.Custom
				custom = setupCheckbox(template.CustomButton,function(on)
					if not on then return end
					any.Disable()
					cmd[2][i] = customTextBox.Text
					if onEdited then onEdited() end
				end)

				ViewportTextBox.convert(customTextBox)
				customTextBox.FocusLost:Connect(function()
					cmd[2][i] = tonumber(customTextBox.Text) or 0
					customTextBox.Text = cmd[2][i]
					if custom:IsEnabled() then
						if onEdited then onEdited() end
					end
				end)

				local cVal = cmd[2][i]
				if cVal == 0 then
					any:Enable()
				else
					custom:Enable()
					customTextBox.Text = cVal
				end

				template.Visible = true
				table.insert(text1,template.Title)
				table.insert(text1,template.Any)
				table.insert(shade3,template.Any.Button)
				table.insert(shade3,template.CustomButton)
				template.Parent = settingsList
			end
		end
		resizeSettingsList()
		settingsFrame:TweenPosition(UDim2.new(0,0,0,0),Enum.EasingDirection.Out,Enum.EasingStyle.Quart,0.25,true)
	end

	local function defaultSettings(ev)
		local res = {}

		for i,v in pairs(ev.sets) do
			if v.Type == "Player" then
				res[#res+1] = v.Default or 0
			elseif v.Type == "String" then
				res[#res+1] = v.Default or 0
			elseif v.Type == "Number" then
				res[#res+1] = v.Default or 0
			end
		end

		return res
	end

	local function refreshList()
		for i,v in pairs(eventListHolder:GetChildren()) do if v:IsA("Frame") then v:Destroy() end end

		for name,event in pairs(events) do
			local eventF = eventTemplate:Clone()
			eventF.EventName.Text = name
			eventF.Visible = true
			eventF.EventName:SetAttribute("RawName", name)
			table.insert(shade2,eventF)
			table.insert(text1,eventF.EventName)
			table.insert(shade1,eventF.Cmds.Add)

			local expanded = false
			eventF.Expand.MouseButton1Down:Connect(function()
				expanded = not expanded
				eventF:TweenSize(UDim2.new(1,0,0,20 + (expanded and 20*#eventF.Cmds.Holder:GetChildren() or 0)),Enum.EasingDirection.Out,Enum.EasingStyle.Quart,0.25,true)
				eventF.Expand.Rotation = expanded and 90 or 0
				resizeList()
			end)

			local function refreshCommands()
				for i,v in pairs(eventF.Cmds.Holder:GetChildren()) do
					if v.Name == "CmdTemplate" then
						v:Destroy()
					end
				end

				eventF.EventName.Text = name..(#event.commands > 0 and " ("..#event.commands..")" or "")

				for i,cmd in pairs(event.commands) do
					local cmdF = cmdTemplate:Clone()
					local cmdTextBox = cmdF.TextBox
					ViewportTextBox.convert(cmdTextBox)
					cmdTextBox.Text = cmd[1]
					cmdF.Visible = true
					table.insert(shade1,cmdF)
					table.insert(shade2,cmdF.Delete)
					table.insert(shade2,cmdF.Settings)

					cmdTextBox.FocusLost:Connect(function()
						event.commands[i] = {cmdTextBox.Text,cmd[2],cmd[3]}
						if onEdited then onEdited() end
					end)

					cmdF.Settings.MouseButton1Click:Connect(function()
						openSettingsEditor(event,cmd)
					end)

					cmdF.Delete.MouseButton1Click:Connect(function()
						table.remove(event.commands,i)
						refreshCommands()
						resizeList()

						if currentlyEditingCmd == cmd then
							settingsFrame:TweenPosition(UDim2.new(0,-150,0,0),Enum.EasingDirection.Out,Enum.EasingStyle.Quart,0.25,true)
						end
						if onEdited then onEdited() end
					end)

					cmdF.Parent = eventF.Cmds.Holder
				end

				eventF:TweenSize(UDim2.new(1,0,0,20 + (expanded and 20*#eventF.Cmds.Holder:GetChildren() or 0)),Enum.EasingDirection.Out,Enum.EasingStyle.Quart,0.25,true)
			end

			local newBox = eventF.Cmds.Add.TextBox
			ViewportTextBox.convert(newBox)
			newBox.FocusLost:Connect(function(enter)
				if enter then
					event.commands[#event.commands+1] = {newBox.Text,defaultSettings(event),0}
					newBox.Text = ""

					refreshCommands()
					resizeList()
					if onEdited then onEdited() end
				end
			end)

			--eventF:GetPropertyChangedSignal("AbsoluteSize"):Connect(resizeList)

			eventF.Parent = eventListHolder

			refreshCommands()
		end

		resizeList()
	end

	local function saveData()
		local result = {}
		for i,v in pairs(events) do
			result[i] = v.commands
		end
		return HttpService:JSONEncode(result)
	end

	local function loadData(str)
		local data = HttpService:JSONDecode(str)
		for i,v in pairs(data) do
			if events[i] then
				events[i].commands = v
			end
		end
	end

	local function addCmd(event,data)
		table.insert(events[event].commands,data)
	end

	local function setOnEdited(f)
		if type(f) == "function" then
			onEdited = f
		end
	end

	main.TopBar.Close.MouseButton1Click:Connect(function()
		main:TweenPosition(UDim2.new(0.5,-175,0,-500), "InOut", "Quart", 0.5, true, nil)
	end)
	dragGUI(main)
	main.Parent = ScaledHolder

	return {
		RegisterEvent = registerEvent,
		FireEvent = fireEvent,
		Refresh = refreshList,
		SaveData = saveData,
		LoadData = loadData,
		AddCmd = addCmd,
		Frame = main,
		SetOnEdited = setOnEdited
	}
end)()

reference = (function()
	local main = create({
		{1,"Frame",{BackgroundColor3=Color3.new(0.14117647707462,0.14117647707462,0.14509804546833),BackgroundTransparency=1,BorderColor3=Color3.new(0.15686275064945,0.15686275064945,0.15686275064945),BorderSizePixel=0,Name="Main",Position=UDim2.new(0.5,-250,0,-500),Size=UDim2.new(0,500,0,20),ZIndex=10,}},
		{2,"Frame",{BackgroundColor3=Color3.new(0.1803921610117,0.1803921610117,0.1843137294054),BorderSizePixel=0,Name="TopBar",Parent={1},Size=UDim2.new(1,0,0,20),ZIndex=10,}},
		{3,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="Title",Parent={2},Size=UDim2.new(1,0,0.94999998807907,0),Text="Reference",TextColor3=Color3.new(1,1,1),TextSize=14,ZIndex=10,}},
		{4,"TextButton",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="Close",Parent={2},Position=UDim2.new(1,-20,0,0),Size=UDim2.new(0,20,0,20),Text="",TextColor3=Color3.new(1,1,1),TextSize=14,ZIndex=10,}},
		{5,"ImageLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Image=getcustomasset("infiniteyield/assets/close.png"),Parent={4},Position=UDim2.new(0,5,0,5),Size=UDim2.new(0,10,0,10),ZIndex=10,}},
		{6,"Frame",{BackgroundColor3=Color3.new(0.14117647707462,0.14117647707462,0.14509804546833),BorderSizePixel=0,Name="Content",Parent={1},Position=UDim2.new(0,0,0,20),Size=UDim2.new(1,0,0,300),ZIndex=10,}},
		{7,"ScrollingFrame",{BackgroundColor3=Color3.new(0.14117647707462,0.14117647707462,0.14509804546833),BackgroundTransparency=1,BorderColor3=Color3.new(0.15686275064945,0.15686275064945,0.15686275064945),BorderSizePixel=0,BottomImage="rbxasset://textures/ui/Scroll/scroll-middle.png",CanvasSize=UDim2.new(0,0,0,1313),Name="List",Parent={6},ScrollBarImageColor3=Color3.new(0.30588236451149,0.30588236451149,0.3098039329052),ScrollBarThickness=8,Size=UDim2.new(1,0,1,0),TopImage="rbxasset://textures/ui/Scroll/scroll-middle.png",VerticalScrollBarInset=2,ZIndex=10,}},
		{8,"UIListLayout",{Parent={7},SortOrder=2,}},
		{9,"Frame",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Name="Section",Parent={7},Size=UDim2.new(1,0,0,429),ZIndex=10,}},
		{10,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=4,Name="Header",Parent={9},Position=UDim2.new(0,8,0,5),Size=UDim2.new(1,-8,0,20),Text="Special Player Cases",TextColor3=Color3.new(1,1,1),TextSize=20,TextXAlignment=0,ZIndex=10,}},
		{11,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="Text",Parent={9},Position=UDim2.new(0,8,0,25),Size=UDim2.new(1,-8,0,20),Text="These keywords can be used to quickly select groups of players in commands:",TextColor3=Color3.new(1,1,1),TextSize=14,TextWrapped=true,TextXAlignment=0,ZIndex=10,}},
		{12,"Frame",{BackgroundColor3=Color3.new(0.1803921610117,0.1803921610117,0.1843137294054),BorderSizePixel=0,Name="Line",Parent={9},Position=UDim2.new(0,10,1,-1),Size=UDim2.new(1,-20,0,1),ZIndex=10,}},
		{13,"Frame",{BackgroundColor3=Color3.new(0.1803921610117,0.1803921610117,0.1843137294054),BackgroundTransparency=1,BorderSizePixel=0,Name="Cases",Parent={9},Position=UDim2.new(0,8,0,55),Size=UDim2.new(1,-16,0,342),ZIndex=10,}},
		{14,"UIListLayout",{Parent={13},SortOrder=2,}},
		{15,"Frame",{BackgroundColor3=Color3.new(0.1803921610117,0.1803921610117,0.1843137294054),BackgroundTransparency=1,BorderSizePixel=0,LayoutOrder=-4,Name="Case",Parent={13},Position=UDim2.new(0,8,0,60),Size=UDim2.new(1,0,0,18),ZIndex=10,}},
		{16,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=4,Name="CaseName",Parent={15},Size=UDim2.new(1,0,1,0),Text="all",TextColor3=Color3.new(1,1,1),TextSize=14,TextWrapped=true,TextXAlignment=0,ZIndex=10,}},
		{17,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="CaseDesc",Parent={15},Position=UDim2.new(0,15,0,0),Size=UDim2.new(1,0,1,0),Text="- includes everyone",TextColor3=Color3.new(1,1,1),TextSize=14,TextWrapped=true,TextXAlignment=0,ZIndex=10,}},
		{18,"Frame",{BackgroundColor3=Color3.new(0.1803921610117,0.1803921610117,0.1843137294054),BackgroundTransparency=1,BorderSizePixel=0,LayoutOrder=-3,Name="Case",Parent={13},Position=UDim2.new(0,8,0,60),Size=UDim2.new(1,0,0,18),ZIndex=10,}},
		{19,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=4,Name="CaseName",Parent={18},Size=UDim2.new(1,0,1,0),Text="others",TextColor3=Color3.new(1,1,1),TextSize=14,TextWrapped=true,TextXAlignment=0,ZIndex=10,}},
		{20,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="CaseDesc",Parent={18},Position=UDim2.new(0,37,0,0),Size=UDim2.new(1,0,1,0),Text="- includes everyone except you",TextColor3=Color3.new(1,1,1),TextSize=14,TextWrapped=true,TextXAlignment=0,ZIndex=10,}},
		{21,"Frame",{BackgroundColor3=Color3.new(0.1803921610117,0.1803921610117,0.1843137294054),BackgroundTransparency=1,BorderSizePixel=0,LayoutOrder=-2,Name="Case",Parent={13},Position=UDim2.new(0,8,0,60),Size=UDim2.new(1,0,0,18),ZIndex=10,}},
		{22,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=4,Name="CaseName",Parent={21},Size=UDim2.new(1,0,1,0),Text="me",TextColor3=Color3.new(1,1,1),TextSize=14,TextWrapped=true,TextXAlignment=0,ZIndex=10,}},
		{23,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="CaseDesc",Parent={21},Position=UDim2.new(0,19,0,0),Size=UDim2.new(1,0,1,0),Text="- includes your player only",TextColor3=Color3.new(1,1,1),TextSize=14,TextWrapped=true,TextXAlignment=0,ZIndex=10,}},
		{24,"Frame",{BackgroundColor3=Color3.new(0.1803921610117,0.1803921610117,0.1843137294054),BackgroundTransparency=1,BorderSizePixel=0,Name="Case",Parent={13},Position=UDim2.new(0,8,0,60),Size=UDim2.new(1,0,0,18),ZIndex=10,}},
		{25,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=4,Name="CaseName",Parent={24},Size=UDim2.new(1,0,1,0),Text="#[number]",TextColor3=Color3.new(1,1,1),TextSize=14,TextWrapped=true,TextXAlignment=0,ZIndex=10,}},
		{26,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="CaseDesc",Parent={24},Position=UDim2.new(0,59,0,0),Size=UDim2.new(1,0,1,0),Text="- gets a specified amount of random players",TextColor3=Color3.new(1,1,1),TextSize=14,TextWrapped=true,TextXAlignment=0,ZIndex=10,}},
		{27,"Frame",{BackgroundColor3=Color3.new(0.1803921610117,0.1803921610117,0.1843137294054),BackgroundTransparency=1,BorderSizePixel=0,Name="Case",Parent={13},Position=UDim2.new(0,8,0,60),Size=UDim2.new(1,0,0,18),ZIndex=10,}},
		{28,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=4,Name="CaseName",Parent={27},Size=UDim2.new(1,0,1,0),Text="random",TextColor3=Color3.new(1,1,1),TextSize=14,TextWrapped=true,TextXAlignment=0,ZIndex=10,}},
		{29,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="CaseDesc",Parent={27},Position=UDim2.new(0,44,0,0),Size=UDim2.new(1,0,1,0),Text="- affects a random player",TextColor3=Color3.new(1,1,1),TextSize=14,TextWrapped=true,TextXAlignment=0,ZIndex=10,}},
		{30,"Frame",{BackgroundColor3=Color3.new(0.1803921610117,0.1803921610117,0.1843137294054),BackgroundTransparency=1,BorderSizePixel=0,Name="Case",Parent={13},Position=UDim2.new(0,8,0,60),Size=UDim2.new(1,0,0,18),ZIndex=10,}},
		{31,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=4,Name="CaseName",Parent={30},Size=UDim2.new(1,0,1,0),Text="%[team name]",TextColor3=Color3.new(1,1,1),TextSize=14,TextWrapped=true,TextXAlignment=0,ZIndex=10,}},
		{32,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="CaseDesc",Parent={30},Position=UDim2.new(0,78,0,0),Size=UDim2.new(1,0,1,0),Text="- includes everyone on a given team",TextColor3=Color3.new(1,1,1),TextSize=14,TextWrapped=true,TextXAlignment=0,ZIndex=10,}},
		{33,"Frame",{BackgroundColor3=Color3.new(0.1803921610117,0.1803921610117,0.1843137294054),BackgroundTransparency=1,BorderSizePixel=0,Name="Case",Parent={13},Position=UDim2.new(0,8,0,60),Size=UDim2.new(1,0,0,18),ZIndex=10,}},
		{34,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=4,Name="CaseName",Parent={33},Size=UDim2.new(1,0,1,0),Text="allies / team",TextColor3=Color3.new(1,1,1),TextSize=14,TextWrapped=true,TextXAlignment=0,ZIndex=10,}},
		{35,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="CaseDesc",Parent={33},Position=UDim2.new(0,63,0,0),Size=UDim2.new(1,0,1,0),Text="- players who are on your team",TextColor3=Color3.new(1,1,1),TextSize=14,TextWrapped=true,TextXAlignment=0,ZIndex=10,}},
		{36,"Frame",{BackgroundColor3=Color3.new(0.1803921610117,0.1803921610117,0.1843137294054),BackgroundTransparency=1,BorderSizePixel=0,Name="Case",Parent={13},Position=UDim2.new(0,8,0,60),Size=UDim2.new(1,0,0,18),ZIndex=10,}},
		{37,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=4,Name="CaseName",Parent={36},Size=UDim2.new(1,0,1,0),Text="enemies / nonteam",TextColor3=Color3.new(1,1,1),TextSize=14,TextWrapped=true,TextXAlignment=0,ZIndex=10,}},
		{38,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="CaseDesc",Parent={36},Position=UDim2.new(0,101,0,0),Size=UDim2.new(1,0,1,0),Text="- players who are not on your team",TextColor3=Color3.new(1,1,1),TextSize=14,TextWrapped=true,TextXAlignment=0,ZIndex=10,}},
		{39,"Frame",{BackgroundColor3=Color3.new(0.1803921610117,0.1803921610117,0.1843137294054),BackgroundTransparency=1,BorderSizePixel=0,Name="Case",Parent={13},Position=UDim2.new(0,8,0,60),Size=UDim2.new(1,0,0,18),ZIndex=10,}},
		{40,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=4,Name="CaseName",Parent={39},Size=UDim2.new(1,0,1,0),Text="friends",TextColor3=Color3.new(1,1,1),TextSize=14,TextWrapped=true,TextXAlignment=0,ZIndex=10,}},
		{41,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="CaseDesc",Parent={39},Position=UDim2.new(0,40,0,0),Size=UDim2.new(1,0,1,0),Text="- anyone who is friends with you",TextColor3=Color3.new(1,1,1),TextSize=14,TextWrapped=true,TextXAlignment=0,ZIndex=10,}},
		{42,"Frame",{BackgroundColor3=Color3.new(0.1803921610117,0.1803921610117,0.1843137294054),BackgroundTransparency=1,BorderSizePixel=0,Name="Case",Parent={13},Position=UDim2.new(0,8,0,60),Size=UDim2.new(1,0,0,18),ZIndex=10,}},
		{43,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=4,Name="CaseName",Parent={42},Size=UDim2.new(1,0,1,0),Text="nonfriends",TextColor3=Color3.new(1,1,1),TextSize=14,TextWrapped=true,TextXAlignment=0,ZIndex=10,}},
		{44,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="CaseDesc",Parent={42},Position=UDim2.new(0,61,0,0),Size=UDim2.new(1,0,1,0),Text="- anyone who is not friends with you",TextColor3=Color3.new(1,1,1),TextSize=14,TextWrapped=true,TextXAlignment=0,ZIndex=10,}},
		{45,"Frame",{BackgroundColor3=Color3.new(0.1803921610117,0.1803921610117,0.1843137294054),BackgroundTransparency=1,BorderSizePixel=0,Name="Case",Parent={13},Position=UDim2.new(0,8,0,60),Size=UDim2.new(1,0,0,18),ZIndex=10,}},
		{46,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=4,Name="CaseName",Parent={45},Size=UDim2.new(1,0,1,0),Text="guests",TextColor3=Color3.new(1,1,1),TextSize=14,TextWrapped=true,TextXAlignment=0,ZIndex=10,}},
		{47,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="CaseDesc",Parent={45},Position=UDim2.new(0,36,0,0),Size=UDim2.new(1,0,1,0),Text="- guest players (obsolete)",TextColor3=Color3.new(1,1,1),TextSize=14,TextWrapped=true,TextXAlignment=0,ZIndex=10,}},
		{48,"Frame",{BackgroundColor3=Color3.new(0.1803921610117,0.1803921610117,0.1843137294054),BackgroundTransparency=1,BorderSizePixel=0,Name="Case",Parent={13},Position=UDim2.new(0,8,0,60),Size=UDim2.new(1,0,0,18),ZIndex=10,}},
		{49,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=4,Name="CaseName",Parent={48},Size=UDim2.new(1,0,1,0),Text="bacons",TextColor3=Color3.new(1,1,1),TextSize=14,TextWrapped=true,TextXAlignment=0,ZIndex=10,}},
		{50,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="CaseDesc",Parent={48},Position=UDim2.new(0,40,0,0),Size=UDim2.new(1,0,1,0),Text="- anyone with the \"bacon\" or pal hair",TextColor3=Color3.new(1,1,1),TextSize=14,TextWrapped=true,TextXAlignment=0,ZIndex=10,}},
		{51,"Frame",{BackgroundColor3=Color3.new(0.1803921610117,0.1803921610117,0.1843137294054),BackgroundTransparency=1,BorderSizePixel=0,Name="Case",Parent={13},Position=UDim2.new(0,8,0,60),Size=UDim2.new(1,0,0,18),ZIndex=10,}},
		{52,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=4,Name="CaseName",Parent={51},Size=UDim2.new(1,0,1,0),Text="age[number]",TextColor3=Color3.new(1,1,1),TextSize=14,TextWrapped=true,TextXAlignment=0,ZIndex=10,}},
		{53,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="CaseDesc",Parent={51},Position=UDim2.new(0,71,0,0),Size=UDim2.new(1,0,1,0),Text="- includes anyone below or at the given age",TextColor3=Color3.new(1,1,1),TextSize=14,TextWrapped=true,TextXAlignment=0,ZIndex=10,}},
		{54,"Frame",{BackgroundColor3=Color3.new(0.1803921610117,0.1803921610117,0.1843137294054),BackgroundTransparency=1,BorderSizePixel=0,Name="Case",Parent={13},Position=UDim2.new(0,8,0,60),Size=UDim2.new(1,0,0,18),ZIndex=10,}},
		{55,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=4,Name="CaseName",Parent={54},Size=UDim2.new(1,0,1,0),Text="rad[number]",TextColor3=Color3.new(1,1,1),TextSize=14,TextWrapped=true,TextXAlignment=0,ZIndex=10,}},
		{56,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="CaseDesc",Parent={54},Position=UDim2.new(0,70,0,0),Size=UDim2.new(1,0,1,0),Text="- includes anyone within the given radius",TextColor3=Color3.new(1,1,1),TextSize=14,TextWrapped=true,TextXAlignment=0,ZIndex=10,}},
		{57,"Frame",{BackgroundColor3=Color3.new(0.1803921610117,0.1803921610117,0.1843137294054),BackgroundTransparency=1,BorderSizePixel=0,Name="Case",Parent={13},Position=UDim2.new(0,8,0,60),Size=UDim2.new(1,0,0,18),ZIndex=10,}},
		{58,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=4,Name="CaseName",Parent={57},Size=UDim2.new(1,0,1,0),Text="nearest",TextColor3=Color3.new(1,1,1),TextSize=14,TextWrapped=true,TextXAlignment=0,ZIndex=10,}},
		{59,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="CaseDesc",Parent={57},Position=UDim2.new(0,43,0,0),Size=UDim2.new(1,0,1,0),Text="- gets the closest player to you",TextColor3=Color3.new(1,1,1),TextSize=14,TextWrapped=true,TextXAlignment=0,ZIndex=10,}},
		{60,"Frame",{BackgroundColor3=Color3.new(0.1803921610117,0.1803921610117,0.1843137294054),BackgroundTransparency=1,BorderSizePixel=0,Name="Case",Parent={13},Position=UDim2.new(0,8,0,60),Size=UDim2.new(1,0,0,18),ZIndex=10,}},
		{61,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=4,Name="CaseName",Parent={60},Size=UDim2.new(1,0,1,0),Text="farthest",TextColor3=Color3.new(1,1,1),TextSize=14,TextWrapped=true,TextXAlignment=0,ZIndex=10,}},
		{62,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="CaseDesc",Parent={60},Position=UDim2.new(0,46,0,0),Size=UDim2.new(1,0,1,0),Text="- gets the farthest player from you",TextColor3=Color3.new(1,1,1),TextSize=14,TextWrapped=true,TextXAlignment=0,ZIndex=10,}},
		{63,"Frame",{BackgroundColor3=Color3.new(0.1803921610117,0.1803921610117,0.1843137294054),BackgroundTransparency=1,BorderSizePixel=0,Name="Case",Parent={13},Position=UDim2.new(0,8,0,60),Size=UDim2.new(1,0,0,18),ZIndex=10,}},
		{64,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=4,Name="CaseName",Parent={63},Size=UDim2.new(1,0,1,0),Text="group[ID]",TextColor3=Color3.new(1,1,1),TextSize=14,TextWrapped=true,TextXAlignment=0,ZIndex=10,}},
		{65,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="CaseDesc",Parent={63},Position=UDim2.new(0,55,0,0),Size=UDim2.new(1,0,1,0),Text="- gets players who are in a certain group",TextColor3=Color3.new(1,1,1),TextSize=14,TextWrapped=true,TextXAlignment=0,ZIndex=10,}},
		{66,"Frame",{BackgroundColor3=Color3.new(0.1803921610117,0.1803921610117,0.1843137294054),BackgroundTransparency=1,BorderSizePixel=0,Name="Case",Parent={13},Position=UDim2.new(0,8,0,60),Size=UDim2.new(1,0,0,18),ZIndex=10,}},
		{67,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=4,Name="CaseName",Parent={66},Size=UDim2.new(1,0,1,0),Text="alive",TextColor3=Color3.new(1,1,1),TextSize=14,TextWrapped=true,TextXAlignment=0,ZIndex=10,}},
		{68,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="CaseDesc",Parent={66},Position=UDim2.new(0,27,0,0),Size=UDim2.new(1,0,1,0),Text="- gets players who are alive",TextColor3=Color3.new(1,1,1),TextSize=14,TextWrapped=true,TextXAlignment=0,ZIndex=10,}},
		{69,"Frame",{BackgroundColor3=Color3.new(0.1803921610117,0.1803921610117,0.1843137294054),BackgroundTransparency=1,BorderSizePixel=0,Name="Case",Parent={13},Position=UDim2.new(0,8,0,60),Size=UDim2.new(1,0,0,18),ZIndex=10,}},
		{70,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=4,Name="CaseName",Parent={69},Size=UDim2.new(1,0,1,0),Text="dead",TextColor3=Color3.new(1,1,1),TextSize=14,TextWrapped=true,TextXAlignment=0,ZIndex=10,}},
		{71,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="CaseDesc",Parent={69},Position=UDim2.new(0,29,0,0),Size=UDim2.new(1,0,1,0),Text="- gets players who are dead",TextColor3=Color3.new(1,1,1),TextSize=14,TextWrapped=true,TextXAlignment=0,ZIndex=10,}},
		{72,"Frame",{BackgroundColor3=Color3.new(0.1803921610117,0.1803921610117,0.1843137294054),BackgroundTransparency=1,BorderSizePixel=0,LayoutOrder=-1,Name="Case",Parent={13},Position=UDim2.new(0,8,0,60),Size=UDim2.new(1,0,0,18),ZIndex=10,}},
		{73,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=4,Name="CaseName",Parent={72},Size=UDim2.new(1,0,1,0),Text="@username",TextColor3=Color3.new(1,1,1),TextSize=14,TextWrapped=true,TextXAlignment=0,ZIndex=10,}},
		{74,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="CaseDesc",Parent={72},Position=UDim2.new(0,66,0,0),Size=UDim2.new(1,0,1,0),Text="- searches for players by username only (ignores displaynames)",TextColor3=Color3.new(1,1,1),TextSize=14,TextWrapped=true,TextXAlignment=0,ZIndex=10,}},
		{75,"Frame",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Name="Section",Parent={7},Size=UDim2.new(1,0,0,180),ZIndex=10,}},
		{76,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=4,Name="Header",Parent={75},Position=UDim2.new(0,8,0,5),Size=UDim2.new(1,-8,0,20),Text="Various Operators",TextColor3=Color3.new(1,1,1),TextSize=20,TextXAlignment=0,ZIndex=10,}},
		{77,"Frame",{BackgroundColor3=Color3.new(0.1803921610117,0.1803921610117,0.1843137294054),BorderSizePixel=0,Name="Line",Parent={75},Position=UDim2.new(0,10,1,-1),Size=UDim2.new(1,-20,0,1),ZIndex=10,}},
		{78,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=4,Name="Text",Parent={75},Position=UDim2.new(0,8,0,30),Size=UDim2.new(1,-8,0,16),Text="Use commas to separate multiple expressions:",TextColor3=Color3.new(1,1,1),TextSize=14,TextWrapped=true,TextXAlignment=0,TextYAlignment=0,ZIndex=10,}},
		{79,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=4,Name="Text",Parent={75},Position=UDim2.new(0,8,0,75),Size=UDim2.new(1,-8,0,16),Text="Use - to exclude, and + to include players in your expression:",TextColor3=Color3.new(1,1,1),TextSize=14,TextWrapped=true,TextXAlignment=0,TextYAlignment=0,ZIndex=10,}},
		{80,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="Text",Parent={75},Position=UDim2.new(0,8,0,91),Size=UDim2.new(1,-8,0,16),Text=";locate %blue-friends (gets players in blue team who aren't your friends)",TextColor3=Color3.new(1,1,1),TextSize=14,TextWrapped=true,TextXAlignment=0,TextYAlignment=0,ZIndex=10,}},
		{81,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="Text",Parent={75},Position=UDim2.new(0,8,0,46),Size=UDim2.new(1,-8,0,16),Text=";locate noob,noob2,bob",TextColor3=Color3.new(1,1,1),TextSize=14,TextWrapped=true,TextXAlignment=0,TextYAlignment=0,ZIndex=10,}},
		{82,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=4,Name="Text",Parent={75},Position=UDim2.new(0,8,0,120),Size=UDim2.new(1,-8,0,16),Text="Put ! before a command to run it with the last arguments it was ran with:",TextColor3=Color3.new(1,1,1),TextSize=14,TextWrapped=true,TextXAlignment=0,TextYAlignment=0,ZIndex=10,}},
		{83,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="Text",Parent={75},Position=UDim2.new(0,8,0,136),Size=UDim2.new(1,-8,0,32),Text="After running ;offset 0 100 0,  you can run !offset anytime to repeat that command with the same arguments that were used to run it last time",TextColor3=Color3.new(1,1,1),TextSize=14,TextWrapped=true,TextXAlignment=0,TextYAlignment=0,ZIndex=10,}},
		{84,"Frame",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Name="Section",Parent={7},Size=UDim2.new(1,0,0,154),ZIndex=10,}},
		{85,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=4,Name="Header",Parent={84},Position=UDim2.new(0,8,0,5),Size=UDim2.new(1,-8,0,20),Text="Command Looping",TextColor3=Color3.new(1,1,1),TextSize=20,TextXAlignment=0,ZIndex=10,}},
		{86,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=4,Name="Text",Parent={84},Position=UDim2.new(0,8,0,30),Size=UDim2.new(1,-8,0,20),Text="Form: [How many times it loops]^[delay (optional)]^[command]",TextColor3=Color3.new(1,1,1),TextSize=15,TextWrapped=true,TextXAlignment=0,ZIndex=10,}},
		{87,"Frame",{BackgroundColor3=Color3.new(0.1803921610117,0.1803921610117,0.1843137294054),BorderSizePixel=0,Name="Line",Parent={84},Position=UDim2.new(0,10,1,-1),Size=UDim2.new(1,-20,0,1),ZIndex=10,}},
		{88,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="Text",Parent={84},Position=UDim2.new(0,8,0,50),Size=UDim2.new(1,-8,0,20),Text="Use the 'breakloops' command to stop all running loops.",TextColor3=Color3.new(1,1,1),TextSize=15,TextWrapped=true,TextXAlignment=0,ZIndex=10,}},
		{89,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=4,Name="Text",Parent={84},Position=UDim2.new(0,8,0,80),Size=UDim2.new(1,-8,0,16),Text="Examples:",TextColor3=Color3.new(1,1,1),TextSize=14,TextWrapped=true,TextXAlignment=0,TextYAlignment=0,ZIndex=10,}},
		{90,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="Text",Parent={84},Position=UDim2.new(0,8,0,98),Size=UDim2.new(1,-8,0,42),Text=";5^btools - gives you 5 sets of btools\n;10^3^drophats - drops your hats every 3 seconds 10 times\n;inf^0.1^animspeed 100 - infinitely loops your animation speed to 100",TextColor3=Color3.new(1,1,1),TextSize=14,TextWrapped=true,TextXAlignment=0,TextYAlignment=0,ZIndex=10,}},
		{91,"Frame",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Name="Section",Parent={7},Size=UDim2.new(1,0,0,120),ZIndex=10,}},
		{92,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=4,Name="Header",Parent={91},Position=UDim2.new(0,8,0,5),Size=UDim2.new(1,-8,0,20),Text="Execute Multiple Commands at Once",TextColor3=Color3.new(1,1,1),TextSize=20,TextXAlignment=0,ZIndex=10,}},
		{93,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=4,Name="Text",Parent={91},Position=UDim2.new(0,8,0,30),Size=UDim2.new(1,-8,0,20),Text="You can execute multiple commands at once using \"\\\"",TextColor3=Color3.new(1,1,1),TextSize=14,TextWrapped=true,TextXAlignment=0,ZIndex=10,}},
		{94,"Frame",{BackgroundColor3=Color3.new(0.1803921610117,0.1803921610117,0.1843137294054),BorderSizePixel=0,Name="Line",Parent={91},Position=UDim2.new(0,10,1,-1),Size=UDim2.new(1,-20,0,1),ZIndex=10,}},
		{95,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=4,Name="Text",Parent={91},Position=UDim2.new(0,8,0,60),Size=UDim2.new(1,-8,0,16),Text="Examples:",TextColor3=Color3.new(1,1,1),TextSize=14,TextWrapped=true,TextXAlignment=0,TextYAlignment=0,ZIndex=10,}},
		{96,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="Text",Parent={91},Position=UDim2.new(0,8,0,78),Size=UDim2.new(1,-8,0,32),Text=";drophats\\respawn - drops your hats and respawns you\n;enable inventory\\enable playerlist\\refresh - enables those coregui items and refreshes you",TextColor3=Color3.new(1,1,1),TextSize=14,TextWrapped=true,TextXAlignment=0,TextYAlignment=0,ZIndex=10,}},
		{97,"Frame",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Name="Section",Parent={7},Size=UDim2.new(1,0,0,75),ZIndex=10,}},
		{98,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=4,Name="Header",Parent={97},Position=UDim2.new(0,8,0,5),Size=UDim2.new(1,-8,0,20),Text="Browse Command History",TextColor3=Color3.new(1,1,1),TextSize=20,TextXAlignment=0,ZIndex=10,}},
		{99,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="Text",Parent={97},Position=UDim2.new(0,8,0,30),Size=UDim2.new(1,-8,0,32),Text="While focused on the command bar, you can use the up and down arrow keys to browse recently used commands",TextColor3=Color3.new(1,1,1),TextSize=14,TextWrapped=true,TextXAlignment=0,ZIndex=10,}},
		{100,"Frame",{BackgroundColor3=Color3.new(0.1803921610117,0.1803921610117,0.1843137294054),BorderSizePixel=0,Name="Line",Parent={97},Position=UDim2.new(0,10,1,-1),Size=UDim2.new(1,-20,0,1),ZIndex=10,}},
		{101,"Frame",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Name="Section",Parent={7},Size=UDim2.new(1,0,0,75),ZIndex=10,}},
		{102,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=4,Name="Header",Parent={101},Position=UDim2.new(0,8,0,5),Size=UDim2.new(1,-8,0,20),Text="Autocomplete in the Command Bar",TextColor3=Color3.new(1,1,1),TextSize=20,TextXAlignment=0,ZIndex=10,}},
		{103,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="Text",Parent={101},Position=UDim2.new(0,8,0,30),Size=UDim2.new(1,-8,0,32),Text="While focused on the command bar, you can use the tab key to insert the top suggested command into the command bar.",TextColor3=Color3.new(1,1,1),TextSize=14,TextWrapped=true,TextXAlignment=0,ZIndex=10,}},
		{104,"Frame",{BackgroundColor3=Color3.new(0.1803921610117,0.1803921610117,0.1843137294054),BorderSizePixel=0,Name="Line",Parent={101},Position=UDim2.new(0,10,1,-1),Size=UDim2.new(1,-20,0,1),ZIndex=10,}},
		{105,"Frame",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Name="Section",Parent={7},Size=UDim2.new(1,0,0,175),ZIndex=10,}},
		{106,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=4,Name="Header",Parent={105},Position=UDim2.new(0,8,0,5),Size=UDim2.new(1,-8,0,20),Text="Using Event Binds",TextColor3=Color3.new(1,1,1),TextSize=20,TextXAlignment=0,ZIndex=10,}},
		{107,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="Text",Parent={105},Position=UDim2.new(0,8,0,30),Size=UDim2.new(1,-8,0,32),Text="Use event binds to set up commands that get executed when certain events happen. You can edit the conditions for an event command to run (such as which player triggers it).",TextColor3=Color3.new(1,1,1),TextSize=14,TextWrapped=true,TextXAlignment=0,ZIndex=10,}},
		{108,"Frame",{BackgroundColor3=Color3.new(0.1803921610117,0.1803921610117,0.1843137294054),BorderSizePixel=0,Name="Line",Parent={105},Position=UDim2.new(0,10,1,-1),Size=UDim2.new(1,-20,0,1),ZIndex=10,}},
		{109,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="Text",Parent={105},Position=UDim2.new(0,8,0,70),Size=UDim2.new(1,-8,0,48),Text="Some events may send arguments; you can use them in your event command by using $ followed by the argument number ($1, $2, etc). You can find out the order and types of these arguments by looking at the settings of the event command.",TextColor3=Color3.new(1,1,1),TextSize=14,TextWrapped=true,TextXAlignment=0,ZIndex=10,}},
		{110,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=4,Name="Text",Parent={105},Position=UDim2.new(0,8,0,130),Size=UDim2.new(1,-8,0,16),Text="Example:",TextColor3=Color3.new(1,1,1),TextSize=14,TextWrapped=true,TextXAlignment=0,TextYAlignment=0,ZIndex=10,}},
		{111,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="Text",Parent={105},Position=UDim2.new(0,8,0,148),Size=UDim2.new(1,-8,0,16),Text="Setting up 'goto $1' on the OnChatted event will teleport you to any player that chats.",TextColor3=Color3.new(1,1,1),TextSize=14,TextWrapped=true,TextXAlignment=0,TextYAlignment=0,ZIndex=10,}},
		{112,"Frame",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Name="Section",Parent={7},Size=UDim2.new(1,0,0,105),ZIndex=10,}},
		{113,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=4,Name="Header",Parent={112},Position=UDim2.new(0,8,0,5),Size=UDim2.new(1,-8,0,20),Text="Get Further Help",TextColor3=Color3.new(1,1,1),TextSize=20,TextXAlignment=0,ZIndex=10,}},
		{114,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="Text",Parent={112},Position=UDim2.new(0,8,0,30),Size=UDim2.new(1,-8,0,32),Text="You can join the Discord server to get support with IY,  and read up on more documentation such as the Plugin API.",TextColor3=Color3.new(1,1,1),TextSize=14,TextWrapped=true,TextXAlignment=0,ZIndex=10,}},
		{115,"Frame",{BackgroundColor3=Color3.new(0.1803921610117,0.1803921610117,0.1843137294054),BorderSizePixel=0,Name="Line",Parent={112},Position=UDim2.new(0,10,1,-1),Size=UDim2.new(1,-20,0,1),Visible=false,ZIndex=10,}},
		{116,"TextButton",{BackgroundColor3=Color3.new(0.48627451062202,0.61960786581039,0.85098040103912),BorderColor3=Color3.new(0.1803921610117,0.1803921610117,0.1843137294054),Font=4,Name="InviteButton",Parent={112},Position=UDim2.new(0,5,0,75),Size=UDim2.new(1,-10,0,25),Text="Copy Discord Invite Link (https://discord.gg/78ZuWSq)",TextColor3=Color3.new(0.1803921610117,0.1803921610117,0.1843137294054),TextSize=16,ZIndex=10,}},
	})
	for i,v in pairs(main.Content.List:GetDescendants()) do
		if v:IsA("TextLabel") then
			table.insert(text1,v)
		end
	end
	table.insert(scroll,main.Content.List)
	table.insert(shade1,main.Content)
	table.insert(shade2,main.TopBar)
	main.Name = randomString()
	main.TopBar.Close.MouseButton1Click:Connect(function()
		main:TweenPosition(UDim2.new(0.5,-250,0,-500), "InOut", "Quart", 0.5, true, nil)
	end)
	local inviteButton = main:FindFirstChild("InviteButton",true)
	local lastPress = nil
	inviteButton.MouseButton1Click:Connect(function()
		if everyClipboard then
			toClipboard("https://discord.gg/78ZuWSq")
			inviteButton.Text = "Copied"
		else
			inviteButton.Text = "No Clipboard Function, type out the link"
		end
		local pressTime = tick()
		lastPress = pressTime
		wait(2)
		if lastPress ~= pressTime then return end
		inviteButton.Text = "Copy Discord Invite Link (https://discord.gg/78ZuWSq)"
	end)
	dragGUI(main)
	main.Parent = ScaledHolder

	ReferenceButton.MouseButton1Click:Connect(function()
		main:TweenPosition(UDim2.new(0.5,-250,0.5,-150), "InOut", "Quart", 0.5, true, nil)
	end)
end)()

currentShade1 = Color3.fromRGB(36, 36, 37)
currentShade2 = Color3.fromRGB(46, 46, 47)
currentShade3 = Color3.fromRGB(78, 78, 79)
currentText1 = Color3.new(1, 1, 1)
currentText2 = Color3.new(0, 0, 0)
currentScroll = Color3.fromRGB(78,78,79)

defaultGuiScale = IsOnMobile and 0.9 or 1
defaultsettings = {
	prefix = ';';
	StayOpen = false;
	guiScale = defaultGuiScale;
	espTransparency = 0.3;
	keepIY = true;
	logsEnabled = false;
	jLogsEnabled = false;
	aliases = {};
	binds = {};
	WayPoints = {};
	PluginsTable = {};
	currentShade1 = {currentShade1.R,currentShade1.G,currentShade1.B};
	currentShade2 = {currentShade2.R,currentShade2.G,currentShade2.B};
	currentShade3 = {currentShade3.R,currentShade3.G,currentShade3.B};
	currentText1 = {currentText1.R,currentText1.G,currentText1.B};
	currentText2 = {currentText2.R,currentText2.G,currentText2.B};
	currentScroll = {currentScroll.R,currentScroll.G,currentScroll.B};
	eventBinds = eventEditor.SaveData()
}

defaults = HttpService:JSONEncode(defaultsettings)
nosaves = false
useFactorySettings = function()
	prefix = ';'
	StayOpen = false
	guiScale = defaultGuiScale
	KeepInfYield = true
	espTransparency = 0.3
	logsEnabled = false
	jLogsEnabled = false
	logsWebhook = nil
	aliases = {}
	binds = {}
	WayPoints = {}
	PluginsTable = {}
end

function createPopup(title, text)
	local Popup = Instance.new("Frame")
	local background = Instance.new("Frame")
	local Directions = Instance.new("TextLabel")
	local shadow = Instance.new("Frame")
	local PopupText = Instance.new("TextLabel")
	local Exit = Instance.new("TextButton")
	local ExitImage = Instance.new("ImageLabel")

	Popup.Name = randomString()
	Popup.Parent = ScaledHolder
	Popup.Active = true
	Popup.BackgroundTransparency = 1
	Popup.Position = UDim2.new(0.5, -180, 0, -500)
	Popup.Size = UDim2.new(0, 360, 0, 20)
	Popup.ZIndex = 10

	background.Name = "background"
	background.Parent = Popup
	background.Active = true
	background.BackgroundColor3 = Color3.fromRGB(36, 36, 37)
	background.BorderSizePixel = 0
	background.Position = UDim2.new(0, 0, 0, 20)
	background.Size = UDim2.new(0, 360, 0, 205)
	background.ZIndex = 10

	Directions.Name = "Directions"
	Directions.Parent = background
	Directions.BackgroundTransparency = 1
	Directions.BorderSizePixel = 0
	Directions.Position = UDim2.new(0, 10, 0, 10)
	Directions.Size = UDim2.new(0, 340, 0, 185)
	Directions.Font = Enum.Font.SourceSans
	Directions.TextSize = 14
	Directions.Text = text
	Directions.TextColor3 = Color3.new(1, 1, 1)
	Directions.TextWrapped = true
	Directions.TextXAlignment = Enum.TextXAlignment.Left
	Directions.TextYAlignment = Enum.TextYAlignment.Top
	Directions.ZIndex = 10

	shadow.Name = "shadow"
	shadow.Parent = Popup
	shadow.BackgroundColor3 = Color3.fromRGB(46, 46, 47)
	shadow.BorderSizePixel = 0
	shadow.Size = UDim2.new(0, 360, 0, 20)
	shadow.ZIndex = 10

	PopupText.Name = "PopupText"
	PopupText.Parent = shadow
	PopupText.BackgroundTransparency = 1
	PopupText.Size = UDim2.new(1, 0, 0.95, 0)
	PopupText.ZIndex = 10
	PopupText.Font = Enum.Font.SourceSans
	PopupText.TextSize = 14
	PopupText.Text = title
	PopupText.TextColor3 = Color3.new(1, 1, 1)
	PopupText.TextWrapped = true

	Exit.Name = "Exit"
	Exit.Parent = shadow
	Exit.BackgroundTransparency = 1
	Exit.Position = UDim2.new(1, -20, 0, 0)
	Exit.Size = UDim2.new(0, 20, 0, 20)
	Exit.Text = ""
	Exit.ZIndex = 10

	ExitImage.Parent = Exit
	ExitImage.BackgroundColor3 = Color3.new(1, 1, 1)
	ExitImage.BackgroundTransparency = 1
	ExitImage.Position = UDim2.new(0, 5, 0, 5)
	ExitImage.Size = UDim2.new(0, 10, 0, 10)
	ExitImage.Image = getcustomasset("infiniteyield/assets/close.png")
	ExitImage.ZIndex = 10

	Popup:TweenPosition(UDim2.new(0.5, -180, 0, 150), "InOut", "Quart", 0.5, true, nil)

	Exit.MouseButton1Click:Connect(function()
		Popup:TweenPosition(UDim2.new(0.5, -180, 0, -500), "InOut", "Quart", 0.5, true, nil)
		task.wait(0.6)
		Popup:Destroy()
	end)
end

local loadedEventData = nil
local jsonAttempts = 0
function saves()
	if writefileExploit() and readfileExploit() and jsonAttempts < 10 then
		local readSuccess, out = readfile("IY_FE.iy", true)
		if readSuccess then
			if out ~= nil and tostring(out):gsub("%s", "") ~= "" then
				local success, response = pcall(function()
					local json = HttpService:JSONDecode(out)
					if vtype(json.prefix, "string") then prefix = json.prefix else prefix = ';' end
					if vtype(json.StayOpen, "boolean") then StayOpen = json.StayOpen else StayOpen = false end
					if vtype(json.guiScale, "number") then guiScale = json.guiScale else guiScale = defaultGuiScale end
					if vtype(json.keepIY, "boolean") then KeepInfYield = json.keepIY else KeepInfYield = true end
					if vtype(json.espTransparency, "number") then espTransparency = json.espTransparency else espTransparency = 0.3 end
					if vtype(json.logsEnabled, "boolean") then logsEnabled = json.logsEnabled else logsEnabled = false end
					if vtype(json.jLogsEnabled, "boolean") then jLogsEnabled = json.jLogsEnabled else jLogsEnabled = false end
					if vtype(json.logsWebhook, "string") then logsWebhook = json.logsWebhook else logsWebhook = nil end
					if vtype(json.aliases, "table") then aliases = json.aliases else aliases = {} end
					if vtype(json.binds, "table") then binds = json.binds else binds = {} end
					if vtype(json.spawnCmds, "table") then spawnCmds = json.spawnCmds end
					if vtype(json.WayPoints, "table") then AllWaypoints = json.WayPoints else WayPoints = {} AllWaypoints = {} end
					if vtype(json.PluginsTable, "table") then PluginsTable = json.PluginsTable else PluginsTable = {} end
					if vtype(json.currentShade1, "table") then currentShade1 = Color3.new(json.currentShade1[1],json.currentShade1[2],json.currentShade1[3]) end
					if vtype(json.currentShade2, "table") then currentShade2 = Color3.new(json.currentShade2[1],json.currentShade2[2],json.currentShade2[3]) end
					if vtype(json.currentShade3, "table") then currentShade3 = Color3.new(json.currentShade3[1],json.currentShade3[2],json.currentShade3[3]) end
					if vtype(json.currentText1, "table") then currentText1 = Color3.new(json.currentText1[1],json.currentText1[2],json.currentText1[3]) end
					if vtype(json.currentText2, "table") then currentText2 = Color3.new(json.currentText2[1],json.currentText2[2],json.currentText2[3]) end
					if vtype(json.currentScroll, "table") then currentScroll = Color3.new(json.currentScroll[1],json.currentScroll[2],json.currentScroll[3]) end
					if vtype(json.eventBinds, "string") then loadedEventData = json.eventBinds end
				end)
				if not success then
					jsonAttempts = jsonAttempts + 1
					warn("Save Json Error:", response)
					warn("Overwriting Save File")
					writefile("IY_FE.iy", defaults, true)
					wait()
					saves()
				end
			else
				writefile("IY_FE.iy", defaults, true)
				wait()
				local dReadSuccess, dOut = readfile("IY_FE.iy", true)
				if dReadSuccess and dOut ~= nil and tostring(dOut):gsub("%s", "") ~= "" then
					saves()
				else
					nosaves = true
					useFactorySettings()
					createPopup("File Error", "There was a problem writing a save file to your PC.\n\nPlease contact the developer/support team for your exploit and tell them writefile/readfile is not working.\n\nYour settings, keybinds, waypoints, and aliases will not save if you continue.\n\nThings to try:\n> Make sure a 'workspace' folder is located in the same folder as your exploit\n> If your exploit is inside of a zip/rar file, extract it.\n> Rejoin the game and try again or restart your PC and try again.")
				end
			end
		else
			writefile("IY_FE.iy", defaults, true)
			wait()
			local dReadSuccess, dOut = readfile("IY_FE.iy", true)
			if dReadSuccess and dOut ~= nil and tostring(dOut):gsub("%s", "") ~= "" then
				saves()
			else
				nosaves = true
				useFactorySettings()
				createPopup("File Error", "There was a problem writing a save file to your PC.\n\nPlease contact the developer/support team for your exploit and tell them writefile/readfile is not working.\n\nYour settings, keybinds, waypoints, and aliases will not save if you continue.\n\nThings to try:\n> Make sure a 'workspace' folder is located in the same folder as your exploit\n> If your exploit is inside of a zip/rar file, extract it.\n> Rejoin the game and try again or restart your PC and try again.")
			end
		end
	else
		if jsonAttempts >= 10 then
			nosaves = true
			useFactorySettings()
			createPopup("File Error", "Sorry, we have attempted to parse your save file, but it is unreadable!\n\nInfinite Yield is now using factory settings until your exploit's file system works.\n\nYour save file has not been deleted.")
		else
			nosaves = true
			useFactorySettings()
		end
	end
end

saves()

function updatesaves()
	if nosaves == false and writefileExploit() then
		local update = {
			prefix = prefix;
			StayOpen = StayOpen;
			guiScale = guiScale;
			keepIY = KeepInfYield;
			espTransparency = espTransparency;
			logsEnabled = logsEnabled;
			jLogsEnabled = jLogsEnabled;
			logsWebhook = logsWebhook;
			aliases = aliases;
			binds = binds or {};
			WayPoints = AllWaypoints;
			PluginsTable = PluginsTable;
			currentShade1 = {currentShade1.R,currentShade1.G,currentShade1.B};
			currentShade2 = {currentShade2.R,currentShade2.G,currentShade2.B};
			currentShade3 = {currentShade3.R,currentShade3.G,currentShade3.B};
			currentText1 = {currentText1.R,currentText1.G,currentText1.B};
			currentText2 = {currentText2.R,currentText2.G,currentText2.B};
			currentScroll = {currentScroll.R,currentScroll.G,currentScroll.B};
			eventBinds = eventEditor.SaveData()
		}
		writefileCooldown("IY_FE.iy", HttpService:JSONEncode(update))
	end
end

eventEditor.SetOnEdited(updatesaves)

pWayPoints = {}
WayPoints = {}

if #AllWaypoints > 0 then
	for i = 1, #AllWaypoints do
		if not AllWaypoints[i].GAME or AllWaypoints[i].GAME == PlaceId then
			WayPoints[#WayPoints + 1] = {NAME = AllWaypoints[i].NAME, COORD = {AllWaypoints[i].COORD[1], AllWaypoints[i].COORD[2], AllWaypoints[i].COORD[3]}, GAME = AllWaypoints[i].GAME}
		end
	end
end

if type(binds) ~= "table" then binds = {} end

if type(PluginsTable) == "table" then
	for i = #PluginsTable, 1, -1 do
		if string.sub(PluginsTable[i], -3) ~= ".iy" then
			table.remove(PluginsTable, i)
		end
	end
end

function Time()
	local HOUR = math.floor((tick() % 86400) / 3600)
	local MINUTE = math.floor((tick() % 3600) / 60)
	local SECOND = math.floor(tick() % 60)
	local AP = HOUR > 11 and 'PM' or 'AM'
	HOUR = (HOUR % 12 == 0 and 12 or HOUR % 12)
	HOUR = HOUR < 10 and '0' .. HOUR or HOUR
	MINUTE = MINUTE < 10 and '0' .. MINUTE or MINUTE
	SECOND = SECOND < 10 and '0' .. SECOND or SECOND
	return HOUR .. ':' .. MINUTE .. ':' .. SECOND .. ' ' .. AP
end

PrefixBox.Text = prefix
local SettingsOpen = false
local isHidden = false

if StayOpen == false then
	On.BackgroundTransparency = 1
else
	On.BackgroundTransparency = 0
end

if logsEnabled then
	Toggle.Text = 'Enabled'
else
	Toggle.Text = 'Disabled'
end

if jLogsEnabled then
	Toggle_2.Text = 'Enabled'
else
	Toggle_2.Text = 'Disabled'
end

function maximizeHolder()
	if StayOpen == false then
		Holder:TweenPosition(UDim2.new(1, Holder.Position.X.Offset, 1, -220), "InOut", "Quart", 0.2, true, nil)
	end
end

minimizeNum = -20
function minimizeHolder()
	if StayOpen == false then
		Holder:TweenPosition(UDim2.new(1, Holder.Position.X.Offset, 1, minimizeNum), "InOut", "Quart", 0.5, true, nil)
	end
end

function cmdbarHolder()
	if StayOpen == false then
		Holder:TweenPosition(UDim2.new(1, Holder.Position.X.Offset, 1, -45), "InOut", "Quart", 0.5, true, nil)
	end
end

pinNotification = nil
local notifyCount = 0
function notify(text,text2,length)
	task.spawn(function()
		local LnotifyCount = notifyCount+1
		local notificationPinned = false
		notifyCount = notifyCount+1
		if pinNotification then pinNotification:Disconnect() end
		pinNotification = PinButton.MouseButton1Click:Connect(function()
			task.spawn(function()
				pinNotification:Disconnect()
				notificationPinned = true
				Title_2.BackgroundTransparency = 1
				wait(0.5)
				Title_2.BackgroundTransparency = 0
			end)
		end)
		Notification:TweenPosition(UDim2.new(1, Notification.Position.X.Offset, 1, 0), "InOut", "Quart", 0.5, true, nil)
		wait(0.6)
		local closepressed = false
		if text2 then
			Title_2.Text = text
			Text_2.Text = text2
		else
			Title_2.Text = 'Notification'
			Text_2.Text = text
		end
		Notification:TweenPosition(UDim2.new(1, Notification.Position.X.Offset, 1, -100), "InOut", "Quart", 0.5, true, nil)
		CloseButton.MouseButton1Click:Connect(function()
			Notification:TweenPosition(UDim2.new(1, Notification.Position.X.Offset, 1, 0), "InOut", "Quart", 0.5, true, nil)
			closepressed = true
			pinNotification:Disconnect()
		end)
		if length and isNumber(length) then
			wait(length)
		else
			wait(10)
		end
		if LnotifyCount == notifyCount then
			if closepressed == false and notificationPinned == false then
				pinNotification:Disconnect()
				Notification:TweenPosition(UDim2.new(1, Notification.Position.X.Offset, 1, 0), "InOut", "Quart", 0.5, true, nil)
			end
			notifyCount = 0
		end
	end)
end

local lastMessage = nil
local lastLabel = nil
local dupeCount = 1
function CreateLabel(Name, Text)
	if lastMessage == Name..Text then
		dupeCount = dupeCount+1
		lastLabel.Text = Time()..' - ['..Name..']: '..Text..' (x'..dupeCount..')'
	else
		if dupeCount > 1 then dupeCount = 1 end
		if #scroll_2:GetChildren() >= 2546 then
			scroll_2:ClearAllChildren()
		end
		local alls = 0
		for i,v in pairs(scroll_2:GetChildren()) do
			if v then
				alls = v.Size.Y.Offset + alls
			end
			if not v then
				alls = 0
			end
		end
		local tl = Instance.new('TextLabel')
		lastMessage = Name..Text
		lastLabel = tl
		tl.Name = Name
		tl.Parent = scroll_2
		tl.ZIndex = 10
		tl.RichText = true
		tl.Text = Time().." - ["..Name.."]: "..Text
		tl.Text = tl.ContentText
		tl.Size = UDim2.new(0,322,0,84)
		tl.BackgroundTransparency = 1
		tl.BorderSizePixel = 0
		tl.Font = "SourceSans"
		tl.Position = UDim2.new(-1,0,0,alls)
		tl.TextTransparency = 1
		tl.TextScaled = false
		tl.TextSize = 14
		tl.TextWrapped = true
		tl.TextXAlignment = "Left"
		tl.TextYAlignment = "Top"
		tl.TextColor3 = currentText1
		tl.Size = UDim2.new(0,322,0,tl.TextBounds.Y)
		table.insert(text1,tl)
		scroll_2.CanvasSize = UDim2.new(0,0,0,alls+tl.TextBounds.Y)
		scroll_2.CanvasPosition = Vector2.new(0,scroll_2.CanvasPosition.Y+tl.TextBounds.Y)
		tl:TweenPosition(UDim2.new(0,3,0,alls), 'In', 'Quint', 0.5)
		TweenService:Create(tl, TweenInfo.new(1.25, Enum.EasingStyle.Linear), { TextTransparency = 0 }):Play()
	end
end

function CreateJoinLabel(player, userId)
    if #scroll_3:GetChildren() >= 2546 then
        scroll_3:ClearAllChildren()
    end
    local infoFrame = Instance.new("Frame")
    local info1 = Instance.new("TextLabel")
    local info2 = Instance.new("TextLabel")
    local ImageLabel_3 = Instance.new("ImageLabel")
    infoFrame.Name = randomString()
    infoFrame.Parent = scroll_3
    infoFrame.BackgroundColor3 = Color3.new(1, 1, 1)
    infoFrame.BackgroundTransparency = 1
    infoFrame.BorderColor3 = Color3.new(0.105882, 0.164706, 0.207843)
    infoFrame.Size = UDim2.new(1, 0, 0, 50)
    info1.Name = randomString()
    info1.Parent = infoFrame
    info1.BackgroundTransparency = 1
    info1.BorderSizePixel = 0
    info1.Position = UDim2.new(0, 45, 0, 0)
    info1.Size = UDim2.new(0, 135, 1, 0)
    info1.ZIndex = 10
    info1.Font = Enum.Font.SourceSans
    info1.FontSize = Enum.FontSize.Size14
    info1.Text = "Username: " .. player.Name .. "\nJoined Server: " .. Time()
    info1.TextColor3 = Color3.new(1, 1, 1)
    info1.TextWrapped = true
    info1.TextXAlignment = Enum.TextXAlignment.Left
    info2.Name = randomString()
    info2.Parent = infoFrame
    info2.BackgroundTransparency = 1
    info2.BorderSizePixel = 0
    info2.Position = UDim2.new(0, 185, 0, 0)
    info2.Size = UDim2.new(0, 140, 1, -5)
    info2.ZIndex = 10
    info2.Font = Enum.Font.SourceSans
    info2.FontSize = Enum.FontSize.Size14
    info2.Text = "User ID: " .. userId .. "\nAccount Age: " .. player.AccountAge .. "\nJoined Roblox: Loading..."
    info2.TextColor3 = Color3.new(1, 1, 1)
    info2.TextWrapped = true
    info2.TextXAlignment = Enum.TextXAlignment.Left
    info2.TextYAlignment = Enum.TextYAlignment.Center
    ImageLabel_3.Parent = infoFrame
    ImageLabel_3.BackgroundTransparency = 1
    ImageLabel_3.BorderSizePixel = 0
    ImageLabel_3.Size = UDim2.new(0, 45, 1, 0)
    ImageLabel_3.Image = Players:GetUserThumbnailAsync(userId, Enum.ThumbnailType.AvatarThumbnail, Enum.ThumbnailSize.Size420x420)
    scroll_3.CanvasSize = UDim2.new(0, 0, 0, listlayout.AbsoluteContentSize.Y)
    scroll_3.CanvasPosition = Vector2.new(0, scroll_2.CanvasPosition.Y + infoFrame.AbsoluteSize.Y)
    local date = os.date("!%Y-%m-%d", os.time() - (player.AccountAge * 86400))
    local splitDates = string.split(date, "-")
    info2.Text = string.gsub(info2.Text, "Loading...", splitDates[2] .. "/" .. splitDates[3] .. "/" .. splitDates[1])
end

IYMouse.KeyDown:Connect(function(Key)
	if (Key==prefix) and not LY_CODEX_UI_ACTIVE then
		RunService.RenderStepped:Wait()
		Cmdbar:CaptureFocus()
		maximizeHolder()
	end
end)

local lastMinimizeReq = 0
Holder.MouseEnter:Connect(function()
	lastMinimizeReq = 0
	maximizeHolder()
end)

Holder.MouseLeave:Connect(function()
	if not Cmdbar:IsFocused() then
		local reqTime = tick()
		lastMinimizeReq = reqTime
		wait(1)
		if lastMinimizeReq ~= reqTime then return end
		if not Cmdbar:IsFocused() then
			minimizeHolder()
		end
	end
end)

function updateColors(color,ctype)
	if ctype == shade1 then
		for i,v in pairs(shade1) do
			v.BackgroundColor3 = color
		end
		currentShade1 = color
	elseif ctype == shade2 then
		for i,v in pairs(shade2) do
			v.BackgroundColor3 = color
		end
		currentShade2 = color
	elseif ctype == shade3 then
		for i,v in pairs(shade3) do
			v.BackgroundColor3 = color
		end
		currentShade3 = color
	elseif ctype == text1 then
		for i,v in pairs(text1) do
			v.TextColor3 = color
			if v:IsA("TextBox") then
				v.PlaceholderColor3 = color	
			end
		end
		currentText1 = color
	elseif ctype == text2 then
		for i,v in pairs(text2) do
			v.TextColor3 = color
		end
		currentText2 = color
	elseif ctype == scroll then
		for i,v in pairs(scroll) do
			v.ScrollBarImageColor3 = color
		end
		currentScroll = color
	end
end

local colorpickerOpen = false
ColorsButton.MouseButton1Click:Connect(function()
	cache_currentShade1 = currentShade1
	cache_currentShade2 = currentShade2
	cache_currentShade3 = currentShade3
	cache_currentText1 = currentText1
	cache_currentText2 = currentText2
	cache_currentScroll = currentScroll
	if not colorpickerOpen then
		colorpickerOpen = true
		picker = game:GetObjects("rbxassetid://4908465318")[1]
		picker.Name = randomString()
		picker.Parent = ScaledHolder

		local ColorPicker do
			ColorPicker = {}

			ColorPicker.new = function()
				local newMt = setmetatable({},{})

				local pickerGui = picker.ColorPicker
				local pickerTopBar = pickerGui.TopBar
				local pickerExit = pickerTopBar.Exit
				local pickerFrame = pickerGui.Content
				local colorSpace = pickerFrame.ColorSpaceFrame.ColorSpace
				local colorStrip = pickerFrame.ColorStrip
				local previewFrame = pickerFrame.Preview
				local basicColorsFrame = pickerFrame.BasicColors
				local customColorsFrame = pickerFrame.CustomColors
				local defaultButton = pickerFrame.Default
				local cancelButton = pickerFrame.Cancel
				local shade1Button = pickerFrame.Shade1
				local shade2Button = pickerFrame.Shade2
				local shade3Button = pickerFrame.Shade3
				local text1Button = pickerFrame.Text1
				local text2Button = pickerFrame.Text2
				local scrollButton = pickerFrame.Scroll

				local colorScope = colorSpace.Scope
				local colorArrow = pickerFrame.ArrowFrame.Arrow

				local hueInput = pickerFrame.Hue.Input
				local satInput = pickerFrame.Sat.Input
				local valInput = pickerFrame.Val.Input

				local redInput = pickerFrame.Red.Input
				local greenInput = pickerFrame.Green.Input
				local blueInput = pickerFrame.Blue.Input

				local mouse = IYMouse

				local hue,sat,val = 0,0,1
				local red,green,blue = 1,1,1
				local chosenColor = Color3.new(0,0,0)

				local basicColors = {Color3.new(0,0,0),Color3.new(0.66666668653488,0,0),Color3.new(0,0.33333334326744,0),Color3.new(0.66666668653488,0.33333334326744,0),Color3.new(0,0.66666668653488,0),Color3.new(0.66666668653488,0.66666668653488,0),Color3.new(0,1,0),Color3.new(0.66666668653488,1,0),Color3.new(0,0,0.49803924560547),Color3.new(0.66666668653488,0,0.49803924560547),Color3.new(0,0.33333334326744,0.49803924560547),Color3.new(0.66666668653488,0.33333334326744,0.49803924560547),Color3.new(0,0.66666668653488,0.49803924560547),Color3.new(0.66666668653488,0.66666668653488,0.49803924560547),Color3.new(0,1,0.49803924560547),Color3.new(0.66666668653488,1,0.49803924560547),Color3.new(0,0,1),Color3.new(0.66666668653488,0,1),Color3.new(0,0.33333334326744,1),Color3.new(0.66666668653488,0.33333334326744,1),Color3.new(0,0.66666668653488,1),Color3.new(0.66666668653488,0.66666668653488,1),Color3.new(0,1,1),Color3.new(0.66666668653488,1,1),Color3.new(0.33333334326744,0,0),Color3.new(1,0,0),Color3.new(0.33333334326744,0.33333334326744,0),Color3.new(1,0.33333334326744,0),Color3.new(0.33333334326744,0.66666668653488,0),Color3.new(1,0.66666668653488,0),Color3.new(0.33333334326744,1,0),Color3.new(1,1,0),Color3.new(0.33333334326744,0,0.49803924560547),Color3.new(1,0,0.49803924560547),Color3.new(0.33333334326744,0.33333334326744,0.49803924560547),Color3.new(1,0.33333334326744,0.49803924560547),Color3.new(0.33333334326744,0.66666668653488,0.49803924560547),Color3.new(1,0.66666668653488,0.49803924560547),Color3.new(0.33333334326744,1,0.49803924560547),Color3.new(1,1,0.49803924560547),Color3.new(0.33333334326744,0,1),Color3.new(1,0,1),Color3.new(0.33333334326744,0.33333334326744,1),Color3.new(1,0.33333334326744,1),Color3.new(0.33333334326744,0.66666668653488,1),Color3.new(1,0.66666668653488,1),Color3.new(0.33333334326744,1,1),Color3.new(1,1,1)}
				local customColors = {}

				dragGUI(picker)

				local function updateColor(noupdate)
					local relativeX,relativeY,relativeStripY = 219 - hue*219, 199 - sat*199, 199 - val*199
					local hsvColor = Color3.fromHSV(hue,sat,val)

					if noupdate == 2 or not noupdate then
						hueInput.Text = tostring(math.ceil(359*hue))
						satInput.Text = tostring(math.ceil(255*sat))
						valInput.Text = tostring(math.floor(255*val))
					end
					if noupdate == 1 or not noupdate then
						redInput.Text = tostring(math.floor(255*red))
						greenInput.Text = tostring(math.floor(255*green))
						blueInput.Text = tostring(math.floor(255*blue))
					end

					chosenColor = Color3.new(red,green,blue)

					colorScope.Position = UDim2.new(0,relativeX-9,0,relativeY-9)
					colorStrip.ImageColor3 = Color3.fromHSV(hue,sat,1)
					colorArrow.Position = UDim2.new(0,-2,0,relativeStripY-4)
					previewFrame.BackgroundColor3 = chosenColor

					newMt.Color = chosenColor
					if newMt.Changed then newMt:Changed(chosenColor) end
				end

				local function colorSpaceInput()
					local relativeX = mouse.X - colorSpace.AbsolutePosition.X
					local relativeY = mouse.Y - colorSpace.AbsolutePosition.Y

					if relativeX < 0 then relativeX = 0 elseif relativeX > 219 then relativeX = 219 end
					if relativeY < 0 then relativeY = 0 elseif relativeY > 199 then relativeY = 199 end

					hue = (219 - relativeX)/219
					sat = (199 - relativeY)/199

					local hsvColor = Color3.fromHSV(hue,sat,val)
					red,green,blue = hsvColor.r,hsvColor.g,hsvColor.b

					updateColor()
				end

				local function colorStripInput()
					local relativeY = mouse.Y - colorStrip.AbsolutePosition.Y

					if relativeY < 0 then relativeY = 0 elseif relativeY > 199 then relativeY = 199 end	

					val = (199 - relativeY)/199

					local hsvColor = Color3.fromHSV(hue,sat,val)
					red,green,blue = hsvColor.r,hsvColor.g,hsvColor.b

					updateColor()
				end

				local function hookButtons(frame,func)
					frame.ArrowFrame.Up.InputBegan:Connect(function(input)
						if input.UserInputType == Enum.UserInputType.MouseMovement then
							frame.ArrowFrame.Up.BackgroundTransparency = 0.5
						elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
							local releaseEvent,runEvent

							local startTime = tick()
							local pressing = true
							local startNum = tonumber(frame.Text)

							if not startNum then return end

							releaseEvent = UserInputService.InputEnded:Connect(function(input)
								if input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
								releaseEvent:Disconnect()
								pressing = false
							end)

							startNum = startNum + 1
							func(startNum)
							while pressing do
								if tick()-startTime > 0.3 then
									startNum = startNum + 1
									func(startNum)
								end
								wait(0.1)
							end
						end
					end)

					frame.ArrowFrame.Up.InputEnded:Connect(function(input)
						if input.UserInputType == Enum.UserInputType.MouseMovement then
							frame.ArrowFrame.Up.BackgroundTransparency = 1
						end
					end)

					frame.ArrowFrame.Down.InputBegan:Connect(function(input)
						if input.UserInputType == Enum.UserInputType.MouseMovement then
							frame.ArrowFrame.Down.BackgroundTransparency = 0.5
						elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
							local releaseEvent,runEvent

							local startTime = tick()
							local pressing = true
							local startNum = tonumber(frame.Text)

							if not startNum then return end

							releaseEvent = UserInputService.InputEnded:Connect(function(input)
								if input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
								releaseEvent:Disconnect()
								pressing = false
							end)

							startNum = startNum - 1
							func(startNum)
							while pressing do
								if tick()-startTime > 0.3 then
									startNum = startNum - 1
									func(startNum)
								end
								wait(0.1)
							end
						end
					end)

					frame.ArrowFrame.Down.InputEnded:Connect(function(input)
						if input.UserInputType == Enum.UserInputType.MouseMovement then
							frame.ArrowFrame.Down.BackgroundTransparency = 1
						end
					end)
				end

				colorSpace.InputBegan:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseButton1 then
						local releaseEvent,mouseEvent

						releaseEvent = UserInputService.InputEnded:Connect(function(input)
							if input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
							releaseEvent:Disconnect()
							mouseEvent:Disconnect()
						end)

						mouseEvent = UserInputService.InputChanged:Connect(function(input)
							if input.UserInputType == Enum.UserInputType.MouseMovement then
								colorSpaceInput()
							end
						end)

						colorSpaceInput()
					end
				end)

				colorStrip.InputBegan:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseButton1 then
						local releaseEvent,mouseEvent

						releaseEvent = UserInputService.InputEnded:Connect(function(input)
							if input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
							releaseEvent:Disconnect()
							mouseEvent:Disconnect()
						end)

						mouseEvent = UserInputService.InputChanged:Connect(function(input)
							if input.UserInputType == Enum.UserInputType.MouseMovement then
								colorStripInput()
							end
						end)

						colorStripInput()
					end
				end)

				local function updateHue(str)
					local num = tonumber(str)
					if num then
						hue = math.clamp(math.floor(num),0,359)/359
						local hsvColor = Color3.fromHSV(hue,sat,val)
						red,green,blue = hsvColor.r,hsvColor.g,hsvColor.b
						hueInput.Text = tostring(hue*359)
						updateColor(1)
					end
				end
				hueInput.FocusLost:Connect(function() updateHue(hueInput.Text) end) hookButtons(hueInput,updateHue)

				local function updateSat(str)
					local num = tonumber(str)
					if num then
						sat = math.clamp(math.floor(num),0,255)/255
						local hsvColor = Color3.fromHSV(hue,sat,val)
						red,green,blue = hsvColor.r,hsvColor.g,hsvColor.b
						satInput.Text = tostring(sat*255)
						updateColor(1)
					end
				end
				satInput.FocusLost:Connect(function() updateSat(satInput.Text) end) hookButtons(satInput,updateSat)

				local function updateVal(str)
					local num = tonumber(str)
					if num then
						val = math.clamp(math.floor(num),0,255)/255
						local hsvColor = Color3.fromHSV(hue,sat,val)
						red,green,blue = hsvColor.r,hsvColor.g,hsvColor.b
						valInput.Text = tostring(val*255)
						updateColor(1)
					end
				end
				valInput.FocusLost:Connect(function() updateVal(valInput.Text) end) hookButtons(valInput,updateVal)

				local function updateRed(str)
					local num = tonumber(str)
					if num then
						red = math.clamp(math.floor(num),0,255)/255
						local newColor = Color3.new(red,green,blue)
						hue,sat,val = Color3.toHSV(newColor)
						redInput.Text = tostring(red*255)
						updateColor(2)
					end
				end
				redInput.FocusLost:Connect(function() updateRed(redInput.Text) end) hookButtons(redInput,updateRed)

				local function updateGreen(str)
					local num = tonumber(str)
					if num then
						green = math.clamp(math.floor(num),0,255)/255
						local newColor = Color3.new(red,green,blue)
						hue,sat,val = Color3.toHSV(newColor)
						greenInput.Text = tostring(green*255)
						updateColor(2)
					end
				end
				greenInput.FocusLost:Connect(function() updateGreen(greenInput.Text) end) hookButtons(greenInput,updateGreen)

				local function updateBlue(str)
					local num = tonumber(str)
					if num then
						blue = math.clamp(math.floor(num),0,255)/255
						local newColor = Color3.new(red,green,blue)
						hue,sat,val = Color3.toHSV(newColor)
						blueInput.Text = tostring(blue*255)
						updateColor(2)
					end
				end
				blueInput.FocusLost:Connect(function() updateBlue(blueInput.Text) end) hookButtons(blueInput,updateBlue)

				local colorChoice = Instance.new("TextButton")
				colorChoice.Name = "Choice"
				colorChoice.Size = UDim2.new(0,25,0,18)
				colorChoice.BorderColor3 = Color3.new(96/255,96/255,96/255)
				colorChoice.Text = ""
				colorChoice.AutoButtonColor = false
				colorChoice.ZIndex = 10

				local row = 0
				local column = 0
				for i,v in pairs(basicColors) do
					local newColor = colorChoice:Clone()
					newColor.BackgroundColor3 = v
					newColor.Position = UDim2.new(0,1 + 30*column,0,21 + 23*row)

					newColor.MouseButton1Click:Connect(function()
						red,green,blue = v.r,v.g,v.b
						local newColor = Color3.new(red,green,blue)
						hue,sat,val = Color3.toHSV(newColor)
						updateColor()
					end)	

					newColor.Parent = basicColorsFrame
					column = column + 1
					if column == 6 then row = row + 1 column = 0 end
				end

				row = 0
				column = 0
				for i = 1,12 do
					local color = customColors[i] or Color3.new(0,0,0)
					local newColor = colorChoice:Clone()
					newColor.BackgroundColor3 = color
					newColor.Position = UDim2.new(0,1 + 30*column,0,20 + 23*row)

					newColor.MouseButton1Click:Connect(function()
						local curColor = customColors[i] or Color3.new(0,0,0)
						red,green,blue = curColor.r,curColor.g,curColor.b
						hue,sat,val = Color3.toHSV(curColor)
						updateColor()
					end)

					newColor.MouseButton2Click:Connect(function()
						customColors[i] = chosenColor
						newColor.BackgroundColor3 = chosenColor
					end)

					newColor.Parent = customColorsFrame
					column = column + 1
					if column == 6 then row = row + 1 column = 0 end
				end

				shade1Button.MouseButton1Click:Connect(function() if newMt.Confirm then newMt:Confirm(chosenColor,shade1) end end)
				shade1Button.InputBegan:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseMovement then shade1Button.BackgroundTransparency = 0.4 end end)
				shade1Button.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseMovement then shade1Button.BackgroundTransparency = 0 end end)

				shade2Button.MouseButton1Click:Connect(function() if newMt.Confirm then newMt:Confirm(chosenColor,shade2) end end)
				shade2Button.InputBegan:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseMovement then shade2Button.BackgroundTransparency = 0.4 end end)
				shade2Button.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseMovement then shade2Button.BackgroundTransparency = 0 end end)

				shade3Button.MouseButton1Click:Connect(function() if newMt.Confirm then newMt:Confirm(chosenColor,shade3) end end)
				shade3Button.InputBegan:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseMovement then shade3Button.BackgroundTransparency = 0.4 end end)
				shade3Button.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseMovement then shade3Button.BackgroundTransparency = 0 end end)

				text1Button.MouseButton1Click:Connect(function() if newMt.Confirm then newMt:Confirm(chosenColor,text1) end end)
				text1Button.InputBegan:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseMovement then text1Button.BackgroundTransparency = 0.4 end end)
				text1Button.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseMovement then text1Button.BackgroundTransparency = 0 end end)

				text2Button.MouseButton1Click:Connect(function() if newMt.Confirm then newMt:Confirm(chosenColor,text2) end end)
				text2Button.InputBegan:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseMovement then text2Button.BackgroundTransparency = 0.4 end end)
				text2Button.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseMovement then text2Button.BackgroundTransparency = 0 end end)

				scrollButton.MouseButton1Click:Connect(function() if newMt.Confirm then newMt:Confirm(chosenColor,scroll) end end)
				scrollButton.InputBegan:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseMovement then scrollButton.BackgroundTransparency = 0.4 end end)
				scrollButton.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseMovement then scrollButton.BackgroundTransparency = 0 end end)

				cancelButton.MouseButton1Click:Connect(function() if newMt.Cancel then newMt:Cancel() end end)
				cancelButton.InputBegan:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseMovement then cancelButton.BackgroundTransparency = 0.4 end end)
				cancelButton.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseMovement then cancelButton.BackgroundTransparency = 0 end end)

				defaultButton.MouseButton1Click:Connect(function() if newMt.Default then newMt:Default() end end)
				defaultButton.InputBegan:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseMovement then defaultButton.BackgroundTransparency = 0.4 end end)
				defaultButton.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseMovement then defaultButton.BackgroundTransparency = 0 end end)

				pickerExit.MouseButton1Click:Connect(function()
					picker:TweenPosition(UDim2.new(0.5, -219, 0, -500), "InOut", "Quart", 0.5, true, nil)
				end)

				updateColor()

				newMt.SetColor = function(self,color)
					red,green,blue = color.r,color.g,color.b
					hue,sat,val = Color3.toHSV(color)
					updateColor()
				end

				return newMt
			end
		end

		picker:TweenPosition(UDim2.new(0.5, -219, 0, 100), "InOut", "Quart", 0.5, true, nil)

		local Npicker = ColorPicker.new()
		Npicker.Confirm = function(self,color,ctype) updateColors(color,ctype) wait() updatesaves() end
		Npicker.Cancel = function(self)
			updateColors(cache_currentShade1,shade1)
			updateColors(cache_currentShade2,shade2)
			updateColors(cache_currentShade3,shade3)
			updateColors(cache_currentText1,text1)
			updateColors(cache_currentText2,text2)
			updateColors(cache_currentScroll,scroll)
			wait()
			updatesaves()
		end
		Npicker.Default = function(self)
			updateColors(Color3.fromRGB(36, 36, 37),shade1)
			updateColors(Color3.fromRGB(46, 46, 47),shade2)
			updateColors(Color3.fromRGB(78, 78, 79),shade3)
			updateColors(Color3.new(1, 1, 1),text1)
			updateColors(Color3.new(0, 0, 0),text2)
			updateColors(Color3.fromRGB(78,78,79),scroll)
			wait()
			updatesaves()
		end
	else
		picker:TweenPosition(UDim2.new(0.5, -219, 0, 100), "InOut", "Quart", 0.5, true, nil)
	end
end)


SettingsButton.MouseButton1Click:Connect(function()
	if SettingsOpen == false then SettingsOpen = true
		Settings:TweenPosition(UDim2.new(0, 0, 0, 45), "InOut", "Quart", 0.5, true, nil)
		CMDsF.Visible = false
	else SettingsOpen = false
		CMDsF.Visible = true
		Settings:TweenPosition(UDim2.new(0, 0, 0, 220), "InOut", "Quart", 0.5, true, nil)
	end
end)

On.MouseButton1Click:Connect(function()
	if isHidden == false then
		if StayOpen == false then
			StayOpen = true
			On.BackgroundTransparency = 0
		else
			StayOpen = false
			On.BackgroundTransparency = 1
		end
		updatesaves()
	end
end)

Clear.MouseButton1Down:Connect(function()
	for _, child in pairs(scroll_2:GetChildren()) do
		child:Destroy()
	end
	scroll_2.CanvasSize = UDim2.new(0, 0, 0, 10)
end)

Clear_2.MouseButton1Down:Connect(function()
	for _, child in pairs(scroll_3:GetChildren()) do
		child:Destroy()
	end
	scroll_3.CanvasSize = UDim2.new(0, 0, 0, 10)
end)

Toggle.MouseButton1Down:Connect(function()
	if logsEnabled then
		logsEnabled = false
		Toggle.Text = 'Disabled'
		updatesaves()
	else
		logsEnabled = true
		Toggle.Text = 'Enabled'
		updatesaves()
	end
end)

Toggle_2.MouseButton1Down:Connect(function()
	if jLogsEnabled then
		jLogsEnabled = false
		Toggle_2.Text = 'Disabled'
		updatesaves()
	else
		jLogsEnabled = true
		Toggle_2.Text = 'Enabled'
		updatesaves()
	end
end)

selectChat.MouseButton1Down:Connect(function()
	join.Visible = false
	chat.Visible = true
	table.remove(shade3,table.find(shade3,selectChat))
	table.remove(shade2,table.find(shade2,selectJoin))
	table.insert(shade2,selectChat)
	table.insert(shade3,selectJoin)
	selectJoin.BackgroundColor3 = currentShade3
	selectChat.BackgroundColor3 = currentShade2
end)

selectJoin.MouseButton1Down:Connect(function()
	chat.Visible = false
	join.Visible = true	
	table.remove(shade3,table.find(shade3,selectJoin))
	table.remove(shade2,table.find(shade2,selectChat))
	table.insert(shade2,selectJoin)
	table.insert(shade3,selectChat)
	selectChat.BackgroundColor3 = currentShade3
	selectJoin.BackgroundColor3 = currentShade2
end)

if not writefileExploit() then
	notify("Saves", "Your exploit does not support read/write file. Your settings will not save.")
end

avatarcache = {}
function sendChatWebhook(player, message)
	if httprequest and vtype(logsWebhook, "string") then
		local id = player.UserId
		local avatar = avatarcache[id]
		if not avatar then
			local d = HttpService:JSONDecode(httprequest({
				Url = "https://thumbnails.roblox.com/v1/users/avatar-headshot?userIds=" .. id .. "&size=420x420&format=Png&isCircular=false",
				Method = "GET"
			}).Body)["data"]
			avatar = d and d[1].state == "Completed" and d[1].imageUrl or "https://raw.githubusercontent.com/infyiff/backup/refs/heads/main/assets/plain.png"
			avatarcache[id] = avatar
		end
		local log = HttpService:JSONEncode({
			content = message,
			avatar_url = avatar,
			username = formatUsername(player),
			allowed_mentions = {parse = {}}
		})
		httprequest({
			Url = logsWebhook,
			Method = "POST",
			Headers = {["Content-Type"] = "application/json"},
			Body = log
		})
	end
end

ChatLog = function(player)
	player.Chatted:Connect(function(message)
		if logsEnabled == true then
			CreateLabel(player.Name, message)
			sendChatWebhook(player, message)
		end
	end)
end

JoinLog = function(plr)
	if jLogsEnabled == true then
		CreateJoinLabel(plr,plr.UserId)
	end
end

CleanFileName = function(name)
	return tostring(name):gsub("[*\\?:<>|]+", ""):sub(1, 175)
end

SaveChatlogs.MouseButton1Down:Connect(function()
	if writefileExploit() then
		if #scroll_2:GetChildren() > 0 then
			notify("Loading",'Hold on a sec')
			local placeName = CleanFileName(MarketplaceService:GetProductInfo(PlaceId).Name)
			local writelogs = '-- Infinite Yield Chat logs for "'..placeName..'"\n'
			for _, child in pairs(scroll_2:GetChildren()) do
				writelogs = writelogs..'\n'..child.Text
			end
			local writelogsFile = tostring(writelogs)
			local fileext = 0
			local function nameFile()
				local file
				pcall(function() file = readfile(placeName..' Chat Logs ('..fileext..').txt') end)
				if file then
					fileext = fileext+1
					nameFile()
				else
					writefileCooldown(placeName..' Chat Logs ('..fileext..').txt', writelogsFile)
				end
			end
			nameFile()
			notify('Chat Logs','Saved chat logs to the workspace folder within your exploit folder.')
		end
	else
		notify('Chat Logs','Your exploit does not support write file. You cannot save chat logs.')
	end
end)

if isLegacyChat then
	for _, plr in pairs(Players:GetPlayers()) do
		ChatLog(plr)
	end
end

Players.PlayerRemoving:Connect(function(player)
	if ESPenabled or CHMSenabled or COREGUI:FindFirstChild(player.Name..'_LC') then
		for i,v in pairs(COREGUI:GetChildren()) do
			if v.Name == player.Name..'_ESP' or v.Name == player.Name..'_LC' or v.Name == player.Name..'_CHMS' then
				v:Destroy()
			end
		end
	end
	if viewing ~= nil and player == viewing then
		workspace.CurrentCamera.CameraSubject = Players.LocalPlayer.Character
		viewing = nil
		if viewDied then
			viewDied:Disconnect()
			viewChanged:Disconnect()
		end
		notify('Spectate','View turned off (player left)')
	end
	eventEditor.FireEvent("OnLeave", player.Name)
end)

Exit.MouseButton1Down:Connect(function()
	logs:TweenPosition(UDim2.new(0, 0, 1, 10), "InOut", "Quart", 0.3, true, nil)
end)

Hide.MouseButton1Down:Connect(function()
	if logs.Position ~= UDim2.new(0, 0, 1, -20) then
		logs:TweenPosition(UDim2.new(0, 0, 1, -20), "InOut", "Quart", 0.3, true, nil)
	else
		logs:TweenPosition(UDim2.new(0, 0, 1, -265), "InOut", "Quart", 0.3, true, nil)
	end
end)

EventBind.MouseButton1Click:Connect(function()
	eventEditor.Frame:TweenPosition(UDim2.new(0.5,-175,0.5,-101), "InOut", "Quart", 0.5, true, nil)
end)

Keybinds.MouseButton1Click:Connect(function()
	KeybindsFrame:TweenPosition(UDim2.new(0, 0, 0, 0), "InOut", "Quart", 0.5, true, nil)
	wait(0.5)
	SettingsHolder.Visible = false
end)

Close.MouseButton1Click:Connect(function()
	SettingsHolder.Visible = true
	KeybindsFrame:TweenPosition(UDim2.new(0, 0, 0, 175), "InOut", "Quart", 0.5, true, nil)
end)

Keybinds.MouseButton1Click:Connect(function()
	KeybindsFrame:TweenPosition(UDim2.new(0, 0, 0, 0), "InOut", "Quart", 0.5, true, nil)
	wait(0.5)
	SettingsHolder.Visible = false
end)

Add.MouseButton1Click:Connect(function()
	KeybindEditor:TweenPosition(UDim2.new(0.5, -180, 0, 260), "InOut", "Quart", 0.5, true, nil)
end)

Delete.MouseButton1Click:Connect(function()
	binds = {}
	refreshbinds()
	updatesaves()
	notify('Keybinds Updated','Removed all keybinds')
end)

Close_2.MouseButton1Click:Connect(function()
	SettingsHolder.Visible = true
	AliasesFrame:TweenPosition(UDim2.new(0, 0, 0, 175), "InOut", "Quart", 0.5, true, nil)
end)

Aliases.MouseButton1Click:Connect(function()
	AliasesFrame:TweenPosition(UDim2.new(0, 0, 0, 0), "InOut", "Quart", 0.5, true, nil)
	wait(0.5)
	SettingsHolder.Visible = false
end)

Close_3.MouseButton1Click:Connect(function()
	SettingsHolder.Visible = true
	PositionsFrame:TweenPosition(UDim2.new(0, 0, 0, 175), "InOut", "Quart", 0.5, true, nil)
end)

Positions.MouseButton1Click:Connect(function()
	PositionsFrame:TweenPosition(UDim2.new(0, 0, 0, 0), "InOut", "Quart", 0.5, true, nil)
	wait(0.5)
	SettingsHolder.Visible = false
end)

local selectionBox = Instance.new("SelectionBox")
selectionBox.Name = randomString()
selectionBox.Color3 = Color3.new(255,255,255)
selectionBox.Adornee = nil
selectionBox.Parent = PARENT

local selected = Instance.new("SelectionBox")
selected.Name = randomString()
selected.Color3 = Color3.new(0,166,0)
selected.Adornee = nil
selected.Parent = PARENT

local ActivateHighlight = nil
local ClickSelect = nil
function selectPart()
	ToPartFrame:TweenPosition(UDim2.new(0.5, -180, 0, 335), "InOut", "Quart", 0.5, true, nil)
	local function HighlightPart()
		if selected.Adornee ~= IYMouse.Target then
			selectionBox.Adornee = IYMouse.Target
		else
			selectionBox.Adornee = nil
		end
	end
	ActivateHighlight = IYMouse.Move:Connect(HighlightPart)
	local function SelectPart()
		if IYMouse.Target ~= nil then
			selected.Adornee = IYMouse.Target
			Path.Text = getHierarchy(IYMouse.Target)
		end
	end
	ClickSelect = IYMouse.Button1Down:Connect(SelectPart)
end

Part.MouseButton1Click:Connect(function()
	selectPart()
end)

Exit_4.MouseButton1Click:Connect(function()
	ToPartFrame:TweenPosition(UDim2.new(0.5, -180, 0, -500), "InOut", "Quart", 0.5, true, nil)
	if ActivateHighlight then
		ActivateHighlight:Disconnect()
	end
	if ClickSelect then
		ClickSelect:Disconnect()
	end
	selectionBox.Adornee = nil
	selected.Adornee = nil
	Path.Text = ""
end)

CopyPath.MouseButton1Click:Connect(function()
	if Path.Text ~= "" then
		toClipboard(Path.Text)
	else
		notify('Copy Path','Select a part to copy its path')
	end
end)

ChoosePart.MouseButton1Click:Connect(function()
	if Path.Text ~= "" then
		local tpNameExt = ''
		local function handleWpNames()
			local FoundDupe = false
			for i,v in pairs(pWayPoints) do
				if v.NAME:lower() == selected.Adornee.Name:lower()..tpNameExt then
					FoundDupe = true
				end
			end
			if not FoundDupe then
				notify('Modified Waypoints',"Created waypoint: "..selected.Adornee.Name..tpNameExt)
				pWayPoints[#pWayPoints + 1] = {NAME = selected.Adornee.Name..tpNameExt, COORD = {selected.Adornee}}
			else
				if isNumber(tpNameExt) then
					tpNameExt = tpNameExt+1
				else
					tpNameExt = 1
				end
				handleWpNames()
			end
		end
		handleWpNames()
		refreshwaypoints()
	else
		notify('Part Selection','Select a part first')
	end
end)

cmds={}
customAlias = {}
Delete_3.MouseButton1Click:Connect(function()
	customAlias = {}
	aliases = {}
	notify('Aliases Modified','Removed all aliases')
	updatesaves()
	refreshaliases()
end)

PrefixBox:GetPropertyChangedSignal("Text"):Connect(function()
	prefix = PrefixBox.Text
	Cmdbar.PlaceholderText = "Command Bar ("..prefix..")"
	updatesaves()
end)

function CamViewport()
	if workspace.CurrentCamera then
		return workspace.CurrentCamera.ViewportSize.X
	end
end

function UpdateToViewport()
	if Holder.Position.X.Offset < -CamViewport() then
		Holder:TweenPosition(UDim2.new(1, -CamViewport(), Holder.Position.Y.Scale, Holder.Position.Y.Offset), "InOut", "Quart", 0.04, true, nil)
		Notification:TweenPosition(UDim2.new(1, -CamViewport() + 250, Notification.Position.Y.Scale, Notification.Position.Y.Offset), "InOut", "Quart", 0.04, true, nil)
	end
end
CameraChanged = workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(UpdateToViewport)

function updateCamera(child, parent)
	if parent ~= workspace then
		CamMoved:Disconnect()
		CameraChanged:Disconnect()
		repeat wait() until workspace.CurrentCamera
		CameraChanged = workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(UpdateToViewport)
		CamMoved = workspace.CurrentCamera.AncestryChanged:Connect(updateCamera)
	end
end
CamMoved = workspace.CurrentCamera.AncestryChanged:Connect(updateCamera)

function dragMain(dragpoint,gui)
	task.spawn(function()
		local dragging
		local dragInput
		local dragStart = Vector3.new(0,0,0)
		local startPos
		local function update(input)
			local pos = -250
			local delta = input.Position - dragStart
			if startPos.X.Offset + delta.X <= -500 then
				local Position = UDim2.new(1, -250, Notification.Position.Y.Scale, Notification.Position.Y.Offset)
				TweenService:Create(Notification, TweenInfo.new(.20), {Position = Position}):Play()
				pos = 250
			else
				local Position = UDim2.new(1, -500, Notification.Position.Y.Scale, Notification.Position.Y.Offset)
				TweenService:Create(Notification, TweenInfo.new(.20), {Position = Position}):Play()
				pos = -250
			end
			if startPos.X.Offset + delta.X <= -250 and -CamViewport() <= startPos.X.Offset + delta.X then
				local Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, gui.Position.Y.Scale, gui.Position.Y.Offset)
				TweenService:Create(gui, TweenInfo.new(.20), {Position = Position}):Play()
				local Position2 = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X + pos, Notification.Position.Y.Scale, Notification.Position.Y.Offset)
				TweenService:Create(Notification, TweenInfo.new(.20), {Position = Position2}):Play()
			elseif startPos.X.Offset + delta.X > -500 then
				local Position = UDim2.new(1, -250, gui.Position.Y.Scale, gui.Position.Y.Offset)
				TweenService:Create(gui, TweenInfo.new(.20), {Position = Position}):Play()
			elseif -CamViewport() > startPos.X.Offset + delta.X then
				gui:TweenPosition(UDim2.new(1, -CamViewport(), gui.Position.Y.Scale, gui.Position.Y.Offset), "InOut", "Quart", 0.04, true, nil)
				local Position = UDim2.new(1, -CamViewport(), gui.Position.Y.Scale, gui.Position.Y.Offset)
				TweenService:Create(gui, TweenInfo.new(.20), {Position = Position}):Play()
				local Position2 = UDim2.new(1, -CamViewport() + 250, Notification.Position.Y.Scale, Notification.Position.Y.Offset)
				TweenService:Create(Notification, TweenInfo.new(.20), {Position = Position2}):Play()
			end
		end
		dragpoint.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				dragStart = input.Position
				startPos = gui.Position

				input.Changed:Connect(function()
					if input.UserInputState == Enum.UserInputState.End then
						dragging = false
					end
				end)
			end
		end)
		dragpoint.InputChanged:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
				dragInput = input
			end
		end)
		UserInputService.InputChanged:Connect(function(input)
			if input == dragInput and dragging then
				update(input)
			end
		end)
	end)
end

dragMain(Title,Holder)

Match = function(name,str)
	str = str:gsub("%W", "%%%1")
	return name:lower():find(str:lower()) and true
end

local canvasPos = Vector2.new(0,0)
local topCommand = nil
local function updateCommandCanvasSize(frame)
	local scale = (Scale and Scale.Scale) or 1
	if scale <= 0 then scale = 1 end
	local contentY = cmdListLayout.AbsoluteContentSize.Y
	local unscaledY = math.ceil(contentY / scale)
	frame.CanvasSize = UDim2.new(0, 0, 0, math.max(0, unscaledY))
end
cmdListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
	updateCommandCanvasSize(CMDsF)
end)
IndexContents = function(str,bool,cmdbar,Ianim)
	CMDsF.CanvasPosition = Vector2.new(0,0)
	local SizeY = 0
	local indexnum = 0
	local frame = CMDsF
	topCommand = nil
	local chunks = {}
	if str:sub(#str,#str) == "\\" then str = "" end
	for w in string.gmatch(str,"[^\\]+") do
		table.insert(chunks,w)
	end
	if #chunks > 0 then str = chunks[#chunks] end
	if str:sub(1,1) == "!" then str = str:sub(2) end
	for i,v in next, frame:GetChildren() do
		if v:IsA("TextButton") then
			if bool then
				if Match(v.Text,str) then
					indexnum = indexnum + 1
					v.Visible = true
					if topCommand == nil then
						topCommand = v.Text
					end
				else
					v.Visible = false
				end
			else
				v.Visible = true
				if topCommand == nil then
					topCommand = v.Text
				end
			end
		end
	end
	updateCommandCanvasSize(frame)
	if not Ianim then
		if indexnum == 0 or string.find(str, " ") then
			if not cmdbar then
				minimizeHolder()
			elseif cmdbar then
				cmdbarHolder()
			end
		else
			maximizeHolder()
		end
	else
		minimizeHolder()
	end
end

task.spawn(function()
	if not isLegacyChat then return end
	local chatbox
	local success, result = pcall(function() chatbox = PlayerGui:WaitForChild("Chat").Frame.ChatBarParentFrame.Frame.BoxFrame.Frame.ChatBar end)
	if success then
		local function chatboxFocused()
			canvasPos = CMDsF.CanvasPosition
		end
		local chatboxFocusedC = chatbox.Focused:Connect(chatboxFocused)

		local function Index()
			if chatbox.Text:lower():sub(1,1) == prefix then
				if SettingsOpen == true then
					wait(0.2)
					CMDsF.Visible = true
					Settings:TweenPosition(UDim2.new(0, 0, 0, 220), "InOut", "Quart", 0.2, true, nil)
				end
				IndexContents(PlayerGui.Chat.Frame.ChatBarParentFrame.Frame.BoxFrame.Frame.ChatBar.Text:lower():sub(2),true)
			else
				minimizeHolder()
				if SettingsOpen == true then
					wait(0.2)
					Settings:TweenPosition(UDim2.new(0, 0, 0, 45), "InOut", "Quart", 0.2, true, nil)
					CMDsF.Visible = false
				end
			end
		end
		local chatboxFunc = chatbox:GetPropertyChangedSignal("Text"):Connect(Index)

		local function chatboxFocusLost(enterpressed)
			if not enterpressed or chatbox.Text:lower():sub(1,1) ~= prefix then
				IndexContents('',true)
			end
			CMDsF.CanvasPosition = canvasPos
			minimizeHolder()
		end
		local chatboxFocusLostC = chatbox.FocusLost:Connect(chatboxFocusLost)

		PlayerGui:WaitForChild("Chat").Frame.ChatBarParentFrame.ChildAdded:Connect(function(newbar)
			wait()
			if newbar:FindFirstChild('BoxFrame') then
				chatbox = PlayerGui:WaitForChild("Chat").Frame.ChatBarParentFrame.Frame.BoxFrame.Frame.ChatBar
				if chatboxFocusedC then chatboxFocusedC:Disconnect() end
				chatboxFocusedC = chatbox.Focused:Connect(chatboxFocused)
				if chatboxFunc then chatboxFunc:Disconnect() end
				chatboxFunc = chatbox:GetPropertyChangedSignal("Text"):Connect(Index)
				if chatboxFocusLostC then chatboxFocusLostC:Disconnect() end
				chatboxFocusLostC = chatbox.FocusLost:Connect(chatboxFocusLost)
			end
		end)
		--else
		--print('Custom chat detected. Will not provide suggestions for commands typed in the chat.')
	end
end)

function autoComplete(str,curText)
	local endingChar = {"[", "/", "(", " "}
	local stop = 0
	for i=1,#str do
		local c = str:sub(i,i)
		if table.find(endingChar, c) then
			stop = i
			break
		end
	end
	curText = curText or Cmdbar.Text
	local subPos = 0
	local pos = 1
	local findRes = string.find(curText,"\\",pos)
	while findRes do
		subPos = findRes
		pos = findRes+1
		findRes = string.find(curText,"\\",pos)
	end
	if curText:sub(subPos+1,subPos+1) == "!" then subPos = subPos + 1 end
	Cmdbar.Text = curText:sub(1,subPos) .. str:sub(1, stop - 1)..' '
	RunService.RenderStepped:Wait()
	Cmdbar.Text = Cmdbar.Text:gsub( '\t', '' )
	Cmdbar.CursorPosition = #Cmdbar.Text+1--1020
end

CMDs = {}
CMDs[#CMDs + 1] = {NAME = 'discord / support / help', DESC = 'Invite to the Infinite Yield Discord server.'}
CMDs[#CMDs + 1] = {NAME = 'guiscale [number]', DESC = 'Changes the size of the GUI. [number] accepts decimals and whole numbers. Min is 0.4 and Max is 2'}
CMDs[#CMDs + 1] = {NAME = 'console', DESC = 'Opens the Roblox console'}
CMDs[#CMDs + 1] = {NAME = 'oldconsole', DESC = 'Loads an old-themed Roblox console'}
CMDs[#CMDs + 1] = {NAME = 'explorer / dex', DESC = 'Opens Dex++ by Chillz'}
CMDs[#CMDs + 1] = {NAME = 'moondex / mdex', DESC = 'Opens Dex by Moon'}
CMDs[#CMDs + 1] = {NAME = 'remotespy / rspy', DESC = 'Opens Cobalt to intercept incoming and outgoing network traffic'}
CMDs[#CMDs + 1] = {NAME = 'simplespy / sspy', DESC = 'Opens Simple Spy V3 to intercept remote calls from the client to the server'}
CMDs[#CMDs + 1] = {NAME = 'audiologger / alogger', DESC = 'Opens Edges audio logger'}
CMDs[#CMDs + 1] = {NAME = 'animationlogger / animlogger', DESC = 'Opens luarsky animation logger'}
CMDs[#CMDs + 1] = {NAME = 'serverinfo / info', DESC = 'Gives you info about the server'}
CMDs[#CMDs + 1] = {NAME = 'jobid', DESC = 'Copies the games JobId to your clipboard'}
CMDs[#CMDs + 1] = {NAME = 'notifyjobid', DESC = 'Notifies you the games JobId'}
CMDs[#CMDs + 1] = {NAME = 'joinjobid [jobid]', DESC = 'Joins a server using its JobId'}
CMDs[#CMDs + 1] = {NAME = 'rejoin / rj [reposition]', DESC = 'Makes you rejoin the game'}
CMDs[#CMDs + 1] = {NAME = 'inviteprompt [player]', DESC = 'Prompts the user of your choice that they had invited you. Requires a rejoin to function.'}
CMDs[#CMDs + 1] = {NAME = 'autorejoin / autorj', DESC = 'Automatically rejoins the server if you get kicked/disconnected'}
CMDs[#CMDs + 1] = {NAME = 'serverhop / shop', DESC = 'Teleports you to a different server'}
CMDs[#CMDs + 1] = {NAME = 'gameteleport / gametp [place ID]', DESC = 'Joins a game by ID'}
CMDs[#CMDs + 1] = {NAME = 'antiidle / antiafk', DESC = 'Prevents the game from kicking you for being idle/AFK'}
CMDs[#CMDs + 1] = {NAME = 'datalimit [num]', DESC = 'Sets outgoing KBPS limit'}
CMDs[#CMDs + 1] = {NAME = 'replicationlag / backtrack [num]', DESC = 'Sets IncomingReplicationLag'}
CMDs[#CMDs + 1] = {NAME = 'creatorid / creator', DESC = 'Notifies you the creators UserId'}
CMDs[#CMDs + 1] = {NAME = 'copycreatorid / copycreator', DESC = 'Copies the creators UserId to your clipboard'}
CMDs[#CMDs + 1] = {NAME = 'setcreatorid / setcreator', DESC = 'Sets your UserId to the creators UserId'}
CMDs[#CMDs + 1] = {NAME = 'noprompts', DESC = 'Prevents the game from showing you purchase/premium prompts'}
CMDs[#CMDs + 1] = {NAME = 'showprompts', DESC = 'Allows the game to show purchase/premium prompts again'}
CMDs[#CMDs + 1] = {NAME = 'enable [inventory/playerlist/chat/reset/emotes/all]', DESC = 'Toggles visibility of CoreGui items'}
CMDs[#CMDs + 1] = {NAME = 'disable [inventory/playerlist/chat/reset/emotes/all]', DESC = 'Toggles visibility of CoreGui items'}
CMDs[#CMDs + 1] = {NAME = 'showguis', DESC = 'Shows any invisible GUIs'}
CMDs[#CMDs + 1] = {NAME = 'unshowguis', DESC = 'Undoes showguis'}
CMDs[#CMDs + 1] = {NAME = 'hideguis', DESC = 'Hides any GUIs in PlayerGui'}
CMDs[#CMDs + 1] = {NAME = 'unhideguis', DESC = 'Undoes hideguis'}
CMDs[#CMDs + 1] = {NAME = 'guidelete', DESC = 'Enables backspace to delete GUI'}
CMDs[#CMDs + 1] = {NAME = 'unguidelete / noguidelete', DESC = 'Disables guidelete'}
CMDs[#CMDs + 1] = {NAME = 'hideiy', DESC = 'Hides the main IY GUI'}
CMDs[#CMDs + 1] = {NAME = 'showiy / unhideiy', DESC = 'Shows IY again'}
CMDs[#CMDs + 1] = {NAME = 'keepiy', DESC = 'Auto execute IY when you teleport through servers'}
CMDs[#CMDs + 1] = {NAME = 'unkeepiy', DESC = 'Disables keepiy'}
CMDs[#CMDs + 1] = {NAME = 'togglekeepiy', DESC = 'Toggles keepiy'}
CMDs[#CMDs + 1] = {NAME = 'removeads / adblock', DESC = 'Automatically removes ad billboards'}
CMDs[#CMDs + 1] = {NAME = 'savegame / saveplace', DESC = 'Saves the game you are in to a file'}
CMDs[#CMDs + 1] = {NAME = 'clearerror', DESC = 'Clears the annoying box and blur when a game kicks you'}
CMDs[#CMDs + 1] = {NAME = 'antigameplaypaused', DESC = 'Clears the annoying box shown when a game is loading assets due to network lag'}
CMDs[#CMDs + 1] = {NAME = 'unantigameplaypaused', DESC = 'Disables antigameplaypaused'}
CMDs[#CMDs + 1] = {NAME = 'clientantikick / antikick (CLIENT)', DESC = 'Prevents LocalScripts from kicking you'}
CMDs[#CMDs + 1] = {NAME = 'clientantiteleport / antiteleport (CLIENT)', DESC = 'Prevents LocalScripts from teleporting you'}
CMDs[#CMDs + 1] = {NAME = 'allowrejoin / allowrj (CLIENT)', DESC = 'Toggles if antiteleport allows you to rejoin or not'}
CMDs[#CMDs + 1] = {NAME = 'cancelteleport / canceltp', DESC = 'Cancels teleports in progress'}
CMDs[#CMDs + 1] = {NAME = 'volume / vol [0-10]', DESC = 'Adjusts your game volume on a scale of 0 to 10'}
CMDs[#CMDs + 1] = {NAME = 'antilag / boostfps / lowgraphics', DESC = 'Lowers game quality in an attempt to boost FPS'}
CMDs[#CMDs + 1] = {NAME = 'unantilag / unboostfps / highgraphics', DESC = '(Partially) disables antilag'}
CMDs[#CMDs + 1] = {NAME = 'setfpscap / fpscap [num]', DESC = 'Sets FPS cap'}
CMDs[#CMDs + 1] = {NAME = 'removefpscap', DESC = 'Sets FPS cap to 1000'}
CMDs[#CMDs + 1] = {NAME = 'record / rec', DESC = 'Starts Roblox recorder'}
CMDs[#CMDs + 1] = {NAME = 'screenshot / scrnshot', DESC = 'Takes a screenshot'}
CMDs[#CMDs + 1] = {NAME = 'togglefullscreen / togglefs', DESC = 'Toggles fullscreen'}
CMDs[#CMDs + 1] = {NAME = 'notify [text]', DESC = 'Sends you a notification with the provided text'}
CMDs[#CMDs + 1] = {NAME = 'lastcommand / lastcmd', DESC = 'Executes the previous command used'}
CMDs[#CMDs + 1] = {NAME = 'notifyping / ping', DESC = 'Notify yourself your ping'}
CMDs[#CMDs + 1] = {NAME = 'norender', DESC = 'Disables 3D Rendering to decrease the amount of CPU the client uses'}
CMDs[#CMDs + 1] = {NAME = 'render', DESC = 'Enables 3D Rendering'}
CMDs[#CMDs + 1] = {NAME = '2022materials / use2022materials', DESC = 'Enables 2022 material textures'}
CMDs[#CMDs + 1] = {NAME = 'un2022materials / unuse2022materials', DESC = 'Disables 2022 material textures'}
CMDs[#CMDs + 1] = {NAME = 'alignmentkeys', DESC = 'Enables the left and right alignment keys (comma and period)'}
CMDs[#CMDs + 1] = {NAME = 'unalignmentkeys / noalignmentkeys', DESC = 'Disables the alignment keys'}
CMDs[#CMDs + 1] = {NAME = 'ctrllock', DESC = 'Binds Shiftlock to LeftControl'}
CMDs[#CMDs + 1] = {NAME = 'unctrllock', DESC = 'Re-binds Shiftlock to LeftShift'}
CMDs[#CMDs + 1] = {NAME = 'exit / shutdown / leave', DESC = 'Exits the game'}
CMDs[#CMDs + 1] = {NAME = 'removecmd / deletecmd', DESC = 'Removes a command until the script is reloaded'}
CMDs[#CMDs + 1] = {NAME = 'breakloops / break (cmd loops)', DESC = 'Stops any cmd loops (;100^1^cmd)'}
CMDs[#CMDs + 1] = {NAME = '', DESC = ''}
CMDs[#CMDs + 1] = {NAME = 'noclip', DESC = 'Go through objects'}
CMDs[#CMDs + 1] = {NAME = 'unnoclip / clip', DESC = 'Disables noclip'}
CMDs[#CMDs + 1] = {NAME = 'togglenoclip', DESC = 'Toggles noclip'}
CMDs[#CMDs + 1] = {NAME = 'fly [speed]', DESC = 'Makes you fly'}
CMDs[#CMDs + 1] = {NAME = 'unfly', DESC = 'Disables fly'}
CMDs[#CMDs + 1] = {NAME = 'togglefly', DESC = 'Toggles fly'}
CMDs[#CMDs + 1] = {NAME = 'flyspeed [num]', DESC = 'Set fly speed (default is 20)'}
CMDs[#CMDs + 1] = {NAME = 'vehiclefly / vfly [speed]', DESC = 'Makes you fly in a vehicle'}
CMDs[#CMDs + 1] = {NAME = 'unvehiclefly / unvfly', DESC = 'Disables vehicle fly'}
CMDs[#CMDs + 1] = {NAME = 'vehicleflyspeed / vflyspeed [num]', DESC = 'Set vehicle fly speed'}
CMDs[#CMDs + 1] = {NAME = 'cframefly / cfly [speed]', DESC = 'Makes you fly, bypassing some anti cheats (works on mobile)'}
CMDs[#CMDs + 1] = {NAME = 'uncframefly / uncfly', DESC = 'Disables cfly'}
CMDs[#CMDs + 1] = {NAME = 'cframeflyspeed / cflyspeed [num]', DESC = 'Sets cfly speed'}
CMDs[#CMDs + 1] = {NAME = 'qefly [true / false]', DESC = 'Enables or disables the Q and E hotkeys for fly'}
CMDs[#CMDs + 1] = {NAME = 'vehiclenoclip / vnoclip', DESC = 'Turns off vehicle collision'}
CMDs[#CMDs + 1] = {NAME = 'vehicleclip / vclip / unvnoclip', DESC = 'Enables vehicle collision'}
CMDs[#CMDs + 1] = {NAME = 'float / platform', DESC = 'Spawns a platform beneath you causing you to float'}
CMDs[#CMDs + 1] = {NAME = 'unfloat / noplatform', DESC = 'Removes the platform'}
CMDs[#CMDs + 1] = {NAME = 'togglefloat', DESC = 'Toggles float'}
CMDs[#CMDs + 1] = {NAME = 'swim', DESC = 'Allows you to swim in the air'}
CMDs[#CMDs + 1] = {NAME = 'unswim / noswim', DESC = 'Stops you from swimming everywhere'}
CMDs[#CMDs + 1] = {NAME = 'toggleswim', DESC = 'Toggles swimming'}
CMDs[#CMDs + 1] = {NAME = '', DESC = ''}
CMDs[#CMDs + 1] = {NAME = 'setwaypoint / swp [name]', DESC = 'Sets a waypoint at your position'}
CMDs[#CMDs + 1] = {NAME = 'waypointpos / wpp [name] [X Y Z]', DESC = 'Sets a waypoint with specified coordinates'}
CMDs[#CMDs + 1] = {NAME = 'waypoints', DESC = 'Shows a list of currently active waypoints'}
CMDs[#CMDs + 1] = {NAME = 'showwaypoints / showwp', DESC = 'Shows all currently set waypoints'}
CMDs[#CMDs + 1] = {NAME = 'hidewaypoints / hidewp', DESC = 'Hides shown waypoints'}
CMDs[#CMDs + 1] = {NAME = 'waypoint / wp [name]', DESC = 'Teleports player to a waypoint'}
CMDs[#CMDs + 1] = {NAME = 'tweenwaypoint / twp [name]', DESC = 'Tweens player to a waypoint'}
CMDs[#CMDs + 1] = {NAME = 'walktowaypoint / wtwp [name]', DESC = 'Walks player to a waypoint'}
CMDs[#CMDs + 1] = {NAME = 'deletewaypoint / dwp [name]', DESC = 'Deletes a waypoint'}
CMDs[#CMDs + 1] = {NAME = 'clearwaypoints / cwp', DESC = 'Clears all waypoints'}
CMDs[#CMDs + 1] = {NAME = 'cleargamewaypoints / cgamewp', DESC = 'Clears all waypoints for the game you are in'}
CMDs[#CMDs + 1] = {NAME = '', DESC = ''}
CMDs[#CMDs + 1] = {NAME = 'goto [player] [request stream]', DESC = 'Go to a player'}
CMDs[#CMDs + 1] = {NAME = 'tweengoto / tgoto [player]', DESC = 'Tween to a player (bypasses some anti cheats)'}
CMDs[#CMDs + 1] = {NAME = 'tweenspeed / tspeed [num]', DESC = 'Sets how fast all tween commands go (default is 1)'}
CMDs[#CMDs + 1] = {NAME = 'vehiclegoto / vgoto [player]', DESC = 'Go to a player while in a vehicle'}
CMDs[#CMDs + 1] = {NAME = 'loopgoto [player] [distance] [delay]', DESC = 'Loop teleport to a player'}
CMDs[#CMDs + 1] = {NAME = 'unloopgoto', DESC = 'Stops teleporting you to a player'}
CMDs[#CMDs + 1] = {NAME = 'pulsetp / ptp [player] [seconds]', DESC = 'Teleports you to a player for a specified amount of time'}
CMDs[#CMDs + 1] = {NAME = 'clientbring / cbring [player] (CLIENT)', DESC = 'Bring a player'}
CMDs[#CMDs + 1] = {NAME = 'loopbring [player] [distance] [delay] (CLIENT)', DESC = 'Loop brings a player to you (useful for killing)'}
CMDs[#CMDs + 1] = {NAME = 'unloopbring [player]', DESC = 'Undoes loopbring'}
CMDs[#CMDs + 1] = {NAME = 'freeze / fr [player] (CLIENT)', DESC = 'Freezes a player'}
CMDs[#CMDs + 1] = {NAME = 'freezeanims', DESC = 'Freezes your animations / pauses your animations - Does not work on default animations'}
CMDs[#CMDs + 1] = {NAME = 'unfreezeanims', DESC = 'Unfreezes your animations / plays your animations'}
CMDs[#CMDs + 1] = {NAME = 'thaw / unfr [player] (CLIENT)', DESC = 'Unfreezes a player'}
CMDs[#CMDs + 1] = {NAME = 'anchor', DESC = 'Anchors your characters RootPart'}
CMDs[#CMDs + 1] = {NAME = 'unanchor', DESC = 'Unanchors your characters RootPart'}
CMDs[#CMDs + 1] = {NAME = 'tpposition / tppos [X Y Z]', DESC = 'Teleports you to certain coordinates'}
CMDs[#CMDs + 1] = {NAME = 'tweentpposition / ttppos [X Y Z]', DESC = 'Tween to coordinates (bypasses some anti cheats)'}
CMDs[#CMDs + 1] = {NAME = 'offset [X Y Z]', DESC = 'Offsets you by certain coordinates'}
CMDs[#CMDs + 1] = {NAME = 'tweenoffset / toffset [X Y Z]', DESC = 'Tween offset (bypasses some anti cheats)'}
CMDs[#CMDs + 1] = {NAME = 'thru [num] [mode]', DESC = 'Teleports you [num] studs ahead of where your character is facing'}
CMDs[#CMDs + 1] = {NAME = 'notifyposition / notifypos [player]', DESC = 'Notifies you the coordinates of a character'}
CMDs[#CMDs + 1] = {NAME = 'copyposition / copypos [player]', DESC = 'Copies the coordinates of a character to your clipboard'}
CMDs[#CMDs + 1] = {NAME = 'walktoposition / walktopos [X Y Z]', DESC = 'Makes you walk to a coordinate'}
CMDs[#CMDs + 1] = {NAME = 'spawnpoint / spawn [delay]', DESC = 'Sets a position where you will spawn'}
CMDs[#CMDs + 1] = {NAME = 'nospawnpoint / nospawn', DESC = 'Removes your custom spawn point'}
CMDs[#CMDs + 1] = {NAME = 'flashback / diedtp', DESC = 'Teleports you to where you last died'}
CMDs[#CMDs + 1] = {NAME = 'walltp', DESC = 'Teleports you above/over any wall you run into'}
CMDs[#CMDs + 1] = {NAME = 'nowalltp / unwalltp', DESC = 'Disables walltp'}
CMDs[#CMDs + 1] = {NAME = 'teleporttool / tptool', DESC = 'Gives you a teleport tool'}
CMDs[#CMDs + 1] = {NAME = 'tweentptool / tweenteleporttool', DESC = 'Gives you a tween teleport tool'}
CMDs[#CMDs + 1] = {NAME = '', DESC = ''}
CMDs[#CMDs + 1] = {NAME = 'logs', DESC = 'Opens the logs GUI'}
CMDs[#CMDs + 1] = {NAME = 'chatlogs / clogs', DESC = 'Log what people say or whisper'}
CMDs[#CMDs + 1] = {NAME = 'joinlogs / jlogs', DESC = 'Log when people join'}
CMDs[#CMDs + 1] = {NAME = 'savelogs', DESC = 'Saves all logs/text in console'}
CMDs[#CMDs + 1] = {NAME = 'chatlogswebhook / logswebhook [url]', DESC = 'Set a Discord webhook for chatlogs to go to (provide no URL to disable this)'}
CMDs[#CMDs + 1] = {NAME = 'chat / say [text]', DESC = 'Makes you chat a string (possible mute bypass)'}
CMDs[#CMDs + 1] = {NAME = 'parrot', DESC = 'Copy and chat what anyone says'}
CMDs[#CMDs + 1] = {NAME = 'unparrot', DESC = 'Undoes parrot'}
CMDs[#CMDs + 1] = {NAME = 'vsay [text] (CLIENT)', DESC = 'Say anything uncensored'}
CMDs[#CMDs + 1] = {NAME = 'spam [text]', DESC = 'Makes you spam the chat'}
CMDs[#CMDs + 1] = {NAME = 'unspam / nospam', DESC = 'Turns off spam'}
CMDs[#CMDs + 1] = {NAME = 'whisper / pm [player] [text]', DESC = 'Makes you whisper a string to someone (possible mute bypass)'}
CMDs[#CMDs + 1] = {NAME = 'pmspam [player] [text]', DESC = 'Makes you spam a players whispers'}
CMDs[#CMDs + 1] = {NAME = 'unpmspam / nopmspam [player]', DESC = 'Turns off pm spam'}
CMDs[#CMDs + 1] = {NAME = 'spamspeed [num]', DESC = 'How quickly you spam (default is 1)'}
CMDs[#CMDs + 1] = {NAME = 'bubblechat (CLIENT)', DESC = 'Enables bubble chat for your client'}
CMDs[#CMDs + 1] = {NAME = 'unbubblechat / nobubblechat', DESC = 'Disables the bubblechat command'}
CMDs[#CMDs + 1] = {NAME = 'chatwindow', DESC = 'Enables the chat window for your client'}
CMDs[#CMDs + 1] = {NAME = 'unchatwindow / nochatwindow', DESC = 'Disables the chat window for your client'}
CMDs[#CMDs + 1] = {NAME = 'darkchat', DESC = 'Makes the chat window dark for your client'}
CMDs[#CMDs + 1] = {NAME = 'listento [player]', DESC = 'Listens to the area around a player. Can also eavesdrop with voice chat'}
CMDs[#CMDs + 1] = {NAME = 'unlistento', DESC = 'Disables listento'}
CMDs[#CMDs + 1] = {NAME = 'muteallvoices / muteallvcs', DESC = 'Mutes voice chat for all players'}
CMDs[#CMDs + 1] = {NAME = 'unmuteallvoices / unmuteallvcs', DESC = 'Unmutes voice chat for all players'}
CMDs[#CMDs + 1] = {NAME = 'mutevc [player]', DESC = 'Mutes the voice chat of a player'}
CMDs[#CMDs + 1] = {NAME = 'unmutevc [player]', DESC = 'Unmutes the voice chat of a player'}
CMDs[#CMDs + 1] = {NAME = 'phonebook / call', DESC = 'Prompts the Roblox phonebook UI to let you call your friends. Needs voice chat enabled'}
CMDs[#CMDs + 1] = {NAME = '', DESC = ''}
CMDs[#CMDs + 1] = {NAME = 'esp', DESC = 'View all players and their status'}
CMDs[#CMDs + 1] = {NAME = 'espteam', DESC = 'ESP but teammates are green and enemies are red'}
CMDs[#CMDs + 1] = {NAME = 'noesp / unesp / unespteam', DESC = 'Removes ESP'}
CMDs[#CMDs + 1] = {NAME = 'esptransparency [number]', DESC = 'Changes the transparency of ESP related commands'}
CMDs[#CMDs + 1] = {NAME = 'partesp [part name]', DESC = 'Highlights a part'}
CMDs[#CMDs + 1] = {NAME = 'unpartesp / nopartesp [part name]', DESC = 'Removes partesp'}
CMDs[#CMDs + 1] = {NAME = 'chams', DESC = 'ESP but without text in the way'}
CMDs[#CMDs + 1] = {NAME = 'nochams / unchams', DESC = 'Removes chams'}
CMDs[#CMDs + 1] = {NAME = 'locate [player]', DESC = 'View a single player and their status'}
CMDs[#CMDs + 1] = {NAME = 'unlocate / nolocate [player]', DESC = 'Removes locate'}
CMDs[#CMDs + 1] = {NAME = 'xray', DESC = 'Makes all parts in workspace transparent'}
CMDs[#CMDs + 1] = {NAME = 'unxray / noxray', DESC = 'Restores transparency to all parts in workspace'}
CMDs[#CMDs + 1] = {NAME = 'loopxray', DESC = 'Makes all parts in workspace transparent but looped'}
CMDs[#CMDs + 1] = {NAME = 'unloopxray', DESC = 'Unloops xray'}
CMDs[#CMDs + 1] = {NAME = 'togglexray', DESC = 'Toggles xray'}
CMDs[#CMDs + 1] = {NAME = '', DESC = ''}
CMDs[#CMDs + 1] = {NAME = 'view / spectate [player]', DESC = 'View a player'}
CMDs[#CMDs + 1] = {NAME = 'viewpart / viewp [part name]', DESC = 'View a part'}
CMDs[#CMDs + 1] = {NAME = 'unview / unspectate', DESC = 'Stops viewing player/part'}
CMDs[#CMDs + 1] = {NAME = 'freecam / fcam / fc', DESC = 'Allows you to freely move camera around the game'}
CMDs[#CMDs + 1] = {NAME = 'freecampos / fcpos [X Y Z]', DESC = 'Moves / opens freecam in a certain position'}
CMDs[#CMDs + 1] = {NAME = 'freecamwaypoint / fcwp [name]', DESC = 'Moves / opens freecam to a waypoint'}
CMDs[#CMDs + 1] = {NAME = 'freecamgoto / fcgoto / fctp [player]', DESC = 'Moves / opens freecam to a player'}
CMDs[#CMDs + 1] = {NAME = 'unfreecam / unfc', DESC = 'Disables freecam'}
CMDs[#CMDs + 1] = {NAME = 'freecamspeed / fcspeed [num]', DESC = 'Adjusts freecam speed (default is 1)'}
CMDs[#CMDs + 1] = {NAME = 'notifyfreecamposition / notifyfcpos', DESC = 'Notifies you your freecam coordinates'}
CMDs[#CMDs + 1] = {NAME = 'copyfreecamposition / copyfcpos', DESC = 'Copies your freecam coordinates to your clipboard'}
CMDs[#CMDs + 1] = {NAME = 'gotocamera / gotocam', DESC = 'Teleports you to the location of your camera'}
CMDs[#CMDs + 1] = {NAME = 'tweengotocam / tgotocam', DESC = 'Tweens you to the location of your camera'}
CMDs[#CMDs + 1] = {NAME = 'firstp', DESC = 'Forces camera to go into first person'}
CMDs[#CMDs + 1] = {NAME = 'thirdp', DESC = 'Allows camera to go into third person'}
CMDs[#CMDs + 1] = {NAME = 'noclipcam / nccam', DESC = 'Allows camera to go through objects like walls'}
CMDs[#CMDs + 1] = {NAME = 'maxzoom [num]', DESC = 'Sets maximum camera zoom'}
CMDs[#CMDs + 1] = {NAME = 'minzoom [num]', DESC = 'Sets minimum camera zoom'}
CMDs[#CMDs + 1] = {NAME = 'camdistance [num]', DESC = 'Changes camera distance from your player'}
CMDs[#CMDs + 1] = {NAME = 'fov [num]', DESC = 'Adjusts field of view (default is 70)'}
CMDs[#CMDs + 1] = {NAME = 'fixcam / restorecam', DESC = 'Fixes camera'}
CMDs[#CMDs + 1] = {NAME = 'enableshiftlock / enablesl', DESC = 'Enables the shift lock option'}
CMDs[#CMDs + 1] = {NAME = 'lookat [player]', DESC = 'Moves your camera view to a player'}
CMDs[#CMDs + 1] = {NAME = '', DESC = ''}
CMDs[#CMDs + 1] = {NAME = 'btools (CLIENT)', DESC = 'Gives you building tools (DOES NOT REPLICATE)'}
CMDs[#CMDs + 1] = {NAME = 'f3x (CLIENT)', DESC = 'Gives you F3X building tools (DOES NOT REPLICATE)'}
CMDs[#CMDs + 1] = {NAME = 'partname / partpath', DESC = 'Allows you to click a part to see its path & name'}
CMDs[#CMDs + 1] = {NAME = 'delete [instance name] (CLIENT)', DESC = 'Removes any part with a certain name from the workspace (DOES NOT REPLICATE)'}
CMDs[#CMDs + 1] = {NAME = 'deleteclass / dc [class name] (CLIENT)', DESC = 'Removes any part with a certain classname from the workspace (DOES NOT REPLICATE)'}
CMDs[#CMDs + 1] = {NAME = 'lockworkspace / lockws', DESC = 'Locks the whole workspace'}
CMDs[#CMDs + 1] = {NAME = 'unlockworkspace / unlockws', DESC = 'Unlocks the whole workspace'}
CMDs[#CMDs + 1] = {NAME = 'invisibleparts / invisparts (CLIENT)', DESC = 'Shows invisible parts'}
CMDs[#CMDs + 1] = {NAME = 'uninvisibleparts / uninvisparts (CLIENT)', DESC = 'Makes parts affected by invisparts return to normal'}
CMDs[#CMDs + 1] = {NAME = 'deleteinvisparts / dip (CLIENT)', DESC = 'Deletes invisible parts'}
CMDs[#CMDs + 1] = {NAME = 'gotopart [part name]', DESC = 'Moves your character to a part or multiple parts'}
CMDs[#CMDs + 1] = {NAME = 'tweengotopart / tgotopart [part name]', DESC = 'Tweens your character to a part or multiple parts'}
CMDs[#CMDs + 1] = {NAME = 'gotopartclass / gpc [class name]', DESC = 'Moves your character to a part or multiple parts based on classname'}
CMDs[#CMDs + 1] = {NAME = 'tweengotopartclass / tgpc [class name]', DESC = 'Tweens your character to a part or multiple parts based on classname'}
CMDs[#CMDs + 1] = {NAME = 'gotomodel [part name]', DESC = 'Moves your character to a model or multiple models'}
CMDs[#CMDs + 1] = {NAME = 'tweengotomodel / tgotomodel [part name]', DESC = 'Tweens your character to a model or multiple models'}
CMDs[#CMDs + 1] = {NAME = 'gotopartdelay / gotomodeldelay [num]', DESC = 'Adjusts how quickly you teleport to each part (default is 0.1)'}
CMDs[#CMDs + 1] = {NAME = 'bringpart [part name] (CLIENT)', DESC = 'Moves a part or multiple parts to your character'}
CMDs[#CMDs + 1] = {NAME = 'bringpartclass / bpc [class name] (CLIENT)', DESC = 'Moves a part or multiple parts to your character based on classname'}
CMDs[#CMDs + 1] = {NAME = 'noclickdetectorlimits / nocdlimits', DESC = 'Sets all click detectors MaxActivationDistance to math.huge'}
CMDs[#CMDs + 1] = {NAME = 'fireclickdetectors / firecd [name]', DESC = 'Uses all click detectors in a game or uses the optional name'}
CMDs[#CMDs + 1] = {NAME = 'firetouchinterests / touchinterests [name]', DESC = 'Uses all touchinterests in a game or uses the optional name'}
CMDs[#CMDs + 1] = {NAME = 'noproximitypromptlimits / nopplimits', DESC = 'Sets all proximity prompts MaxActivationDistance to math.huge'}
CMDs[#CMDs + 1] = {NAME = 'fireproximityprompts / firepp [name]', DESC = 'Uses all proximity prompts in a game or uses the optional name'}
CMDs[#CMDs + 1] = {NAME = 'instantproximityprompts / instantpp', DESC = 'Disable the cooldown for proximity prompts'}
CMDs[#CMDs + 1] = {NAME = 'uninstantproximityprompts / uninstantpp', DESC = 'Undo the cooldown removal'}
CMDs[#CMDs + 1] = {NAME = 'disableproximityprompts / disablepp', DESC = 'Disables all proximity prompts'}
CMDs[#CMDs + 1] = {NAME = 'enableproximityprompts / enablepp', DESC = 'Undoes disableproximityprompts'}
CMDs[#CMDs + 1] = {NAME = 'tpunanchored / tpua [player]', DESC = 'Teleports unanchored parts to a player'}
CMDs[#CMDs + 1] = {NAME = 'freezeunanchored / freezeua', DESC = 'Freezes unanchored parts'}
CMDs[#CMDs + 1] = {NAME = 'thawunanchored / thawua / unfreezeua', DESC = 'Unfreezes unanchored parts'}
CMDs[#CMDs + 1] = {NAME = 'removeterrain / rterrain / noterrain', DESC = 'Removes all terrain'}
CMDs[#CMDs + 1] = {NAME = 'clearnilinstances / nonilinstances / cni', DESC = 'Removes nil instances'}
CMDs[#CMDs + 1] = {NAME = 'destroyheight / dh [num]', DESC = 'Sets FallenPartsDestroyHeight'}
CMDs[#CMDs + 1] = {NAME = 'fakeout', DESC = 'Tp to the void and then back (useful to kill people attached to you)'}
CMDs[#CMDs + 1] = {NAME = 'antivoid', DESC = 'Prevents you from falling into the void by launching you upwards'}
CMDs[#CMDs + 1] = {NAME = 'unantivoid / noantivoid', DESC = 'Disables antivoid'}
CMDs[#CMDs + 1] = {NAME = '', DESC = ''}
CMDs[#CMDs + 1] = {NAME = 'fullbright / fb (CLIENT)', DESC = 'Makes the map brighter / more visible'}
CMDs[#CMDs + 1] = {NAME = 'unfullbright / unfb (CLIENT)', DESC = 'Undoes fullbright'}
CMDs[#CMDs + 1] = {NAME = 'loopfullbright / loopfb (CLIENT)', DESC = 'Makes the map brighter / more visible but looped'}
CMDs[#CMDs + 1] = {NAME = 'unloopfullbright / unloopfb', DESC = 'Unloops and undoes fullbright'}
CMDs[#CMDs + 1] = {NAME = 'ambient [num] [num] [num] (CLIENT)', DESC = 'Changes ambient'}
CMDs[#CMDs + 1] = {NAME = 'unambient (CLIENT)', DESC = 'Undoes ambient'}
CMDs[#CMDs + 1] = {NAME = 'day (CLIENT)', DESC = 'Changes the time to day for the client'}
CMDs[#CMDs + 1] = {NAME = 'night (CLIENT)', DESC = 'Changes the time to night for the client'}
CMDs[#CMDs + 1] = {NAME = 'time [num] (CLIENT)', DESC = 'Sets the time of day to (num) for the client'}
CMDs[#CMDs + 1] = {NAME = 'nofog (CLIENT)', DESC = 'Removes fog'}
CMDs[#CMDs + 1] = {NAME = 'brightness [num] (CLIENT)', DESC = 'Changes the brightness lighting property'}
CMDs[#CMDs + 1] = {NAME = 'dncycle [step] [delay] (CLIENT)', DESC = 'Starts day and night cycle'}
CMDs[#CMDs + 1] = {NAME = 'undncycle (CLIENT)', DESC = 'Stops day and night cycle'}
CMDs[#CMDs + 1] = {NAME = 'globalshadows / gshadows (CLIENT)', DESC = 'Enables global shadows'}
CMDs[#CMDs + 1] = {NAME = 'unglobalshadows / ungshadows (CLIENT)', DESC = 'Disables global shadows'}
CMDs[#CMDs + 1] = {NAME = 'restorelighting / rlighting', DESC = 'Restores Lighting properties'}
CMDs[#CMDs + 1] = {NAME = 'light [radius] [brightness] (CLIENT)', DESC = 'Gives your player dynamic light'}
CMDs[#CMDs + 1] = {NAME = 'nolight / unlight [all] (CLIENT)', DESC = 'Removes dynamic lights from your character. If true, removes all PointLights'}
CMDs[#CMDs + 1] = {NAME = 'deletelighting / dlighting', DESC = 'Deletes Lighting properties'}
CMDs[#CMDs + 1] = {NAME = '', DESC = ''}
CMDs[#CMDs + 1] = {NAME = 'inspect / examine [player]', DESC = 'Opens InspectMenu for a certain player'}
CMDs[#CMDs + 1] = {NAME = 'age [player]', DESC = 'Tells you the age of a player'}
CMDs[#CMDs + 1] = {NAME = 'chatage [player]', DESC = 'Chats the age of a player'}
CMDs[#CMDs + 1] = {NAME = 'joindate / jd [player]', DESC = 'Tells you the date the player joined Roblox'}
CMDs[#CMDs + 1] = {NAME = 'chatjoindate / cjd [player]', DESC = 'Chats the date the player joined Roblox'}
CMDs[#CMDs + 1] = {NAME = 'copyname / copyuser [player]', DESC = 'Copies a players full username to your clipboard'}
CMDs[#CMDs + 1] = {NAME = 'userid / id [player]', DESC = 'Notifies a players user ID'}
CMDs[#CMDs + 1] = {NAME = 'copyplaceid / placeid', DESC = 'Copies the current place id to your clipboard'}
CMDs[#CMDs + 1] = {NAME = 'copygameid / gameid', DESC = 'Copies the current game id to your clipboard'}
CMDs[#CMDs + 1] = {NAME = 'copyuserid / copyid [player]', DESC = 'Copies a players user ID to your clipboard'}
CMDs[#CMDs + 1] = {NAME = 'appearanceid / aid [player]', DESC = 'Notifies a players appearance ID'}
CMDs[#CMDs + 1] = {NAME = 'copyappearanceid / caid [player]', DESC = 'Copies a players appearance ID to your clipboard'}
CMDs[#CMDs + 1] = {NAME = 'agecheck [player]', DESC = 'Check if a player did age verification'}
CMDs[#CMDs + 1] = {NAME = 'bang [player] [speed]', DESC = 'owo'}
CMDs[#CMDs + 1] = {NAME = 'unbang', DESC = 'uwu'}
CMDs[#CMDs + 1] = {NAME = 'jerk', DESC = 'Makes you jork it'}
CMDs[#CMDs + 1] = {NAME = 'scare / spook [player]', DESC = 'Teleports in front of a player for half a second'}
CMDs[#CMDs + 1] = {NAME = 'carpet [player]', DESC = 'Be someones carpet'}
CMDs[#CMDs + 1] = {NAME = 'uncarpet', DESC = 'Undoes carpet'}
CMDs[#CMDs + 1] = {NAME = 'friend [player]', DESC = 'Sends a friend request to certain players'}
CMDs[#CMDs + 1] = {NAME = 'unfriend [player]', DESC = 'Unfriends certain players'}
CMDs[#CMDs + 1] = {NAME = 'headsit [player]', DESC = 'Sit on a players head'}
CMDs[#CMDs + 1] = {NAME = 'walkto / follow [player]', DESC = 'Follow a player'}
CMDs[#CMDs + 1] = {NAME = 'pathfindwalkto / pathfindfollow [player]', DESC = 'Follow a player using pathfinding'}
CMDs[#CMDs + 1] = {NAME = 'pathfindwalktowaypoint / pathfindwalktowp [waypoint]', DESC = 'Walk to a waypoint using pathfinding'}
CMDs[#CMDs + 1] = {NAME = 'unwalkto / unfollow', DESC = 'Stops following a player'}
CMDs[#CMDs + 1] = {NAME = 'orbit [player] [speed] [distance]', DESC = 'Makes your character orbit around a player with an optional speed and an optional distance'}
CMDs[#CMDs + 1] = {NAME = 'unorbit', DESC = 'Disables orbit'}
CMDs[#CMDs + 1] = {NAME = 'stareat / stare [player]', DESC = 'Stare / look at a player'}
CMDs[#CMDs + 1] = {NAME = 'unstareat / unstare [player]', DESC = 'Disables stareat'}
CMDs[#CMDs + 1] = {NAME = 'rolewatch [group id] [role name]', DESC = 'Notify if someone from a watched group joins the server'}
CMDs[#CMDs + 1] = {NAME = 'rolewatchstop / unrolewatch', DESC = 'Disable Rolewatch'}
CMDs[#CMDs + 1] = {NAME = 'rolewatchleave', DESC = 'Toggle if you should leave the game if someone from a watched group joins the server'}
CMDs[#CMDs + 1] = {NAME = 'staffwatch', DESC = 'Notify if a staff member of the game joins the server'}
CMDs[#CMDs + 1] = {NAME = 'unstaffwatch', DESC = 'Disable Staffwatch'}
CMDs[#CMDs + 1] = {NAME = 'findfriendgroups', DESC = 'Notifies you if any players are friends with each other'}
CMDs[#CMDs + 1] = {NAME = 'handlekill / hkill [player] [radius] (TOOL)', DESC = 'Kills a player using tool damage (YOU NEED A TOOL)'}
CMDs[#CMDs + 1] = {NAME = 'fling', DESC = 'Flings anyone you touch'}
CMDs[#CMDs + 1] = {NAME = 'unfling', DESC = 'Disables the fling command'}
CMDs[#CMDs + 1] = {NAME = 'flyfling [speed]', DESC = 'Basically the invisfling command but not invisible'}
CMDs[#CMDs + 1] = {NAME = 'unflyfling', DESC = 'Disables the flyfling command'}
CMDs[#CMDs + 1] = {NAME = 'walkfling', DESC = 'Basically fling but no spinning'}
CMDs[#CMDs + 1] = {NAME = 'unwalkfling / nowalkfling', DESC = 'Disables walkfling'}
CMDs[#CMDs + 1] = {NAME = 'invisfling', DESC = 'Enables invisible fling (the invis part is patched, try using the god command before using this)'}
CMDs[#CMDs + 1] = {NAME = 'antifling', DESC = 'Disables player collisions to prevent you from being flung'}
CMDs[#CMDs + 1] = {NAME = 'unantifling', DESC = 'Disables antifling'}
CMDs[#CMDs + 1] = {NAME = 'loopoof', DESC = 'Loops everyones character sounds (everyone can hear)'}
CMDs[#CMDs + 1] = {NAME = 'unloopoof', DESC = 'Stops the oof chaos'}
CMDs[#CMDs + 1] = {NAME = 'muteboombox / mutebb [player]', DESC = 'Mutes someones boombox'}
CMDs[#CMDs + 1] = {NAME = 'unmuteboombox / unmutebb [player]', DESC = 'Unmutes someones boombox'}
CMDs[#CMDs + 1] = {NAME = 'killsounds', DESC = 'Destroys all sounds'}
CMDs[#CMDs + 1] = {NAME = 'loopkillsounds', DESC = 'Destroys all sounds and future sounds'}
CMDs[#CMDs + 1] = {NAME = 'unloopkillsounds', DESC = 'Disables loopkillsounds'}
CMDs[#CMDs + 1] = {NAME = 'stopsounds', DESC = 'Stops all sounds'}
CMDs[#CMDs + 1] = {NAME = 'pausesounds', DESC = 'Pauses all sounds'}
CMDs[#CMDs + 1] = {NAME = 'playsounds', DESC = 'Plays all sounds'}
CMDs[#CMDs + 1] = {NAME = 'hitboxes', DESC = 'Shows all rendered bounding boxes'}
CMDs[#CMDs + 1] = {NAME = 'unhitboxes', DESC = 'Stops showing all rendered bounding boxes'}
CMDs[#CMDs + 1] = {NAME = 'hitbox [player] [size] [transparency]', DESC = 'Expands the hitbox for players HumanoidRootPart (default is 1)'}
CMDs[#CMDs + 1] = {NAME = 'headsize [player] [size]', DESC = 'Expands the head size for players Head (default is 1)'}
CMDs[#CMDs + 1] = {NAME = '', DESC = ''}
CMDs[#CMDs + 1] = {NAME = 'reset', DESC = 'Resets your character normally'}
CMDs[#CMDs + 1] = {NAME = 'respawn', DESC = 'Respawns you'}
CMDs[#CMDs + 1] = {NAME = 'refresh / re', DESC = 'Respawns and brings you back to the same position'}
CMDs[#CMDs + 1] = {NAME = 'god', DESC = 'Makes your character difficult to kill in most games'}
CMDs[#CMDs + 1] = {NAME = 'invisible / invis', DESC = 'Makes you invisible to other players'}
CMDs[#CMDs + 1] = {NAME = 'visible / vis', DESC = 'Makes you visible to other players'}
CMDs[#CMDs + 1] = {NAME = 'toolinvisible / toolinvis / tinvis', DESC = 'Makes you invisible to other players and able to use tools'}
CMDs[#CMDs + 1] = {NAME = 'speed / ws / walkspeed [num]', DESC = 'Change your walkspeed (default is 16)'}
CMDs[#CMDs + 1] = {NAME = 'spoofspeed / spoofws [num]', DESC = 'Spoofs your WalkSpeed on the Client'}
CMDs[#CMDs + 1] = {NAME = 'loopspeed / loopws [num]', DESC = 'Loops your walkspeed'}
CMDs[#CMDs + 1] = {NAME = 'unloopspeed / unloopws', DESC = 'Turns off loopspeed'}
CMDs[#CMDs + 1] = {NAME = 'hipheight / hheight [num]', DESC = 'Adjusts hip height'}
CMDs[#CMDs + 1] = {NAME = 'jumppower / jpower / jp [num]', DESC = 'Change a players jump height (default is 50)'}
CMDs[#CMDs + 1] = {NAME = 'spoofjumppower / spoofjp [num]', DESC = 'Spoofs your JumpPower on the Client'}
CMDs[#CMDs + 1] = {NAME = 'loopjumppower / loopjp [num]', DESC = 'Loops your jump height'}
CMDs[#CMDs + 1] = {NAME = 'unloopjumppower / unloopjp', DESC = 'Turns off loopjumppower'}
CMDs[#CMDs + 1] = {NAME = 'maxslopeangle / msa [num]', DESC = 'Adjusts MaxSlopeAngle'}
CMDs[#CMDs + 1] = {NAME = 'gravity / grav [num] (CLIENT)', DESC = 'Change your gravity'}
CMDs[#CMDs + 1] = {NAME = 'sit', DESC = 'Makes your character sit'}
CMDs[#CMDs + 1] = {NAME = 'lay / laydown', DESC = 'Makes your character lay down'}
CMDs[#CMDs + 1] = {NAME = 'climb', DESC = 'Climb on nothing'}
CMDs[#CMDs + 1] = {NAME = 'unclimb', DESC = 'Stop climbing'}
CMDs[#CMDs + 1] = {NAME = 'sitwalk', DESC = 'Makes your character sit while still being able to walk'}
CMDs[#CMDs + 1] = {NAME = 'unsitwalk', DESC = 'Disables sitwalk'}
CMDs[#CMDs + 1] = {NAME = 'nosit', DESC = 'Prevents your character from sitting'}
CMDs[#CMDs + 1] = {NAME = 'unnosit', DESC = 'Disables nosit'}
CMDs[#CMDs + 1] = {NAME = 'jump', DESC = 'Makes your character jump'}
CMDs[#CMDs + 1] = {NAME = 'infinitejump / infjump', DESC = 'Allows you to climb into the air by repeatedly pressing jump'}
CMDs[#CMDs + 1] = {NAME = 'uninfinitejump / uninfjump', DESC = 'Disables infinitejump'}
CMDs[#CMDs + 1] = {NAME = 'flyjump', DESC = 'Infinite jump that continuously flies upward just by holding the jump button'}
CMDs[#CMDs + 1] = {NAME = 'unflyjump', DESC = 'Disables flyjump'}
CMDs[#CMDs + 1] = {NAME = 'autojump / ajump', DESC = 'Automatically jumps when you run into an object'}
CMDs[#CMDs + 1] = {NAME = 'unautojump / unajump', DESC = 'Disables autojump'}
CMDs[#CMDs + 1] = {NAME = 'edgejump / ejump', DESC = 'Automatically jumps when you get to the edge of an object'}
CMDs[#CMDs + 1] = {NAME = 'unedgejump / unejump', DESC = 'Disables edgejump'}
CMDs[#CMDs + 1] = {NAME = 'bunnyhop / bhop', DESC = 'Causes you to keep jumping even without holding jump'}
CMDs[#CMDs + 1] = {NAME = 'unbunnyhop / unbhop', DESC = 'Disables bunnyhop'}
CMDs[#CMDs + 1] = {NAME = 'platformstand / stun', DESC = 'Enables PlatformStand'}
CMDs[#CMDs + 1] = {NAME = 'unplatformstand / unstun', DESC = 'Disables PlatformStand'}
CMDs[#CMDs + 1] = {NAME = 'norotate / noautorotate', DESC = 'Disables AutoRotate'}
CMDs[#CMDs + 1] = {NAME = 'unnorotate / autorotate', DESC = 'Enables AutoRotate'}
CMDs[#CMDs + 1] = {NAME = 'enablestate [StateType]', DESC = 'Enables a humanoid state type'}
CMDs[#CMDs + 1] = {NAME = 'disablestate [StateType]', DESC = 'Disables a humanoid state type'}
CMDs[#CMDs + 1] = {NAME = 'team [team name] (CLIENT)', DESC = 'Changes your team. Sometimes fools LocalScripts.'}
CMDs[#CMDs + 1] = {NAME = 'nobillboardgui / nobgui / noname', DESC = 'Removes billboard and surface GUIs from your players (i.e. name GUIs at cafes)'}
CMDs[#CMDs + 1] = {NAME = 'loopnobgui / loopnoname', DESC = 'Loop removes billboard and surface GUIs from your players (i.e. name GUIs at cafes)'}
CMDs[#CMDs + 1] = {NAME = 'unloopnobgui / unloopnoname', DESC = 'Disables loopnobgui'}
CMDs[#CMDs + 1] = {NAME = 'noarms', DESC = 'Removes your arms'}
CMDs[#CMDs + 1] = {NAME = 'nolegs', DESC = 'Removes your legs'}
CMDs[#CMDs + 1] = {NAME = 'nolimbs', DESC = 'Removes your limbs'}
CMDs[#CMDs + 1] = {NAME = 'nohead / headless (CLIENT)', DESC = 'Hides your head'}
CMDs[#CMDs + 1] = {NAME = 'rehead / unheadless (CLIENT)', DESC = 'Shows your head'}
CMDs[#CMDs + 1] = {NAME = 'naked (CLIENT)', DESC = 'Removes your clothing'}
CMDs[#CMDs + 1] = {NAME = 'noface / removeface', DESC = 'Removes your face'}
CMDs[#CMDs + 1] = {NAME = 'blockhead', DESC = 'Turns your head into a block'}
CMDs[#CMDs + 1] = {NAME = 'blockhats', DESC = 'Turns your hats into blocks'}
CMDs[#CMDs + 1] = {NAME = 'blocktool', DESC = 'Turns the currently selected tool into a block'}
CMDs[#CMDs + 1] = {NAME = 'creeper', DESC = 'Makes you look like a creeper'}
CMDs[#CMDs + 1] = {NAME = 'drophats', DESC = 'Drops your hats'}
CMDs[#CMDs + 1] = {NAME = 'nohats / deletehats / rhats', DESC = 'Deletes your hats'}
CMDs[#CMDs + 1] = {NAME = 'hatspin / spinhats [speed]', DESC = 'Spins your characters accessories'}
CMDs[#CMDs + 1] = {NAME = 'unhatspin / unspinhats', DESC = 'Undoes spinhats'}
CMDs[#CMDs + 1] = {NAME = 'clearhats / cleanhats', DESC = 'Clears hats in the workspace'}
CMDs[#CMDs + 1] = {NAME = 'chardelete / cd [instance name]', DESC = 'Removes any part with a certain name from your character'}
CMDs[#CMDs + 1] = {NAME = 'chardeleteclass / cdc [class name]', DESC = 'Removes any part with a certain classname from your character'}
CMDs[#CMDs + 1] = {NAME = 'deletevelocity / dv / removeforces', DESC = 'Removes any velocity / force instances in your character'}
CMDs[#CMDs + 1] = {NAME = 'weaken [num]', DESC = 'Makes your character less dense via CustomPhysicalProperties'}
CMDs[#CMDs + 1] = {NAME = 'unweaken', DESC = 'Sets your characters CustomPhysicalProperties to default'}
CMDs[#CMDs + 1] = {NAME = 'strengthen [num]', DESC = 'Makes your character more dense via CustomPhysicalProperties'}
CMDs[#CMDs + 1] = {NAME = 'unstrengthen', DESC = 'Sets your characters CustomPhysicalProperties to default'}
CMDs[#CMDs + 1] = {NAME = 'breakvelocity', DESC = 'Sets your characters velocity to 0'}
CMDs[#CMDs + 1] = {NAME = 'spin [speed]', DESC = 'Spins your character'}
CMDs[#CMDs + 1] = {NAME = 'unspin', DESC = 'Disables spin'}
CMDs[#CMDs + 1] = {NAME = 'split', DESC = 'Splits your character in half'}
CMDs[#CMDs + 1] = {NAME = 'nilchar', DESC = 'Sets your characters parent to nil'}
CMDs[#CMDs + 1] = {NAME = 'unnilchar / nonilchar', DESC = 'Sets your characters parent to workspace'}
CMDs[#CMDs + 1] = {NAME = 'noroot / removeroot / rroot', DESC = 'Removes your characters HumanoidRootPart'}
CMDs[#CMDs + 1] = {NAME = 'replaceroot', DESC = 'Replaces your characters HumanoidRootPart'}
CMDs[#CMDs + 1] = {NAME = 'clearcharappearance / clearchar / clrchar', DESC = 'Removes all accessory, shirt, pants, charactermesh, and bodycolors'}
CMDs[#CMDs + 1] = {NAME = 'tpwalk / teleportwalk [num]', DESC = 'Teleports you to your move direction'}
CMDs[#CMDs + 1] = {NAME = 'untpwalk / unteleportwalk', DESC = 'Undoes tpwalk / teleportwalk'}
CMDs[#CMDs + 1] = {NAME = 'infpathtools', DESC = 'Makes your tools go in a infinity path'}
CMDs[#CMDs + 1] = {NAME = 'uninfpathtools', DESC = 'Stops infpathtools command'}
CMDs[#CMDs + 1] = {NAME = 'trip [num] [volatile]', DESC = 'Makes your character fall over (higher num = more velocity/force)'}
CMDs[#CMDs + 1] = {NAME = 'wallwalk / walkonwalls', DESC = 'Walk on walls'}
CMDs[#CMDs + 1] = {NAME = 'promptr6', DESC = 'Prompts the game to switch your rig type to R6'}
CMDs[#CMDs + 1] = {NAME = 'promptr15', DESC = 'Prompts the game to switch your rig type to R15'}
CMDs[#CMDs + 1] = {NAME = '', DESC = ''}
CMDs[#CMDs + 1] = {NAME = 'animation / anim [ID] [speed] [overlay]', DESC = 'Makes your character perform an animation (must be an animation on the marketplace or by Roblox/StickMasterLuke to replicate)'}
CMDs[#CMDs + 1] = {NAME = 'emote / em [ID] [speed]', DESC = 'Makes your character perform an emote (must be on the marketplace or by Roblox/StickMasterLuke to replicate)'}
CMDs[#CMDs + 1] = {NAME = 'dance', DESC = 'Makes you  d a n c e'}
CMDs[#CMDs + 1] = {NAME = 'undance', DESC = 'Stops dance animations'}
CMDs[#CMDs + 1] = {NAME = 'defemote [emote]', DESC = 'Plays default emote'}
CMDs[#CMDs + 1] = {NAME = 'spasm', DESC = 'Makes you  c r a z y'}
CMDs[#CMDs + 1] = {NAME = 'unspasm', DESC = 'Stops spasm'}
CMDs[#CMDs + 1] = {NAME = 'headthrow', DESC = 'Simply makes you throw your head'}
CMDs[#CMDs + 1] = {NAME = 'hug', DESC = 'Makes you hug'}
CMDs[#CMDs + 1] = {NAME = 'unhug', DESC = 'Stops hugging'}
CMDs[#CMDs + 1] = {NAME = 'noanim', DESC = 'Disables your animations'}
CMDs[#CMDs + 1] = {NAME = 'reanim', DESC = 'Restores your animations'}
CMDs[#CMDs + 1] = {NAME = 'animspeed [num]', DESC = 'Changes the speed of your current animation'}
CMDs[#CMDs + 1] = {NAME = 'copyanimation / copyanim / copyemote [player]', DESC = 'Copies someone elses animation'}
CMDs[#CMDs + 1] = {NAME = 'copyanimationid / copyanimid / copyemoteid [player]', DESC = 'Copies your AnimationId or someone elses to your clipboard'}
CMDs[#CMDs + 1] = {NAME = 'loopanimation / loopanim', DESC = 'Loops your current animation'}
CMDs[#CMDs + 1] = {NAME = 'stopanimations / stopanims', DESC = 'Stops running animations'}
CMDs[#CMDs + 1] = {NAME = 'refreshanimations / refreshanims', DESC = 'Refreshes animations'}
CMDs[#CMDs + 1] = {NAME = 'allowcustomanim / allowcustomanimations', DESC = 'Lets you use custom animation packs instead'}
CMDs[#CMDs + 1] = {NAME = 'unallowcustomanim / unallowcustomanimations', DESC = 'Doesnt let you use custom animation packs instead'}
CMDs[#CMDs + 1] = {NAME = '', DESC = ''}
CMDs[#CMDs + 1] = {NAME = 'autoclick [click delay] [release delay]', DESC = 'Automatically clicks your mouse with a set delay'}
CMDs[#CMDs + 1] = {NAME = 'unautoclick / noautoclick', DESC = 'Turns off autoclick'}
CMDs[#CMDs + 1] = {NAME = 'autokeypress [key] [down delay] [up delay]', DESC = 'Automatically presses a key with a set delay'}
CMDs[#CMDs + 1] = {NAME = 'unautokeypress', DESC = 'Stops autokeypress'}
CMDs[#CMDs + 1] = {NAME = 'hovername', DESC = 'Shows a players username when your mouse is hovered over them'}
CMDs[#CMDs + 1] = {NAME = 'unhovername / nohovername', DESC = 'Turns off hovername'}
CMDs[#CMDs + 1] = {NAME = 'mousesensitivity / ms [0-10]', DESC = 'Sets your mouse sensitivity (affects first person and right click drag) (default is 1)'}
CMDs[#CMDs + 1] = {NAME = 'clickdelete', DESC = 'Go to Settings > Keybinds > Add for click delete'}
CMDs[#CMDs + 1] = {NAME = 'clickteleport', DESC = 'Go to Settings > Keybinds > Add for click teleport'}
CMDs[#CMDs + 1] = {NAME = 'clickfor', DESC = 'Click a player to run (click type) (player)'}
CMDs[#CMDs + 1] = {NAME = 'unclickfor', DESC = 'Disables clickfor'}
CMDs[#CMDs + 1] = {NAME = 'clicktype [type]', DESC = 'Sets click type'}
CMDs[#CMDs + 1] = {NAME = 'mouseteleport / mousetp', DESC = 'Teleports your character to your mouse. This is recommended as a keybind'}
CMDs[#CMDs + 1] = {NAME = '', DESC = ''}
CMDs[#CMDs + 1] = {NAME = 'tools', DESC = 'Copies tools from ReplicatedStorage and Lighting'}
CMDs[#CMDs + 1] = {NAME = 'notools / removetools / deletetools', DESC = 'Removes tools from character and backpack'}
CMDs[#CMDs + 1] = {NAME = 'deleteselectedtool / dst', DESC = 'Removes any currently selected tools'}
CMDs[#CMDs + 1] = {NAME = 'grabtools', DESC = 'Automatically get tools that are dropped'}
CMDs[#CMDs + 1] = {NAME = 'ungrabtools / nograbtools', DESC = 'Disables grabtools'}
CMDs[#CMDs + 1] = {NAME = 'copytools [player] (CLIENT)', DESC = 'Copies a players tools'}
CMDs[#CMDs + 1] = {NAME = 'viewbackpack / viewbp [player]', DESC = 'View the tools in a players backpack'}
CMDs[#CMDs + 1] = {NAME = 'dupetools / clonetools [num]', DESC = 'Duplicates your inventory tools a set amount of times'}
CMDs[#CMDs + 1] = {NAME = 'droptools', DESC = 'Drops your tools'}
CMDs[#CMDs + 1] = {NAME = 'droppabletools', DESC = 'Makes your tools droppable'}
CMDs[#CMDs + 1] = {NAME = 'equiptools', DESC = 'Equips every tool in your inventory at once'}
CMDs[#CMDs + 1] = {NAME = 'unequiptools', DESC = 'Unequips every tool you are currently holding at once'}
CMDs[#CMDs + 1] = {NAME = 'removespecifictool [name]', DESC = 'Automatically remove a specific tool from your inventory'}
CMDs[#CMDs + 1] = {NAME = 'unremovespecifictool [name]', DESC = 'Stops removing a specific tool from your inventory'}
CMDs[#CMDs + 1] = {NAME = 'clearremovespecifictool', DESC = 'Stop removing all specific tools from your inventory'}
CMDs[#CMDs + 1] = {NAME = 'reach [num]', DESC = 'Increases the hitbox of your held tool'}
CMDs[#CMDs + 1] = {NAME = 'boxreach [num]', DESC = 'Increases the hitbox of your held tool in a box shape'}
CMDs[#CMDs + 1] = {NAME = 'unreach / noreach', DESC = 'Turns off reach'}
CMDs[#CMDs + 1] = {NAME = 'grippos [X Y Z]', DESC = 'Changes your current tools grip position'}
CMDs[#CMDs + 1] = {NAME = 'usetools [amount] [delay]', DESC = 'Activates all tools in your backpack at the same time'}
CMDs[#CMDs + 1] = {NAME = '', DESC = ''}
CMDs[#CMDs + 1] = {NAME = 'addalias [cmd] [alias]', DESC = 'Adds an alias to a command'}
CMDs[#CMDs + 1] = {NAME = 'removealias [alias]', DESC = 'Removes a custom alias'}
CMDs[#CMDs + 1] = {NAME = 'clraliases', DESC = 'Removes all custom aliases'}
CMDs[#CMDs + 1] = {NAME = '', DESC = ''}
CMDs[#CMDs + 1] = {NAME = 'addplugin / plugin [name]', DESC = 'Add a plugin via command'}
CMDs[#CMDs + 1] = {NAME = 'removeplugin / deleteplugin [name]', DESC = 'Remove a plugin via command'}
CMDs[#CMDs + 1] = {NAME = 'reloadplugin [name]', DESC = 'Reloads a plugin'}
CMDs[#CMDs + 1] = {NAME = 'addallplugins / loadallplugins', DESC = 'Adds all available plugins from the workspace folder'}
-- wait()

for i = 1, #CMDs do
	local newcmd = Example:Clone()
	newcmd.Parent = CMDsF
	newcmd.Visible = false
	newcmd.Text = CMDs[i].NAME
	newcmd.Name = "CMD"
	table.insert(text1, newcmd)
	if CMDs[i].DESC ~= "" then
		newcmd:SetAttribute("Title", CMDs[i].NAME)
		newcmd:SetAttribute("Desc", CMDs[i].DESC)
		newcmd.MouseButton1Down:Connect(function()
			if not IsOnMobile and newcmd.Visible and newcmd.TextTransparency == 0 then
				local currentText = Cmdbar.Text
				Cmdbar:CaptureFocus()
				autoComplete(newcmd.Text, currentText)
				maximizeHolder()
			end
		end)
	end
end

IndexContents("", true)

function checkTT()
	local t
	local guisAtPosition = COREGUI:GetGuiObjectsAtPosition(IYMouse.X, IYMouse.Y)

	for _, gui in pairs(guisAtPosition) do
		if gui.Parent == CMDsF then
			t = gui
		end
	end

	if t ~= nil and t:GetAttribute("Title") ~= nil then
		local x = IYMouse.X
		local y = IYMouse.Y
		local xP
		local yP
		if IYMouse.X > 200 then
			xP = x - 201
		else
			xP = x + 21
		end
		if IYMouse.Y > (IYMouse.ViewSizeY-96) then
			yP = y - 97
		else
			yP = y
		end
		Tooltip.Position = UDim2.new(0, xP, 0, yP)
		Description.Text = t:GetAttribute("Desc")
		if t:GetAttribute("Title") ~= nil then
			Title_3.Text = t:GetAttribute("Title")
		else
			Title_3.Text = ''
		end
		Tooltip.Visible = true
	else
		Tooltip.Visible = false
	end
end

function FindInTable(tbl,val)
	if tbl == nil then return false end
	for _,v in pairs(tbl) do
		if v == val then return true end
	end 
	return false
end

function GetInTable(Table, Name)
	for i = 1, #Table do
		if Table[i] == Name then
			return i
		end
	end
	return false
end

function respawn(plr)
	if invisRunning then TurnVisible() end
    local char = plr.Character
    local hum = char:FindFirstChildWhichIsA("Humanoid")
	local archive = workspace.FallenPartsDestroyHeight
	local camType = workspace.CurrentCamera.CameraType
	workspace.CurrentCamera.CameraType = Enum.CameraType.Scriptable
	workspace.FallenPartsDestroyHeight = 0/0
    getRoot(char).Position = Vector3.yAxis * archive
	task.wait(plr:GetNetworkPing())
	workspace.FallenPartsDestroyHeight = archive
	repeat task.wait() until not char.Parent or not hum.Parent or (hum and hum.Health <= 0)
	if hum then
		hum:SetStateEnabled(Enum.HumanoidStateType.Dead, true)
	end
end

local refreshCmd = false
function refresh(plr)
	refreshCmd = true
	local root = getRoot(plr.Character)
	local pos = root.CFrame
	local pos1 = workspace.CurrentCamera.CFrame
	respawn(plr)
	task.spawn(function()
		local char = plr.CharacterAdded:Wait()
		local humanoid = char:FindFirstChildOfClass("Humanoid")
		while not humanoid do
			wait()
			humanoid = char:FindFirstChildOfClass("Humanoid")
		end
		humanoid.RootPart.CFrame, workspace.CurrentCamera.CFrame = pos, task.wait() and pos1
		refreshCmd = false
	end)
end

local lastDeath

function onDied()
	task.spawn(function()
		if pcall(function() Players.LocalPlayer.Character:FindFirstChildOfClass('Humanoid') end) and Players.LocalPlayer.Character:FindFirstChildOfClass('Humanoid') then
			Players.LocalPlayer.Character:FindFirstChildOfClass('Humanoid').Died:Connect(function()
				if getRoot(Players.LocalPlayer.Character) then
					lastDeath = getRoot(Players.LocalPlayer.Character).CFrame
				end
			end)
		else
			wait(2)
			onDied()
		end
	end)
end

isClipped = true
spDelay = 0.1
Players.LocalPlayer.CharacterAdded:Connect(function()
	NOFLY()
	floating = false

	if not isClipped then
		execCmd('clip')
	end

	repeat wait() until getRoot(Players.LocalPlayer.Character)

	pcall(function()
		if spawnpoint and not refreshCmd and spawnpos ~= nil then
			wait(spDelay)
			getRoot(Players.LocalPlayer.Character).CFrame = spawnpos
		end
	end)

	onDied()
end)

onDied()

local booly = {
    truthy = { ["true"] = true, ["t"] = true, ["1"] = true, ["yes"] = true, ["y"] = true, ["on"] = true, ["enable"] = true, ["enabled"] = true },
    falsy = { ["false"] = true, ["f"] = true, ["0"] = true, ["no"] = true, ["n"] = true, ["off"] = true, ["disable"] = true, ["disabled"] = true },
}

function parseBoolean(raw, default)
    raw = tostring(raw):lower()
    if booly.truthy[raw] then return true end
    if booly.falsy[raw] then return false end
    return default or false
end

function getstring(begin, args)
    return table.concat(args or cargs, " ", begin)
end

findCmd=function(cmd_name)
	for i,v in pairs(cmds)do
		if v.NAME:lower()==cmd_name:lower() or FindInTable(v.ALIAS,cmd_name:lower()) then
			return v
		end
	end
	return customAlias[cmd_name:lower()]
end

function splitString(str,delim)
	local broken = {}
	if delim == nil then delim = "," end
	for w in string.gmatch(str,"[^"..delim.."]+") do
		table.insert(broken,w)
	end
	return broken
end

cmdHistory = {}
local lastCmds = {}
local historyCount = 0
local split=" "
local lastBreakTime = 0
function execCmd(cmdStr,speaker,store)
	cmdStr = cmdStr:gsub("%s+$", "")
	task.spawn(function()
		local rawCmdStr = cmdStr
		cmdStr = string.gsub(cmdStr, "\\\\", "%%BackSlash%%")

		local commandsToRun = splitString(cmdStr, "\\")
		for i, v in pairs(commandsToRun) do
			v = string.gsub(v, "%%BackSlash%%", "\\")
			local x, y, num = v:find("^(%d+)%^")
			local cmdDelay = 0
			local infTimes = false

			if num then
				v = v:sub(y + 1)
				local x, y, del = v:find("^([%d%.]+)%^")
				if del then
					v = v:sub(y + 1)
					cmdDelay = tonumber(del) or 0
				end
			else
				local x, y = v:find("^inf%^")
				if x then
					infTimes = true
					v = v:sub(y + 1)
					local x, y, del = v:find("^([%d%.]+)%^")
					if del then
						v = v:sub(y + 1)
						del = tonumber(del) or 1
						cmdDelay = (del > 0 and del or 1)
					else
						cmdDelay = 1
					end
				end
			end
			num = tonumber(num or 1)

			if v:sub(1, 1) == "!" then
				local chunks = splitString(v:sub(2), split)
				if chunks[1] and lastCmds[chunks[1]] then v = lastCmds[chunks[1]] end
			end

			local args = splitString(v, split)
			local cmdName = args[1]
			local cmd = findCmd(cmdName)
			if cmd then
				table.remove(args, 1)
				cargs = args
				if not speaker then speaker = Players.LocalPlayer end

				if store then
					if speaker == Players.LocalPlayer then
						if cmdHistory[1] ~= rawCmdStr and rawCmdStr:sub(1, 11) ~= "lastcommand" and rawCmdStr:sub(1, 7) ~= "lastcmd" then
							table.insert(cmdHistory, 1, rawCmdStr)
						end
					end
					if #cmdHistory > 30 then table.remove(cmdHistory) end

					lastCmds[cmdName] = v
				end

				local cmdStartTime = tick()
				if infTimes then
					while lastBreakTime < cmdStartTime do
						local success, err = pcall(cmd.FUNC, args, speaker)
						if not success and _G.IY_DEBUG then
							warn("Command Error:", cmdName, err)
						end
						wait(cmdDelay)
					end
				else
					for rep = 1, num do
						if lastBreakTime > cmdStartTime then break end
						local success, err = pcall(cmd.FUNC, args, speaker)
						if not success and _G.IY_DEBUG then
							warn("Command Error:", cmdName, err)
							notify("Command Error: " .. cmdName, "Check console")
						end
						if success and type(err) == "string" and not table.find(args, "nonotify") then
							notify("Command: " .. cmdName, err)
						end
						if cmdDelay ~= 0 then wait(cmdDelay) end
					end
				end
			end
		end
	end)
end

function addcmd(name,alias,func,plgn)
	cmds[#cmds+1]=
		{
			NAME=name;
			ALIAS=alias or {};
			FUNC=func;
			PLUGIN=plgn;
		}
end

function removecmd(cmd)
	if cmd ~= " " then
		for i = #cmds,1,-1 do
			if cmds[i].NAME == cmd or FindInTable(cmds[i].ALIAS,cmd) then
				table.remove(cmds, i)
				for a,c in pairs(CMDsF:GetChildren()) do
					if string.find(c.Text, "^"..cmd.."$") or string.find(c.Text, "^"..cmd.." ") or string.find(c.Text, " "..cmd.."$") or string.find(c.Text, " "..cmd.." ") then
						c.TextTransparency = 0.7
						c.MouseButton1Click:Connect(function()
							notify(c.Text, "Command has been disabled by you or a plugin")
						end)
					end
				end
			end
		end
	end
end

function overridecmd(name, func)
	local cmd = findCmd(name)
	if cmd and cmd.FUNC then cmd.FUNC = func end
end

function addbind(cmd,key,iskeyup,toggle)
	if toggle then
		binds[#binds+1]=
			{
				COMMAND=cmd;
				KEY=key;
				ISKEYUP=iskeyup;
				TOGGLE = toggle;
			}
	else
		binds[#binds+1]=
			{
				COMMAND=cmd;
				KEY=key;
				ISKEYUP=iskeyup;
			}
	end
end

function addcmdtext(text,name,desc)
	local newcmd = Example:Clone()
	local tooltipText = tostring(text)
	local tooltipDesc = tostring(desc)
	newcmd.Parent = CMDsF
	newcmd.Visible = false
	newcmd.Text = text
	newcmd.Name = 'PLUGIN_'..name
	table.insert(text1,newcmd)
	if desc and desc ~= '' then
		newcmd:SetAttribute("Title", tooltipText)
		newcmd:SetAttribute("Desc", tooltipDesc)
		newcmd.MouseButton1Down:Connect(function()
			if newcmd.Visible and newcmd.TextTransparency == 0 then
				Cmdbar:CaptureFocus()
				autoComplete(newcmd.Text)
				maximizeHolder()
			end
		end)
	end
end

local WorldToScreen = function(Object)
	local ObjectVector = workspace.CurrentCamera:WorldToScreenPoint(Object.Position)
	return Vector2.new(ObjectVector.X, ObjectVector.Y)
end

local MousePositionToVector2 = function()
	return Vector2.new(IYMouse.X, IYMouse.Y)
end

local GetClosestPlayerFromCursor = function()
	local found = nil
	local ClosestDistance = math.huge
	for i, v in pairs(Players:GetPlayers()) do
		if v ~= Players.LocalPlayer and v.Character and v.Character:FindFirstChildOfClass("Humanoid") then
			for k, x in pairs(v.Character:GetChildren()) do
				if string.find(x.Name, "Torso") then
					local Distance = (WorldToScreen(x) - MousePositionToVector2()).Magnitude
					if Distance < ClosestDistance then
						ClosestDistance = Distance
						found = v
					end
				end
			end
		end
	end
	return found
end

SpecialPlayerCases = {
	["all"] = function(speaker) return Players:GetPlayers() end,
	["others"] = function(speaker)
		local plrs = {}
		for i,v in pairs(Players:GetPlayers()) do
			if v ~= speaker then
				table.insert(plrs,v)
			end
		end
		return plrs
	end,
	["me"] = function(speaker) return {speaker} end,
	["#(%d+)"] = function(speaker,args,currentList)
		local returns = {}
		local randAmount = tonumber(args[1])
		local players = {unpack(currentList)}
		for i = 1,randAmount do
			if #players == 0 then break end
			local randIndex = math.random(1,#players)
			table.insert(returns,players[randIndex])
			table.remove(players,randIndex)
		end
		return returns
	end,
	["random"] = function(speaker,args,currentList)
		local players = Players:GetPlayers()
		table.remove(players, table.find(players, speaker))
		if #players == 0 then return {speaker} end
		return {players[math.random(1,#players)]}
	end,
	["%%(.+)"] = function(speaker,args)
		local returns = {}
		local team = args[1]
		for _,plr in pairs(Players:GetPlayers()) do
			if plr.Team and string.sub(string.lower(plr.Team.Name),1,#team) == string.lower(team) then
				table.insert(returns,plr)
			end
		end
		return returns
	end,
	["allies"] = function(speaker)
		local returns = {}
		local team = speaker.Team
		for _,plr in pairs(Players:GetPlayers()) do
			if plr.Team == team then
				table.insert(returns,plr)
			end
		end
		return returns
	end,
	["enemies"] = function(speaker)
		local returns = {}
		local team = speaker.Team
		for _,plr in pairs(Players:GetPlayers()) do
			if plr.Team ~= team then
				table.insert(returns,plr)
			end
		end
		return returns
	end,
	["team"] = function(speaker)
		local returns = {}
		local team = speaker.Team
		for _,plr in pairs(Players:GetPlayers()) do
			if plr.Team == team then
				table.insert(returns,plr)
			end
		end
		return returns
	end,
	["nonteam"] = function(speaker)
		local returns = {}
		local team = speaker.Team
		for _,plr in pairs(Players:GetPlayers()) do
			if plr.Team ~= team then
				table.insert(returns,plr)
			end
		end
		return returns
	end,
	["friends"] = function(speaker,args)
		local returns = {}
		for _,plr in pairs(Players:GetPlayers()) do
			if plr:IsFriendsWith(speaker.UserId) and plr ~= speaker then
				table.insert(returns,plr)
			end
		end
		return returns
	end,
	["nonfriends"] = function(speaker,args)
		local returns = {}
		for _,plr in pairs(Players:GetPlayers()) do
			if not plr:IsFriendsWith(speaker.UserId) and plr ~= speaker then
				table.insert(returns,plr)
			end
		end
		return returns
	end,
	["bacons"] = function(speaker,args)
		local returns = {}
		for _,plr in pairs(Players:GetPlayers()) do
			if plr.Character and (plr.Character:FindFirstChild('Pal Hair') or plr.Character:FindFirstChild('Kate Hair')) then
				table.insert(returns,plr)
			end
		end
		return returns
	end,
	["age(%d+)"] = function(speaker,args)
		local returns = {}
		local age = tonumber(args[1])
		if not age then return end
		for _,plr in pairs(Players:GetPlayers()) do
			if plr.AccountAge <= age then
				table.insert(returns,plr)
			end
		end
		return returns
	end,
	["nearest"] = function(speaker,args,currentList)
		local speakerChar = speaker.Character
		if not speakerChar or not getRoot(speakerChar) then return end
		local lowest = math.huge
		local NearestPlayer = nil
		for _,plr in pairs(currentList) do
			if plr ~= speaker and plr.Character then
				local distance = plr:DistanceFromCharacter(getRoot(speakerChar).Position)
				if distance < lowest then
					lowest = distance
					NearestPlayer = {plr}
				end
			end
		end
		return NearestPlayer
	end,
	["farthest"] = function(speaker,args,currentList)
		local speakerChar = speaker.Character
		if not speakerChar or not getRoot(speakerChar) then return end
		local highest = 0
		local Farthest = nil
		for _,plr in pairs(currentList) do
			if plr ~= speaker and plr.Character then
				local distance = plr:DistanceFromCharacter(getRoot(speakerChar).Position)
				if distance > highest then
					highest = distance
					Farthest = {plr}
				end
			end
		end
		return Farthest
	end,
	["group(%d+)"] = function(speaker,args)
		local returns = {}
		local groupID = tonumber(args[1])
		for _,plr in pairs(Players:GetPlayers()) do
			if plr:IsInGroup(groupID) then  
				table.insert(returns,plr)
			end
		end
		return returns
	end,
	["alive"] = function(speaker,args)
		local returns = {}
		for _,plr in pairs(Players:GetPlayers()) do
			if plr.Character and plr.Character:FindFirstChildOfClass("Humanoid") and plr.Character:FindFirstChildOfClass("Humanoid").Health > 0 then
				table.insert(returns,plr)
			end
		end
		return returns
	end,
	["dead"] = function(speaker,args)
		local returns = {}
		for _,plr in pairs(Players:GetPlayers()) do
			if (not plr.Character or not plr.Character:FindFirstChildOfClass("Humanoid")) or plr.Character:FindFirstChildOfClass("Humanoid").Health <= 0 then
				table.insert(returns,plr)
			end
		end
		return returns
	end,
	["rad(%d+)"] = function(speaker,args)
		local returns = {}
		local radius = tonumber(args[1])
		local speakerChar = speaker.Character
		if not speakerChar or not getRoot(speakerChar) then return end
		for _,plr in pairs(Players:GetPlayers()) do
			if plr.Character and getRoot(plr.Character) then
				local magnitude = (getRoot(plr.Character).Position-getRoot(speakerChar).Position).magnitude
				if magnitude <= radius then table.insert(returns,plr) end
			end
		end
		return returns
	end,
	["cursor"] = function(speaker)
		local plrs = {}
		local v = GetClosestPlayerFromCursor()
		if v ~= nil then table.insert(plrs, v) end
		return plrs
	end,
	["npcs"] = function(speaker,args)
		local returns = {}
		for _, v in pairs(workspace:GetDescendants()) do
			if v:IsA("Model") and getRoot(v) and v:FindFirstChildWhichIsA("Humanoid") and Players:GetPlayerFromCharacter(v) == nil then
				local clone = Instance.new("Player")
				clone.Name = v.Name .. " - " .. v:FindFirstChildWhichIsA("Humanoid").DisplayName
				clone.Character = v
				table.insert(returns, clone)
			end
		end
		return returns
	end,
}

function toTokens(str)
	local tokens = {}
	for op,name in string.gmatch(str,"([+-])([^+-]+)") do
		table.insert(tokens,{Operator = op,Name = name})
	end
	return tokens
end

function onlyIncludeInTable(tab,matches)
	local matchTable = {}
	local resultTable = {}
	for i,v in pairs(matches) do matchTable[v.Name] = true end
	for i,v in pairs(tab) do if matchTable[v.Name] then table.insert(resultTable,v) end end
	return resultTable
end

function removeTableMatches(tab,matches)
	local matchTable = {}
	local resultTable = {}
	for i,v in pairs(matches) do matchTable[v.Name] = true end
	for i,v in pairs(tab) do if not matchTable[v.Name] then table.insert(resultTable,v) end end
	return resultTable
end

function getPlayersByName(Name)
	local Name,Len,Found = string.lower(Name),#Name,{}
	for _,v in pairs(Players:GetPlayers()) do
		if Name:sub(0,1) == '@' then
			if string.sub(string.lower(v.Name),1,Len-1) == Name:sub(2) then
				table.insert(Found,v)
			end
		else
			if string.sub(string.lower(v.Name),1,Len) == Name or string.sub(string.lower(v.DisplayName),1,Len) == Name then
				table.insert(Found,v)
			end
		end
	end
	return Found
end

function getPlayer(list,speaker)
	if list == nil then return {speaker.Name} end
	local nameList = splitString(list,",")

	local foundList = {}

	for _,name in pairs(nameList) do
		if string.sub(name,1,1) ~= "+" and string.sub(name,1,1) ~= "-" then name = "+"..name end
		local tokens = toTokens(name)
		local initialPlayers = Players:GetPlayers()

		for i,v in pairs(tokens) do
			if v.Operator == "+" then
				local tokenContent = v.Name
				local foundCase = false
				for regex,case in pairs(SpecialPlayerCases) do
					local matches = {string.match(tokenContent,"^"..regex.."$")}
					if #matches > 0 then
						foundCase = true
						initialPlayers = onlyIncludeInTable(initialPlayers,case(speaker,matches,initialPlayers))
					end
				end
				if not foundCase then
					initialPlayers = onlyIncludeInTable(initialPlayers,getPlayersByName(tokenContent))
				end
			else
				local tokenContent = v.Name
				local foundCase = false
				for regex,case in pairs(SpecialPlayerCases) do
					local matches = {string.match(tokenContent,"^"..regex.."$")}
					if #matches > 0 then
						foundCase = true
						initialPlayers = removeTableMatches(initialPlayers,case(speaker,matches,initialPlayers))
					end
				end
				if not foundCase then
					initialPlayers = removeTableMatches(initialPlayers,getPlayersByName(tokenContent))
				end
			end
		end

		for i,v in pairs(initialPlayers) do table.insert(foundList,v) end
	end

	local foundNames = {}
	for i,v in pairs(foundList) do table.insert(foundNames,v.Name) end

	return foundNames
end

function formatUsername(player)
	if player.DisplayName ~= player.Name then
		return string.format("%s (%s)", player.Name, player.DisplayName)
	end
	return player.Name
end

getprfx=function(strn)
	if strn:sub(1,string.len(prefix))==prefix then return{'cmd',string.len(prefix)+1}
	end return
end

function do_exec(str, plr)
	str = str:gsub('/e ', '')
	local t = getprfx(str)
	if not t then return end
	str = str:sub(t[2])
	if t[1]=='cmd' then
		execCmd(str, plr, true)
		IndexContents('',true,false,true)
		CMDsF.CanvasPosition = canvasPos
	end
end

lastTextBoxString,lastTextBoxCon,lastEnteredString = nil,nil,nil

UserInputService.TextBoxFocused:Connect(function(obj)
	if lastTextBoxCon then lastTextBoxCon:Disconnect() end
	if obj == Cmdbar then lastTextBoxString = nil return end
	lastTextBoxString = obj.Text
	lastTextBoxCon = obj:GetPropertyChangedSignal("Text"):Connect(function()
		if not (UserInputService:IsKeyDown(Enum.KeyCode.Return) or UserInputService:IsKeyDown(Enum.KeyCode.KeypadEnter)) then
			lastTextBoxString = obj.Text
		end
	end)
end)

UserInputService.InputBegan:Connect(function(input,gameProcessed)
	if gameProcessed then
		if Cmdbar and Cmdbar:IsFocused() then
			if input.KeyCode == Enum.KeyCode.Up then
				historyCount = historyCount + 1
				if historyCount > #cmdHistory then historyCount = #cmdHistory end
				Cmdbar.Text = cmdHistory[historyCount] or ""
				Cmdbar.CursorPosition = 1020
			elseif input.KeyCode == Enum.KeyCode.Down then
				historyCount = historyCount - 1
				if historyCount < 0 then historyCount = 0 end
				Cmdbar.Text = cmdHistory[historyCount] or ""
				Cmdbar.CursorPosition = 1020
			end
		elseif input.KeyCode == Enum.KeyCode.Return or input.KeyCode == Enum.KeyCode.KeypadEnter then
			lastEnteredString = lastTextBoxString
		end
	end
end)

Players.LocalPlayer.Chatted:Connect(function()
	wait()
	if lastEnteredString then
		local message = lastEnteredString
		lastEnteredString = nil
		do_exec(message, Players.LocalPlayer)
	end
end)

Cmdbar.PlaceholderText = "Command Bar ("..prefix..")"
Cmdbar:GetPropertyChangedSignal("Text"):Connect(function()
	if Cmdbar:IsFocused() then
		IndexContents(Cmdbar.Text,true,true)
	end
end)

local tabComplete = nil
tabAllowed = true
Cmdbar.FocusLost:Connect(function(enterpressed)
	if enterpressed then
		local cmdbarText = Cmdbar.Text:gsub("^"..prefix,"")
		execCmd(cmdbarText,Players.LocalPlayer,true)
	end
	if tabComplete then tabComplete:Disconnect() end
	wait()
	if not Cmdbar:IsFocused() then
		Cmdbar.Text = ""
		IndexContents('',true,false,true)
		if SettingsOpen == true then
			wait(0.2)
			Settings:TweenPosition(UDim2.new(0, 0, 0, 45), "InOut", "Quart", 0.2, true, nil)
			CMDsF.Visible = false
		end
	end
	CMDsF.CanvasPosition = canvasPos
end)

Cmdbar.Focused:Connect(function()
	historyCount = 0
	canvasPos = CMDsF.CanvasPosition
	if SettingsOpen == true then
		wait(0.2)
		CMDsF.Visible = true
		Settings:TweenPosition(UDim2.new(0, 0, 0, 220), "InOut", "Quart", 0.2, true, nil)
	end
	tabComplete = UserInputService.InputBegan:Connect(function(input,gameProcessed)
		if Cmdbar:IsFocused() then
			if tabAllowed == true and input.KeyCode == Enum.KeyCode.Tab and topCommand ~= nil then
				autoComplete(topCommand)
			end
		else
			tabComplete:Disconnect()
		end
	end)
end)

ESPenabled = false
CHMSenabled = false

function round(num, numDecimalPlaces)
	local mult = 10^(numDecimalPlaces or 0)
	return math.floor(num * mult + 0.5) / mult
end

function ESP(plr, logic)
	task.spawn(function()
		for i,v in pairs(COREGUI:GetChildren()) do
			if v.Name == plr.Name..'_ESP' then
				v:Destroy()
			end
		end
		wait()
		if plr.Character and plr.Name ~= Players.LocalPlayer.Name and not COREGUI:FindFirstChild(plr.Name..'_ESP') then
			local ESPholder = Instance.new("Folder")
			ESPholder.Name = plr.Name..'_ESP'
			ESPholder.Parent = COREGUI
			repeat wait(1) until plr.Character and getRoot(plr.Character) and plr.Character:FindFirstChildOfClass("Humanoid")
			for b,n in pairs (plr.Character:GetChildren()) do
				if (n:IsA("BasePart")) then
					local a = Instance.new("BoxHandleAdornment")
					a.Name = plr.Name
					a.Parent = ESPholder
					a.Adornee = n
					a.AlwaysOnTop = true
					a.ZIndex = 10
					a.Size = n.Size
					a.Transparency = espTransparency
					if logic == true then
						a.Color = BrickColor.new(plr.TeamColor == Players.LocalPlayer.TeamColor and "Bright green" or "Bright red")
					else
						a.Color = plr.TeamColor
					end
				end
			end
			if plr.Character and plr.Character:FindFirstChild('Head') then
				local BillboardGui = Instance.new("BillboardGui")
				local TextLabel = Instance.new("TextLabel")
				BillboardGui.Adornee = plr.Character.Head
				BillboardGui.Name = plr.Name
				BillboardGui.Parent = ESPholder
				BillboardGui.Size = UDim2.new(0, 100, 0, 150)
				BillboardGui.StudsOffset = Vector3.new(0, 1, 0)
				BillboardGui.AlwaysOnTop = true
				TextLabel.Parent = BillboardGui
				TextLabel.BackgroundTransparency = 1
				TextLabel.Position = UDim2.new(0, 0, 0, -50)
				TextLabel.Size = UDim2.new(0, 100, 0, 100)
				TextLabel.Font = Enum.Font.SourceSansSemibold
				TextLabel.TextSize = 20
				TextLabel.TextColor3 = Color3.new(1, 1, 1)
				TextLabel.TextStrokeTransparency = 0
				TextLabel.TextYAlignment = Enum.TextYAlignment.Bottom
				TextLabel.Text = 'Name: '..plr.Name
				TextLabel.ZIndex = 10
				local espLoopFunc
				local teamChange
				local addedFunc
				addedFunc = plr.CharacterAdded:Connect(function()
					if ESPenabled then
						espLoopFunc:Disconnect()
						teamChange:Disconnect()
						ESPholder:Destroy()
						repeat wait(1) until getRoot(plr.Character) and plr.Character:FindFirstChildOfClass("Humanoid")
						ESP(plr, logic)
						addedFunc:Disconnect()
					else
						teamChange:Disconnect()
						addedFunc:Disconnect()
					end
				end)
				teamChange = plr:GetPropertyChangedSignal("TeamColor"):Connect(function()
					if ESPenabled then
						espLoopFunc:Disconnect()
						addedFunc:Disconnect()
						ESPholder:Destroy()
						repeat wait(1) until getRoot(plr.Character) and plr.Character:FindFirstChildOfClass("Humanoid")
						ESP(plr, logic)
						teamChange:Disconnect()
					else
						teamChange:Disconnect()
					end
				end)
				local function espLoop()
					if COREGUI:FindFirstChild(plr.Name..'_ESP') then
						if plr.Character and getRoot(plr.Character) and plr.Character:FindFirstChildOfClass("Humanoid") and Players.LocalPlayer.Character and getRoot(Players.LocalPlayer.Character) and Players.LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
							local pos = math.floor((getRoot(Players.LocalPlayer.Character).Position - getRoot(plr.Character).Position).magnitude)
							TextLabel.Text = 'Name: '..plr.Name..' | Health: '..round(plr.Character:FindFirstChildOfClass('Humanoid').Health, 1)..' | Studs: '..pos
						end
					else
						teamChange:Disconnect()
						addedFunc:Disconnect()
						espLoopFunc:Disconnect()
					end
				end
				espLoopFunc = RunService.RenderStepped:Connect(espLoop)
			end
		end
	end)
end

function CHMS(plr)
	task.spawn(function()
		for i,v in pairs(COREGUI:GetChildren()) do
			if v.Name == plr.Name..'_CHMS' then
				v:Destroy()
			end
		end
		wait()
		if plr.Character and plr.Name ~= Players.LocalPlayer.Name and not COREGUI:FindFirstChild(plr.Name..'_CHMS') then
			local ESPholder = Instance.new("Folder")
			ESPholder.Name = plr.Name..'_CHMS'
			ESPholder.Parent = COREGUI
			repeat wait(1) until plr.Character and getRoot(plr.Character) and plr.Character:FindFirstChildOfClass("Humanoid")
			for b,n in pairs (plr.Character:GetChildren()) do
				if (n:IsA("BasePart")) then
					local a = Instance.new("BoxHandleAdornment")
					a.Name = plr.Name
					a.Parent = ESPholder
					a.Adornee = n
					a.AlwaysOnTop = true
					a.ZIndex = 10
					a.Size = n.Size
					a.Transparency = espTransparency
					a.Color = plr.TeamColor
				end
			end
			local addedFunc
			local teamChange
			local CHMSremoved
			addedFunc = plr.CharacterAdded:Connect(function()
				if CHMSenabled then
					ESPholder:Destroy()
					teamChange:Disconnect()
					repeat wait(1) until getRoot(plr.Character) and plr.Character:FindFirstChildOfClass("Humanoid")
					CHMS(plr)
					addedFunc:Disconnect()
				else
					teamChange:Disconnect()
					addedFunc:Disconnect()
				end
			end)
			teamChange = plr:GetPropertyChangedSignal("TeamColor"):Connect(function()
				if CHMSenabled then
					ESPholder:Destroy()
					addedFunc:Disconnect()
					repeat wait(1) until getRoot(plr.Character) and plr.Character:FindFirstChildOfClass("Humanoid")
					CHMS(plr)
					teamChange:Disconnect()
				else
					teamChange:Disconnect()
				end
			end)
			CHMSremoved = ESPholder.AncestryChanged:Connect(function()
				teamChange:Disconnect()
				addedFunc:Disconnect()
				CHMSremoved:Disconnect()
			end)
		end
	end)
end

function Locate(plr)
	task.spawn(function()
		for i,v in pairs(COREGUI:GetChildren()) do
			if v.Name == plr.Name..'_LC' then
				v:Destroy()
			end
		end
		wait()
		if plr.Character and plr.Name ~= Players.LocalPlayer.Name and not COREGUI:FindFirstChild(plr.Name..'_LC') then
			local ESPholder = Instance.new("Folder")
			ESPholder.Name = plr.Name..'_LC'
			ESPholder.Parent = COREGUI
			repeat wait(1) until plr.Character and getRoot(plr.Character) and plr.Character:FindFirstChildOfClass("Humanoid")
			for b,n in pairs (plr.Character:GetChildren()) do
				if (n:IsA("BasePart")) then
					local a = Instance.new("BoxHandleAdornment")
					a.Name = plr.Name
					a.Parent = ESPholder
					a.Adornee = n
					a.AlwaysOnTop = true
					a.ZIndex = 10
					a.Size = n.Size
					a.Transparency = espTransparency
					a.Color = plr.TeamColor
				end
			end
			if plr.Character and plr.Character:FindFirstChild('Head') then
				local BillboardGui = Instance.new("BillboardGui")
				local TextLabel = Instance.new("TextLabel")
				BillboardGui.Adornee = plr.Character.Head
				BillboardGui.Name = plr.Name
				BillboardGui.Parent = ESPholder
				BillboardGui.Size = UDim2.new(0, 100, 0, 150)
				BillboardGui.StudsOffset = Vector3.new(0, 1, 0)
				BillboardGui.AlwaysOnTop = true
				TextLabel.Parent = BillboardGui
				TextLabel.BackgroundTransparency = 1
				TextLabel.Position = UDim2.new(0, 0, 0, -50)
				TextLabel.Size = UDim2.new(0, 100, 0, 100)
				TextLabel.Font = Enum.Font.SourceSansSemibold
				TextLabel.TextSize = 20
				TextLabel.TextColor3 = Color3.new(1, 1, 1)
				TextLabel.TextStrokeTransparency = 0
				TextLabel.TextYAlignment = Enum.TextYAlignment.Bottom
				TextLabel.Text = 'Name: '..plr.Name
				TextLabel.ZIndex = 10
				local lcLoopFunc
				local addedFunc
				local teamChange
				addedFunc = plr.CharacterAdded:Connect(function()
					if ESPholder ~= nil and ESPholder.Parent ~= nil then
						lcLoopFunc:Disconnect()
						teamChange:Disconnect()
						ESPholder:Destroy()
						repeat wait(1) until getRoot(plr.Character) and plr.Character:FindFirstChildOfClass("Humanoid")
						Locate(plr)
						addedFunc:Disconnect()
					else
						teamChange:Disconnect()
						addedFunc:Disconnect()
					end
				end)
				teamChange = plr:GetPropertyChangedSignal("TeamColor"):Connect(function()
					if ESPholder ~= nil and ESPholder.Parent ~= nil then
						lcLoopFunc:Disconnect()
						addedFunc:Disconnect()
						ESPholder:Destroy()
						repeat wait(1) until getRoot(plr.Character) and plr.Character:FindFirstChildOfClass("Humanoid")
						Locate(plr)
						teamChange:Disconnect()
					else
						teamChange:Disconnect()
					end
				end)
				local function lcLoop()
					if COREGUI:FindFirstChild(plr.Name..'_LC') then
						if plr.Character and getRoot(plr.Character) and plr.Character:FindFirstChildOfClass("Humanoid") and Players.LocalPlayer.Character and getRoot(Players.LocalPlayer.Character) and Players.LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
							local pos = math.floor((getRoot(Players.LocalPlayer.Character).Position - getRoot(plr.Character).Position).magnitude)
							TextLabel.Text = 'Name: '..plr.Name..' | Health: '..round(plr.Character:FindFirstChildOfClass('Humanoid').Health, 1)..' | Studs: '..pos
						end
					else
						teamChange:Disconnect()
						addedFunc:Disconnect()
						lcLoopFunc:Disconnect()
					end
				end
				lcLoopFunc = RunService.RenderStepped:Connect(lcLoop)
			end
		end
	end)
end

local bindsGUI = KeybindEditor
local awaitingInput = false
local keySelected = false

function refreshbinds()
	if Holder_2 then
		Holder_2:ClearAllChildren()
		Holder_2.CanvasSize = UDim2.new(0, 0, 0, 10)
		for i = 1, #binds do
			local YSize = 25
			local Position = ((i * YSize) - YSize)
			local newbind = Example_2:Clone()
			newbind.Parent = Holder_2
			newbind.Visible = true
			newbind.Position = UDim2.new(0,0,0, Position + 5)
			table.insert(shade2,newbind)
			table.insert(shade2,newbind.Text)
			table.insert(text1,newbind.Text)
			table.insert(shade3,newbind.Text.Delete)
			table.insert(text2,newbind.Text.Delete)
			local input = tostring(binds[i].KEY)
			local key
			if input == 'RightClick' or input == 'LeftClick' then
				key = input
			else
				key = input:sub(14)
			end
			if binds[i].TOGGLE then
				newbind.Text.Text = key.." > "..binds[i].COMMAND.." / "..binds[i].TOGGLE
			else
				newbind.Text.Text = key.." > "..binds[i].COMMAND.."  "..(binds[i].ISKEYUP and "(keyup)" or "(keydown)")
			end
			Holder_2.CanvasSize = UDim2.new(0,0,0, Position + 30)
			newbind.Text.Delete.MouseButton1Click:Connect(function()
				unkeybind(binds[i].COMMAND,binds[i].KEY)
			end)
		end
	end
end

refreshbinds()

toggleOn = {}

function unkeybind(cmd,key)
	for i = #binds,1,-1 do
		if binds[i].COMMAND == cmd and binds[i].KEY == key then
			toggleOn[binds[i]] = nil
			table.remove(binds, i)
		end
	end
	refreshbinds()
	updatesaves()
	if key == 'RightClick' or key == 'LeftClick' then
		notify('Keybinds Updated','Unbinded '..key..' from '..cmd)
	else
		notify('Keybinds Updated','Unbinded '..key:sub(14)..' from '..cmd)
	end
end

PositionsFrame.Delete.MouseButton1Click:Connect(function()
	execCmd('cpos')
end)

function refreshwaypoints()
	if #WayPoints > 0 or #pWayPoints > 0 then
		PositionsHint:Destroy()
	end
	if Holder_4 then
		Holder_4:ClearAllChildren()
		Holder_4.CanvasSize = UDim2.new(0, 0, 0, 10)
		local YSize = 25
		local num = 1
		for i = 1, #WayPoints do
			local Position = ((num * YSize) - YSize)
			local newpoint = Example_4:Clone()
			newpoint.Parent = Holder_4
			newpoint.Visible = true
			newpoint.Position = UDim2.new(0,0,0, Position + 5)
			newpoint.Text.Text = WayPoints[i].NAME
			table.insert(shade2,newpoint)
			table.insert(shade2,newpoint.Text)
			table.insert(text1,newpoint.Text)
			table.insert(shade3,newpoint.Text.Delete)
			table.insert(text2,newpoint.Text.Delete)
			table.insert(shade3,newpoint.Text.TP)
			table.insert(text2,newpoint.Text.TP)
			Holder_4.CanvasSize = UDim2.new(0,0,0, Position + 30)
			newpoint.Text.Delete.MouseButton1Click:Connect(function()
				execCmd('dpos '..WayPoints[i].NAME)
			end)
			newpoint.Text.TP.MouseButton1Click:Connect(function()
				execCmd("loadpos "..WayPoints[i].NAME)
			end)
			num = num+1
		end
		for i = 1, #pWayPoints do
			local Position = ((num * YSize) - YSize)
			local newpoint = Example_4:Clone()
			newpoint.Parent = Holder_4
			newpoint.Visible = true
			newpoint.Position = UDim2.new(0,0,0, Position + 5)
			newpoint.Text.Text = pWayPoints[i].NAME
			table.insert(shade2,newpoint)
			table.insert(shade2,newpoint.Text)
			table.insert(text1,newpoint.Text)
			table.insert(shade3,newpoint.Text.Delete)
			table.insert(text2,newpoint.Text.Delete)
			table.insert(shade3,newpoint.Text.TP)
			table.insert(text2,newpoint.Text.TP)
			Holder_4.CanvasSize = UDim2.new(0,0,0, Position + 30)
			newpoint.Text.Delete.MouseButton1Click:Connect(function()
				execCmd('dpos '..pWayPoints[i].NAME)
			end)
			newpoint.Text.TP.MouseButton1Click:Connect(function()
				execCmd("loadpos "..pWayPoints[i].NAME)
			end)
			num = num+1
		end
	end
end

refreshwaypoints()

function refreshaliases()
	if #aliases > 0 then
		AliasHint:Destroy()
	end
	if Holder_3 then
		Holder_3:ClearAllChildren()
		Holder_3.CanvasSize = UDim2.new(0, 0, 0, 10)
		for i = 1, #aliases do
			local YSize = 25
			local Position = ((i * YSize) - YSize)
			local newalias = Example_3:Clone()
			newalias.Parent = Holder_3
			newalias.Visible = true
			newalias.Position = UDim2.new(0,0,0, Position + 5)
			newalias.Text.Text = aliases[i].CMD.." > "..aliases[i].ALIAS
			table.insert(shade2,newalias)
			table.insert(shade2,newalias.Text)
			table.insert(text1,newalias.Text)
			table.insert(shade3,newalias.Text.Delete)
			table.insert(text2,newalias.Text.Delete)
			Holder_3.CanvasSize = UDim2.new(0,0,0, Position + 30)
			newalias.Text.Delete.MouseButton1Click:Connect(function()
				execCmd('removealias '..aliases[i].ALIAS)
			end)
		end
	end
end

local bindChosenKeyUp = false

BindTo.MouseButton1Click:Connect(function()
	awaitingInput = true
	BindTo.Text = 'Press something'
end)

BindTriggerSelect.MouseButton1Click:Connect(function()
	bindChosenKeyUp = not bindChosenKeyUp
	BindTriggerSelect.Text = bindChosenKeyUp and "KeyUp" or "KeyDown"
end)

newToggle = false
Cmdbar_3.Parent.Visible = false
On_2.MouseButton1Click:Connect(function()
	if newToggle == false then newToggle = true
		On_2.BackgroundTransparency = 0
		Cmdbar_3.Parent.Visible = true
		BindTriggerSelect.Visible = false
	else newToggle = false
		On_2.BackgroundTransparency = 1
		Cmdbar_3.Parent.Visible = false
		BindTriggerSelect.Visible = true
	end
end)

Add_2.MouseButton1Click:Connect(function()
	if keySelected then
		if string.find(Cmdbar_2.Text, "\\\\") or string.find(Cmdbar_3.Text, "\\\\") then
			notify('Keybind Error','Only use one backslash to keybind multiple commands into one keybind or command')
		else
			if newToggle and Cmdbar_3.Text ~= '' and Cmdbar_2.text ~= '' then
				addbind(Cmdbar_2.Text,keyPressed,false,Cmdbar_3.Text)
			elseif not newToggle and Cmdbar_2.text ~= '' then
				addbind(Cmdbar_2.Text,keyPressed,bindChosenKeyUp)
			else
				return
			end
			refreshbinds()
			updatesaves()
			if keyPressed == 'RightClick' or keyPressed == 'LeftClick' then
				notify('Keybinds Updated','Binded '..keyPressed..' to '..Cmdbar_2.Text..(newToggle and " / "..Cmdbar_3.Text or ""))
			else
				notify('Keybinds Updated','Binded '..keyPressed:sub(14)..' to '..Cmdbar_2.Text..(newToggle and " / "..Cmdbar_3.Text or ""))
			end
		end
	end
end)

Exit_2.MouseButton1Click:Connect(function()
	Cmdbar_2.Text = 'Command'
	Cmdbar_3.Text = 'Command 2'
	BindTo.Text = 'Click to bind'
	bindChosenKeyUp = false
	BindTriggerSelect.Text = "KeyDown"
	keySelected = false
	KeybindEditor:TweenPosition(UDim2.new(0.5, -180, 0, -500), "InOut", "Quart", 0.5, true, nil)
end)

function onInputBegan(input,gameProcessed)
	if awaitingInput then
		if input.UserInputType == Enum.UserInputType.Keyboard then
			keyPressed = tostring(input.KeyCode)
			BindTo.Text = keyPressed:sub(14)
		elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
			keyPressed = 'LeftClick'
			BindTo.Text = 'LeftClick'
		elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
			keyPressed = 'RightClick'
			BindTo.Text = 'RightClick'
		end
		awaitingInput = false
		keySelected = true
	end
	if not gameProcessed and #binds > 0 then
		for i,v in pairs(binds) do
			if not v.ISKEYUP then
				if (input.UserInputType == Enum.UserInputType.Keyboard and v.KEY:lower()==tostring(input.KeyCode):lower()) or (input.UserInputType == Enum.UserInputType.MouseButton1 and v.KEY:lower()=='leftclick') or (input.UserInputType == Enum.UserInputType.MouseButton2 and v.KEY:lower()=='rightclick') then
					if v.TOGGLE then
						local isOn = toggleOn[v] == true
						toggleOn[v] = not isOn
						if isOn then
							execCmd(v.TOGGLE,Players.LocalPlayer)
						else
							execCmd(v.COMMAND,Players.LocalPlayer)
						end
					else
						execCmd(v.COMMAND,Players.LocalPlayer)
					end
				end
			end
		end
	end
end

function onInputEnded(input,gameProcessed)
	if not gameProcessed and #binds > 0 then
		for i,v in pairs(binds) do
			if v.ISKEYUP then
				if (input.UserInputType == Enum.UserInputType.Keyboard and v.KEY:lower()==tostring(input.KeyCode):lower()) or (input.UserInputType == Enum.UserInputType.MouseButton1 and v.KEY:lower()=='leftclick') or (input.UserInputType == Enum.UserInputType.MouseButton2 and v.KEY:lower()=='rightclick') then
					execCmd(v.COMMAND,Players.LocalPlayer)
				end
			end
		end
	end
end

UserInputService.InputBegan:Connect(onInputBegan)
UserInputService.InputEnded:Connect(onInputEnded)

ClickTP.Select.MouseButton1Click:Connect(function()
	if keySelected then
		addbind('clicktp',keyPressed,bindChosenKeyUp)
		refreshbinds()
		updatesaves()
		if keyPressed == 'RightClick' or keyPressed == 'LeftClick' then
			notify('Keybinds Updated','Binded '..keyPressed..' to click tp')
		else
			notify('Keybinds Updated','Binded '..keyPressed:sub(14)..' to click tp')
		end
	end
end)

ClickDelete.Select.MouseButton1Click:Connect(function()
	if keySelected then
		addbind('clickdel',keyPressed,bindChosenKeyUp)
		refreshbinds()
		updatesaves()
		if keyPressed == 'RightClick' or keyPressed == 'LeftClick' then
			notify('Keybinds Updated','Binded '..keyPressed..' to click delete')
		else
			notify('Keybinds Updated','Binded '..keyPressed:sub(14)..' to click delete')
		end
	end
end)

local function clicktpFunc()
	pcall(function()
		local character = Players.LocalPlayer.Character
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if humanoid and humanoid.SeatPart then
			humanoid.Sit = false
			wait(0.1)
		end

		local hipHeight = humanoid and humanoid.HipHeight > 0 and (humanoid.HipHeight + 1)
		local rootPart = getRoot(character)
		local rootPartPosition = rootPart.Position
		local hitPosition = IYMouse.Hit.Position
		local newCFrame = CFrame.new(
			hitPosition, 
			Vector3.new(rootPartPosition.X, hitPosition.Y, rootPartPosition.Z)
		) * CFrame.Angles(0, math.pi, 0)

		rootPart.CFrame = newCFrame + Vector3.new(0, hipHeight or 4, 0)
		breakVelocity()
	end)
end

clickFor = false
clickType = "bang"
IYMouse.Button1Down:Connect(function()
	for i,v in pairs(binds) do
		if v.COMMAND == 'clicktp' then
			local input = v.KEY
			if input == 'RightClick' and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) and Players.LocalPlayer.Character then
				clicktpFunc()
			elseif input == 'LeftClick' and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) and Players.LocalPlayer.Character then
				clicktpFunc()
			elseif UserInputService:IsKeyDown(Enum.KeyCode[input:sub(14)]) and Players.LocalPlayer.Character then
				clicktpFunc()
			end
		elseif v.COMMAND == 'clickdel' then
			local input = v.KEY
			if input == 'RightClick' and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
				pcall(function() IYMouse.Target:Destroy() end)
			elseif input == 'LeftClick' and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
				pcall(function() IYMouse.Target:Destroy() end)
			elseif UserInputService:IsKeyDown(Enum.KeyCode[input:sub(14)]) then
				pcall(function() IYMouse.Target:Destroy() end)
			end
		end
	end

	if clickFor and IYMouse.Target then
		pcall(function()
			local tmodel = IYMouse.Target:FindFirstAncestorOfClass("Model")
			if tmodel and tmodel:FindFirstChild("Humanoid") then
				local target = Players:GetPlayerFromCharacter(tmodel)
				if target and target ~= Players.LocalPlayer then
					execCmd(clickType .. " " .. target.Name) -- potential feat: save clickType to a file?
				end
			end
		end)
	end
end)

PluginsGUI = PluginEditor.background

function addPlugin(name)
	if name:lower() == 'plugin file name' or name:lower() == 'iy_fe.iy' or name == 'iy_fe' then
		notify('Plugin Error','Please enter a valid plugin')
	else
		local file
		local fileName
		if name:sub(-3) == '.iy' then
			pcall(function() file = readfile(name) end)
			fileName = name
		else
			pcall(function() file = readfile(name..'.iy') end)
			fileName = name..'.iy'
		end
		if file then
			if not FindInTable(PluginsTable, fileName) then
				table.insert(PluginsTable, fileName)
				LoadPlugin(fileName)
				refreshplugins()
				pcall(eventEditor.Refresh)
			else
				notify('Plugin Error','This plugin is already added')
			end
		else
			notify('Plugin Error','Cannot locate file "'..fileName..'". Is the file in the correct folder?')
		end
	end
end

function deletePlugin(name)
	local pName = name..'.iy'
	if name:sub(-3) == '.iy' then
		pName = name
	end
	for i = #cmds,1,-1 do
		if cmds[i].PLUGIN == pName then
			table.remove(cmds, i)
		end
	end
	for i,v in pairs(CMDsF:GetChildren()) do
		if v.Name == 'PLUGIN_'..pName then
			v:Destroy()
		end
	end
	for i,v in pairs(PluginsTable) do
		if v == pName then
			table.remove(PluginsTable, i)
			notify('Removed Plugin',pName..' was removed')
		end
	end
	IndexContents('',true)
	refreshplugins()
end

function refreshplugins(dontSave)
	if #PluginsTable > 0 then
		PluginsHint:Destroy()
	end
	if Holder_5 then
		Holder_5:ClearAllChildren()
		Holder_5.CanvasSize = UDim2.new(0, 0, 0, 10)
		for i,v in pairs(PluginsTable) do
			local pName = v
			local YSize = 25
			local Position = ((i * YSize) - YSize)
			local newplugin = Example_5:Clone()
			newplugin.Parent = Holder_5
			newplugin.Visible = true
			newplugin.Position = UDim2.new(0,0,0, Position + 5)
			newplugin.Text.Text = pName
			table.insert(shade2,newplugin)
			table.insert(shade2,newplugin.Text)
			table.insert(text1,newplugin.Text)
			table.insert(shade3,newplugin.Text.Delete)
			table.insert(text2,newplugin.Text.Delete)
			Holder_5.CanvasSize = UDim2.new(0,0,0, Position + 30)
			newplugin.Text.Delete.MouseButton1Click:Connect(function()
				deletePlugin(pName)
			end)
		end
		if not dontSave then
			updatesaves()
		end
	end
end

local PluginCache
function LoadPlugin(val,startup)
	local plugin

	function CatchedPluginLoad()
		plugin = loadfile(val)()
	end

	function handlePluginError(plerror)
		notify('Plugin Error','An error occurred with the plugin, "'..val..'" and it could not be loaded')
		if FindInTable(PluginsTable,val) then
			for i,v in pairs(PluginsTable) do
				if v == val then
					table.remove(PluginsTable,i)
				end
			end
		end
		updatesaves()

		print("Original Error: "..tostring(plerror))
		print("Plugin Error, stack traceback: "..tostring(debug.traceback()))

		plugin = nil

		return false
	end

	xpcall(CatchedPluginLoad, handlePluginError)

	if plugin ~= nil then
		if not startup then
			notify('Loaded Plugin',"Name: "..plugin["PluginName"].."\n".."Description: "..plugin["PluginDescription"])
		end
		addcmdtext('',val)
		addcmdtext(string.upper('--'..plugin["PluginName"]),val,plugin["PluginDescription"])
		if plugin["Commands"] then
			for i,v in pairs(plugin["Commands"]) do 
				local cmdExt = ''
				local cmdName = i
				local function handleNames()
					cmdName = i
					if findCmd(cmdName..cmdExt) then
						if isNumber(cmdExt) then
							cmdExt = cmdExt+1
						else
							cmdExt = 1
						end
						handleNames()
					else
						cmdName = cmdName..cmdExt
					end
				end
				handleNames()
				addcmd(cmdName, v["Aliases"], v["Function"], val)
				if v["ListName"] then
					local newName = v.ListName
					local cmdNames = {i,unpack(v.Aliases)}
					for i,v in pairs(cmdNames) do
						newName = newName:gsub(v,v..cmdExt)
					end
					addcmdtext(newName,val,v["Description"])
				else
					addcmdtext(cmdName,val,v["Description"])
				end
			end
		end
		IndexContents('',true)
	elseif plugin == nil then
		plugin = nil
	end
end

function FindPlugins()
	if PluginsTable ~= nil and type(PluginsTable) == "table" then
		for i,v in pairs(PluginsTable) do
			LoadPlugin(v,true)
		end
		refreshplugins(true)
	end
end

AddPlugin.MouseButton1Click:Connect(function()
	addPlugin(PluginsGUI.FileName.Text)
end)

Exit_3.MouseButton1Click:Connect(function()
	PluginEditor:TweenPosition(UDim2.new(0.5, -180, 0, -500), "InOut", "Quart", 0.5, true, nil)
	FileName.Text = 'Plugin File Name'
end)

Add_3.MouseButton1Click:Connect(function()
	PluginEditor:TweenPosition(UDim2.new(0.5, -180, 0, 310), "InOut", "Quart", 0.5, true, nil)
end)

Plugins.MouseButton1Click:Connect(function()
	if writefileExploit() then
		PluginsFrame:TweenPosition(UDim2.new(0, 0, 0, 0), "InOut", "Quart", 0.5, true, nil)
		wait(0.5)
		SettingsHolder.Visible = false
	else
		notify('Incompatible Exploit','Your exploit is unable to use plugins (missing read/writefile)')
	end
end)

Close_4.MouseButton1Click:Connect(function()
	SettingsHolder.Visible = true
	PluginsFrame:TweenPosition(UDim2.new(0, 0, 0, 175), "InOut", "Quart", 0.5, true, nil)
end)

local TeleportCheck = false
Players.LocalPlayer.OnTeleport:Connect(function(State)
	if KeepInfYield and (not TeleportCheck) and queueteleport then
		TeleportCheck = true
		queueteleport("loadstring(game:HttpGet('https://raw.githubusercontent.com/EdgeIY/infiniteyield/master/source'))()")
	end
end)

addcmd('addalias',{},function(args, speaker)
	if #args < 2 then return end
	local cmd = string.lower(args[1])
	local alias = string.lower(args[2])
	for i,v in pairs(cmds) do
		if v.NAME:lower()==cmd or FindInTable(v.ALIAS,cmd) then
			customAlias[alias] = v
			aliases[#aliases + 1] = {CMD = cmd, ALIAS = alias}
			notify('Aliases Modified',"Added "..alias.." as an alias to "..cmd)
			updatesaves()
			refreshaliases()
			break
		end
	end
end)

addcmd('removealias',{},function(args, speaker)
	if #args < 1 then return end
	local alias = string.lower(args[1])
	if customAlias[alias] then
		local cmd = customAlias[alias].NAME
		customAlias[alias] = nil
		for i = #aliases,1,-1 do
			if aliases[i].ALIAS == tostring(alias) then
				table.remove(aliases, i)
			end
		end
		notify('Aliases Modified',"Removed the alias "..alias.." from "..cmd)
		updatesaves()
		refreshaliases()
	end
end)

addcmd('clraliases',{},function(args, speaker)
	customAlias = {}
	aliases = {}
	notify('Aliases Modified','Removed all aliases')
	updatesaves()
	refreshaliases()
end)

addcmd('discord', {'support', 'help'}, function(args, speaker)
	if everyClipboard then
		toClipboard('https://discord.com/invite/78ZuWSq')
		notify('Discord Invite', 'Copied to clipboard!\ndiscord.gg/78ZuWSq')
	else
		notify('Discord Invite', 'discord.gg/78ZuWSq')
	end
	if httprequest then
		httprequest({
			Url = 'http://127.0.0.1:6463/rpc?v=1',
			Method = 'POST',
			Headers = {
				['Content-Type'] = 'application/json',
				Origin = 'https://discord.com'
			},
			Body = HttpService:JSONEncode({
				cmd = 'INVITE_BROWSER',
				nonce = HttpService:GenerateGUID(false),
				args = {code = '78ZuWSq'}
			})
		})
	end
end)

addcmd('keepiy', {}, function(args, speaker)
	if queueteleport then
		KeepInfYield = true
		notify('KeepIY','Infinite Yield will now run after you teleport')
		updatesaves()
	else
		notify('Incompatible Exploit','Your exploit does not support this command (missing queue_on_teleport)')
	end
end)

addcmd('unkeepiy', {}, function(args, speaker)
	if queueteleport then
		KeepInfYield = false
		notify('KeepIY','Infinite Yield will no longer run after you teleport')
		updatesaves()
	else
		notify('Incompatible Exploit','Your exploit does not support this command (missing queue_on_teleport)')
	end
end)

addcmd('togglekeepiy', {}, function(args, speaker)
	if queueteleport then
		KeepInfYield = not KeepInfYield
		updatesaves()
	else
		notify('Incompatible Exploit','Your exploit does not support this command (missing queue_on_teleport)')
	end
end)

local canOpenServerinfo = true
addcmd('serverinfo',{'info','sinfo'},function(args, speaker)
	if not canOpenServerinfo then return end
	canOpenServerinfo = false
	task.spawn(function()
		local FRAME = Instance.new("Frame")
		local shadow = Instance.new("Frame")
		local PopupText = Instance.new("TextLabel")
		local Exit = Instance.new("TextButton")
		local ExitImage = Instance.new("ImageLabel")
		local background = Instance.new("Frame")
		local TextLabel = Instance.new("TextLabel")
		local TextLabel2 = Instance.new("TextLabel")
		local TextLabel3 = Instance.new("TextLabel")
		local Time = Instance.new("TextLabel")
		local appearance = Instance.new("TextLabel")
		local maxplayers = Instance.new("TextLabel")
		local name = Instance.new("TextLabel")
		local placeid = Instance.new("TextLabel")
		local jobid = Instance.new("TextLabel")
		local playerid = Instance.new("TextLabel")
		local players = Instance.new("TextLabel")
		local CopyApp = Instance.new("TextButton")
		local CopyPlrID = Instance.new("TextButton")
		local CopyPlcID = Instance.new("TextButton")
		local CopyJobID = Instance.new("TextButton")
		local CopyPlcName = Instance.new("TextButton")

		FRAME.Name = randomString()
		FRAME.Parent = ScaledHolder
		FRAME.Active = true
		FRAME.BackgroundTransparency = 1
		FRAME.Position = UDim2.new(0.5, -130, 0, -500)
		FRAME.Size = UDim2.new(0, 250, 0, 20)
		FRAME.ZIndex = 10
		dragGUI(FRAME)

		shadow.Name = "shadow"
		shadow.Parent = FRAME
		shadow.BackgroundColor3 = currentShade2
		shadow.BorderSizePixel = 0
		shadow.Size = UDim2.new(0, 250, 0, 20)
		shadow.ZIndex = 10
		table.insert(shade2,shadow)

		PopupText.Name = "PopupText"
		PopupText.Parent = shadow
		PopupText.BackgroundTransparency = 1
		PopupText.Size = UDim2.new(1, 0, 0.95, 0)
		PopupText.ZIndex = 10
		PopupText.Font = Enum.Font.SourceSans
		PopupText.TextSize = 14
		PopupText.Text = "Server"
		PopupText.TextColor3 = currentText1
		PopupText.TextWrapped = true
		table.insert(text1,PopupText)

		Exit.Name = "Exit"
		Exit.Parent = shadow
		Exit.BackgroundTransparency = 1
		Exit.Position = UDim2.new(1, -20, 0, 0)
		Exit.Size = UDim2.new(0, 20, 0, 20)
		Exit.Text = ""
		Exit.ZIndex = 10

		ExitImage.Parent = Exit
		ExitImage.BackgroundColor3 = Color3.new(1, 1, 1)
		ExitImage.BackgroundTransparency = 1
		ExitImage.Position = UDim2.new(0, 5, 0, 5)
		ExitImage.Size = UDim2.new(0, 10, 0, 10)
		ExitImage.Image = getcustomasset("infiniteyield/assets/close.png")
		ExitImage.ZIndex = 10

		background.Name = "background"
		background.Parent = FRAME
		background.Active = true
		background.BackgroundColor3 = currentShade1
		background.BorderSizePixel = 0
		background.Position = UDim2.new(0, 0, 1, 0)
		background.Size = UDim2.new(0, 250, 0, 275)
		background.ZIndex = 10
		table.insert(shade1,background)

		TextLabel.Name = "Text Label"
		TextLabel.Parent = background
		TextLabel.BackgroundTransparency = 1
		TextLabel.BorderSizePixel = 0
		TextLabel.Position = UDim2.new(0, 5, 0, 80)
		TextLabel.Size = UDim2.new(0, 100, 0, 20)
		TextLabel.ZIndex = 10
		TextLabel.Font = Enum.Font.SourceSansLight
		TextLabel.TextSize = 20
		TextLabel.Text = "Run Time:"
		TextLabel.TextColor3 = currentText1
		TextLabel.TextXAlignment = Enum.TextXAlignment.Left
		table.insert(text1,TextLabel)

		TextLabel2.Name = "Text Label2"
		TextLabel2.Parent = background
		TextLabel2.BackgroundTransparency = 1
		TextLabel2.BorderSizePixel = 0
		TextLabel2.Position = UDim2.new(0, 5, 0, 130)
		TextLabel2.Size = UDim2.new(0, 100, 0, 20)
		TextLabel2.ZIndex = 10
		TextLabel2.Font = Enum.Font.SourceSansLight
		TextLabel2.TextSize = 20
		TextLabel2.Text = "Statistics:"
		TextLabel2.TextColor3 = currentText1
		TextLabel2.TextXAlignment = Enum.TextXAlignment.Left
		table.insert(text1,TextLabel2)

		TextLabel3.Name = "Text Label3"
		TextLabel3.Parent = background
		TextLabel3.BackgroundTransparency = 1
		TextLabel3.BorderSizePixel = 0
		TextLabel3.Position = UDim2.new(0, 5, 0, 10)
		TextLabel3.Size = UDim2.new(0, 100, 0, 20)
		TextLabel3.ZIndex = 10
		TextLabel3.Font = Enum.Font.SourceSansLight
		TextLabel3.TextSize = 20
		TextLabel3.Text = "Local Player:"
		TextLabel3.TextColor3 = currentText1
		TextLabel3.TextXAlignment = Enum.TextXAlignment.Left
		table.insert(text1,TextLabel3)

		Time.Name = "Time"
		Time.Parent = background
		Time.BackgroundTransparency = 1
		Time.BorderSizePixel = 0
		Time.Position = UDim2.new(0, 5, 0, 105)
		Time.Size = UDim2.new(0, 100, 0, 20)
		Time.ZIndex = 10
		Time.Font = Enum.Font.SourceSans
		Time.FontSize = Enum.FontSize.Size14
		Time.Text = "LOADING"
		Time.TextColor3 = currentText1
		Time.TextXAlignment = Enum.TextXAlignment.Left
		table.insert(text1,Time)

		appearance.Name = "appearance"
		appearance.Parent = background
		appearance.BackgroundTransparency = 1
		appearance.BorderSizePixel = 0
		appearance.Position = UDim2.new(0, 5, 0, 55)
		appearance.Size = UDim2.new(0, 100, 0, 20)
		appearance.ZIndex = 10
		appearance.Font = Enum.Font.SourceSans
		appearance.FontSize = Enum.FontSize.Size14
		appearance.Text = "Appearance: LOADING"
		appearance.TextColor3 = currentText1
		appearance.TextXAlignment = Enum.TextXAlignment.Left
		table.insert(text1,appearance)

		maxplayers.Name = "maxplayers"
		maxplayers.Parent = background
		maxplayers.BackgroundTransparency = 1
		maxplayers.BorderSizePixel = 0
		maxplayers.Position = UDim2.new(0, 5, 0, 175)
		maxplayers.Size = UDim2.new(0, 100, 0, 20)
		maxplayers.ZIndex = 10
		maxplayers.Font = Enum.Font.SourceSans
		maxplayers.FontSize = Enum.FontSize.Size14
		maxplayers.Text = "LOADING"
		maxplayers.TextColor3 = currentText1
		maxplayers.TextXAlignment = Enum.TextXAlignment.Left
		table.insert(text1,maxplayers)

		name.Name = "name"
		name.Parent = background
		name.BackgroundTransparency = 1
		name.BorderSizePixel = 0
		name.Position = UDim2.new(0, 5, 0, 215)
		name.Size = UDim2.new(0, 240, 0, 30)
		name.ZIndex = 10
		name.Font = Enum.Font.SourceSans
		name.FontSize = Enum.FontSize.Size14
		name.Text = "Place Name: LOADING"
		name.TextColor3 = currentText1
		name.TextWrapped = true
		name.TextXAlignment = Enum.TextXAlignment.Left
		name.TextYAlignment = Enum.TextYAlignment.Top
		table.insert(text1,name)

		placeid.Name = "placeid"
		placeid.Parent = background
		placeid.BackgroundTransparency = 1
		placeid.BorderSizePixel = 0
		placeid.Position = UDim2.new(0, 5, 0, 195)
		placeid.Size = UDim2.new(0, 100, 0, 20)
		placeid.ZIndex = 10
		placeid.Font = Enum.Font.SourceSans
		placeid.FontSize = Enum.FontSize.Size14
		placeid.Text = "Place ID: LOADING"
		placeid.TextColor3 = currentText1
		placeid.TextXAlignment = Enum.TextXAlignment.Left
		table.insert(text1,placeid)

		jobid.Name = "jobid"
		jobid.Parent = background
		jobid.BackgroundTransparency = 1
		jobid.BorderSizePixel = 0
		jobid.Position = UDim2.new(0, 5, 0, 230)
		jobid.Size = UDim2.new(0, 200, 0, 20)
		jobid.ZIndex = 10
		jobid.Font = Enum.Font.SourceSans
		jobid.FontSize = Enum.FontSize.Size14
		jobid.Text = "Job ID: " .. game.JobId
		jobid.TextColor3 = currentText1
		jobid.TextXAlignment = Enum.TextXAlignment.Left
		table.insert(text1, jobid)

		playerid.Name = "playerid"
		playerid.Parent = background
		playerid.BackgroundTransparency = 1
		playerid.BorderSizePixel = 0
		playerid.Position = UDim2.new(0, 5, 0, 35)
		playerid.Size = UDim2.new(0, 100, 0, 20)
		playerid.ZIndex = 10
		playerid.Font = Enum.Font.SourceSans
		playerid.FontSize = Enum.FontSize.Size14
		playerid.Text = "Player ID: LOADING"
		playerid.TextColor3 = currentText1
		playerid.TextXAlignment = Enum.TextXAlignment.Left
		table.insert(text1,playerid)

		players.Name = "players"
		players.Parent = background
		players.BackgroundTransparency = 1
		players.BorderSizePixel = 0
		players.Position = UDim2.new(0, 5, 0, 155)
		players.Size = UDim2.new(0, 100, 0, 20)
		players.ZIndex = 10
		players.Font = Enum.Font.SourceSans
		players.FontSize = Enum.FontSize.Size14
		players.Text = "LOADING"
		players.TextColor3 = currentText1
		players.TextXAlignment = Enum.TextXAlignment.Left
		table.insert(text1,players)

		CopyApp.Name = "CopyApp"
		CopyApp.Parent = background
		CopyApp.BackgroundColor3 = currentShade2
		CopyApp.BorderSizePixel = 0
		CopyApp.Position = UDim2.new(0, 210, 0, 55)
		CopyApp.Size = UDim2.new(0, 35, 0, 20)
		CopyApp.Font = Enum.Font.SourceSans
		CopyApp.TextSize = 14
		CopyApp.Text = "Copy"
		CopyApp.TextColor3 = currentText1
		CopyApp.ZIndex = 10
		table.insert(shade2,CopyApp)
		table.insert(text1,CopyApp)

		CopyPlrID.Name = "CopyPlrID"
		CopyPlrID.Parent = background
		CopyPlrID.BackgroundColor3 = currentShade2
		CopyPlrID.BorderSizePixel = 0
		CopyPlrID.Position = UDim2.new(0, 210, 0, 35)
		CopyPlrID.Size = UDim2.new(0, 35, 0, 20)
		CopyPlrID.Font = Enum.Font.SourceSans
		CopyPlrID.TextSize = 14
		CopyPlrID.Text = "Copy"
		CopyPlrID.TextColor3 = currentText1
		CopyPlrID.ZIndex = 10
		table.insert(shade2,CopyPlrID)
		table.insert(text1,CopyPlrID)

		CopyPlcID.Name = "CopyPlcID"
		CopyPlcID.Parent = background
		CopyPlcID.BackgroundColor3 = currentShade2
		CopyPlcID.BorderSizePixel = 0
		CopyPlcID.Position = UDim2.new(0, 210, 0, 195)
		CopyPlcID.Size = UDim2.new(0, 35, 0, 20)
		CopyPlcID.Font = Enum.Font.SourceSans
		CopyPlcID.TextSize = 14
		CopyPlcID.Text = "Copy"
		CopyPlcID.TextColor3 = currentText1
		CopyPlcID.ZIndex = 10
		table.insert(shade2,CopyPlcID)
		table.insert(text1,CopyPlcID)

		CopyJobID.Name = "CopyJobID"
		CopyJobID.Parent = background
		CopyJobID.BackgroundColor3 = currentShade2
		CopyJobID.BorderSizePixel = 0
		CopyJobID.Position = UDim2.new(0, 210, 0, 235)
		CopyJobID.Size = UDim2.new(0, 35, 0, 20)
		CopyJobID.Font = Enum.Font.SourceSans
		CopyJobID.TextSize = 14
		CopyJobID.Text = "Copy"
		CopyJobID.TextColor3 = currentText1
		CopyJobID.ZIndex = 10
		table.insert(shade2, CopyJobID)
		table.insert(text1, CopyJobID)

		CopyPlcName.Name = "CopyPlcName"
		CopyPlcName.Parent = background
		CopyPlcName.BackgroundColor3 = currentShade2
		CopyPlcName.BorderSizePixel = 0
		CopyPlcName.Position = UDim2.new(0, 210, 0, 215)
		CopyPlcName.Size = UDim2.new(0, 35, 0, 20)
		CopyPlcName.Font = Enum.Font.SourceSans
		CopyPlcName.TextSize = 14
		CopyPlcName.Text = "Copy"
		CopyPlcName.TextColor3 = currentText1
		CopyPlcName.ZIndex = 10
		table.insert(shade2,CopyPlcName)
		table.insert(text1,CopyPlcName)

		local SINFOGUI = background
		FRAME:TweenPosition(UDim2.new(0.5, -130, 0, 100), "InOut", "Quart", 0.5, true, nil) 
		wait(0.5)
		Exit.MouseButton1Click:Connect(function()
			FRAME:TweenPosition(UDim2.new(0.5, -130, 0, -500), "InOut", "Quart", 0.5, true, nil) 
			wait(0.6)
			FRAME:Destroy()
			canOpenServerinfo = true
		end)
		local Asset = MarketplaceService:GetProductInfo(PlaceId)
		SINFOGUI.name.Text = "Place Name: " .. Asset.Name
		SINFOGUI.playerid.Text = "Player ID: " ..speaker.UserId
		SINFOGUI.maxplayers.Text = Players.MaxPlayers.. " Players Max"
		SINFOGUI.placeid.Text = "Place ID: " ..PlaceId

		CopyApp.MouseButton1Click:Connect(function()
			toClipboard(speaker.CharacterAppearanceId)
		end)
		CopyPlrID.MouseButton1Click:Connect(function()
			toClipboard(speaker.UserId)
		end)
		CopyPlcID.MouseButton1Click:Connect(function()
			toClipboard(PlaceId)
		end)
		CopyJobID.MouseButton1Click:Connect(function()
    		toClipboard(JobId)
		end)
		CopyPlcName.MouseButton1Click:Connect(function()
			toClipboard(Asset.Name)
		end)

		repeat
			players = Players:GetPlayers()
			SINFOGUI.players.Text = #players.. " Player(s)"
			SINFOGUI.appearance.Text = "Appearance: " ..speaker.CharacterAppearanceId
			local seconds = math.floor(workspace.DistributedGameTime)
			local minutes = math.floor(workspace.DistributedGameTime / 60)
			local hours = math.floor(workspace.DistributedGameTime / 60 / 60)
			local seconds = seconds - (minutes * 60)
			local minutes = minutes - (hours * 60)
			if hours < 1 then if minutes < 1 then
					SINFOGUI.Time.Text = seconds .. " Second(s)" else
					SINFOGUI.Time.Text = minutes .. " Minute(s), " .. seconds .. " Second(s)"
				end
			else
				SINFOGUI.Time.Text = hours .. " Hour(s), " .. minutes .. " Minute(s), " .. seconds .. " Second(s)"
			end
			wait(1)
		until SINFOGUI.Parent == nil
	end)
end)

addcmd("jobid", {"copyjobid"}, function(args, speaker)
	toClipboard("roblox://placeId=" .. PlaceId .. "&gameInstanceId=" .. JobId)
end)

addcmd('notifyjobid',{},function(args, speaker)
	notify('JobId / PlaceId',JobId..' / '..PlaceId)
end)

addcmd("joinjobid", {"jjid", "jid"}, function(args, speaker)
	if not args[1] then return notify("Join JobId", "You must provide a JobId.") end
	local success, err = pcall(function()
		TeleportService:TeleportToPlaceInstance(PlaceId, args[1], Players.LocalPlayer)
	end)

    if success then
        notify("Join JobId", "Attempting to join server...")
    else
        notify("Join JobId Error", tostring(err))
    end
end)

addcmd('breakloops',{'break'},function(args, speaker)
	lastBreakTime = tick()
end)

addcmd('gametp',{'gameteleport'},function(args, speaker)
	if not args[1] then return end
	TeleportService:Teleport(args[1])
end)

teleportRespawnHandler = [[
local ok, data = pcall(function() return game:GetService("TeleportService"):GetLocalPlayerTeleportData() end)
if ok and typeof(data) == "CFrame" then
    local Players = game:GetService("Players")
    local ME = Players.LocalPlayer
    while not ME do
        Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
        ME = Players.LocalPlayer
    end

    local Character = ME.Character or ME.CharacterAdded:Wait()
    Character:WaitForChild("HumanoidRootPart")

    local t = tick()
    while (tick() - t) <= 0.3 do
        Character:PivotTo(data)
        task.wait()
    end
end
]]
addcmd("rejoin", {"rj"}, function(args, speaker)
    local data = nil
    if parseBoolean(args[1], false) == true then
        if queueteleport then
            if speaker.Character then
                data = speaker.Character:GetPivot()
                queueteleport(teleportRespawnHandler)
            end
        else
            notify("Incompatible Exploit", "Your exploit does not support this argument (missing queue_on_teleport)")
        end
    end

    if #Players:GetPlayers() <= 1 then
        Players.LocalPlayer:Kick("\nRejoining...")
        task.wait(0.3)
        TeleportService:Teleport(PlaceId, Players.LocalPlayer, data)
    else
        TeleportService:TeleportToPlaceInstance(PlaceId, JobId, Players.LocalPlayer, nil, data)
    end
end)

addcmd("inviteprompt", {}, function(args, speaker)
    local player = getPlayer(args[1], speaker)[1]
    local target = player and Players:FindFirstChild(player)
    if not target then return end
    local success, err = pcall(function()
        ExperienceService:LaunchExperience({
            placeId = PlaceId,
            gameInstanceId = JobId,
            referredByPlayerId = target.UserId
        })
    end)
    if success then
        return "Prompted user. Rejoin for it to work."
    else
        return "There was an error in game:GetService('ExperienceService'):LaunchExperience(). Contact the developer of your exploit."
    end
end)

addcmd("autorejoin", {"autorj"}, function(args, speaker)
	GuiService.ErrorMessageChanged:Connect(function()
		execCmd("rejoin")
	end)
	notify("Auto Rejoin", "Auto rejoin enabled")
end)

addcmd("serverhop", {"shop"}, function(args, speaker)
	-- thanks to Amity for fixing
	local servers = {}
	local req = game:HttpGet("https://games.roblox.com/v1/games/" .. PlaceId .. "/servers/Public?sortOrder=Desc&limit=100&excludeFullGames=true")
	local body = HttpService:JSONDecode(req)

	if body and body.data then
		for i, v in next, body.data do
			if type(v) == "table" and tonumber(v.playing) and tonumber(v.maxPlayers) and v.playing < v.maxPlayers and v.id ~= JobId then
				table.insert(servers, 1, v.id)
			end
		end
	end

	if #servers > 0 then
		TeleportService:TeleportToPlaceInstance(PlaceId, servers[math.random(1, #servers)], Players.LocalPlayer)
	else
		return notify("Serverhop", "Couldn't find a server.")
	end
end)

addcmd("exit", {"shutdown", "leave"}, function(args, speaker)
	game:Shutdown()
end)

noclipConnection = nil
noclipParts = {}

addcmd("noclip", {}, function(args, speaker)
    execCmd("unnoclip nonotify")

    noclipConnection = RunService.Stepped:Connect(function()
        local character = speaker.Character
        if not character then return end

        for _, part in character:GetDescendants() do
            if part:IsA("BasePart") and part.CanCollide == true and part.Name ~= floatName then
                part.CanCollide = false
                noclipParts[part] = true
            end
        end
    end)

    isClipped = false

    if args[1] ~= "nonotify" then notify("Noclip", "Noclip Enabled") end
end)

addcmd("unnoclip", {"clip"}, function(args, speaker)
    if noclipConnection ~= nil then
        noclipConnection:Disconnect()
        noclipConnection = nil
    end
    for part in noclipParts do
    	if part.Parent then part.CanCollide = true end
    end
    table.clear(noclipParts)

    isClipped = true

    if args[1] ~= "nonotify" then notify("Noclip", "Noclip Disabled") end
end)

addcmd("togglenoclip", {}, function(args, speaker)
    execCmd(isClipped and "noclip" or "unnoclip")
end)

FLYING = false
QEfly = true
iyflyspeed = 1
vehicleflyspeed = 1
function sFLY(vfly)
	local plr = Players.LocalPlayer
	local char = plr.Character or plr.CharacterAdded:Wait()
	local humanoid = char:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		repeat task.wait() until char:FindFirstChildOfClass("Humanoid")
		humanoid = char:FindFirstChildOfClass("Humanoid")
	end

	if flyKeyDown or flyKeyUp then
		flyKeyDown:Disconnect()
		flyKeyUp:Disconnect()
	end

	local T = getRoot(char)
	local CONTROL = {F = 0, B = 0, L = 0, R = 0, Q = 0, E = 0}
	local lCONTROL = {F = 0, B = 0, L = 0, R = 0, Q = 0, E = 0}
	local SPEED = 0

	local function FLY()
		FLYING = true
		local BG = Instance.new('BodyGyro')
		local BV = Instance.new('BodyVelocity')
		BG.P = 9e4
		BG.Parent = T
		BV.Parent = T
		BG.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
		BG.CFrame = T.CFrame
		BV.Velocity = Vector3.new(0, 0, 0)
		BV.MaxForce = Vector3.new(9e9, 9e9, 9e9)
		task.spawn(function()
			repeat task.wait()
				local camera = workspace.CurrentCamera
				if not vfly and humanoid then
					humanoid.PlatformStand = true
				end

				if CONTROL.L + CONTROL.R ~= 0 or CONTROL.F + CONTROL.B ~= 0 or CONTROL.Q + CONTROL.E ~= 0 then
					SPEED = 50
				elseif not (CONTROL.L + CONTROL.R ~= 0 or CONTROL.F + CONTROL.B ~= 0 or CONTROL.Q + CONTROL.E ~= 0) and SPEED ~= 0 then
					SPEED = 0
				end
				if (CONTROL.L + CONTROL.R) ~= 0 or (CONTROL.F + CONTROL.B) ~= 0 or (CONTROL.Q + CONTROL.E) ~= 0 then
					BV.Velocity = ((camera.CFrame.LookVector * (CONTROL.F + CONTROL.B)) + ((camera.CFrame * CFrame.new(CONTROL.L + CONTROL.R, (CONTROL.F + CONTROL.B + CONTROL.Q + CONTROL.E) * 0.2, 0).p) - camera.CFrame.p)) * SPEED
					lCONTROL = {F = CONTROL.F, B = CONTROL.B, L = CONTROL.L, R = CONTROL.R}
				elseif (CONTROL.L + CONTROL.R) == 0 and (CONTROL.F + CONTROL.B) == 0 and (CONTROL.Q + CONTROL.E) == 0 and SPEED ~= 0 then
					BV.Velocity = ((camera.CFrame.LookVector * (lCONTROL.F + lCONTROL.B)) + ((camera.CFrame * CFrame.new(lCONTROL.L + lCONTROL.R, (lCONTROL.F + lCONTROL.B + CONTROL.Q + CONTROL.E) * 0.2, 0).p) - camera.CFrame.p)) * SPEED
				else
					BV.Velocity = Vector3.new(0, 0, 0)
				end
				BG.CFrame = camera.CFrame
			until not FLYING
			CONTROL = {F = 0, B = 0, L = 0, R = 0, Q = 0, E = 0}
			lCONTROL = {F = 0, B = 0, L = 0, R = 0, Q = 0, E = 0}
			SPEED = 0
			BG:Destroy()
			BV:Destroy()

			if humanoid then humanoid.PlatformStand = false end
		end)
	end

	flyKeyDown = UserInputService.InputBegan:Connect(function(input, processed)
		if processed then return end
		if input.KeyCode == Enum.KeyCode.W then
			CONTROL.F = (vfly and vehicleflyspeed or iyflyspeed)
		elseif input.KeyCode == Enum.KeyCode.S then
			CONTROL.B = - (vfly and vehicleflyspeed or iyflyspeed)
		elseif input.KeyCode == Enum.KeyCode.A then
			CONTROL.L = - (vfly and vehicleflyspeed or iyflyspeed)
		elseif input.KeyCode == Enum.KeyCode.D then
			CONTROL.R = (vfly and vehicleflyspeed or iyflyspeed)
		elseif input.KeyCode == Enum.KeyCode.E and QEfly then
			CONTROL.Q = (vfly and vehicleflyspeed or iyflyspeed)*2
		elseif input.KeyCode == Enum.KeyCode.Q and QEfly then
			CONTROL.E = -(vfly and vehicleflyspeed or iyflyspeed)*2
		end
		pcall(function() camera.CameraType = Enum.CameraType.Track end)
	end)

	flyKeyUp = UserInputService.InputEnded:Connect(function(input, processed)
		if processed then return end
		if input.KeyCode == Enum.KeyCode.W then
			CONTROL.F = 0
		elseif input.KeyCode == Enum.KeyCode.S then
			CONTROL.B = 0
		elseif input.KeyCode == Enum.KeyCode.A then
			CONTROL.L = 0
		elseif input.KeyCode == Enum.KeyCode.D then
			CONTROL.R = 0
		elseif input.KeyCode == Enum.KeyCode.E then
			CONTROL.Q = 0
		elseif input.KeyCode == Enum.KeyCode.Q then
			CONTROL.E = 0
		end
	end)
	FLY()
end

function NOFLY()
	FLYING = false
	if flyKeyDown or flyKeyUp then flyKeyDown:Disconnect() flyKeyUp:Disconnect() end
	if Players.LocalPlayer.Character:FindFirstChildOfClass('Humanoid') then
		Players.LocalPlayer.Character:FindFirstChildOfClass('Humanoid').PlatformStand = false
	end
	pcall(function() workspace.CurrentCamera.CameraType = Enum.CameraType.Custom end)
end

local velocityHandlerName = randomString()
local gyroHandlerName = randomString()
local mobileflyhand = nil

function unmobilefly(speaker)
	pcall(function()
		FLYING = false
		local root = getRoot(speaker.Character)
		root:FindFirstChild(velocityHandlerName):Destroy()
		root:FindFirstChild(gyroHandlerName):Destroy()
		speaker.Character:FindFirstChildWhichIsA("Humanoid").PlatformStand = false
		mobileflyhand:Disconnect()
	end)
end

function mobilefly(speaker, vfly)
	unmobilefly(speaker)
	FLYING = true

	local root = getRoot(speaker.Character)
	local camera = workspace.CurrentCamera
	local v3none = Vector3.new()
	local v3zero = Vector3.new(0, 0, 0)
	local v3inf = Vector3.new(9e9, 9e9, 9e9)

	local controlModule = require(speaker.PlayerScripts:WaitForChild("PlayerModule"):WaitForChild("ControlModule"))
	local bv = Instance.new("BodyVelocity")
	bv.Name = velocityHandlerName
	bv.Parent = root
	bv.MaxForce = v3zero
	bv.Velocity = v3zero

	local bg = Instance.new("BodyGyro")
	bg.Name = gyroHandlerName
	bg.Parent = root
	bg.MaxTorque = v3inf
	bg.P = 1000
	bg.D = 50

	mobileflyhand = RunService.RenderStepped:Connect(function()
		root = getRoot(speaker.Character)
		camera = workspace.CurrentCamera
		if speaker.Character:FindFirstChildWhichIsA("Humanoid") and root and root:FindFirstChild(velocityHandlerName) and root:FindFirstChild(gyroHandlerName) then
			local humanoid = speaker.Character:FindFirstChildWhichIsA("Humanoid")
			local VelocityHandler = root:FindFirstChild(velocityHandlerName)
			local GyroHandler = root:FindFirstChild(gyroHandlerName)

			VelocityHandler.MaxForce = v3inf
			GyroHandler.MaxTorque = v3inf
			if not vfly then humanoid.PlatformStand = true end
			GyroHandler.CFrame = camera.CoordinateFrame
			VelocityHandler.Velocity = v3none

			local direction = controlModule:GetMoveVector()
			if direction.X > 0 then
				VelocityHandler.Velocity = VelocityHandler.Velocity + camera.CFrame.RightVector * (direction.X * ((vfly and vehicleflyspeed or iyflyspeed) * 50))
			end
			if direction.X < 0 then
				VelocityHandler.Velocity = VelocityHandler.Velocity + camera.CFrame.RightVector * (direction.X * ((vfly and vehicleflyspeed or iyflyspeed) * 50))
			end
			if direction.Z > 0 then
				VelocityHandler.Velocity = VelocityHandler.Velocity - camera.CFrame.LookVector * (direction.Z * ((vfly and vehicleflyspeed or iyflyspeed) * 50))
			end
			if direction.Z < 0 then
				VelocityHandler.Velocity = VelocityHandler.Velocity - camera.CFrame.LookVector * (direction.Z * ((vfly and vehicleflyspeed or iyflyspeed) * 50))
			end
		end
	end)
end

addcmd('fly',{},function(args, speaker)
	if not IsOnMobile then
		NOFLY()
		wait()
		sFLY()
	else
		mobilefly(speaker)
	end
	if args[1] and isNumber(args[1]) then
		iyflyspeed = args[1]
	end
end)

addcmd('flyspeed',{'flysp'},function(args, speaker)
	local speed = args[1] or 1
	if isNumber(speed) then
		iyflyspeed = speed
	end
end)

addcmd('unfly',{'nofly','novfly','unvehiclefly','novehiclefly','unvfly'},function(args, speaker)
	if not IsOnMobile then NOFLY() else unmobilefly(speaker) end
end)

addcmd('vfly',{'vehiclefly'},function(args, speaker)
	if not IsOnMobile then
		NOFLY()
		wait()
		sFLY(true)
	else
		mobilefly(speaker, true)
	end
	if args[1] and isNumber(args[1]) then
		vehicleflyspeed = args[1]
	end
end)

addcmd('togglevfly',{},function(args, speaker)
	if FLYING then
		if not IsOnMobile then NOFLY() else unmobilefly(speaker) end
	else
		if not IsOnMobile then sFLY(true) else mobilefly(speaker, true) end
	end
end)

addcmd('vflyspeed',{'vflysp','vehicleflyspeed','vehicleflysp'},function(args, speaker)
	local speed = args[1] or 1
	if isNumber(speed) then
		vehicleflyspeed = speed
	end
end)

addcmd('qefly',{'flyqe'},function(args, speaker)
	if args[1] == 'false' then
		QEfly = false
	else
		QEfly = true
	end
end)

addcmd('togglefly',{},function(args, speaker)
	if FLYING then
		if not IsOnMobile then NOFLY() else unmobilefly(speaker) end
	else
		if not IsOnMobile then sFLY() else mobilefly(speaker) end
	end
end)

CFspeed = 50
addcmd('cframefly', {'cfly'}, function(args, speaker)
	if args[1] and isNumber(args[1]) then
		CFspeed = args[1]
	end

	-- Full credit to peyton#9148 (apeyton)
	speaker.Character:FindFirstChildOfClass('Humanoid').PlatformStand = true
	local Head = speaker.Character:WaitForChild("Head")
	Head.Anchored = true
	if CFloop then CFloop:Disconnect() end
	CFloop = RunService.Heartbeat:Connect(function(deltaTime)
		local moveDirection = speaker.Character:FindFirstChildOfClass('Humanoid').MoveDirection * (CFspeed * deltaTime)
		local headCFrame = Head.CFrame
		local camera = workspace.CurrentCamera
		local cameraCFrame = camera.CFrame
		local cameraOffset = headCFrame:ToObjectSpace(cameraCFrame).Position
		cameraCFrame = cameraCFrame * CFrame.new(-cameraOffset.X, -cameraOffset.Y, -cameraOffset.Z + 1)
		local cameraPosition = cameraCFrame.Position
		local headPosition = headCFrame.Position

		local objectSpaceVelocity = CFrame.new(cameraPosition, Vector3.new(headPosition.X, cameraPosition.Y, headPosition.Z)):VectorToObjectSpace(moveDirection)
		Head.CFrame = CFrame.new(headPosition) * (cameraCFrame - cameraPosition) * CFrame.new(objectSpaceVelocity)
	end)
end)

addcmd('uncframefly',{'uncfly'},function(args, speaker)
	if CFloop then
		CFloop:Disconnect()
		speaker.Character:FindFirstChildOfClass('Humanoid').PlatformStand = false
		local Head = speaker.Character:WaitForChild("Head")
		Head.Anchored = false
	end
end)

addcmd('cframeflyspeed',{'cflyspeed'},function(args, speaker)
	if isNumber(args[1]) then
		CFspeed = args[1]
	end
end)

floating = false
local beganListener: RBXScriptConnection
local endListener: RBXScriptConnection
local floatingFunc: RBXScriptConnection

addcmd('float', {'platform'},function(args, speaker)
	local pchar = speaker.Character
	floatName = randomString()
	floating = true
	
	if pchar and not pchar:FindFirstChild(floatName) then
		task.spawn(function()
			local floatPoint = -3.1
			local floatPart = Instance.new('Part')
			floatPart.Name = floatName
			floatPart.Parent = pchar
			floatPart.Transparency = 1
			floatPart.Size = Vector3.new(2, 0.2, 1.5)
			floatPart.Anchored = true
			
			notify('Float', 'Started floating (Q = down & E = up)')
			
			beganListener = UserInputService.InputBegan:Connect(function(key, processed)
				if processed then return end

				if key.KeyCode == Enum.KeyCode.Q then
					floatPoint -= 0.5
				end
				if key.KeyCode == Enum.KeyCode.E then
					floatPoint += 1.5
				end
			end)
			endListener = UserInputService.InputEnded:Connect(function(key, processed)
				if processed then return end

				if key.KeyCode == Enum.KeyCode.Q then
					floatPoint += 0.5
				end
				if key.KeyCode == Enum.KeyCode.E then
					floatPoint -= 1.5
				end
			end)
			
			floatDied = speaker.Character:FindFirstChildOfClass('Humanoid').Died:Connect(function()
				floatingFunc:Disconnect()
				floatPart:Destroy()
				floatDied:Disconnect()
				beganListener:Disconnect()
				endListener:Disconnect()
				floatName = nil
			end)
			local function floatPadLoop()
				if pchar and pchar:FindFirstChild(floatName) and getRoot(pchar) then
					floatPart.CFrame = getRoot(pchar).CFrame * CFrame.new(0, floatPoint, 0)
				else
					floatingFunc:Disconnect()
					floatPart:Destroy()
					floatDied:Disconnect()
					beganListener:Disconnect()
					endListener:Disconnect()
					floatName = nil
				end
			end			
			floatingFunc = RunService.PreAnimation:Connect(floatPadLoop)
		end)
	end
end)

addcmd('unfloat',{'nofloat','unplatform','noplatform'},function(args, speaker)
	floating = false
	local pchar = speaker.Character
	notify('Float', 'Stopped floating')
	if pchar:FindFirstChild(floatName) then
		pchar:FindFirstChild(floatName):Destroy()
	end
	if floatDied then
		floatingFunc:Disconnect()
		floatDied:Disconnect()
		beganListener:Disconnect()
		endListener:Disconnect()
		floatName = nil
	end
end)

addcmd('togglefloat',{},function(args, speaker)
	if floating then
		execCmd('unfloat')
	else
		execCmd('float')
	end
end)

swimming = false
local oldgrav = workspace.Gravity
local swimbeat = nil
addcmd('swim',{},function(args, speaker)
	if not swimming and speaker and speaker.Character and speaker.Character:FindFirstChildWhichIsA("Humanoid") then
		oldgrav = workspace.Gravity
		workspace.Gravity = 0
		local swimDied = function()
			workspace.Gravity = oldgrav
			swimming = false
		end
		local Humanoid = speaker.Character:FindFirstChildWhichIsA("Humanoid")
		gravReset = Humanoid.Died:Connect(swimDied)
		local enums = Enum.HumanoidStateType:GetEnumItems()
		table.remove(enums, table.find(enums, Enum.HumanoidStateType.None))
		for i, v in pairs(enums) do
			Humanoid:SetStateEnabled(v, false)
		end
		Humanoid:ChangeState(Enum.HumanoidStateType.Swimming)
		swimbeat = RunService.Heartbeat:Connect(function()
			pcall(function()
				getRoot(speaker.Character).Velocity = ((Humanoid.MoveDirection ~= Vector3.new() or UserInputService:IsKeyDown(Enum.KeyCode.Space)) and getRoot(speaker.Character).Velocity or Vector3.new())
			end)
		end)
		swimming = true
	end
end)

addcmd('unswim',{'noswim'},function(args, speaker)
	if speaker and speaker.Character and speaker.Character:FindFirstChildWhichIsA("Humanoid") then
		workspace.Gravity = oldgrav
		swimming = false
		if gravReset then
			gravReset:Disconnect()
		end
		if swimbeat ~= nil then
			swimbeat:Disconnect()
			swimbeat = nil
		end
		local Humanoid = speaker.Character:FindFirstChildWhichIsA("Humanoid")
		local enums = Enum.HumanoidStateType:GetEnumItems()
		table.remove(enums, table.find(enums, Enum.HumanoidStateType.None))
		for i, v in pairs(enums) do
			Humanoid:SetStateEnabled(v, true)
		end
	end
end)

addcmd('toggleswim',{},function(args, speaker)
	if swimming then
		execCmd('unswim')
	else
		execCmd('swim')
	end
end)

function find_duplicate_wps(wpname_lc)
	for i = #WayPoints, 1, -1 do
		if tostring(WayPoints[i].NAME):lower() == wpname_lc then
			table.remove(WayPoints, i)
		end
	end
	if AllWaypoints ~= nil then
		for i = #AllWaypoints, 1, -1 do
			if tostring(AllWaypoints[i].NAME):lower() == wpname_lc and AllWaypoints[i].GAME == PlaceId then
				table.remove(AllWaypoints, i)
			end
		end
	end
end

addcmd('setwaypoint',{'swp','setwp','spos','saveposition','savepos'},function(args, speaker)
	local WPName = tostring(getstring(1, args)) or ""
	local wpname_lc = WPName:lower()
	local torso = getRoot(speaker.Character)
	if not torso then return end

	find_duplicate_wps(wpname_lc)

	notify('Modified Waypoints',"Created waypoint: "..WPName)
	local coords = {math.floor(torso.Position.X), math.floor(torso.Position.Y), math.floor(torso.Position.Z)}
	WayPoints[#WayPoints + 1] = {NAME = WPName, COORD = coords, GAME = PlaceId}
	if AllWaypoints ~= nil then
		AllWaypoints[#AllWaypoints + 1] = {NAME = WPName, COORD = coords, GAME = PlaceId}
	end
	refreshwaypoints()
	updatesaves()
end)

addcmd('waypointpos',{'wpp','setwaypointposition','setpos','setwaypointpos'},function(args, speaker)
	local WPName = tostring(getstring(1, args)) or ""
	local wpname_lc = WPName:lower()

	local x, y, z = tonumber(args[2]), tonumber(args[3]), tonumber(args[4])
	if not x or not y or not z then
		return notify("Unable to Create Waypoint", "You must give a position in the format X Y Z.")
	end

	find_duplicate_wps(wpname_lc)

	notify('Modified Waypoints',"Created waypoint: "..WPName)
	WayPoints[#WayPoints + 1] = {NAME = WPName, COORD = {x, y, z}, GAME = PlaceId}
	if AllWaypoints ~= nil then
		AllWaypoints[#AllWaypoints + 1] = {NAME = WPName, COORD = {x, y, z}, GAME = PlaceId}
	end

	refreshwaypoints()
	updatesaves()
end)

addcmd('waypoints',{'positions'},function(args, speaker)
	if SettingsOpen == false then SettingsOpen = true
		Settings:TweenPosition(UDim2.new(0, 0, 0, 45), "InOut", "Quart", 0.5, true, nil)
		CMDsF.Visible = false
	end
	KeybindsFrame:TweenPosition(UDim2.new(0, 0, 0, 175), "InOut", "Quart", 0.5, true, nil)
	AliasesFrame:TweenPosition(UDim2.new(0, 0, 0, 175), "InOut", "Quart", 0.5, true, nil)
	PluginsFrame:TweenPosition(UDim2.new(0, 0, 0, 175), "InOut", "Quart", 0.5, true, nil)
	PositionsFrame:TweenPosition(UDim2.new(0, 0, 0, 0), "InOut", "Quart", 0.5, true, nil)
	wait(0.5)
	SettingsHolder.Visible = false
	maximizeHolder()
end)

waypointParts = {}
addcmd('showwaypoints',{'showwp','showwps'},function(args, speaker)
	execCmd('hidewaypoints')
	wait()
	for i,_ in pairs(WayPoints) do
		local x = WayPoints[i].COORD[1]
		local y = WayPoints[i].COORD[2]
		local z = WayPoints[i].COORD[3]
		local part = Instance.new("Part")
		part.Size = Vector3.new(5,5,5)
		part.CFrame = CFrame.new(x,y,z)
		part.Parent = workspace
		part.Anchored = true
		part.CanCollide = false
		table.insert(waypointParts,part)
		local view = Instance.new("BoxHandleAdornment")
		view.Adornee = part
		view.AlwaysOnTop = true
		view.ZIndex = 10
		view.Size = part.Size
		view.Parent = part
	end

	local pwppos
	for i,v in pairs(pWayPoints) do
		pwppos = pWayPoints[i].COORD[1] 
		if not pwppos or not pwppos.Parent then continue end
		local view = Instance.new("BoxHandleAdornment")
		view.Adornee = pWayPoints[i].COORD[1]
		view.AlwaysOnTop = true
		view.ZIndex = 10
		view.Size = pWayPoints[i].COORD[1].Size
		view.Parent = pWayPoints[i].COORD[1]
		table.insert(waypointParts,view)
	end
end)

addcmd('hidewaypoints',{'hidewp','hidewps'},function(args, speaker)
	for i,v in pairs(waypointParts) do
		v:Destroy()
	end
	waypointParts = {}
end)

local walkto = false
local waypointwalkto = false
WPactiveTween = nil

function stopwpping(wphuman, wproot)
	local wasWalking = waypointwalkto
	waypointwalkto = false
	if WPactiveTween then
		WPactiveTween:Cancel()
		WPactiveTween = nil
	end
	if wphuman and wasWalking then
		wphuman.WalkToPoint = wproot.Position
	end
end

function waypointmover(WPName: string, mode: string, speaker: Player)
	local wpchr = speaker.Character 
	if not wpchr then return false end
	local wproot = getRoot(wpchr)
	if not wproot then return false end
	local wphuman = wpchr:FindFirstChildOfClass('Humanoid')
	if not wphuman and (mode == "walkto" or mode == "pathfind") then return false end

	stopwpping(wphuman, wproot)
	local wpname_lc = tostring(WPName):lower()

	local function runPathfind(targetPos: Vector3, targetPart: BasePart?)
		task.wait()
		if wphuman.SeatPart then
			wphuman.Sit = false
			task.wait(.1)
		end

		local path = PathService:CreatePath()
		waypointwalkto = true

		task.spawn(function()
			while waypointwalkto and speaker.Character and wphuman.Parent and wproot.Parent do
				if targetPart then
					if not targetPart.Parent then break end
					targetPos = targetPart.Position
				end

				if (targetPos - wproot.Position).Magnitude <= 5 then
					break
				end

				local success = pcall(function()
					path:ComputeAsync(wproot.Position, targetPos)
				end)

				if success and path.Status == Enum.PathStatus.Success then
					local waypoints = path:GetWaypoints()
					for waypointIndex = 2, #waypoints do
						if not waypointwalkto or not wphuman.Parent or not wproot.Parent then break end
						local waypoint = waypoints[waypointIndex]
						if waypoint.Action == Enum.PathWaypointAction.Jump then
							wphuman.Jump = true
						end
						wphuman:MoveTo(waypoint.Position)

						local timeout = os.clock() + 3
						while waypointwalkto and wphuman.Parent and wproot.Parent and (waypoint.Position - wproot.Position).Magnitude > 5 and os.clock() < timeout do
							task.wait()
						end
					end
				else
					wphuman:MoveTo(targetPos)
					task.wait(0.25)
				end
				task.wait()
			end
			waypointwalkto = false
		end)
	end

	for i, _ in pairs(WayPoints) do
		if tostring(WayPoints[i].NAME):lower() == wpname_lc then
			local x = WayPoints[i].COORD[1]
			local y = WayPoints[i].COORD[2]
			local z = WayPoints[i].COORD[3]
			local TrueCoords = Vector3.new(x, y, z)

			if mode == "default" then
				wproot.CFrame = CFrame.new(TrueCoords)
			elseif mode == "tween" then
				WPactiveTween = TweenService:Create(wproot, TweenInfo.new(tweenSpeed, Enum.EasingStyle.Linear), {CFrame = CFrame.new(TrueCoords)})
				WPactiveTween:Play()
			elseif mode == "walkto" then
				if wphuman.SeatPart then
					wphuman.Sit = false
					task.wait(.1)
				end
				waypointwalkto = true
				wphuman.WalkToPoint = TrueCoords
			elseif mode == "pathfind" then
				runPathfind(TrueCoords, nil)
			end
			return true
		end
	end

	for i, _ in pairs(pWayPoints) do
		if tostring(pWayPoints[i].NAME):lower() == wpname_lc then
			local pwppos = pWayPoints[i].COORD[1]
			if not pwppos or not pwppos.Parent then continue end

			if mode == "default" then
				wproot.CFrame = CFrame.new(pwppos.Position)
			elseif mode == "tween" then
				WPactiveTween = TweenService:Create(wproot, TweenInfo.new(tweenSpeed, Enum.EasingStyle.Linear), {CFrame = CFrame.new(pwppos.Position)})
				WPactiveTween:Play()
			elseif mode == "walkto" then
				if wphuman.SeatPart then
					wphuman.Sit = false
					task.wait(.1)
				end
				waypointwalkto = true
				wphuman.WalkToPoint = pwppos.Position
			elseif mode == "pathfind" then
				runPathfind(pwppos.Position, pwppos)
			end
			return true
		end
	end

	return false
end

addcmd('waypoint',{'wp','lpos','loadposition','loadpos'},function(args, speaker)
	local WPName = tostring(getstring(1, args))
	local pwork = waypointmover(WPName, "default", speaker)
	if not pwork then return notify("Waypoint Error", "Failed to move to waypoint.") end
end)

tweenSpeed = 1
addcmd('tweenspeed',{'tspeed'},function(args, speaker)
	local newSpeed = tonumber(args[1]) or 1
	if newSpeed > 0 then
		tweenSpeed = newSpeed
	end
end)

addcmd('tweenwaypoint',{'twp'},function(args, speaker)
	local WPName = tostring(getstring(1, args))
	local pwork = waypointmover(WPName, "tween", speaker)
	if not pwork then return notify("Waypoint Error", "Failed to move to waypoint.") end	
end)

addcmd('walktowaypoint',{'wtwp'},function(args, speaker)
	local WPName = tostring(getstring(1, args))
	local pwork = waypointmover(WPName, "walkto", speaker)
	if not pwork then return notify("Waypoint Error", "Failed to move to waypoint.") end	
end)

addcmd('pathfindwalktowaypoint',{'pathfindwalktowp', 'pfwtwp'},function(args, speaker)
	local WPName = tostring(getstring(1, args))
	local pwork = waypointmover(WPName, "pathfind", speaker)
	if not pwork then return notify("Waypoint Error", "Failed to move to waypoint.") end	
end)

function remove_waypoints(tbl, wpna: string, rmmode: boolean, shouldNotify: boolean)
	if not tbl then return end
	for i = #tbl, 1, -1 do
		local v = tbl[i]
		if rmmode then
			if v.GAME == PlaceId then
				table.remove(tbl, i)
			end
		elseif v.NAME:lower() == wpna then
			if not v.GAME or v.GAME == PlaceId then
				if shouldNotify then
					notify('Modified Waypoints', "Deleted waypoint: " .. v.NAME)
				end
				table.remove(tbl, i)
			end
		end
	end
end

function wprm(wpna: string?, rmmode: boolean)
	local targetName = wpna and wpna:lower() or ""
	
	remove_waypoints(WayPoints, targetName, rmmode, not rmmode)
	remove_waypoints(AllWaypoints, targetName, rmmode, false)
	remove_waypoints(pWayPoints, targetName, rmmode, not rmmode)

	refreshwaypoints()
	updatesaves()
end

addcmd('deletewaypoint', {'dwp','dpos','deleteposition','deletepos'}, function(args, speaker)
	local passdin = getstring(1, args) or ""
	wprm(tostring(passdin), false)
end)

addcmd('clearwaypoints', {'cwp','clearpositions','cpos','clearpos'}, function(args, speaker)
	WayPoints = {}
	pWayPoints = {}
	AllWaypoints = {}
	refreshwaypoints()
	updatesaves()
	notify('Modified Waypoints', 'Removed all waypoints')
end)

addcmd('cleargamewaypoints', {'cgamewp'}, function(args, speaker)
	wprm(nil, true)
	notify('Modified Waypoints', 'Deleted game waypoints')
end)

local coreGuiTypeNames = {
	-- predefined aliases
	["inventory"] = Enum.CoreGuiType.Backpack,
	["leaderboard"] = Enum.CoreGuiType.PlayerList,
	["emotes"] = Enum.CoreGuiType.EmotesMenu
}

-- Load the full list of enums
for _, enumItem in ipairs(Enum.CoreGuiType:GetEnumItems()) do
	coreGuiTypeNames[enumItem.Name:lower()] = enumItem
end

addcmd('enable',{},function(args, speaker)
	local input = args[1] and args[1]:lower()
	if input then
		if input == "reset" then
			StarterGui:SetCore("ResetButtonCallback", true)
		else
			local coreGuiType = coreGuiTypeNames[input]
			if coreGuiType then
				StarterGui:SetCoreGuiEnabled(coreGuiType, true)
			end
		end
	end
end)

addcmd('disable',{},function(args, speaker)
	local input = args[1] and args[1]:lower()
	if input then
		if input == "reset" then
			StarterGui:SetCore("ResetButtonCallback", false)
		else
			local coreGuiType = coreGuiTypeNames[input]
			if coreGuiType then
				StarterGui:SetCoreGuiEnabled(coreGuiType, false)
			end
		end
	end
end)

local invisGUIS = {}
addcmd('showguis',{},function(args, speaker)
	for i,v in pairs(PlayerGui:GetDescendants()) do
		if (v:IsA("Frame") or v:IsA("ImageLabel") or v:IsA("ScrollingFrame")) and not v.Visible then
			v.Visible = true
			if not FindInTable(invisGUIS,v) then
				table.insert(invisGUIS,v)
			end
		end
	end
end)

addcmd('unshowguis',{},function(args, speaker)
	for i,v in pairs(invisGUIS) do
		v.Visible = false
	end
	invisGUIS = {}
end)

local hiddenGUIS = {}
addcmd('hideguis',{},function(args, speaker)
	for i,v in pairs(PlayerGui:GetDescendants()) do
		if (v:IsA("Frame") or v:IsA("ImageLabel") or v:IsA("ScrollingFrame")) and v.Visible then
			v.Visible = false
			if not FindInTable(hiddenGUIS,v) then
				table.insert(hiddenGUIS,v)
			end
		end
	end
end)

addcmd('unhideguis',{},function(args, speaker)
	for i,v in pairs(hiddenGUIS) do
		v.Visible = true
	end
	hiddenGUIS = {}
end)

function deleteGuisAtPos()
	pcall(function()
		local guisAtPosition = PlayerGui:GetGuiObjectsAtPosition(IYMouse.X, IYMouse.Y)
		for _, gui in pairs(guisAtPosition) do
			if gui.Visible == true then
				gui:Destroy()
			end
		end
	end)
end

local deleteGuiInput
addcmd('guidelete',{},function(args, speaker)
	deleteGuiInput = UserInputService.InputBegan:Connect(function(input, gameProcessedEvent)
		if not gameProcessedEvent then
			if input.KeyCode == Enum.KeyCode.Backspace then
				deleteGuisAtPos()
			end
		end
	end)
	notify('GUI Delete Enabled','Hover over a GUI and press backspace to delete it')
end)

addcmd('unguidelete',{'noguidelete'},function(args, speaker)
	if deleteGuiInput then deleteGuiInput:Disconnect() end
	notify('GUI Delete Disabled','GUI backspace delete has been disabled')
end)

local wasStayOpen = StayOpen
addcmd('hideiy',{},function(args, speaker)
	isHidden = true
	wasStayOpen = StayOpen
	if StayOpen == true then
		StayOpen = false
		On.BackgroundTransparency = 1
	end
	minimizeNum = 0
	minimizeHolder()
	if not (args[1] and tostring(args[1]) == 'nonotify') then notify('IY Hidden','You can press the prefix key to access the command bar') end
end)

addcmd('showiy',{'unhideiy'},function(args, speaker)
	isHidden = false
	minimizeNum = -20
	if wasStayOpen then
		maximizeHolder()
		StayOpen = true
		On.BackgroundTransparency = 0
	else
		minimizeHolder()
	end
end)

addcmd('rec', {'record'}, function(args, speaker)
	return COREGUI:ToggleRecording()
end)

addcmd('screenshot', {'scrnshot'}, function(args, speaker)
	return COREGUI:TakeScreenshot()
end)

addcmd('togglefs', {'togglefullscreen'}, function(args, speaker)
	return GuiService:ToggleFullscreen()
end)

addcmd('inspect', {'examine'}, function(args, speaker)
	for _, v in ipairs(getPlayer(args[1], speaker)) do
		GuiService:CloseInspectMenu()
		GuiService:InspectPlayerFromUserId(Players[v].UserId)
	end
end)

addcmd("savegame", {"saveplace"}, function(args, speaker)
	if saveinstance then
		notify("Loading", "Downloading game. This will take a while")
		saveinstance()
		notify("Game Saved", "Saved place to the workspace folder within your exploit folder.")
	else
		notify("Incompatible Exploit", "Your exploit does not support this command (missing saveinstance)")
	end
end)

addcmd("savelogs", {"saveclogs", "saveconsolelogs"}, function(args, speaker)
    local placeName = CleanFileName(MarketplaceService:GetProductInfo(PlaceId).Name)
    local writelogs = '-- Infinite Yield console logs for "'..placeName..'"\n'
    local getLogMessages = LogService:GetLogHistory()
    local array = {}
    local writelogsFile

    if not writefileExploit() then
		return notify('Incompatible Exploit','Your exploit does not support read/writefile.')
	end

    notify("Loading",'Hold on a sec')
    for i, v in ipairs(getLogMessages) do
        local logMessage = v.message
        local logMessageName = v.messageType.Name
        local logMessageType = logMessageName:gsub('Message', '')
        local logMessageTimestamp = os.date('%H:%M:%S', v.timestamp)
        local formattedString = string.format('%s [%s] %s', logMessageTimestamp, logMessageType, logMessage).."\n"
        array[i] = formattedString
    end

	writelogsFile = writelogs..'\n'..table.concat(array)

	local fileext = 0
    local function nameFile()
    	local file
   		pcall(function() file = readfile(placeName..' Console Logs ('..fileext..').txt') end)
    	if file then
    		fileext += 1
        	nameFile()
    	else
        	writefileCooldown(placeName..' Console Logs ('..fileext..').txt', writelogsFile)
    	end
	end
        
	nameFile()
    notify('Success','Saved console logs to the workspace within your exploit folder.')
end)

addcmd("clearerror", {"clearerrors"}, function(args, speaker)
    GuiService:ClearError()
end)

addcmd("antigameplaypaused", {}, function(args, speaker)
    pcall(function() networkPaused:Disconnect() end)
    networkPaused = COREGUI.RobloxGui.ChildAdded:Connect(function(obj)
        if obj.Name == "CoreScripts/NetworkPause" then
            obj:Destroy()
        end
    end)
    COREGUI.RobloxGui["CoreScripts/NetworkPause"]:Destroy()
end)

addcmd("unantigameplaypaused", {}, function(args, speaker)
    networkPaused:Disconnect()
end)

addcmd('clientantikick',{'antikick'},function(args, speaker)
	if not hookmetamethod then 
		return notify('Incompatible Exploit','Your exploit does not support this command (missing hookmetamethod)')
	end
	local LocalPlayer = Players.LocalPlayer
	local oldNamecall; oldNamecall = hookmetamethod(game, "__namecall", newcclosure(function(...)
    	local method = getnamecallmethod and getnamecallmethod() or ""
    	if select(1, ...) == LocalPlayer and method == "Kick" or method == "kick" then
        	return nil
    	end
    	return oldNamecall(...)
	end))
	hookfunction(LocalPlayer.Kick, newcclosure(function(self, _)
    	if self ~= lp then
        	error("Expected ':' not '.' calling member function Kick", 2)
    	end
    	return nil
	end))

	notify('Client Antikick','Client anti kick is now active (only effective on LocalScript kick)')
end)

allow_rj = true
addcmd('clientantiteleport',{'antiteleport'},function(args, speaker)
	if not hookmetamethod then 
		return notify('Incompatible Exploit','Your exploit does not support this command (missing hookmetamethod)')
	end

	local oldTp; oldTp = hookfunction(TeleportService.Teleport, newcclosure(function(self, placeId, player, _teleportData, customLoadingScreen)
		if checkcaller() or (allow_rj and placeId == game.PlaceId) then
			return oldTp(self, placeId, player, _teleportData, customLoadingScreen)
		end
		if self ~= TeleportService then
			error("Expected ':' not '.' calling member function Teleport", 2)
		end
		if placeId == nil then
			error("Argument 1 missing or nil", 2)
		end
		if typeof(placeId) ~= "number" and placeId ~= true then
			error(`Unable to cast {typeof(placeId)} to int64`, 2)
		elseif placeId == true then
			-- somehow raise raiseTeleportInitFailedEvent
			return
		end
		if typeof(customLoadingScreen) ~= "Instance" and customLoadingScreen ~= nil then
			error("Unable to cast value to Object", 2)
		end
		return nil
	end))
	hookfunction(TeleportService.TeleportAsync, newcclosure(function(self, placeId, players, teleportOptions)
		if self ~= TeleportService then
			error("Expected ':' not '.' calling member function TeleportAsync", 2)
		end
		if players == nil then
			error("Argument 2 missing or nil", 2)
		end
		if typeof(players) ~= "table" then
			error("Unable to cast value to Objects", 2)
		end
		error("TeleportUnknown must be called from a Server", 2)
	end))
	local oldNamecall; oldNamecall = hookmetamethod(game, "__namecall", newcclosure(function(...)
		local nmc = getnamecallmethod()
		if select(1, ...) == TeleportService and nmc == "teleport" or nmc == "Teleport" or nmc == "TeleportToPlaceInstance" or nmc == "TeleportAsync" then
			if checkcaller() or (allow_rj and select(2, ...) == game.PlaceId) then
				return oldNamecall(...)
			end
			return
		end
		return oldNamecall(...)
	end))

	notify('Client AntiTP','Client anti teleport is now active (only effective on LocalScript teleport)')
end)

addcmd('allowrejoin',{'allowrj'},function(args, speaker)
	allow_rj = not allow_rj
	notify("Client AntiTP", `Scripts now may{allow_rj and "" or " not"} make you rejoin the server`)
end)

addcmd("cancelteleport", {"canceltp"}, function(args, speaker)
	TeleportService:TeleportCancel()
end)

addcmd("volume",{ "vol"}, function(args, speaker)
	UserSettings():GetService("UserGameSettings").MasterVolume = args[1]/10
end)

addcmd("antilag", {"boostfps", "lowgraphics"}, function(args, speaker)
	execCmd("unantilag")

	local Terrain = workspace:FindFirstChildWhichIsA("Terrain")
	if Terrain then 
		Terrain.WaterWaveSize = 0
		Terrain.WaterWaveSpeed = 0
		Terrain.WaterReflectance = 0
		Terrain.WaterTransparency = 1
	end

	Lighting.GlobalShadows = false
	Lighting.FogEnd = 9e9
	Lighting.FogStart = 9e9

	settings().Rendering.QualityLevel = Enum.QualityLevel.Level01

	for _, v in pairs(workspace:GetDescendants()) do
		if v:IsA("BasePart") then
			v.CastShadow = false
			v.Material = Enum.Material.Plastic
			v.Reflectance = 0
		elseif v:IsA("Decal") or v:IsA("Texture") then
			v.Transparency = 1
		elseif v:IsA("ParticleEmitter") or v:IsA("Trail") then
			v.Enabled = false
		elseif v:IsA("Sparkles") or v:IsA("Smoke") or v:IsA("Fire") then
			v.Enabled = false
		end
	end

	for _, v in ipairs(Lighting:GetDescendants()) do
		if v:IsA("PostEffect") then
			v.Enabled = false
		end
	end

	antiLagConn = workspace.DescendantAdded:Connect(function(child)
		task.spawn(function()
			if child:IsA("ForceField") or child:IsA("Sparkles") or child:IsA("Smoke") or child:IsA("Fire") or child:IsA("Beam") then
				RunService.Heartbeat:Wait()
				child:Destroy()
			elseif child:IsA("BasePart") then
				child.CastShadow = false
				child.Material = Enum.Material.Plastic
			end
		end)
	end)
end)

addcmd("unantilag", {"unboostfps", "unlowgraphics", "highgraphics"}, function(args, speaker)
	if antiLagConn then
		antiLagConn:Disconnect()
		antiLagConn = nil
	end
end)

addcmd("setfpscap", {"fpscap", "maxfps"}, function(args, speaker)
	execCmd("removefpscap")

	if args[1] and args[1]:lower() == "none" then return end
	local fpsCap = tonumber(args[1]) or 100000
	if fpsCap <= 0 then
		return notify("Invalid argument", "FPS Cap must be greater than 0.")
	end

	if setfpscap and type(setfpscap) == "function" then
		setfpscap(fpsCap)
	else
		local targetFrameTime = 1 / fpsCap
		local lastFrame = os.clock()

		fpscaploop = RunService.RenderStepped:Connect(function()
			while os.clock() - lastFrame < targetFrameTime do end
			lastFrame = os.clock()
		end)
	end
end)

addcmd("removefpscap", {"unfpscap"}, function(args, speaker)
	if fpscaploop then fpscaploop:Disconnect() fpscaploop = nil end
	if setfpscap and type(setfpscap) == "function" then 
		setfpscap(1000) -- this command only exists because of fpscaploop
	end
end)

addcmd('notify',{},function(args, speaker)
	notify(getstring(1, args))
end)

addcmd('lastcommand',{'lastcmd'},function(args, speaker)
	if cmdHistory[1]:sub(1,11) ~= 'lastcommand' and cmdHistory[1]:sub(1,7) ~= 'lastcmd' then
		execCmd(cmdHistory[1])
	end
end)

addcmd('esp',{},function(args, speaker)
	if not CHMSenabled then
		ESPenabled = true
		for i,v in pairs(Players:GetPlayers()) do
			if v.Name ~= speaker.Name then
				ESP(v)
			end
		end
	else
		notify('ESP','Disable chams (nochams) before using esp')
	end
end)

addcmd('espteam',{},function(args, speaker)
	if not CHMSenabled then
		ESPenabled = true
		for i,v in pairs(Players:GetPlayers()) do
			if v.Name ~= speaker.Name then
				ESP(v, true)
			end
		end
	else
		notify('ESP','Disable chams (nochams) before using esp')
	end
end)

addcmd('noesp',{'unesp','unespteam'},function(args, speaker)
	ESPenabled = false
	for i,c in pairs(COREGUI:GetChildren()) do
		if string.sub(c.Name, -4) == '_ESP' then
			c:Destroy()
		end
	end
end)

addcmd("esptransparency", {}, function(args, speaker)
    espTransparency = tonumber(args[1]) or 0.3
    if ESPenabled then execCmd("esp") end
    if CHMSenabled then execCmd("chams") end
    updatesaves()
end)

local espParts = {}
local partEspTrigger = nil
function partAdded(part)
	if #espParts > 0 then
		if FindInTable(espParts,part.Name:lower()) then
			local a = Instance.new("BoxHandleAdornment")
			a.Name = part.Name:lower().."_PESP"
			a.Parent = part
			a.Adornee = part
			a.AlwaysOnTop = true
			a.ZIndex = 0
			a.Size = part.Size
			a.Transparency = espTransparency
			a.Color = BrickColor.new("Lime green")
		end
	else
		partEspTrigger:Disconnect()
		partEspTrigger = nil
	end
end

addcmd('partesp',{},function(args, speaker)
	local partEspName = getstring(1, args):lower()
	if not FindInTable(espParts,partEspName) then
		table.insert(espParts,partEspName)
		for i,v in pairs(workspace:GetDescendants()) do
			if v:IsA("BasePart") and v.Name:lower() == partEspName then
				local a = Instance.new("BoxHandleAdornment")
				a.Name = partEspName.."_PESP"
				a.Parent = v
				a.Adornee = v
				a.AlwaysOnTop = true
				a.ZIndex = 0
				a.Size = v.Size
				a.Transparency = espTransparency
				a.Color = BrickColor.new("Lime green")
			end
		end
	end
	if partEspTrigger == nil then
		partEspTrigger = workspace.DescendantAdded:Connect(partAdded)
	end
end)

addcmd('unpartesp',{'nopartesp'},function(args, speaker)
	if args[1] then
		local partEspName = getstring(1, args):lower()
		if FindInTable(espParts,partEspName) then
			table.remove(espParts, GetInTable(espParts, partEspName))
		end
		for i,v in pairs(workspace:GetDescendants()) do
			if v:IsA("BoxHandleAdornment") and v.Name == partEspName..'_PESP' then
				v:Destroy()
			end
		end
	else
		partEspTrigger:Disconnect()
		partEspTrigger = nil
		espParts = {}
		for i,v in pairs(workspace:GetDescendants()) do
			if v:IsA("BoxHandleAdornment") and v.Name:sub(-5) == '_PESP' then
				v:Destroy()
			end
		end
	end
end)

addcmd('chams',{},function(args, speaker)
	if not ESPenabled then
		CHMSenabled = true
		for i,v in pairs(Players:GetPlayers()) do
			if v.Name ~= speaker.Name then
				CHMS(v)
			end
		end
	else
		notify('Chams','Disable ESP (noesp) before using chams')
	end
end)

addcmd('nochams',{'unchams'},function(args, speaker)
	CHMSenabled = false
	for i,v in pairs(Players:GetPlayers()) do
		local chmsplr = v
		for i,c in pairs(COREGUI:GetChildren()) do
			if c.Name == chmsplr.Name..'_CHMS' then
				c:Destroy()
			end
		end
	end
end)

addcmd('locate',{},function(args, speaker)
	local players = getPlayer(args[1], speaker)
	for i,v in pairs(players) do
		Locate(Players[v])
	end
end)

addcmd('nolocate',{'unlocate'},function(args, speaker)
	local players = getPlayer(args[1], speaker)
	if args[1] then
		for i,v in pairs(players) do
			for i,c in pairs(COREGUI:GetChildren()) do
				if c.Name == Players[v].Name..'_LC' then
					c:Destroy()
				end
			end
		end
	else
		for i,c in pairs(COREGUI:GetChildren()) do
			if string.sub(c.Name, -3) == '_LC' then
				c:Destroy()
			end
		end
	end
end)

viewing = nil
addcmd('view',{'spectate'},function(args, speaker)
	StopFreecam()
	local players = getPlayer(args[1], speaker)
	for i,v in pairs(players) do
		if viewDied then
			viewDied:Disconnect()
			viewChanged:Disconnect()
		end
		viewing = Players[v]
		workspace.CurrentCamera.CameraSubject = viewing.Character
		notify('Spectate','Viewing ' .. Players[v].Name)
		local function viewDiedFunc()
			repeat wait() until Players[v].Character ~= nil and getRoot(Players[v].Character)
			workspace.CurrentCamera.CameraSubject = viewing.Character
		end
		viewDied = Players[v].CharacterAdded:Connect(viewDiedFunc)
		local function viewChangedFunc()
			workspace.CurrentCamera.CameraSubject = viewing.Character
		end
		viewChanged = workspace.CurrentCamera:GetPropertyChangedSignal("CameraSubject"):Connect(viewChangedFunc)
	end
end)

addcmd('viewpart',{'viewp'},function(args, speaker)
	StopFreecam()
	if args[1] then
		for i,v in pairs(workspace:GetDescendants()) do
			if v.Name:lower() == getstring(1, args):lower() and v:IsA("BasePart") then
				wait(0.1)
				workspace.CurrentCamera.CameraSubject = v
			end
		end
	end
end)

addcmd('unview',{'unspectate'},function(args, speaker)
	StopFreecam()
	if viewing ~= nil then
		viewing = nil
		notify('Spectate','View turned off')
	end
	if viewDied then
		viewDied:Disconnect()
		viewChanged:Disconnect()
	end
	workspace.CurrentCamera.CameraSubject = speaker.Character
end)


fcRunning = false
local Camera = workspace.CurrentCamera
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
	local newCamera = workspace.CurrentCamera
	if newCamera then
		Camera = newCamera
	end
end)

local INPUT_PRIORITY = Enum.ContextActionPriority.High.Value

Spring = {} do
	Spring.__index = Spring

	function Spring.new(freq, pos)
		local self = setmetatable({}, Spring)
		self.f = freq
		self.p = pos
		self.v = pos*0
		return self
	end

	function Spring:Update(dt, goal)
		local f = self.f*2*math.pi
		local p0 = self.p
		local v0 = self.v

		local offset = goal - p0
		local decay = math.exp(-f*dt)

		local p1 = goal + (v0*dt - offset*(f*dt + 1))*decay
		local v1 = (f*dt*(offset*f - v0) + v0)*decay

		self.p = p1
		self.v = v1

		return p1
	end

	function Spring:Reset(pos)
		self.p = pos
		self.v = pos*0
	end
end

local cameraPos = Vector3.new()
local cameraRot = Vector2.new()

local velSpring = Spring.new(5, Vector3.new())
local panSpring = Spring.new(5, Vector2.new())

Input = {} do

	keyboard = {
		W = 0,
		A = 0,
		S = 0,
		D = 0,
		E = 0,
		Q = 0,
		Up = 0,
		Down = 0,
		LeftShift = 0,
	}

	mouse = {
		Delta = Vector2.new(),
	}

	NAV_KEYBOARD_SPEED = Vector3.new(1, 1, 1)
	PAN_MOUSE_SPEED = Vector2.new(1, 1)*(math.pi/64)
	NAV_ADJ_SPEED = 0.75
	NAV_SHIFT_MUL = 0.25

	navSpeed = 1

	function Input.Vel(dt)
		navSpeed = math.clamp(navSpeed + dt*(keyboard.Up - keyboard.Down)*NAV_ADJ_SPEED, 0.01, 4)

		local kKeyboard = Vector3.new(
			keyboard.D - keyboard.A,
			keyboard.E - keyboard.Q,
			keyboard.S - keyboard.W
		)*NAV_KEYBOARD_SPEED

		local shift = UserInputService:IsKeyDown(Enum.KeyCode.LeftShift)

		return (kKeyboard)*(navSpeed*(shift and NAV_SHIFT_MUL or 1))
	end

	function Input.Pan(dt)
		local kMouse = mouse.Delta*PAN_MOUSE_SPEED
		mouse.Delta = Vector2.new()
		return kMouse
	end

	do
		function Keypress(action, state, input)
			keyboard[input.KeyCode.Name] = state == Enum.UserInputState.Begin and 1 or 0
			return Enum.ContextActionResult.Sink
		end

		function MousePan(action, state, input)
			local delta = input.Delta
			mouse.Delta = Vector2.new(-delta.y, -delta.x)
			return Enum.ContextActionResult.Sink
		end

		function Zero(t)
			for k, v in pairs(t) do
				t[k] = v*0
			end
		end

		function Input.StartCapture()
			ContextActionService:BindActionAtPriority("FreecamKeyboard",Keypress,false,INPUT_PRIORITY,
				Enum.KeyCode.W,
				Enum.KeyCode.A,
				Enum.KeyCode.S,
				Enum.KeyCode.D,
				Enum.KeyCode.E,
				Enum.KeyCode.Q,
				Enum.KeyCode.Up,
				Enum.KeyCode.Down
			)
			ContextActionService:BindActionAtPriority("FreecamMousePan",MousePan,false,INPUT_PRIORITY,Enum.UserInputType.MouseMovement)
		end

		function Input.StopCapture()
			navSpeed = 1
			Zero(keyboard)
			Zero(mouse)
			ContextActionService:UnbindAction("FreecamKeyboard")
			ContextActionService:UnbindAction("FreecamMousePan")
		end
	end
end

function GetFocusDistance(cameraFrame)
	local znear = 0.1
	local viewport = Camera.ViewportSize
	local projy = 2*math.tan(cameraFov/2)
	local projx = viewport.x/viewport.y*projy
	local fx = cameraFrame.RightVector
	local fy = cameraFrame.UpVector
	local fz = cameraFrame.LookVector

	local minVect = Vector3.new()
	local minDist = 512

	for x = 0, 1, 0.5 do
		for y = 0, 1, 0.5 do
			local cx = (x - 0.5)*projx
			local cy = (y - 0.5)*projy
			local offset = fx*cx - fy*cy + fz
			local origin = cameraFrame.p + offset*znear
			local _, hit = workspace:FindPartOnRay(Ray.new(origin, offset.unit*minDist))
			local dist = (hit - origin).magnitude
			if minDist > dist then
				minDist = dist
				minVect = offset.unit
			end
		end
	end

	return fz:Dot(minVect)*minDist
end

local function StepFreecam(dt)
	local vel = velSpring:Update(dt, Input.Vel(dt))
	local pan = panSpring:Update(dt, Input.Pan(dt))

	local zoomFactor = math.sqrt(math.tan(math.rad(70/2))/math.tan(math.rad(cameraFov/2)))

	cameraRot = cameraRot + pan*Vector2.new(0.75, 1)*8*(dt/zoomFactor)
	cameraRot = Vector2.new(math.clamp(cameraRot.x, -math.rad(90), math.rad(90)), cameraRot.y%(2*math.pi))

	local cameraCFrame = CFrame.new(cameraPos)*CFrame.fromOrientation(cameraRot.x, cameraRot.y, 0)*CFrame.new(vel*Vector3.new(1, 1, 1)*64*dt)
	cameraPos = cameraCFrame.p

	Camera.CFrame = cameraCFrame
	Camera.Focus = cameraCFrame*CFrame.new(0, 0, -GetFocusDistance(cameraCFrame))
	Camera.FieldOfView = cameraFov
end

local PlayerState = {} do
	mouseBehavior = ""
	mouseIconEnabled = ""
	cameraType = ""
	cameraFocus = ""
	cameraCFrame = ""
	cameraFieldOfView = ""

	function PlayerState.Push()
		cameraFieldOfView = Camera.FieldOfView
		Camera.FieldOfView = 70

		cameraType = Camera.CameraType
		Camera.CameraType = Enum.CameraType.Custom

		cameraCFrame = Camera.CFrame
		cameraFocus = Camera.Focus

		mouseIconEnabled = UserInputService.MouseIconEnabled
		UserInputService.MouseIconEnabled = true

		mouseBehavior = UserInputService.MouseBehavior
		UserInputService.MouseBehavior = Enum.MouseBehavior.Default
	end

	function PlayerState.Pop()
		Camera.FieldOfView = 70

		Camera.CameraType = cameraType
		cameraType = nil

		Camera.CFrame = cameraCFrame
		cameraCFrame = nil

		Camera.Focus = cameraFocus
		cameraFocus = nil

		UserInputService.MouseIconEnabled = mouseIconEnabled
		mouseIconEnabled = nil

		UserInputService.MouseBehavior = mouseBehavior
		mouseBehavior = nil
	end
end

function StartFreecam(pos)
	if fcRunning then
		StopFreecam()
	end
	local cameraCFrame = Camera.CFrame
	if pos then
		cameraCFrame = pos
	end
	cameraRot = Vector2.new()
	cameraPos = cameraCFrame.p
	cameraFov = Camera.FieldOfView

	velSpring:Reset(Vector3.new())
	panSpring:Reset(Vector2.new())

	PlayerState.Push()
	RunService:BindToRenderStep("Freecam", Enum.RenderPriority.Camera.Value, StepFreecam)
	Input.StartCapture()
	fcRunning = true
end

function StopFreecam()
    if not fcRunning then return end
    Input.StopCapture()
    RunService:UnbindFromRenderStep("Freecam")
    PlayerState.Pop()
    workspace.Camera.FieldOfView = 70
    fcRunning = false
end

addcmd("freecam", {"fcam", "fc"},function(args, speaker)
    StartFreecam()
end)

addcmd("freecampos", {"fcpos", "fcp", "freecamposition", "fcposition"},function(args, speaker)
    if not args[1] then return end
    local freecamPos = CFrame.new(args[1], args[2], args[3])
    StartFreecam(freecamPos)
end)

addcmd('freecamwaypoint',{'fcwp'},function(args, speaker)
	local WPName = tostring(getstring(1, args)):lower()
	if not speaker.Character then return end
	
	for i, _ in pairs(WayPoints) do
		local x = WayPoints[i].COORD[1]
		local y = WayPoints[i].COORD[2]
		local z = WayPoints[i].COORD[3]
		if tostring(WayPoints[i].NAME):lower() == WPName then
			StartFreecam(CFrame.new(x,y,z))
		end
	end
		
	for i, _ in pairs(pWayPoints) do
		if tostring(pWayPoints[i].NAME):lower() == WPName then
			local pwppos = pWayPoints[i].COORD[1]
			if not pwppos or not pwppos.Parent then continue end
			StartFreecam(CFrame.new(pwppos.Position))
		end
	end
end)

addcmd('freecamgoto',{'fcgoto','freecamtp','fctp'},function(args, speaker)
	local players = getPlayer(args[1], speaker)
	for i,v in pairs(players) do
		StartFreecam(getRoot(Players[v].Character).CFrame)
	end
end)

addcmd('unfreecam',{'nofreecam','unfc','nofc'},function(args, speaker)
	StopFreecam()
end)

addcmd('freecamspeed',{'fcspeed'},function(args, speaker)
	local FCspeed = args[1] or 1
	if isNumber(FCspeed) then
		NAV_KEYBOARD_SPEED = Vector3.new(FCspeed, FCspeed, FCspeed)
	end
end)

addcmd('notifyfreecamposition',{'notifyfcpos'},function(args, speaker)
	if fcRunning then
		local X,Y,Z = workspace.CurrentCamera.CFrame.Position.X,workspace.CurrentCamera.CFrame.Position.Y,workspace.CurrentCamera.CFrame.Position.Z
		local Format, Round = string.format, math.round
		notify("Current Position", Format("%s, %s, %s", Round(X), Round(Y), Round(Z)))
	end
end)

addcmd('copyfreecamposition',{'copyfcpos'},function(args, speaker)
	if fcRunning then
		local X,Y,Z = workspace.CurrentCamera.CFrame.Position.X,workspace.CurrentCamera.CFrame.Position.Y,workspace.CurrentCamera.CFrame.Position.Z
		local Format, Round = string.format, math.round
		toClipboard(Format("%s, %s, %s", Round(X), Round(Y), Round(Z)))
	end
end)

addcmd('gotocamera',{'gotocam','tocam'},function(args, speaker)
	getRoot(speaker.Character).CFrame = workspace.Camera.CFrame
end)

addcmd('tweengotocamera',{'tweengotocam','tgotocam','ttocam'},function(args, speaker)
	TweenService:Create(getRoot(speaker.Character), TweenInfo.new(tweenSpeed, Enum.EasingStyle.Linear), {CFrame = workspace.Camera.CFrame}):Play()
end)

addcmd('fov',{},function(args, speaker)
	local fov = args[1] or 70
	if isNumber(fov) then
		workspace.CurrentCamera.FieldOfView = fov
	end
end)

local preMaxZoom = Players.LocalPlayer.CameraMaxZoomDistance
local preMinZoom = Players.LocalPlayer.CameraMinZoomDistance
addcmd('lookat',{},function(args, speaker)
	if speaker.CameraMaxZoomDistance ~= 0.5 then
		preMaxZoom = speaker.CameraMaxZoomDistance
		preMinZoom = speaker.CameraMinZoomDistance
	end
	speaker.CameraMaxZoomDistance = 0.5
	speaker.CameraMinZoomDistance = 0.5
	task.wait()
	local players = getPlayer(args[1], speaker)
	for i,v in pairs(players) do
		local target = Players[v].Character
		if target and target:FindFirstChild('Head') then
			workspace.CurrentCamera.CFrame = CFrame.lookAt(workspace.CurrentCamera.CFrame.Position, target.Head.Position)
			task.wait(0.1)
		end
	end
	speaker.CameraMaxZoomDistance = preMaxZoom
	speaker.CameraMinZoomDistance = preMinZoom
end)

addcmd('fixcam',{'restorecam'},function(args, speaker)
	StopFreecam()
	execCmd('unview')
	workspace.CurrentCamera:remove()
	wait(.1)
	repeat wait() until speaker.Character ~= nil
	workspace.CurrentCamera.CameraSubject = speaker.Character:FindFirstChildWhichIsA('Humanoid')
	workspace.CurrentCamera.CameraType = "Custom"
	speaker.CameraMinZoomDistance = 0.5
	speaker.CameraMaxZoomDistance = 400
	speaker.CameraMode = "Classic"
	speaker.Character.Head.Anchored = false
end)

addcmd("enableshiftlock", {"enablesl", "shiftlock"}, function(args, speaker)
	local function enableShiftlock() 
		speaker.DevEnableMouseLock = true 
	end
	speaker:GetPropertyChangedSignal("DevEnableMouseLock"):Connect(enableShiftlock)
	enableShiftlock()
	notify("Shiftlock", "Shift lock should now be available")
end)

addcmd('firstp',{},function(args, speaker)
	speaker.CameraMode = "LockFirstPerson"
end)

addcmd('thirdp',{},function(args, speaker)
	speaker.CameraMode = "Classic"
end)

addcmd('noclipcam', {'nccam'}, function(args, speaker)
	local sc = (debug and debug.setconstant) or setconstant
	local gc = (debug and debug.getconstants) or getconstants
	if not sc or not getgc or not gc then
		return notify('Incompatible Exploit', 'Your exploit does not support this command (missing setconstant or getconstants or getgc)')
	end
	local pop = speaker.PlayerScripts.PlayerModule.CameraModule.ZoomController.Popper
	for _, v in pairs(getgc()) do
		if type(v) == 'function' and getfenv(v).script == pop then
			for i, v1 in pairs(gc(v)) do
				if tonumber(v1) == .25 then
					sc(v, i, 0)
				elseif tonumber(v1) == 0 then
					sc(v, i, .25)
				end
			end
		end
	end
end)

addcmd('maxzoom',{},function(args, speaker)
	speaker.CameraMaxZoomDistance = args[1]
end)

addcmd('minzoom',{},function(args, speaker)
	speaker.CameraMinZoomDistance = args[1]
end)

addcmd('camdistance',{},function(args, speaker)
	local camMax = speaker.CameraMaxZoomDistance
	local camMin = speaker.CameraMinZoomDistance
	if camMax < tonumber(args[1]) then
		camMax = args[1]
	end
	speaker.CameraMaxZoomDistance = args[1]
	speaker.CameraMinZoomDistance = args[1]
	wait()
	speaker.CameraMaxZoomDistance = camMax
	speaker.CameraMinZoomDistance = camMin
end)

addcmd('unlockws',{'unlockworkspace'},function(args, speaker)
	for i,v in pairs(workspace:GetDescendants()) do
		if v:IsA("BasePart") then
			v.Locked = false
		end
	end
end)

addcmd('lockws',{'lockworkspace'},function(args, speaker) 
	for i,v in pairs(workspace:GetDescendants()) do
		if v:IsA("BasePart") then
			v.Locked = true
		end
	end
end)

addcmd('delete',{'remove'},function(args, speaker)
	for i,v in pairs(workspace:GetDescendants()) do
		if v.Name:lower() == getstring(1, args):lower() then
			v:Destroy()
		end
	end
	notify('Item(s) Deleted','Deleted ' ..getstring(1, args))
end)

addcmd('deleteclass',{'removeclass','deleteclassname','removeclassname','dc'},function(args, speaker)
	for i,v in pairs(workspace:GetDescendants()) do
		if v.ClassName:lower() == getstring(1, args):lower() then
			v:Destroy()
		end
	end
	notify('Item(s) Deleted','Deleted items with ClassName ' ..getstring(1, args))
end)

addcmd('chardelete',{'charremove','cd'},function(args, speaker)
	for i,v in pairs(speaker.Character:GetDescendants()) do
		if v.Name:lower() == getstring(1, args):lower() then
			v:Destroy()
		end
	end
	notify('Item(s) Deleted','Deleted ' ..getstring(1, args))
end)

addcmd('chardeleteclass',{'charremoveclass','chardeleteclassname','charremoveclassname','cdc'},function(args, speaker)
	for i,v in pairs(speaker.Character:GetDescendants()) do
		if v.ClassName:lower() == getstring(1, args):lower() then
			v:Destroy()
		end
	end
	notify('Item(s) Deleted','Deleted items with ClassName ' ..getstring(1, args))
end)

addcmd('deletevelocity',{'dv','removevelocity','removeforces'},function(args, speaker)
	for i,v in pairs(speaker.Character:GetDescendants()) do
		if v:IsA("BodyVelocity") or v:IsA("BodyGyro") or v:IsA("RocketPropulsion") or v:IsA("BodyThrust") or v:IsA("BodyAngularVelocity") or v:IsA("AngularVelocity") or v:IsA("BodyForce") or v:IsA("VectorForce") or v:IsA("LineForce") then
			v:Destroy()
		end
	end
end)

addcmd('deleteinvisparts',{'deleteinvisibleparts','dip'},function(args, speaker)
	for i,v in pairs(workspace:GetDescendants()) do
		if v:IsA("BasePart") and v.Transparency == 1 and v.CanCollide then
			v:Destroy()
		end
	end
end)

local shownParts = {}
addcmd('invisibleparts',{'invisparts'},function(args, speaker)
	for i,v in pairs(workspace:GetDescendants()) do
		if v:IsA("BasePart") and v.Transparency == 1 then
			if not table.find(shownParts,v) then
				table.insert(shownParts,v)
			end
			v.Transparency = 0
		end
	end
end)

addcmd('uninvisibleparts',{'uninvisparts'},function(args, speaker)
	for i,v in pairs(shownParts) do
		v.Transparency = 1
	end
	shownParts = {}
end)

addcmd("btools", {}, function(args, speaker)
	for i = 1, 4 do
		local Tool = Instance.new("HopperBin")
		Tool.BinType = i
		Tool.Name = randomString()
		Tool.Parent = speaker:FindFirstChildWhichIsA("Backpack")
	end
end)

addcmd("f3x", {"fex"}, function(args, speaker)
	tryLoading("https://raw.githubusercontent.com/infyiff/backup/refs/heads/main/f3x.lua")
end)

addcmd("partpath", {"partname"}, function(args, speaker)
	selectPart()
end)

local antiAfkCon = nil
addcmd("antiafk", {"antiidle"}, function(args, speaker)
    if getconnections then
        for _, c in getconnections(speaker.Idled) do
            pcall(function() c:Disable() end) -- supposed to "pause" it
            pcall(function() c:Disconnect() end) -- supposed to disconnect it
        end
    end

    pcall(function() antiAfkCon:Disconnect() end)
    antiAfkCon = speaker.Idled:Connect(function()
        local VirtualInputManager = Instance.new("VirtualInputManager")
        VirtualInputManager:SendMouseButtonEvent(0, 0, 0, true, game, 0)
        VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, game, 0)
        VirtualInputManager:Destroy()
    end)

    if not (args[1] and tostring(args[1]) == "nonotify") then notify("Anti Idle", "Anti idle is enabled") end
end)

addcmd("datalimit", {}, function(args, speaker)
	local kbps = tonumber(args[1])
	if kbps then
		Services.NetworkClient:SetOutgoingKBPSLimit(kbps)
	end
end)

addcmd("replicationlag", {"backtrack"}, function(args, speaker)
	if tonumber(args[1]) then
		settings():GetService("NetworkSettings").IncomingReplicationLag = args[1]
	end
end)

addcmd("noprompts", {"nopurchaseprompts"}, function(args, speaker)
	COREGUI.PurchasePromptApp.Enabled = false
end)

addcmd("showprompts", {"showpurchaseprompts"}, function(args, speaker)
	COREGUI.PurchasePromptApp.Enabled = true
end)

promptNewRig = function(speaker, rig)
	local humanoid = speaker.Character:FindFirstChildWhichIsA("Humanoid")
	if humanoid then
		AvatarEditorService:PromptSaveAvatar(humanoid.HumanoidDescription, Enum.HumanoidRigType[rig])
		local result = AvatarEditorService.PromptSaveAvatarCompleted:Wait()
		if result == Enum.AvatarPromptResult.Success then
			execCmd("reset")
		end
	end
end

addcmd("promptr6", {}, function(args, speaker)
	promptNewRig(speaker, "R6")
end)

addcmd("promptr15", {}, function(args, speaker)
	promptNewRig(speaker, "R15")
end)

addcmd("wallwalk", {"walkonwalls"}, function(args, speaker)
	tryLoading("https://raw.githubusercontent.com/infyiff/backup/main/wallwalker.lua")
end)

addcmd('age',{},function(args, speaker)
	local players = getPlayer(args[1], speaker)
	local ages = {}
	for i,v in pairs(players) do
		local p = Players[v]
		table.insert(ages, p.Name.."'s age is: "..p.AccountAge)
	end
	notify('Account Age',table.concat(ages, ',\n'))
end)

addcmd('chatage',{},function(args, speaker)
	local players = getPlayer(args[1], speaker)
	local ages = {}
	for i,v in pairs(players) do
		local p = Players[v]
		table.insert(ages, p.Name.."'s age is: "..p.AccountAge)
	end
	local chatString = table.concat(ages, ', ')
	chatMessage(chatString)
end)

addcmd('joindate',{'jd'},function(args, speaker)
	local players = getPlayer(args[1], speaker)
	local dates = {}
	for i,v in pairs(players) do
		local p = Players[v]

		local secondsOld = p.AccountAge * 24 * 60 * 60
		local now = os.time()
		local dateJoined  = p.Name .. " joined: " .. os.date("%m/%d/%y", now - secondsOld)

		table.insert(dates, dateJoined)
	end
	notify('Join Date (Month/Day/Year)',table.concat(dates, ',\n'))
end)

addcmd('chatjoindate',{'cjd'},function(args, speaker)
	local players = getPlayer(args[1], speaker)
	local dates = {}
	for i,v in pairs(players) do
		local p = Players[v]

		local secondsOld = p.AccountAge * 24 * 60 * 60
		local now = os.time()
		local dateJoined  = p.Name .. " joined: " .. os.date("%m/%d/%y", now - secondsOld)

		table.insert(dates, dateJoined)
	end
	local chatString = table.concat(dates, ', ')
	chatMessage(chatString)
end)

addcmd('copyname',{'copyuser'},function(args, speaker)
	local players = getPlayer(args[1], speaker)
	for i,v in pairs(players) do
		local name = tostring(Players[v].Name)
		toClipboard(name)
	end
end)

addcmd('userid',{'id'},function(args, speaker)
	local players = getPlayer(args[1], speaker)
	for i,v in pairs(players) do
		local id = tostring(Players[v].UserId)
		notify('User ID',id)
	end
end)

addcmd("copyplaceid", {"placeid"}, function(args, speaker)
	toClipboard(PlaceId)
end)

addcmd("copygameid", {"gameid"}, function(args, speaker)
	toClipboard(game.GameId)
end)

addcmd('copyid',{'copyuserid'},function(args, speaker)
	local players = getPlayer(args[1], speaker)
	for i,v in pairs(players) do
		local id = tostring(Players[v].UserId)
		toClipboard(id)
	end
end)

addcmd('creatorid',{'creator'},function(args, speaker)
	if game.CreatorType == Enum.CreatorType.User then
		notify('Creator ID',game.CreatorId)
	elseif game.CreatorType == Enum.CreatorType.Group then
		local OwnerID = GroupService:GetGroupInfoAsync(game.CreatorId).Owner.Id
		speaker.UserId = OwnerID
		notify('Creator ID',OwnerID)
	end
end)

addcmd('copycreatorid',{'copycreator'},function(args, speaker)
	if game.CreatorType == Enum.CreatorType.User then
		toClipboard(game.CreatorId)
		notify('Copied ID','Copied creator ID to clipboard')
	elseif game.CreatorType == Enum.CreatorType.Group then
		local OwnerID = GroupService:GetGroupInfoAsync(game.CreatorId).Owner.Id
		toClipboard(OwnerID)
		notify('Copied ID','Copied creator ID to clipboard')
	end
end)

addcmd('setcreatorid',{'setcreator'},function(args, speaker)
	if game.CreatorType == Enum.CreatorType.User then
		speaker.UserId = game.CreatorId
		notify('Set ID','Set UserId to '..game.CreatorId)
	elseif game.CreatorType == Enum.CreatorType.Group then
		local OwnerID = GroupService:GetGroupInfoAsync(game.CreatorId).Owner.Id
		speaker.UserId = OwnerID
		notify('Set ID','Set UserId to '..OwnerID)
	end
end)

addcmd('appearanceid',{'aid'},function(args, speaker)
	local players = getPlayer(args[1], speaker)
	for i,v in pairs(players) do
		local aid = tostring(Players[v].CharacterAppearanceId)
		notify('Appearance ID',aid)
	end
end)

addcmd('copyappearanceid',{'caid'},function(args, speaker)
	local players = getPlayer(args[1], speaker)
	for i,v in pairs(players) do
		local aid = tostring(Players[v].CharacterAppearanceId)
		toClipboard(aid)
	end
end)

addcmd('agecheck',{},function(args, speaker)
	local plr = getPlayer(args[1], speaker)[1]
	local target = plr and Players:FindFirstChild(plr)	
	if target then
		local z = (target.AgeChecked == Enum.AgeCheckStatus.Checked)
		if z then
			notify("Age Check", plr .. " did age verification.")
		else
			notify("Age Check", plr .. " did not do age verification.")
		end
	end
end)

addcmd('norender',{},function(args, speaker)
	RunService:Set3dRenderingEnabled(false)
end)

addcmd('render',{},function(args, speaker)
	RunService:Set3dRenderingEnabled(true)
end)

addcmd('2022materials',{'use2022materials'},function(args, speaker)
	if sethidden then
		sethidden(MaterialService, "Use2022Materials", true)
	else
		notify('Incompatible Exploit','Your exploit does not support this command (missing sethiddenproperty)')
	end
end)

addcmd('un2022materials',{'unuse2022materials'},function(args, speaker)
	if sethidden then
		sethidden(MaterialService, "Use2022Materials", false)
	else
		notify('Incompatible Exploit','Your exploit does not support this command (missing sethiddenproperty)')
	end
end)

addcmd("goto", {"to"}, function(args, speaker)
	local character = speaker and speaker.Character
	local humanoid = character and character:FindFirstChildWhichIsA("Humanoid")
	if humanoid == nil then return end

	if humanoid and humanoid.SeatPart then
		humanoid.Sit = false
		task.wait(0.1)
	end

	local waitForStream = parseBoolean(args[2], false)
	for _, name in getPlayer(args[1], speaker) do
		local targetCharacter = Players[name].Character
		if targetCharacter ~= nil then
			local targetPivot = targetCharacter:GetPivot()
			local targetPosition = targetPivot.Position

			if waitForStream and workspace.StreamingEnabled then
				task.spawn(speaker.RequestStreamAroundAsync, speaker, targetPosition, 5)
				targetCharacter:WaitForChild("HumanoidRootPart", 5)
			end

			speaker.Character:PivotTo(CFrame.new(targetPosition + (targetPivot.LookVector * 3), targetPosition))
			breakVelocity()
			break
		end
	end
end)

plrtweening = nil
addcmd("tweengoto", {"tgoto", "tto", "tweento"}, function(args, speaker)
	if not getRoot(speaker.Character) then return end
    local character = speaker.Character
    local humanoid = character:FindFirstChildWhichIsA("Humanoid")
	if not humanoid then return end

    local plr = Players:FindFirstChild(getPlayer(args[1], speaker)[1])
	if not plr then return end
    if not getRoot(plr.Character) then return end

    local oldState = humanoid:GetStateEnabled(Enum.HumanoidStateType.Seated)
    if oldState then humanoid:SetStateEnabled(Enum.HumanoidStateType.Seated, false) end

 	if plrtweening then plrtweening:Cancel() end

    if humanoid and humanoid.SeatPart then
            humanoid.Sit = false
            task.wait(0.1)
    end

	plrtweening = TweenService:Create(getRoot(speaker.Character), TweenInfo.new(tweenSpeed or 1, Enum.EasingStyle.Linear), {
            CFrame = getRoot(plr.Character):GetPivot() + Vector3.new(3, 1, 0)
        })
    plrtweening:Play()

	plrtweening.Completed:Once(function()
    	breakVelocity()
    	if humanoid and type(oldState) == "boolean" then
        	humanoid:SetStateEnabled(Enum.HumanoidStateType.Seated, oldState)
    	end
	end)

end)

addcmd("vehiclegoto", {"vgoto", "vtp", "vehicletp"}, function(args, speaker)
    local character = speaker.Character
    local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
    if not humanoid then return end

    local seat = humanoid.SeatPart
    local vehicleModel = if seat then seat:FindFirstAncestorWhichIsA("Model") else nil
    if vehicleModel == nil then
        notify("Vehicle Goto", "Make sure you're sitting in a vehicle.")
        return
    end

    for _, v in getPlayer(args[1], speaker) do
        if Players[v].Character == nil then continue end

        local root = getRoot(Players[v].Character)
        if root == nil then continue end

        vehicleModel:PivotTo(root:GetPivot())
        break
    end
end)

addcmd('pulsetp',{'ptp'},function(args, speaker)
	local players = getPlayer(args[1], speaker)
	for i,v in pairs(players)do
		if Players[v].Character ~= nil then
			local startPos = getRoot(speaker.Character).CFrame
			local seconds = args[2] or 1
			if speaker.Character:FindFirstChildOfClass('Humanoid') and speaker.Character:FindFirstChildOfClass('Humanoid').SeatPart then
				speaker.Character:FindFirstChildOfClass('Humanoid').Sit = false
				wait(.1)
			end
			getRoot(speaker.Character).CFrame = getRoot(Players[v].Character).CFrame + Vector3.new(3,1,0)
			wait(seconds)
			getRoot(speaker.Character).CFrame = startPos
		end
	end
	execCmd('breakvelocity')
end)

vnoclipParts = {}
addcmd('vehiclenoclip',{'vnoclip'},function(args, speaker)
	local character = speaker.Character
	local humanoid = character and character:FindFirstChildOfClass('Humanoid')
	if not humanoid then return end

	local seat = humanoid.SeatPart
	if not seat then return end

	local vehicleModel = seat:FindFirstAncestorOfClass("Model")
	if not vehicleModel then return end

	vnoclipParts = {}
	task.wait(0.1)
	execCmd('noclip')

	for i,v in pairs(vehicleModel:GetDescendants()) do
		if v:IsA("BasePart") and v.CanCollide then
			table.insert(vnoclipParts,v)
			v.CanCollide = false
		end
	end
end)

addcmd("vehicleclip", {"vclip", "unvnoclip", "unvehiclenoclip"}, function(args, speaker)
	execCmd("clip")
	for i, v in pairs(vnoclipParts) do
		if v and v.Parent then
			v.CanCollide = true
		end
	end
	vnoclipParts = {}
end)

addcmd("togglevnoclip", {}, function(args, speaker)
	execCmd(isClipped and "vnoclip" or "vclip")
end)

addcmd('clientbring',{'cbring'},function(args, speaker)
	local players = getPlayer(args[1], speaker)
	for i,v in pairs(players) do
		if Players[v].Character ~= nil then
			if Players[v].Character:FindFirstChildOfClass('Humanoid') then
				Players[v].Character:FindFirstChildOfClass('Humanoid').Sit = false
			end
			wait()
			getRoot(Players[v].Character).CFrame = getRoot(speaker.Character).CFrame + Vector3.new(3,1,0)
		end
	end
end)

local bringT = {}
addcmd('loopbring',{},function(args, speaker)
	local players = getPlayer(args[1], speaker)
	for i,v in pairs(players) do
		task.spawn(function()
			if Players[v].Name ~= speaker.Name and not FindInTable(bringT, Players[v].Name) then
				table.insert(bringT, Players[v].Name)
				local plrName = Players[v].Name
				local pchar=Players[v].Character
				local distance = 3
				if args[2] and isNumber(args[2]) then
					distance = args[2]
				end
				local lDelay = 0
				if args[3] and isNumber(args[3]) then
					lDelay = args[3]
				end
				repeat
					for i,c in pairs(players) do
						if Players:FindFirstChild(v) then
							pchar = Players[v].Character
							if pchar~= nil and Players[v].Character ~= nil and getRoot(pchar) and speaker.Character ~= nil and getRoot(speaker.Character) then
								getRoot(pchar).CFrame = getRoot(speaker.Character).CFrame + Vector3.new(distance,1,0)
							end
							wait(lDelay)
						else 
							for a,b in pairs(bringT) do if b == plrName then table.remove(bringT, a) end end
						end
					end
				until not FindInTable(bringT, plrName)
			end
		end)
	end
end)

addcmd('unloopbring',{'noloopbring'},function(args, speaker)
	local players = getPlayer(args[1], speaker)
	for i,v in pairs(players)do
		task.spawn(function()
			for a,b in pairs(bringT) do if b == Players[v].Name then table.remove(bringT, a) end end
		end)
	end
end)

addcmd('walkto', {'follow'}, function(args, speaker)
	local wpchr = speaker.Character
	if not wpchr then return end
	local wproot = getRoot(wpchr)
	local wphuman = wpchr:FindFirstChildOfClass('Humanoid')
	if not wproot or not wphuman then return end

	walkto = false
	stopwpping(wphuman, wproot)
	task.wait()

	local fwtname = getPlayer(args[1], speaker)[1]
	local wt_target = fwtname and Players:FindFirstChild(fwtname)
	if not wt_target or not wt_target.Character then return end

	if wphuman.SeatPart then
		wphuman.Sit = false
		task.wait(0.1)
	end

	walkto = true

	task.spawn(function()
		while walkto and speaker.Character and wphuman.Parent and wproot.Parent do
			local wtchr = wt_target.Character
			local wtroot = wtchr and getRoot(wtchr)
			if not wtroot then break end

			wphuman:MoveTo(wtroot.Position)
			task.wait()
		end
		walkto = false
	end)
end)

addcmd('pathfindwalkto', {'pathfindfollow'}, function(args, speaker)
	local wpchr = speaker.Character
	if not wpchr then return end
	local wproot = getRoot(wpchr)
	local wphuman = wpchr:FindFirstChildOfClass('Humanoid')
	if not wproot or not wphuman then return end

	walkto = false
	stopwpping(wphuman, wproot)
	task.wait()

	local fpfwtarget = getPlayer(args[1], speaker)[1]
	local pfwtarget = fpfwtarget and Players:FindFirstChild(fpfwtarget)
	if not pfwtarget or not pfwtarget.Character then return end

	if wphuman.SeatPart then
		wphuman.Sit = false
		task.wait(0.1)
	end

	local path = PathService:CreatePath()
	walkto = true

	task.spawn(function()
		while walkto and speaker.Character and wphuman.Parent and wproot.Parent do
			local pfwchr = pfwtarget.Character
			local pfwroot = pfwchr and getRoot(pfwchr)
			if not pfwroot then break end

			local pfwpos = pfwroot.Position

			if (pfwpos - wproot.Position).Magnitude <= 5 then
				task.wait(0.1)
				continue
			end

			local success = pcall(function()
				path:ComputeAsync(wproot.Position, pfwpos)
			end)

			if success and path.Status == Enum.PathStatus.Success then
				local waypoints = path:GetWaypoints()
				for waypointIndex = 2, #waypoints do
					if not walkto or not wphuman.Parent or not wproot.Parent then break end
					
					if not pfwroot.Parent or (pfwroot.Position - pfwpos).Magnitude > 15 then
						break
					end

					local waypoint = waypoints[waypointIndex]
					if waypoint.Action == Enum.PathWaypointAction.Jump then
						wphuman.Jump = true
					end
					wphuman:MoveTo(waypoint.Position)

					local timeout = os.clock() + 3
					while walkto and wphuman.Parent and wproot.Parent and (waypoint.Position - wproot.Position).Magnitude > 5 and os.clock() < timeout do
						task.wait()
					end
				end
			else
				wphuman:MoveTo(pfwpos)
				task.wait(0.25)
			end
			task.wait()
		end
		walkto = false
	end)
end)

addcmd('unwalkto',{'nowalkto','unfollow','nofollow'},function(args, speaker)
	walkto = false
	waypointwalkto = false
end)

addcmd("orbit", {}, function(args, speaker)
	execCmd("unorbit nonotify")

	local target = Players:FindFirstChild(getPlayer(args[1], speaker)[1])
	local root = getRoot(speaker.Character)
	local humanoid = speaker.Character:FindFirstChildWhichIsA("Humanoid")

	if target and target.Character and getRoot(target.Character) and root and humanoid then
		local rotation = 0
		local speed = tonumber(args[2]) or 0.2
		local distance = tonumber(args[3]) or 6

		orbit1 = RunService.Stepped:Connect(function()
			breakVelocity()
			rotation = rotation + speed

			local targetRoot = getRoot(target.Character).Position
			local orbitPosition = (CFrame.new(targetRoot) * CFrame.Angles(0, math.rad(rotation), 0) * CFrame.new(distance, 0, 0)).Position
			root.CFrame = CFrame.lookAt(orbitPosition, Vector3.new(targetRoot.X, orbitPosition.Y, targetRoot.Z))
		end)

		orbit2 = humanoid.Died:Connect(function() execCmd("unorbit") end)

		orbit3 = humanoid.Seated:Connect(function(value)
			if value then execCmd("unorbit") end
		end)

		notify("Orbit", "Started orbiting " .. formatUsername(target))
	end
end)

addcmd("unorbit", {}, function(args, speaker)
	if orbit1 then orbit1:Disconnect() end
	if orbit2 then orbit2:Disconnect() end
	if orbit3 then orbit3:Disconnect() end
	if args[1] ~= "nonotify" then notify("Orbit", "Stopped orbiting player") end
end)


addcmd('freeze',{'fr'},function(args, speaker)
	local players = getPlayer(args[1], speaker)
	if players ~= nil then
		for i,v in pairs(players) do
			task.spawn(function()
				for i, x in next, Players[v].Character:GetDescendants() do
					if x:IsA("BasePart") and not x.Anchored then
						x.Anchored = true
					end
				end
			end)
		end
	end
end)


addcmd('thaw',{'unfreeze','unfr'},function(args, speaker)
	local players = getPlayer(args[1], speaker)
	if players ~= nil then
		for i,v in pairs(players) do
			task.spawn(function()
				for i, x in next, Players[v].Character:GetDescendants() do
					if x.Name ~= floatName and x:IsA("BasePart") and x.Anchored then
						x.Anchored = false
					end
				end
			end)
		end
	end
end)

addcmd("anchor", {}, function(args, speaker)
    getRoot(speaker.Character).Anchored = true
end)

addcmd("unanchor", {}, function(args, speaker)
    getRoot(speaker.Character).Anchored = false
end)

oofing = false
addcmd('loopoof',{},function(args, speaker)
	oofing = true
	repeat wait(0.1)
		for i,v in pairs(Players:GetPlayers()) do
			if v.Character ~= nil and v.Character:FindFirstChild'Head' then
				for _,x in pairs(v.Character.Head:GetChildren()) do
					if x:IsA'Sound' then x.Playing = true end
				end
			end
		end
	until oofing == false
end)

addcmd('unloopoof',{},function(args, speaker)
	oofing = false
end)

local notifiedRespectFiltering = false
function check_nrf()
	if not notifiedRespectFiltering and SoundService.RespectFilteringEnabled then 
		notifiedRespectFiltering = true 
		notify('RespectFilteringEnabled','RespectFilteringEnabled is set to true (the command will still work but may only be clientsided)') 
	end
end

addcmd('muteboombox',{'mutebb'},function(args, speaker)
	check_nrf()
	local players = getPlayer(args[1], speaker)
	if players ~= nil then
		for i,v in pairs(players) do
			task.spawn(function()
				for i, x in next, Players[v].Character:GetDescendants() do
					if x:IsA("Sound") and x.Playing == true then
						x.Playing = false
					end
				end
				for i, x in next, Players[v]:FindFirstChildOfClass("Backpack"):GetDescendants() do
					if x:IsA("Sound") and x.Playing == true then
						x.Playing = false
					end
				end
			end)
		end
	end
end)

addcmd('unmuteboombox',{'unmutebb'},function(args, speaker)
	check_nrf()
	local players = getPlayer(args[1], speaker)
	if players ~= nil then
		for i,v in pairs(players) do
			task.spawn(function()
				for i, x in next, Players[v].Character:GetDescendants() do
					if x:IsA("Sound") and x.Playing == false then
						x.Playing = true
					end
				end
			end)
		end
	end
end)

addcmd('killsounds',{'destroysounds', 'nosounds'},function(args, speaker)
	check_nrf()
	for _, sound in next, game:GetDescendants() do
		if sound:IsA("Sound") then
			sound:Destroy()
		end
	end
end)

addcmd('loopkillsounds',{'lksounds'},function(args, speaker)
	check_nrf()
	execCmd("unloopkillsounds nonotify\\killsounds")
	local function kso(sound)
		if sound:IsA("Sound") then sound:Destroy() end
	end
	foreverkillsounds = game.DescendantAdded:Connect(kso)
	return "Now destroying all sounds."
end)

addcmd('unloopkillsounds',{'unlksounds'},function(args, speaker)
	if foreverkillsounds then
		foreverkillsounds:Disconnect()
		foreverkillsounds = nil
		return "No longer destroying all sounds."
	end
end)

addcmd('stopsounds',{},function(args, speaker)
	check_nrf()
	for _, sound in next, game:GetDescendants() do
		if sound:IsA("Sound") then
			sound:Stop()
		end
	end
end)

addcmd('pausesounds',{},function(args, speaker)
	check_nrf()
	for _, sound in next, game:GetDescendants() do
		if sound:IsA("Sound") then
			sound:Pause()
		end
	end
end)

addcmd('playsounds',{},function(args, speaker)
	check_nrf()
	for _, sound in next, game:GetDescendants() do
		if sound:IsA("Sound") then
			sound:Play()
		end
	end
end)

addcmd("reset", {}, function(args, speaker)
	local humanoid = speaker.Character and speaker.Character:FindFirstChildWhichIsA("Humanoid")
	if humanoid then
		humanoid:ChangeState(Enum.HumanoidStateType.Dead)
	else
		speaker.Character:BreakJoints()
	end
end)

addcmd('freezeanims',{},function(args, speaker)
	local Humanoid = speaker.Character:FindFirstChildOfClass("Humanoid") or speaker.Character:FindFirstChildOfClass("AnimationController")
	local ActiveTracks = Humanoid:GetPlayingAnimationTracks()
	for _, v in pairs(ActiveTracks) do
		v:AdjustSpeed(0)
	end
end)

addcmd('unfreezeanims',{},function(args, speaker)
	local Humanoid = speaker.Character:FindFirstChildOfClass("Humanoid") or speaker.Character:FindFirstChildOfClass("AnimationController")
	local ActiveTracks = Humanoid:GetPlayingAnimationTracks()
	for _, v in pairs(ActiveTracks) do
		v:AdjustSpeed(1)
	end
end)

addcmd("respawn", {}, function(args, speaker)
	respawn(speaker)
end)

addcmd("refresh", {"re"}, function(args, speaker)
	refresh(speaker)
end)

addcmd("god", {}, function(args, speaker)
	local Cam = workspace.CurrentCamera
	local Char, Pos = speaker.Character, Cam.CFrame
	local Human = Char and Char:FindFirstChildWhichIsA("Humanoid")
	local nHuman = Human:Clone()
	nHuman.Parent = char
	speaker.Character = nil
	nHuman:SetStateEnabled(15, false)
	nHuman:SetStateEnabled(1, false)
	nHuman:SetStateEnabled(0, false)
	nHuman.BreakJointsOnDeath = true
	Human:Destroy()
	speaker.Character = char
	Cam.CameraSubject = nHuman
	Cam.CFrame = task.wait() and pos
	nHuman.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	local Script = Char:FindFirstChild("Animate")
	if Script then
		Script.Disabled = true
		task.wait()
		Script.Disabled = false
	end
	nHuman.Health = nHuman.MaxHealth
end)

invisRunning = false
addcmd('invisible',{'invis'},function(args, speaker)
	if invisRunning then return end
	invisRunning = true
	-- Full credit to AmokahFox @V3rmillion
	local Player = speaker
	repeat wait(.1) until Player.Character
	local Character = Player.Character
	Character.Archivable = true
	local IsInvis = false
	local IsRunning = true
	local InvisibleCharacter = Character:Clone()
	InvisibleCharacter.Parent = Lighting
	local Void = workspace.FallenPartsDestroyHeight
	InvisibleCharacter.Name = ""
	local CF

	local invisFix = RunService.Stepped:Connect(function()
		pcall(function()
			local IsInteger
			if tostring(Void):find'-' then
				IsInteger = true
			else
				IsInteger = false
			end
			local Pos = Player.Character.Humanoid.RootPart.Position
			local Pos_String = tostring(Pos)
			local Pos_Seperate = Pos_String:split(', ')
			local X = tonumber(Pos_Seperate[1])
			local Y = tonumber(Pos_Seperate[2])
			local Z = tonumber(Pos_Seperate[3])
			if IsInteger == true then
				if Y <= Void then
					Respawn()
				end
			elseif IsInteger == false then
				if Y >= Void then
					Respawn()
				end
			end
		end)
	end)

	for i,v in pairs(InvisibleCharacter:GetDescendants())do
		if v:IsA("BasePart") then
			if v.Name == "HumanoidRootPart" then
				v.Transparency = 1
			else
				v.Transparency = .5
			end
		end
	end

	function Respawn()
		IsRunning = false
		if IsInvis == true then
			pcall(function()
				Player.Character = Character
				wait()
				Character.Parent = workspace
				Character:FindFirstChildWhichIsA'Humanoid':Destroy()
				IsInvis = false
				InvisibleCharacter.Parent = nil
				invisRunning = false
			end)
		elseif IsInvis == false then
			pcall(function()
				Player.Character = Character
				wait()
				Character.Parent = workspace
				Character:FindFirstChildWhichIsA'Humanoid':Destroy()
				TurnVisible()
			end)
		end
	end

	local invisDied
	invisDied = InvisibleCharacter:FindFirstChildOfClass'Humanoid'.Died:Connect(function()
		Respawn()
		invisDied:Disconnect()
	end)

	if IsInvis == true then return end
	IsInvis = true
	CF = workspace.CurrentCamera.CFrame
	local CF_1 = Player.Character.Humanoid.RootPart.CFrame
	Character:MoveTo(Vector3.new(0,math.pi*1000000,0))
	workspace.CurrentCamera.CameraType = Enum.CameraType.Scriptable
	wait(.2)
	workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
	InvisibleCharacter = InvisibleCharacter
	Character.Parent = Lighting
	InvisibleCharacter.Parent = workspace
	InvisibleCharacter.Humanoid.RootPart.CFrame = CF_1
	Player.Character = InvisibleCharacter
	execCmd('fixcam')
	Player.Character.Animate.Disabled = true
	Player.Character.Animate.Disabled = false

	function TurnVisible()
		if IsInvis == false then return end
		invisFix:Disconnect()
		invisDied:Disconnect()
		CF = workspace.CurrentCamera.CFrame
		Character = Character
		local CF_1 = Player.Character.Humanoid.RootPart.CFrame
		Character.Humanoid.RootPart.CFrame = CF_1
		InvisibleCharacter:Destroy()
		Player.Character = Character
		Character.Parent = workspace
		IsInvis = false
		Player.Character.Animate.Disabled = true
		Player.Character.Animate.Disabled = false
		invisDied = Character:FindFirstChildOfClass'Humanoid'.Died:Connect(function()
			Respawn()
			invisDied:Disconnect()
		end)
		invisRunning = false
	end
	notify('Invisible','You now appear invisible to other players')
end)

addcmd("visible", {"vis","uninvisible"}, function(args, speaker)
	TurnVisible()
end)

addcmd("toggleinvis", {}, function(args, speaker)
	execCmd(invisRunning and "visible" or "invisible")
end)

addcmd('toolinvisible',{'toolinvis','tinvis'},function(args, speaker)
	local Char  = Players.LocalPlayer.Character
	local touched = false
	local tpdback = false
	local box = Instance.new('Part')
	box.Anchored = true
	box.CanCollide = true
	box.Size = Vector3.new(10,1,10)
	box.Position = Vector3.new(0,10000,0)
	box.Parent = workspace
	local boxTouched = box.Touched:connect(function(part)
		if (part.Parent.Name == Players.LocalPlayer.Name) then
			if touched == false then
				touched = true
				local function apply()
					local no = Char.Humanoid.RootPart:Clone()
					task.wait(.25)
					Char.Humanoid.RootPart:Destroy()
					no.Parent = Char
					Char:MoveTo(loc)
					touched = false
				end
				if Char then
					apply()
				end
			end
		end
	end)
	repeat wait() until Char
	local cleanUp
	cleanUp = Players.LocalPlayer.CharacterAdded:connect(function(char)
		boxTouched:Disconnect()
		box:Destroy()
		cleanUp:Disconnect()
	end)
	loc = Char.Humanoid.RootPart.Position
	Char:MoveTo(box.Position + Vector3.new(0,.5,0))
end)

addcmd("strengthen", {}, function(args, speaker)
	for _, child in pairs(speaker.Character:GetDescendants()) do
		if child.ClassName == "Part" then
			if args[1] then
				child.CustomPhysicalProperties = PhysicalProperties.new(args[1], 0.3, 0.5)
			else
				child.CustomPhysicalProperties = PhysicalProperties.new(100, 0.3, 0.5)
			end
		end
	end
end)

addcmd("weaken", {}, function(args, speaker)
	for _, child in pairs(speaker.Character:GetDescendants()) do
		if child.ClassName == "Part" then
			if args[1] then
				child.CustomPhysicalProperties = PhysicalProperties.new(-args[1], 0.3, 0.5)
			else
				child.CustomPhysicalProperties = PhysicalProperties.new(0, 0.3, 0.5)
			end
		end
	end
end)

addcmd("unweaken", {"unstrengthen"}, function(args, speaker)
	for _, child in pairs(speaker.Character:GetDescendants()) do
		if child.ClassName == "Part" then
			child.CustomPhysicalProperties = PhysicalProperties.new(0.7, 0.3, 0.5)
		end
	end
end)

addcmd("breakvelocity", {}, function(args, speaker)
	local BeenASecond, V3 = false, Vector3.new(0, 0, 0)
	delay(1, function()
		BeenASecond = true
	end)
	while not BeenASecond do
		for _, v in ipairs(speaker.Character:GetDescendants()) do
			if v:IsA("BasePart") then
				v.Velocity, v.RotVelocity = V3, V3
			end
		end
		wait()
	end
end)

addcmd('jpower',{'jumppower','jp'},function(args, speaker)
	local jpower = args[1] or 50
	if isNumber(jpower) then
		if speaker.Character:FindFirstChildOfClass('Humanoid').UseJumpPower then
			speaker.Character:FindFirstChildOfClass('Humanoid').JumpPower = jpower
		else
			speaker.Character:FindFirstChildOfClass('Humanoid').JumpHeight  = jpower
		end
	end
end)

addcmd("maxslopeangle", {"msa"}, function(args, speaker)
	local sangle = args[1] or 89
	if isNumber(sangle) then
		speaker.Character:FindFirstChildWhichIsA("Humanoid").MaxSlopeAngle = sangle
	end
end)

addcmd("gravity", {"grav"}, function(args, speaker)
	local grav = args[1] or oldgrav
	if isNumber(grav) then
		workspace.Gravity = grav
	end
end)

addcmd("hipheight", {"hheight"}, function(args, speaker)
	local hipHeight = args[1] or (r15(speaker) and 2.1 or 0)
	if isNumber(hipHeight) then
		speaker.Character:FindFirstChildWhichIsA("Humanoid").HipHeight = hipHeight
	end
end)

addcmd("dance", {}, function(args, speaker)
	pcall(execCmd, "undance")
	local dances = {"27789359", "30196114", "248263260", "45834924", "33796059", "28488254", "52155728"}
	if r15(speaker) then
		dances = {"3333432454", "4555808220", "4049037604", "4555782893", "10214311282", "10714010337", "10713981723", "10714372526", "10714076981", "10714392151", "11444443576"}
	end
	local animation = Instance.new("Animation")
	animation.AnimationId = "rbxassetid://" .. dances[math.random(1, #dances)]
	danceTrack = speaker.Character:FindFirstChildWhichIsA("Humanoid"):LoadAnimation(animation)
	danceTrack.Looped = true
	danceTrack:Play()
end)

addcmd("undance", {"nodance"}, function(args, speaker)
	danceTrack:Stop()
	danceTrack:Destroy()
end)

addcmd("defemote", {}, function(args, speaker)
	if args[1] then
		if speaker.Character then
			speaker.Character.Animate.PlayEmote:Invoke(getstring(1, args))
		end
	end
end)

addcmd('nolimbs',{'rlimbs'},function(args, speaker)
	if r15(speaker) then
		for i,v in pairs(speaker.Character:GetChildren()) do
			if v:IsA("BasePart") and
				v.Name == "RightUpperLeg" or
				v.Name == "LeftUpperLeg" or
				v.Name == "RightUpperArm" or
				v.Name == "LeftUpperArm" then
				v:Destroy()
			end
		end
	else
		for i,v in pairs(speaker.Character:GetChildren()) do
			if v:IsA("BasePart") and
				v.Name == "Right Leg" or
				v.Name == "Left Leg" or
				v.Name == "Right Arm" or
				v.Name == "Left Arm" then
				v:Destroy()
			end
		end
	end
end)

addcmd('noarms',{'rarms'},function(args, speaker)
	if r15(speaker) then
		for i,v in pairs(speaker.Character:GetChildren()) do
			if v:IsA("BasePart") and
				v.Name == "RightUpperArm" or
				v.Name == "LeftUpperArm" then
				v:Destroy()
			end
		end
	else
		for i,v in pairs(speaker.Character:GetChildren()) do
			if v:IsA("BasePart") and
				v.Name == "Right Arm" or
				v.Name == "Left Arm" then
				v:Destroy()
			end
		end
	end
end)

addcmd('nolegs',{'rlegs'},function(args, speaker)
	if r15(speaker) then
		for i,v in pairs(speaker.Character:GetChildren()) do
			if v:IsA("BasePart") and
				v.Name == "RightUpperLeg" or
				v.Name == "LeftUpperLeg" then
				v:Destroy()
			end
		end
	else
		for i,v in pairs(speaker.Character:GetChildren()) do
			if v:IsA("BasePart") and
				v.Name == "Right Leg" or
				v.Name == "Left Leg" then
				v:Destroy()
			end
		end
	end
end)

function makeheadless(speaker, pis)
    local char = speaker.Character
    local head = char and char:FindFirstChild("Head")
    head.Transparency = (pis and 1) or 0
    local face = head:FindFirstChildOfClass("Decal")
    face.Transparency = (pis and 1) or 0
end

addcmd("nohead", {"headless"}, function(args, speaker)
    makeheadless(speaker, true)
end)

addcmd("rehead", {"unheadless"}, function(args, speaker)
    makeheadless(speaker, false)
end)

addcmd("sit", {}, function(args, speaker)
	speaker.Character:FindFirstChildWhichIsA("Humanoid").Sit = true
end)

addcmd("lay", {"laydown"}, function(args, speaker)
	local humanoid = speaker.Character:FindFirstChildWhichIsA("Humanoid")
	humanoid.Sit = true
	task.wait(0.1)
	humanoid.RootPart.CFrame = humanoid.RootPart.CFrame * CFrame.Angles(math.pi * 0.5, 0, 0)
	for _, v in ipairs(humanoid:GetPlayingAnimationTracks()) do
		v:Stop()
	end
end)

climbtruss = nil
addcmd("climb", {"clamber"}, function(args, speaker)
	execCmd("unclimb")
	climbtruss = Instance.new("TrussPart", workspace)
	climbtruss.Transparency = 0.8
	climbtruss.Name = "climbtruss"
	climbtruss.CanCollide = true
	climbtruss.Anchored = true
	climbtruss.Size = Vector3.new(0, 10, 0)
	climbstep = RunService.RenderStepped:Connect(function()
		if not speaker.Character or not getRoot(speaker.Character) then return end
		climbtruss.CFrame = getRoot(speaker.Character).CFrame * CFrame.new(0, 0, -1.5)
	end)
end)

addcmd("unclimb", {"unclamber"}, function(args, speaker)
	if climbstep then
		climbstep:Disconnect()
		climbstep = nil
	end
	if climbtruss then
		climbtruss:Destroy() 
		climbtruss = nil 
	end
end)

sitWalkBackups = {}
addcmd("sitwalk", {}, function(args, speaker)
	local hum = speaker.Character:FindFirstChild("Humanoid")
	if not hum then return end
	local anims = speaker.Character:FindFirstChild("Animate")
	if not anims then return end

	local function getAnim(stateName)
		local folder = anims:FindFirstChild(stateName)
		return folder and folder:FindFirstChildWhichIsA("Animation")
	end

	local sitAnim = getAnim("sit")
	if not sitAnim then return end

	if not sitWalkBackups[speaker] then
		sitWalkBackups[speaker] = {
			hipHeight = hum.HipHeight,
			anims = {}
		}
		for _, state in ipairs({"idle", "walk", "run", "jump"}) do
			local anim = getAnim(state)
			if anim then
				sitWalkBackups[speaker].anims[state] = anim.AnimationId
			end
		end
	end

	for _, state in ipairs({"idle", "walk", "run", "jump"}) do
		local anim = getAnim(state)
		if anim then
			anim.AnimationId = sitAnim.AnimationId
		end
	end

	hum.HipHeight = not r15(speaker) and -1.5 or 0.5
end)

addcmd("unsitwalk", {}, function(args, speaker)
	local hum = speaker.Character:FindFirstChild("Humanoid")
	local anims = speaker.Character:FindFirstChild("Animate")
	if not hum or not anims then return end

	local backup = sitWalkBackups[speaker]
	if backup then
		hum.HipHeight = backup.hipHeight

		for state, oldId in pairs(backup.anims) do
			local folder = anims:FindFirstChild(state)
			local anim = folder and folder:FindFirstChildWhichIsA("Animation")
			if anim then
				anim.AnimationId = oldId
			end
		end

		sitWalkBackups[speaker] = nil
	else
		hum.HipHeight = not r15(speaker) and 0 or 2
	end

	anims.Disabled = true
	task.wait()
	anims.Disabled = false
end)

addcmd("nosit", {}, function(args, speaker)
	speaker.Character:FindFirstChildWhichIsA("Humanoid"):SetStateEnabled(Enum.HumanoidStateType.Seated, false)
end)

addcmd("unnosit", {}, function(args, speaker)
	speaker.Character:FindFirstChildWhichIsA("Humanoid"):SetStateEnabled(Enum.HumanoidStateType.Seated, true)
end)

addcmd("jump", {}, function(args, speaker)
	speaker.Character:FindFirstChildWhichIsA("Humanoid"):ChangeState(Enum.HumanoidStateType.Jumping)
end)

local infJump
infJumpDebounce = false
addcmd("infjump", {"infinitejump"}, function(args, speaker)
	if infJump then infJump:Disconnect() end
	infJumpDebounce = false
	infJump = UserInputService.JumpRequest:Connect(function()
		if not infJumpDebounce then
			infJumpDebounce = true
			speaker.Character:FindFirstChildWhichIsA("Humanoid"):ChangeState(Enum.HumanoidStateType.Jumping)
			wait()
			infJumpDebounce = false
		end
	end)
end)

addcmd("uninfjump", {"uninfinitejump", "noinfjump", "noinfinitejump"}, function(args, speaker)
	if infJump then infJump:Disconnect() end
	infJumpDebounce = false
end)

local flyjump
addcmd("flyjump", {}, function(args, speaker)
	if flyjump then flyjump:Disconnect() end
	flyjump = UserInputService.JumpRequest:Connect(function()
		speaker.Character:FindFirstChildWhichIsA("Humanoid"):ChangeState(Enum.HumanoidStateType.Jumping)
	end)
end)

addcmd("unflyjump", {"noflyjump"}, function(args, speaker)
	if flyjump then flyjump:Disconnect() end
end)

local HumanModCons = {}
addcmd('autojump',{'ajump'},function(args, speaker)
	local Char = speaker.Character
	local Human = Char and Char:FindFirstChildWhichIsA("Humanoid")
	local function autoJump()
		if Char and Human then
			local adroot = getRoot(Char)
			if not adroot then return end
			local check1 = workspace:FindPartOnRay(Ray.new(adroot.Position-Vector3.new(0,1.5,0), adroot.CFrame.lookVector*3), Human.Parent)
			local check2 = workspace:FindPartOnRay(Ray.new(adroot.Position+Vector3.new(0,1.5,0), adroot.CFrame.lookVector*3), Human.Parent)
			if check1 or check2 then
				Human.Jump = true
			end
		end
	end
	autoJump()
	HumanModCons.ajLoop = (HumanModCons.ajLoop and HumanModCons.ajLoop:Disconnect() and false) or RunService.RenderStepped:Connect(autoJump)
	HumanModCons.ajCA = (HumanModCons.ajCA and HumanModCons.ajCA:Disconnect() and false) or speaker.CharacterAdded:Connect(function(nChar)
		Char, Human = nChar, nChar:WaitForChild("Humanoid")
		autoJump()
		HumanModCons.ajLoop = (HumanModCons.ajLoop and HumanModCons.ajLoop:Disconnect() and false) or RunService.RenderStepped:Connect(autoJump)
	end)
end)

addcmd('unautojump',{'noautojump', 'noajump', 'unajump'},function(args, speaker)
	HumanModCons.ajLoop = (HumanModCons.ajLoop and HumanModCons.ajLoop:Disconnect() and false) or nil
	HumanModCons.ajCA = (HumanModCons.ajCA and HumanModCons.ajCA:Disconnect() and false) or nil
end)

addcmd('edgejump',{'ejump'},function(args, speaker)
	local Char = speaker.Character
	local Human = Char and Char:FindFirstChildWhichIsA("Humanoid")
	-- Full credit to NoelGamer06 @V3rmillion
	local state
	local laststate
	local lastcf
	local function edgejump()
		if Char and Human then
			laststate = state
			state = Human:GetState()
			local edroot = getRoot(Char)
			if not edroot then return end
			if laststate ~= state and state == Enum.HumanoidStateType.Freefall and laststate ~= Enum.HumanoidStateType.Jumping and lastcf then
				edroot.CFrame = lastcf
				local jutype = Human.UseJumpPower and Human.JumpPower or math.sqrt(2 * workspace.Gravity * Human.JumpHeight)
				edroot.Velocity = Vector3.new(edroot.Velocity.X, jutype, edroot.Velocity.Z)
			end
			lastcf = edroot.CFrame
		end
	end
	edgejump()
	HumanModCons.ejLoop = (HumanModCons.ejLoop and HumanModCons.ejLoop:Disconnect() and false) or RunService.RenderStepped:Connect(edgejump)
	HumanModCons.ejCA = (HumanModCons.ejCA and HumanModCons.ejCA:Disconnect() and false) or speaker.CharacterAdded:Connect(function(nChar)
		Char, Human = nChar, nChar:WaitForChild("Humanoid")
		edgejump()
		HumanModCons.ejLoop = (HumanModCons.ejLoop and HumanModCons.ejLoop:Disconnect() and false) or RunService.RenderStepped:Connect(edgejump)
	end)
end)

addcmd('unedgejump',{'noedgejump', 'noejump', 'unejump'},function(args, speaker)
	HumanModCons.ejLoop = (HumanModCons.ejLoop and HumanModCons.ejLoop:Disconnect() and false) or nil
	HumanModCons.ejCA = (HumanModCons.ejCA and HumanModCons.ejCA:Disconnect() and false) or nil
end)

addcmd('bunnyhop',{'bhop'},function(args, speaker)
	execCmd("unbhop")

	local humanoid = speaker.Character:FindFirstChildOfClass("Humanoid")
	if not humanoid then return end

	local function hoppster()
		if humanoid.Health <= 0 then
			execCmd("unbhop")
		elseif humanoid.FloorMaterial ~= Enum.Material.Air then
			humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
		end
	end

	bHOP = RunService.Heartbeat:Connect(hoppster)
end)

addcmd('unbunnyhop',{'unbhop'},function(args, speaker)
	if bHOP then
		bHOP:Disconnect()
		bHOP = nil
	end
end)

addcmd("team", {}, function(args, speaker)
	local teamName = getstring(1, args)
	local team = nil
	local root = speaker.Character and getRoot(speaker.Character)
	for _, v in ipairs(Teams:GetChildren()) do
		if v.Name:lower():match(teamName:lower()) then
			team = v
			break
		end
	end
	if not team then
		return notify("Invalid Team", teamName .. " is not a valid team")
	end
	if root and firetouchinterest then
		for _, v in ipairs(workspace:GetDescendants()) do
			if v:IsA("SpawnLocation") and v.BrickColor == team.TeamColor and v.AllowTeamChangeOnTouch == true then
				firetouchinterest(v, root, 0)
				firetouchinterest(v, root, 1)
				break
			end
		end
	else
		speaker.Team = team
	end
end)

addcmd('nobgui',{'unbgui','nobillboardgui','unbillboardgui','noname','rohg'},function(args, speaker)
	for i,v in pairs(speaker.Character:GetDescendants())do
		if v:IsA("BillboardGui") or v:IsA("SurfaceGui") then
			v:Destroy()
		end
	end
end)

addcmd('loopnobgui',{'loopunbgui','loopnobillboardgui','loopunbillboardgui','loopnoname','looprohg'},function(args, speaker)
	for i,v in pairs(speaker.Character:GetDescendants())do
		if v:IsA("BillboardGui") or v:IsA("SurfaceGui") then
			v:Destroy()
		end
	end
	local function charPartAdded(part)
		if part:IsA("BillboardGui") or part:IsA("SurfaceGui") then
			wait()
			part:Destroy()
		end
	end
	charPartTrigger = speaker.Character.DescendantAdded:Connect(charPartAdded)
end)

addcmd('unloopnobgui',{'unloopunbgui','unloopnobillboardgui','unloopunbillboardgui','unloopnoname','unlooprohg'},function(args, speaker)
	if charPartTrigger then
		charPartTrigger:Disconnect()
	end
end)

addcmd('spasm',{},function(args, speaker)
	if not r15(speaker) then
		local pchar=speaker.Character
		local AnimationId = "33796059"
		SpasmAnim = Instance.new("Animation")
		SpasmAnim.AnimationId = "rbxassetid://"..AnimationId
		Spasm = pchar:FindFirstChildOfClass('Humanoid'):LoadAnimation(SpasmAnim)
		Spasm:Play()
		Spasm:AdjustSpeed(99)
	else
		notify('R6 Required','This command requires the r6 rig type')
	end
end)

addcmd('unspasm',{'nospasm'},function(args, speaker)
	Spasm:Stop()
	SpasmAnim:Destroy()
end)

addcmd('headthrow',{},function(args, speaker)
	if not r15(speaker) then
		local AnimationId = "35154961"
		local Anim = Instance.new("Animation")
		Anim.AnimationId = "rbxassetid://"..AnimationId
		local k = speaker.Character:FindFirstChildOfClass('Humanoid'):LoadAnimation(Anim)
		k:Play(0)
		k:AdjustSpeed(1)
	else
		notify('R6 Required','This command requires the r6 rig type')
	end
end)

addcmd("hug", {}, function(args, speaker)
	if not r15(speaker) then
		local Anim = Instance.new("Animation")
		Anim.AnimationId = "rbxassetid://27432686"
		local Humanoid = speaker.Character and speaker.Character:FindFirstChildWhichIsA("Humanoid") 
		if not Humanoid then return end
		local k = Humanoid:LoadAnimation(Anim)
		k:Play(0.1, 1, 1)
		task.wait(0.8)
		k:AdjustSpeed(0)
	else
		notify("R6 Required", "This command requires the r6 rig type")
	end
end)

addcmd("unhug", {}, function(args, speaker)
	local Humanoid = speaker.Character and speaker.Character:FindFirstChildWhichIsA("Humanoid")
	if Humanoid then
		for _, v in ipairs(Humanoid:GetPlayingAnimationTracks()) do
			if v.Animation.AnimationId == "rbxassetid://27432686" then
				v:Stop()
			end
		end
	end
end)

function anim2track(asset_id)
	local objs = game:GetObjects(asset_id)
	for i = 1, #objs do
		if objs[i]:IsA("Animation") then
			return objs[i].AnimationId
		end
	end
	return asset_id
end

addcmd("animation", {"anim"}, function(args, speaker)
	if not args[1] then return end
	local animid = tostring(args[1])

	local character = speaker.Character
	local humanoid = character and (character:FindFirstChildOfClass("Humanoid") or character:FindFirstChildOfClass("AnimationController"))
	if not humanoid then return end

	if not animid:find("rbxassetid://") then
		animid = "rbxassetid://" .. animid
	end
	animid = anim2track(animid)

	local speed
	local overlay = false

	if args[2] then
		if isNumber(args[2]) then
			speed = tonumber(args[2])
			if args[3] then
				overlay = parseBoolean(args[3], false)
			end
		else
			overlay = parseBoolean(args[2], false)
		end
	end

	if not overlay then
		execCmd("stopanimations")
	end

	local animation = Instance.new("Animation")
	animation.AnimationId = animid

	local animator = humanoid:FindFirstChildWhichIsA("Animator") or humanoid
	local anim = animator:LoadAnimation(animation)

	anim.Priority = overlay and Enum.AnimationPriority.Action or Enum.AnimationPriority.Movement
	anim:Play()

	if speed then
		anim:AdjustSpeed(speed)
	end
end)

addcmd("emote", {"em"}, function(args, speaker)
	local anim = humanoid:PlayEmoteAndGetAnimTrackById(args[1])
	if args[2] then anim:AdjustSpeed(tostring(args[2])) end
end)

addcmd('noanim',{},function(args, speaker)
	speaker.Character.Animate.Disabled = true
end)

addcmd('reanim',{},function(args, speaker)
	speaker.Character.Animate.Disabled = false
end)

addcmd('animspeed',{},function(args, speaker)
	local Char = speaker.Character
	local Hum = Char:FindFirstChildOfClass("Humanoid") or Char:FindFirstChildOfClass("AnimationController")

	for i,v in next, Hum:GetPlayingAnimationTracks() do
		v:AdjustSpeed(tonumber(args[1] or 1))
	end
end)

addcmd('copyanimation',{'copyanim','copyemote'},function(args, speaker)
	local Humanoid = speaker.Character and speaker.Character:FindFirstChildWhichIsA('Humanoid')
	local caiplrc = getPlayer(args[1], speaker)[1]
	local caiplr = caiplrc and Players:FindFirstChild(caiplrc)
	if caiplr then
		local caiHumanoid = caiplr.Character and caiplr.Character:FindFirstChildWhichIsA('Humanoid')
		for _, v1 in pairs(Humanoid:GetPlayingAnimationTracks()) do
			v1:Stop()
		end
		for _, v1 in pairs(caiHumanoid:GetPlayingAnimationTracks()) do
			if not string.find(v1.Animation.AnimationId, "507768375") and not string.find(v1.Animation.AnimationId, "180435571") then
				local ANIM = Humanoid:LoadAnimation(v1.Animation)
				ANIM:Play(.1, 1, v1.Speed)
				ANIM.TimePosition = v1.TimePosition
				task.spawn(function()
					v1.Stopped:Wait()
					ANIM:Stop()
					ANIM:Destroy()
				end)
			end
		end
	end
end)

addcmd("copyanimationid", {"copyanimid", "copyemoteid"}, function(args, speaker)
	local copyAnimId = function(player)
		local found = ""
		local Humanoid = player.Character and player.Character:FindFirstChildWhichIsA("Humanoid")
		for _, v in pairs(Humanoid:GetPlayingAnimationTracks()) do
			local animationId = v.Animation.AnimationId
			local assetId = animationId:find("rbxassetid://") and animationId:match("%d+")

			if not string.find(animationId, "507768375") and not string.find(animationId, "180435571") then
				if assetId then
					local success, result = pcall(function()
						return MarketplaceService:GetProductInfo(tonumber(assetId)).Name
					end)
					local name = success and result or "Failed to get name"
					found = found .. "\n\nName: " .. name .. "\nAnimation Id: " .. animationId
				else
					found = found .. "\n\nAnimation Id: " .. animationId
				end
			end
		end

		if found ~= "" then
			toClipboard(found)
		else
			notify("Animations", "No animations to copy")
		end
	end


	local caiplr = speaker
	if args[1] then
		local caiplrc = getPlayer(args[1], speaker)[1]
		caiplr = caiplrc and Players:FindFirstChild(caiplrc)
	end

	if caiplr then copyAnimId(caiplr) end
end)

addcmd('stopanimations', {'stopanims', 'stopanim'}, function(args, speaker)
	local Char = speaker.Character
	local Hum = Char and (Char:FindFirstChildOfClass("Humanoid") or Char:FindFirstChildOfClass("AnimationController"))
	if not Hum then return end

	for i, v in next, Hum:GetPlayingAnimationTracks() do
		v:Stop()
	end
end)

addcmd('refreshanimations', {'refreshanimation', 'refreshanims', 'refreshanim'}, function(args, speaker)
	local Char = speaker.Character or speaker.CharacterAdded:Wait()
	local Human = Char and Char:WaitForChild('Humanoid', 15)
	local Animate = Char and Char:WaitForChild('Animate', 15)
	if not Human or not Animate then
		return notify('Refresh Animations', 'Failed to get Animate/Humanoid')
	end
	Animate.Disabled = true
	for _, v in ipairs(Human:GetPlayingAnimationTracks()) do
		v:Stop()
	end
	Animate.Disabled = false
end)

addcmd('allowcustomanim', {'allowcustomanimations'}, function(args, speaker)
	StarterPlayer.AllowCustomAnimations = true
	execCmd('refreshanimations')
end)

addcmd('unallowcustomanim', {'unallowcustomanimations'}, function(args, speaker)
	StarterPlayer.AllowCustomAnimations = false
	execCmd('refreshanimations')
end)

addcmd('loopanimation', {'loopanim'},function(args, speaker)
	local Char = speaker.Character
	local Human = Char and Char.FindFirstChildWhichIsA(Char, "Humanoid")
	for _, v in ipairs(Human.GetPlayingAnimationTracks(Human)) do
		v.Looped = true
	end
end)

function tp_pos_checks(enlist, speaker)
	if #enlist < 3 then return end
	local tpX = tonumber((enlist[1]:gsub(",", ""))) or 0
	local tpY = tonumber((enlist[2]:gsub(",", ""))) or 0
	local tpZ = tonumber((enlist[3]:gsub(",", ""))) or 0
	local root = speaker.Character and getRoot(speaker.Character)
	return tpX, tpY, tpZ, root
end

addcmd('tpposition',{'tppos'},function(args, speaker)
	local tpX, tpY, tpZ, root = tp_pos_checks(args, speaker)
	root.CFrame = CFrame.new(tpX,tpY,tpZ)
end)

addcmd('tweentpposition',{'ttppos'},function(args, speaker)
	local tpX, tpY, tpZ, root = tp_pos_checks(args, speaker)
	TweenService:Create(root, TweenInfo.new(tweenSpeed, Enum.EasingStyle.Linear), {CFrame = CFrame.new(tpX,tpY,tpZ)}):Play()
end)

addcmd("offset", {}, function(args, speaker)
	local tpX, tpY, tpZ, root = tp_pos_checks(args, speaker)
    speaker.Character:TranslateBy(Vector3.new(tpX, tpY, tpZ))
end)

addcmd("tweenoffset", {"toffset"}, function(args, speaker)
	local tpX, tpY, tpZ, root = tp_pos_checks(args, speaker)
	local pos = root.Position + Vector3.new(tpX, tpY, tpZ)
    TweenService:Create(root, TweenInfo.new(tweenSpeed, Enum.EasingStyle.Linear), {CFrame = CFrame.new(pos)}):Play()
    breakVelocity()
end)

addcmd("clickteleport", {}, function(args, speaker)
    if speaker ~= Players.LocalPlayer then return end
    notify("Click TP", "Go to Settings > Keybinds > Add to set up click teleport")
end)

addcmd("mouseteleport", {"mousetp"}, function(args, speaker)
    local root = getRoot(speaker.Character)
    local pos = IYMouse.Hit
    if root and pos then
        root.CFrame = CFrame.new(pos.X, pos.Y + 3, pos.Z, select(4, root.CFrame:components()))
        breakVelocity()
    end
end)

addcmd("tptool", {"teleporttool"}, function(args, speaker)
    local TpTool = Instance.new("Tool")
    TpTool.Name = "Teleport Tool"
    TpTool.RequiresHandle = false
    TpTool.Parent = speaker:FindFirstChildOfClass("Backpack")
    TpTool.Activated:Connect(function()
        local root = getRoot(speaker.Character)
        local pos = IYMouse.Hit
        if not root or not pos then return end
        root.CFrame = CFrame.new(pos.X, pos.Y + 3, pos.Z, select(4, root.CFrame:components()))
        breakVelocity()
    end)
end)

addcmd("tweentptool", {"tweenteleporttool", "ttptool", "twtptool"}, function(args, speaker)
    local TpTool = Instance.new("Tool")
    TpTool.Name = "Tween Teleport Tool"
    TpTool.RequiresHandle = false
    TpTool.Parent = speaker:FindFirstChildOfClass("Backpack")

    local activeTween = nil

    TpTool.Activated:Connect(function()
        local character = speaker and speaker.Character
        local root = getRoot(character)
        local humanoid = character and character:FindFirstChildWhichIsA("Humanoid")
        local pos = IYMouse.Hit

        if not root or not pos then return end

        if activeTween then activeTween:Cancel() end

        local oldState = humanoid and humanoid:GetStateEnabled(Enum.HumanoidStateType.Seated)
        if humanoid then
            humanoid:SetStateEnabled(Enum.HumanoidStateType.Seated, false)
            if humanoid.SeatPart then
                humanoid.Sit = false
                task.wait(0.1)
            end
        end

        local targetCFrame = CFrame.new(pos.X, pos.Y + 3, pos.Z, select(4, root.CFrame:components()))

        activeTween = TweenService:Create(root, TweenInfo.new(tweenSpeed or 1, Enum.EasingStyle.Linear), {
            CFrame = targetCFrame
        })
        activeTween:Play()

        activeTween.Completed:Once(function()
            breakVelocity()
            if humanoid and type(oldState) == "boolean" then
                humanoid:SetStateEnabled(Enum.HumanoidStateType.Seated, oldState)
            end
        end)
    end)
end)

addcmd("thru", {}, function(args, speaker)
    local character = speaker.Character
    local root = character and getRoot(character)
    if not root then return end

	local thudistance = tonumber(args[1]) or 5
	local typeyth = parseBoolean(args[2]) or false

	if typeyth then
		local pos = root.CFrame.Position + (root.CFrame.LookVector * thudistance)
    	root.CFrame = CFrame.new(pos, pos + root.CFrame.LookVector)
	else
    	character:PivotTo(root:GetPivot() * CFrame.new(0, 0, -thudistance))
	end
end)

addcmd('clickdelete',{},function(args, speaker)
	if speaker == Players.LocalPlayer then
		notify('Click Delete','Go to Settings > Keybinds > Add to set up click delete')
	end
end)

addcmd('getposition',{'getpos','notifypos','notifyposition'},function(args, speaker)
	local players = getPlayer(args[1], speaker)
	for i,v in pairs(players)do
		local char = Players[v].Character
		local pos = char and (getRoot(char) or char:FindFirstChildWhichIsA("BasePart"))
		pos = pos and pos.Position
		if not pos then
			return notify('Getposition Error','Missing character')
		end
		local roundedPos = math.round(pos.X) .. ", " .. math.round(pos.Y) .. ", " .. math.round(pos.Z)
		notify('Current Position',roundedPos)
	end
end)

addcmd('copyposition',{'copypos'},function(args, speaker)
	local players = getPlayer(args[1], speaker)
	for i,v in pairs(players)do
		local char = Players[v].Character
		local pos = char and (getRoot(char) or char:FindFirstChildWhichIsA("BasePart"))
		pos = pos and pos.Position
		if not pos then
			return notify('Getposition Error','Missing character')
		end
		local roundedPos = math.round(pos.X) .. ", " .. math.round(pos.Y) .. ", " .. math.round(pos.Z)
		toClipboard(roundedPos)
	end
end)

addcmd('walktopos',{'walktoposition'},function(args, speaker)
	if speaker.Character:FindFirstChildOfClass('Humanoid') and speaker.Character:FindFirstChildOfClass('Humanoid').SeatPart then
		speaker.Character:FindFirstChildOfClass('Humanoid').Sit = false
		wait(.1)
	end
	speaker.Character:FindFirstChildOfClass('Humanoid').WalkToPoint = Vector3.new(args[1],args[2],args[3])
end)

addcmd('speed',{'ws','walkspeed'},function(args, speaker)
	if args[2] then
		local speed = args[2] or 16
		if isNumber(speed) then
			speaker.Character:FindFirstChildOfClass('Humanoid').WalkSpeed = speed
		end
	else
		local speed = args[1] or 16
		if isNumber(speed) then
			speaker.Character:FindFirstChildOfClass('Humanoid').WalkSpeed = speed
		end
	end
end)

addcmd('spoofspeed',{'spoofws','spoofwalkspeed'},function(args, speaker)
	if args[1] and isNumber(args[1]) then
		if hookmetamethod then
			local char = speaker.Character
			local setspeed;
			local index; index = hookmetamethod(game, "__index", function(self, key)
				if not checkcaller() and typeof(self) == "Instance" and self:IsA("Humanoid") and (key == "WalkSpeed" or key == "walkSpeed") and self:IsDescendantOf(char) then
					return setspeed or args[1]
				end
				return index(self, key)
			end)
			local newindex; newindex = hookmetamethod(game, "__newindex", function(self, key, value)
				if not checkcaller() and typeof(self) == "Instance" and self:IsA("Humanoid") and (key == "WalkSpeed" or key == "walkSpeed") and self:IsDescendantOf(char) then
					setspeed = tonumber(value)
				end
				return newindex(self, key, value)
			end)
		else
			notify('Incompatible Exploit','Your exploit does not support this command (missing hookmetamethod)')
		end
	end
end)

addcmd('loopspeed',{'loopws'},function(args, speaker)
	local speed = args[1] or 16
	if args[2] then
		speed = args[2] or 16
	end
	if isNumber(speed) then
		local Char = speaker.Character or workspace:FindFirstChild(speaker.Name)
		local Human = Char and Char:FindFirstChildWhichIsA("Humanoid")
		local function WalkSpeedChange()
			if Char and Human then
				Human.WalkSpeed = speed
			end
		end
		WalkSpeedChange()
		HumanModCons.wsLoop = (HumanModCons.wsLoop and HumanModCons.wsLoop:Disconnect() and false) or Human:GetPropertyChangedSignal("WalkSpeed"):Connect(WalkSpeedChange)
		HumanModCons.wsCA = (HumanModCons.wsCA and HumanModCons.wsCA:Disconnect() and false) or speaker.CharacterAdded:Connect(function(nChar)
			Char, Human = nChar, nChar:WaitForChild("Humanoid")
			WalkSpeedChange()
			HumanModCons.wsLoop = (HumanModCons.wsLoop and HumanModCons.wsLoop:Disconnect() and false) or Human:GetPropertyChangedSignal("WalkSpeed"):Connect(WalkSpeedChange)
		end)
	end
end)

addcmd('unloopspeed',{'unloopws'},function(args, speaker)
	HumanModCons.wsLoop = (HumanModCons.wsLoop and HumanModCons.wsLoop:Disconnect() and false) or nil
	HumanModCons.wsCA = (HumanModCons.wsCA and HumanModCons.wsCA:Disconnect() and false) or nil
end)

addcmd('spoofjumppower',{'spoofjp'},function(args, speaker)
	if args[1] and isNumber(args[1]) then
		if hookmetamethod then
			local char = speaker.Character
			local setpower;
			local index; index = hookmetamethod(game, "__index", function(self, key)
				if not checkcaller() and typeof(self) == "Instance" and self:IsA("Humanoid") and (key == "JumpPower" or key == "jumpPower") and self:IsDescendantOf(char) then
					return setpower or args[1]
				end
				return index(self, key)
			end)
			local newindex; newindex = hookmetamethod(game, "__newindex", function(self, key, value)
				if not checkcaller() and typeof(self) == "Instance" and self:IsA("Humanoid") and (key == "JumpPower" or key == "jumpPower") and self:IsDescendantOf(char) then
					setpower = tonumber(value)
				end
				return newindex(self, key, value)
			end)
		else
			notify('Incompatible Exploit','Your exploit does not support this command (missing hookmetamethod)')
		end
	end
end)

addcmd('loopjumppower',{'loopjp','loopjpower'},function(args, speaker)
	local jpower = args[1] or 50
	if isNumber(jpower) then
		local Char = speaker.Character or workspace:FindFirstChild(speaker.Name)
		local Human = Char and Char:FindFirstChildWhichIsA("Humanoid")
		local function JumpPowerChange()
			if Char and Human then
				if speaker.Character:FindFirstChildOfClass('Humanoid').UseJumpPower then
					speaker.Character:FindFirstChildOfClass('Humanoid').JumpPower = jpower
				else
					speaker.Character:FindFirstChildOfClass('Humanoid').JumpHeight  = jpower
				end
			end
		end
		JumpPowerChange()
		HumanModCons.jpLoop = (HumanModCons.jpLoop and HumanModCons.jpLoop:Disconnect() and false) or Human:GetPropertyChangedSignal("JumpPower"):Connect(JumpPowerChange)
		HumanModCons.jpCA = (HumanModCons.jpCA and HumanModCons.jpCA:Disconnect() and false) or speaker.CharacterAdded:Connect(function(nChar)
			Char, Human = nChar, nChar:WaitForChild("Humanoid")
			JumpPowerChange()
			HumanModCons.jpLoop = (HumanModCons.jpLoop and HumanModCons.jpLoop:Disconnect() and false) or Human:GetPropertyChangedSignal("JumpPower"):Connect(JumpPowerChange)
		end)
	end
end)

addcmd('unloopjumppower',{'unloopjp','unloopjpower'},function(args, speaker)
	local Char = speaker.Character or workspace:FindFirstChild(speaker.Name)
	local Human = Char and Char:FindFirstChildWhichIsA("Humanoid")
	HumanModCons.jpLoop = (HumanModCons.jpLoop and HumanModCons.jpLoop:Disconnect() and false) or nil
	HumanModCons.jpCA = (HumanModCons.jpCA and HumanModCons.jpCA:Disconnect() and false) or nil
	if Char and Human then
		if speaker.Character:FindFirstChildOfClass('Humanoid').UseJumpPower then
			speaker.Character:FindFirstChildOfClass('Humanoid').JumpPower = 50
		else
			speaker.Character:FindFirstChildOfClass('Humanoid').JumpHeight  = 50
		end
	end
end)

addcmd('tools',{'gears'},function(args, speaker)
	local function copy(instance)
		for i,c in pairs(instance:GetChildren())do
			if c:IsA('Tool') or c:IsA('HopperBin') then
				c:Clone().Parent = speaker:FindFirstChildOfClass("Backpack")
			end
			copy(c)
		end
	end
	copy(Lighting)
	local function copy(instance)
		for i,c in pairs(instance:GetChildren())do
			if c:IsA('Tool') or c:IsA('HopperBin') then
				c:Clone().Parent = speaker:FindFirstChildOfClass("Backpack")
			end
			copy(c)
		end
	end
	copy(ReplicatedStorage)
	notify('Tools','Copied tools from ReplicatedStorage and Lighting')
end)

addcmd('notools',{'rtools','clrtools','removetools','deletetools','dtools'},function(args, speaker)
	for i,v in pairs(speaker:FindFirstChildOfClass("Backpack"):GetDescendants()) do
		if v:IsA('Tool') or v:IsA('HopperBin') then
			v:Destroy()
		end
	end
	for i,v in pairs(speaker.Character:GetDescendants()) do
		if v:IsA('Tool') or v:IsA('HopperBin') then
			v:Destroy()
		end
	end
end)

addcmd('deleteselectedtool',{'dst'},function(args, speaker)
	for i,v in pairs(speaker.Character:GetDescendants()) do
		if v:IsA('Tool') or v:IsA('HopperBin') then
			v:Destroy()
		end
	end
end)

addcmd("console", {}, function(args, speaker)
	StarterGui:SetCore("DevConsoleVisible", true)
end)

addcmd('oldconsole',{},function(args, speaker)
	-- Thanks wally!!
	notify("Loading",'Hold on a sec')
	local _, str = pcall(function()
		return game:HttpGet("https://raw.githubusercontent.com/infyiff/backup/main/console.lua", true)
	end)

	local s, e = loadstring(str)
	if typeof(s) ~= "function" then
		return
	end

	local success, message = pcall(s)
	if (not success) then
		if printconsole then
			printconsole(message)
		elseif printoutput then
			printoutput(message)
		end
	end
	wait(1)
	notify('Console','Press F9 to open the console')
end)

addcmd("explorer", {"dex"}, function(args, speaker)
    notify("Loading", "Hold on a sec")
    tryLoading("https://raw.githubusercontent.com/infyiff/backup/refs/heads/main/dexplusplus.lua")
end)

addcmd("moondex", {"mdex"}, function(args, speaker)
    notify("Loading", "Hold on a sec")
    tryLoading("https://raw.githubusercontent.com/infyiff/backup/main/dex.lua")
end)

addcmd("remotespy", {"rspy", "cobalt", "cspy"}, function(args, speaker)
    notify("Loading", "Hold on a sec")
    -- Full credit to notpoiu, creator of Cobalt
    tryLoading("https://gitlab.com/upio/cobalt/-/releases/permalink/latest/downloads/Cobalt.luau")
end)

addcmd("simplespy", {"sspy"}, function(args, speaker)
    notify("Loading", "Hold on a sec")
    -- Full credit to exx, creator of SimpleSpy
    -- also thanks to Amity for fixing
    tryLoading("https://raw.githubusercontent.com/infyiff/backup/main/SimpleSpyV3/main.lua")
end)

addcmd('audiologger',{'alogger'},function(args, speaker)
	notify("Loading",'Hold on a sec')
	tryLoading('https://raw.githubusercontent.com/infyiff/backup/main/audiologger.lua')
end)

addcmd("animationlogger", {"animlogger"}, function(args, speaker)
	notify("Loading", "Hold on a sec")
	tryLoading("https://raw.githubusercontent.com/infyiff/backup/refs/heads/main/animationlogger.lua")
end)

local loopgoto = nil
addcmd('loopgoto',{},function(args, speaker)
	local players = getPlayer(args[1], speaker)
	for i,v in pairs(players)do
		loopgoto = nil
		if speaker.Character:FindFirstChildOfClass('Humanoid') and speaker.Character:FindFirstChildOfClass('Humanoid').SeatPart then
			speaker.Character:FindFirstChildOfClass('Humanoid').Sit = false
			wait(.1)
		end
		loopgoto = Players[v]
		local distance = 3
		if args[2] and isNumber(args[2]) then
			distance = args[2]
		end
		local lDelay = 0
		if args[3] and isNumber(args[3]) then
			lDelay = args[3]
		end
		repeat
			if Players:FindFirstChild(v) then
				if Players[v].Character ~= nil then
					getRoot(speaker.Character).CFrame = getRoot(Players[v].Character).CFrame + Vector3.new(distance,1,0)
				end
				wait(lDelay)
			else
				loopgoto = nil
			end
		until loopgoto ~= Players[v]
	end
end)

addcmd('unloopgoto',{'noloopgoto'},function(args, speaker)
	loopgoto = nil
end)

addcmd('headsit',{},function(args, speaker)
	local players = getPlayer(args[1], speaker)
	if headSit then headSit:Disconnect() end
	for i,v in pairs(players)do
		speaker.Character:FindFirstChildOfClass('Humanoid').Sit = true
		headSit = RunService.Heartbeat:Connect(function()
			if Players:FindFirstChild(Players[v].Name) and Players[v].Character ~= nil and getRoot(Players[v].Character) and getRoot(speaker.Character) and speaker.Character:FindFirstChildOfClass('Humanoid').Sit == true then
				getRoot(speaker.Character).CFrame = getRoot(Players[v].Character).CFrame * CFrame.Angles(0,math.rad(0),0)* CFrame.new(0,1.6,0.4)
			else
				headSit:Disconnect()
			end
		end)
	end
end)

addcmd('chat',{'say'},function(args, speaker)
	local cString = getstring(1, args)
	chatMessage(cString)
end)

parroting = false
addcmd('parrot',{},function(args, speaker)
	parroting = true
end)

addcmd('unparrot',{},function(args, speaker)
	parroting = false
end)

addcmd("vsay", {}, function(args, speaker)
	if speaker.Character and speaker.Character:FindFirstChild("Head") then
		game.Chat:Chat(speaker.Character.Head, getstring(1, args), Enum.ChatColor.White)
	end
end)

spamming = false
spamspeed = 1
addcmd('spam',{},function(args, speaker)
	spamming = true
	local spamstring = getstring(1, args)
	repeat wait(spamspeed)
		chatMessage(spamstring)
	until spamming == false
end)

addcmd('nospam',{'unspam'},function(args, speaker)
	spamming = false
end)

addcmd('whisper',{'pm'},function(args, speaker)
	local players = getPlayer(args[1], speaker)
	for i,v in pairs(players)do
		task.spawn(function()
			local plrName = Players[v].Name
			local pmstring = getstring(2, args)
			chatMessage("/w "..plrName.." "..pmstring)
		end)
	end
end)

pmspamming = {}
addcmd('pmspam',{},function(args, speaker)
	local players = getPlayer(args[1], speaker)
	for i,v in pairs(players)do
		task.spawn(function()
			local plrName = Players[v].Name
			if FindInTable(pmspamming, plrName) then return end
			table.insert(pmspamming, plrName)
			local pmspamstring = getstring(2, args)
			repeat
				if Players:FindFirstChild(v) then
					wait(spamspeed)
					chatMessage("/w "..plrName.." "..pmspamstring)
				else
					for a,b in pairs(pmspamming) do if b == plrName then table.remove(pmspamming, a) end end
				end
			until not FindInTable(pmspamming, plrName)
		end)
	end
end)

addcmd('nopmspam',{'unpmspam'},function(args, speaker)
	local players = getPlayer(args[1], speaker)
	for i,v in pairs(players)do
		task.spawn(function()
			for a,b in pairs(pmspamming) do
				if b == Players[v].Name then
					table.remove(pmspamming, a)
				end
			end
		end)
	end
end)

addcmd('spamspeed',{},function(args, speaker)
	local speed = args[1] or 1
	if isNumber(speed) then
		spamspeed = speed
	end
end)

addcmd('bubblechat',{},function(args, speaker)
	if isLegacyChat then
		ChatService.BubbleChatEnabled = true
	else
		TextChatService.BubbleChatConfiguration.Enabled = true
	end
end)

addcmd('unbubblechat',{'nobubblechat'},function(args, speaker)
	if isLegacyChat then
		ChatService.BubbleChatEnabled = false
	else
		TextChatService.BubbleChatConfiguration.Enabled = false
	end
end)

addcmd("chatwindow", {}, function(args, speaker)
	TextChatService.ChatWindowConfiguration.Enabled = true
end)

addcmd("unchatwindow", {"nochatwindow"}, function(args, speaker)
	TextChatService.ChatWindowConfiguration.Enabled = false
end)

addcmd("darkchat", {}, function(args, speaker)
    local BCC = TextChatService:FindFirstChildOfClass("BubbleChatConfiguration")
    local CWC = TextChatService:FindFirstChildOfClass("ChatWindowConfiguration")
    local CIBC = TextChatService:FindFirstChildOfClass("ChatInputBarConfiguration")
    if BCC then
        BCC.Enabled = true
        BCC.BackgroundColor3 = Color3.fromRGB()
        BCC.BackgroundTransparency = 0.3
        BCC.TailVisible = true
        BCC.TextColor3 = Color3.fromRGB(0xFF, 0xFF, 0xFF)
    end
    if CWC then
        CWC.Enabled = true
        CWC.BackgroundColor3 = Color3.fromRGB()
        CWC.BackgroundTransparency = 0.3
        CWC.TextColor3 = Color3.fromRGB(0xFF, 0xFF, 0xFF)
        CWC.TextStrokeColor3 = Color3.fromRGB()
        CWC.TextStrokeTransparency = 0.5
    end
    if CIBC then
        CIBC.Enabled = true
        CIBC.BackgroundColor3 = Color3.fromRGB()
        CIBC.BackgroundTransparency = 0.5
        CIBC.PlaceholderColor3 = Color3.fromRGB(0xFF, 0xFF, 0xFF)
        CIBC.TextColor3 = Color3.fromRGB(0xFF, 0xFF, 0xFF)
        CIBC.TextStrokeColor3 = Color3.fromRGB()
        CIBC.TextStrokeTransparency = 0.5
    end
end)

addcmd('blockhead',{},function(args, speaker)
	speaker.Character.Head:FindFirstChildOfClass("SpecialMesh"):Destroy()
end)

addcmd('blockhats',{},function(args, speaker)
	for _,v in pairs(speaker.Character:FindFirstChildOfClass('Humanoid'):GetAccessories()) do
		for i,c in pairs(v:GetDescendants()) do
			if c:IsA("SpecialMesh") then
				c:Destroy()
			end
		end
	end
end)

addcmd('blocktool',{},function(args, speaker)
	for _,v in pairs(speaker.Character:GetChildren()) do
		if v:IsA("Tool") or v:IsA("HopperBin") then
			for i,c in pairs(v:GetDescendants()) do
				if c:IsA("SpecialMesh") then
					c:Destroy()
				end
			end
		end
	end
end)

addcmd('creeper',{},function(args, speaker)
	if r15(speaker) then
		speaker.Character.Head:FindFirstChildOfClass("SpecialMesh"):Destroy()
		speaker.Character.LeftUpperArm:Destroy()
		speaker.Character.RightUpperArm:Destroy()
		speaker.Character:FindFirstChildOfClass("Humanoid"):RemoveAccessories()
	else
		speaker.Character.Head:FindFirstChildOfClass("SpecialMesh"):Destroy()
		speaker.Character["Left Arm"]:Destroy()
		speaker.Character["Right Arm"]:Destroy()
		speaker.Character:FindFirstChildOfClass("Humanoid"):RemoveAccessories()
	end
end)

function getTorso(x)
	x = x or Players.LocalPlayer.Character
	return x:FindFirstChild("Torso") or x:FindFirstChild("UpperTorso") or x:FindFirstChild("LowerTorso") or x:FindFirstChild("HumanoidRootPart")
end

addcmd("bang", {"rape"}, function(args, speaker)
	execCmd("unbang")
	wait()
	local humanoid = speaker.Character:FindFirstChildWhichIsA("Humanoid")
	bangAnim = Instance.new("Animation")
	bangAnim.AnimationId = not r15(speaker) and "rbxassetid://148840371" or "rbxassetid://5918726674"
	bang = humanoid:LoadAnimation(bangAnim)
	bang:Play(0.1, 1, 1)
	bang:AdjustSpeed(args[2] or 3)
	bangDied = humanoid.Died:Connect(function()
		bang:Stop()
		bangAnim:Destroy()
		bangDied:Disconnect()
		bangLoop:Disconnect()
	end)
	if args[1] then
		local players = getPlayer(args[1], speaker)
		for _, v in pairs(players) do
			local bangplr = Players[v].Name
			local bangOffet = CFrame.new(0, 0, 1.1)
			bangLoop = RunService.Stepped:Connect(function()
				pcall(function()
					local otherRoot = getTorso(Players[bangplr].Character)
					getRoot(speaker.Character).CFrame = otherRoot.CFrame * bangOffet
				end)
			end)
			break
		end
	end
end)

addcmd("unbang", {"unrape"}, function(args, speaker)
	if bangDied then
		bangDied:Disconnect()
		bang:Stop()
		bangAnim:Destroy()
		bangLoop:Disconnect()
	end
end)

addcmd('carpet',{},function(args, speaker)
	if not r15(speaker) then
		execCmd('uncarpet')
		wait()
		local players = getPlayer(args[1], speaker)
		for i,v in pairs(players)do
			carpetAnim = Instance.new("Animation")
			carpetAnim.AnimationId = "rbxassetid://282574440"
			carpet = speaker.Character:FindFirstChildOfClass('Humanoid'):LoadAnimation(carpetAnim)
			carpet:Play(.1, 1, 1)
			local carpetplr = Players[v].Name
			carpetDied = speaker.Character:FindFirstChildOfClass'Humanoid'.Died:Connect(function()
				carpetLoop:Disconnect()
				carpet:Stop()
				carpetAnim:Destroy()
				carpetDied:Disconnect()
			end)
			carpetLoop = RunService.Heartbeat:Connect(function()
				pcall(function()
					getRoot(Players.LocalPlayer.Character).CFrame = getRoot(Players[carpetplr].Character).CFrame
				end)
			end)
		end
	else
		notify('R6 Required','This command requires the r6 rig type')
	end
end)

addcmd('uncarpet',{'nocarpet'},function(args, speaker)
	if carpetLoop then
		carpetLoop:Disconnect()
		carpetDied:Disconnect()
		carpet:Stop()
		carpetAnim:Destroy()
	end
end)

addcmd('friend',{},function(args, speaker)
	local players = getPlayer(args[1], speaker)
	for i,v in pairs(players)do
		speaker:RequestFriendship(Players[v])
	end
end)

addcmd('unfriend',{},function(args, speaker)
	local players = getPlayer(args[1], speaker)
	for i,v in pairs(players)do
		speaker:RevokeFriendship(Players[v])
	end
end)

addcmd('bringpart',{},function(args, speaker)
	for i,v in pairs(workspace:GetDescendants()) do
		if v.Name:lower() == getstring(1, args):lower() and v:IsA("BasePart") then
			v.CFrame = getRoot(speaker.Character).CFrame
		end
	end
end)

addcmd('bringpartclass',{'bpc'},function(args, speaker)
	for i,v in pairs(workspace:GetDescendants()) do
		if v.ClassName:lower() == getstring(1, args):lower() and v:IsA("BasePart") then
			v.CFrame = getRoot(speaker.Character).CFrame
		end
	end
end)

gotopartDelay = 0.1
addcmd('gotopart',{'topart'},function(args, speaker)
	for i,v in pairs(workspace:GetDescendants()) do
		if v.Name:lower() == getstring(1, args):lower() and v:IsA("BasePart") then
			if speaker.Character:FindFirstChildOfClass('Humanoid') and speaker.Character:FindFirstChildOfClass('Humanoid').SeatPart then
				speaker.Character:FindFirstChildOfClass('Humanoid').Sit = false
				wait(.1)
			end
			wait(gotopartDelay)
			getRoot(speaker.Character).CFrame = v.CFrame
		end
	end
end)

addcmd('tweengotopart',{'tgotopart','ttopart'},function(args, speaker)
	for i,v in pairs(workspace:GetDescendants()) do
		if v.Name:lower() == getstring(1, args):lower() and v:IsA("BasePart") then
			if speaker.Character:FindFirstChildOfClass('Humanoid') and speaker.Character:FindFirstChildOfClass('Humanoid').SeatPart then
				speaker.Character:FindFirstChildOfClass('Humanoid').Sit = false
				wait(.1)
			end
			wait(gotopartDelay)
			TweenService:Create(getRoot(speaker.Character), TweenInfo.new(tweenSpeed, Enum.EasingStyle.Linear), {CFrame = v.CFrame}):Play()
		end
	end
end)

addcmd('gotopartclass',{'gpc'},function(args, speaker)
	for i,v in pairs(workspace:GetDescendants()) do
		if v.ClassName:lower() == getstring(1, args):lower() and v:IsA("BasePart") then
			if speaker.Character:FindFirstChildOfClass('Humanoid') and speaker.Character:FindFirstChildOfClass('Humanoid').SeatPart then
				speaker.Character:FindFirstChildOfClass('Humanoid').Sit = false
				wait(.1)
			end
			wait(gotopartDelay)
			getRoot(speaker.Character).CFrame = v.CFrame
		end
	end
end)

addcmd('tweengotopartclass',{'tgpc'},function(args, speaker)
	for i,v in pairs(workspace:GetDescendants()) do
		if v.ClassName:lower() == getstring(1, args):lower() and v:IsA("BasePart") then
			if speaker.Character:FindFirstChildOfClass('Humanoid') and speaker.Character:FindFirstChildOfClass('Humanoid').SeatPart then
				speaker.Character:FindFirstChildOfClass('Humanoid').Sit = false
				wait(.1)
			end
			wait(gotopartDelay)
			TweenService:Create(getRoot(speaker.Character), TweenInfo.new(tweenSpeed, Enum.EasingStyle.Linear), {CFrame = v.CFrame}):Play()
		end
	end
end)

addcmd('gotomodel',{'tomodel'},function(args, speaker)
	for i,v in pairs(workspace:GetDescendants()) do
		if v.Name:lower() == getstring(1, args):lower() and v:IsA("Model") then
			if speaker.Character:FindFirstChildOfClass('Humanoid') and speaker.Character:FindFirstChildOfClass('Humanoid').SeatPart then
				speaker.Character:FindFirstChildOfClass('Humanoid').Sit = false
				wait(.1)
			end
			wait(gotopartDelay)
			getRoot(speaker.Character).CFrame = v:GetModelCFrame()
		end
	end
end)

addcmd('tweengotomodel',{'tgotomodel','ttomodel'},function(args, speaker)
	for i,v in pairs(workspace:GetDescendants()) do
		if v.Name:lower() == getstring(1, args):lower() and v:IsA("Model") then
			if speaker.Character:FindFirstChildOfClass('Humanoid') and speaker.Character:FindFirstChildOfClass('Humanoid').SeatPart then
				speaker.Character:FindFirstChildOfClass('Humanoid').Sit = false
				wait(.1)
			end
			wait(gotopartDelay)
			TweenService:Create(getRoot(speaker.Character), TweenInfo.new(tweenSpeed, Enum.EasingStyle.Linear), {CFrame = v:GetModelCFrame()}):Play()
		end
	end
end)

addcmd('gotopartdelay',{},function(args, speaker)
	local gtpDelay = args[1] or 0.1
	if isNumber(gtpDelay) then
		gotopartDelay = gtpDelay
	end
end)

addcmd('noclickdetectorlimits',{'nocdlimits','removecdlimits'},function(args, speaker)
	for i,v in ipairs(workspace:GetDescendants()) do
		if v:IsA("ClickDetector") then
			v.MaxActivationDistance = math.huge
		end
	end
end)

addcmd('fireclickdetectors',{'firecd','firecds'}, function(args, speaker)
	if fireclickdetector then
		if args[1] then
			local name = getstring(1, args):lower()
			for _, descendant in ipairs(workspace:GetDescendants()) do
				if descendant:IsA("ClickDetector") and descendant.Name:lower() == name or descendant.Parent.Name:lower() == name then
					fireclickdetector(descendant)
				end
			end
		else
			for _, descendant in ipairs(workspace:GetDescendants()) do
				if descendant:IsA("ClickDetector") then
					fireclickdetector(descendant)
				end
			end
		end
	else
		notify("Incompatible Exploit", "Your exploit does not support this command (missing fireclickdetector)")
	end
end)

addcmd('noproximitypromptlimits',{'nopplimits','removepplimits'},function(args, speaker)
	for i,v in pairs(workspace:GetDescendants()) do
		if v:IsA("ProximityPrompt") then
			v.MaxActivationDistance = math.huge
		end
	end
end)

addcmd('fireproximityprompts',{'firepp'},function(args, speaker)
	if fireproximityprompt then
		if args[1] then
			local name = getstring(1, args)
			for _, descendant in ipairs(workspace:GetDescendants()) do
				if descendant:IsA("ProximityPrompt") and descendant.Name == name or descendant.Parent.Name == name then
					fireproximityprompt(descendant)
				end
			end
		else
			for _, descendant in ipairs(workspace:GetDescendants()) do
				if descendant:IsA("ProximityPrompt") then
					fireproximityprompt(descendant)
				end
			end
		end
	else
		notify("Incompatible Exploit", "Your exploit does not support this command (missing fireproximityprompt)")
	end
end)

local PromptButtonHoldBegan = nil
addcmd('instantproximityprompts',{'instantpp'},function(args, speaker)
	if fireproximityprompt then
		execCmd("uninstantproximityprompts")
		wait(0.1)
		PromptButtonHoldBegan = ProximityPromptService.PromptButtonHoldBegan:Connect(function(prompt)
			fireproximityprompt(prompt)
		end)
	else
		notify('Incompatible Exploit','Your exploit does not support this command (missing fireproximityprompt)')
	end
end)

addcmd('uninstantproximityprompts',{'uninstantpp'},function(args, speaker)
	if PromptButtonHoldBegan ~= nil then
		PromptButtonHoldBegan:Disconnect()
		PromptButtonHoldBegan = nil
	end
end)

local promptConnection, disabledPrompts = nil, {}

addcmd('disableproximityprompts', {'disablepp'}, function(args, speaker)
	execCmd("enableproximityprompts nonotify")
	table.clear(disabledPrompts)

	for _, inst in Workspace:GetDescendants() do
		if inst:IsA("ProximityPrompt") and inst.Enabled then
			inst.Enabled = false
			disabledPrompts[inst] = true
		end
	end

	promptConnection = Workspace.DescendantAdded:Connect(function(inst)
		if inst:IsA("ProximityPrompt") and inst.Enabled then
			inst.Enabled = false
			disabledPrompts[inst] = true
		end
	end)

	return "All proximity prompts will be disabled."
end)

addcmd('enableproximityprompts', {'enablepp'}, function(args, speaker)
	if promptConnection then
		promptConnection:Disconnect()
		promptConnection = nil
	end

	for inst in disabledPrompts do
		if inst.Parent then
			inst.Enabled = true
		end
	end
	table.clear(disabledPrompts)

	return "Proximity prompts enabled."
end)

addcmd('notifyping',{'ping'},function(args, speaker)
	notify("Ping", math.round(speaker:GetNetworkPing() * 1000) .. "ms")
end)

addcmd('grabtools', {}, function(args, speaker)
	local humanoid = speaker.Character:FindFirstChildWhichIsA("Humanoid")
	for _, child in ipairs(workspace:GetChildren()) do
		if speaker.Character and child:IsA("BackpackItem") and child:FindFirstChild("Handle") then
			humanoid:EquipTool(child)
		end
	end

	if grabtoolsFunc then 
		grabtoolsFunc:Disconnect() 
	end

	grabtoolsFunc = workspace.ChildAdded:Connect(function(child)
		if speaker.Character and child:IsA("BackpackItem") and child:FindFirstChild("Handle") then
			humanoid:EquipTool(child)
		end
	end)

	notify("Grabtools", "Picking up any dropped tools")
end)

addcmd('nograbtools',{'ungrabtools'},function(args, speaker)
	if grabtoolsFunc then 
		grabtoolsFunc:Disconnect() 
	end

	notify("Grabtools", "Grabtools has been disabled")
end)

local specifictoolremoval = {}
addcmd('removespecifictool',{},function(args, speaker)
	if args[1] and speaker:FindFirstChildOfClass("Backpack") then
		local tool = string.lower(getstring(1, args))
		local RST = RunService.RenderStepped:Connect(function()
			if speaker:FindFirstChildOfClass("Backpack") then
				for i,v in pairs(speaker:FindFirstChildOfClass("Backpack"):GetChildren()) do
					if v.Name:lower() == tool then
						v:Remove()
					end
				end
			end
		end)
		specifictoolremoval[tool] = RST
	end
end)

addcmd('unremovespecifictool',{},function(args, speaker)
	if args[1] then
		local tool = string.lower(getstring(1, args))
		if specifictoolremoval[tool] ~= nil then
			specifictoolremoval[tool]:Disconnect()
			specifictoolremoval[tool] = nil
		end
	end
end)

addcmd('clearremovespecifictool',{},function(args, speaker)
	for obj in pairs(specifictoolremoval) do
		specifictoolremoval[obj]:Disconnect()
		specifictoolremoval[obj] = nil
	end
end)

addcmd('viewbackpack', {'viewbp', 'checktools', 'viewtools', 'toolview', 'seetools'}, function(args, speaker)
	local target = getPlayer(args[1], speaker)
	local pl = target and target[1] and Players:FindFirstChild(target[1])
	if not pl then return end

	local bp = pl:FindFirstChildOfClass("Backpack")
	if not bp or not pl.Character then return end

	local t = {}
	local chartool = pl.Character:FindFirstChildOfClass("Tool")
	if chartool then -- include the tool the player is holding as well
		table.insert(t, chartool.Name)
	end

	for _, v in bp:GetChildren() do
		if v:IsA("Tool") then
			table.insert(t, v.Name)
		end
	end

	local title = ("%s's tools"):format(formatUsername(pl))
	if #t > 0 then
		notify(title, table.concat(t, ", "))
	else
		notify(title, "No tools.")
	end
end)

addcmd('light', {}, function(args, speaker)
	local root = getRoot(speaker.Character)
	if not root then return end

	local light = Instance.new("PointLight")
	light.Name = "AdminLight"
	light.Brightness = tonumber(args[2]) or 5
	light.Range = tonumber(args[1]) or 30
	light.Parent = root
end)

addcmd('unlight', {'nolight'}, function(args, speaker)
	for _, v in pairs(speaker.Character:GetDescendants()) do
		if v:IsA("PointLight") then
			if v.Name ~= "AdminLight" and not parseBoolean(args[1]) then continue end
			v:Destroy()
		end
	end
end)

addcmd('deletelighting', {'dlighting', 'removelighting'}, function(args, speaker)
	for _, v in ipairs(workspace:GetDescendants()) do
		if (v:IsA("Light") and v.Name ~= "AdminLight") or v:IsA("Beam") then
			v:Destroy()
		end
	end
end)

addcmd('copytools',{},function(args, speaker)
	local players = getPlayer(args[1], speaker)
	for i,v in pairs(players)do
		task.spawn(function()
			for i,v in pairs(Players[v]:FindFirstChildOfClass("Backpack"):GetChildren()) do
				if v:IsA('Tool') or v:IsA('HopperBin') then
					v:Clone().Parent = speaker:FindFirstChildOfClass("Backpack")
				end
			end
		end)
	end
end)

addcmd('naked',{},function(args, speaker)
	for i,v in pairs(speaker.Character:GetDescendants()) do
		if v:IsA("Clothing") or v:IsA("ShirtGraphic") then
			v:Destroy()
		end
	end
end)

addcmd('noface',{'removeface'},function(args, speaker)
	for i,v in pairs(speaker.Character:GetDescendants()) do
		if v:IsA("Decal") and v.Name == 'face' then
			v:Destroy()
		end
	end
end)

addcmd('spawnpoint',{'spawn'},function(args, speaker)
	spawnpos = getRoot(speaker.Character).CFrame
	spawnpoint = true
	spDelay = tonumber(args[1]) or 0.1
	notify('Spawn Point','Spawn point created at '..tostring(spawnpos))
end)

addcmd('nospawnpoint',{'nospawn','removespawnpoint'},function(args, speaker)
	spawnpoint = false
	notify('Spawn Point','Removed spawn point')
end)

addcmd('flashback',{'diedtp'},function(args, speaker)
	if lastDeath ~= nil then
		if speaker.Character:FindFirstChildOfClass('Humanoid') and speaker.Character:FindFirstChildOfClass('Humanoid').SeatPart then
			speaker.Character:FindFirstChildOfClass('Humanoid').Sit = false
			wait(.1)
		end
		getRoot(speaker.Character).CFrame = lastDeath
	end
end)

spinhats = nil
addcmd('hatspin',{'spinhats'},function(args, speaker)
	local humanspin = speaker.Character and speaker.Character:FindFirstChildOfClass('Humanoid')
	if not humanspin then return end

	local hatspinsp = tonumber(args[1]) or 100

	execCmd('unhatspin')
	task.wait(.5)

	local tbofhats = {}
	for _,v in pairs(humanspin:GetAccessories()) do
		if not v:FindFirstChild("Handle") then continue end
		local keep = Instance.new("BodyPosition") 
		keep.Name = randomString()
		keep.Parent = v.Handle

		local spin = Instance.new("BodyAngularVelocity") 
		spin.Name = randomString() 
		spin.Parent = v.Handle
		
		local desny = v.Handle:FindFirstChildOfClass("Weld")
		if desny then desny:Destroy() end

		spin.AngularVelocity = Vector3.new(0, hatspinsp, 0)
		spin.MaxTorque = Vector3.new(0, hatspinsp * 2, 0)

		keep.P = 30000
		keep.D = 50

		table.insert(tbofhats, keep)
	end

	spinhats = RunService.Stepped:Connect(function()
		if not speaker.Character or not speaker.Character:FindFirstChild('Head') then return end
		for _, ke in pairs(tbofhats) do
			ke.Position = speaker.Character.Head.Position
		end
	end)
end)

addcmd('unhatspin',{'unspinhats'},function(args, speaker)
	if spinhats then
		spinhats:Disconnect()
		spinhats = nil
	end

	local humster = speaker.Character and speaker.Character:FindFirstChildOfClass('Humanoid')
	if not humster then return end

	for _,v in pairs(humster:GetAccessories()) do
		if not v:FindFirstChild("Handle") then continue end
		v.Parent = workspace
		for i,c in pairs(v.Handle:GetChildren()) do
			if c:IsA("BodyPosition") or c:IsA("BodyAngularVelocity") then
				c:Destroy()
			end
		end
		wait()
		v.Parent = speaker.Character
	end
end)

addcmd('clearhats',{'cleanhats'},function(args, speaker)
	if firetouchinterest then
		local hattercatter = speaker.Character
		if not hattercatter then return end

		local Human = hattercatter:FindFirstChildOfClass("Humanoid")
		if not Human then return end

		if not getRoot(hattercatter) then return end
		local Old = getRoot(hattercatter).CFrame
		local Hats = {}

		for _, child in ipairs(workspace:GetChildren()) do
			if child:IsA("Accessory") then
				table.insert(Hats, child)
			end
		end

		for _, accessory in ipairs(Human:GetAccessories()) do
			accessory:Destroy()
		end

		for i = 1, #Hats do
			repeat RunService.Heartbeat:Wait() until Hats[i]
			firetouchinterest(Hats[i].Handle,getRoot(hattercatter),0)
			repeat RunService.Heartbeat:Wait() until hattercatter:FindFirstChildOfClass("Accessory")
			hattercatter:FindFirstChildOfClass("Accessory"):Destroy()
			repeat RunService.Heartbeat:Wait() until not hattercatter:FindFirstChildOfClass("Accessory")
		end

		execCmd("reset")

		hattercatter = speaker.CharacterAdded:Wait()
		
		for i = 1,20 do 
			RunService.Heartbeat:Wait()
			local htroot = getRoot(hattercatter)
			if htroot then htroot.CFrame = Old end
		end
	else
		notify("Incompatible Exploit","Your exploit does not support this command (missing firetouchinterest)")
	end
end)

addcmd('split',{},function(args, speaker)
	if r15(speaker) then
		speaker.Character.UpperTorso.Waist:Destroy()
	else
		notify('R15 Required','This command requires the r15 rig type')
	end
end)

addcmd('nilchar',{},function(args, speaker)
	if speaker.Character ~= nil then
		speaker.Character.Parent = nil
	end
end)

addcmd('unnilchar',{'nonilchar'},function(args, speaker)
	if speaker.Character ~= nil then
		speaker.Character.Parent = workspace
	end
end)

addcmd('noroot',{'removeroot','rroot'},function(args, speaker)
	if speaker.Character ~= nil then
		local char = Players.LocalPlayer.Character
		char.Parent = nil
		char.Humanoid.RootPart:Destroy()
		char.Parent = workspace
	end
end)

addcmd('replaceroot',{'replacerootpart'},function(args, speaker)
	if speaker.Character ~= nil and getRoot(speaker.Character) then
		local Char = speaker.Character
		local OldParent = Char.Parent
		local HRP = Char and getRoot(Char)
		local OldPos = HRP.CFrame
		Char.Parent = game
		local HRP1 = HRP:Clone()
		HRP1.Parent = Char
		HRP = HRP:Destroy()
		HRP1.CFrame = OldPos
		Char.Parent = OldParent
	end
end)

addcmd('clearcharappearance',{'clearchar','clrchar'},function(args, speaker)
	speaker:ClearCharacterAppearance()
end)

addcmd('equiptools',{},function(args, speaker)
	for i,v in pairs(speaker:FindFirstChildOfClass("Backpack"):GetChildren()) do
		if v:IsA("Tool") or v:IsA("HopperBin") then
			v.Parent = speaker.Character
		end
	end
end)

addcmd('unequiptools',{},function(args, speaker)
	speaker.Character:FindFirstChildOfClass('Humanoid'):UnequipTools()
end)

local function GetHandleTools(p)
	p = p or Players.LocalPlayer
	local r = {}
	for _, v in ipairs(p.Character and p.Character:GetChildren() or {}) do
		if v.IsA(v, "BackpackItem") and v.FindFirstChild(v, "Handle") then
			r[#r + 1] = v
		end
	end
	for _, v in ipairs(p.Backpack:GetChildren()) do
		if v.IsA(v, "BackpackItem") and v.FindFirstChild(v, "Handle") then
			r[#r + 1] = v
		end
	end
	return r
end
addcmd('dupetools', {'clonetools'}, function(args, speaker)
	local LOOP_NUM = tonumber(args[1]) or 1
	local OrigPos = speaker.Character.Humanoid.RootPart.Position
	local Tools, TempPos = {}, Vector3.new(math.random(-2e5, 2e5), 2e5, math.random(-2e5, 2e5))
	for i = 1, LOOP_NUM do
		local Human = speaker.Character:WaitForChild("Humanoid")
		wait(.1, Human.Parent:MoveTo(TempPos))
		Human.RootPart.Anchored = speaker:ClearCharacterAppearance(wait(.1)) or true
		local t = GetHandleTools(speaker)
		while #t > 0 do
			for _, v in ipairs(t) do
				task.spawn(function()
					for _ = 1, 25 do
						v.Parent = speaker.Character
						v.Handle.Anchored = true
					end
					for _ = 1, 5 do
						v.Parent = workspace
					end
					table.insert(Tools, v.Handle)
				end)
			end
			t = GetHandleTools(speaker)
		end
		wait(.1)
		speaker.Character = speaker.Character:Destroy()
		speaker.CharacterAdded:Wait():WaitForChild("Humanoid").Parent:MoveTo(LOOP_NUM == i and OrigPos or TempPos, wait(.1))
		if i == LOOP_NUM or i % 5 == 0 then
			local HRP = speaker.Character.Humanoid.RootPart
			if type(firetouchinterest) == "function" then
				for _, v in ipairs(Tools) do
					v.Anchored = not firetouchinterest(v, HRP, 1, firetouchinterest(v, HRP, 0)) and false or false
				end
			else
				for _, v in ipairs(Tools) do
					task.spawn(function()
						local x = v.CanCollide
						v.CanCollide = false
						v.Anchored = false
						for _ = 1, 10 do
							v.CFrame = HRP.CFrame
							wait()
						end
						v.CanCollide = x
					end)
				end
			end
			wait(.1)
			Tools = {}
		end
		TempPos = TempPos + Vector3.new(10, math.random(-5, 5), 0)
	end
end)

addcmd('touchinterests', {'touchinterest', 'firetouchinterests', 'firetouchinterest'}, function(args, speaker)
	local Root = getRoot(speaker.Character) or speaker.Character:FindFirstChildWhichIsA("BasePart")

	if not firetouchinterest then
		notify("Incompatible Exploit", "Your exploit does not support this command (missing firetouchinterest)")
		return
	end

	local function Touch(x)
		x = x.FindFirstAncestorWhichIsA(x, "Part")
		if x then
			return task.spawn(function()
				firetouchinterest(x, Root, 1, wait() and firetouchinterest(x, Root, 0))
			end)
		end
		x.CFrame = Root.CFrame
	end

	if args[1] then
		local name = getstring(1, args):lower()
		print(name..' -name')
		for _, v in ipairs(workspace:GetDescendants()) do
			if v:IsA("TouchTransmitter") and v.Name:lower() == name or v.Parent.Name:lower() == name then
				Touch(v)
			end
		end
	else
		for _, v in ipairs(workspace:GetDescendants()) do
			if v.IsA(v, "TouchTransmitter") then
				Touch(v)
			end
		end
	end
end)

oldfbsets, isfbac = nil, false
addcmd('fullbright', {'fb', 'fullbrightness'}, function(args, speaker)
	if not isfbac then
		oldfbsets = {
			Brightness = Lighting.Brightness,
			ClockTime = Lighting.ClockTime,
			FogEnd = Lighting.FogEnd,
			GlobalShadows = Lighting.GlobalShadows,
			OutdoorAmbient = Lighting.OutdoorAmbient
		}
		isfbac = true
	end
	
	Lighting.Brightness = 2
	Lighting.ClockTime = 14
	Lighting.FogEnd = 100000
	Lighting.GlobalShadows = false
	Lighting.OutdoorAmbient = Color3.fromRGB(128, 128, 128)
end)

addcmd('loopfullbright',{'loopfb'},function(args, speaker)
	execCmd("fb")
	if brightLoop then
		brightLoop:Disconnect()
		brightLoop = nil
	end
	local function brightFunc()
		Lighting.Brightness = 2
		Lighting.ClockTime = 14
		Lighting.FogEnd = 100000
		Lighting.GlobalShadows = false
		Lighting.OutdoorAmbient = Color3.fromRGB(128, 128, 128)
	end

	brightLoop = RunService.RenderStepped:Connect(brightFunc)
end)

addcmd('unloopfullbright',{'unloopfb', 'unfb', 'unfullbright', 'unfullbrightness'},function(args, speaker)
	if brightLoop then
		brightLoop:Disconnect()
		brightLoop = nil
	end
    if isfbac and oldfbsets then		
		Lighting.Brightness = oldfbsets.Brightness
		Lighting.ClockTime = oldfbsets.ClockTime
		Lighting.FogEnd = oldfbsets.FogEnd
		Lighting.GlobalShadows = oldfbsets.GlobalShadows
		Lighting.OutdoorAmbient = oldfbsets.OutdoorAmbient
		
		isfbac = false
		oldfbsets = nil
	end
end)

orig_ambient, orig_outdoor_ambient = nil, nil
addcmd("ambient", {}, function(args, speaker)
	if not args[1] or not args[2] or not args[3] then return end

	if not orig_ambient then
		orig_ambient = Lighting.Ambient
		orig_outdoor_ambient = Lighting.OutdoorAmbient
	end

	local r = tonumber(args[1]) or 0
	local g = tonumber(args[2]) or 0
	local b = tonumber(args[3]) or 0

	local newcol = Color3.fromRGB(r, g, b)
	Lighting.Ambient = newcol
	Lighting.OutdoorAmbient = newcol
end)

addcmd("unambient", {}, function(args, speaker)
	if orig_ambient and orig_outdoor_ambient then
		Lighting.Ambient = orig_ambient
		Lighting.OutdoorAmbient = orig_outdoor_ambient

		orig_ambient = nil
		orig_outdoor_ambient = nil
	end
end)

addcmd('day',{},function(args, speaker)
	Lighting.ClockTime = 14
end)

addcmd('night',{},function(args, speaker)
	Lighting.ClockTime = 0
end)

addcmd('time',{},function(args, speaker)
	if not isNumber(args[1]) then return end
	Lighting.ClockTime = args[1]
end)

addcmd('nofog',{},function(args, speaker)
	Lighting.FogEnd = 100000
	for i,v in pairs(Lighting:GetDescendants()) do
		if v:IsA("Atmosphere") then
			v:Destroy()
		end
	end
end)

addcmd('brightness',{},function(args, speaker)
	Lighting.Brightness = args[1]
end)

daynightthread = nil
addcmd("dncycle", {"daynightcycle"}, function(args, speaker)
	execCmd("undncycle nonotify")

	local step = tonumber(args[1]) or 0.05
	local delay_time = tonumber(args[2]) or 0.05

	notify("Day/Night Cycle", "Started client day/night cycle.")

	daynightthread = task.spawn(function()
		while true do
			Lighting.ClockTime = (Lighting.ClockTime + step) % 24
			task.wait(delay_time)
		end
	end)
end)

addcmd("undncycle", {"stopdncycle"}, function(args, speaker)
	if not daynightthread then return end
	task.cancel(daynightthread)
	daynightthread = nil
	if args[1] ~= "nonotify" then
		notify("Day/Night Cycle", "Stopped day/night cycle.")
	end
end)

addcmd("globalshadows", {"gshadows"}, function(args, speaker)
    Lighting.GlobalShadows = true
end)

addcmd("unglobalshadows", {"ungshadows"}, function(args, speaker)
    Lighting.GlobalShadows = false
end)

origsettings = {abt = Lighting.Ambient, oabt = Lighting.OutdoorAmbient, brt = Lighting.Brightness, time = Lighting.ClockTime, fe = Lighting.FogEnd, fs = Lighting.FogStart, gs = Lighting.GlobalShadows}

addcmd('restorelighting',{'rlighting'},function(args, speaker)
	Lighting.Ambient = origsettings.abt
	Lighting.OutdoorAmbient = origsettings.oabt
	Lighting.Brightness = origsettings.brt
	Lighting.ClockTime = origsettings.time
	Lighting.FogEnd = origsettings.fe
	Lighting.FogStart = origsettings.fs
	Lighting.GlobalShadows = origsettings.gs
end)

addcmd('stun',{'platformstand'},function(args, speaker)
	speaker.Character:FindFirstChildWhichIsA('Humanoid').PlatformStand = true
end)

addcmd('unstun',{'nostun','unplatformstand','noplatformstand'},function(args, speaker)
	speaker.Character:FindFirstChildWhichIsA('Humanoid').PlatformStand = false
end)

addcmd('norotate',{'noautorotate'},function(args, speaker)
	speaker.Character:FindFirstChildWhichIsA('Humanoid').AutoRotate = false
end)

addcmd('unnorotate',{'autorotate'},function(args, speaker)
	speaker.Character:FindFirstChildWhichIsA('Humanoid').AutoRotate = true
end)

function state_change(st, endis, speaker)
	if not tonumber(st) then
		st = Enum.HumanoidStateType[st]
	end
	if speaker.Character and speaker.Character:FindFirstChildWhichIsA("Humanoid") then
		speaker.Character:FindFirstChildWhichIsA("Humanoid"):SetStateEnabled(st, endis)
	end
end

addcmd('enablestate',{},function(args, speaker)
	if args[1] then
		state_change(args[1], true, speaker)
	end
end)

addcmd('disablestate',{},function(args, speaker)
	if args[1] then
		state_change(args[1], false, speaker)
	end
end)

addcmd('drophats',{'drophat'},function(args, speaker)
	if speaker.Character then
		for _,v in pairs(speaker.Character:FindFirstChildOfClass('Humanoid'):GetAccessories()) do
			v.Parent = workspace
		end
	end
end)

addcmd('deletehats',{'nohats','rhats'},function(args, speaker)
	for i,v in next, speaker.Character:GetDescendants() do
		if v:IsA("Accessory") then
			for i,p in next, v:GetDescendants() do
				if p:IsA("Weld") then
					p:Destroy()
				end
			end
		end
	end
end)

addcmd('droptools',{'droptool'},function(args, speaker)
	for i,v in pairs(speaker.Backpack:GetChildren()) do
		if v:IsA("Tool") then
			v.Parent = speaker.Character
		end
	end
	wait()
	for i,v in pairs(speaker.Character:GetChildren()) do
		if v:IsA("Tool") then
			v.Parent = workspace
		end
	end
end)

addcmd('droppabletools',{},function(args, speaker)
	if speaker.Character then
		for _,obj in pairs(speaker.Character:GetChildren()) do
			if obj:IsA("Tool") then
				obj.CanBeDropped = true
			end
		end
	end
	if speaker:FindFirstChildOfClass("Backpack") then
		for _,obj in pairs(speaker:FindFirstChildOfClass("Backpack"):GetChildren()) do
			if obj:IsA("Tool") then
				obj.CanBeDropped = true
			end
		end
	end
end)

local currentToolSize = ""
local currentGripPos = ""
addcmd('reach',{},function(args, speaker)
	execCmd('unreach')
	wait()
	for i,v in pairs(speaker.Character:GetDescendants()) do
		if v:IsA("Tool") then
			if args[1] then
				currentToolSize = v.Handle.Size
				currentGripPos = v.GripPos
				local a = Instance.new("SelectionBox")
				a.Name = "SelectionBoxCreated"
				a.Parent = v.Handle
				a.Adornee = v.Handle
				v.Handle.Massless = true
				v.Handle.Size = Vector3.new(0.5,0.5,args[1])
				v.GripPos = Vector3.new(0,0,0)
				speaker.Character:FindFirstChildOfClass('Humanoid'):UnequipTools()
			else
				currentToolSize = v.Handle.Size
				currentGripPos = v.GripPos
				local a = Instance.new("SelectionBox")
				a.Name = "SelectionBoxCreated"
				a.Parent = v.Handle
				a.Adornee = v.Handle
				v.Handle.Massless = true
				v.Handle.Size = Vector3.new(0.5,0.5,60)
				v.GripPos = Vector3.new(0,0,0)
				speaker.Character:FindFirstChildOfClass('Humanoid'):UnequipTools()
			end
		end
	end
end)

addcmd("boxreach", {}, function(args, speaker)
	execCmd("unreach")
	wait()
	for i, v in pairs(speaker.Character:GetDescendants()) do
		if v:IsA("Tool") then
			local size = tonumber(args[1]) or 60
			currentToolSize = v.Handle.Size
			currentGripPos = v.GripPos
			local a = Instance.new("SelectionBox")
			a.Name = "SelectionBoxCreated"
			a.Parent = v.Handle
			a.Adornee = v.Handle
			v.Handle.Massless = true
			v.Handle.Size = Vector3.new(size, size, size)
			v.GripPos = Vector3.new(0, 0, 0)
			speaker.Character:FindFirstChildOfClass("Humanoid"):UnequipTools()
		end
	end
end)

addcmd('unreach',{'noreach','unboxreach'},function(args, speaker)
	for i,v in pairs(speaker.Character:GetDescendants()) do
		if v:IsA("Tool") then
			v.Handle.Size = currentToolSize
			v.GripPos = currentGripPos
			v.Handle.SelectionBoxCreated:Destroy()
		end
	end
end)

addcmd('grippos',{},function(args, speaker)
	for i,v in pairs(speaker.Character:GetDescendants()) do
		if v:IsA("Tool") then
			v.Parent = speaker:FindFirstChildOfClass("Backpack")
			v.GripPos = Vector3.new(args[1],args[2],args[3])
			v.Parent = speaker.Character
		end
	end
end)

addcmd('usetools', {}, function(args, speaker)
	local Backpack = speaker:FindFirstChildOfClass("Backpack")
	local amount = tonumber(args[1]) or 1
	local delay_ = tonumber(args[2]) or false
	for _, v in ipairs(Backpack:GetChildren()) do
		v.Parent = speaker.Character
		task.spawn(function()
			for _ = 1, amount do
				v:Activate()
				if delay_ then
					wait(delay_)
				end
			end
			v.Parent = Backpack
		end)
	end
end)

addcmd("logs", {}, function(args, speaker)
	logsEnabled = true
	jLogsEnabled = true
	Toggle.Text = "Enabled"
	Toggle_2.Text = "Enabled"
	logs:TweenPosition(UDim2.new(0, 0, 1, -265), "InOut", "Quart", 0.3, true, nil)
end)

addcmd("chatlogs", {"clogs"}, function(args, speaker)
	logsEnabled = true
	join.Visible = false
	chat.Visible = true
	table.remove(shade3, table.find(shade3, selectChat))
	table.remove(shade2, table.find(shade2, selectJoin))
	table.insert(shade2, selectChat)
	table.insert(shade3, selectJoin)
	selectJoin.BackgroundColor3 = currentShade3
	selectChat.BackgroundColor3 = currentShade2
	Toggle.Text = "Enabled"
	logs:TweenPosition(UDim2.new(0, 0, 1, -265), "InOut", "Quart", 0.3, true, nil)
end)

addcmd("joinlogs", {"jlogs"}, function(args, speaker)
	jLogsEnabled = true
	chat.Visible = false
	join.Visible = true	
	table.remove(shade3, table.find(shade3, selectJoin))
	table.remove(shade2, table.find(shade2, selectChat))
	table.insert(shade2, selectJoin)
	table.insert(shade3, selectChat)
	selectChat.BackgroundColor3 = currentShade3
	selectJoin.BackgroundColor3 = currentShade2
	Toggle_2.Text = "Enabled"
	logs:TweenPosition(UDim2.new(0, 0, 1, -265), "InOut", "Quart", 0.3, true, nil)
end)

addcmd("chatlogswebhook", {"logswebhook"}, function(args, speaker)
	if not httprequest then
		return notify("Incompatible Exploit", "Your exploit does not support this command (missing request)")
	end
	logsWebhook = args[1] or nil
	updatesaves()
end)

flinging = false
addcmd('fling',{},function(args, speaker)
	flinging = false
	for _, child in next, speaker.Character:GetDescendants() do
		if child:IsA("BasePart") then
			child.CustomPhysicalProperties = PhysicalProperties.new(100, 0.3, 0.5)
		end
	end
	execCmd('noclip nonotify')
	task.wait(.1)
	local bambam = Instance.new("BodyAngularVelocity")
	bambam.Name = randomString()
	bambam.Parent = getRoot(speaker.Character)
	bambam.AngularVelocity = Vector3.new(0,99999,0)
	bambam.MaxTorque = Vector3.new(0,math.huge,0)
	bambam.P = math.huge
	for i, v in next, speaker.Character:GetChildren() do
		if v:IsA("BasePart") then
			v.Massless = true
			v.Velocity = Vector3.zero
		end
	end
	flinging = true
	flingDied = speaker.Character:FindFirstChildOfClass('Humanoid').Died:Connect(function()
		execCmd('unfling')
	end)
	repeat
		bambam.AngularVelocity = Vector3.new(0,99999,0)
		task.wait(.2)
		bambam.AngularVelocity = Vector3.new(0,0,0)
		task.wait(.1)
	until flinging == false
end)

addcmd('unfling',{'nofling'},function(args, speaker)
	execCmd('clip nonotify')
	if flingDied then flingDied:Disconnect() end
	flinging = false
	task.wait(.1)
	local speakerChar = speaker.Character
	if not speakerChar or not getRoot(speakerChar) then return end
	for _, v in next, speakerChar:GetDescendants() do
		if v:IsA("BasePart") then
			v.CustomPhysicalProperties = PhysicalProperties.new(0.7, 0.3, 0.5)
			v.Massless = false
			v.Velocity = Vector3.zero
		elseif v:IsA("BodyAngularVelocity") then
			v:Destroy()
		end
	end
end)

addcmd('togglefling',{},function(args, speaker)
	if flinging then
		execCmd('unfling')
	else
		execCmd('fling')
	end
end)

addcmd("flyfling", {}, function(args, speaker)
	execCmd("unvehiclefly\\unwalkfling")
	task.wait()
	vehicleflyspeed = tonumber(args[1]) or vehicleflyspeed
	execCmd("vehiclefly\\walkfling")
end)

addcmd("unflyfling", {}, function(args, speaker)
	execCmd("unvehiclefly\\unwalkfling\\breakvelocity")
end)

addcmd("toggleflyfling", {}, function(args, speaker)
	execCmd(flinging and "unflyfling" or "flyfling")
end)

walkflinging = false
addcmd("walkfling", {}, function(args, speaker)
	execCmd("unwalkfling")
	local humanoid = speaker.Character:FindFirstChildWhichIsA("Humanoid")
	if humanoid then
		humanoid.Died:Connect(function()
			execCmd("unwalkfling")
		end)
	end

	execCmd("noclip nonotify")
	walkflinging = true
	repeat RunService.Heartbeat:Wait()
		local character = speaker.Character
		local root = getRoot(character)
		local vel, movel = nil, 0.1

		while not (character and character.Parent and root and root.Parent) do
			RunService.Heartbeat:Wait()
			character = speaker.Character
			root = getRoot(character)
		end

		vel = root.Velocity
		root.Velocity = vel * 10000 + Vector3.new(0, 10000, 0)

		RunService.RenderStepped:Wait()
		if character and character.Parent and root and root.Parent then
			root.Velocity = vel
		end

		RunService.Stepped:Wait()
		if character and character.Parent and root and root.Parent then
			root.Velocity = vel + Vector3.new(0, movel, 0)
			movel = movel * -1
		end
	until walkflinging == false
end)

addcmd("unwalkfling", {"nowalkfling"}, function(args, speaker)
	walkflinging = false
	execCmd("unnoclip nonotify")
end)

addcmd("togglewalkfling", {}, function(args, speaker)
	execCmd(walkflinging and "unwalkfling" or "walkfling")
end)

addcmd('invisfling',{},function(args, speaker)
	local ch = speaker.Character
	ch:FindFirstChildWhichIsA("Humanoid"):SetStateEnabled(Enum.HumanoidStateType.Dead, false)
	local prt=Instance.new("Model")
	prt.Parent = speaker.Character
	local z1 = Instance.new("Part")
	z1.Name="Torso"
	z1.CanCollide = false
	z1.Anchored = true
	local z2 = Instance.new("Part")
	z2.Name="Head"
	z2.Parent = prt
	z2.Anchored = true
	z2.CanCollide = false
	local z3 =Instance.new("Humanoid")
	z3.Name="Humanoid"
	z3.Parent = prt
	z1.Position = Vector3.new(0,9999,0)
	speaker.Character=prt
	wait(3)
	speaker.Character=ch
	wait(3)
	local Hum = Instance.new("Humanoid")
	z2:Clone()
	Hum.Parent = speaker.Character
	local root =  getRoot(speaker.Character)
	for i,v in pairs(speaker.Character:GetChildren()) do
		if v ~= root and  v.Name ~= "Humanoid" then
			v:Destroy()
		end
	end
	root.Transparency = 0
	root.Color = Color3.new(1, 1, 1)
	local invisflingStepped
	invisflingStepped = RunService.Stepped:Connect(function()
		if speaker.Character and getRoot(speaker.Character) then
			getRoot(speaker.Character).CanCollide = false
		else
			invisflingStepped:Disconnect()
		end
	end)
	sFLY()
	workspace.CurrentCamera.CameraSubject = root
	local bambam = Instance.new("BodyThrust")
	bambam.Parent = getRoot(speaker.Character)
	bambam.Force = Vector3.new(99999,99999*10,99999)
	bambam.Location = getRoot(speaker.Character).Position
end)

addcmd("clickfor", {}, function(args, speaker)
	clickFor = true
end)

addcmd("unclickfor", {}, function(args, speaker)
	clickFor = false
end)

addcmd("clicktype", {}, function(args, speaker)
	clickType = args[1] and args[1]:lower() or "bang"
	return "Assigned as " .. clickType
end)

addcmd("antifling", {}, function(args, speaker)
	if antifling then
		antifling:Disconnect()
		antifling = nil
	end
	antifling = RunService.Stepped:Connect(function()
		for _, player in pairs(Players:GetPlayers()) do
			if player ~= speaker and player.Character then
				for _, v in pairs(player.Character:GetDescendants()) do
					if v:IsA("BasePart") then
						v.CanCollide = false
					end
				end
			end
		end
	end)
end)

addcmd("unantifling", {}, function(args, speaker)
	if antifling then
		antifling:Disconnect()
		antifling = nil
	end
end)

addcmd("toggleantifling", {}, function(args, speaker)
	execCmd(antifling and "unantifling" or "antifling")
end)

addcmd("handlekill", {"hkill"}, function(args, speaker)
	if not firetouchinterest then
		return notify("Incompatible Exploit", "Your exploit does not support this command (missing firetouchinterest)")
	end
	local tool = speaker.Character:FindFirstChildWhichIsA("Tool")
	local handle = tool and tool:FindFirstChild("Handle")
	if not handle then
		return notify("Handle Kill", "You need to hold a \"Tool\" that does damage on touch. For example a common Sword tool.")
	end
	local range = tonumber(args[2]) or math.huge
	if range ~= math.huge then notify("Handle Kill", ("Started!\nRadius: %s"):format(tostring(range):upper())) end

	local totlplrs = getPlayer(args[1], speaker)
	while true do
		task.wait()
		if not speaker.Character or tool.Parent ~= speaker.Character then break end

		for _, plr in pairs(totlplrs) do
			local isrealplr = plr and Players:FindFirstChild(plr)
			if isrealplr and isrealplr ~= speaker and isrealplr.Character then
				local hum = isrealplr.Character:FindFirstChildWhichIsA("Humanoid")
				local root = hum and getRoot(isrealplr.Character)

				if root and hum.Health > 0 and hum:GetState() ~= Enum.HumanoidStateType.Dead and speaker:DistanceFromCharacter(root.Position) <= range then
					firetouchinterest(handle, root, 1)
					firetouchinterest(handle, root, 0)
				end
			end
		end
	end

	notify("Handle Kill", "Stopped!")
end)

tpwalkStack = 0
addcmd("teleportwalk", {"tpwalk"}, function(args, speaker)
    pcall(function() tpwalking:Disconnect() end)

    local character = speaker.Character
    local humanoid = character and character:FindFirstChildWhichIsA("Humanoid")
    local speed = (args[1] and isNumber(args[1])) and tonumber(args[1]) or 1

    if parseBoolean(args[2]) then
        tpwalkStack = tpwalkStack + speed
    end

    tpwalking = RunService.Heartbeat:Connect(function(delta)
        if not (character and humanoid and humanoid.Parent) then
            tpwalking:Disconnect()
            return
        end

        if humanoid.MoveDirection.Magnitude > 0 then
            character:TranslateBy(humanoid.MoveDirection * (speed + tpwalkStack) * delta * 10)
        end
    end)
end)

addcmd("unteleportwalk", {"untpwalk"}, function(args, speaker)
    tpwalkStack = 0
    tpwalking:Disconnect()
end)

local infinitypathtool
addcmd('infpathtools',{},function(args,speaker)
    if tools(speaker) then
        execCmd("uninfpathtools")

        local theta = 0

        local function calculateLemniscate(theta)
            local x = math.cos(theta) / (.5 + math.sin(theta)^2)
            local z = math.cos(theta) * math.sin(theta) / (.5 + math.sin(theta)^2)
            return x, z
        end

        infinitypathtool = RunService.Heartbeat:Connect(function()
			if not speaker.Character or not speaker:FindFirstChildOfClass("Backpack") then return end
            for i, v in pairs(speaker.Character:GetChildren()) do
                if v:IsA("Tool") then
                    theta = theta + 0.02

                    local X, Z = calculateLemniscate(theta)

                    v.Grip = CFrame.new(X, Z, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1)
                    v.Parent = speaker.Backpack
                    v.Parent = speaker.Character
                end
            end
        end)
    else
        notify('Tool Required', 'You need to have an item in your inventory to use this command')
    end
end)

addcmd('uninfpathtools',{},function(args,speaker)
	if infinitypathtool then
    	infinitypathtool:Disconnect()
    	infinitypathtool = nil
	end
end)

addcmd('spin',{},function(args, speaker)
	local spinSpeed = 20
	if args[1] and isNumber(args[1]) then
		spinSpeed = args[1]
	end
	for i,v in pairs(getRoot(speaker.Character):GetChildren()) do
		if v.Name == "Spinning" then
			v:Destroy()
		end
	end
	local Spin = Instance.new("BodyAngularVelocity")
	Spin.Name = "Spinning"
	Spin.Parent = getRoot(speaker.Character)
	Spin.MaxTorque = Vector3.new(0, math.huge, 0)
	Spin.AngularVelocity = Vector3.new(0,spinSpeed,0)
end)

addcmd('unspin',{},function(args, speaker)
	for i,v in pairs(getRoot(speaker.Character):GetChildren()) do
		if v.Name == "Spinning" then
			v:Destroy()
		end
	end
end)

xrayEnabled = false
function xray()
	for _, v in pairs(workspace:GetDescendants()) do
		if v:IsA("BasePart") and not v.Parent:FindFirstChildWhichIsA("Humanoid") and not v.Parent.Parent:FindFirstChildWhichIsA("Humanoid") then
			v.LocalTransparencyModifier = xrayEnabled and 0.5 or 0
		end
	end
end

addcmd("xray", {}, function(args, speaker)
	xrayEnabled = true
	xray()
end)

addcmd("unxray", {"noxray"}, function(args, speaker)
	xrayEnabled = false
	xray()
end)

addcmd("togglexray", {}, function(args, speaker)
	xrayEnabled = not xrayEnabled
	xray()
end)

addcmd("loopxray", {}, function(args, speaker)
	pcall(function() xrayLoop:Disconnect() end)
	xrayLoop = RunService.RenderStepped:Connect(function()
		xrayEnabled = true
		xray()
	end)
end)

addcmd("unloopxray", {}, function(args, speaker)
	pcall(function() xrayLoop:Disconnect() end)
	xrayEnabled = false
	xray()
end)

local walltpTouch = nil
addcmd('walltp',{},function(args, speaker)
	local torso
	if r15(speaker) then
		torso = speaker.Character.UpperTorso
	else
		torso = speaker.Character.Torso
	end
	local function touchedFunc(hit)
		local Root = getRoot(speaker.Character)
		if hit:IsA("BasePart") and hit.Position.Y > Root.Position.Y - speaker.Character:FindFirstChildOfClass('Humanoid').HipHeight then
			local hitP = getRoot(hit.Parent)
			if hitP ~= nil then
				Root.CFrame = hit.CFrame * CFrame.new(Root.CFrame.LookVector.X,hitP.Size.Z/2 + speaker.Character:FindFirstChildOfClass('Humanoid').HipHeight,Root.CFrame.LookVector.Z)
			elseif hitP == nil then
				Root.CFrame = hit.CFrame * CFrame.new(Root.CFrame.LookVector.X,hit.Size.Y/2 + speaker.Character:FindFirstChildOfClass('Humanoid').HipHeight,Root.CFrame.LookVector.Z)
			end
		end
	end
	walltpTouch = torso.Touched:Connect(touchedFunc)
end)

addcmd('unwalltp',{'nowalltp'},function(args, speaker)
	if walltpTouch then
		walltpTouch:Disconnect()
	end
end)

autoclicking = false
addcmd('autoclick',{},function(args, speaker)
	if mouse1press and mouse1release then
		execCmd('unautoclick')
		wait()
		local clickDelay = 0.1
		local releaseDelay = 0.1
		if args[1] and isNumber(args[1]) then clickDelay = args[1] end
		if args[2] and isNumber(args[2]) then releaseDelay = args[2] end
		autoclicking = true
		cancelAutoClick = UserInputService.InputBegan:Connect(function(input, gameProcessedEvent)
			if not gameProcessedEvent then
				if (input.KeyCode == Enum.KeyCode.Backspace and UserInputService:IsKeyDown(Enum.KeyCode.Equals)) or (input.KeyCode == Enum.KeyCode.Equals and UserInputService:IsKeyDown(Enum.KeyCode.Backspace)) then
					autoclicking = false
					cancelAutoClick:Disconnect()
				end
			end
		end)
		notify('Auto Clicker',"Press [backspace] and [=] at the same time to stop")
		repeat wait(clickDelay)
			mouse1press()
			wait(releaseDelay)
			mouse1release()
		until autoclicking == false
	else
		notify('Auto Clicker',"Your exploit doesn't have the ability to use the autoclick")
	end
end)

addcmd('unautoclick',{'noautoclick'},function(args, speaker)
	autoclicking = false
	if cancelAutoClick then cancelAutoClick:Disconnect() end
end)

addcmd('mousesensitivity',{'ms'},function(args, speaker)
	UserInputService.MouseDeltaSensitivity = args[1]
end)

local nameBox = nil
local nbSelection = nil
addcmd('hovername',{},function(args, speaker)
	execCmd('unhovername')
	wait()
	nameBox = Instance.new("TextLabel")
	nameBox.Name = randomString()
	nameBox.Parent = ScaledHolder
	nameBox.BackgroundTransparency = 1
	nameBox.Size = UDim2.new(0,200,0,30)
	nameBox.Font = Enum.Font.Code
	nameBox.TextSize = 16
	nameBox.Text = ""
	nameBox.TextColor3 = Color3.new(1, 1, 1)
	nameBox.TextStrokeTransparency = 0
	nameBox.TextXAlignment = Enum.TextXAlignment.Left
	nameBox.ZIndex = 10
	nbSelection = Instance.new('SelectionBox')
	nbSelection.Name = randomString()
	nbSelection.LineThickness = 0.03
	nbSelection.Color3 = Color3.new(1, 1, 1)
	local function updateNameBox()
		local t
		local target = IYMouse.Target

		if target then
			local humanoid = target.Parent:FindFirstChildOfClass("Humanoid") or target.Parent.Parent:FindFirstChildOfClass("Humanoid")
			if humanoid then
				t = humanoid.Parent
			end
		end

		if t ~= nil then
			local x = IYMouse.X
			local y = IYMouse.Y
			local xP
			local yP
			if IYMouse.X > 200 then
				xP = x - 205
				nameBox.TextXAlignment = Enum.TextXAlignment.Right
			else
				xP = x + 25
				nameBox.TextXAlignment = Enum.TextXAlignment.Left
			end
			nameBox.Position = UDim2.new(0, xP, 0, y)
			nameBox.Text = t.Name
			nameBox.Visible = true
			nbSelection.Parent = t
			nbSelection.Adornee = t
		else
			nameBox.Visible = false
			nbSelection.Parent = nil
			nbSelection.Adornee = nil
		end
	end
	nbUpdateFunc = IYMouse.Move:Connect(updateNameBox)
end)

addcmd('unhovername',{'nohovername'},function(args, speaker)
	if nbUpdateFunc then
		nbUpdateFunc:Disconnect()
		nameBox:Destroy()
		nbSelection:Destroy()
	end
end)

addcmd('headsize',{},function(args, speaker)
	local players = getPlayer(args[1], speaker)
	for i,v in pairs(players) do
		if Players[v] ~= speaker and Players[v].Character:FindFirstChild('Head') then
			local sizeArg = tonumber(args[2])
			local Size = Vector3.new(sizeArg,sizeArg,sizeArg)
			local Head = Players[v].Character:FindFirstChild('Head')
			if Head:IsA("BasePart") then
				Head.CanCollide = false
				if not args[2] or sizeArg == 1 then
					Head.Size = Vector3.new(2,1,1)
				else
					Head.Size = Size
				end
			end
		end
	end
end)

addcmd('hitbox',{},function(args, speaker)
	local players = getPlayer(args[1], speaker)
	local transparency = args[3] and tonumber(args[3]) or 0.4
	for i,v in pairs(players) do
		if Players[v] ~= speaker and getRoot(Players[v].Character) then
			local sizeArg = tonumber(args[2])
			local Size = Vector3.new(sizeArg,sizeArg,sizeArg)
			local Root = getRoot(Players[v].Character)
			if Root:IsA("BasePart") then
				Root.CanCollide = false
				if not args[2] or sizeArg == 1 then
					Root.Size = Vector3.new(2,1,1)
					Root.Transparency = transparency
				else
					Root.Size = Size
					Root.Transparency = transparency
				end
			end
		end
	end
end)

addcmd("hitboxes", {}, function(args, speaker)
    settings():GetService("RenderSettings").ShowBoundingBoxes = true
end)

addcmd("unhitboxes", {}, function(args, speaker)
    settings():GetService("RenderSettings").ShowBoundingBoxes = false
end)

addcmd('stareat',{'stare'},function(args, speaker)
	local players = getPlayer(args[1], speaker)
	for i,v in pairs(players) do
		if stareLoop then
			stareLoop:Disconnect()
		end
		if not getRoot(Players.LocalPlayer.Character) and getRoot(Players[v].Character) then return end
		local function stareFunc()
			if Players.LocalPlayer.Character.PrimaryPart and Players:FindFirstChild(v) and Players[v].Character ~= nil and getRoot(Players[v].Character) then
				local chrPos=Players.LocalPlayer.Character.PrimaryPart.Position
				local tPos=getRoot(Players[v].Character).Position
				local modTPos=Vector3.new(tPos.X,chrPos.Y,tPos.Z)
				local newCF=CFrame.new(chrPos,modTPos)
				Players.LocalPlayer.Character:SetPrimaryPartCFrame(newCF)
			elseif not Players:FindFirstChild(v) then
				stareLoop:Disconnect()
			end
		end

		stareLoop = RunService.RenderStepped:Connect(stareFunc)
	end
end)

addcmd('unstareat',{'unstare','nostare','nostareat'},function(args, speaker)
	if stareLoop then
		stareLoop:Disconnect()
	end
end)

RolewatchData = {Group = 0, Role = "", Leave = false}
RolewatchConnection = Players.PlayerAdded:Connect(function(player)
	if RolewatchData.Group == 0 then return end
	if player:IsInGroup(RolewatchData.Group) then
		if tostring(player:GetRoleInGroup(RolewatchData.Group)):lower() == RolewatchData.Role:lower() then
			if RolewatchData.Leave == true then
				Players.LocalPlayer:Kick("\n\nRolewatch\nPlayer \"" .. tostring(player.Name) .. "\" has joined with the Role \"" .. RolewatchData.Role .. "\"\n")
			else
				notify("Rolewatch", "Player \"" .. tostring(player.Name) .. "\" has joined with the Role \"" .. RolewatchData.Role .. "\"")
			end
		end
	end
end)

addcmd("rolewatch", {}, function(args, speaker)
	local groupId = tonumber(args[1] or 0)
	local roleName = args[2] and tostring(getstring(2, args))
	if groupId and roleName then
		RolewatchData.Group = groupId
		RolewatchData.Role = roleName
		notify("Rolewatch", "Watching Group ID \"" .. tostring(groupId) .. "\" for Role \"" .. roleName .. "\"")
	end
end)

addcmd("rolewatchstop", {}, function(args, speaker)
	RolewatchData.Group = 0
	RolewatchData.Role = ""
	RolewatchData.Leave = false
	notify("Rolewatch", "Disabled")
end)

addcmd("rolewatchleave", {"unrolewatch"}, function(args, speaker)
	RolewatchData.Leave = not RolewatchData.Leave
	notify("Rolewatch", RolewatchData.Leave and "Leave has been Enabled" or "Leave has been Disabled")
end)

staffRoles = {"mod", "admin", "staff", "dev", "founder", "owner", "supervis", "manager", "management", "executive", "president", "chairman", "chairwoman", "chairperson", "director"}

getStaffRole = function(player)
	local playerRole = player:GetRoleInGroup(game.CreatorId)
	local result = {Role = playerRole, Staff = false}
	if player:IsInGroup(1200769) then
		result.Role = "Roblox Employee"
		result.Staff = true
	end
	for _, role in pairs(staffRoles) do
		if string.find(string.lower(playerRole), role) then
			result.Staff = true
		end
	end
	return result
end

addcmd("staffwatch", {}, function(args, speaker)
	if staffwatchjoin then
		staffwatchjoin:Disconnect()
	end
	if game.CreatorType == Enum.CreatorType.Group then
		local found = {}
		staffwatchjoin = Players.PlayerAdded:Connect(function(player)
			local result = getStaffRole(player)
			if result.Staff then
				notify("Staffwatch", formatUsername(player) .. " is a " .. result.Role)
			end
		end)
		for _, player in pairs(Players:GetPlayers()) do
			local result = getStaffRole(player)
			if result.Staff then
				table.insert(found, formatUsername(player) .. " is a " .. result.Role)
			end
		end
		if #found > 0 then
			notify("Staffwatch", table.concat(found, ",\n"))
		else
			notify("Staffwatch", "Enabled")
		end
	else
		notify("Staffwatch", "Game is not owned by a Group")
	end
end)

addcmd("unstaffwatch", {}, function(args, speaker)
	if staffwatchjoin then
		staffwatchjoin:Disconnect()
	end
	notify("Staffwatch", "Disabled")
end)

local function playerGroups()
    local players = Players:GetPlayers()
    local graph = {}
    local seen = {}
    local groups = {}

    for _, p in ipairs(players) do
        graph[p] = {}
    end

    for i = 1, #players do
        for j = i + 1, #players do
            local p1 = players[i]
            local p2 = players[j]

            local success, result = pcall(function()
                return p1:IsFriendsWithAsync(p2.UserId)
            end)

            if success and result then
                table.insert(graph[p1], p2)
                table.insert(graph[p2], p1)
            end
        end
    end

    local function dfs(player, group)
        seen[player] = true
        table.insert(group, player)

        for _, possible in ipairs(graph[player]) do
            if not seen[possible] then
                dfs(possible, group)
            end
        end
    end

    for _, p in ipairs(players) do
        if not seen[p] then
            local group = {}
            dfs(p, group)
            table.insert(groups, group)
        end
    end

    return groups
end

addcmd("findfriendgroups", {}, function(args, speaker)
    notify("Checking Players", "This might take a while (slow function)")

    local groups = playerGroups()
    local playerList = StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType.PlayerList)

    local result = ""
    local index = 1
    local found = 0

    for _, group in ipairs(groups) do
        if #group == 1 then continue end
        local names = {}
        for _, player in ipairs(group) do
            table.insert(names, playerList and player.DisplayName or player.Name)
        end
        result = result .. index .. ". " .. table.concat(names, ", ") .. "\n"
        index = index + 1
        found = found + 1
    end

    createPopup("Friend Groups", found == 0 and "None" or result)
end)

addcmd('removeterrain',{'rterrain','noterrain'},function(args, speaker)
	workspace:FindFirstChildOfClass('Terrain'):Clear()
end)

addcmd('clearnilinstances',{'nonilinstances','cni'},function(args, speaker)
	if getnilinstances then
		for i,v in pairs(getnilinstances()) do
			v:Destroy()
		end
	else
		notify('Incompatible Exploit','Your exploit does not support this command (missing getnilinstances)')
	end
end)

addcmd('destroyheight',{'dh'},function(args, speaker)
	local dh = args[1] or -500
	if isNumber(dh) then
		workspace.FallenPartsDestroyHeight = dh
	end
end)

OrgDestroyHeight = workspace.FallenPartsDestroyHeight
addcmd("antivoid", {}, function(args, speaker)
	execCmd("unantivoid nonotify")
	task.wait()
	antivoidloop = RunService.Stepped:Connect(function()
		local root = getRoot(speaker.Character)
		if root and root.Position.Y <= OrgDestroyHeight + 25 then
			root.Velocity = root.Velocity + Vector3.new(0, 250, 0)
		end
	end)
	if args[1] ~= "nonotify" then notify("antivoid", "Enabled") end
end)

addcmd("unantivoid", {"noantivoid"}, function(args, speaker)
	pcall(function() antivoidloop:Disconnect() end)
	antivoidloop = nil
	if args[1] ~= "nonotify" then notify("antivoid", "Disabled") end
end)

antivoidWasEnabled = false
addcmd("fakeout", {}, function(args, speaker)
	local root = getRoot(speaker.Character)
	local oldpos = root.CFrame
	if antivoidloop then
		execCmd("unantivoid nonotify")
		antivoidWasEnabled = true
	end
	workspace.FallenPartsDestroyHeight = 0/1/0
	root.CFrame = CFrame.new(Vector3.new(0, OrgDestroyHeight - 25, 0))
	task.wait(1)
	root.CFrame = oldpos
	workspace.FallenPartsDestroyHeight = OrgDestroyHeight
	if antivoidWasEnabled then
		execCmd("antivoid nonotify")
		antivoidWasEnabled = false
	end
end)

function tripov(speaker, tri, state)
	local humanoid = speaker.Character and speaker.Character:FindFirstChildWhichIsA("Humanoid")
	local root = speaker.Character and getRoot(speaker.Character)
	if not humanoid or not root then return end
	if not state then
		humanoid:ChangeState(Enum.HumanoidStateType.FallingDown)
		root.AssemblyLinearVelocity = root.CFrame.LookVector * tri
	else
		humanoid.PlatformStand = true
		root.AssemblyLinearVelocity = root.CFrame.LookVector * tri
		root.AssemblyAngularVelocity = Vector3.new(0, 0, 4)
		
		task.delay(1.5, function()
			if humanoid and humanoid.Parent then humanoid.PlatformStand = false end
		end)
	end
end

addcmd("trip", {}, function(args, speaker)
	local tripster = tonumber(args[1]) or 30
	local volatile = parseBoolean(args[2]) or false
	if isNumber(tripster) then
		tripov(speaker, tripster, volatile)
	end
end)

addcmd("removeads", {"adblock"}, function(args, speaker)
	while wait() do
		pcall(function()
			for i, v in pairs(workspace:GetDescendants()) do
				if v:IsA("PackageLink") then
					if v.Parent:FindFirstChild("ADpart") then
						v.Parent:Destroy()
					end
					if v.Parent:FindFirstChild("AdGuiAdornee") then
						v.Parent.Parent:Destroy()
					end
				end
			end
		end)
	end
end)

addcmd("scare", {"spook"}, function(args, speaker)
	local players = getPlayer(args[1], speaker)
	local oldpos = nil

	for _, v in pairs(players) do
		local root = speaker.Character and getRoot(speaker.Character)
		local target = Players[v]
		local targetRoot = target and target.Character and getRoot(target.Character)

		if root and targetRoot and target ~= speaker then
			oldpos = root.CFrame
			root.CFrame = targetRoot.CFrame + targetRoot.CFrame.LookVector * 2
			root.CFrame = CFrame.new(root.Position, targetRoot.Position)
			task.wait(0.5)
			root.CFrame = oldpos
		end
	end
end)

addcmd("alignmentkeys", {}, function(args, speaker)
	alignmentKeys = UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if gameProcessed then return end
		if input.KeyCode == Enum.KeyCode.Comma then workspace.CurrentCamera:PanUnits(-1) end
		if input.KeyCode == Enum.KeyCode.Period then workspace.CurrentCamera:PanUnits(1) end
	end)
	alignmentKeysEmotes = StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType.EmotesMenu)
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.EmotesMenu, false)
end)

addcmd("unalignmentkeys", {"noalignmentkeys"}, function(args, speaker)
	if type(alignmentKeysEmotes) == "boolean" then
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.EmotesMenu, alignmentKeysEmotes)
	end
	alignmentKeys:Disconnect()
end)

addcmd("ctrllock", {}, function(args, speaker)
	local mouseLockController = speaker.PlayerScripts:WaitForChild("PlayerModule"):WaitForChild("CameraModule"):WaitForChild("MouseLockController")
	local boundKeys = mouseLockController:FindFirstChild("BoundKeys")

	if boundKeys then
		boundKeys.Value = "LeftControl"
	else
		boundKeys = Instance.new("StringValue")
		boundKeys.Name = "BoundKeys"
		boundKeys.Value = "LeftControl"
		boundKeys.Parent = mouseLockController
	end
end)

addcmd("unctrllock", {}, function(args, speaker)
	local mouseLockController = speaker.PlayerScripts:WaitForChild("PlayerModule"):WaitForChild("CameraModule"):WaitForChild("MouseLockController")
	local boundKeys = mouseLockController:FindFirstChild("BoundKeys")

	if boundKeys then
		boundKeys.Value = "LeftShift"
	else
		boundKeys = Instance.new("StringValue")
		boundKeys.Name = "BoundKeys"
		boundKeys.Value = "LeftShift"
		boundKeys.Parent = mouseLockController
	end
end)

addcmd("listento", {}, function(args, speaker)
	execCmd("unlistento")
	if not args[1] then return end

	local player = Players:FindFirstChild(getPlayer(args[1], speaker)[1])
	local root = player and player.Character and getRoot(player.Character)

	if root then
		SoundService:SetListener(Enum.ListenerType.ObjectPosition, root)
		listentoChar = player.CharacterAdded:Connect(function()
			repeat task.wait() until Players[player.Name].Character ~= nil and getRoot(Players[player.Name].Character)
			SoundService:SetListener(Enum.ListenerType.ObjectPosition, getRoot(Players[player.Name].Character))
		end)
	end
end)

addcmd("unlistento", {}, function(args, speaker)
	SoundService:SetListener(Enum.ListenerType.Camera)
	listentoChar:Disconnect()
end)

addcmd("jerk", {}, function(args, speaker)
	local humanoid = speaker.Character:FindFirstChildWhichIsA("Humanoid")
	local backpack = speaker:FindFirstChildWhichIsA("Backpack")
	if not humanoid or not backpack then return end

	local tool = Instance.new("Tool")
	tool.Name = "Jerk Off"
	tool.ToolTip = "in the stripped club. straight up \"jorking it\" . and by \"it\" , haha, well. let's justr say. My peanits."
	tool.RequiresHandle = false
	tool.Parent = backpack

	local jorkin = false
	local track = nil

	local function stopTomfoolery()
		jorkin = false
		if track then
			track:Stop()
			track = nil
		end
	end

	tool.Equipped:Connect(function() jorkin = true end)
	tool.Unequipped:Connect(stopTomfoolery)
	humanoid.Died:Connect(stopTomfoolery)

	while task.wait() do
		if not jorkin then continue end

		local isR15 = r15(speaker)
		if not track then
			local anim = Instance.new("Animation")
			anim.AnimationId = not isR15 and "rbxassetid://72042024" or "rbxassetid://698251653"
			track = humanoid:LoadAnimation(anim)
		end

		track:Play()
		track:AdjustSpeed(isR15 and 0.7 or 0.65)
		track.TimePosition = 0.6
		task.wait(0.1)
		while track and track.TimePosition < (not isR15 and 0.65 or 0.7) do task.wait(0.1) end
		if track then
			track:Stop()
			track = nil
		end
	end
end)

addcmd("guiscale", {}, function(args, speaker)
	if args[1] and isNumber(args[1]) then
		local scale = tonumber(args[1])
		if scale % 1 == 0 then scale = scale / 100 end
		-- me when i divide and it explodes
		if scale == 0.01 then scale = 1 end
		if scale == 0.02 then scale = 2 end

		if scale >= 0.4 and scale <= 2 then
			guiScale = scale
		end
	else
		guiScale = defaultGuiScale
	end

	Scale.Scale = math.max(Holder.AbsoluteSize.X / 1920, guiScale)
	updatesaves()
end)

addcmd("muteallvoices", {"muteallvcs"}, function(args, speaker)
	Services.VoiceChatInternal:SubscribePauseAll(true)
end)

addcmd("unmuteallvoices", {"unmuteallvcs"}, function(args, speaker)
	Services.VoiceChatInternal:SubscribePauseAll(false)
end)

addcmd("mutevc", {}, function(args, speaker)
	for _, plr in getPlayer(args[1], speaker) do
		if Players[plr] == speaker then continue end
		Services.VoiceChatInternal:SubscribePause(Players[plr].UserId, true)
	end
end)

addcmd("unmutevc", {}, function(args, speaker)
	for _, plr in getPlayer(args[1], speaker) do
		if Players[plr] == speaker then continue end
		Services.VoiceChatInternal:SubscribePause(Players[plr].UserId, false)
	end
end)

addcmd("phonebook", {"call"}, function(args, speaker)
	local success, canInvite = pcall(function()
		return SocialService:CanSendCallInviteAsync(speaker)
	end)
	if success and canInvite then
		SocialService:PromptPhoneBook(speaker, "")
	else
		notify("Phonebook", "It seems you're not able to call anyone. Sorry!")
	end
end)

local freezingua = nil
local badnames = {
		"Head",
		"UpperTorso",
		"LowerTorso",
		"RightUpperArm",
		"LeftUpperArm",
		"RightLowerArm",
		"LeftLowerArm",
		"RightHand",
		"LeftHand",
		"RightUpperLeg",
		"LeftUpperLeg",
		"RightLowerLeg",
		"LeftLowerLeg",
		"RightFoot",
		"LeftFoot",
		"Torso",
		"Right Arm",
		"Left Arm",
		"Right Leg",
		"Left Leg",
		"HumanoidRootPart"
}

frozenParts = {}
addcmd('freezeunanchored',{'freezeua'},function(args, speaker)
	execCmd("thawunanchored")

	local function FREEZENOOB(v)
		if v:IsA("BasePart") and not v.Anchored then
			local BADD = false
			for i = 1,#badnames do
				if v.Name == badnames[i] then
					BADD = true
				end
			end

			if speaker.Character and v:IsDescendantOf(speaker.Character) then
				BADD = true
			end

			if not BADD then
				for i,c in pairs(v:GetChildren()) do
					if c:IsA("BodyPosition") or c:IsA("BodyGyro") then
						c:Destroy()
					end
				end

				local bodypos = Instance.new("BodyPosition")
				bodypos.Parent = v
				bodypos.Position = v.Position
				bodypos.MaxForce = Vector3.new(math.huge,math.huge,math.huge)

				local bodygyro = Instance.new("BodyGyro")
				bodygyro.Parent = v
				bodygyro.CFrame = v.CFrame
				bodygyro.MaxTorque = Vector3.new(math.huge,math.huge,math.huge)

				if not table.find(frozenParts,v) then
					table.insert(frozenParts,v)
				end
			end
		end
	end

	for i,v in pairs(workspace:GetDescendants()) do
		FREEZENOOB(v)
	end

	freezingua = workspace.DescendantAdded:Connect(FREEZENOOB)
end)

addcmd('thawunanchored',{'thawua','unfreezeunanchored','unfreezeua'},function(args, speaker)
	if freezingua then
		freezingua:Disconnect()
	end

	for i,v in pairs(frozenParts) do
		for i,c in pairs(v:GetChildren()) do
			if c:IsA("BodyPosition") or c:IsA("BodyGyro") then
				c:Destroy()
			end
		end
	end

	frozenParts = {}
end)

addcmd('tpunanchored',{'tpua'},function(args, speaker)
	local tpuaplrd = getPlayer(args[1], speaker)[1]
	local tpuaplr = tpuaplrd and Players:FindFirstChild(tpuaplrd)

	if not tpuaplrd or not tpuaplr.Character then return end
	if not tpuaplr.Character:FindFirstChild('Head') then return end
	local Forces = {}
	
	for _, part in pairs(workspace:GetDescendants()) do
		if not part:IsA("BasePart") then continue end
		if part.Anchored or part:IsDescendantOf(speaker.Character) then continue end
		if table.find(badnames, part.Name) then continue end
		for i,c in pairs(part:GetChildren()) do
			if c:IsA("BodyPosition") or c:IsA("BodyGyro") then
				c:Destroy()
			end
		end
		
		local ForceInstance = Instance.new("BodyPosition")
		ForceInstance.Parent = part
		ForceInstance.MaxForce = Vector3.new(math.huge, math.huge, math.huge)

		table.insert(Forces, ForceInstance)
		if not table.find(frozenParts,part) then
			table.insert(frozenParts,part)
		end
	end

	for i,c in pairs(Forces) do
		c.Position = tpuaplr.Character.Head.Position
	end
end)

keycodeMap = {
	["0"] = 0x30,
	["1"] = 0x31,
	["2"] = 0x32,
	["3"] = 0x33,
	["4"] = 0x34,
	["5"] = 0x35,
	["6"] = 0x36,
	["7"] = 0x37,
	["8"] = 0x38,
	["9"] = 0x39,
	["a"] = 0x41,
	["b"] = 0x42,
	["c"] = 0x43,
	["d"] = 0x44,
	["e"] = 0x45,
	["f"] = 0x46,
	["g"] = 0x47,
	["h"] = 0x48,
	["i"] = 0x49,
	["j"] = 0x4A,
	["k"] = 0x4B,
	["l"] = 0x4C,
	["m"] = 0x4D,
	["n"] = 0x4E,
	["o"] = 0x4F,
	["p"] = 0x50,
	["q"] = 0x51,
	["r"] = 0x52,
	["s"] = 0x53,
	["t"] = 0x54,
	["u"] = 0x55,
	["v"] = 0x56,
	["w"] = 0x57,
	["x"] = 0x58,
	["y"] = 0x59,
	["z"] = 0x5A,
	["enter"] = 0x0D,
	["shift"] = 0x10,
	["ctrl"] = 0x11,
	["alt"] = 0x12,
	["pause"] = 0x13,
	["capslock"] = 0x14,
	["spacebar"] = 0x20,
	["space"] = 0x20,
	["pageup"] = 0x21,
	["pagedown"] = 0x22,
	["end"] = 0x23,
	["home"] = 0x24,
	["left"] = 0x25,
	["up"] = 0x26,
	["right"] = 0x27,
	["down"] = 0x28,
	["insert"] = 0x2D,
	["delete"] = 0x2E,
	["f1"] = 0x70,
	["f2"] = 0x71,
	["f3"] = 0x72,
	["f4"] = 0x73,
	["f5"] = 0x74,
	["f6"] = 0x75,
	["f7"] = 0x76,
	["f8"] = 0x77,
	["f9"] = 0x78,
	["f10"] = 0x79,
	["f11"] = 0x7A,
	["f12"] = 0x7B,
}
autoKeyPressing = false
cancelAutoKeyPress = nil

addcmd('autokeypress',{'keypress'},function(args, speaker)
	if keypress and keyrelease and args[1] then
		local code = keycodeMap[args[1]:lower()]
		if not code then notify('Auto Key Press',"Invalid key") return end
		execCmd('unautokeypress')
		wait()
		local clickDelay = 0.1
		local releaseDelay = 0.1
		if args[2] and isNumber(args[2]) then clickDelay = args[2] end
		if args[3] and isNumber(args[3]) then releaseDelay = args[3] end
		autoKeyPressing = true
		cancelAutoKeyPress = UserInputService.InputBegan:Connect(function(input, gameProcessedEvent)
			if not gameProcessedEvent then
				if (input.KeyCode == Enum.KeyCode.Backspace and UserInputService:IsKeyDown(Enum.KeyCode.Equals)) or (input.KeyCode == Enum.KeyCode.Equals and UserInputService:IsKeyDown(Enum.KeyCode.Backspace)) then
					autoKeyPressing = false
					cancelAutoKeyPress:Disconnect()
				end
			end
		end)
		notify("Auto Key Press", "Press [backspace] and [=] at the same time to stop (or type 'unautokeypress')")
		repeat wait(clickDelay)
			keypress(code)
			wait(releaseDelay)
			keyrelease(code)
		until autoKeyPressing == false
		if cancelAutoKeyPress then cancelAutoKeyPress:Disconnect() keyrelease(code) end
	else
		notify("Auto Key Press", "Your exploit does not support this command (missing keypress or keyrelease)")
	end
end)

addcmd('unautokeypress',{'noautokeypress','unkeypress','nokeypress'},function(args, speaker)
	autoKeyPressing = false
	if cancelAutoKeyPress then cancelAutoKeyPress:Disconnect() end
end)

addcmd('addplugin',{'plugin'},function(args, speaker)
	addPlugin(getstring(1, args))
end)

addcmd('removeplugin',{'deleteplugin'},function(args, speaker)
	deletePlugin(getstring(1, args))
end)

addcmd('reloadplugin',{},function(args, speaker)
	local pluginName = getstring(1, args)
	deletePlugin(pluginName)
	wait(1)
	addPlugin(pluginName)
end)

addcmd("addallplugins", {"loadallplugins"}, function(args, speaker)
	if not listfiles or not isfolder then
		notify("Incompatible Exploit", "Your exploit does not support this command (missing listfiles/isfolder)")
		return
	end

	for _, filePath in ipairs(listfiles("")) do
		local fileName = filePath:match("([^/\\]+%.iy)$")

		if fileName and
			fileName:lower() ~= "iy_fe.iy" and
			not isfolder(fileName) and
			not table.find(PluginsTable, fileName)
		then
			addPlugin(fileName)
		end
	end
end)

addcmd('removecmd',{'deletecmd'},function(args, speaker)
	removecmd(args[1])
end)

addcmd("debug", {}, function(args, speaker)
    _G.IY_DEBUG = parseBoolean(args[1], true)
    return _G.IY_DEBUG and "Enabled" or "Disabled"
end)

if IsOnMobile then
	local QuickCapture = Instance.new("TextButton")
	local UICorner = Instance.new("UICorner")
	QuickCapture.Name = randomString()
	QuickCapture.Parent = PARENT
	QuickCapture.BackgroundColor3 = Color3.fromRGB(46, 46, 47)
	QuickCapture.BackgroundTransparency = 0.14
	QuickCapture.Position = UDim2.new(0.489, 0, 0, 0)
	QuickCapture.Size = UDim2.new(0, 32, 0, 33)
	QuickCapture.Font = Enum.Font.SourceSansBold
	QuickCapture.Text = "IY"
	QuickCapture.TextColor3 = Color3.fromRGB(255, 255, 255)
	QuickCapture.TextSize = 20
	QuickCapture.TextWrapped = true
	QuickCapture.ZIndex = 10
	QuickCapture.Draggable = true
	UICorner.Name = randomString()
	UICorner.CornerRadius = UDim.new(0.5, 0)
	UICorner.Parent = QuickCapture
	QuickCapture.MouseButton1Click:Connect(function()
		Cmdbar:CaptureFocus()
		maximizeHolder()
	end)
	table.insert(shade1, QuickCapture)
	table.insert(text1, QuickCapture)
end

pcall(function() Scale.Scale = math.max(Holder.AbsoluteSize.X / 1920, guiScale) end)
Scale.Parent = ScaledHolder
ScaledHolder.Size = UDim2.fromScale(1 / Scale.Scale, 1 / Scale.Scale)
Scale:GetPropertyChangedSignal("Scale"):Connect(function()
	ScaledHolder.Size = UDim2.fromScale(1 / Scale.Scale, 1 / Scale.Scale)
	for _, v in ScaledHolder:GetDescendants() do
		if v:IsA("GuiObject") and v.Visible then
			v.Visible = false
			v.Visible = true
		end
	end
end)

updateColors(currentShade1,shade1)
updateColors(currentShade2,shade2)
updateColors(currentShade3,shade3)
updateColors(currentText1,text1)
updateColors(currentText2,text2)
updateColors(currentScroll,scroll)

if PluginsTable ~= nil or PluginsTable ~= {} then
	FindPlugins(PluginsTable)
end

-- Events
eventEditor.RegisterEvent("OnExecute")
eventEditor.RegisterEvent("OnSpawn",{
	{Type="Player",Name="Player Filter ($1)"}
})
eventEditor.RegisterEvent("OnDied",{
	{Type="Player",Name="Player Filter ($1)"}
})
eventEditor.RegisterEvent("OnDamage",{
	{Type="Player",Name="Player Filter ($1)"},
	{Type="Number",Name="Below Health ($2)"}
})
eventEditor.RegisterEvent("OnKilled",{
	{Type="Player",Name="Victim Player ($1)"},
	{Type="Player",Name="Killer Player ($2)",Default = 1}
})
eventEditor.RegisterEvent("OnJoin",{
	{Type="Player",Name="Player Filter ($1)",Default = 1}
})
eventEditor.RegisterEvent("OnLeave",{
	{Type="Player",Name="Player Filter ($1)",Default = 1}
})
eventEditor.RegisterEvent("OnChatted",{
	{Type="Player",Name="Player Filter ($1)",Default = 1},
	{Type="String",Name="Message Filter ($2)"}
})

function hookCharEvents(plr, instant)
	task.spawn(function()
		local char = plr.Character
		if not char then return end

		local humanoid = char:WaitForChild("Humanoid", 10)
		if not humanoid or not humanoid:IsA("Humanoid") then return end

		local oldHealth = humanoid.Health
		humanoid.HealthChanged:Connect(function(health)
			local change = math.abs(oldHealth - health)
			if oldHealth > health then
				eventEditor.FireEvent("OnDamage", plr.Name, tonumber(health))
			end
			oldHealth = health
		end)

		humanoid.Died:Connect(function()
			eventEditor.FireEvent("OnDied", plr.Name)

			local killedBy = humanoid:FindFirstChild("creator")
			if killedBy and killedBy:IsA("ObjectValue") and killedBy.Value and killedBy.Value.Parent then
				eventEditor.FireEvent("OnKilled", plr.Name, killedBy.Name)
			end
		end)
	end)
end

Players.PlayerAdded:Connect(function(plr)
	eventEditor.FireEvent("OnJoin",plr.Name)
	if isLegacyChat then plr.Chatted:Connect(function(msg) eventEditor.FireEvent("OnChatted",tostring(plr),msg) end) end
	plr.CharacterAdded:Connect(function() eventEditor.FireEvent("OnSpawn",tostring(plr)) hookCharEvents(plr) end)
	JoinLog(plr)
	if isLegacyChat then ChatLog(plr) end
	if ESPenabled then
		repeat wait(1) until plr.Character and getRoot(plr.Character)
		ESP(plr)
	end
	if CHMSenabled then
		repeat wait(1) until plr.Character and getRoot(plr.Character)
		CHMS(plr)
	end
end)

if not isLegacyChat then
	TextChatService.MessageReceived:Connect(function(textChatMessage)
		if textChatMessage.TextSource and textChatMessage.Status ~= Enum.TextChatMessageStatus.InvalidTextChannelPermissions then
			local player = Players:GetPlayerByUserId(textChatMessage.TextSource.UserId)
			if not player then return end

            local message = textChatMessage.Text
            pcall(function() if textChatMessage.WasRewritten == true then message = "(rephrased) " .. textChatMessage.RewrittenText end end)

			if logsEnabled == true then
				CreateLabel(player.Name, message)
			end
			if player.UserId == Players.LocalPlayer.UserId then
				do_exec(message, Players.LocalPlayer)
			end
			eventEditor.FireEvent("OnChatted", player.Name, message)
			sendChatWebhook(player, message)

			if parroting then
				if player == Players.LocalPlayer then return end
				chatMessage(message)
			end
		end
	end)
end

for _, plr in pairs(Players:GetPlayers()) do
	pcall(function()
		plr.CharacterAdded:Connect(function() eventEditor.FireEvent("OnSpawn", tostring(plr)) hookCharEvents(plr) end)
		hookCharEvents(plr)
	end)
end

if spawnCmds and #spawnCmds > 0 then
	for i,v in pairs(spawnCmds) do
		eventEditor.AddCmd("OnSpawn",{v.COMMAND or "",{0},v.DELAY or 0})
	end
	updatesaves()
end

if loadedEventData then eventEditor.LoadData(loadedEventData) end
eventEditor.Refresh()

eventEditor.FireEvent("OnExecute")

if aliases and #aliases > 0 then
	local cmdMap = {}
	for i,v in pairs(cmds) do
		cmdMap[v.NAME:lower()] = v
		for _,alias in pairs(v.ALIAS) do
			cmdMap[alias:lower()] = v
		end
	end
	for i = 1, #aliases do
		local cmd = string.lower(aliases[i].CMD)
		local alias = string.lower(aliases[i].ALIAS)
		if cmdMap[cmd] then
			customAlias[alias] = cmdMap[cmd]
		end
	end
	refreshaliases()
end

IYMouse.Move:Connect(checkTT)

CaptureService.CaptureBegan:Connect(function()
	PARENT.Enabled = false
end)

CaptureService.CaptureEnded:Connect(function()
	task.delay(0.1, function()
		PARENT.Enabled = true
	end)
end)

task.spawn(function()
	local success, latestVersionInfo = pcall(function() 
		local versionJson = game:HttpGet("https://raw.githubusercontent.com/EdgeIY/infiniteyield/master/version")
		return HttpService:JSONDecode(versionJson)
	end)

	if success then
		if currentVersion ~= latestVersionInfo.Version then
			notify("Outdated", "Get the new version at infyiff.github.io")
		end

		if latestVersionInfo.Announcement and latestVersionInfo.Announcement ~= "" then
			local AnnGUI = Instance.new("Frame")
			local background = Instance.new("Frame")
			local TextBox = Instance.new("TextLabel")
			local shadow = Instance.new("Frame")
			local PopupText = Instance.new("TextLabel")
			local Exit = Instance.new("TextButton")
			local ExitImage = Instance.new("ImageLabel")

			AnnGUI.Name = randomString()
			AnnGUI.Parent = ScaledHolder
			AnnGUI.Active = true
			AnnGUI.BackgroundTransparency = 1
			AnnGUI.Position = UDim2.new(0.5, -180, 0, -500)
			AnnGUI.Size = UDim2.new(0, 360, 0, 20)
			AnnGUI.ZIndex = 10

			background.Name = "background"
			background.Parent = AnnGUI
			background.Active = true
			background.BackgroundColor3 = currentShade1
			background.BorderSizePixel = 0
			background.Position = UDim2.new(0, 0, 0, 20)
			background.Size = UDim2.new(0, 360, 0, 150)
			background.ZIndex = 10

			TextBox.Parent = background
			TextBox.BackgroundTransparency = 1
			TextBox.Position = UDim2.new(0, 5, 0, 5)
			TextBox.Size = UDim2.new(0, 350, 0, 140)
			TextBox.Font = Enum.Font.SourceSans
			TextBox.TextSize = 18
			TextBox.TextWrapped = true
			TextBox.Text = latestVersionInfo.Announcement
			TextBox.TextColor3 = currentText1
			TextBox.TextXAlignment = Enum.TextXAlignment.Left
			TextBox.TextYAlignment = Enum.TextYAlignment.Top
			TextBox.ZIndex = 10

			shadow.Name = "shadow"
			shadow.Parent = AnnGUI
			shadow.BackgroundColor3 = currentShade2
			shadow.BorderSizePixel = 0
			shadow.Size = UDim2.new(0, 360, 0, 20)
			shadow.ZIndex = 10

			PopupText.Name = "PopupText"
			PopupText.Parent = shadow
			PopupText.BackgroundTransparency = 1
			PopupText.Size = UDim2.new(1, 0, 0.95, 0)
			PopupText.ZIndex = 10
			PopupText.Font = Enum.Font.SourceSans
			PopupText.TextSize = 14
			PopupText.Text = "Server Announcement"
			PopupText.TextColor3 = currentText1
			PopupText.TextWrapped = true

			Exit.Name = "Exit"
			Exit.Parent = shadow
			Exit.BackgroundTransparency = 1
			Exit.Position = UDim2.new(1, -20, 0, 0)
			Exit.Size = UDim2.new(0, 20, 0, 20)
			Exit.Text = ""
			Exit.ZIndex = 10

			ExitImage.Parent = Exit
			ExitImage.BackgroundColor3 = Color3.new(1, 1, 1)
			ExitImage.BackgroundTransparency = 1
			ExitImage.Position = UDim2.new(0, 5, 0, 5)
			ExitImage.Size = UDim2.new(0, 10, 0, 10)
			ExitImage.Image = getcustomasset("infiniteyield/assets/close.png")
			ExitImage.ZIndex = 10

			task.wait(1)
			AnnGUI:TweenPosition(UDim2.new(0.5, -180, 0, 150), "InOut", "Quart", 0.5, true, nil)

			Exit.MouseButton1Click:Connect(function()
				AnnGUI:TweenPosition(UDim2.new(0.5, -180, 0, -500), "InOut", "Quart", 0.5, true, nil)
				task.wait(0.6)
				AnnGUI:Destroy()
			end)
		end
	end
end)

task.spawn(function()
    task.wait()
    pcall(function()
        Credits:TweenPosition(UDim2.new(0, 0, 0.9, 0), "Out", "Quart", 0.2)
        Logo:TweenSizeAndPosition(UDim2.new(0, 175, 0, 175), UDim2.new(0, 37, 0, 45), "Out", "Quart", 0.3)
        task.wait(1)
        local OutInfo = TweenInfo.new(1.6809, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0)
        TweenService:Create(Logo, OutInfo, {ImageTransparency = 1}):Play()
        TweenService:Create(IntroBackground, OutInfo, {BackgroundTransparency = 1}):Play()
        Credits:TweenPosition(UDim2.new(0, 0, 0.9, 30), "Out", "Quart", 0.2)
        task.wait(0.2)
    end)
    Logo:Destroy()
    Credits:Destroy()
    IntroBackground:Destroy()
    minimizeHolder()
end)


-- ===== LY CODEX UI (integrated; official commands are untouched) =====
-- LY Codex interface. This block is appended to the official command engine.
-- It consumes the command data above (via generated DATA) and calls the original
-- execCmd only after an explicit user confirmation. It does not reimplement any
-- command, alias, syntax or parameter semantics.
task.spawn(function()
	local LY_previousNotify = notify
	local LY_rootRef
	local LY_initOk, LY_initErr = xpcall(function()
		local DATA = {["meta"]={["version"]="6.5", ["extractedFrom"]="IY-6.5.source.lua", ["sourceSha256"]="bd3460bda96d5c34828364d5e4bbf837fcfe890aa8ce08785406811d345f128e", ["listDeclarations"]=478, ["listRows"]=463, ["registrations"]=468, ["commandCount"]=471, ["docUrl"]="https://infyiff.github.io/documentation.html", ["sourceUrl"]="https://raw.githubusercontent.com/EdgeIY/infiniteyield/master/source", ["docUpdatedAt"]="2026-11-29", ["categoryCount"]=12, ["generatedAt"]="2026-12-27T08:42:16.404Z", ["uiVersion"]="2.2", ["docsTitle"]="Infinite Yield 官方文档", ["docsVersion"]="6.5", ["docsUpdatedAt"]="2026-11-29", ["docsUrl"]="https://infyiff.github.io/documentation.html", ["docsSourceUrl"]="https://raw.githubusercontent.com/EdgeIY/infiniteyield/master/source"}, ["categories"]={{["id"]="all", ["zh"]="全部指令", ["short"]="全部", ["description"]="官方指令库中的全部指令。", ["subtitle"]="探索、了解并使用 LY 的各项功能。", ["emptyTitle"]="", ["emptyBody"]="", ["keywords"]={"全部", "所有", "all"}, ["seedFavorites"]={}}, {["id"]="common", ["zh"]="常用指令", ["short"]="常用", ["description"]="初始推荐与你的收藏。初始推荐由界面预先挑选，不是官方使用频率统计。", ["subtitle"]="初始推荐与你的收藏，不代表官方使用频率。", ["emptyTitle"]="", ["emptyBody"]="", ["keywords"]={"常用", "推荐", "收藏", "favorite", "common"}, ["seedFavorites"]={"noclip", "fly", "speed", "tpposition", "gotopart", "esp", "btools", "god", "invisible", "rejoin", "serverhop", "waypoints", "chat", "hideiy"}}, {["id"]="player", ["zh"]="玩家功能", ["short"]="玩家", ["description"]="与玩家状态、角色和个人设置相关的指令。", ["subtitle"]="玩家状态、角色和个人设置。", ["emptyTitle"]="", ["emptyBody"]="", ["keywords"]={"玩家", "角色", "人物", "状态", "player", "character"}, ["seedFavorites"]={}}, {["id"]="movement", ["zh"]="移动功能", ["short"]="移动", ["description"]="与移动、位置、飞行和移动设置相关的指令。", ["subtitle"]="移动、位置、飞行与移动设置。", ["emptyTitle"]="", ["emptyBody"]="", ["keywords"]={"移动", "位置", "飞行", "传送", "路径点", "速度", "movement", "fly", "teleport", "speed"}, ["seedFavorites"]={}}, {["id"]="interaction", ["zh"]="交互功能", ["short"]="交互", ["description"]="与游戏内对象、工具和交互操作相关的指令。", ["subtitle"]="游戏内对象、工具和交互操作。", ["emptyTitle"]="", ["emptyBody"]="", ["keywords"]={"交互", "对象", "工具", "部件", "点击", "interaction", "tools", "part"}, ["seedFavorites"]={}}, {["id"]="visual", ["zh"]="视觉功能", ["short"]="视觉", ["description"]="与显示、画面、镜头、光照和视觉设置相关的指令。", ["subtitle"]="显示、画面、镜头与光线设置。", ["emptyTitle"]="", ["emptyBody"]="", ["keywords"]={"视觉", "画面", "显示", "镜头", "光照", "渲染", "esp", "visual", "camera", "lighting", "render"}, ["seedFavorites"]={}}, {["id"]="interface", ["zh"]="界面功能", ["short"]="界面", ["description"]="与 UI、窗口、聊天界面和界面设置相关的指令。", ["subtitle"]="窗口、聊天与界面设置。", ["emptyTitle"]="", ["emptyBody"]="", ["keywords"]={"界面", "窗口", "聊天", "gui", "ui", "interface", "chat", "coregui"}, ["seedFavorites"]={}}, {["id"]="utility", ["zh"]="实用工具", ["short"]="工具", ["description"]="提供信息查询、会话辅助和通用工具功能的指令。", ["subtitle"]="信息查询、会话辅助与常用工具。", ["emptyTitle"]="", ["emptyBody"]="", ["keywords"]={"实用", "工具", "辅助", "信息", "查询", "日志", "utility", "tool", "info", "log"}, ["seedFavorites"]={}}, {["id"]="fun", ["zh"]="娱乐功能", ["short"]="娱乐", ["description"]="提供娱乐动作、个性化和趣味效果的指令。", ["subtitle"]="娱乐动作、个性化与趣味效果。", ["emptyTitle"]="", ["emptyBody"]="", ["keywords"]={"娱乐", "趣味", "动作", "表情", "整活", "fun", "emote", "animation"}, ["seedFavorites"]={}}, {["id"]="admin", ["zh"]="管理功能", ["short"]="管理", ["description"]="仅展示官方文档定义的指令及其权限说明。官方文档未定义独立的管理员指令与权限分级，因此本分类保持为空。", ["subtitle"]="官方文档未定义独立的管理类指令。", ["emptyTitle"]="官方文档未定义管理类指令", ["emptyBody"]="官方指令库没有单独标注管理员指令、权限等级或权限说明；这里不会自行推断或编造。", ["keywords"]={"管理", "权限", "管理员", "admin", "permission"}, ["seedFavorites"]={}}, {["id"]="settings", ["zh"]="设置功能", ["short"]="设置", ["description"]="用于修改系统配置、偏好和工具行为的指令。", ["subtitle"]="系统配置、偏好与工具行为。", ["emptyTitle"]="", ["emptyBody"]="", ["keywords"]={"设置", "配置", "偏好", "settings", "config", "preference"}, ["seedFavorites"]={}}, {["id"]="other", ["zh"]="其他功能", ["short"]="其他", ["description"]="暂时无法归入其他分类的指令。", ["subtitle"]="暂未归入其他分类的指令。", ["emptyTitle"]="", ["emptyBody"]="", ["keywords"]={"其他", "其它", "other"}, ["seedFavorites"]={}}}, ["commands"]={{["id"]="discord", ["order"]=0, ["name"]="discord", ["zh"]="加入Discord服务器", ["summary"]="邀请加入Infinite Yield的Discord服务器", ["desc"]="Invite to the Infinite Yield Discord server.", ["aliases"]={"support", "help"}, ["syntax"]="discord / support / help", ["params"]={}, ["category"]="utility", ["group"]="会话与展示", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="guiscale", ["order"]=1, ["name"]="guiscale", ["zh"]="界面缩放", ["summary"]="调整GUI大小，支持小数和整数，范围0.4至2", ["desc"]="Changes the size of the GUI. [number] accepts decimals and whole numbers. Min is 0.4 and Max is 2", ["aliases"]={}, ["syntax"]="guiscale [number]", ["params"]={{["raw"]="number", ["zh"]="数值", ["type"]="range", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["min"]=0.4, ["max"]=2, ["allowSpaces"]=false}}, ["category"]="settings", ["group"]="会话与展示", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="handler 对整数先 /100（1/2 特判为 1/2），再检查 0.4 <= scale <= 2；不带参数时重置为 defaultGuiScale。"}}}, {["id"]="console", ["order"]=2, ["name"]="console", ["zh"]="Roblox控制台", ["summary"]="打开Roblox控制台", ["desc"]="Opens the Roblox console", ["aliases"]={}, ["syntax"]="console", ["params"]={}, ["category"]="utility", ["group"]="会话与展示", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="oldconsole", ["order"]=3, ["name"]="oldconsole", ["zh"]="旧版控制台", ["summary"]="加载旧主题的Roblox控制台", ["desc"]="Loads an old-themed Roblox console", ["aliases"]={}, ["syntax"]="oldconsole", ["params"]={}, ["category"]="utility", ["group"]="会话与展示", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="explorer", ["order"]=4, ["name"]="explorer", ["zh"]="Dex++资源管理器", ["summary"]="打开Chillz的Dex++", ["desc"]="Opens Dex++ by Chillz", ["aliases"]={"dex"}, ["syntax"]="explorer / dex", ["params"]={}, ["category"]="utility", ["group"]="会话与展示", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="moondex", ["order"]=5, ["name"]="moondex", ["zh"]="Moon资源管理器", ["summary"]="打开Moon的Dex", ["desc"]="Opens Dex by Moon", ["aliases"]={"mdex"}, ["syntax"]="moondex / mdex", ["params"]={}, ["category"]="utility", ["group"]="会话与展示", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="remotespy", ["order"]=6, ["name"]="remotespy", ["zh"]="网络流量拦截器", ["summary"]="打开Cobalt拦截收发网络流量", ["desc"]="Opens Cobalt to intercept incoming and outgoing network traffic", ["aliases"]={"rspy", "cobalt", "cspy"}, ["syntax"]="remotespy / rspy", ["params"]={}, ["category"]="utility", ["group"]="会话与展示", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="simplespy", ["order"]=7, ["name"]="simplespy", ["zh"]="Simple Spy远程监视", ["summary"]="打开Simple Spy V3拦截客户端发往服务器的远程调用", ["desc"]="Opens Simple Spy V3 to intercept remote calls from the client to the server", ["aliases"]={"sspy"}, ["syntax"]="simplespy / sspy", ["params"]={}, ["category"]="utility", ["group"]="会话与展示", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="audiologger", ["order"]=8, ["name"]="audiologger", ["zh"]="音频日志器", ["summary"]="打开Edge的音频日志器", ["desc"]="Opens Edges audio logger", ["aliases"]={"alogger"}, ["syntax"]="audiologger / alogger", ["params"]={}, ["category"]="utility", ["group"]="会话与展示", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="animationlogger", ["order"]=9, ["name"]="animationlogger", ["zh"]="动画日志器", ["summary"]="打开luarsky动画日志器", ["desc"]="Opens luarsky animation logger", ["aliases"]={"animlogger"}, ["syntax"]="animationlogger / animlogger", ["params"]={}, ["category"]="utility", ["group"]="会话与展示", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="serverinfo", ["order"]=10, ["name"]="serverinfo", ["zh"]="服务器信息", ["summary"]="显示当前服务器的信息", ["desc"]="Gives you info about the server", ["aliases"]={"info", "sinfo"}, ["syntax"]="serverinfo / info", ["params"]={}, ["category"]="utility", ["group"]="会话与展示", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="jobid", ["order"]=11, ["name"]="jobid", ["zh"]="复制JobId", ["summary"]="复制当前游戏的JobId到剪贴板", ["desc"]="Copies the games JobId to your clipboard", ["aliases"]={"copyjobid"}, ["syntax"]="jobid", ["params"]={}, ["category"]="utility", ["group"]="会话与展示", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="notifyjobid", ["order"]=12, ["name"]="notifyjobid", ["zh"]="通知JobId", ["summary"]="通知当前游戏的JobId", ["desc"]="Notifies you the games JobId", ["aliases"]={}, ["syntax"]="notifyjobid", ["params"]={}, ["category"]="utility", ["group"]="会话与展示", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="joinjobid", ["order"]=13, ["name"]="joinjobid", ["zh"]="加入JobId服务器", ["summary"]="使用JobId加入对应服务器", ["desc"]="Joins a server using its JobId", ["aliases"]={"jjid", "jid"}, ["syntax"]="joinjobid [jobid]", ["params"]={{["raw"]="jobid", ["zh"]="JobId", ["type"]="text", ["required"]=true, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="utility", ["group"]="会话与展示", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="缺 args[1] 会 notify 'You must provide a JobId.' 并 return；随后直接 TeleportToPlaceInstance(...,args[1],...)。"}}}, {["id"]="rejoin", ["order"]=14, ["name"]="rejoin", ["zh"]="重新加入", ["summary"]="让你重新加入当前游戏", ["desc"]="Makes you rejoin the game", ["aliases"]={"rj"}, ["syntax"]="rejoin / rj [reposition]", ["params"]={{["raw"]="reposition", ["zh"]="回到原位置", ["type"]="boolean", ["required"]=false, ["default"]="false", ["defaultSource"]="implementation", ["allowSpaces"]=false}}, ["category"]="utility", ["group"]="会话与展示", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="parseBoolean(args[1], false)；为 true 时保存 CFrame 并 queueteleport 恢复（需要 queue_on_teleport）。"}}}, {["id"]="inviteprompt", ["order"]=15, ["name"]="inviteprompt", ["zh"]="邀请提示", ["summary"]="向指定用户提示「你邀请了我」，需重新加入才生效", ["desc"]="Prompts the user of your choice that they had invited you. Requires a rejoin to function.", ["aliases"]={}, ["syntax"]="inviteprompt [player]", ["params"]={{["raw"]="player", ["zh"]="玩家", ["type"]="player", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="utility", ["group"]="会话与展示", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={"需要重新加入服务器后才能生效。"}, ["examples"]={}, ["notes"]={}}, {["id"]="autorejoin", ["order"]=16, ["name"]="autorejoin", ["zh"]="自动重连", ["summary"]="被踢出或断线时自动重新加入服务器", ["desc"]="Automatically rejoins the server if you get kicked/disconnected", ["aliases"]={"autorj"}, ["syntax"]="autorejoin / autorj", ["params"]={}, ["category"]="utility", ["group"]="会话与展示", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="serverhop", ["order"]=17, ["name"]="serverhop", ["zh"]="服务器跳转", ["summary"]="传送到其他服务器", ["desc"]="Teleports you to a different server", ["aliases"]={"shop"}, ["syntax"]="serverhop / shop", ["params"]={}, ["category"]="utility", ["group"]="会话与展示", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="gameteleport", ["order"]=18, ["name"]="gameteleport", ["zh"]="游戏传送", ["summary"]="通过ID加入游戏", ["desc"]="Joins a game by ID", ["aliases"]={"gametp"}, ["syntax"]="gameteleport / gametp [place ID]", ["params"]={{["raw"]="place ID", ["zh"]="地图 ID", ["type"]="text", ["required"]=true, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="utility", ["group"]="会话与展示", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="if not args[1] then return end 后才调用 TeleportService:Teleport(args[1])。"}}}, {["id"]="antiidle", ["order"]=19, ["name"]="antiidle", ["zh"]="防挂机踢出", ["summary"]="防止因挂机或AFK被游戏踢出", ["desc"]="Prevents the game from kicking you for being idle/AFK", ["aliases"]={"antiafk"}, ["syntax"]="antiidle / antiafk", ["params"]={}, ["category"]="utility", ["group"]="会话与展示", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="datalimit", ["order"]=20, ["name"]="datalimit", ["zh"]="发送带宽限制", ["summary"]="设置出站KBPS限制", ["desc"]="Sets outgoing KBPS limit", ["aliases"]={}, ["syntax"]="datalimit [num]", ["params"]={{["raw"]="num", ["zh"]="数值", ["type"]="number", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="settings", ["group"]="会话与展示", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="replicationlag", ["order"]=21, ["name"]="replicationlag", ["zh"]="复制延迟", ["summary"]="设置IncomingReplicationLag（入站复制延迟）", ["desc"]="Sets IncomingReplicationLag", ["aliases"]={"backtrack"}, ["syntax"]="replicationlag / backtrack [num]", ["params"]={{["raw"]="num", ["zh"]="数值", ["type"]="number", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="settings", ["group"]="会话与展示", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="creatorid", ["order"]=22, ["name"]="creatorid", ["zh"]="创作者UserId", ["summary"]="通知游戏创作者的UserId", ["desc"]="Notifies you the creators UserId", ["aliases"]={"creator"}, ["syntax"]="creatorid / creator", ["params"]={}, ["category"]="utility", ["group"]="会话与展示", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="copycreatorid", ["order"]=23, ["name"]="copycreatorid", ["zh"]="复制创作者ID", ["summary"]="复制创作者UserId到剪贴板", ["desc"]="Copies the creators UserId to your clipboard", ["aliases"]={"copycreator"}, ["syntax"]="copycreatorid / copycreator", ["params"]={}, ["category"]="utility", ["group"]="会话与展示", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="setcreatorid", ["order"]=24, ["name"]="setcreatorid", ["zh"]="设置创作者ID", ["summary"]="将自己的UserId设为创作者的UserId", ["desc"]="Sets your UserId to the creators UserId", ["aliases"]={"setcreator"}, ["syntax"]="setcreatorid / setcreator", ["params"]={}, ["category"]="player", ["group"]="会话与展示", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="noprompts", ["order"]=25, ["name"]="noprompts", ["zh"]="屏蔽购买提示", ["summary"]="阻止游戏显示购买和高级会员提示", ["desc"]="Prevents the game from showing you purchase/premium prompts", ["aliases"]={"nopurchaseprompts"}, ["syntax"]="noprompts", ["params"]={}, ["category"]="interface", ["group"]="会话与展示", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="showprompts", ["order"]=26, ["name"]="showprompts", ["zh"]="恢复购买提示", ["summary"]="允许游戏再次显示购买和高级会员提示", ["desc"]="Allows the game to show purchase/premium prompts again", ["aliases"]={"showpurchaseprompts"}, ["syntax"]="showprompts", ["params"]={}, ["category"]="interface", ["group"]="会话与展示", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="enable", ["order"]=27, ["name"]="enable", ["zh"]="启用CoreGui", ["summary"]="切换CoreGui项目的可见性", ["desc"]="Toggles visibility of CoreGui items", ["aliases"]={}, ["syntax"]="enable [inventory/playerlist/chat/reset/emotes/all]", ["params"]={{["raw"]="inventory/playerlist/chat/reset/emotes/all", ["zh"]="界面元素", ["type"]="enum", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["options"]={"inventory", "leaderboard", "emotes", "backpack", "playerlist", "health", "chat", "all", "emotesmenu", "selfview", "captures", "avatarswitcher", "experienceshop", "reset"}, ["allowSpaces"]=false}}, ["category"]="interface", ["group"]="会话与展示", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={";enable inventory\\enable playerlist\\refresh"}, ["notes"]={{["source"]="官方源码", ["text"]="与 disable 同表；reset 走 ResetButtonCallback，其余走 SetCoreGuiEnabled(coreGuiType,true)。官方 CMDs 行只列了部分值。"}, {["source"]="官方源码核对", ["text"]="官方语法只列出部分 CoreGui 项；源码还接受完整 Enum.CoreGuiType 名称。"}}}, {["id"]="disable", ["order"]=28, ["name"]="disable", ["zh"]="禁用CoreGui", ["summary"]="切换CoreGui项目的可见性", ["desc"]="Toggles visibility of CoreGui items", ["aliases"]={}, ["syntax"]="disable [inventory/playerlist/chat/reset/emotes/all]", ["params"]={{["raw"]="inventory/playerlist/chat/reset/emotes/all", ["zh"]="界面元素", ["type"]="enum", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["options"]={"inventory", "leaderboard", "emotes", "backpack", "playerlist", "health", "chat", "all", "emotesmenu", "selfview", "captures", "avatarswitcher", "experienceshop", "reset"}, ["allowSpaces"]=false}}, ["category"]="interface", ["group"]="会话与展示", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="args[1]:lower() 后先特判 reset，否则查 coreGuiTypeNames；该表含 inventory/leaderboard/emotes 别名并动态加入当前 Enum.CoreGuiType 全部项。官方 CMDs 行只列了部分值。"}, {["source"]="官方源码核对", ["text"]="官方语法只列出部分 CoreGui 项；源码还接受完整 Enum.CoreGuiType 名称。"}}}, {["id"]="showguis", ["order"]=29, ["name"]="showguis", ["zh"]="显示隐藏GUI", ["summary"]="显示任何不可见的GUI", ["desc"]="Shows any invisible GUIs", ["aliases"]={}, ["syntax"]="showguis", ["params"]={}, ["category"]="interface", ["group"]="会话与展示", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="unshowguis", ["order"]=30, ["name"]="unshowguis", ["zh"]="撤销显示GUI", ["summary"]="撤销showguis", ["desc"]="Undoes showguis", ["aliases"]={}, ["syntax"]="unshowguis", ["params"]={}, ["category"]="interface", ["group"]="会话与展示", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="hideguis", ["order"]=31, ["name"]="hideguis", ["zh"]="隐藏GUI", ["summary"]="隐藏PlayerGui中的所有GUI", ["desc"]="Hides any GUIs in PlayerGui", ["aliases"]={}, ["syntax"]="hideguis", ["params"]={}, ["category"]="interface", ["group"]="会话与展示", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="unhideguis", ["order"]=32, ["name"]="unhideguis", ["zh"]="撤销隐藏GUI", ["summary"]="撤销hideguis", ["desc"]="Undoes hideguis", ["aliases"]={}, ["syntax"]="unhideguis", ["params"]={}, ["category"]="interface", ["group"]="会话与展示", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="guidelete", ["order"]=33, ["name"]="guidelete", ["zh"]="GUI删除键", ["summary"]="启用退格键删除GUI", ["desc"]="Enables backspace to delete GUI", ["aliases"]={}, ["syntax"]="guidelete", ["params"]={}, ["category"]="interface", ["group"]="会话与展示", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="unguidelete", ["order"]=34, ["name"]="unguidelete", ["zh"]="关闭GUI删除键", ["summary"]="禁用guidelete", ["desc"]="Disables guidelete", ["aliases"]={"noguidelete"}, ["syntax"]="unguidelete / noguidelete", ["params"]={}, ["category"]="interface", ["group"]="会话与展示", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="hideiy", ["order"]=35, ["name"]="hideiy", ["zh"]="隐藏IY界面", ["summary"]="隐藏IY主界面", ["desc"]="Hides the main IY GUI", ["aliases"]={}, ["syntax"]="hideiy", ["params"]={}, ["category"]="interface", ["group"]="会话与展示", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="showiy", ["order"]=36, ["name"]="showiy", ["zh"]="显示IY界面", ["summary"]="重新显示IY", ["desc"]="Shows IY again", ["aliases"]={"unhideiy"}, ["syntax"]="showiy / unhideiy", ["params"]={}, ["category"]="interface", ["group"]="会话与展示", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="keepiy", ["order"]=37, ["name"]="keepiy", ["zh"]="保持IY常驻", ["summary"]="跨服务器传送时自动执行IY", ["desc"]="Auto execute IY when you teleport through servers", ["aliases"]={}, ["syntax"]="keepiy", ["params"]={}, ["category"]="settings", ["group"]="会话与展示", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="unkeepiy", ["order"]=38, ["name"]="unkeepiy", ["zh"]="取消保持IY", ["summary"]="禁用keepiy", ["desc"]="Disables keepiy", ["aliases"]={}, ["syntax"]="unkeepiy", ["params"]={}, ["category"]="settings", ["group"]="会话与展示", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="togglekeepiy", ["order"]=39, ["name"]="togglekeepiy", ["zh"]="切换保持IY", ["summary"]="切换keepiy", ["desc"]="Toggles keepiy", ["aliases"]={}, ["syntax"]="togglekeepiy", ["params"]={}, ["category"]="settings", ["group"]="会话与展示", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="removeads", ["order"]=40, ["name"]="removeads", ["zh"]="移除广告牌", ["summary"]="自动移除广告牌", ["desc"]="Automatically removes ad billboards", ["aliases"]={"adblock"}, ["syntax"]="removeads / adblock", ["params"]={}, ["category"]="visual", ["group"]="会话与展示", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="savegame", ["order"]=41, ["name"]="savegame", ["zh"]="保存游戏", ["summary"]="将当前游戏保存为文件", ["desc"]="Saves the game you are in to a file", ["aliases"]={"saveplace"}, ["syntax"]="savegame / saveplace", ["params"]={}, ["category"]="utility", ["group"]="会话与展示", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="clearerror", ["order"]=42, ["name"]="clearerror", ["zh"]="清除错误界面", ["summary"]="清除游戏踢出时的提示框和模糊效果", ["desc"]="Clears the annoying box and blur when a game kicks you", ["aliases"]={"clearerrors"}, ["syntax"]="clearerror", ["params"]={}, ["category"]="interface", ["group"]="会话与展示", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="antigameplaypaused", ["order"]=43, ["name"]="antigameplaypaused", ["zh"]="防加载暂停界面", ["summary"]="清除网络延迟加载资源时显示的提示框", ["desc"]="Clears the annoying box shown when a game is loading assets due to network lag", ["aliases"]={}, ["syntax"]="antigameplaypaused", ["params"]={}, ["category"]="interface", ["group"]="会话与展示", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="unantigameplaypaused", ["order"]=44, ["name"]="unantigameplaypaused", ["zh"]="取消防暂停界面", ["summary"]="禁用antigameplaypaused", ["desc"]="Disables antigameplaypaused", ["aliases"]={}, ["syntax"]="unantigameplaypaused", ["params"]={}, ["category"]="interface", ["group"]="会话与展示", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="clientantikick", ["order"]=45, ["name"]="clientantikick", ["zh"]="本地防踢", ["summary"]="阻止LocalScript踢出你", ["desc"]="Prevents LocalScripts from kicking you", ["aliases"]={"antikick"}, ["syntax"]="clientantikick / antikick (CLIENT)", ["params"]={}, ["category"]="utility", ["group"]="会话与展示", ["client"]=true, ["tool"]=false, ["annotation"]="CLIENT", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={"CLIENT 指令：仅在客户端生效，不复制到服务器。"}, ["examples"]={}, ["notes"]={}}, {["id"]="clientantiteleport", ["order"]=46, ["name"]="clientantiteleport", ["zh"]="本地防传送", ["summary"]="阻止LocalScript传送你", ["desc"]="Prevents LocalScripts from teleporting you", ["aliases"]={"antiteleport"}, ["syntax"]="clientantiteleport / antiteleport (CLIENT)", ["params"]={}, ["category"]="utility", ["group"]="会话与展示", ["client"]=true, ["tool"]=false, ["annotation"]="CLIENT", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={"CLIENT 指令：仅在客户端生效，不复制到服务器。"}, ["examples"]={}, ["notes"]={}}, {["id"]="allowrejoin", ["order"]=47, ["name"]="allowrejoin", ["zh"]="允许重连", ["summary"]="切换antiteleport是否允许你重新加入", ["desc"]="Toggles if antiteleport allows you to rejoin or not", ["aliases"]={"allowrj"}, ["syntax"]="allowrejoin / allowrj (CLIENT)", ["params"]={}, ["category"]="utility", ["group"]="会话与展示", ["client"]=true, ["tool"]=false, ["annotation"]="CLIENT", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={"CLIENT 指令：仅在客户端生效，不复制到服务器。"}, ["examples"]={}, ["notes"]={}}, {["id"]="cancelteleport", ["order"]=48, ["name"]="cancelteleport", ["zh"]="取消传送", ["summary"]="取消进行中的传送", ["desc"]="Cancels teleports in progress", ["aliases"]={"canceltp"}, ["syntax"]="cancelteleport / canceltp", ["params"]={}, ["category"]="movement", ["group"]="会话与展示", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="volume", ["order"]=49, ["name"]="volume", ["zh"]="游戏音量", ["summary"]="调整游戏音量，范围0到10", ["desc"]="Adjusts your game volume on a scale of 0 to 10", ["aliases"]={"vol"}, ["syntax"]="volume / vol [0-10]", ["params"]={{["raw"]="0-10", ["zh"]="数值", ["type"]="range", ["required"]=true, ["default"]=nil, ["defaultSource"]=nil, ["min"]=0, ["max"]=10, ["allowSpaces"]=false}}, ["category"]="settings", ["group"]="会话与展示", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="DESC 指定 0~10；handler 直接 args[1]/10 赋 MasterVolume，无 clamp，缺参会 nil 算术报错。"}}}, {["id"]="antilag", ["order"]=50, ["name"]="antilag", ["zh"]="降低画质提帧", ["summary"]="降低游戏画质以提升FPS", ["desc"]="Lowers game quality in an attempt to boost FPS", ["aliases"]={"boostfps", "lowgraphics"}, ["syntax"]="antilag / boostfps / lowgraphics", ["params"]={}, ["category"]="visual", ["group"]="会话与展示", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="unantilag", ["order"]=51, ["name"]="unantilag", ["zh"]="恢复画质", ["summary"]="（部分）禁用antilag", ["desc"]="(Partially) disables antilag", ["aliases"]={"unboostfps", "highgraphics", "unlowgraphics"}, ["syntax"]="unantilag / unboostfps / highgraphics", ["params"]={}, ["category"]="visual", ["group"]="会话与展示", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="setfpscap", ["order"]=52, ["name"]="setfpscap", ["zh"]="设置FPS上限", ["summary"]="设置FPS上限", ["desc"]="Sets FPS cap", ["aliases"]={"fpscap", "maxfps"}, ["syntax"]="setfpscap / fpscap [num]", ["params"]={{["raw"]="num", ["zh"]="数值", ["type"]="number", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="settings", ["group"]="会话与展示", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="removefpscap", ["order"]=53, ["name"]="removefpscap", ["zh"]="移除FPS上限", ["summary"]="将FPS上限设为1000", ["desc"]="Sets FPS cap to 1000", ["aliases"]={"unfpscap"}, ["syntax"]="removefpscap", ["params"]={}, ["category"]="settings", ["group"]="会话与展示", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="record", ["order"]=54, ["name"]="record", ["zh"]="录制游戏", ["summary"]="启动Roblox录像", ["desc"]="Starts Roblox recorder", ["aliases"]={"rec"}, ["syntax"]="record / rec", ["params"]={}, ["category"]="utility", ["group"]="会话与展示", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="screenshot", ["order"]=55, ["name"]="screenshot", ["zh"]="截图", ["summary"]="截取屏幕截图", ["desc"]="Takes a screenshot", ["aliases"]={"scrnshot"}, ["syntax"]="screenshot / scrnshot", ["params"]={}, ["category"]="utility", ["group"]="会话与展示", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="togglefullscreen", ["order"]=56, ["name"]="togglefullscreen", ["zh"]="切换全屏", ["summary"]="切换全屏模式", ["desc"]="Toggles fullscreen", ["aliases"]={"togglefs"}, ["syntax"]="togglefullscreen / togglefs", ["params"]={}, ["category"]="interface", ["group"]="会话与展示", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="notify", ["order"]=57, ["name"]="notify", ["zh"]="发送通知", ["summary"]="用给定文本给你发送通知", ["desc"]="Sends you a notification with the provided text", ["aliases"]={}, ["syntax"]="notify [text]", ["params"]={{["raw"]="text", ["zh"]="文本", ["type"]="text", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=true}}, ["category"]="utility", ["group"]="会话与展示", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="notify(getstring(1,args)) 将整个剩余文本作为通知内容，允许空格。"}}}, {["id"]="lastcommand", ["order"]=58, ["name"]="lastcommand", ["zh"]="重复上条指令", ["summary"]="执行上一次使用的指令", ["desc"]="Executes the previous command used", ["aliases"]={"lastcmd"}, ["syntax"]="lastcommand / lastcmd", ["params"]={}, ["category"]="utility", ["group"]="会话与展示", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="notifyping", ["order"]=59, ["name"]="notifyping", ["zh"]="通知延迟", ["summary"]="通知你的ping值", ["desc"]="Notify yourself your ping", ["aliases"]={"ping"}, ["syntax"]="notifyping / ping", ["params"]={}, ["category"]="utility", ["group"]="会话与展示", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="norender", ["order"]=60, ["name"]="norender", ["zh"]="关闭3D渲染", ["summary"]="禁用3D渲染以减少客户端CPU占用", ["desc"]="Disables 3D Rendering to decrease the amount of CPU the client uses", ["aliases"]={}, ["syntax"]="norender", ["params"]={}, ["category"]="visual", ["group"]="会话与展示", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="render", ["order"]=61, ["name"]="render", ["zh"]="开启3D渲染", ["summary"]="启用3D渲染", ["desc"]="Enables 3D Rendering", ["aliases"]={}, ["syntax"]="render", ["params"]={}, ["category"]="visual", ["group"]="会话与展示", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="2022materials", ["order"]=62, ["name"]="2022materials", ["zh"]="2022材质", ["summary"]="启用2022材质纹理", ["desc"]="Enables 2022 material textures", ["aliases"]={"use2022materials"}, ["syntax"]="2022materials / use2022materials", ["params"]={}, ["category"]="visual", ["group"]="会话与展示", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="un2022materials", ["order"]=63, ["name"]="un2022materials", ["zh"]="取消2022材质", ["summary"]="禁用2022材质纹理", ["desc"]="Disables 2022 material textures", ["aliases"]={"unuse2022materials"}, ["syntax"]="un2022materials / unuse2022materials", ["params"]={}, ["category"]="visual", ["group"]="会话与展示", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="alignmentkeys", ["order"]=64, ["name"]="alignmentkeys", ["zh"]="对齐键", ["summary"]="启用左右对齐键（逗号和句号）", ["desc"]="Enables the left and right alignment keys (comma and period)", ["aliases"]={}, ["syntax"]="alignmentkeys", ["params"]={}, ["category"]="settings", ["group"]="会话与展示", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="unalignmentkeys", ["order"]=65, ["name"]="unalignmentkeys", ["zh"]="取消对齐键", ["summary"]="禁用对齐键", ["desc"]="Disables the alignment keys", ["aliases"]={"noalignmentkeys"}, ["syntax"]="unalignmentkeys / noalignmentkeys", ["params"]={}, ["category"]="settings", ["group"]="会话与展示", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="ctrllock", ["order"]=66, ["name"]="ctrllock", ["zh"]="Ctrl锁定", ["summary"]="将Shiftlock绑定到左Ctrl", ["desc"]="Binds Shiftlock to LeftControl", ["aliases"]={}, ["syntax"]="ctrllock", ["params"]={}, ["category"]="settings", ["group"]="会话与展示", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="unctrllock", ["order"]=67, ["name"]="unctrllock", ["zh"]="恢复Shiftlock键", ["summary"]="将Shiftlock重新绑定到左Shift", ["desc"]="Re-binds Shiftlock to LeftShift", ["aliases"]={}, ["syntax"]="unctrllock", ["params"]={}, ["category"]="settings", ["group"]="会话与展示", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="exit", ["order"]=68, ["name"]="exit", ["zh"]="退出游戏", ["summary"]="退出游戏", ["desc"]="Exits the game", ["aliases"]={"shutdown", "leave"}, ["syntax"]="exit / shutdown / leave", ["params"]={}, ["category"]="utility", ["group"]="会话与展示", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="removecmd", ["order"]=69, ["name"]="removecmd", ["zh"]="移除指令", ["summary"]="移除一条指令直到脚本重载", ["desc"]="Removes a command until the script is reloaded", ["aliases"]={"deletecmd"}, ["syntax"]="removecmd / deletecmd", ["params"]={}, ["category"]="utility", ["group"]="会话与展示", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码核对", ["text"]="官方语法未声明参数，但源码会读取 args[1] 作为要移除的指令名。"}}}, {["id"]="breakloops", ["order"]=70, ["name"]="breakloops", ["zh"]="停止循环指令", ["summary"]="停止所有指令循环（;100^1^cmd）", ["desc"]="Stops any cmd loops (;100^1^cmd)", ["aliases"]={"break"}, ["syntax"]="breakloops / break (cmd loops)", ["params"]={}, ["category"]="utility", ["group"]="会话与展示", ["client"]=false, ["tool"]=false, ["annotation"]="cmd loops", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="noclip", ["order"]=71, ["name"]="noclip", ["zh"]="穿墙", ["summary"]="穿过物体", ["desc"]="Go through objects", ["aliases"]={}, ["syntax"]="noclip", ["params"]={}, ["category"]="movement", ["group"]="移动与飞行", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="unnoclip", ["order"]=72, ["name"]="unnoclip", ["zh"]="取消穿墙", ["summary"]="禁用noclip", ["desc"]="Disables noclip", ["aliases"]={"clip"}, ["syntax"]="unnoclip / clip", ["params"]={}, ["category"]="movement", ["group"]="移动与飞行", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="togglenoclip", ["order"]=73, ["name"]="togglenoclip", ["zh"]="切换穿墙", ["summary"]="切换noclip", ["desc"]="Toggles noclip", ["aliases"]={}, ["syntax"]="togglenoclip", ["params"]={}, ["category"]="movement", ["group"]="移动与飞行", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="fly", ["order"]=74, ["name"]="fly", ["zh"]="飞行", ["summary"]="让你飞行", ["desc"]="Makes you fly", ["aliases"]={}, ["syntax"]="fly [speed]", ["params"]={{["raw"]="speed", ["zh"]="速度", ["type"]="number", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="movement", ["group"]="移动与飞行", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="unfly", ["order"]=75, ["name"]="unfly", ["zh"]="取消飞行", ["summary"]="禁用飞行", ["desc"]="Disables fly", ["aliases"]={"nofly", "novfly", "unvehiclefly", "novehiclefly", "unvfly"}, ["syntax"]="unfly", ["params"]={}, ["category"]="movement", ["group"]="移动与飞行", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="togglefly", ["order"]=76, ["name"]="togglefly", ["zh"]="切换飞行", ["summary"]="切换飞行", ["desc"]="Toggles fly", ["aliases"]={}, ["syntax"]="togglefly", ["params"]={}, ["category"]="movement", ["group"]="移动与飞行", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="flyspeed", ["order"]=77, ["name"]="flyspeed", ["zh"]="飞行速度", ["summary"]="设置飞行速度（默认20）", ["desc"]="Set fly speed (default is 20)", ["aliases"]={"flysp"}, ["syntax"]="flyspeed [num]", ["params"]={{["raw"]="num", ["zh"]="数值", ["type"]="number", ["required"]=false, ["default"]="1", ["defaultSource"]="implementation", ["allowSpaces"]=false, ["defaultNote"]="官方说明写默认 20，源码行为为 1"}}, ["category"]="movement", ["group"]="移动与飞行", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="handler 用 args[1] or 1；全局初值 iyflyspeed=1。官方 DESC 写 default is 20，与此矛盾，记录实现默认 1。"}, {["source"]="官方源码核对", ["text"]="官方说明写默认 20，但 6.5 源码实现默认 1；两个官方来源不一致。"}}}, {["id"]="vehiclefly", ["order"]=78, ["name"]="vehiclefly", ["zh"]="载具飞行", ["summary"]="让你驾驶载具飞行", ["desc"]="Makes you fly in a vehicle", ["aliases"]={"vfly"}, ["syntax"]="vehiclefly / vfly [speed]", ["params"]={{["raw"]="speed", ["zh"]="速度", ["type"]="number", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="movement", ["group"]="移动与飞行", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="unvehiclefly", ["order"]=79, ["name"]="unvehiclefly", ["zh"]="取消载具飞行", ["summary"]="禁用载具飞行", ["desc"]="Disables vehicle fly", ["aliases"]={"unvfly"}, ["syntax"]="unvehiclefly / unvfly", ["params"]={}, ["category"]="movement", ["group"]="移动与飞行", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="vehicleflyspeed", ["order"]=80, ["name"]="vehicleflyspeed", ["zh"]="载具飞行速度", ["summary"]="设置载具飞行速度", ["desc"]="Set vehicle fly speed", ["aliases"]={"vflyspeed", "vflysp", "vehicleflysp"}, ["syntax"]="vehicleflyspeed / vflyspeed [num]", ["params"]={{["raw"]="num", ["zh"]="数值", ["type"]="number", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="movement", ["group"]="移动与飞行", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="cframefly", ["order"]=81, ["name"]="cframefly", ["zh"]="CFrame飞行", ["summary"]="让你飞行并绕过部分反作弊（支持移动端）", ["desc"]="Makes you fly, bypassing some anti cheats (works on mobile)", ["aliases"]={"cfly"}, ["syntax"]="cframefly / cfly [speed]", ["params"]={{["raw"]="speed", ["zh"]="速度", ["type"]="number", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="movement", ["group"]="移动与飞行", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={"支持移动端。"}, ["examples"]={}, ["notes"]={}}, {["id"]="uncframefly", ["order"]=82, ["name"]="uncframefly", ["zh"]="取消CFrame飞行", ["summary"]="禁用cfly", ["desc"]="Disables cfly", ["aliases"]={"uncfly"}, ["syntax"]="uncframefly / uncfly", ["params"]={}, ["category"]="movement", ["group"]="移动与飞行", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="cframeflyspeed", ["order"]=83, ["name"]="cframeflyspeed", ["zh"]="CFrame飞行速度", ["summary"]="设置cfly速度", ["desc"]="Sets cfly speed", ["aliases"]={"cflyspeed"}, ["syntax"]="cframeflyspeed / cflyspeed [num]", ["params"]={{["raw"]="num", ["zh"]="数值", ["type"]="number", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="movement", ["group"]="移动与飞行", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="qefly", ["order"]=84, ["name"]="qefly", ["zh"]="QE飞行热键", ["summary"]="启用或禁用飞行的Q和E热键", ["desc"]="Enables or disables the Q and E hotkeys for fly", ["aliases"]={"flyqe"}, ["syntax"]="qefly [true / false]", ["params"]={{["raw"]="true / false", ["zh"]="启用", ["type"]="boolean", ["required"]=false, ["default"]="true", ["defaultSource"]="implementation", ["allowSpaces"]=false}}, ["category"]="movement", ["group"]="移动与飞行", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="只有字面量 'false' 设为 false；缺参或任意其他值都设为 true（未用 parseBoolean）。"}}}, {["id"]="vehiclenoclip", ["order"]=85, ["name"]="vehiclenoclip", ["zh"]="载具穿墙", ["summary"]="关闭载具碰撞", ["desc"]="Turns off vehicle collision", ["aliases"]={"vnoclip"}, ["syntax"]="vehiclenoclip / vnoclip", ["params"]={}, ["category"]="movement", ["group"]="移动与飞行", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="vehicleclip", ["order"]=86, ["name"]="vehicleclip", ["zh"]="载具碰撞", ["summary"]="启用载具碰撞", ["desc"]="Enables vehicle collision", ["aliases"]={"vclip", "unvnoclip", "unvehiclenoclip"}, ["syntax"]="vehicleclip / vclip / unvnoclip", ["params"]={}, ["category"]="movement", ["group"]="移动与飞行", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="float", ["order"]=87, ["name"]="float", ["zh"]="悬浮", ["summary"]="在脚下生成平台使你浮空", ["desc"]="Spawns a platform beneath you causing you to float", ["aliases"]={"platform"}, ["syntax"]="float / platform", ["params"]={}, ["category"]="movement", ["group"]="移动与飞行", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="unfloat", ["order"]=88, ["name"]="unfloat", ["zh"]="取消悬浮", ["summary"]="移除平台", ["desc"]="Removes the platform", ["aliases"]={"noplatform", "nofloat", "unplatform"}, ["syntax"]="unfloat / noplatform", ["params"]={}, ["category"]="movement", ["group"]="移动与飞行", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="togglefloat", ["order"]=89, ["name"]="togglefloat", ["zh"]="切换悬浮", ["summary"]="切换悬浮", ["desc"]="Toggles float", ["aliases"]={}, ["syntax"]="togglefloat", ["params"]={}, ["category"]="movement", ["group"]="移动与飞行", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="swim", ["order"]=90, ["name"]="swim", ["zh"]="空中游泳", ["summary"]="让你在空中游泳", ["desc"]="Allows you to swim in the air", ["aliases"]={}, ["syntax"]="swim", ["params"]={}, ["category"]="movement", ["group"]="移动与飞行", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="unswim", ["order"]=91, ["name"]="unswim", ["zh"]="取消游泳", ["summary"]="停止随处游泳", ["desc"]="Stops you from swimming everywhere", ["aliases"]={"noswim"}, ["syntax"]="unswim / noswim", ["params"]={}, ["category"]="movement", ["group"]="移动与飞行", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="toggleswim", ["order"]=92, ["name"]="toggleswim", ["zh"]="切换游泳", ["summary"]="切换游泳", ["desc"]="Toggles swimming", ["aliases"]={}, ["syntax"]="toggleswim", ["params"]={}, ["category"]="movement", ["group"]="移动与飞行", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="setwaypoint", ["order"]=93, ["name"]="setwaypoint", ["zh"]="设置路径点", ["summary"]="在当前位置设置路径点", ["desc"]="Sets a waypoint at your position", ["aliases"]={"swp", "setwp", "spos", "saveposition", "savepos"}, ["syntax"]="setwaypoint / swp [name]", ["params"]={{["raw"]="name", ["zh"]="名称", ["type"]="text", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=true}}, ["category"]="movement", ["group"]="路径点", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="getstring(1,args) 作为 waypoint 名，允许空格；无名字时创建空名 waypoint。"}}}, {["id"]="waypointpos", ["order"]=94, ["name"]="waypointpos", ["zh"]="坐标路径点", ["summary"]="用指定坐标设置路径点", ["desc"]="Sets a waypoint with specified coordinates", ["aliases"]={"wpp", "setwaypointposition", "setpos", "setwaypointpos"}, ["syntax"]="waypointpos / wpp [name] [X Y Z]", ["params"]={{["raw"]="name", ["zh"]="名称", ["type"]="text", ["required"]=true, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}, {["raw"]="X Y Z", ["zh"]="坐标", ["type"]="vector3", ["required"]=true, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="movement", ["group"]="路径点", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="name 用 getstring(1,args) 吞掉包括坐标在内的全部参数（最终 WPName 也含 X Y Z 文本），坐标却从 args[2..4] 读取；名字含空格会让 X 读到空格后的词并触发 notify。故两者都必需且 name 不能含空格。"}}}, {["id"]="waypoints", ["order"]=95, ["name"]="waypoints", ["zh"]="路径点列表", ["summary"]="显示当前活动的路径点列表", ["desc"]="Shows a list of currently active waypoints", ["aliases"]={"positions"}, ["syntax"]="waypoints", ["params"]={}, ["category"]="movement", ["group"]="路径点", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="showwaypoints", ["order"]=96, ["name"]="showwaypoints", ["zh"]="显示路径点", ["summary"]="显示所有已设置的路径点", ["desc"]="Shows all currently set waypoints", ["aliases"]={"showwp", "showwps"}, ["syntax"]="showwaypoints / showwp", ["params"]={}, ["category"]="movement", ["group"]="路径点", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="hidewaypoints", ["order"]=97, ["name"]="hidewaypoints", ["zh"]="隐藏路径点", ["summary"]="隐藏已显示的路径点", ["desc"]="Hides shown waypoints", ["aliases"]={"hidewp", "hidewps"}, ["syntax"]="hidewaypoints / hidewp", ["params"]={}, ["category"]="movement", ["group"]="路径点", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="waypoint", ["order"]=98, ["name"]="waypoint", ["zh"]="传送到路径点", ["summary"]="将玩家传送到路径点", ["desc"]="Teleports player to a waypoint", ["aliases"]={"wp", "lpos", "loadposition", "loadpos"}, ["syntax"]="waypoint / wp [name]", ["params"]={{["raw"]="name", ["zh"]="名称", ["type"]="waypoint", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=true}}, ["category"]="movement", ["group"]="路径点", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="getstring(1,args) 作为 waypoint 名，允许空格。"}}}, {["id"]="tweenwaypoint", ["order"]=99, ["name"]="tweenwaypoint", ["zh"]="缓动到路径点", ["summary"]="平滑移动到路径点", ["desc"]="Tweens player to a waypoint", ["aliases"]={"twp"}, ["syntax"]="tweenwaypoint / twp [name]", ["params"]={{["raw"]="name", ["zh"]="名称", ["type"]="waypoint", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=true}}, ["category"]="movement", ["group"]="路径点", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="getstring(1,args) 作为 waypoint 名，允许空格。"}}}, {["id"]="walktowaypoint", ["order"]=100, ["name"]="walktowaypoint", ["zh"]="走向路径点", ["summary"]="让玩家走向路径点", ["desc"]="Walks player to a waypoint", ["aliases"]={"wtwp"}, ["syntax"]="walktowaypoint / wtwp [name]", ["params"]={{["raw"]="name", ["zh"]="名称", ["type"]="waypoint", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=true}}, ["category"]="movement", ["group"]="路径点", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="getstring(1,args) 作为 waypoint 名，允许空格。"}}}, {["id"]="deletewaypoint", ["order"]=101, ["name"]="deletewaypoint", ["zh"]="删除路径点", ["summary"]="删除一个路径点", ["desc"]="Deletes a waypoint", ["aliases"]={"dwp", "dpos", "deleteposition", "deletepos"}, ["syntax"]="deletewaypoint / dwp [name]", ["params"]={{["raw"]="name", ["zh"]="名称", ["type"]="waypoint", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=true}}, ["category"]="movement", ["group"]="路径点", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="getstring(1,args) 作为 waypoint 名删除，允许空格。"}}}, {["id"]="clearwaypoints", ["order"]=102, ["name"]="clearwaypoints", ["zh"]="清除路径点", ["summary"]="清除所有路径点", ["desc"]="Clears all waypoints", ["aliases"]={"cwp", "clearpositions", "cpos", "clearpos"}, ["syntax"]="clearwaypoints / cwp", ["params"]={}, ["category"]="movement", ["group"]="路径点", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="cleargamewaypoints", ["order"]=103, ["name"]="cleargamewaypoints", ["zh"]="清除游戏路径点", ["summary"]="清除当前游戏的所有路径点", ["desc"]="Clears all waypoints for the game you are in", ["aliases"]={"cgamewp"}, ["syntax"]="cleargamewaypoints / cgamewp", ["params"]={}, ["category"]="movement", ["group"]="路径点", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="goto", ["order"]=104, ["name"]="goto", ["zh"]="前往玩家", ["summary"]="前往某个玩家", ["desc"]="Go to a player", ["aliases"]={"to"}, ["syntax"]="goto [player] [request stream]", ["params"]={{["raw"]="player", ["zh"]="玩家", ["type"]="player", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}, {["raw"]="request stream", ["zh"]="等待流式加载", ["type"]="boolean", ["required"]=false, ["default"]="false", ["defaultSource"]="implementation", ["allowSpaces"]=false}}, ["category"]="movement", ["group"]="传送与定位", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="args[2] 用 parseBoolean；为 true 且 StreamingEnabled 时先 RequestStreamAroundAsync。loop 中 break，只取第一个 getPlayer 结果，不标 multi。"}}}, {["id"]="tweengoto", ["order"]=105, ["name"]="tweengoto", ["zh"]="缓动前往玩家", ["summary"]="平滑移动到某个玩家（绕过部分反作弊）", ["desc"]="Tween to a player (bypasses some anti cheats)", ["aliases"]={"tgoto", "tto", "tweento"}, ["syntax"]="tweengoto / tgoto [player]", ["params"]={{["raw"]="player", ["zh"]="玩家", ["type"]="player", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="movement", ["group"]="传送与定位", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="tweenspeed", ["order"]=106, ["name"]="tweenspeed", ["zh"]="缓动速度", ["summary"]="设置所有缓动指令的速度（默认1）", ["desc"]="Sets how fast all tween commands go (default is 1)", ["aliases"]={"tspeed"}, ["syntax"]="tweenspeed / tspeed [num]", ["params"]={{["raw"]="num", ["zh"]="数值", ["type"]="number", ["required"]=false, ["default"]="1", ["defaultSource"]="both", ["allowSpaces"]=false}}, ["category"]="settings", ["group"]="传送与定位", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="newSpeed = tonumber(args[1]) or 1；仅在 newSpeed > 0 时赋值。"}}}, {["id"]="vehiclegoto", ["order"]=107, ["name"]="vehiclegoto", ["zh"]="载具前往玩家", ["summary"]="驾驶载具前往某个玩家", ["desc"]="Go to a player while in a vehicle", ["aliases"]={"vgoto", "vtp", "vehicletp"}, ["syntax"]="vehiclegoto / vgoto [player]", ["params"]={{["raw"]="player", ["zh"]="玩家", ["type"]="player", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="movement", ["group"]="传送与定位", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="loopgoto", ["order"]=108, ["name"]="loopgoto", ["zh"]="循环前往玩家", ["summary"]="循环传送到某个玩家", ["desc"]="Loop teleport to a player", ["aliases"]={}, ["syntax"]="loopgoto [player] [distance] [delay]", ["params"]={{["raw"]="player", ["zh"]="玩家", ["type"]="player", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}, {["raw"]="distance", ["zh"]="距离", ["type"]="number", ["required"]=false, ["default"]="3", ["defaultSource"]="implementation", ["allowSpaces"]=false}, {["raw"]="delay", ["zh"]="延迟", ["type"]="number", ["required"]=false, ["default"]="0", ["defaultSource"]="implementation", ["allowSpaces"]=false}}, ["category"]="movement", ["group"]="传送与定位", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="distance 默认 3、delay 默认 0（args[2]/args[3]）。外层 getPlayer 循环内的 repeat 阻塞，实际只追第一个目标，不标 multi。"}}}, {["id"]="unloopgoto", ["order"]=109, ["name"]="unloopgoto", ["zh"]="取消循环前往", ["summary"]="停止传送到某个玩家", ["desc"]="Stops teleporting you to a player", ["aliases"]={"noloopgoto"}, ["syntax"]="unloopgoto", ["params"]={}, ["category"]="movement", ["group"]="传送与定位", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="pulsetp", ["order"]=110, ["name"]="pulsetp", ["zh"]="脉冲传送", ["summary"]="在指定时间内传送到某个玩家", ["desc"]="Teleports you to a player for a specified amount of time", ["aliases"]={"ptp"}, ["syntax"]="pulsetp / ptp [player] [seconds]", ["params"]={{["raw"]="player", ["zh"]="玩家", ["type"]="multi", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}, {["raw"]="seconds", ["zh"]="时长（秒）", ["type"]="number", ["required"]=false, ["default"]="1", ["defaultSource"]="implementation", ["allowSpaces"]=false}}, ["category"]="movement", ["group"]="传送与定位", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="遍历全部 getPlayer 结果，每个目标传送到其身边并等待 args[2]（默认 1 秒）后返回原位。"}}}, {["id"]="clientbring", ["order"]=111, ["name"]="clientbring", ["zh"]="拉取玩家", ["summary"]="把某个玩家带到你身边", ["desc"]="Bring a player", ["aliases"]={"cbring"}, ["syntax"]="clientbring / cbring [player] (CLIENT)", ["params"]={{["raw"]="player", ["zh"]="玩家", ["type"]="multi", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="movement", ["group"]="传送与定位", ["client"]=true, ["tool"]=false, ["annotation"]="CLIENT", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={"CLIENT 指令：仅在客户端生效，不复制到服务器。"}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="遍历全部 getPlayer 结果，把每个目标传送到自己附近。"}}}, {["id"]="loopbring", ["order"]=112, ["name"]="loopbring", ["zh"]="循环拉取玩家", ["summary"]="循环把某个玩家带到你身边（可用于击杀）", ["desc"]="Loop brings a player to you (useful for killing)", ["aliases"]={}, ["syntax"]="loopbring [player] [distance] [delay] (CLIENT)", ["params"]={{["raw"]="player", ["zh"]="玩家", ["type"]="multi", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}, {["raw"]="distance", ["zh"]="距离", ["type"]="number", ["required"]=false, ["default"]="3", ["defaultSource"]="implementation", ["allowSpaces"]=false}, {["raw"]="delay", ["zh"]="延迟", ["type"]="number", ["required"]=false, ["default"]="0", ["defaultSource"]="implementation", ["allowSpaces"]=false}}, ["category"]="movement", ["group"]="传送与定位", ["client"]=true, ["tool"]=false, ["annotation"]="CLIENT", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={"CLIENT 指令：仅在客户端生效，不复制到服务器。"}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="getPlayer 全部结果逐个 task.spawn 循环拉取；distance 参数对应 args[2]，delay 对应 args[3]，默认 3/0。"}}}, {["id"]="unloopbring", ["order"]=113, ["name"]="unloopbring", ["zh"]="取消循环拉取", ["summary"]="撤销loopbring", ["desc"]="Undoes loopbring", ["aliases"]={"noloopbring"}, ["syntax"]="unloopbring [player]", ["params"]={{["raw"]="player", ["zh"]="玩家", ["type"]="multi", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="movement", ["group"]="传送与定位", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="遍历全部 getPlayer 结果并逐个从 bringT 中移除目标。"}}}, {["id"]="freeze", ["order"]=114, ["name"]="freeze", ["zh"]="冻结玩家", ["summary"]="冻结某个玩家", ["desc"]="Freezes a player", ["aliases"]={"fr"}, ["syntax"]="freeze / fr [player] (CLIENT)", ["params"]={{["raw"]="player", ["zh"]="玩家", ["type"]="multi", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="player", ["group"]="传送与定位", ["client"]=true, ["tool"]=false, ["annotation"]="CLIENT", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={"CLIENT 指令：仅在客户端生效，不复制到服务器。"}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="遍历全部 getPlayer 结果并锚定每个目标的全部 BasePart。"}}}, {["id"]="freezeanims", ["order"]=115, ["name"]="freezeanims", ["zh"]="冻结动画", ["summary"]="冻结或暂停你的动画，对默认动画无效", ["desc"]="Freezes your animations / pauses your animations - Does not work on default animations", ["aliases"]={}, ["syntax"]="freezeanims", ["params"]={}, ["category"]="player", ["group"]="传送与定位", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={"不适用于默认动画。"}, ["examples"]={}, ["notes"]={}}, {["id"]="unfreezeanims", ["order"]=116, ["name"]="unfreezeanims", ["zh"]="解除动画冻结", ["summary"]="解冻或播放你的动画", ["desc"]="Unfreezes your animations / plays your animations", ["aliases"]={}, ["syntax"]="unfreezeanims", ["params"]={}, ["category"]="player", ["group"]="传送与定位", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="thaw", ["order"]=117, ["name"]="thaw", ["zh"]="解冻玩家", ["summary"]="解冻某个玩家", ["desc"]="Unfreezes a player", ["aliases"]={"unfr", "unfreeze"}, ["syntax"]="thaw / unfr [player] (CLIENT)", ["params"]={{["raw"]="player", ["zh"]="玩家", ["type"]="multi", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="player", ["group"]="传送与定位", ["client"]=true, ["tool"]=false, ["annotation"]="CLIENT", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={"CLIENT 指令：仅在客户端生效，不复制到服务器。"}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="遍历全部 getPlayer 结果并取消每个目标所有 BasePart 的锚定。"}}}, {["id"]="anchor", ["order"]=118, ["name"]="anchor", ["zh"]="锚定角色", ["summary"]="锚定你角色的RootPart", ["desc"]="Anchors your characters RootPart", ["aliases"]={}, ["syntax"]="anchor", ["params"]={}, ["category"]="player", ["group"]="传送与定位", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="unanchor", ["order"]=119, ["name"]="unanchor", ["zh"]="取消锚定", ["summary"]="取消锚定你角色的RootPart", ["desc"]="Unanchors your characters RootPart", ["aliases"]={}, ["syntax"]="unanchor", ["params"]={}, ["category"]="player", ["group"]="传送与定位", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="tpposition", ["order"]=120, ["name"]="tpposition", ["zh"]="传送到坐标", ["summary"]="把你传送到指定坐标", ["desc"]="Teleports you to certain coordinates", ["aliases"]={"tppos"}, ["syntax"]="tpposition / tppos [X Y Z]", ["params"]={{["raw"]="X Y Z", ["zh"]="坐标", ["type"]="vector3", ["required"]=true, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="movement", ["group"]="传送与定位", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="tp_pos_checks 要求至少 3 个参数，否则返回 nil 并在 root.CFrame 处报错；[X Y Z] 必需。"}}}, {["id"]="tweentpposition", ["order"]=121, ["name"]="tweentpposition", ["zh"]="缓动到坐标", ["summary"]="平滑移动到指定坐标（绕过部分反作弊）", ["desc"]="Tween to coordinates (bypasses some anti cheats)", ["aliases"]={"ttppos"}, ["syntax"]="tweentpposition / ttppos [X Y Z]", ["params"]={{["raw"]="X Y Z", ["zh"]="坐标", ["type"]="vector3", ["required"]=true, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="movement", ["group"]="传送与定位", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="tp_pos_checks 要求至少 3 个参数；[X Y Z] 必需。"}}}, {["id"]="offset", ["order"]=122, ["name"]="offset", ["zh"]="坐标偏移", ["summary"]="按指定坐标偏移你", ["desc"]="Offsets you by certain coordinates", ["aliases"]={}, ["syntax"]="offset [X Y Z]", ["params"]={{["raw"]="X Y Z", ["zh"]="坐标", ["type"]="vector3", ["required"]=true, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="movement", ["group"]="传送与定位", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="tp_pos_checks 要求 #enlist >= 3，否则返回 nil 并在调用方报错；[X Y Z] 必需。"}}}, {["id"]="tweenoffset", ["order"]=123, ["name"]="tweenoffset", ["zh"]="缓动偏移", ["summary"]="平滑偏移（绕过部分反作弊）", ["desc"]="Tween offset (bypasses some anti cheats)", ["aliases"]={"toffset"}, ["syntax"]="tweenoffset / toffset [X Y Z]", ["params"]={{["raw"]="X Y Z", ["zh"]="坐标", ["type"]="vector3", ["required"]=true, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="movement", ["group"]="传送与定位", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="tp_pos_checks 要求 #enlist >= 3；[X Y Z] 必需。"}}}, {["id"]="thru", ["order"]=124, ["name"]="thru", ["zh"]="向前传送", ["summary"]="向前传送指定stud数量", ["desc"]="Teleports you [num] studs ahead of where your character is facing", ["aliases"]={}, ["syntax"]="thru [num] [mode]", ["params"]={{["raw"]="num", ["zh"]="数值", ["type"]="number", ["required"]=false, ["default"]="5", ["defaultSource"]="implementation", ["allowSpaces"]=false}, {["raw"]="mode", ["zh"]="朝向模式", ["type"]="boolean", ["required"]=false, ["default"]="false", ["defaultSource"]="implementation", ["allowSpaces"]=false}}, ["category"]="movement", ["group"]="传送与定位", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="thudistance = tonumber(args[1]) or 5；mode = parseBoolean(args[2]) or false。mode 为 true 时用 LookVector CFrame，否则 PivotTo；官方 DESC 未说明 mode。"}}}, {["id"]="notifyposition", ["order"]=125, ["name"]="notifyposition", ["zh"]="坐标通知", ["summary"]="通知某个角色的坐标", ["desc"]="Notifies you the coordinates of a character", ["aliases"]={"notifypos", "getpos", "getposition"}, ["syntax"]="notifyposition / notifypos [player]", ["params"]={{["raw"]="player", ["zh"]="玩家", ["type"]="multi", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="utility", ["group"]="传送与定位", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="遍历 getPlayer 全部结果并逐个 notify 坐标；无参数时 getPlayer 返回 speaker。"}}}, {["id"]="copyposition", ["order"]=126, ["name"]="copyposition", ["zh"]="复制坐标", ["summary"]="复制某个角色的坐标到剪贴板", ["desc"]="Copies the coordinates of a character to your clipboard", ["aliases"]={"copypos"}, ["syntax"]="copyposition / copypos [player]", ["params"]={{["raw"]="player", ["zh"]="玩家", ["type"]="player", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="utility", ["group"]="传送与定位", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="walktoposition", ["order"]=127, ["name"]="walktoposition", ["zh"]="走向坐标", ["summary"]="让你走向指定坐标", ["desc"]="Makes you walk to a coordinate", ["aliases"]={"walktopos"}, ["syntax"]="walktoposition / walktopos [X Y Z]", ["params"]={{["raw"]="X Y Z", ["zh"]="坐标", ["type"]="vector3", ["required"]=true, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="movement", ["group"]="传送与定位", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="直接 Vector3.new(args[1],args[2],args[3]) 赋 WalkToPoint，缺 [X Y Z] 会报错。"}}}, {["id"]="spawnpoint", ["order"]=128, ["name"]="spawnpoint", ["zh"]="设置重生点", ["summary"]="设置你重生时使用的位置", ["desc"]="Sets a position where you will spawn", ["aliases"]={"spawn"}, ["syntax"]="spawnpoint / spawn [delay]", ["params"]={{["raw"]="delay", ["zh"]="延迟", ["type"]="number", ["required"]=false, ["default"]="0.1", ["defaultSource"]="implementation", ["allowSpaces"]=false}}, ["category"]="movement", ["group"]="传送与定位", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="spDelay = tonumber(args[1]) or 0.1。"}}}, {["id"]="nospawnpoint", ["order"]=129, ["name"]="nospawnpoint", ["zh"]="移除重生点", ["summary"]="移除你的自定义重生点", ["desc"]="Removes your custom spawn point", ["aliases"]={"nospawn", "removespawnpoint"}, ["syntax"]="nospawnpoint / nospawn", ["params"]={}, ["category"]="movement", ["group"]="传送与定位", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="flashback", ["order"]=130, ["name"]="flashback", ["zh"]="回到死亡点", ["summary"]="传送到你上次死亡的位置", ["desc"]="Teleports you to where you last died", ["aliases"]={"diedtp"}, ["syntax"]="flashback / diedtp", ["params"]={}, ["category"]="movement", ["group"]="传送与定位", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="walltp", ["order"]=131, ["name"]="walltp", ["zh"]="翻墙传送", ["summary"]="碰到墙时传送到墙上方或越过它", ["desc"]="Teleports you above/over any wall you run into", ["aliases"]={}, ["syntax"]="walltp", ["params"]={}, ["category"]="movement", ["group"]="传送与定位", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="nowalltp", ["order"]=132, ["name"]="nowalltp", ["zh"]="取消翻墙传送", ["summary"]="禁用walltp", ["desc"]="Disables walltp", ["aliases"]={"unwalltp"}, ["syntax"]="nowalltp / unwalltp", ["params"]={}, ["category"]="movement", ["group"]="传送与定位", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="teleporttool", ["order"]=133, ["name"]="teleporttool", ["zh"]="传送工具", ["summary"]="给你一个传送工具", ["desc"]="Gives you a teleport tool", ["aliases"]={"tptool"}, ["syntax"]="teleporttool / tptool", ["params"]={}, ["category"]="movement", ["group"]="传送与定位", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="tweentptool", ["order"]=134, ["name"]="tweentptool", ["zh"]="缓动传送工具", ["summary"]="给你一个缓动传送工具", ["desc"]="Gives you a tween teleport tool", ["aliases"]={"tweenteleporttool", "ttptool", "twtptool"}, ["syntax"]="tweentptool / tweenteleporttool", ["params"]={}, ["category"]="movement", ["group"]="传送与定位", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="logs", ["order"]=135, ["name"]="logs", ["zh"]="日志界面", ["summary"]="打开日志GUI", ["desc"]="Opens the logs GUI", ["aliases"]={}, ["syntax"]="logs", ["params"]={}, ["category"]="utility", ["group"]="聊天与日志", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="chatlogs", ["order"]=136, ["name"]="chatlogs", ["zh"]="聊天日志", ["summary"]="记录人们说的或私聊的内容", ["desc"]="Log what people say or whisper", ["aliases"]={"clogs"}, ["syntax"]="chatlogs / clogs", ["params"]={}, ["category"]="utility", ["group"]="聊天与日志", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="joinlogs", ["order"]=137, ["name"]="joinlogs", ["zh"]="加入日志", ["summary"]="记录玩家加入", ["desc"]="Log when people join", ["aliases"]={"jlogs"}, ["syntax"]="joinlogs / jlogs", ["params"]={}, ["category"]="utility", ["group"]="聊天与日志", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="savelogs", ["order"]=138, ["name"]="savelogs", ["zh"]="保存日志", ["summary"]="将控制台中的所有日志或文本保存", ["desc"]="Saves all logs/text in console", ["aliases"]={"saveclogs", "saveconsolelogs"}, ["syntax"]="savelogs", ["params"]={}, ["category"]="utility", ["group"]="聊天与日志", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="chatlogswebhook", ["order"]=139, ["name"]="chatlogswebhook", ["zh"]="聊天日志Webhook", ["summary"]="设置聊天日志发送到的Discord Webhook（不填URL则禁用）", ["desc"]="Set a Discord webhook for chatlogs to go to (provide no URL to disable this)", ["aliases"]={"logswebhook"}, ["syntax"]="chatlogswebhook / logswebhook [url]", ["params"]={{["raw"]="url", ["zh"]="Webhook URL", ["type"]="text", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="utility", ["group"]="聊天与日志", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="只取 args[1] 作为 webhook；不调用 getstring，URL 中空格会被拆词。无 URL 时置 nil 以禁用（与 DESC 相符）。"}}}, {["id"]="chat", ["order"]=140, ["name"]="chat", ["zh"]="发送聊天", ["summary"]="让你发送一条聊天消息（可能绕过禁言）", ["desc"]="Makes you chat a string (possible mute bypass)", ["aliases"]={"say"}, ["syntax"]="chat / say [text]", ["params"]={{["raw"]="text", ["zh"]="文本", ["type"]="text", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=true}}, ["category"]="interface", ["group"]="聊天与日志", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="getstring(1,args) 将剩余全部词拼成聊天文本，允许空格。"}}}, {["id"]="parrot", ["order"]=141, ["name"]="parrot", ["zh"]="复读玩家聊天", ["summary"]="复制并聊天别人说的话", ["desc"]="Copy and chat what anyone says", ["aliases"]={}, ["syntax"]="parrot", ["params"]={}, ["category"]="interface", ["group"]="聊天与日志", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="unparrot", ["order"]=142, ["name"]="unparrot", ["zh"]="取消复读", ["summary"]="撤销parrot", ["desc"]="Undoes parrot", ["aliases"]={}, ["syntax"]="unparrot", ["params"]={}, ["category"]="interface", ["group"]="聊天与日志", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="vsay", ["order"]=143, ["name"]="vsay", ["zh"]="无审查发言", ["summary"]="说出任何不被审查的话", ["desc"]="Say anything uncensored", ["aliases"]={}, ["syntax"]="vsay [text] (CLIENT)", ["params"]={{["raw"]="text", ["zh"]="文本", ["type"]="text", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=true}}, ["category"]="interface", ["group"]="聊天与日志", ["client"]=true, ["tool"]=false, ["annotation"]="CLIENT", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={"CLIENT 指令：仅在客户端生效，不复制到服务器。"}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="getstring(1,args) 作为聊天文本，允许空格。"}}}, {["id"]="spam", ["order"]=144, ["name"]="spam", ["zh"]="刷屏", ["summary"]="让你在聊天中刷屏", ["desc"]="Makes you spam the chat", ["aliases"]={}, ["syntax"]="spam [text]", ["params"]={{["raw"]="text", ["zh"]="文本", ["type"]="text", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=true}}, ["category"]="interface", ["group"]="聊天与日志", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="getstring(1,args) 作为刷屏文本，允许空格。"}}}, {["id"]="unspam", ["order"]=145, ["name"]="unspam", ["zh"]="取消刷屏", ["summary"]="关闭spam", ["desc"]="Turns off spam", ["aliases"]={"nospam"}, ["syntax"]="unspam / nospam", ["params"]={}, ["category"]="interface", ["group"]="聊天与日志", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="whisper", ["order"]=146, ["name"]="whisper", ["zh"]="私聊", ["summary"]="让你向某人私聊一条消息（可能绕过禁言）", ["desc"]="Makes you whisper a string to someone (possible mute bypass)", ["aliases"]={"pm"}, ["syntax"]="whisper / pm [player] [text]", ["params"]={{["raw"]="player", ["zh"]="玩家", ["type"]="multi", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}, {["raw"]="text", ["zh"]="文本", ["type"]="text", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=true}}, ["category"]="interface", ["group"]="聊天与日志", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="getPlayer(args[1]) 全部结果逐个 /w；文本由 getstring(2,args) 拼接，允许空格。"}}}, {["id"]="pmspam", ["order"]=147, ["name"]="pmspam", ["zh"]="私聊刷屏", ["summary"]="向某个玩家刷私聊", ["desc"]="Makes you spam a players whispers", ["aliases"]={}, ["syntax"]="pmspam [player] [text]", ["params"]={{["raw"]="player", ["zh"]="玩家", ["type"]="multi", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}, {["raw"]="text", ["zh"]="文本", ["type"]="text", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=true}}, ["category"]="interface", ["group"]="聊天与日志", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="getPlayer(args[1]) 全部结果逐个私聊；文本用 getstring(2,args)，允许空格。"}}}, {["id"]="unpmspam", ["order"]=148, ["name"]="unpmspam", ["zh"]="取消私聊刷屏", ["summary"]="关闭pmspam", ["desc"]="Turns off pm spam", ["aliases"]={"nopmspam"}, ["syntax"]="unpmspam / nopmspam [player]", ["params"]={{["raw"]="player", ["zh"]="玩家", ["type"]="multi", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="interface", ["group"]="聊天与日志", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="遍历全部 getPlayer 结果并停止对每个目标的私聊刷屏（实现上从 pmspamming 中逐个移除）。"}}}, {["id"]="spamspeed", ["order"]=149, ["name"]="spamspeed", ["zh"]="刷屏速度", ["summary"]="设置刷屏速度（默认1）", ["desc"]="How quickly you spam (default is 1)", ["aliases"]={}, ["syntax"]="spamspeed [num]", ["params"]={{["raw"]="num", ["zh"]="数值", ["type"]="number", ["required"]=false, ["default"]="1", ["defaultSource"]="both", ["allowSpaces"]=false}}, ["category"]="settings", ["group"]="聊天与日志", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="args[1] or 1；仅 isNumber 时写 spamspeed。"}}}, {["id"]="bubblechat", ["order"]=150, ["name"]="bubblechat", ["zh"]="气泡聊天", ["summary"]="为你的客户端启用气泡聊天", ["desc"]="Enables bubble chat for your client", ["aliases"]={}, ["syntax"]="bubblechat (CLIENT)", ["params"]={}, ["category"]="interface", ["group"]="聊天与日志", ["client"]=true, ["tool"]=false, ["annotation"]="CLIENT", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={"CLIENT 指令：仅在客户端生效，不复制到服务器。"}, ["examples"]={}, ["notes"]={}}, {["id"]="unbubblechat", ["order"]=151, ["name"]="unbubblechat", ["zh"]="取消气泡聊天", ["summary"]="禁用bubblechat指令", ["desc"]="Disables the bubblechat command", ["aliases"]={"nobubblechat"}, ["syntax"]="unbubblechat / nobubblechat", ["params"]={}, ["category"]="interface", ["group"]="聊天与日志", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="chatwindow", ["order"]=152, ["name"]="chatwindow", ["zh"]="聊天窗口", ["summary"]="为你的客户端启用聊天窗口", ["desc"]="Enables the chat window for your client", ["aliases"]={}, ["syntax"]="chatwindow", ["params"]={}, ["category"]="interface", ["group"]="聊天与日志", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="unchatwindow", ["order"]=153, ["name"]="unchatwindow", ["zh"]="隐藏聊天窗口", ["summary"]="为你的客户端禁用聊天窗口", ["desc"]="Disables the chat window for your client", ["aliases"]={"nochatwindow"}, ["syntax"]="unchatwindow / nochatwindow", ["params"]={}, ["category"]="interface", ["group"]="聊天与日志", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="darkchat", ["order"]=154, ["name"]="darkchat", ["zh"]="深色聊天", ["summary"]="让你的客户端聊天窗口变暗", ["desc"]="Makes the chat window dark for your client", ["aliases"]={}, ["syntax"]="darkchat", ["params"]={}, ["category"]="interface", ["group"]="聊天与日志", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="listento", ["order"]=155, ["name"]="listento", ["zh"]="监听附近语音", ["summary"]="收听某个玩家周围区域，可窃听语音聊天", ["desc"]="Listens to the area around a player. Can also eavesdrop with voice chat", ["aliases"]={}, ["syntax"]="listento [player]", ["params"]={{["raw"]="player", ["zh"]="玩家", ["type"]="player", ["required"]=true, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="interface", ["group"]="聊天与日志", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="先执行 unlistento，if not args[1] then return end；之后只用 getPlayer(args[1])[1]。"}}}, {["id"]="unlistento", ["order"]=156, ["name"]="unlistento", ["zh"]="取消监听", ["summary"]="禁用listento", ["desc"]="Disables listento", ["aliases"]={}, ["syntax"]="unlistento", ["params"]={}, ["category"]="interface", ["group"]="聊天与日志", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="muteallvoices", ["order"]=157, ["name"]="muteallvoices", ["zh"]="全员静音", ["summary"]="静音所有玩家的语音聊天", ["desc"]="Mutes voice chat for all players", ["aliases"]={"muteallvcs"}, ["syntax"]="muteallvoices / muteallvcs", ["params"]={}, ["category"]="interface", ["group"]="聊天与日志", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="unmuteallvoices", ["order"]=158, ["name"]="unmuteallvoices", ["zh"]="全员取消静音", ["summary"]="取消所有玩家语音聊天的静音", ["desc"]="Unmutes voice chat for all players", ["aliases"]={"unmuteallvcs"}, ["syntax"]="unmuteallvoices / unmuteallvcs", ["params"]={}, ["category"]="interface", ["group"]="聊天与日志", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="mutevc", ["order"]=159, ["name"]="mutevc", ["zh"]="静音玩家语音", ["summary"]="静音某个玩家的语音聊天", ["desc"]="Mutes the voice chat of a player", ["aliases"]={}, ["syntax"]="mutevc [player]", ["params"]={{["raw"]="player", ["zh"]="玩家", ["type"]="multi", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="interface", ["group"]="聊天与日志", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="遍历全部 getPlayer 结果并逐个 SubscribePause(UserId,true)（跳过 speaker）。"}}}, {["id"]="unmutevc", ["order"]=160, ["name"]="unmutevc", ["zh"]="取消玩家语音静音", ["summary"]="取消某个玩家语音聊天的静音", ["desc"]="Unmutes the voice chat of a player", ["aliases"]={}, ["syntax"]="unmutevc [player]", ["params"]={{["raw"]="player", ["zh"]="玩家", ["type"]="multi", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="interface", ["group"]="聊天与日志", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="遍历全部 getPlayer 结果并逐个 SubscribePause(UserId,false)（跳过 speaker）。"}}}, {["id"]="phonebook", ["order"]=161, ["name"]="phonebook", ["zh"]="语音电话簿", ["summary"]="打开Roblox电话簿UI呼叫好友，需启用语音聊天", ["desc"]="Prompts the Roblox phonebook UI to let you call your friends. Needs voice chat enabled", ["aliases"]={"call"}, ["syntax"]="phonebook / call", ["params"]={}, ["category"]="interface", ["group"]="聊天与日志", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="esp", ["order"]=162, ["name"]="esp", ["zh"]="玩家透视", ["summary"]="查看所有玩家及其状态", ["desc"]="View all players and their status", ["aliases"]={}, ["syntax"]="esp", ["params"]={}, ["category"]="visual", ["group"]="ESP 与透视", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="espteam", ["order"]=163, ["name"]="espteam", ["zh"]="队伍透视", ["summary"]="ESP，队友绿色、敌人红色", ["desc"]="ESP but teammates are green and enemies are red", ["aliases"]={}, ["syntax"]="espteam", ["params"]={}, ["category"]="visual", ["group"]="ESP 与透视", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="noesp", ["order"]=164, ["name"]="noesp", ["zh"]="关闭透视", ["summary"]="移除ESP", ["desc"]="Removes ESP", ["aliases"]={"unesp", "unespteam"}, ["syntax"]="noesp / unesp / unespteam", ["params"]={}, ["category"]="visual", ["group"]="ESP 与透视", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="esptransparency", ["order"]=165, ["name"]="esptransparency", ["zh"]="透视透明度", ["summary"]="调整与ESP相关指令的透明度", ["desc"]="Changes the transparency of ESP related commands", ["aliases"]={}, ["syntax"]="esptransparency [number]", ["params"]={{["raw"]="number", ["zh"]="数值", ["type"]="number", ["required"]=false, ["default"]="0.3", ["defaultSource"]="implementation", ["allowSpaces"]=false}}, ["category"]="visual", ["group"]="ESP 与透视", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="tonumber(args[1]) or 0.3；handler 无 0~1 显式范围校验。"}}}, {["id"]="partesp", ["order"]=166, ["name"]="partesp", ["zh"]="部件透视", ["summary"]="高亮某个部件", ["desc"]="Highlights a part", ["aliases"]={}, ["syntax"]="partesp [part name]", ["params"]={{["raw"]="part name", ["zh"]="部件名称", ["type"]="part", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=true}}, ["category"]="visual", ["group"]="ESP 与透视", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="getstring(1,args):lower() 作为部件名，允许空格。"}}}, {["id"]="unpartesp", ["order"]=167, ["name"]="unpartesp", ["zh"]="取消部件透视", ["summary"]="移除partesp", ["desc"]="Removes partesp", ["aliases"]={"nopartesp"}, ["syntax"]="unpartesp / nopartesp [part name]", ["params"]={{["raw"]="part name", ["zh"]="部件名称", ["type"]="part", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=true}}, ["category"]="visual", ["group"]="ESP 与透视", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="getstring(1,args):lower() 作为部件名，允许空格。"}}}, {["id"]="chams", ["order"]=168, ["name"]="chams", ["zh"]="无字透视", ["summary"]="ESP但没有文字遮挡", ["desc"]="ESP but without text in the way", ["aliases"]={}, ["syntax"]="chams", ["params"]={}, ["category"]="visual", ["group"]="ESP 与透视", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="nochams", ["order"]=169, ["name"]="nochams", ["zh"]="关闭无字透视", ["summary"]="移除chams", ["desc"]="Removes chams", ["aliases"]={"unchams"}, ["syntax"]="nochams / unchams", ["params"]={}, ["category"]="visual", ["group"]="ESP 与透视", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="locate", ["order"]=170, ["name"]="locate", ["zh"]="定位玩家", ["summary"]="查看单个玩家及其状态", ["desc"]="View a single player and their status", ["aliases"]={}, ["syntax"]="locate [player]", ["params"]={{["raw"]="player", ["zh"]="玩家", ["type"]="multi", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="visual", ["group"]="ESP 与透视", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={";locate noob,noob2,bob", ";locate -age15"}, ["notes"]={{["source"]="官方源码", ["text"]="遍历全部 getPlayer 结果，为每个玩家调用 Locate；官方文档允许逗号多选。"}}}, {["id"]="unlocate", ["order"]=171, ["name"]="unlocate", ["zh"]="取消定位", ["summary"]="移除locate", ["desc"]="Removes locate", ["aliases"]={"nolocate"}, ["syntax"]="unlocate / nolocate [player]", ["params"]={{["raw"]="player", ["zh"]="玩家", ["type"]="multi", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="visual", ["group"]="ESP 与透视", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="有参数时遍历全部 getPlayer 结果并删除对应 _LC；无参数时清掉所有 _LC。"}}}, {["id"]="xray", ["order"]=172, ["name"]="xray", ["zh"]="透视墙", ["summary"]="让工作区所有部件透明", ["desc"]="Makes all parts in workspace transparent", ["aliases"]={}, ["syntax"]="xray", ["params"]={}, ["category"]="visual", ["group"]="ESP 与透视", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="unxray", ["order"]=173, ["name"]="unxray", ["zh"]="关闭透视墙", ["summary"]="恢复工作区所有部件的透明度", ["desc"]="Restores transparency to all parts in workspace", ["aliases"]={"noxray"}, ["syntax"]="unxray / noxray", ["params"]={}, ["category"]="visual", ["group"]="ESP 与透视", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="loopxray", ["order"]=174, ["name"]="loopxray", ["zh"]="循环透视墙", ["summary"]="让工作区所有部件透明并循环", ["desc"]="Makes all parts in workspace transparent but looped", ["aliases"]={}, ["syntax"]="loopxray", ["params"]={}, ["category"]="visual", ["group"]="ESP 与透视", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="unloopxray", ["order"]=175, ["name"]="unloopxray", ["zh"]="取消循环透视", ["summary"]="取消xray循环", ["desc"]="Unloops xray", ["aliases"]={}, ["syntax"]="unloopxray", ["params"]={}, ["category"]="visual", ["group"]="ESP 与透视", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="togglexray", ["order"]=176, ["name"]="togglexray", ["zh"]="切换透视墙", ["summary"]="切换xray", ["desc"]="Toggles xray", ["aliases"]={}, ["syntax"]="togglexray", ["params"]={}, ["category"]="visual", ["group"]="ESP 与透视", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="view", ["order"]=177, ["name"]="view", ["zh"]="查看玩家", ["summary"]="查看某个玩家", ["desc"]="View a player", ["aliases"]={"spectate"}, ["syntax"]="view / spectate [player]", ["params"]={{["raw"]="player", ["zh"]="玩家", ["type"]="player", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="visual", ["group"]="镜头与视角", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="viewpart", ["order"]=178, ["name"]="viewpart", ["zh"]="查看部件", ["summary"]="查看某个部件", ["desc"]="View a part", ["aliases"]={"viewp"}, ["syntax"]="viewpart / viewp [part name]", ["params"]={{["raw"]="part name", ["zh"]="部件名称", ["type"]="part", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=true}}, ["category"]="visual", ["group"]="镜头与视角", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="getstring(1,args):lower() 作为部件名，允许空格。"}}}, {["id"]="unview", ["order"]=179, ["name"]="unview", ["zh"]="取消查看", ["summary"]="停止查看玩家或部件", ["desc"]="Stops viewing player/part", ["aliases"]={"unspectate"}, ["syntax"]="unview / unspectate", ["params"]={}, ["category"]="visual", ["group"]="镜头与视角", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="freecam", ["order"]=180, ["name"]="freecam", ["zh"]="自由镜头", ["summary"]="让你在游戏中自由移动镜头", ["desc"]="Allows you to freely move camera around the game", ["aliases"]={"fcam", "fc"}, ["syntax"]="freecam / fcam / fc", ["params"]={}, ["category"]="visual", ["group"]="镜头与视角", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="freecampos", ["order"]=181, ["name"]="freecampos", ["zh"]="镜头到坐标", ["summary"]="移动或打开自由镜头到指定位置", ["desc"]="Moves / opens freecam in a certain position", ["aliases"]={"fcpos", "fcp", "freecamposition", "fcposition"}, ["syntax"]="freecampos / fcpos [X Y Z]", ["params"]={{["raw"]="X Y Z", ["zh"]="坐标", ["type"]="vector3", ["required"]=true, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="visual", ["group"]="镜头与视角", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="仅检查 args[1] 后立即 CFrame.new(args[1],args[2],args[3])；[X Y Z] 三个分量需齐全。"}}}, {["id"]="freecamwaypoint", ["order"]=182, ["name"]="freecamwaypoint", ["zh"]="镜头到路径点", ["summary"]="移动或打开自由镜头到路径点", ["desc"]="Moves / opens freecam to a waypoint", ["aliases"]={"fcwp"}, ["syntax"]="freecamwaypoint / fcwp [name]", ["params"]={{["raw"]="name", ["zh"]="名称", ["type"]="waypoint", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=true}}, ["category"]="visual", ["group"]="镜头与视角", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="getstring(1,args):lower() 作为 waypoint 名，允许空格。"}}}, {["id"]="freecamgoto", ["order"]=183, ["name"]="freecamgoto", ["zh"]="镜头到玩家", ["summary"]="移动或打开自由镜头到某个玩家", ["desc"]="Moves / opens freecam to a player", ["aliases"]={"fcgoto", "fctp", "freecamtp"}, ["syntax"]="freecamgoto / fcgoto / fctp [player]", ["params"]={{["raw"]="player", ["zh"]="玩家", ["type"]="player", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="visual", ["group"]="镜头与视角", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="unfreecam", ["order"]=184, ["name"]="unfreecam", ["zh"]="关闭自由镜头", ["summary"]="禁用自由镜头", ["desc"]="Disables freecam", ["aliases"]={"unfc", "nofreecam", "nofc"}, ["syntax"]="unfreecam / unfc", ["params"]={}, ["category"]="visual", ["group"]="镜头与视角", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="freecamspeed", ["order"]=185, ["name"]="freecamspeed", ["zh"]="镜头速度", ["summary"]="调整自由镜头速度（默认1）", ["desc"]="Adjusts freecam speed (default is 1)", ["aliases"]={"fcspeed"}, ["syntax"]="freecamspeed / fcspeed [num]", ["params"]={{["raw"]="num", ["zh"]="数值", ["type"]="number", ["required"]=false, ["default"]="1", ["defaultSource"]="both", ["allowSpaces"]=false}}, ["category"]="visual", ["group"]="镜头与视角", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="args[1] or 1；只有 isNumber 时更新 NAV_KEYBOARD_SPEED。"}}}, {["id"]="notifyfreecamposition", ["order"]=186, ["name"]="notifyfreecamposition", ["zh"]="镜头坐标通知", ["summary"]="通知你的自由镜头坐标", ["desc"]="Notifies you your freecam coordinates", ["aliases"]={"notifyfcpos"}, ["syntax"]="notifyfreecamposition / notifyfcpos", ["params"]={}, ["category"]="utility", ["group"]="镜头与视角", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="copyfreecamposition", ["order"]=187, ["name"]="copyfreecamposition", ["zh"]="复制镜头坐标", ["summary"]="复制你的自由镜头坐标到剪贴板", ["desc"]="Copies your freecam coordinates to your clipboard", ["aliases"]={"copyfcpos"}, ["syntax"]="copyfreecamposition / copyfcpos", ["params"]={}, ["category"]="utility", ["group"]="镜头与视角", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="gotocamera", ["order"]=188, ["name"]="gotocamera", ["zh"]="传送到镜头", ["summary"]="传送到你镜头所在位置", ["desc"]="Teleports you to the location of your camera", ["aliases"]={"gotocam", "tocam"}, ["syntax"]="gotocamera / gotocam", ["params"]={}, ["category"]="movement", ["group"]="镜头与视角", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="tweengotocam", ["order"]=189, ["name"]="tweengotocam", ["zh"]="缓动到镜头", ["summary"]="平滑移动到你镜头所在位置", ["desc"]="Tweens you to the location of your camera", ["aliases"]={"tgotocam", "ttocam", "tweengotocamera"}, ["syntax"]="tweengotocam / tgotocam", ["params"]={}, ["category"]="movement", ["group"]="镜头与视角", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="firstp", ["order"]=190, ["name"]="firstp", ["zh"]="强制第一人称", ["summary"]="强制镜头进入第一人称", ["desc"]="Forces camera to go into first person", ["aliases"]={}, ["syntax"]="firstp", ["params"]={}, ["category"]="visual", ["group"]="镜头与视角", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="thirdp", ["order"]=191, ["name"]="thirdp", ["zh"]="允许第三人称", ["summary"]="允许镜头进入第三人称", ["desc"]="Allows camera to go into third person", ["aliases"]={}, ["syntax"]="thirdp", ["params"]={}, ["category"]="visual", ["group"]="镜头与视角", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="noclipcam", ["order"]=192, ["name"]="noclipcam", ["zh"]="穿墙镜头", ["summary"]="让镜头可以穿过墙壁等物体", ["desc"]="Allows camera to go through objects like walls", ["aliases"]={"nccam"}, ["syntax"]="noclipcam / nccam", ["params"]={}, ["category"]="visual", ["group"]="镜头与视角", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="maxzoom", ["order"]=193, ["name"]="maxzoom", ["zh"]="最大缩放", ["summary"]="设置最大镜头缩放", ["desc"]="Sets maximum camera zoom", ["aliases"]={}, ["syntax"]="maxzoom [num]", ["params"]={{["raw"]="num", ["zh"]="数值", ["type"]="number", ["required"]=true, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="visual", ["group"]="镜头与视角", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="直接赋值 speaker.CameraMaxZoomDistance = args[1]，缺参即 nil。"}}}, {["id"]="minzoom", ["order"]=194, ["name"]="minzoom", ["zh"]="最小缩放", ["summary"]="设置最小镜头缩放", ["desc"]="Sets minimum camera zoom", ["aliases"]={}, ["syntax"]="minzoom [num]", ["params"]={{["raw"]="num", ["zh"]="数值", ["type"]="number", ["required"]=true, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="visual", ["group"]="镜头与视角", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="直接赋值 speaker.CameraMinZoomDistance = args[1]，缺参即 nil。"}}}, {["id"]="camdistance", ["order"]=195, ["name"]="camdistance", ["zh"]="镜头距离", ["summary"]="更改镜头与玩家的距离", ["desc"]="Changes camera distance from your player", ["aliases"]={}, ["syntax"]="camdistance [num]", ["params"]={{["raw"]="num", ["zh"]="数值", ["type"]="number", ["required"]=true, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="visual", ["group"]="镜头与视角", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="直接 tonumber(args[1]) 并读写相机距离；缺参比较即报错。"}}}, {["id"]="fov", ["order"]=196, ["name"]="fov", ["zh"]="视野范围", ["summary"]="调整视野（默认70）", ["desc"]="Adjusts field of view (default is 70)", ["aliases"]={}, ["syntax"]="fov [num]", ["params"]={{["raw"]="num", ["zh"]="数值", ["type"]="number", ["required"]=false, ["default"]="70", ["defaultSource"]="both", ["allowSpaces"]=false}}, ["category"]="visual", ["group"]="镜头与视角", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="args[1] or 70，且仅 isNumber 时赋值 Camera.FieldOfView。"}}}, {["id"]="fixcam", ["order"]=197, ["name"]="fixcam", ["zh"]="修复镜头", ["summary"]="修复镜头", ["desc"]="Fixes camera", ["aliases"]={"restorecam"}, ["syntax"]="fixcam / restorecam", ["params"]={}, ["category"]="visual", ["group"]="镜头与视角", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="enableshiftlock", ["order"]=198, ["name"]="enableshiftlock", ["zh"]="启用ShiftLock", ["summary"]="启用Shift锁定选项", ["desc"]="Enables the shift lock option", ["aliases"]={"enablesl", "shiftlock"}, ["syntax"]="enableshiftlock / enablesl", ["params"]={}, ["category"]="movement", ["group"]="镜头与视角", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="lookat", ["order"]=199, ["name"]="lookat", ["zh"]="镜头看向玩家", ["summary"]="将你的镜头视角移向某个玩家", ["desc"]="Moves your camera view to a player", ["aliases"]={}, ["syntax"]="lookat [player]", ["params"]={{["raw"]="player", ["zh"]="玩家", ["type"]="player", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="visual", ["group"]="镜头与视角", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="btools", ["order"]=200, ["name"]="btools", ["zh"]="建筑工具", ["summary"]="给你建筑工具（不会复制到服务器）", ["desc"]="Gives you building tools (DOES NOT REPLICATE)", ["aliases"]={}, ["syntax"]="btools (CLIENT)", ["params"]={}, ["category"]="interaction", ["group"]="场景与建造", ["client"]=true, ["tool"]=false, ["annotation"]="CLIENT", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={"CLIENT 指令：仅在客户端生效，不复制到服务器。"}, ["examples"]={";5^btools"}, ["notes"]={}}, {["id"]="f3x", ["order"]=201, ["name"]="f3x", ["zh"]="F3X建筑工具", ["summary"]="给你F3X建筑工具（不会复制到服务器）", ["desc"]="Gives you F3X building tools (DOES NOT REPLICATE)", ["aliases"]={"fex"}, ["syntax"]="f3x (CLIENT)", ["params"]={}, ["category"]="interaction", ["group"]="场景与建造", ["client"]=true, ["tool"]=false, ["annotation"]="CLIENT", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={"CLIENT 指令：仅在客户端生效，不复制到服务器。"}, ["examples"]={}, ["notes"]={}}, {["id"]="partname", ["order"]=202, ["name"]="partname", ["zh"]="部件名称查询", ["summary"]="点击部件查看其路径和名称", ["desc"]="Allows you to click a part to see its path & name", ["aliases"]={"partpath"}, ["syntax"]="partname / partpath", ["params"]={}, ["category"]="utility", ["group"]="场景与建造", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="delete", ["order"]=203, ["name"]="delete", ["zh"]="删除部件", ["summary"]="从工作区移除指定名称的部件（不会复制到服务器）", ["desc"]="Removes any part with a certain name from the workspace (DOES NOT REPLICATE)", ["aliases"]={"remove"}, ["syntax"]="delete [instance name] (CLIENT)", ["params"]={{["raw"]="instance name", ["zh"]="实例名称", ["type"]="text", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=true}}, ["category"]="interaction", ["group"]="场景与建造", ["client"]=true, ["tool"]=false, ["annotation"]="CLIENT", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={"CLIENT 指令：仅在客户端生效，不复制到服务器。"}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="getstring(1,args) 作为实例名，允许空格；无参数时不报错但通常无匹配。"}}}, {["id"]="deleteclass", ["order"]=204, ["name"]="deleteclass", ["zh"]="按类删除", ["summary"]="从工作区移除指定类名的部件（不会复制到服务器）", ["desc"]="Removes any part with a certain classname from the workspace (DOES NOT REPLICATE)", ["aliases"]={"dc", "removeclass", "deleteclassname", "removeclassname"}, ["syntax"]="deleteclass / dc [class name] (CLIENT)", ["params"]={{["raw"]="class name", ["zh"]="类名", ["type"]="class", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=true}}, ["category"]="interaction", ["group"]="场景与建造", ["client"]=true, ["tool"]=false, ["annotation"]="CLIENT", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={"CLIENT 指令：仅在客户端生效，不复制到服务器。"}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="getstring(1,args) 作为 ClassName，允许空格。"}}}, {["id"]="lockworkspace", ["order"]=205, ["name"]="lockworkspace", ["zh"]="锁定工作区", ["summary"]="锁定整个工作区", ["desc"]="Locks the whole workspace", ["aliases"]={"lockws"}, ["syntax"]="lockworkspace / lockws", ["params"]={}, ["category"]="interaction", ["group"]="场景与建造", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="unlockworkspace", ["order"]=206, ["name"]="unlockworkspace", ["zh"]="解锁工作区", ["summary"]="解锁整个工作区", ["desc"]="Unlocks the whole workspace", ["aliases"]={"unlockws"}, ["syntax"]="unlockworkspace / unlockws", ["params"]={}, ["category"]="interaction", ["group"]="场景与建造", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="invisibleparts", ["order"]=207, ["name"]="invisibleparts", ["zh"]="显示隐形部件", ["summary"]="显示不可见部件", ["desc"]="Shows invisible parts", ["aliases"]={"invisparts"}, ["syntax"]="invisibleparts / invisparts (CLIENT)", ["params"]={}, ["category"]="visual", ["group"]="场景与建造", ["client"]=true, ["tool"]=false, ["annotation"]="CLIENT", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={"CLIENT 指令：仅在客户端生效，不复制到服务器。"}, ["examples"]={}, ["notes"]={}}, {["id"]="uninvisibleparts", ["order"]=208, ["name"]="uninvisibleparts", ["zh"]="恢复隐形部件", ["summary"]="让被invisparts影响的部件恢复正常", ["desc"]="Makes parts affected by invisparts return to normal", ["aliases"]={"uninvisparts"}, ["syntax"]="uninvisibleparts / uninvisparts (CLIENT)", ["params"]={}, ["category"]="visual", ["group"]="场景与建造", ["client"]=true, ["tool"]=false, ["annotation"]="CLIENT", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={"CLIENT 指令：仅在客户端生效，不复制到服务器。"}, ["examples"]={}, ["notes"]={}}, {["id"]="deleteinvisparts", ["order"]=209, ["name"]="deleteinvisparts", ["zh"]="删除隐形部件", ["summary"]="删除不可见部件", ["desc"]="Deletes invisible parts", ["aliases"]={"dip", "deleteinvisibleparts"}, ["syntax"]="deleteinvisparts / dip (CLIENT)", ["params"]={}, ["category"]="interaction", ["group"]="场景与建造", ["client"]=true, ["tool"]=false, ["annotation"]="CLIENT", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={"CLIENT 指令：仅在客户端生效，不复制到服务器。"}, ["examples"]={}, ["notes"]={}}, {["id"]="gotopart", ["order"]=210, ["name"]="gotopart", ["zh"]="前往部件", ["summary"]="将角色移动到部件或多个部件", ["desc"]="Moves your character to a part or multiple parts", ["aliases"]={"topart"}, ["syntax"]="gotopart [part name]", ["params"]={{["raw"]="part name", ["zh"]="部件名称", ["type"]="part", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=true}}, ["category"]="movement", ["group"]="场景与建造", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="getstring(1,args):lower() 作为部件名，允许空格。"}}}, {["id"]="tweengotopart", ["order"]=211, ["name"]="tweengotopart", ["zh"]="缓动前往部件", ["summary"]="平滑移动角色到部件或多个部件", ["desc"]="Tweens your character to a part or multiple parts", ["aliases"]={"tgotopart", "ttopart"}, ["syntax"]="tweengotopart / tgotopart [part name]", ["params"]={{["raw"]="part name", ["zh"]="部件名称", ["type"]="part", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=true}}, ["category"]="movement", ["group"]="场景与建造", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="getstring(1,args):lower() 作为部件名，允许空格。"}}}, {["id"]="gotopartclass", ["order"]=212, ["name"]="gotopartclass", ["zh"]="按类前往部件", ["summary"]="按类名将角色移动到部件或多个部件", ["desc"]="Moves your character to a part or multiple parts based on classname", ["aliases"]={"gpc"}, ["syntax"]="gotopartclass / gpc [class name]", ["params"]={{["raw"]="class name", ["zh"]="类名", ["type"]="class", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=true}}, ["category"]="movement", ["group"]="场景与建造", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="getstring(1,args):lower() 作为 ClassName，允许空格。"}}}, {["id"]="tweengotopartclass", ["order"]=213, ["name"]="tweengotopartclass", ["zh"]="缓动按类前往", ["summary"]="按类名平滑移动角色到部件或多个部件", ["desc"]="Tweens your character to a part or multiple parts based on classname", ["aliases"]={"tgpc"}, ["syntax"]="tweengotopartclass / tgpc [class name]", ["params"]={{["raw"]="class name", ["zh"]="类名", ["type"]="class", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=true}}, ["category"]="movement", ["group"]="场景与建造", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="getstring(1,args):lower() 作为 ClassName，允许空格。"}}}, {["id"]="gotomodel", ["order"]=214, ["name"]="gotomodel", ["zh"]="前往模型", ["summary"]="将角色移动到模型或多个模型", ["desc"]="Moves your character to a model or multiple models", ["aliases"]={"tomodel"}, ["syntax"]="gotomodel [part name]", ["params"]={{["raw"]="part name", ["zh"]="部件名称", ["type"]="part", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=true}}, ["category"]="movement", ["group"]="场景与建造", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="getstring(1,args):lower() 作为 Model 名，允许空格。"}}}, {["id"]="tweengotomodel", ["order"]=215, ["name"]="tweengotomodel", ["zh"]="缓动前往模型", ["summary"]="将角色平滑移动到模型或多个模型", ["desc"]="Tweens your character to a model or multiple models", ["aliases"]={"tgotomodel", "ttomodel"}, ["syntax"]="tweengotomodel / tgotomodel [part name]", ["params"]={{["raw"]="part name", ["zh"]="部件名称", ["type"]="part", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=true}}, ["category"]="movement", ["group"]="场景与建造", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="getstring(1,args):lower() 作为 Model 名，允许空格。"}}}, {["id"]="gotopartdelay", ["order"]=216, ["name"]="gotopartdelay", ["zh"]="部件传送间隔", ["summary"]="调整传送到每个部件的速度（默认0.1）", ["desc"]="Adjusts how quickly you teleport to each part (default is 0.1)", ["aliases"]={"gotomodeldelay"}, ["syntax"]="gotopartdelay / gotomodeldelay [num]", ["params"]={{["raw"]="num", ["zh"]="数值", ["type"]="number", ["required"]=false, ["default"]="0.1", ["defaultSource"]="both", ["allowSpaces"]=false}}, ["category"]="movement", ["group"]="场景与建造", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="args[1] or 0.1，仅 isNumber 时写入 gotopartDelay。"}}}, {["id"]="bringpart", ["order"]=217, ["name"]="bringpart", ["zh"]="拉取部件", ["summary"]="将部件或多个部件移动到你的角色", ["desc"]="Moves a part or multiple parts to your character", ["aliases"]={}, ["syntax"]="bringpart [part name] (CLIENT)", ["params"]={{["raw"]="part name", ["zh"]="部件名称", ["type"]="part", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=true}}, ["category"]="interaction", ["group"]="场景与建造", ["client"]=true, ["tool"]=false, ["annotation"]="CLIENT", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={"CLIENT 指令：仅在客户端生效，不复制到服务器。"}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="getstring(1,args) 比较部件 Name，允许空格。"}}}, {["id"]="bringpartclass", ["order"]=218, ["name"]="bringpartclass", ["zh"]="按类拉取部件", ["summary"]="按类名将部件或多个部件移动到角色", ["desc"]="Moves a part or multiple parts to your character based on classname", ["aliases"]={"bpc"}, ["syntax"]="bringpartclass / bpc [class name] (CLIENT)", ["params"]={{["raw"]="class name", ["zh"]="类名", ["type"]="class", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=true}}, ["category"]="interaction", ["group"]="场景与建造", ["client"]=true, ["tool"]=false, ["annotation"]="CLIENT", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={"CLIENT 指令：仅在客户端生效，不复制到服务器。"}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="getstring(1,args) 比较 ClassName，允许空格。"}}}, {["id"]="noclickdetectorlimits", ["order"]=219, ["name"]="noclickdetectorlimits", ["zh"]="解除点击距离", ["summary"]="将所有点击检测器MaxActivationDistance设为math.huge", ["desc"]="Sets all click detectors MaxActivationDistance to math.huge", ["aliases"]={"nocdlimits", "removecdlimits"}, ["syntax"]="noclickdetectorlimits / nocdlimits", ["params"]={}, ["category"]="interaction", ["group"]="场景与建造", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="fireclickdetectors", ["order"]=220, ["name"]="fireclickdetectors", ["zh"]="触发点击检测器", ["summary"]="触发游戏中的所有点击检测器，或指定名称的", ["desc"]="Uses all click detectors in a game or uses the optional name", ["aliases"]={"firecd", "firecds"}, ["syntax"]="fireclickdetectors / firecd [name]", ["params"]={{["raw"]="name", ["zh"]="名称", ["type"]="text", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=true}}, ["category"]="interaction", ["group"]="场景与建造", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="有名字时 getstring(1,args):lower()，允许空格；无名字时触发所有 ClickDetector。"}}}, {["id"]="firetouchinterests", ["order"]=221, ["name"]="firetouchinterests", ["zh"]="触发触碰事件", ["summary"]="触发游戏中的所有TouchInterests，或指定名称的", ["desc"]="Uses all touchinterests in a game or uses the optional name", ["aliases"]={"touchinterests", "touchinterest", "firetouchinterest"}, ["syntax"]="firetouchinterests / touchinterests [name]", ["params"]={{["raw"]="name", ["zh"]="名称", ["type"]="text", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=true}}, ["category"]="interaction", ["group"]="场景与建造", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="有名字时 getstring(1,args):lower()，允许空格。"}}}, {["id"]="noproximitypromptlimits", ["order"]=222, ["name"]="noproximitypromptlimits", ["zh"]="解除近距提示距离", ["summary"]="将所有近距提示MaxActivationDistance设为math.huge", ["desc"]="Sets all proximity prompts MaxActivationDistance to math.huge", ["aliases"]={"nopplimits", "removepplimits"}, ["syntax"]="noproximitypromptlimits / nopplimits", ["params"]={}, ["category"]="interaction", ["group"]="场景与建造", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="fireproximityprompts", ["order"]=223, ["name"]="fireproximityprompts", ["zh"]="触发近距提示", ["summary"]="触发所有近距提示，或指定名称的", ["desc"]="Uses all proximity prompts in a game or uses the optional name", ["aliases"]={"firepp"}, ["syntax"]="fireproximityprompts / firepp [name]", ["params"]={{["raw"]="name", ["zh"]="名称", ["type"]="text", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=true}}, ["category"]="interaction", ["group"]="场景与建造", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="有名字时 getstring(1,args)，允许空格；无名字时触发所有 ProximityPrompt。"}}}, {["id"]="instantproximityprompts", ["order"]=224, ["name"]="instantproximityprompts", ["zh"]="即时近距提示", ["summary"]="禁用近距提示冷却", ["desc"]="Disable the cooldown for proximity prompts", ["aliases"]={"instantpp"}, ["syntax"]="instantproximityprompts / instantpp", ["params"]={}, ["category"]="interaction", ["group"]="场景与建造", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="uninstantproximityprompts", ["order"]=225, ["name"]="uninstantproximityprompts", ["zh"]="取消即时提示", ["summary"]="恢复冷却", ["desc"]="Undo the cooldown removal", ["aliases"]={"uninstantpp"}, ["syntax"]="uninstantproximityprompts / uninstantpp", ["params"]={}, ["category"]="interaction", ["group"]="场景与建造", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="disableproximityprompts", ["order"]=226, ["name"]="disableproximityprompts", ["zh"]="禁用近距提示", ["summary"]="禁用所有近距提示", ["desc"]="Disables all proximity prompts", ["aliases"]={"disablepp"}, ["syntax"]="disableproximityprompts / disablepp", ["params"]={}, ["category"]="interaction", ["group"]="场景与建造", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="enableproximityprompts", ["order"]=227, ["name"]="enableproximityprompts", ["zh"]="启用近距提示", ["summary"]="撤销disableproximityprompts", ["desc"]="Undoes disableproximityprompts", ["aliases"]={"enablepp"}, ["syntax"]="enableproximityprompts / enablepp", ["params"]={}, ["category"]="interaction", ["group"]="场景与建造", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="tpunanchored", ["order"]=228, ["name"]="tpunanchored", ["zh"]="传送松散部件", ["summary"]="将未锚定部件传送到某个玩家", ["desc"]="Teleports unanchored parts to a player", ["aliases"]={"tpua"}, ["syntax"]="tpunanchored / tpua [player]", ["params"]={{["raw"]="player", ["zh"]="玩家", ["type"]="player", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="interaction", ["group"]="场景与建造", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="freezeunanchored", ["order"]=229, ["name"]="freezeunanchored", ["zh"]="冻结松散部件", ["summary"]="冻结未锚定部件", ["desc"]="Freezes unanchored parts", ["aliases"]={"freezeua"}, ["syntax"]="freezeunanchored / freezeua", ["params"]={}, ["category"]="interaction", ["group"]="场景与建造", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="thawunanchored", ["order"]=230, ["name"]="thawunanchored", ["zh"]="解冻松散部件", ["summary"]="解冻未锚定部件", ["desc"]="Unfreezes unanchored parts", ["aliases"]={"thawua", "unfreezeua", "unfreezeunanchored"}, ["syntax"]="thawunanchored / thawua / unfreezeua", ["params"]={}, ["category"]="interaction", ["group"]="场景与建造", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="removeterrain", ["order"]=231, ["name"]="removeterrain", ["zh"]="移除地形", ["summary"]="移除所有地形", ["desc"]="Removes all terrain", ["aliases"]={"rterrain", "noterrain"}, ["syntax"]="removeterrain / rterrain / noterrain", ["params"]={}, ["category"]="interaction", ["group"]="场景与建造", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="clearnilinstances", ["order"]=232, ["name"]="clearnilinstances", ["zh"]="清理nil实例", ["summary"]="移除nil实例", ["desc"]="Removes nil instances", ["aliases"]={"nonilinstances", "cni"}, ["syntax"]="clearnilinstances / nonilinstances / cni", ["params"]={}, ["category"]="interaction", ["group"]="场景与建造", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="destroyheight", ["order"]=233, ["name"]="destroyheight", ["zh"]="销毁高度", ["summary"]="设置FallenPartsDestroyHeight", ["desc"]="Sets FallenPartsDestroyHeight", ["aliases"]={"dh"}, ["syntax"]="destroyheight / dh [num]", ["params"]={{["raw"]="num", ["zh"]="数值", ["type"]="number", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="interaction", ["group"]="场景与建造", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="fakeout", ["order"]=234, ["name"]="fakeout", ["zh"]="虚空往返", ["summary"]="传送到虚空再返回（可用于杀死黏着你的玩家）", ["desc"]="Tp to the void and then back (useful to kill people attached to you)", ["aliases"]={}, ["syntax"]="fakeout", ["params"]={}, ["category"]="movement", ["group"]="场景与建造", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="antivoid", ["order"]=235, ["name"]="antivoid", ["zh"]="防坠入虚空", ["summary"]="通过向上推动防止你坠入虚空", ["desc"]="Prevents you from falling into the void by launching you upwards", ["aliases"]={}, ["syntax"]="antivoid", ["params"]={}, ["category"]="movement", ["group"]="场景与建造", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="unantivoid", ["order"]=236, ["name"]="unantivoid", ["zh"]="取消防坠虚空", ["summary"]="禁用antivoid", ["desc"]="Disables antivoid", ["aliases"]={"noantivoid"}, ["syntax"]="unantivoid / noantivoid", ["params"]={}, ["category"]="movement", ["group"]="场景与建造", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="fullbright", ["order"]=237, ["name"]="fullbright", ["zh"]="全亮", ["summary"]="让地图更亮更清晰", ["desc"]="Makes the map brighter / more visible", ["aliases"]={"fb", "fullbrightness"}, ["syntax"]="fullbright / fb (CLIENT)", ["params"]={}, ["category"]="visual", ["group"]="光照与视觉", ["client"]=true, ["tool"]=false, ["annotation"]="CLIENT", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={"CLIENT 指令：仅在客户端生效，不复制到服务器。"}, ["examples"]={}, ["notes"]={}}, {["id"]="unfullbright", ["order"]=238, ["name"]="unfullbright", ["zh"]="关闭全亮", ["summary"]="撤销fullbright", ["desc"]="Undoes fullbright", ["aliases"]={"unfb"}, ["syntax"]="unfullbright / unfb (CLIENT)", ["params"]={}, ["category"]="visual", ["group"]="光照与视觉", ["client"]=true, ["tool"]=false, ["annotation"]="CLIENT", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={"CLIENT 指令：仅在客户端生效，不复制到服务器。"}, ["examples"]={}, ["notes"]={}}, {["id"]="loopfullbright", ["order"]=239, ["name"]="loopfullbright", ["zh"]="循环全亮", ["summary"]="让地图更亮更清晰并循环", ["desc"]="Makes the map brighter / more visible but looped", ["aliases"]={"loopfb"}, ["syntax"]="loopfullbright / loopfb (CLIENT)", ["params"]={}, ["category"]="visual", ["group"]="光照与视觉", ["client"]=true, ["tool"]=false, ["annotation"]="CLIENT", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={"CLIENT 指令：仅在客户端生效，不复制到服务器。"}, ["examples"]={}, ["notes"]={}}, {["id"]="unloopfullbright", ["order"]=240, ["name"]="unloopfullbright", ["zh"]="取消循环全亮", ["summary"]="取消循环并撤销fullbright", ["desc"]="Unloops and undoes fullbright", ["aliases"]={"unloopfb", "unfb", "unfullbright", "unfullbrightness"}, ["syntax"]="unloopfullbright / unloopfb", ["params"]={}, ["category"]="visual", ["group"]="光照与视觉", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="ambient", ["order"]=241, ["name"]="ambient", ["zh"]="环境光", ["summary"]="更改环境光", ["desc"]="Changes ambient", ["aliases"]={}, ["syntax"]="ambient [num] [num] [num] (CLIENT)", ["params"]={{["raw"]="num", ["zh"]="数值", ["type"]="number", ["required"]=true, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}, {["raw"]="num", ["zh"]="数值", ["type"]="number", ["required"]=true, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}, {["raw"]="num", ["zh"]="数值", ["type"]="number", ["required"]=true, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="visual", ["group"]="光照与视觉", ["client"]=true, ["tool"]=false, ["annotation"]="CLIENT", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={"CLIENT 指令：仅在客户端生效，不复制到服务器。"}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="缺少任一 RGB 分量直接 return；三个参数分别 tonumber，失败回退 0。"}}}, {["id"]="unambient", ["order"]=242, ["name"]="unambient", ["zh"]="复原环境光", ["summary"]="撤销ambient", ["desc"]="Undoes ambient", ["aliases"]={}, ["syntax"]="unambient (CLIENT)", ["params"]={}, ["category"]="visual", ["group"]="光照与视觉", ["client"]=true, ["tool"]=false, ["annotation"]="CLIENT", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={"CLIENT 指令：仅在客户端生效，不复制到服务器。"}, ["examples"]={}, ["notes"]={}}, {["id"]="day", ["order"]=243, ["name"]="day", ["zh"]="白天", ["summary"]="为客户端将时间改为白天", ["desc"]="Changes the time to day for the client", ["aliases"]={}, ["syntax"]="day (CLIENT)", ["params"]={}, ["category"]="visual", ["group"]="光照与视觉", ["client"]=true, ["tool"]=false, ["annotation"]="CLIENT", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={"CLIENT 指令：仅在客户端生效，不复制到服务器。"}, ["examples"]={}, ["notes"]={}}, {["id"]="night", ["order"]=244, ["name"]="night", ["zh"]="夜晚", ["summary"]="为客户端将时间改为夜晚", ["desc"]="Changes the time to night for the client", ["aliases"]={}, ["syntax"]="night (CLIENT)", ["params"]={}, ["category"]="visual", ["group"]="光照与视觉", ["client"]=true, ["tool"]=false, ["annotation"]="CLIENT", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={"CLIENT 指令：仅在客户端生效，不复制到服务器。"}, ["examples"]={}, ["notes"]={}}, {["id"]="time", ["order"]=245, ["name"]="time", ["zh"]="设置时间", ["summary"]="为客户端将一天的时间设为指定值", ["desc"]="Sets the time of day to (num) for the client", ["aliases"]={}, ["syntax"]="time [num] (CLIENT)", ["params"]={{["raw"]="num", ["zh"]="数值", ["type"]="number", ["required"]=true, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="visual", ["group"]="光照与视觉", ["client"]=true, ["tool"]=false, ["annotation"]="CLIENT", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={"CLIENT 指令：仅在客户端生效，不复制到服务器。"}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="if not isNumber(args[1]) then return end；随后 Lighting.ClockTime=args[1]。"}}}, {["id"]="nofog", ["order"]=246, ["name"]="nofog", ["zh"]="去除雾气", ["summary"]="移除雾气", ["desc"]="Removes fog", ["aliases"]={}, ["syntax"]="nofog (CLIENT)", ["params"]={}, ["category"]="visual", ["group"]="光照与视觉", ["client"]=true, ["tool"]=false, ["annotation"]="CLIENT", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={"CLIENT 指令：仅在客户端生效，不复制到服务器。"}, ["examples"]={}, ["notes"]={}}, {["id"]="brightness", ["order"]=247, ["name"]="brightness", ["zh"]="亮度", ["summary"]="更改Brightness光照属性", ["desc"]="Changes the brightness lighting property", ["aliases"]={}, ["syntax"]="brightness [num] (CLIENT)", ["params"]={{["raw"]="num", ["zh"]="数值", ["type"]="number", ["required"]=true, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="visual", ["group"]="光照与视觉", ["client"]=true, ["tool"]=false, ["annotation"]="CLIENT", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={"CLIENT 指令：仅在客户端生效，不复制到服务器。"}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="直接赋 Lighting.Brightness = args[1]；缺参即 nil，无默认值/范围校验。"}}}, {["id"]="dncycle", ["order"]=248, ["name"]="dncycle", ["zh"]="昼夜循环", ["summary"]="启动昼夜循环", ["desc"]="Starts day and night cycle", ["aliases"]={"daynightcycle"}, ["syntax"]="dncycle [step] [delay] (CLIENT)", ["params"]={{["raw"]="step", ["zh"]="步进", ["type"]="number", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}, {["raw"]="delay", ["zh"]="延迟", ["type"]="number", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="visual", ["group"]="光照与视觉", ["client"]=true, ["tool"]=false, ["annotation"]="CLIENT", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={"CLIENT 指令：仅在客户端生效，不复制到服务器。"}, ["examples"]={}, ["notes"]={}}, {["id"]="undncycle", ["order"]=249, ["name"]="undncycle", ["zh"]="停止昼夜循环", ["summary"]="停止昼夜循环", ["desc"]="Stops day and night cycle", ["aliases"]={"stopdncycle"}, ["syntax"]="undncycle (CLIENT)", ["params"]={}, ["category"]="visual", ["group"]="光照与视觉", ["client"]=true, ["tool"]=false, ["annotation"]="CLIENT", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={"CLIENT 指令：仅在客户端生效，不复制到服务器。"}, ["examples"]={}, ["notes"]={}}, {["id"]="globalshadows", ["order"]=250, ["name"]="globalshadows", ["zh"]="全局阴影", ["summary"]="启用全局阴影", ["desc"]="Enables global shadows", ["aliases"]={"gshadows"}, ["syntax"]="globalshadows / gshadows (CLIENT)", ["params"]={}, ["category"]="visual", ["group"]="光照与视觉", ["client"]=true, ["tool"]=false, ["annotation"]="CLIENT", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={"CLIENT 指令：仅在客户端生效，不复制到服务器。"}, ["examples"]={}, ["notes"]={}}, {["id"]="unglobalshadows", ["order"]=251, ["name"]="unglobalshadows", ["zh"]="关闭全局阴影", ["summary"]="禁用全局阴影", ["desc"]="Disables global shadows", ["aliases"]={"ungshadows"}, ["syntax"]="unglobalshadows / ungshadows (CLIENT)", ["params"]={}, ["category"]="visual", ["group"]="光照与视觉", ["client"]=true, ["tool"]=false, ["annotation"]="CLIENT", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={"CLIENT 指令：仅在客户端生效，不复制到服务器。"}, ["examples"]={}, ["notes"]={}}, {["id"]="restorelighting", ["order"]=252, ["name"]="restorelighting", ["zh"]="恢复光照", ["summary"]="恢复Lighting属性", ["desc"]="Restores Lighting properties", ["aliases"]={"rlighting"}, ["syntax"]="restorelighting / rlighting", ["params"]={}, ["category"]="visual", ["group"]="光照与视觉", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="light", ["order"]=253, ["name"]="light", ["zh"]="角色光源", ["summary"]="给你的角色动态光源", ["desc"]="Gives your player dynamic light", ["aliases"]={}, ["syntax"]="light [radius] [brightness] (CLIENT)", ["params"]={{["raw"]="radius", ["zh"]="半径", ["type"]="number", ["required"]=false, ["default"]="30", ["defaultSource"]="implementation", ["allowSpaces"]=false}, {["raw"]="brightness", ["zh"]="亮度", ["type"]="number", ["required"]=false, ["default"]="5", ["defaultSource"]="implementation", ["allowSpaces"]=false}}, ["category"]="visual", ["group"]="光照与视觉", ["client"]=true, ["tool"]=false, ["annotation"]="CLIENT", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={"CLIENT 指令：仅在客户端生效，不复制到服务器。"}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="PointLight.Range 默认 30，Brightness 默认 5；均 tonumber(args[n]) or 默认。"}}}, {["id"]="nolight", ["order"]=254, ["name"]="nolight", ["zh"]="移除光源", ["summary"]="移除角色的动态光源，传入true时移除所有PointLight", ["desc"]="Removes dynamic lights from your character. If true, removes all PointLights", ["aliases"]={"unlight"}, ["syntax"]="nolight / unlight [all] (CLIENT)", ["params"]={{["raw"]="all", ["zh"]="全部光源", ["type"]="boolean", ["required"]=false, ["default"]="false", ["defaultSource"]="implementation", ["allowSpaces"]=false}}, ["category"]="visual", ["group"]="光照与视觉", ["client"]=true, ["tool"]=false, ["annotation"]="CLIENT", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={"CLIENT 指令：仅在客户端生效，不复制到服务器。"}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="parseBoolean(args[1]) 为真时删除所有 PointLight；为假/缺省时只删除 AdminLight。"}}}, {["id"]="deletelighting", ["order"]=255, ["name"]="deletelighting", ["zh"]="删除光照", ["summary"]="删除Lighting属性", ["desc"]="Deletes Lighting properties", ["aliases"]={"dlighting", "removelighting"}, ["syntax"]="deletelighting / dlighting", ["params"]={}, ["category"]="visual", ["group"]="光照与视觉", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="inspect", ["order"]=256, ["name"]="inspect", ["zh"]="查看玩家面板", ["summary"]="为某个玩家打开InspectMenu", ["desc"]="Opens InspectMenu for a certain player", ["aliases"]={"examine"}, ["syntax"]="inspect / examine [player]", ["params"]={{["raw"]="player", ["zh"]="玩家", ["type"]="player", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="utility", ["group"]="玩家与目标", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="age", ["order"]=257, ["name"]="age", ["zh"]="账号年龄", ["summary"]="告诉你某个玩家的年龄", ["desc"]="Tells you the age of a player", ["aliases"]={}, ["syntax"]="age [player]", ["params"]={{["raw"]="player", ["zh"]="玩家", ["type"]="multi", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="utility", ["group"]="玩家与目标", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="遍历 getPlayer(args[1],speaker) 的每个结果并追加其账号年龄。"}}}, {["id"]="chatage", ["order"]=258, ["name"]="chatage", ["zh"]="聊天报年龄", ["summary"]="在聊天中发送某个玩家的年龄", ["desc"]="Chats the age of a player", ["aliases"]={}, ["syntax"]="chatage [player]", ["params"]={{["raw"]="player", ["zh"]="玩家", ["type"]="multi", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="utility", ["group"]="玩家与目标", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="遍历全部 getPlayer 结果并拼接所有年龄后聊天。"}}}, {["id"]="joindate", ["order"]=259, ["name"]="joindate", ["zh"]="加入日期", ["summary"]="告诉你玩家加入Roblox的日期", ["desc"]="Tells you the date the player joined Roblox", ["aliases"]={"jd"}, ["syntax"]="joindate / jd [player]", ["params"]={{["raw"]="player", ["zh"]="玩家", ["type"]="multi", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="utility", ["group"]="玩家与目标", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="遍历全部 getPlayer 结果并拼接所有加入日期。"}}}, {["id"]="chatjoindate", ["order"]=260, ["name"]="chatjoindate", ["zh"]="聊天报加入日期", ["summary"]="在聊天中发送玩家加入Roblox的日期", ["desc"]="Chats the date the player joined Roblox", ["aliases"]={"cjd"}, ["syntax"]="chatjoindate / cjd [player]", ["params"]={{["raw"]="player", ["zh"]="玩家", ["type"]="multi", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="utility", ["group"]="玩家与目标", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="遍历全部 getPlayer 结果并拼接所有加入日期后聊天。"}}}, {["id"]="copyname", ["order"]=261, ["name"]="copyname", ["zh"]="复制用户名", ["summary"]="复制玩家完整用户名到剪贴板", ["desc"]="Copies a players full username to your clipboard", ["aliases"]={"copyuser"}, ["syntax"]="copyname / copyuser [player]", ["params"]={{["raw"]="player", ["zh"]="玩家", ["type"]="player", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="utility", ["group"]="玩家与目标", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="userid", ["order"]=262, ["name"]="userid", ["zh"]="玩家UserId", ["summary"]="通知某个玩家的UserId", ["desc"]="Notifies a players user ID", ["aliases"]={"id"}, ["syntax"]="userid / id [player]", ["params"]={{["raw"]="player", ["zh"]="玩家", ["type"]="multi", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="utility", ["group"]="玩家与目标", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="遍历全部 getPlayer 结果并逐个 notify UserId。"}}}, {["id"]="copyplaceid", ["order"]=263, ["name"]="copyplaceid", ["zh"]="复制PlaceId", ["summary"]="复制当前place id到剪贴板", ["desc"]="Copies the current place id to your clipboard", ["aliases"]={"placeid"}, ["syntax"]="copyplaceid / placeid", ["params"]={}, ["category"]="utility", ["group"]="玩家与目标", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="copygameid", ["order"]=264, ["name"]="copygameid", ["zh"]="复制游戏ID", ["summary"]="复制当前game id到剪贴板", ["desc"]="Copies the current game id to your clipboard", ["aliases"]={"gameid"}, ["syntax"]="copygameid / gameid", ["params"]={}, ["category"]="utility", ["group"]="玩家与目标", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="copyuserid", ["order"]=265, ["name"]="copyuserid", ["zh"]="复制UserId", ["summary"]="复制玩家UserId到剪贴板", ["desc"]="Copies a players user ID to your clipboard", ["aliases"]={"copyid"}, ["syntax"]="copyuserid / copyid [player]", ["params"]={{["raw"]="player", ["zh"]="玩家", ["type"]="player", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="utility", ["group"]="玩家与目标", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="appearanceid", ["order"]=266, ["name"]="appearanceid", ["zh"]="通知外观ID", ["summary"]="通知某个玩家的外观ID", ["desc"]="Notifies a players appearance ID", ["aliases"]={"aid"}, ["syntax"]="appearanceid / aid [player]", ["params"]={{["raw"]="player", ["zh"]="玩家", ["type"]="multi", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="utility", ["group"]="玩家与目标", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="遍历全部 getPlayer 结果，逐个 notify appearance id。"}}}, {["id"]="copyappearanceid", ["order"]=267, ["name"]="copyappearanceid", ["zh"]="复制外观ID", ["summary"]="复制某个玩家的外观ID到剪贴板", ["desc"]="Copies a players appearance ID to your clipboard", ["aliases"]={"caid"}, ["syntax"]="copyappearanceid / caid [player]", ["params"]={{["raw"]="player", ["zh"]="玩家", ["type"]="player", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="utility", ["group"]="玩家与目标", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="agecheck", ["order"]=268, ["name"]="agecheck", ["zh"]="年龄验证检查", ["summary"]="检查玩家是否完成年龄验证", ["desc"]="Check if a player did age verification", ["aliases"]={}, ["syntax"]="agecheck [player]", ["params"]={{["raw"]="player", ["zh"]="玩家", ["type"]="player", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="utility", ["group"]="玩家与目标", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="bang", ["order"]=269, ["name"]="bang", ["zh"]="OwO表情", ["summary"]="owo", ["desc"]="owo", ["aliases"]={"rape"}, ["syntax"]="bang [player] [speed]", ["params"]={{["raw"]="player", ["zh"]="玩家", ["type"]="player", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}, {["raw"]="speed", ["zh"]="速度", ["type"]="number", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="fun", ["group"]="玩家与目标", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="unbang", ["order"]=270, ["name"]="unbang", ["zh"]="关闭OwO", ["summary"]="uwu", ["desc"]="uwu", ["aliases"]={"unrape"}, ["syntax"]="unbang", ["params"]={}, ["category"]="fun", ["group"]="玩家与目标", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="jerk", ["order"]=271, ["name"]="jerk", ["zh"]="手部动作", ["summary"]="让你做手部动作", ["desc"]="Makes you jork it", ["aliases"]={}, ["syntax"]="jerk", ["params"]={}, ["category"]="fun", ["group"]="玩家与目标", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="scare", ["order"]=272, ["name"]="scare", ["zh"]="惊吓", ["summary"]="传送到某个玩家面前半秒", ["desc"]="Teleports in front of a player for half a second", ["aliases"]={"spook"}, ["syntax"]="scare / spook [player]", ["params"]={{["raw"]="player", ["zh"]="玩家", ["type"]="multi", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="fun", ["group"]="玩家与目标", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="遍历全部 getPlayer 结果，依次瞬移到每个非自己目标面前半秒后返回。"}}}, {["id"]="carpet", ["order"]=273, ["name"]="carpet", ["zh"]="当地毯", ["summary"]="成为某人的地毯", ["desc"]="Be someones carpet", ["aliases"]={}, ["syntax"]="carpet [player]", ["params"]={{["raw"]="player", ["zh"]="玩家", ["type"]="player", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="fun", ["group"]="玩家与目标", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="uncarpet", ["order"]=274, ["name"]="uncarpet", ["zh"]="取消地毯", ["summary"]="撤销carpet", ["desc"]="Undoes carpet", ["aliases"]={"nocarpet"}, ["syntax"]="uncarpet", ["params"]={}, ["category"]="fun", ["group"]="玩家与目标", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="friend", ["order"]=275, ["name"]="friend", ["zh"]="加好友", ["summary"]="向指定玩家发送好友请求", ["desc"]="Sends a friend request to certain players", ["aliases"]={}, ["syntax"]="friend [player]", ["params"]={{["raw"]="player", ["zh"]="玩家", ["type"]="multi", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="interaction", ["group"]="玩家与目标", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="遍历全部 getPlayer 结果并逐个 RequestFriendship。"}}}, {["id"]="unfriend", ["order"]=276, ["name"]="unfriend", ["zh"]="删好友", ["summary"]="取消与指定玩家的好友关系", ["desc"]="Unfriends certain players", ["aliases"]={}, ["syntax"]="unfriend [player]", ["params"]={{["raw"]="player", ["zh"]="玩家", ["type"]="multi", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="interaction", ["group"]="玩家与目标", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="遍历全部 getPlayer 结果并逐个 RevokeFriendship。"}}}, {["id"]="headsit", ["order"]=277, ["name"]="headsit", ["zh"]="坐头顶", ["summary"]="坐在某个玩家头上", ["desc"]="Sit on a players head", ["aliases"]={}, ["syntax"]="headsit [player]", ["params"]={{["raw"]="player", ["zh"]="玩家", ["type"]="player", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="fun", ["group"]="玩家与目标", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="walkto", ["order"]=278, ["name"]="walkto", ["zh"]="跟随玩家", ["summary"]="跟随某个玩家", ["desc"]="Follow a player", ["aliases"]={"follow"}, ["syntax"]="walkto / follow [player]", ["params"]={{["raw"]="player", ["zh"]="玩家", ["type"]="player", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="movement", ["group"]="玩家与目标", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="pathfindwalkto", ["order"]=279, ["name"]="pathfindwalkto", ["zh"]="寻路跟随", ["summary"]="使用寻路跟随某个玩家", ["desc"]="Follow a player using pathfinding", ["aliases"]={"pathfindfollow"}, ["syntax"]="pathfindwalkto / pathfindfollow [player]", ["params"]={{["raw"]="player", ["zh"]="玩家", ["type"]="player", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="movement", ["group"]="玩家与目标", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="pathfindwalktowaypoint", ["order"]=280, ["name"]="pathfindwalktowaypoint", ["zh"]="寻路走向路径点", ["summary"]="使用寻路走向路径点", ["desc"]="Walk to a waypoint using pathfinding", ["aliases"]={"pathfindwalktowp", "pfwtwp"}, ["syntax"]="pathfindwalktowaypoint / pathfindwalktowp [waypoint]", ["params"]={{["raw"]="waypoint", ["zh"]="路径点", ["type"]="waypoint", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=true}}, ["category"]="movement", ["group"]="玩家与目标", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="getstring(1,args) 作为 waypoint 名，允许空格。"}}}, {["id"]="unwalkto", ["order"]=281, ["name"]="unwalkto", ["zh"]="停止跟随", ["summary"]="停止跟随某个玩家", ["desc"]="Stops following a player", ["aliases"]={"unfollow", "nowalkto", "nofollow"}, ["syntax"]="unwalkto / unfollow", ["params"]={}, ["category"]="movement", ["group"]="玩家与目标", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="orbit", ["order"]=282, ["name"]="orbit", ["zh"]="环绕玩家", ["summary"]="让角色绕玩家旋转，可设速度和距离", ["desc"]="Makes your character orbit around a player with an optional speed and an optional distance", ["aliases"]={}, ["syntax"]="orbit [player] [speed] [distance]", ["params"]={{["raw"]="player", ["zh"]="玩家", ["type"]="player", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}, {["raw"]="speed", ["zh"]="速度", ["type"]="number", ["required"]=false, ["default"]="0.2", ["defaultSource"]="implementation", ["allowSpaces"]=false}, {["raw"]="distance", ["zh"]="距离", ["type"]="number", ["required"]=false, ["default"]="6", ["defaultSource"]="implementation", ["allowSpaces"]=false}}, ["category"]="movement", ["group"]="玩家与目标", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="目标只取 getPlayer(...)[1]；speed 参数取 args[2] 默认 0.2，distance 取 args[3] 默认 6。"}}}, {["id"]="unorbit", ["order"]=283, ["name"]="unorbit", ["zh"]="取消环绕", ["summary"]="禁用orbit", ["desc"]="Disables orbit", ["aliases"]={}, ["syntax"]="unorbit", ["params"]={}, ["category"]="movement", ["group"]="玩家与目标", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="stareat", ["order"]=284, ["name"]="stareat", ["zh"]="注视玩家", ["summary"]="凝视或看向某个玩家", ["desc"]="Stare / look at a player", ["aliases"]={"stare"}, ["syntax"]="stareat / stare [player]", ["params"]={{["raw"]="player", ["zh"]="玩家", ["type"]="player", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="fun", ["group"]="玩家与目标", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="unstareat", ["order"]=285, ["name"]="unstareat", ["zh"]="取消注视", ["summary"]="禁用stareat", ["desc"]="Disables stareat", ["aliases"]={"unstare", "nostare", "nostareat"}, ["syntax"]="unstareat / unstare [player]", ["params"]={{["raw"]="player", ["zh"]="玩家", ["type"]="player", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="fun", ["group"]="玩家与目标", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="rolewatch", ["order"]=286, ["name"]="rolewatch", ["zh"]="群组监视", ["summary"]="有被监视群组的人加入服务器时通知", ["desc"]="Notify if someone from a watched group joins the server", ["aliases"]={}, ["syntax"]="rolewatch [group id] [role name]", ["params"]={{["raw"]="group id", ["zh"]="群组 ID", ["type"]="number", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}, {["raw"]="role name", ["zh"]="角色名称", ["type"]="text", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=true}}, ["category"]="utility", ["group"]="玩家与目标", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="groupId 取 tonumber(args[1] or 0)，roleName 取 getstring(2,args)（从第二个参数起拼接到末尾），故 role name 允许空格；数值 groupId 与 roleName 都存在才注册。"}}}, {["id"]="rolewatchstop", ["order"]=287, ["name"]="rolewatchstop", ["zh"]="停止群组监视", ["summary"]="禁用Rolewatch", ["desc"]="Disable Rolewatch", ["aliases"]={"unrolewatch"}, ["syntax"]="rolewatchstop / unrolewatch", ["params"]={}, ["category"]="utility", ["group"]="玩家与目标", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="rolewatchleave", ["order"]=288, ["name"]="rolewatchleave", ["zh"]="监视即退出", ["summary"]="切换监视群组成员加入时是否退出游戏", ["desc"]="Toggle if you should leave the game if someone from a watched group joins the server", ["aliases"]={"unrolewatch"}, ["syntax"]="rolewatchleave", ["params"]={}, ["category"]="utility", ["group"]="玩家与目标", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="staffwatch", ["order"]=289, ["name"]="staffwatch", ["zh"]="工作人员监视", ["summary"]="有游戏工作人员加入服务器时通知", ["desc"]="Notify if a staff member of the game joins the server", ["aliases"]={}, ["syntax"]="staffwatch", ["params"]={}, ["category"]="utility", ["group"]="玩家与目标", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="unstaffwatch", ["order"]=290, ["name"]="unstaffwatch", ["zh"]="停止工作人员监视", ["summary"]="禁用Staffwatch", ["desc"]="Disable Staffwatch", ["aliases"]={}, ["syntax"]="unstaffwatch", ["params"]={}, ["category"]="utility", ["group"]="玩家与目标", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="findfriendgroups", ["order"]=291, ["name"]="findfriendgroups", ["zh"]="查找好友群组", ["summary"]="若有玩家互为好友则通知你", ["desc"]="Notifies you if any players are friends with each other", ["aliases"]={}, ["syntax"]="findfriendgroups", ["params"]={}, ["category"]="utility", ["group"]="玩家与目标", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="handlekill", ["order"]=292, ["name"]="handlekill", ["zh"]="工具击杀", ["summary"]="用工具伤害杀死玩家（需要工具）", ["desc"]="Kills a player using tool damage (YOU NEED A TOOL)", ["aliases"]={"hkill"}, ["syntax"]="handlekill / hkill [player] [radius] (TOOL)", ["params"]={{["raw"]="player", ["zh"]="玩家", ["type"]="multi", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}, {["raw"]="radius", ["zh"]="半径", ["type"]="number", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="interaction", ["group"]="玩家与目标", ["client"]=false, ["tool"]=true, ["annotation"]="TOOL", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={"TOOL 指令：需要手持工具。", "需要手持工具。"}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="getPlayer 结果保存在 totlplrs 中，while 循环逐个 firetouchinterest；radius 缺省为 math.huge。"}}}, {["id"]="fling", ["order"]=293, ["name"]="fling", ["zh"]="甩飞", ["summary"]="触摸任何人都会甩飞他们", ["desc"]="Flings anyone you touch", ["aliases"]={}, ["syntax"]="fling", ["params"]={}, ["category"]="fun", ["group"]="玩家与目标", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="unfling", ["order"]=294, ["name"]="unfling", ["zh"]="取消甩飞", ["summary"]="禁用fling指令", ["desc"]="Disables the fling command", ["aliases"]={"nofling"}, ["syntax"]="unfling", ["params"]={}, ["category"]="fun", ["group"]="玩家与目标", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="flyfling", ["order"]=295, ["name"]="flyfling", ["zh"]="飞行甩飞", ["summary"]="基本等同invisfling但不隐身", ["desc"]="Basically the invisfling command but not invisible", ["aliases"]={}, ["syntax"]="flyfling [speed]", ["params"]={{["raw"]="speed", ["zh"]="速度", ["type"]="number", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="fun", ["group"]="玩家与目标", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="unflyfling", ["order"]=296, ["name"]="unflyfling", ["zh"]="取消飞行甩飞", ["summary"]="禁用flyfling指令", ["desc"]="Disables the flyfling command", ["aliases"]={}, ["syntax"]="unflyfling", ["params"]={}, ["category"]="fun", ["group"]="玩家与目标", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="walkfling", ["order"]=297, ["name"]="walkfling", ["zh"]="行走甩飞", ["summary"]="类似fling但不旋转", ["desc"]="Basically fling but no spinning", ["aliases"]={}, ["syntax"]="walkfling", ["params"]={}, ["category"]="fun", ["group"]="玩家与目标", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="unwalkfling", ["order"]=298, ["name"]="unwalkfling", ["zh"]="取消行走甩飞", ["summary"]="禁用walkfling", ["desc"]="Disables walkfling", ["aliases"]={"nowalkfling"}, ["syntax"]="unwalkfling / nowalkfling", ["params"]={}, ["category"]="fun", ["group"]="玩家与目标", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="invisfling", ["order"]=299, ["name"]="invisfling", ["zh"]="隐形甩飞", ["summary"]="启用隐形甩飞（隐身部分已被修补，可先用god指令）", ["desc"]="Enables invisible fling (the invis part is patched, try using the god command before using this)", ["aliases"]={}, ["syntax"]="invisfling", ["params"]={}, ["category"]="fun", ["group"]="玩家与目标", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="antifling", ["order"]=300, ["name"]="antifling", ["zh"]="防甩飞", ["summary"]="禁用玩家碰撞以防止被甩飞", ["desc"]="Disables player collisions to prevent you from being flung", ["aliases"]={}, ["syntax"]="antifling", ["params"]={}, ["category"]="player", ["group"]="玩家与目标", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="unantifling", ["order"]=301, ["name"]="unantifling", ["zh"]="取消防甩飞", ["summary"]="禁用antifling", ["desc"]="Disables antifling", ["aliases"]={}, ["syntax"]="unantifling", ["params"]={}, ["category"]="player", ["group"]="玩家与目标", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="loopoof", ["order"]=302, ["name"]="loopoof", ["zh"]="循环OOF音效", ["summary"]="循环播放所有人的角色音效（所有人都能听到）", ["desc"]="Loops everyones character sounds (everyone can hear)", ["aliases"]={}, ["syntax"]="loopoof", ["params"]={}, ["category"]="fun", ["group"]="玩家与目标", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="unloopoof", ["order"]=303, ["name"]="unloopoof", ["zh"]="停止OOF循环", ["summary"]="停止oof混乱", ["desc"]="Stops the oof chaos", ["aliases"]={}, ["syntax"]="unloopoof", ["params"]={}, ["category"]="fun", ["group"]="玩家与目标", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="muteboombox", ["order"]=304, ["name"]="muteboombox", ["zh"]="静音手提音响", ["summary"]="静音某人的手提音响", ["desc"]="Mutes someones boombox", ["aliases"]={"mutebb"}, ["syntax"]="muteboombox / mutebb [player]", ["params"]={{["raw"]="player", ["zh"]="玩家", ["type"]="multi", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="fun", ["group"]="玩家与目标", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="遍历全部 getPlayer 结果，停止每个目标角色和背包里正在播放的 Sound。"}}}, {["id"]="unmuteboombox", ["order"]=305, ["name"]="unmuteboombox", ["zh"]="取消音响静音", ["summary"]="取消某人的手提音响静音", ["desc"]="Unmutes someones boombox", ["aliases"]={"unmutebb"}, ["syntax"]="unmuteboombox / unmutebb [player]", ["params"]={{["raw"]="player", ["zh"]="玩家", ["type"]="multi", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="fun", ["group"]="玩家与目标", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="遍历全部 getPlayer 结果并恢复每个目标角色中暂停的 Sound。"}}}, {["id"]="killsounds", ["order"]=306, ["name"]="killsounds", ["zh"]="销毁音效", ["summary"]="销毁所有声音", ["desc"]="Destroys all sounds", ["aliases"]={"destroysounds", "nosounds"}, ["syntax"]="killsounds", ["params"]={}, ["category"]="fun", ["group"]="玩家与目标", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="loopkillsounds", ["order"]=307, ["name"]="loopkillsounds", ["zh"]="循环销毁音效", ["summary"]="销毁所有声音及之后出现的声音", ["desc"]="Destroys all sounds and future sounds", ["aliases"]={"lksounds"}, ["syntax"]="loopkillsounds", ["params"]={}, ["category"]="fun", ["group"]="玩家与目标", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="unloopkillsounds", ["order"]=308, ["name"]="unloopkillsounds", ["zh"]="停止循环销毁音效", ["summary"]="禁用loopkillsounds", ["desc"]="Disables loopkillsounds", ["aliases"]={"unlksounds"}, ["syntax"]="unloopkillsounds", ["params"]={}, ["category"]="fun", ["group"]="玩家与目标", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="stopsounds", ["order"]=309, ["name"]="stopsounds", ["zh"]="停止音效", ["summary"]="停止所有声音", ["desc"]="Stops all sounds", ["aliases"]={}, ["syntax"]="stopsounds", ["params"]={}, ["category"]="fun", ["group"]="玩家与目标", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="pausesounds", ["order"]=310, ["name"]="pausesounds", ["zh"]="暂停音效", ["summary"]="暂停所有声音", ["desc"]="Pauses all sounds", ["aliases"]={}, ["syntax"]="pausesounds", ["params"]={}, ["category"]="fun", ["group"]="玩家与目标", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="playsounds", ["order"]=311, ["name"]="playsounds", ["zh"]="播放音效", ["summary"]="播放所有声音", ["desc"]="Plays all sounds", ["aliases"]={}, ["syntax"]="playsounds", ["params"]={}, ["category"]="fun", ["group"]="玩家与目标", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="hitboxes", ["order"]=312, ["name"]="hitboxes", ["zh"]="显示碰撞箱", ["summary"]="显示所有已渲染的包围盒", ["desc"]="Shows all rendered bounding boxes", ["aliases"]={}, ["syntax"]="hitboxes", ["params"]={}, ["category"]="visual", ["group"]="玩家与目标", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="unhitboxes", ["order"]=313, ["name"]="unhitboxes", ["zh"]="关闭碰撞箱", ["summary"]="停止显示所有已渲染的包围盒", ["desc"]="Stops showing all rendered bounding boxes", ["aliases"]={}, ["syntax"]="unhitboxes", ["params"]={}, ["category"]="visual", ["group"]="玩家与目标", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="hitbox", ["order"]=314, ["name"]="hitbox", ["zh"]="玩家碰撞箱", ["summary"]="扩大玩家HumanoidRootPart的碰撞箱（默认1）", ["desc"]="Expands the hitbox for players HumanoidRootPart (default is 1)", ["aliases"]={}, ["syntax"]="hitbox [player] [size] [transparency]", ["params"]={{["raw"]="player", ["zh"]="玩家", ["type"]="multi", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}, {["raw"]="size", ["zh"]="大小", ["type"]="number", ["required"]=false, ["default"]="1", ["defaultSource"]="both", ["allowSpaces"]=false}, {["raw"]="transparency", ["zh"]="透明度", ["type"]="number", ["required"]=false, ["default"]="0.4", ["defaultSource"]="implementation", ["allowSpaces"]=false}}, ["category"]="player", ["group"]="玩家与目标", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="遍历全部非 speaker 目标；transparency 默认 0.4。DESC 称 size 默认 1，handler 在缺参或 size==1 时把 RootPart 重置为 2,1,1；无显式范围校验。"}}}, {["id"]="headsize", ["order"]=315, ["name"]="headsize", ["zh"]="头部大小", ["summary"]="扩大玩家Head的头部大小（默认1）", ["desc"]="Expands the head size for players Head (default is 1)", ["aliases"]={}, ["syntax"]="headsize [player] [size]", ["params"]={{["raw"]="player", ["zh"]="玩家", ["type"]="multi", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}, {["raw"]="size", ["zh"]="大小", ["type"]="number", ["required"]=false, ["default"]="1", ["defaultSource"]="both", ["allowSpaces"]=false}}, ["category"]="player", ["group"]="玩家与目标", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="遍历全部目标（跳过 speaker）；DESC 称 size 默认 1，handler 在缺参或 size==1 时把 Head 重置为 2,1,1。"}}}, {["id"]="reset", ["order"]=316, ["name"]="reset", ["zh"]="重置角色", ["summary"]="正常重置你的角色", ["desc"]="Resets your character normally", ["aliases"]={}, ["syntax"]="reset", ["params"]={}, ["category"]="player", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="respawn", ["order"]=317, ["name"]="respawn", ["zh"]="重生", ["summary"]="让你重生", ["desc"]="Respawns you", ["aliases"]={}, ["syntax"]="respawn", ["params"]={}, ["category"]="player", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={";drophats\\respawn"}, ["notes"]={}}, {["id"]="refresh", ["order"]=318, ["name"]="refresh", ["zh"]="原地刷新", ["summary"]="重生并回到同一位置", ["desc"]="Respawns and brings you back to the same position", ["aliases"]={"re"}, ["syntax"]="refresh / re", ["params"]={}, ["category"]="player", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={";enable inventory\\enable playerlist\\refresh"}, ["notes"]={}}, {["id"]="god", ["order"]=319, ["name"]="god", ["zh"]="无敌", ["summary"]="让角色在多数游戏中难以被杀死", ["desc"]="Makes your character difficult to kill in most games", ["aliases"]={}, ["syntax"]="god", ["params"]={}, ["category"]="player", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="invisible", ["order"]=320, ["name"]="invisible", ["zh"]="隐身", ["summary"]="让其他玩家看不到你", ["desc"]="Makes you invisible to other players", ["aliases"]={"invis"}, ["syntax"]="invisible / invis", ["params"]={}, ["category"]="player", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="visible", ["order"]=321, ["name"]="visible", ["zh"]="显形", ["summary"]="让其他玩家重新看到你", ["desc"]="Makes you visible to other players", ["aliases"]={"vis", "uninvisible"}, ["syntax"]="visible / vis", ["params"]={}, ["category"]="player", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="toolinvisible", ["order"]=322, ["name"]="toolinvisible", ["zh"]="隐身用工具", ["summary"]="让其他玩家看不到你且可使用工具", ["desc"]="Makes you invisible to other players and able to use tools", ["aliases"]={"toolinvis", "tinvis"}, ["syntax"]="toolinvisible / toolinvis / tinvis", ["params"]={}, ["category"]="player", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="speed", ["order"]=323, ["name"]="speed", ["zh"]="行走速度", ["summary"]="更改行走速度（默认16）", ["desc"]="Change your walkspeed (default is 16)", ["aliases"]={"ws", "walkspeed"}, ["syntax"]="speed / ws / walkspeed [num]", ["params"]={{["raw"]="num", ["zh"]="数值", ["type"]="number", ["required"]=false, ["default"]="16", ["defaultSource"]="description", ["allowSpaces"]=false}}, ["category"]="movement", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="spoofspeed", ["order"]=324, ["name"]="spoofspeed", ["zh"]="伪装行走速度", ["summary"]="在客户端伪装你的WalkSpeed", ["desc"]="Spoofs your WalkSpeed on the Client", ["aliases"]={"spoofws", "spoofwalkspeed"}, ["syntax"]="spoofspeed / spoofws [num]", ["params"]={{["raw"]="num", ["zh"]="数值", ["type"]="number", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="movement", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="loopspeed", ["order"]=325, ["name"]="loopspeed", ["zh"]="循环行走速度", ["summary"]="循环设置行走速度", ["desc"]="Loops your walkspeed", ["aliases"]={"loopws"}, ["syntax"]="loopspeed / loopws [num]", ["params"]={{["raw"]="num", ["zh"]="数值", ["type"]="number", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="movement", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="unloopspeed", ["order"]=326, ["name"]="unloopspeed", ["zh"]="取消循环速度", ["summary"]="关闭loopspeed", ["desc"]="Turns off loopspeed", ["aliases"]={"unloopws"}, ["syntax"]="unloopspeed / unloopws", ["params"]={}, ["category"]="movement", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="hipheight", ["order"]=327, ["name"]="hipheight", ["zh"]="髋部高度", ["summary"]="调整髋部高度", ["desc"]="Adjusts hip height", ["aliases"]={"hheight"}, ["syntax"]="hipheight / hheight [num]", ["params"]={{["raw"]="num", ["zh"]="数值", ["type"]="number", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="movement", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="jumppower", ["order"]=328, ["name"]="jumppower", ["zh"]="跳跃力", ["summary"]="更改玩家跳跃高度（默认50）", ["desc"]="Change a players jump height (default is 50)", ["aliases"]={"jpower", "jp"}, ["syntax"]="jumppower / jpower / jp [num]", ["params"]={{["raw"]="num", ["zh"]="数值", ["type"]="number", ["required"]=false, ["default"]="50", ["defaultSource"]="description", ["allowSpaces"]=false}}, ["category"]="movement", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="spoofjumppower", ["order"]=329, ["name"]="spoofjumppower", ["zh"]="伪装跳跃力", ["summary"]="在客户端伪装你的JumpPower", ["desc"]="Spoofs your JumpPower on the Client", ["aliases"]={"spoofjp"}, ["syntax"]="spoofjumppower / spoofjp [num]", ["params"]={{["raw"]="num", ["zh"]="数值", ["type"]="number", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="movement", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="loopjumppower", ["order"]=330, ["name"]="loopjumppower", ["zh"]="循环跳跃力", ["summary"]="循环设置跳跃高度", ["desc"]="Loops your jump height", ["aliases"]={"loopjp", "loopjpower"}, ["syntax"]="loopjumppower / loopjp [num]", ["params"]={{["raw"]="num", ["zh"]="数值", ["type"]="number", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="movement", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="unloopjumppower", ["order"]=331, ["name"]="unloopjumppower", ["zh"]="取消循环跳跃", ["summary"]="关闭loopjumppower", ["desc"]="Turns off loopjumppower", ["aliases"]={"unloopjp", "unloopjpower"}, ["syntax"]="unloopjumppower / unloopjp", ["params"]={}, ["category"]="movement", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="maxslopeangle", ["order"]=332, ["name"]="maxslopeangle", ["zh"]="最大坡度", ["summary"]="调整MaxSlopeAngle", ["desc"]="Adjusts MaxSlopeAngle", ["aliases"]={"msa"}, ["syntax"]="maxslopeangle / msa [num]", ["params"]={{["raw"]="num", ["zh"]="数值", ["type"]="number", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="movement", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="gravity", ["order"]=333, ["name"]="gravity", ["zh"]="重力", ["summary"]="更改你的重力", ["desc"]="Change your gravity", ["aliases"]={"grav"}, ["syntax"]="gravity / grav [num] (CLIENT)", ["params"]={{["raw"]="num", ["zh"]="数值", ["type"]="number", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="movement", ["group"]="角色与物理", ["client"]=true, ["tool"]=false, ["annotation"]="CLIENT", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={"CLIENT 指令：仅在客户端生效，不复制到服务器。"}, ["examples"]={}, ["notes"]={}}, {["id"]="sit", ["order"]=334, ["name"]="sit", ["zh"]="坐下", ["summary"]="让角色坐下", ["desc"]="Makes your character sit", ["aliases"]={}, ["syntax"]="sit", ["params"]={}, ["category"]="player", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="lay", ["order"]=335, ["name"]="lay", ["zh"]="躺下", ["summary"]="让角色躺下", ["desc"]="Makes your character lay down", ["aliases"]={"laydown"}, ["syntax"]="lay / laydown", ["params"]={}, ["category"]="player", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="climb", ["order"]=336, ["name"]="climb", ["zh"]="攀爬", ["summary"]="在空中攀爬", ["desc"]="Climb on nothing", ["aliases"]={"clamber"}, ["syntax"]="climb", ["params"]={}, ["category"]="movement", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="unclimb", ["order"]=337, ["name"]="unclimb", ["zh"]="停止攀爬", ["summary"]="停止攀爬", ["desc"]="Stop climbing", ["aliases"]={"unclamber"}, ["syntax"]="unclimb", ["params"]={}, ["category"]="movement", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="sitwalk", ["order"]=338, ["name"]="sitwalk", ["zh"]="坐姿行走", ["summary"]="让角色保持坐姿仍能行走", ["desc"]="Makes your character sit while still being able to walk", ["aliases"]={}, ["syntax"]="sitwalk", ["params"]={}, ["category"]="player", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="unsitwalk", ["order"]=339, ["name"]="unsitwalk", ["zh"]="取消坐姿行走", ["summary"]="禁用sitwalk", ["desc"]="Disables sitwalk", ["aliases"]={}, ["syntax"]="unsitwalk", ["params"]={}, ["category"]="player", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="nosit", ["order"]=340, ["name"]="nosit", ["zh"]="阻止坐下", ["summary"]="防止角色坐下", ["desc"]="Prevents your character from sitting", ["aliases"]={}, ["syntax"]="nosit", ["params"]={}, ["category"]="player", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="unnosit", ["order"]=341, ["name"]="unnosit", ["zh"]="取消阻止坐下", ["summary"]="禁用nosit", ["desc"]="Disables nosit", ["aliases"]={}, ["syntax"]="unnosit", ["params"]={}, ["category"]="player", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="jump", ["order"]=342, ["name"]="jump", ["zh"]="跳跃", ["summary"]="让角色跳跃", ["desc"]="Makes your character jump", ["aliases"]={}, ["syntax"]="jump", ["params"]={}, ["category"]="movement", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="infinitejump", ["order"]=343, ["name"]="infinitejump", ["zh"]="无限跳", ["summary"]="反复按跳跃键即可在空中上升", ["desc"]="Allows you to climb into the air by repeatedly pressing jump", ["aliases"]={"infjump"}, ["syntax"]="infinitejump / infjump", ["params"]={}, ["category"]="movement", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="uninfinitejump", ["order"]=344, ["name"]="uninfinitejump", ["zh"]="取消无限跳", ["summary"]="禁用infinitejump", ["desc"]="Disables infinitejump", ["aliases"]={"uninfjump", "noinfjump", "noinfinitejump"}, ["syntax"]="uninfinitejump / uninfjump", ["params"]={}, ["category"]="movement", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="flyjump", ["order"]=345, ["name"]="flyjump", ["zh"]="飞行跳", ["summary"]="按住跳跃键即可持续向上飞的无限跳", ["desc"]="Infinite jump that continuously flies upward just by holding the jump button", ["aliases"]={}, ["syntax"]="flyjump", ["params"]={}, ["category"]="movement", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="unflyjump", ["order"]=346, ["name"]="unflyjump", ["zh"]="取消飞行跳", ["summary"]="禁用flyjump", ["desc"]="Disables flyjump", ["aliases"]={"noflyjump"}, ["syntax"]="unflyjump", ["params"]={}, ["category"]="movement", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="autojump", ["order"]=347, ["name"]="autojump", ["zh"]="自动跳", ["summary"]="撞到物体时自动跳跃", ["desc"]="Automatically jumps when you run into an object", ["aliases"]={"ajump"}, ["syntax"]="autojump / ajump", ["params"]={}, ["category"]="movement", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="unautojump", ["order"]=348, ["name"]="unautojump", ["zh"]="取消自动跳", ["summary"]="禁用autojump", ["desc"]="Disables autojump", ["aliases"]={"unajump", "noautojump", "noajump"}, ["syntax"]="unautojump / unajump", ["params"]={}, ["category"]="movement", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="edgejump", ["order"]=349, ["name"]="edgejump", ["zh"]="边缘跳", ["summary"]="到达物体边缘时自动跳跃", ["desc"]="Automatically jumps when you get to the edge of an object", ["aliases"]={"ejump"}, ["syntax"]="edgejump / ejump", ["params"]={}, ["category"]="movement", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="unedgejump", ["order"]=350, ["name"]="unedgejump", ["zh"]="取消边缘跳", ["summary"]="禁用edgejump", ["desc"]="Disables edgejump", ["aliases"]={"unejump", "noedgejump", "noejump"}, ["syntax"]="unedgejump / unejump", ["params"]={}, ["category"]="movement", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="bunnyhop", ["order"]=351, ["name"]="bunnyhop", ["zh"]="兔子跳", ["summary"]="即使不按跳跃键也会持续跳跃", ["desc"]="Causes you to keep jumping even without holding jump", ["aliases"]={"bhop"}, ["syntax"]="bunnyhop / bhop", ["params"]={}, ["category"]="movement", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="unbunnyhop", ["order"]=352, ["name"]="unbunnyhop", ["zh"]="取消兔子跳", ["summary"]="禁用bunnyhop", ["desc"]="Disables bunnyhop", ["aliases"]={"unbhop"}, ["syntax"]="unbunnyhop / unbhop", ["params"]={}, ["category"]="movement", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="platformstand", ["order"]=353, ["name"]="platformstand", ["zh"]="平台站立", ["summary"]="启用PlatformStand", ["desc"]="Enables PlatformStand", ["aliases"]={"stun"}, ["syntax"]="platformstand / stun", ["params"]={}, ["category"]="player", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="unplatformstand", ["order"]=354, ["name"]="unplatformstand", ["zh"]="取消平台站立", ["summary"]="禁用PlatformStand", ["desc"]="Disables PlatformStand", ["aliases"]={"unstun", "nostun", "noplatformstand"}, ["syntax"]="unplatformstand / unstun", ["params"]={}, ["category"]="player", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="norotate", ["order"]=355, ["name"]="norotate", ["zh"]="禁止自动旋转", ["summary"]="禁用AutoRotate", ["desc"]="Disables AutoRotate", ["aliases"]={"noautorotate"}, ["syntax"]="norotate / noautorotate", ["params"]={}, ["category"]="player", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="unnorotate", ["order"]=356, ["name"]="unnorotate", ["zh"]="恢复自动旋转", ["summary"]="启用AutoRotate", ["desc"]="Enables AutoRotate", ["aliases"]={"autorotate"}, ["syntax"]="unnorotate / autorotate", ["params"]={}, ["category"]="player", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="enablestate", ["order"]=357, ["name"]="enablestate", ["zh"]="启用状态", ["summary"]="启用一种Humanoid状态类型", ["desc"]="Enables a humanoid state type", ["aliases"]={}, ["syntax"]="enablestate [StateType]", ["params"]={{["raw"]="StateType", ["zh"]="状态类型", ["type"]="stateType", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["options"]={"FallingDown", "Ragdoll", "GettingUp", "Jumping", "Swimming", "Freefall", "Flying", "Landed", "Running", "RunningNoPhysics", "StrafingNoPhysics", "Climbing", "Seated", "PlatformStanding", "Dead", "Physics", "None"}, ["allowSpaces"]=false}}, ["category"]="player", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="与 disablestate 共用 state_change，仅 endis 为 true；缺参无操作，不标 required。"}}}, {["id"]="disablestate", ["order"]=358, ["name"]="disablestate", ["zh"]="禁用状态", ["summary"]="禁用一种Humanoid状态类型", ["desc"]="Disables a humanoid state type", ["aliases"]={}, ["syntax"]="disablestate [StateType]", ["params"]={{["raw"]="StateType", ["zh"]="状态类型", ["type"]="stateType", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["options"]={"FallingDown", "Ragdoll", "GettingUp", "Jumping", "Swimming", "Freefall", "Flying", "Landed", "Running", "RunningNoPhysics", "StrafingNoPhysics", "Climbing", "Seated", "PlatformStanding", "Dead", "Physics", "None"}, ["allowSpaces"]=false}}, ["category"]="player", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="state_change 先用 tonumber；非数字则 Enum.HumanoidStateType[args[1]] 原样大小写查表。缺参 handler 无操作，不标 required。"}}}, {["id"]="team", ["order"]=359, ["name"]="team", ["zh"]="切换队伍", ["summary"]="更改你的队伍，有时能骗过LocalScript", ["desc"]="Changes your team. Sometimes fools LocalScripts.", ["aliases"]={}, ["syntax"]="team [team name] (CLIENT)", ["params"]={{["raw"]="team name", ["zh"]="队伍名称", ["type"]="team", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=true}}, ["category"]="player", ["group"]="角色与物理", ["client"]=true, ["tool"]=false, ["annotation"]="CLIENT", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={"CLIENT 指令：仅在客户端生效，不复制到服务器。"}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="getstring(1,args) 允许空格，但只在 Teams 服务现有队伍中做大小写不敏感的 Lua match；找不到就 notify Invalid Team，不支持任意自由输入。"}}}, {["id"]="nobillboardgui", ["order"]=360, ["name"]="nobillboardgui", ["zh"]="移除名牌界面", ["summary"]="移除玩家身上的广告牌和表面GUI（如咖啡厅名牌）", ["desc"]="Removes billboard and surface GUIs from your players (i.e. name GUIs at cafes)", ["aliases"]={"nobgui", "noname", "unbgui", "unbillboardgui", "rohg"}, ["syntax"]="nobillboardgui / nobgui / noname", ["params"]={}, ["category"]="visual", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="loopnobgui", ["order"]=361, ["name"]="loopnobgui", ["zh"]="循环移除名牌", ["summary"]="循环移除玩家身上的广告牌和表面GUI", ["desc"]="Loop removes billboard and surface GUIs from your players (i.e. name GUIs at cafes)", ["aliases"]={"loopnoname", "loopunbgui", "loopnobillboardgui", "loopunbillboardgui", "looprohg"}, ["syntax"]="loopnobgui / loopnoname", ["params"]={}, ["category"]="visual", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="unloopnobgui", ["order"]=362, ["name"]="unloopnobgui", ["zh"]="取消循环名牌", ["summary"]="禁用loopnobgui", ["desc"]="Disables loopnobgui", ["aliases"]={"unloopnoname", "unloopunbgui", "unloopnobillboardgui", "unloopunbillboardgui", "unlooprohg"}, ["syntax"]="unloopnobgui / unloopnoname", ["params"]={}, ["category"]="visual", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="noarms", ["order"]=363, ["name"]="noarms", ["zh"]="移除手臂", ["summary"]="移除你的手臂", ["desc"]="Removes your arms", ["aliases"]={"rarms"}, ["syntax"]="noarms", ["params"]={}, ["category"]="player", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="nolegs", ["order"]=364, ["name"]="nolegs", ["zh"]="移除腿", ["summary"]="移除你的腿", ["desc"]="Removes your legs", ["aliases"]={"rlegs"}, ["syntax"]="nolegs", ["params"]={}, ["category"]="player", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="nolimbs", ["order"]=365, ["name"]="nolimbs", ["zh"]="移除四肢", ["summary"]="移除你的四肢", ["desc"]="Removes your limbs", ["aliases"]={"rlimbs"}, ["syntax"]="nolimbs", ["params"]={}, ["category"]="player", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="nohead", ["order"]=366, ["name"]="nohead", ["zh"]="隐藏头部", ["summary"]="隐藏你的头", ["desc"]="Hides your head", ["aliases"]={"headless"}, ["syntax"]="nohead / headless (CLIENT)", ["params"]={}, ["category"]="player", ["group"]="角色与物理", ["client"]=true, ["tool"]=false, ["annotation"]="CLIENT", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={"CLIENT 指令：仅在客户端生效，不复制到服务器。"}, ["examples"]={}, ["notes"]={}}, {["id"]="rehead", ["order"]=367, ["name"]="rehead", ["zh"]="显示头部", ["summary"]="重新显示你的头", ["desc"]="Shows your head", ["aliases"]={"unheadless"}, ["syntax"]="rehead / unheadless (CLIENT)", ["params"]={}, ["category"]="player", ["group"]="角色与物理", ["client"]=true, ["tool"]=false, ["annotation"]="CLIENT", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={"CLIENT 指令：仅在客户端生效，不复制到服务器。"}, ["examples"]={}, ["notes"]={}}, {["id"]="naked", ["order"]=368, ["name"]="naked", ["zh"]="脱掉衣服", ["summary"]="移除你的服装", ["desc"]="Removes your clothing", ["aliases"]={}, ["syntax"]="naked (CLIENT)", ["params"]={}, ["category"]="player", ["group"]="角色与物理", ["client"]=true, ["tool"]=false, ["annotation"]="CLIENT", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={"CLIENT 指令：仅在客户端生效，不复制到服务器。"}, ["examples"]={}, ["notes"]={}}, {["id"]="noface", ["order"]=369, ["name"]="noface", ["zh"]="移除脸部", ["summary"]="移除你的脸", ["desc"]="Removes your face", ["aliases"]={"removeface"}, ["syntax"]="noface / removeface", ["params"]={}, ["category"]="player", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="blockhead", ["order"]=370, ["name"]="blockhead", ["zh"]="方块头", ["summary"]="把你的头变成方块", ["desc"]="Turns your head into a block", ["aliases"]={}, ["syntax"]="blockhead", ["params"]={}, ["category"]="fun", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="blockhats", ["order"]=371, ["name"]="blockhats", ["zh"]="方块帽子", ["summary"]="把你的帽子变成方块", ["desc"]="Turns your hats into blocks", ["aliases"]={}, ["syntax"]="blockhats", ["params"]={}, ["category"]="fun", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="blocktool", ["order"]=372, ["name"]="blocktool", ["zh"]="方块工具", ["summary"]="将当前选中的工具变成方块", ["desc"]="Turns the currently selected tool into a block", ["aliases"]={}, ["syntax"]="blocktool", ["params"]={}, ["category"]="fun", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="creeper", ["order"]=373, ["name"]="creeper", ["zh"]="苦力怕外观", ["summary"]="让你看起来像苦力怕", ["desc"]="Makes you look like a creeper", ["aliases"]={}, ["syntax"]="creeper", ["params"]={}, ["category"]="fun", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="drophats", ["order"]=374, ["name"]="drophats", ["zh"]="掉落帽子", ["summary"]="掉落你的帽子", ["desc"]="Drops your hats", ["aliases"]={"drophat"}, ["syntax"]="drophats", ["params"]={}, ["category"]="fun", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={";10^3^drophats", ";drophats\\respawn"}, ["notes"]={}}, {["id"]="nohats", ["order"]=375, ["name"]="nohats", ["zh"]="删除帽子", ["summary"]="删除你的帽子", ["desc"]="Deletes your hats", ["aliases"]={"deletehats", "rhats"}, ["syntax"]="nohats / deletehats / rhats", ["params"]={}, ["category"]="player", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="hatspin", ["order"]=376, ["name"]="hatspin", ["zh"]="帽子旋转", ["summary"]="旋转角色的饰品", ["desc"]="Spins your characters accessories", ["aliases"]={"spinhats"}, ["syntax"]="hatspin / spinhats [speed]", ["params"]={{["raw"]="speed", ["zh"]="速度", ["type"]="number", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="fun", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="unhatspin", ["order"]=377, ["name"]="unhatspin", ["zh"]="取消帽子旋转", ["summary"]="撤销spinhats", ["desc"]="Undoes spinhats", ["aliases"]={"unspinhats"}, ["syntax"]="unhatspin / unspinhats", ["params"]={}, ["category"]="fun", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="clearhats", ["order"]=378, ["name"]="clearhats", ["zh"]="清除全场帽子", ["summary"]="清除工作区中的帽子", ["desc"]="Clears hats in the workspace", ["aliases"]={"cleanhats"}, ["syntax"]="clearhats / cleanhats", ["params"]={}, ["category"]="interaction", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="chardelete", ["order"]=379, ["name"]="chardelete", ["zh"]="删除角色部件", ["summary"]="从你的角色中移除指定名称的部件", ["desc"]="Removes any part with a certain name from your character", ["aliases"]={"cd", "charremove"}, ["syntax"]="chardelete / cd [instance name]", ["params"]={{["raw"]="instance name", ["zh"]="实例名称", ["type"]="text", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=true}}, ["category"]="player", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="getstring(1,args) 比较角色后代 Name，允许空格。"}}}, {["id"]="chardeleteclass", ["order"]=380, ["name"]="chardeleteclass", ["zh"]="按类删角色部件", ["summary"]="从你的角色中移除指定类名的部件", ["desc"]="Removes any part with a certain classname from your character", ["aliases"]={"cdc", "charremoveclass", "chardeleteclassname", "charremoveclassname"}, ["syntax"]="chardeleteclass / cdc [class name]", ["params"]={{["raw"]="class name", ["zh"]="类名", ["type"]="class", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=true}}, ["category"]="player", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="getstring(1,args) 比较角色后代 ClassName，允许空格。"}}}, {["id"]="deletevelocity", ["order"]=381, ["name"]="deletevelocity", ["zh"]="清除速度力", ["summary"]="移除你角色中的速度或力实例", ["desc"]="Removes any velocity / force instances in your character", ["aliases"]={"dv", "removeforces", "removevelocity"}, ["syntax"]="deletevelocity / dv / removeforces", ["params"]={}, ["category"]="player", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="weaken", ["order"]=382, ["name"]="weaken", ["zh"]="削弱密度", ["summary"]="通过CustomPhysicalProperties降低角色密度", ["desc"]="Makes your character less dense via CustomPhysicalProperties", ["aliases"]={}, ["syntax"]="weaken [num]", ["params"]={{["raw"]="num", ["zh"]="数值", ["type"]="number", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="player", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="unweaken", ["order"]=383, ["name"]="unweaken", ["zh"]="恢复密度", ["summary"]="将角色CustomPhysicalProperties恢复默认", ["desc"]="Sets your characters CustomPhysicalProperties to default", ["aliases"]={"unstrengthen"}, ["syntax"]="unweaken", ["params"]={}, ["category"]="player", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="strengthen", ["order"]=384, ["name"]="strengthen", ["zh"]="强化密度", ["summary"]="通过CustomPhysicalProperties提高角色密度", ["desc"]="Makes your character more dense via CustomPhysicalProperties", ["aliases"]={}, ["syntax"]="strengthen [num]", ["params"]={{["raw"]="num", ["zh"]="数值", ["type"]="number", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="player", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="unstrengthen", ["order"]=385, ["name"]="unstrengthen", ["zh"]="取消强化密度", ["summary"]="将角色CustomPhysicalProperties恢复默认", ["desc"]="Sets your characters CustomPhysicalProperties to default", ["aliases"]={}, ["syntax"]="unstrengthen", ["params"]={}, ["category"]="player", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="breakvelocity", ["order"]=386, ["name"]="breakvelocity", ["zh"]="清零速度", ["summary"]="将角色速度设为0", ["desc"]="Sets your characters velocity to 0", ["aliases"]={}, ["syntax"]="breakvelocity", ["params"]={}, ["category"]="player", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="spin", ["order"]=387, ["name"]="spin", ["zh"]="旋转角色", ["summary"]="旋转你的角色", ["desc"]="Spins your character", ["aliases"]={}, ["syntax"]="spin [speed]", ["params"]={{["raw"]="speed", ["zh"]="速度", ["type"]="number", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="fun", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="unspin", ["order"]=388, ["name"]="unspin", ["zh"]="取消旋转", ["summary"]="禁用spin", ["desc"]="Disables spin", ["aliases"]={}, ["syntax"]="unspin", ["params"]={}, ["category"]="fun", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="split", ["order"]=389, ["name"]="split", ["zh"]="劈成两半", ["summary"]="把你的角色劈成两半", ["desc"]="Splits your character in half", ["aliases"]={}, ["syntax"]="split", ["params"]={}, ["category"]="fun", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="nilchar", ["order"]=390, ["name"]="nilchar", ["zh"]="角色置空", ["summary"]="将角色的Parent设为nil", ["desc"]="Sets your characters parent to nil", ["aliases"]={}, ["syntax"]="nilchar", ["params"]={}, ["category"]="player", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="unnilchar", ["order"]=391, ["name"]="unnilchar", ["zh"]="恢复角色", ["summary"]="将角色的Parent设为workspace", ["desc"]="Sets your characters parent to workspace", ["aliases"]={"nonilchar"}, ["syntax"]="unnilchar / nonilchar", ["params"]={}, ["category"]="player", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="noroot", ["order"]=392, ["name"]="noroot", ["zh"]="移除根部件", ["summary"]="移除角色的HumanoidRootPart", ["desc"]="Removes your characters HumanoidRootPart", ["aliases"]={"removeroot", "rroot"}, ["syntax"]="noroot / removeroot / rroot", ["params"]={}, ["category"]="player", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="replaceroot", ["order"]=393, ["name"]="replaceroot", ["zh"]="替换根部件", ["summary"]="替换角色的HumanoidRootPart", ["desc"]="Replaces your characters HumanoidRootPart", ["aliases"]={"replacerootpart"}, ["syntax"]="replaceroot", ["params"]={}, ["category"]="player", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="clearcharappearance", ["order"]=394, ["name"]="clearcharappearance", ["zh"]="清除角色外观", ["summary"]="移除所有饰品、衬衫、裤子、CharacterMesh和BodyColors", ["desc"]="Removes all accessory, shirt, pants, charactermesh, and bodycolors", ["aliases"]={"clearchar", "clrchar"}, ["syntax"]="clearcharappearance / clearchar / clrchar", ["params"]={}, ["category"]="player", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="tpwalk", ["order"]=395, ["name"]="tpwalk", ["zh"]="移动传送", ["summary"]="朝你移动的方向传送", ["desc"]="Teleports you to your move direction", ["aliases"]={"teleportwalk"}, ["syntax"]="tpwalk / teleportwalk [num]", ["params"]={{["raw"]="num", ["zh"]="数值", ["type"]="number", ["required"]=false, ["default"]="1", ["defaultSource"]="implementation", ["allowSpaces"]=false}}, ["category"]="movement", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="速度默认 1；handler 还读取未写入官方语法的 args[2]：parseBoolean(args[2]) 控制叠加堆栈。"}, {["source"]="官方源码核对", ["text"]="官方语法只声明 [num]，但源码还会读取 args[2] 作为布尔值。"}}}, {["id"]="untpwalk", ["order"]=396, ["name"]="untpwalk", ["zh"]="取消移动传送", ["summary"]="撤销tpwalk或teleportwalk", ["desc"]="Undoes tpwalk / teleportwalk", ["aliases"]={"unteleportwalk"}, ["syntax"]="untpwalk / unteleportwalk", ["params"]={}, ["category"]="movement", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="infpathtools", ["order"]=397, ["name"]="infpathtools", ["zh"]="无限工具路径", ["summary"]="让工具沿无限路径移动", ["desc"]="Makes your tools go in a infinity path", ["aliases"]={}, ["syntax"]="infpathtools", ["params"]={}, ["category"]="interaction", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="uninfpathtools", ["order"]=398, ["name"]="uninfpathtools", ["zh"]="取消工具路径", ["summary"]="停止infpathtools指令", ["desc"]="Stops infpathtools command", ["aliases"]={}, ["syntax"]="uninfpathtools", ["params"]={}, ["category"]="interaction", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="trip", ["order"]=399, ["name"]="trip", ["zh"]="绊倒", ["summary"]="让角色摔倒（数值越大速度或力越大）", ["desc"]="Makes your character fall over (higher num = more velocity/force)", ["aliases"]={}, ["syntax"]="trip [num] [volatile]", ["params"]={{["raw"]="num", ["zh"]="数值", ["type"]="number", ["required"]=false, ["default"]="30", ["defaultSource"]="implementation", ["allowSpaces"]=false}, {["raw"]="volatile", ["zh"]="volatile 模式", ["type"]="boolean", ["required"]=false, ["default"]="false", ["defaultSource"]="implementation", ["allowSpaces"]=false}}, ["category"]="fun", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="tripster = tonumber(args[1]) or 30；volatile = parseBoolean(args[2]) or false。"}}}, {["id"]="wallwalk", ["order"]=400, ["name"]="wallwalk", ["zh"]="走墙", ["summary"]="在墙上行走", ["desc"]="Walk on walls", ["aliases"]={"walkonwalls"}, ["syntax"]="wallwalk / walkonwalls", ["params"]={}, ["category"]="movement", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="promptr6", ["order"]=401, ["name"]="promptr6", ["zh"]="切换R6", ["summary"]="提示游戏将你的骨架类型切换为R6", ["desc"]="Prompts the game to switch your rig type to R6", ["aliases"]={}, ["syntax"]="promptr6", ["params"]={}, ["category"]="player", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="promptr15", ["order"]=402, ["name"]="promptr15", ["zh"]="切换R15", ["summary"]="提示游戏将你的骨架类型切换为R15", ["desc"]="Prompts the game to switch your rig type to R15", ["aliases"]={}, ["syntax"]="promptr15", ["params"]={}, ["category"]="player", ["group"]="角色与物理", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="animation", ["order"]=403, ["name"]="animation", ["zh"]="播放动画", ["summary"]="让角色执行动画（需为市场上或Roblox/StickMasterLuke的动画才能复制）", ["desc"]="Makes your character perform an animation (must be an animation on the marketplace or by Roblox/StickMasterLuke to replicate)", ["aliases"]={"anim"}, ["syntax"]="animation / anim [ID] [speed] [overlay]", ["params"]={{["raw"]="ID", ["zh"]="资源 ID", ["type"]="text", ["required"]=true, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}, {["raw"]="speed", ["zh"]="速度", ["type"]="number", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}, {["raw"]="overlay", ["zh"]="叠加播放", ["type"]="boolean", ["required"]=false, ["default"]="false", ["defaultSource"]="implementation", ["allowSpaces"]=false}}, ["category"]="fun", ["group"]="动作与动画", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={"动画需来自 Roblox/StickMasterLuke 或市场（以官方说明为准）。"}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="ID 先 tostring 并自动补 rbxassetid://；有速度时 args[3] 为 overlay，无速度时非数字 args[2] 直接当 overlay（handler 的位置兼容，语法仍写 [speed] [overlay]）。"}}}, {["id"]="emote", ["order"]=404, ["name"]="emote", ["zh"]="播放表情动作", ["summary"]="让角色执行表情动作（需为市场上或Roblox/StickMasterLuke的表情动作才能复制）", ["desc"]="Makes your character perform an emote (must be on the marketplace or by Roblox/StickMasterLuke to replicate)", ["aliases"]={"em"}, ["syntax"]="emote / em [ID] [speed]", ["params"]={{["raw"]="ID", ["zh"]="资源 ID", ["type"]="text", ["required"]=true, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}, {["raw"]="speed", ["zh"]="速度", ["type"]="number", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="fun", ["group"]="动作与动画", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={"动画需来自 Roblox/StickMasterLuke 或市场（以官方说明为准）。"}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="args[1] 直接作为 emote ID 传给 PlayEmoteAndGetAnimTrackById，args[2] 为速度；ID 保持文本（无数字校验）。注意 handler 使用了未在本文件定义的全局 humanoid，可能使命令报错。"}, {["source"]="官方源码核对", ["text"]="6.5 源码在 emote 处理器中使用了未在该文件内定义的 humanoid，执行时可能直接报错；此处不修改原指令实现。"}}}, {["id"]="dance", ["order"]=405, ["name"]="dance", ["zh"]="跳舞", ["summary"]="让你跳舞", ["desc"]="Makes you  d a n c e", ["aliases"]={}, ["syntax"]="dance", ["params"]={}, ["category"]="fun", ["group"]="动作与动画", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="undance", ["order"]=406, ["name"]="undance", ["zh"]="停止跳舞", ["summary"]="停止跳舞动画", ["desc"]="Stops dance animations", ["aliases"]={"nodance"}, ["syntax"]="undance", ["params"]={}, ["category"]="fun", ["group"]="动作与动画", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="defemote", ["order"]=407, ["name"]="defemote", ["zh"]="默认表情动作", ["summary"]="播放默认表情动作", ["desc"]="Plays default emote", ["aliases"]={}, ["syntax"]="defemote [emote]", ["params"]={{["raw"]="emote", ["zh"]="表情动作", ["type"]="text", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=true}}, ["category"]="fun", ["group"]="动作与动画", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="getstring(1,args) 传给 PlayEmote，支持多词 emote 名；缺参无操作。"}}}, {["id"]="spasm", ["order"]=408, ["name"]="spasm", ["zh"]="抽搐", ["summary"]="让你陷入疯狂", ["desc"]="Makes you  c r a z y", ["aliases"]={}, ["syntax"]="spasm", ["params"]={}, ["category"]="fun", ["group"]="动作与动画", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="unspasm", ["order"]=409, ["name"]="unspasm", ["zh"]="停止抽搐", ["summary"]="停止spasm", ["desc"]="Stops spasm", ["aliases"]={"nospasm"}, ["syntax"]="unspasm", ["params"]={}, ["category"]="fun", ["group"]="动作与动画", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="headthrow", ["order"]=410, ["name"]="headthrow", ["zh"]="扔头", ["summary"]="让你把头扔出去", ["desc"]="Simply makes you throw your head", ["aliases"]={}, ["syntax"]="headthrow", ["params"]={}, ["category"]="fun", ["group"]="动作与动画", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="hug", ["order"]=411, ["name"]="hug", ["zh"]="拥抱", ["summary"]="让你拥抱", ["desc"]="Makes you hug", ["aliases"]={}, ["syntax"]="hug", ["params"]={}, ["category"]="fun", ["group"]="动作与动画", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="unhug", ["order"]=412, ["name"]="unhug", ["zh"]="停止拥抱", ["summary"]="停止拥抱", ["desc"]="Stops hugging", ["aliases"]={}, ["syntax"]="unhug", ["params"]={}, ["category"]="fun", ["group"]="动作与动画", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="noanim", ["order"]=413, ["name"]="noanim", ["zh"]="禁用动画", ["summary"]="禁用你的动画", ["desc"]="Disables your animations", ["aliases"]={}, ["syntax"]="noanim", ["params"]={}, ["category"]="player", ["group"]="动作与动画", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="reanim", ["order"]=414, ["name"]="reanim", ["zh"]="恢复动画", ["summary"]="恢复你的动画", ["desc"]="Restores your animations", ["aliases"]={}, ["syntax"]="reanim", ["params"]={}, ["category"]="player", ["group"]="动作与动画", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="animspeed", ["order"]=415, ["name"]="animspeed", ["zh"]="动画速度", ["summary"]="更改当前动画的速度", ["desc"]="Changes the speed of your current animation", ["aliases"]={}, ["syntax"]="animspeed [num]", ["params"]={{["raw"]="num", ["zh"]="数值", ["type"]="number", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="player", ["group"]="动作与动画", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={";inf^0.1^animspeed 100"}, ["notes"]={}}, {["id"]="copyanimation", ["order"]=416, ["name"]="copyanimation", ["zh"]="复制动画", ["summary"]="复制别人的动画", ["desc"]="Copies someone elses animation", ["aliases"]={"copyanim", "copyemote"}, ["syntax"]="copyanimation / copyanim / copyemote [player]", ["params"]={{["raw"]="player", ["zh"]="玩家", ["type"]="player", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="player", ["group"]="动作与动画", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="copyanimationid", ["order"]=417, ["name"]="copyanimationid", ["zh"]="复制动画ID", ["summary"]="将你的或别人的AnimationId复制到剪贴板", ["desc"]="Copies your AnimationId or someone elses to your clipboard", ["aliases"]={"copyanimid", "copyemoteid"}, ["syntax"]="copyanimationid / copyanimid / copyemoteid [player]", ["params"]={{["raw"]="player", ["zh"]="玩家", ["type"]="player", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="utility", ["group"]="动作与动画", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="loopanimation", ["order"]=418, ["name"]="loopanimation", ["zh"]="循环动画", ["summary"]="循环你当前的动画", ["desc"]="Loops your current animation", ["aliases"]={"loopanim"}, ["syntax"]="loopanimation / loopanim", ["params"]={}, ["category"]="player", ["group"]="动作与动画", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="stopanimations", ["order"]=419, ["name"]="stopanimations", ["zh"]="停止动画", ["summary"]="停止正在运行的动画", ["desc"]="Stops running animations", ["aliases"]={"stopanims", "stopanim"}, ["syntax"]="stopanimations / stopanims", ["params"]={}, ["category"]="player", ["group"]="动作与动画", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="refreshanimations", ["order"]=420, ["name"]="refreshanimations", ["zh"]="刷新动画", ["summary"]="刷新动画", ["desc"]="Refreshes animations", ["aliases"]={"refreshanims", "refreshanimation", "refreshanim"}, ["syntax"]="refreshanimations / refreshanims", ["params"]={}, ["category"]="player", ["group"]="动作与动画", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="allowcustomanim", ["order"]=421, ["name"]="allowcustomanim", ["zh"]="允许自定义动画", ["summary"]="允许你使用自定义动画包", ["desc"]="Lets you use custom animation packs instead", ["aliases"]={"allowcustomanimations"}, ["syntax"]="allowcustomanim / allowcustomanimations", ["params"]={}, ["category"]="player", ["group"]="动作与动画", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="unallowcustomanim", ["order"]=422, ["name"]="unallowcustomanim", ["zh"]="禁止自定义动画", ["summary"]="不允许你使用自定义动画包", ["desc"]="Doesnt let you use custom animation packs instead", ["aliases"]={"unallowcustomanimations"}, ["syntax"]="unallowcustomanim / unallowcustomanimations", ["params"]={}, ["category"]="player", ["group"]="动作与动画", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="autoclick", ["order"]=423, ["name"]="autoclick", ["zh"]="自动点击", ["summary"]="按设定延迟自动点击鼠标", ["desc"]="Automatically clicks your mouse with a set delay", ["aliases"]={}, ["syntax"]="autoclick [click delay] [release delay]", ["params"]={{["raw"]="click delay", ["zh"]="点击延迟", ["type"]="number", ["required"]=false, ["default"]="0.1", ["defaultSource"]="implementation", ["allowSpaces"]=false}, {["raw"]="release delay", ["zh"]="释放延迟", ["type"]="number", ["required"]=false, ["default"]="0.1", ["defaultSource"]="implementation", ["allowSpaces"]=false}}, ["category"]="settings", ["group"]="鼠标与按键", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="click/release delay 默认均为 0.1，仅接受 isNumber 的参数。"}}}, {["id"]="unautoclick", ["order"]=424, ["name"]="unautoclick", ["zh"]="取消自动点击", ["summary"]="关闭autoclick", ["desc"]="Turns off autoclick", ["aliases"]={"noautoclick"}, ["syntax"]="unautoclick / noautoclick", ["params"]={}, ["category"]="settings", ["group"]="鼠标与按键", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="autokeypress", ["order"]=425, ["name"]="autokeypress", ["zh"]="自动按键", ["summary"]="按设定延迟自动按键", ["desc"]="Automatically presses a key with a set delay", ["aliases"]={"keypress"}, ["syntax"]="autokeypress [key] [down delay] [up delay]", ["params"]={{["raw"]="key", ["zh"]="按键", ["type"]="enum", ["required"]=true, ["default"]=nil, ["defaultSource"]=nil, ["options"]={"0", "1", "2", "3", "4", "5", "6", "7", "8", "9", "a", "b", "c", "d", "e", "f", "g", "h", "i", "j", "k", "l", "m", "n", "o", "p", "q", "r", "s", "t", "u", "v", "w", "x", "y", "z", "enter", "shift", "ctrl", "alt", "pause", "capslock", "spacebar", "space", "pageup", "pagedown", "end", "home", "left", "up", "right", "down", "insert", "delete", "f1", "f2", "f3", "f4", "f5", "f6", "f7", "f8", "f9", "f10", "f11", "f12"}, ["allowSpaces"]=false}, {["raw"]="down delay", ["zh"]="按下延迟", ["type"]="number", ["required"]=false, ["default"]="0.1", ["defaultSource"]="implementation", ["allowSpaces"]=false}, {["raw"]="up delay", ["zh"]="抬起延迟", ["type"]="number", ["required"]=false, ["default"]="0.1", ["defaultSource"]="implementation", ["allowSpaces"]=false}}, ["category"]="settings", ["group"]="鼠标与按键", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="键名经 lower 后查 keycodeMap；不在映射表的键 notify Invalid key。down/up delay 默认 0.1。"}}}, {["id"]="unautokeypress", ["order"]=426, ["name"]="unautokeypress", ["zh"]="取消自动按键", ["summary"]="停止autokeypress", ["desc"]="Stops autokeypress", ["aliases"]={"noautokeypress", "unkeypress", "nokeypress"}, ["syntax"]="unautokeypress", ["params"]={}, ["category"]="settings", ["group"]="鼠标与按键", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="hovername", ["order"]=427, ["name"]="hovername", ["zh"]="悬停显示用户名", ["summary"]="鼠标悬停在玩家上时显示其用户名", ["desc"]="Shows a players username when your mouse is hovered over them", ["aliases"]={}, ["syntax"]="hovername", ["params"]={}, ["category"]="interface", ["group"]="鼠标与按键", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="unhovername", ["order"]=428, ["name"]="unhovername", ["zh"]="关闭悬停用户名", ["summary"]="关闭hovername", ["desc"]="Turns off hovername", ["aliases"]={"nohovername"}, ["syntax"]="unhovername / nohovername", ["params"]={}, ["category"]="interface", ["group"]="鼠标与按键", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="mousesensitivity", ["order"]=429, ["name"]="mousesensitivity", ["zh"]="鼠标灵敏度", ["summary"]="设置鼠标灵敏度（影响第一人称和右键拖动，默认1）", ["desc"]="Sets your mouse sensitivity (affects first person and right click drag) (default is 1)", ["aliases"]={"ms"}, ["syntax"]="mousesensitivity / ms [0-10]", ["params"]={{["raw"]="0-10", ["zh"]="数值", ["type"]="range", ["required"]=true, ["default"]="1", ["defaultSource"]="both", ["min"]=0, ["max"]=10, ["allowSpaces"]=false}}, ["category"]="settings", ["group"]="鼠标与按键", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="DESC 说明范围 0~10、默认 1；handler 直接赋 UserInputService.MouseDeltaSensitivity=args[1]，无 clamp。"}}}, {["id"]="clickdelete", ["order"]=430, ["name"]="clickdelete", ["zh"]="点击删除设置", ["summary"]="在设置>按键绑定>添加中配置点击删除", ["desc"]="Go to Settings > Keybinds > Add for click delete", ["aliases"]={}, ["syntax"]="clickdelete", ["params"]={}, ["category"]="interaction", ["group"]="鼠标与按键", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="clickteleport", ["order"]=431, ["name"]="clickteleport", ["zh"]="点击传送设置", ["summary"]="在设置>按键绑定>添加中配置点击传送", ["desc"]="Go to Settings > Keybinds > Add for click teleport", ["aliases"]={}, ["syntax"]="clickteleport", ["params"]={}, ["category"]="movement", ["group"]="鼠标与按键", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="clickfor", ["order"]=432, ["name"]="clickfor", ["zh"]="点击触发", ["summary"]="点击玩家以运行（点击类型）（玩家）", ["desc"]="Click a player to run (click type) (player)", ["aliases"]={}, ["syntax"]="clickfor", ["params"]={}, ["category"]="interaction", ["group"]="鼠标与按键", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="unclickfor", ["order"]=433, ["name"]="unclickfor", ["zh"]="取消点击触发", ["summary"]="禁用clickfor", ["desc"]="Disables clickfor", ["aliases"]={}, ["syntax"]="unclickfor", ["params"]={}, ["category"]="interaction", ["group"]="鼠标与按键", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="clicktype", ["order"]=434, ["name"]="clicktype", ["zh"]="点击类型", ["summary"]="设置点击类型", ["desc"]="Sets click type", ["aliases"]={}, ["syntax"]="clicktype [type]", ["params"]={{["raw"]="type", ["zh"]="点击类型", ["type"]="command", ["required"]=false, ["default"]="bang", ["defaultSource"]="implementation", ["allowSpaces"]=false}}, ["category"]="settings", ["group"]="鼠标与按键", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="只取 args[1] 并 lower，存为任意命令名字符串；默认 bang。后续 execCmd(clickType .. ' ' .. target.Name) 执行，无枚举白名单。"}}}, {["id"]="mouseteleport", ["order"]=435, ["name"]="mouseteleport", ["zh"]="鼠标传送", ["summary"]="将角色传送到鼠标位置，建议设为按键绑定", ["desc"]="Teleports your character to your mouse. This is recommended as a keybind", ["aliases"]={"mousetp"}, ["syntax"]="mouseteleport / mousetp", ["params"]={}, ["category"]="movement", ["group"]="鼠标与按键", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="tools", ["order"]=436, ["name"]="tools", ["zh"]="复制工具", ["summary"]="从ReplicatedStorage和Lighting复制工具", ["desc"]="Copies tools from ReplicatedStorage and Lighting", ["aliases"]={"gears"}, ["syntax"]="tools", ["params"]={}, ["category"]="interaction", ["group"]="工具与物品", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="notools", ["order"]=437, ["name"]="notools", ["zh"]="移除工具", ["summary"]="从角色和背包移除工具", ["desc"]="Removes tools from character and backpack", ["aliases"]={"removetools", "deletetools", "rtools", "clrtools", "dtools"}, ["syntax"]="notools / removetools / deletetools", ["params"]={}, ["category"]="interaction", ["group"]="工具与物品", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="deleteselectedtool", ["order"]=438, ["name"]="deleteselectedtool", ["zh"]="删除选中工具", ["summary"]="移除当前选中的任何工具", ["desc"]="Removes any currently selected tools", ["aliases"]={"dst"}, ["syntax"]="deleteselectedtool / dst", ["params"]={}, ["category"]="interaction", ["group"]="工具与物品", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="grabtools", ["order"]=439, ["name"]="grabtools", ["zh"]="自动捡工具", ["summary"]="自动获取掉落的工具", ["desc"]="Automatically get tools that are dropped", ["aliases"]={}, ["syntax"]="grabtools", ["params"]={}, ["category"]="interaction", ["group"]="工具与物品", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="ungrabtools", ["order"]=440, ["name"]="ungrabtools", ["zh"]="取消自动捡工具", ["summary"]="禁用grabtools", ["desc"]="Disables grabtools", ["aliases"]={"nograbtools"}, ["syntax"]="ungrabtools / nograbtools", ["params"]={}, ["category"]="interaction", ["group"]="工具与物品", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="copytools", ["order"]=441, ["name"]="copytools", ["zh"]="复制他人工具", ["summary"]="复制某个玩家的工具", ["desc"]="Copies a players tools", ["aliases"]={}, ["syntax"]="copytools [player] (CLIENT)", ["params"]={{["raw"]="player", ["zh"]="玩家", ["type"]="multi", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="interaction", ["group"]="工具与物品", ["client"]=true, ["tool"]=false, ["annotation"]="CLIENT", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={"CLIENT 指令：仅在客户端生效，不复制到服务器。"}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="遍历全部 getPlayer 结果并复制每个玩家背包/手持工具。"}}}, {["id"]="viewbackpack", ["order"]=442, ["name"]="viewbackpack", ["zh"]="查看背包", ["summary"]="查看某个玩家背包中的工具", ["desc"]="View the tools in a players backpack", ["aliases"]={"viewbp", "checktools", "viewtools", "toolview", "seetools"}, ["syntax"]="viewbackpack / viewbp [player]", ["params"]={{["raw"]="player", ["zh"]="玩家", ["type"]="player", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="interaction", ["group"]="工具与物品", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="dupetools", ["order"]=443, ["name"]="dupetools", ["zh"]="复制背包工具", ["summary"]="将背包中的工具复制设定次数", ["desc"]="Duplicates your inventory tools a set amount of times", ["aliases"]={"clonetools"}, ["syntax"]="dupetools / clonetools [num]", ["params"]={{["raw"]="num", ["zh"]="数值", ["type"]="number", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="interaction", ["group"]="工具与物品", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="droptools", ["order"]=444, ["name"]="droptools", ["zh"]="丢下工具", ["summary"]="丢下你的工具", ["desc"]="Drops your tools", ["aliases"]={"droptool"}, ["syntax"]="droptools", ["params"]={}, ["category"]="interaction", ["group"]="工具与物品", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="droppabletools", ["order"]=445, ["name"]="droppabletools", ["zh"]="工具可丢弃", ["summary"]="让你的工具可丢弃", ["desc"]="Makes your tools droppable", ["aliases"]={}, ["syntax"]="droppabletools", ["params"]={}, ["category"]="interaction", ["group"]="工具与物品", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="equiptools", ["order"]=446, ["name"]="equiptools", ["zh"]="装备全部工具", ["summary"]="同时装备背包中的所有工具", ["desc"]="Equips every tool in your inventory at once", ["aliases"]={}, ["syntax"]="equiptools", ["params"]={}, ["category"]="interaction", ["group"]="工具与物品", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="unequiptools", ["order"]=447, ["name"]="unequiptools", ["zh"]="卸下全部工具", ["summary"]="同时卸下当前持有的所有工具", ["desc"]="Unequips every tool you are currently holding at once", ["aliases"]={}, ["syntax"]="unequiptools", ["params"]={}, ["category"]="interaction", ["group"]="工具与物品", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="removespecifictool", ["order"]=448, ["name"]="removespecifictool", ["zh"]="自动移除指定工具", ["summary"]="自动从背包中移除特定工具", ["desc"]="Automatically remove a specific tool from your inventory", ["aliases"]={}, ["syntax"]="removespecifictool [name]", ["params"]={{["raw"]="name", ["zh"]="名称", ["type"]="text", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=true}}, ["category"]="interaction", ["group"]="工具与物品", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="getstring(1,args) 作为工具名，允许空格；仅在 args[1] 存在时启用。"}}}, {["id"]="unremovespecifictool", ["order"]=449, ["name"]="unremovespecifictool", ["zh"]="取消移除工具", ["summary"]="停止移除特定工具", ["desc"]="Stops removing a specific tool from your inventory", ["aliases"]={}, ["syntax"]="unremovespecifictool [name]", ["params"]={{["raw"]="name", ["zh"]="名称", ["type"]="text", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=true}}, ["category"]="interaction", ["group"]="工具与物品", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="getstring(1,args) 作为工具名，允许空格；仅在 args[1] 存在时动作。"}}}, {["id"]="clearremovespecifictool", ["order"]=450, ["name"]="clearremovespecifictool", ["zh"]="清空移除列表", ["summary"]="停止移除所有指定工具", ["desc"]="Stop removing all specific tools from your inventory", ["aliases"]={}, ["syntax"]="clearremovespecifictool", ["params"]={}, ["category"]="interaction", ["group"]="工具与物品", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="reach", ["order"]=451, ["name"]="reach", ["zh"]="增加攻击距离", ["summary"]="扩大所持工具的碰撞箱", ["desc"]="Increases the hitbox of your held tool", ["aliases"]={}, ["syntax"]="reach [num]", ["params"]={{["raw"]="num", ["zh"]="数值", ["type"]="number", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="interaction", ["group"]="工具与物品", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="boxreach", ["order"]=452, ["name"]="boxreach", ["zh"]="方形攻击距离", ["summary"]="以盒形扩大所持工具的碰撞箱", ["desc"]="Increases the hitbox of your held tool in a box shape", ["aliases"]={}, ["syntax"]="boxreach [num]", ["params"]={{["raw"]="num", ["zh"]="数值", ["type"]="number", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="interaction", ["group"]="工具与物品", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="unreach", ["order"]=453, ["name"]="unreach", ["zh"]="取消攻击距离", ["summary"]="关闭reach", ["desc"]="Turns off reach", ["aliases"]={"noreach", "unboxreach"}, ["syntax"]="unreach / noreach", ["params"]={}, ["category"]="interaction", ["group"]="工具与物品", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="grippos", ["order"]=454, ["name"]="grippos", ["zh"]="工具握持位置", ["summary"]="更改当前工具的握持位置", ["desc"]="Changes your current tools grip position", ["aliases"]={}, ["syntax"]="grippos [X Y Z]", ["params"]={{["raw"]="X Y Z", ["zh"]="坐标", ["type"]="vector3", ["required"]=true, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="interaction", ["group"]="工具与物品", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="直接 Vector3.new(args[1],args[2],args[3]) 赋给工具 GripPos，[X Y Z] 必需。"}}}, {["id"]="usetools", ["order"]=455, ["name"]="usetools", ["zh"]="使用全部工具", ["summary"]="同时激活背包中的所有工具", ["desc"]="Activates all tools in your backpack at the same time", ["aliases"]={}, ["syntax"]="usetools [amount] [delay]", ["params"]={{["raw"]="amount", ["zh"]="次数", ["type"]="number", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}, {["raw"]="delay", ["zh"]="延迟", ["type"]="number", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="interaction", ["group"]="工具与物品", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="addalias", ["order"]=456, ["name"]="addalias", ["zh"]="添加别名", ["summary"]="为指令添加别名", ["desc"]="Adds an alias to a command", ["aliases"]={}, ["syntax"]="addalias [cmd] [alias]", ["params"]={{["raw"]="cmd", ["zh"]="指令", ["type"]="command", ["required"]=true, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}, {["raw"]="alias", ["zh"]="别名", ["type"]="text", ["required"]=true, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="utility", ["group"]="别名", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="handler 以 #args < 2 直接返回，[cmd] 与 [alias] 都必需。"}}}, {["id"]="removealias", ["order"]=457, ["name"]="removealias", ["zh"]="移除别名", ["summary"]="移除自定义别名", ["desc"]="Removes a custom alias", ["aliases"]={}, ["syntax"]="removealias [alias]", ["params"]={{["raw"]="alias", ["zh"]="别名", ["type"]="text", ["required"]=true, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=false}}, ["category"]="utility", ["group"]="别名", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="if #args < 1 then return end，[alias] 必需。"}}}, {["id"]="clraliases", ["order"]=458, ["name"]="clraliases", ["zh"]="清空别名", ["summary"]="移除所有自定义别名", ["desc"]="Removes all custom aliases", ["aliases"]={}, ["syntax"]="clraliases", ["params"]={}, ["category"]="utility", ["group"]="别名", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="addplugin", ["order"]=459, ["name"]="addplugin", ["zh"]="添加插件", ["summary"]="通过指令添加插件", ["desc"]="Add a plugin via command", ["aliases"]={"plugin"}, ["syntax"]="addplugin / plugin [name]", ["params"]={{["raw"]="name", ["zh"]="名称", ["type"]="text", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=true}}, ["category"]="utility", ["group"]="插件", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="getstring(1,args) 读取剩余全部参数作为插件名，允许空格；缺参不校验。"}}}, {["id"]="removeplugin", ["order"]=460, ["name"]="removeplugin", ["zh"]="移除插件", ["summary"]="通过指令移除插件", ["desc"]="Remove a plugin via command", ["aliases"]={"deleteplugin"}, ["syntax"]="removeplugin / deleteplugin [name]", ["params"]={{["raw"]="name", ["zh"]="名称", ["type"]="text", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=true}}, ["category"]="utility", ["group"]="插件", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="getstring(1,args) 作为插件名，允许空格。"}}}, {["id"]="reloadplugin", ["order"]=461, ["name"]="reloadplugin", ["zh"]="重载插件", ["summary"]="重载插件", ["desc"]="Reloads a plugin", ["aliases"]={}, ["syntax"]="reloadplugin [name]", ["params"]={{["raw"]="name", ["zh"]="名称", ["type"]="text", ["required"]=false, ["default"]=nil, ["defaultSource"]=nil, ["allowSpaces"]=true}}, ["category"]="utility", ["group"]="插件", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码", ["text"]="getstring(1,args) 作为插件名，允许空格；先 deletePlugin 再 addPlugin。"}}}, {["id"]="addallplugins", ["order"]=462, ["name"]="addallplugins", ["zh"]="添加全部插件", ["summary"]="添加工作区文件夹中所有可用插件", ["desc"]="Adds all available plugins from the workspace folder", ["aliases"]={"loadallplugins"}, ["syntax"]="addallplugins / loadallplugins", ["params"]={}, ["category"]="utility", ["group"]="插件", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=false, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="togglevfly", ["order"]=10000, ["name"]="togglevfly", ["zh"]="切换载具飞行", ["summary"]="官方文档暂未提供", ["desc"]="", ["aliases"]={}, ["syntax"]="togglevfly", ["params"]={}, ["category"]="movement", ["group"]="额外注册指令", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=true, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="togglevnoclip", ["order"]=10001, ["name"]="togglevnoclip", ["zh"]="切换载具穿墙", ["summary"]="官方文档暂未提供", ["desc"]="", ["aliases"]={}, ["syntax"]="togglevnoclip", ["params"]={}, ["category"]="movement", ["group"]="额外注册指令", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=true, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="toggleinvis", ["order"]=10002, ["name"]="toggleinvis", ["zh"]="切换隐身", ["summary"]="官方文档暂未提供", ["desc"]="", ["aliases"]={}, ["syntax"]="toggleinvis", ["params"]={}, ["category"]="player", ["group"]="额外注册指令", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=true, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="togglefling", ["order"]=10003, ["name"]="togglefling", ["zh"]="切换甩飞", ["summary"]="官方文档暂未提供", ["desc"]="", ["aliases"]={}, ["syntax"]="togglefling", ["params"]={}, ["category"]="fun", ["group"]="额外注册指令", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=true, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="toggleflyfling", ["order"]=10004, ["name"]="toggleflyfling", ["zh"]="切换飞行甩飞", ["summary"]="官方文档暂未提供", ["desc"]="", ["aliases"]={}, ["syntax"]="toggleflyfling", ["params"]={}, ["category"]="fun", ["group"]="额外注册指令", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=true, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="togglewalkfling", ["order"]=10005, ["name"]="togglewalkfling", ["zh"]="切换行走甩飞", ["summary"]="官方文档暂未提供", ["desc"]="", ["aliases"]={}, ["syntax"]="togglewalkfling", ["params"]={}, ["category"]="fun", ["group"]="额外注册指令", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=true, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="toggleantifling", ["order"]=10006, ["name"]="toggleantifling", ["zh"]="切换防甩飞", ["summary"]="官方文档暂未提供", ["desc"]="", ["aliases"]={}, ["syntax"]="toggleantifling", ["params"]={}, ["category"]="player", ["group"]="额外注册指令", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=true, ["limits"]={}, ["examples"]={}, ["notes"]={}}, {["id"]="debug", ["order"]=10007, ["name"]="debug", ["zh"]="调试", ["summary"]="官方文档暂未提供", ["desc"]="", ["aliases"]={}, ["syntax"]="debug", ["params"]={}, ["category"]="utility", ["group"]="额外注册指令", ["client"]=false, ["tool"]=false, ["annotation"]="", ["registered"]=true, ["registrationOnly"]=true, ["limits"]={}, ["examples"]={}, ["notes"]={{["source"]="官方源码核对", ["text"]="官方语法未声明参数，但源码接受一个 true/false 开关。"}}}}}
local DOCS = {["meta"]={["title"]="Infinite Yield 官方文档", ["documentationUrl"]="https://infyiff.github.io/documentation.html", ["sourceUrl"]="https://raw.githubusercontent.com/EdgeIY/infiniteyield/master/source", ["version"]="6.5", ["docUpdatedAt"]="2026-11-29", ["extractedAt"]="2026-12-27", ["note"]="官方文档只提供以下通用用法与命令列表；逐指令参数范围/必填/示例多数未提供。"}, ["sections"]={{["id"]="player-selectors", ["title"]="玩家参数与特殊选择器", ["paragraphs"]={"Get multiple players using commas: ;locate noob,noob2,bob", "You can use - to exclude and + to include / - to set difference and + to set intersection", "Example: ;locate -age15 - gets everyone above age 15 instead of below"}, ["items"]={{["key"]="all", ["text"]="includes everyone"}, {["key"]="others", ["text"]="includes everyone except you"}, {["key"]="me", ["text"]="includes your player only"}, {["key"]="@username", ["text"]="searches for players by username only (ignores displaynames)"}, {["key"]="#[number]", ["text"]="gets a specified amount of random players"}, {["key"]="random", ["text"]="affects a random player"}, {["key"]="%[team name]", ["text"]="includes everyone on a given team"}, {["key"]="allies / team", ["text"]="players who are on your team"}, {["key"]="enemies / nonteam", ["text"]="players who are not on your team"}, {["key"]="friends", ["text"]="anyone who is friends with you (might not work on someone if ran immediately after you friend them)"}, {["key"]="nonfriends", ["text"]="anyone who is not friends with you"}, {["key"]="bacons", ["text"]="anyone with the \"bacon\" or pal hair"}, {["key"]="age[number]", ["text"]="includes anyone below or at the given age"}, {["key"]="rad[number]", ["text"]="includes anyone within the given radius"}, {["key"]="nearest", ["text"]="gets the closest player to you"}, {["key"]="farthest", ["text"]="gets the farthest player from you"}, {["key"]="group[ID]", ["text"]="gets players who are in a certain group"}, {["key"]="alive", ["text"]="gets players who are alive"}, {["key"]="dead", ["text"]="gets players who are dead"}, {["key"]="cursor", ["text"]="gets the closest player to your cursor"}, {["key"]="npcs", ["text"]="searches for game npcs"}}, ["examples"]={";locate noob,noob2,bob", ";locate -age15"}}, {["id"]="loop-commands", ["title"]="循环命令", ["paragraphs"]={"[How many times it loops]^[delay (optional)]^[command]"}, ["items"]={{["key"]="breakloops", ["text"]="The \"breakloops\" command stops all running loops"}}, ["examples"]={";5^btools", ";10^3^drophats", ";inf^0.1^animspeed 100"}}, {["id"]="multiple-commands", ["title"]="一次执行多条命令", ["paragraphs"]={"You can execute multiple commands at once using \"\\\""}, ["items"]={}, ["examples"]={";drophats\\respawn", ";enable inventory\\enable playerlist\\refresh"}}, {["id"]="history", ["title"]="浏览命令历史", ["paragraphs"]={"While focused on the command bar, you can use the up and down arrow keys to browse recently used commands"}, ["items"]={}, ["examples"]={}}, {["id"]="autocomplete", ["title"]="命令自动补全", ["paragraphs"]={"While focused on the command bar, you can use the tab key to insert the top suggested command into the command bar."}, ["items"]={}, ["examples"]={}}}, ["commandList"]={["url"]="https://raw.githubusercontent.com/EdgeIY/infiniteyield/master/source", ["description"]="官方文档页通过正则从源码读取 NAME/DESC 命令列表", ["count"]=463}, ["credits"]={"Edge", "Zwolf", "Moon", "Toon", "Peyton", "ATP"}, ["links"]={{["label"]="官方文档", ["url"]="https://infyiff.github.io/documentation.html"}, {["label"]="官方源码", ["url"]="https://raw.githubusercontent.com/EdgeIY/infiniteyield/master/source"}, {["label"]="官方 Wiki", ["url"]="https://github.com/EdgeIY/infiniteyield/wiki"}, {["label"]="GitHub", ["url"]="https://github.com/EdgeIY/infiniteyield"}}}


		local TweenService = game:GetService("TweenService")
		local Players = game:GetService("Players")
		local LocalPlayer = Players.LocalPlayer
		local UserInputService = game:GetService("UserInputService")
		local TextService = game:GetService("TextService")
		local HttpService = game:GetService("HttpService")
		local RunService = game:GetService("RunService")
		local Teams = game:GetService("Teams")
		local StarterGui = game:GetService("StarterGui")
		local GuiService = game:GetService("GuiService")
		local Lighting = game:GetService("Lighting")
		local parentGui = PARENT
		local legacyRoot = ScaledHolder
		local legacyHolder = Holder
		if not parentGui then
			error("LY Codex: PARENT ScreenGui is unavailable")
		end
		-- The codex relies on sibling-relative ZIndex to keep its layers ordered.
		-- Official IY already uses the Roblox default (Sibling); enforce it when possible.
		pcall(function()
			if parentGui.ZIndexBehavior ~= Enum.ZIndexBehavior.Sibling then
				parentGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
			end
		end)

		local FONT = Enum.Font.Gotham
		local FONT_BOLD = Enum.Font.GothamBold
		local FONT_MONO = Enum.Font.RobotoMono

		-- Warm-neutral palette measured from the approved visual direction.
		-- Only the execute action and the current selection use near-black.
		local C = {
			bg = Color3.fromRGB(248, 247, 245),
			surface = Color3.fromRGB(248, 247, 245),
			surfaceAlt = Color3.fromRGB(239, 238, 233),
			field = Color3.fromRGB(228, 227, 222),
			surfaceHover = Color3.fromRGB(242, 241, 238),
			surfacePress = Color3.fromRGB(229, 227, 222),
			ink = Color3.fromRGB(37, 36, 32),
			inkSoft = Color3.fromRGB(87, 83, 76),
			muted = Color3.fromRGB(139, 134, 126),
			line = Color3.fromRGB(221, 219, 213),
			lineSoft = Color3.fromRGB(232, 230, 225),
			accent = Color3.fromRGB(42, 41, 37),
			accentDark = Color3.fromRGB(42, 41, 37),
			accentSoft = Color3.fromRGB(231, 229, 224),
			accentSofter = Color3.fromRGB(242, 241, 238),
			good = Color3.fromRGB(81, 99, 79),
			goodSoft = Color3.fromRGB(231, 236, 230),
			warn = Color3.fromRGB(123, 99, 62),
			bad = Color3.fromRGB(125, 72, 63),
			badSoft = Color3.fromRGB(242, 230, 227),
			white = Color3.fromRGB(255, 255, 255),
			shadow = Color3.fromRGB(21, 20, 17),
			overlay = Color3.fromRGB(22, 21, 18),
			toast = Color3.fromRGB(38, 37, 33),
			toastTitle = Color3.fromRGB(222, 216, 205),
		}

		local function clamp(v, lo, hi)
			if v < lo then return lo end
			if v > hi then return hi end
			return v
		end

		local function new(class, props, parent)
			local object = Instance.new(class)
			if props then
				for k, v in pairs(props) do
					object[k] = v
				end
			end
			if parent then
				object.Parent = parent
			end
			return object
		end

		local function corner(parent, radius)
			local c = Instance.new("UICorner")
			c.CornerRadius = UDim.new(0, radius or 12)
			c.Parent = parent
			return c
		end

		local function stroke(parent, color, transparency, thickness)
			local s = Instance.new("UIStroke")
			s.Color = color or C.line
			s.Transparency = transparency or 0
			s.Thickness = thickness or 1
			s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			s.Parent = parent
			return s
		end

		local function pad(parent, top, right, bottom, left)
			local p = Instance.new("UIPadding")
			p.PaddingTop = UDim.new(0, top or 0)
			p.PaddingRight = UDim.new(0, right or top or 0)
			p.PaddingBottom = UDim.new(0, bottom or top or 0)
			p.PaddingLeft = UDim.new(0, left or right or top or 0)
			p.Parent = parent
			return p
		end

		local function listLayout(parent, padding, horizontal)
			local l = Instance.new("UIListLayout")
			l.SortOrder = Enum.SortOrder.LayoutOrder
			l.FillDirection = horizontal and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical
			l.Padding = UDim.new(0, padding or 0)
			l.Parent = parent
			return l
		end

		local function addTo(container, child)
			local n = 0
			for _, v in ipairs(container:GetChildren()) do
				if v:IsA("GuiObject") then
					n += 1
				end
			end
			child.LayoutOrder = n
			child.Parent = container
			return child
		end

		local function clearChildren(container, keep)
			for _, child in ipairs(container:GetChildren()) do
				if not keep or not keep[child] then
					child:Destroy()
				end
			end
		end

		local function full(parent, props)
			local base = {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 1, 0),
				Position = UDim2.new(0, 0, 0, 0),
			}
			if props then
				for k, v in pairs(props) do base[k] = v end
			end
			return new("Frame", base, parent)
		end

		local function label(parent, text, props)
			local base = {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				Text = text or "",
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Top,
				TextColor3 = C.ink,
				Font = FONT,
				TextSize = 14,
			}
			if props then
				for k, v in pairs(props) do base[k] = v end
			end
			return new("TextLabel", base, parent)
		end

		local function measure(text, size, font)
			local ok, bounds = pcall(function()
				return TextService:GetTextSize(tostring(text or ""), size, font or FONT, Vector2.new(10000, 10000))
			end)
			if ok and bounds then return bounds.X end
			return #tostring(text or "") * (size or 14) * 0.62
		end

		local function tween(object, duration, props, style)
			local ok = pcall(function()
				local tw = TweenService:Create(object, TweenInfo.new(duration or 0.18, style or Enum.EasingStyle.Quart, Enum.EasingDirection.Out), props)
				tw:Play()
			end)
			return ok
		end

		local function copyText(text)
			if toClipboard then
				pcall(toClipboard, text)
			elseif everyClipboard then
				pcall(everyClipboard, tostring(text))
			end
		end

		local function formatNumber(n, digits)
			if n == nil then return "" end
			local d = digits or 3
			if n == math.floor(n) then return tostring(math.floor(n)) end
			local s = string.format("%." .. tostring(d) .. "f", n)
			s = s:gsub("0+$", "")
			s = s:gsub("%.$", "")
			return s
		end

		local function trim(s)
			return (tostring(s or ""):gsub("^%s+", ""):gsub("%s+$", ""))
		end

		local function lower(s)
			return string.lower(tostring(s or ""))
		end

		local function safeCall(fn, ...)
			local args = { ... }
			local ok, err = xpcall(function()
				return fn(table.unpack(args))
			end, function(e)
				return debug.traceback(tostring(e), 2)
			end)
			if not ok then
				warn("[LY Codex] " .. tostring(err))
			end
			return ok, err
		end

		local function nowText()
			return os.date("%H:%M")
		end

		-- Build runtime indexes from the embedded official data. Categories and
		-- commands themselves are never hardcoded in interface code.
		local commands = DATA.commands
		local categories = DATA.categories
		local byId, byToken, byCategory = {}, {}, {}
		local categoryById = {}
		for _, cat in ipairs(categories) do
			categoryById[cat.id] = cat
			byCategory[cat.id] = {}
		end
		for _, cmd in ipairs(commands) do
			byId[cmd.id] = cmd
			byToken[lower(cmd.name)] = cmd
			for _, alias in ipairs(cmd.aliases) do
				byToken[lower(alias)] = cmd
			end
			local cat = categoryById[cmd.category]
			if cat then
				cmd.categoryName = cat.zh
				table.insert(byCategory[cat.id], cmd)
			else
				cmd.categoryName = cmd.category
				byCategory.other = byCategory.other or {}
				table.insert(byCategory.other, cmd)
			end
		end

		-- Some official regs list aliases not repeated in the CMDs table. They
		-- are part of the command model and are used for hint lookup as well.
		for _, cmd in ipairs(commands) do
			local cat = categoryById[cmd.category]
			cmd._q = lower(table.concat({
				cmd.name, table.concat(cmd.aliases, " "), cmd.zh, cmd.summary, cmd.desc,
				cmd.syntax, cmd.group, cmd.categoryName, cat and table.concat(cat.keywords or {}, " ") or "",
				cmd.client and "client" or "", cmd.tool and "tool" or "",
			}, " "))
		end

		local state = {
			expanded = true,
			page = "main",
			mobileView = "list",
			query = "",
			scopeGlobal = true,
			category = "all",
			selectedId = nil,
			results = {},
			listScroll = 0,
			detailScroll = 0,
			paramScroll = 0,
			favorites = {},
			params = {},
			compact = false,
			legacyOpen = false,
			manualOpen = false,
			suppressSearch = false,
			manualHistoryMode = false,
			manualHistoryIndex = 0,
			manualDraft = "",
			resultVersion = 0,
			lastManualHint = "",
			focusBackToManual = false,
			windowPos = nil,
			drag = nil,
			win = { x = 0, y = 0, w = 1280, h = 720 },
			headerH = 64,
		}
		local view = {}

		-- Forward declarations: pages, modals and the overlay controller refer to
		-- each other, so resolve those references once at the bottom of this file.
		local showToast
		local refreshList, selectCommand, selectCategory, computeResults, updateCategoryChips
		local layoutWindow, layoutHeader, layoutMain, layoutParams, layoutManual, layoutDocs, layoutPicker, layoutConfirm
		local minimizeWindow, expandWindow, toggleWindow, openManual, closeManual, openDocs, closeDocs
		local openPicker, closePicker, openLegacy, closeLegacy, openParams, closeParams
		local renderDetail, renderParamsPage, updateParamPreview
		local openConfirm, closeConfirm
		local updatePageVisibility, updatePageTitle, updateDetailActions

		local function isFavoriteSearchQuery(q)
			if q == "" then return false end
			local cat = categoryById.common
			if not cat then return false end
			local text = lower(cat.zh .. " " .. table.concat(cat.keywords or {}, " "))
			return text:find(q, 1, true) ~= nil
		end

		local function categoryAllows(cmd, catId)
			if catId == "all" then return true end
			if catId == "common" then return state.favorites[cmd.id] == true end
			return cmd.category == catId
		end

		local function scoreCommand(cmd, q)
			local score = 0
			local lname = lower(cmd.name)
			local lzh = lower(cmd.zh)
			if lname == q then score = 1000
			elseif lzh == q then score = 950
			elseif lname:sub(1, #q) == q then score = 850
			elseif lzh:sub(1, #q) == q then score = 780
			else
				for _, alias in ipairs(cmd.aliases) do
					local la = lower(alias)
					if la == q then score = math.max(score, 900)
					elseif la:sub(1, #q) == q then score = math.max(score, 720)
					elseif la:find(q, 1, true) then score = math.max(score, 520)
					end
				end
				if score == 0 then
					if lname:find(q, 1, true) then score = 650
					elseif lzh:find(q, 1, true) then score = 580
					elseif cmd._q:find(q, 1, true) then score = 300
					end
				end
			end
			if state.favorites[cmd.id] and isFavoriteSearchQuery(q) then
				score = math.max(score, 460)
			end
			if cmd.category and categoryById[cmd.category] then
				local cat = categoryById[cmd.category]
				local ctext = lower(cat.zh .. " " .. table.concat(cat.keywords or {}, " "))
				if cat.zh == q or ctext:find(q, 1, true) then
					score = math.max(score, 430)
				end
			end
			return score
		end

		-- Defaults and preference persistence are kept separate from the original
		-- IY_FE.iy save file so the classic panel keeps working unchanged.
		local PREFS_FILE = "LY_Codex.json"


		local function readPrefs()
			local ok, raw = pcall(function()
				if not isfile or not readfile then return nil end
				if not isfile(PREFS_FILE) then return nil end
				return readfile(PREFS_FILE)
			end)
			if not ok or not raw or raw == "" then return nil end
			local decoded
			ok, decoded = pcall(function()
				return HttpService:JSONDecode(raw)
			end)
			if ok and type(decoded) == "table" then return decoded end
			return nil
		end

		local savedPrefs = readPrefs()
		local commonCategory = categoryById.common
		local function seedFavorites()
			for _, id in ipairs(commonCategory and commonCategory.seedFavorites or {}) do
				if byId[id] then state.favorites[id] = true end
			end
		end
		if savedPrefs and type(savedPrefs.favorites) == "table" then
			for _, id in ipairs(savedPrefs.favorites) do
				if byId[id] then state.favorites[id] = true end
			end
		else
			seedFavorites()
		end
		if savedPrefs and type(savedPrefs.params) == "table" then
			for id, saved in pairs(savedPrefs.params) do
				if byId[id] and type(saved) == "table" then
					state.params[id] = saved
				end
			end
		end

		local saveToken = 0
		local function savePrefs()
			saveToken += 1
			local myToken = saveToken
			task.delay(0.8, function()
				if myToken ~= saveToken then return end
				if not writefile then return end
				local favoriteList = {}
				for _, cmd in ipairs(commands) do
					if state.favorites[cmd.id] then table.insert(favoriteList, cmd.id) end
				end
				local serial = {
					version = 1,
					updatedAt = os.time(),
					favorites = favoriteList,
					params = state.params,
				}
				local ok, encoded = pcall(function()
					return HttpService:JSONEncode(serial)
				end)
				if ok then
					pcall(writefile, PREFS_FILE, encoded)
				end
			end)
		end

		local function notifyError(message)
			if type(message) == "string" then
				warn("[LY Codex] " .. message)
			end
		end

		local BUTTON_STYLES = {
			primary = { bg = C.ink, hover = Color3.fromRGB(55, 53, 48), press = Color3.fromRGB(24, 23, 21), text = C.white },
			secondary = { bg = C.field, hover = C.surfacePress, press = C.line, text = C.ink },
			soft = { bg = C.field, hover = C.surfacePress, press = C.line, text = C.ink },
			ghost = { bg = C.surface, hover = C.field, press = C.surfacePress, text = C.inkSoft, transparency = 1 },
			quiet = { bg = C.surfaceAlt, hover = C.surfaceHover, press = C.surfacePress, text = C.muted },
			white = { bg = C.surface, hover = C.surfaceHover, press = C.surfacePress, text = C.ink },
			good = { bg = C.goodSoft, hover = Color3.fromRGB(220, 229, 219), press = Color3.fromRGB(208, 221, 207), text = C.good },
		}

		local function buttonPalette(b)
			local name = b:GetAttribute("StyleName") or "ghost"
			return BUTTON_STYLES[name] or BUTTON_STYLES.ghost
		end

		local function styleButton(b, styleName)
			local s = BUTTON_STYLES[styleName or "ghost"] or BUTTON_STYLES.ghost
			b.BackgroundColor3 = s.bg
			b.BackgroundTransparency = s.transparency or 0
			b.TextColor3 = s.text
			-- Roblox attributes do not support arbitrary tables/arrays. Keep only
			-- the style name (string) as an attribute and resolve colors from the
			-- local palette table when needed.
			b:SetAttribute("StyleName", styleName or "ghost")
			return b
		end

		local function setButtonDisabled(b, disabled)
			b:SetAttribute("Disabled", disabled == true)
			if disabled then
				b.BackgroundTransparency = 0.45
				b.TextTransparency = 0.45
				b.Active = false
			else
				local s = buttonPalette(b)
				b.BackgroundTransparency = s.transparency or 0
				b.TextTransparency = 0
				b.Active = true
				b.BackgroundColor3 = s.bg
			end
		end

		local function makeButton(parent, text, styleName, onClick, props)
			local b = new("TextButton", {
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				AutoButtonColor = false,
				Text = text or "",
				TextSize = 13,
				Font = FONT_BOLD,
				TextXAlignment = Enum.TextXAlignment.Center,
				TextYAlignment = Enum.TextYAlignment.Center,
				ClipsDescendants = true,
				Size = UDim2.new(0, 90, 0, 36),
			}, parent)
			corner(b, 12)
			styleButton(b, styleName)
			b.MouseEnter:Connect(function()
				if b:GetAttribute("Disabled") then return end
				local s = buttonPalette(b)
				b.BackgroundColor3 = s.hover
				b.BackgroundTransparency = 0
			end)
			b.MouseLeave:Connect(function()
				if b:GetAttribute("Disabled") then return end
				local s = buttonPalette(b)
				b.BackgroundColor3 = s.bg
				b.BackgroundTransparency = s.transparency or 0
			end)
			b.MouseButton1Down:Connect(function()
				if b:GetAttribute("Disabled") then return end
				b.BackgroundColor3 = buttonPalette(b).press
				b.BackgroundTransparency = 0
			end)
			b.MouseButton1Up:Connect(function()
				if b:GetAttribute("Disabled") then return end
				local s = buttonPalette(b)
				b.BackgroundColor3 = s.hover
				b.BackgroundTransparency = 0
			end)
			if onClick then
				b.MouseButton1Click:Connect(function()
					if b:GetAttribute("Disabled") then return end
					safeCall(onClick)
				end)
			end
			if props then
				for k, v in pairs(props) do b[k] = v end
			end
			return b
		end

		local function makeInput(parent, props)
			local base = {
				BackgroundTransparency = 0,
				BackgroundColor3 = C.field,
				BorderSizePixel = 0,
				ClearTextOnFocus = false,
				Text = "",
				PlaceholderText = "",
				PlaceholderColor3 = C.muted,
				TextColor3 = C.ink,
				Font = FONT,
				TextSize = 14,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Center,
				ClipsDescendants = true,
				Size = UDim2.new(1, 0, 0, 42),
			}
			if props then
				for k, v in pairs(props) do base[k] = v end
			end
			local box = new("TextBox", base, parent)
			corner(box, 10)
			return box
		end

		local function makeCard(parent, props)
			local base = {
				BackgroundTransparency = 0,
				BackgroundColor3 = C.surface,
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 0, 0),
			}
			if props then
				for k, v in pairs(props) do base[k] = v end
			end
			local f = new("Frame", base, parent)
			corner(f, 16)
			return f
		end

		-- Root overlay. The old IY interface stays alive underneath so every
		-- original panel (keybinds, waypoints, plugins, settings) remains reachable.
		local root = new("Frame", {
			Name = "LY_Codex",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.new(0, 0, 0, 0),
			Size = UDim2.new(1, 0, 1, 0),
			Visible = false,
			Active = false,
			ZIndex = 500000,
		}, parentGui)
		view.root = root
		LY_rootRef = root

		view.backdrop = new("TextButton", {
			Name = "Backdrop",
			BackgroundColor3 = C.overlay,
			BackgroundTransparency = 0.48,
			BorderSizePixel = 0,
			AutoButtonColor = false,
			Text = "",
			Active = true,
			Position = UDim2.new(0, 0, 0, 0),
			Size = UDim2.new(1, 0, 1, 0),
			ZIndex = 10,
			Visible = false,
		}, root)
		view.backdrop.MouseButton1Click:Connect(function() end)

		view.shadow = new("Frame", {
			Name = "Shadow",
			BackgroundColor3 = C.shadow,
			BackgroundTransparency = 0.86,
			BorderSizePixel = 0,
			Position = UDim2.new(0, 0, 0, 0),
			Size = UDim2.new(0, 0, 0, 0),
			ZIndex = 11,
		}, root)
		corner(view.shadow, 26)

		view.shell = new("Frame", {
			Name = "Window",
			BackgroundColor3 = C.bg,
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			Position = UDim2.new(0, 0, 0, 0),
			Size = UDim2.new(0, 0, 0, 0),
			Active = true,
			ZIndex = 12,
		}, root)
		corner(view.shell, 24)
		stroke(view.shell, C.line, 0.25, 1)

		view.header = new("Frame", {
			Name = "Header",
			BackgroundColor3 = C.surfaceAlt,
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			Position = UDim2.new(0, 0, 0, 0),
			Size = UDim2.new(1, 0, 0, 64),
			ZIndex = 2,
		}, view.shell)
		view.headerLine = new("Frame", {
			Name = "Divider",
			BackgroundColor3 = C.lineSoft,
			BorderSizePixel = 0,
			Position = UDim2.new(0, 0, 1, -1),
			Size = UDim2.new(1, 0, 0, 1),
			ZIndex = 3,
		}, view.header)
		view.body = new("Frame", {
			Name = "Body",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.new(0, 0, 0, 64),
			Size = UDim2.new(1, 0, 1, -64),
			ClipsDescendants = true,
			ZIndex = 2,
		}, view.shell)

		-- Brand, current page, search, and the permanent manual-input entry.
		view.brandMark = new("Frame", {
			Name = "BrandMark",
			BackgroundColor3 = C.accent,
			BorderSizePixel = 0,
			Position = UDim2.new(0, 18, 0, 15),
			Size = UDim2.new(0, 34, 0, 34),
			ZIndex = 4,
		}, view.header)
		corner(view.brandMark, 10)
		new("TextLabel", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 1, 0),
			Text = "L",
			Font = FONT_BOLD,
			TextSize = 17,
			TextColor3 = C.white,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextYAlignment = Enum.TextYAlignment.Center,
		}, view.brandMark)
		view.brandName = new("TextLabel", {
			Name = "BrandName",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.new(0, 60, 0, 15),
			Size = UDim2.new(0, 34, 0, 34),
			Text = "LY",
			Font = FONT_BOLD,
			TextSize = 17,
			TextColor3 = C.ink,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 4,
		}, view.header)
		view.brandDot = new("Frame", {
			BackgroundColor3 = C.accent,
			BorderSizePixel = 0,
			Position = UDim2.new(0, 96, 0, 27),
			Size = UDim2.new(0, 4, 0, 4),
			ZIndex = 4,
		}, view.header)
		corner(view.brandDot, 2)
		view.brandSubtitle = new("TextLabel", {
			Name = "BrandSubtitle",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.new(0, 30, 0, 53),
			Size = UDim2.new(0, 110, 0, 16),
			Text = "指令中心",
			Font = FONT,
			TextSize = 11,
			TextColor3 = C.muted,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			ZIndex = 4,
		}, view.header)
		view.dragHandle = new("Frame", {
			Name = "DragHandle",
			BackgroundColor3 = C.muted,
			BackgroundTransparency = 0.45,
			BorderSizePixel = 0,
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, 6),
			Size = UDim2.new(0, 34, 0, 4),
			Visible = false,
			ZIndex = 5,
		}, view.header)
		corner(view.dragHandle, 2)

		view.pageTitle = new("TextLabel", {
			Name = "PageTitle",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.new(0, 110, 0, 15),
			Size = UDim2.new(0, 96, 0, 34),
			Text = "指令图鉴",
			TextTruncate = Enum.TextTruncate.AtEnd,
			Font = FONT_BOLD,
			TextSize = 14,
			TextColor3 = C.inkSoft,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 4,
		}, view.header)

		view.searchBar = new("Frame", {
			Name = "SearchBar",
			BackgroundColor3 = C.surface,
			BorderSizePixel = 0,
			Position = UDim2.new(0, 220, 0, 14),
			Size = UDim2.new(0, 300, 0, 36),
			ZIndex = 4,
		}, view.header)
		corner(view.searchBar, 12)
		view.searchStroke = stroke(view.searchBar, C.line, 1, 1)
		local searchIcon = new("Frame", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.new(0, 16, 0.5, -9),
			Size = UDim2.new(0, 18, 0, 18),
			ZIndex = 6,
			}, view.searchBar)
		view.searchIcon = searchIcon
		local lens = new("Frame", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.new(0, 2, 0, 1),
			Size = UDim2.new(0, 11, 0, 11),
			ZIndex = 6,
		}, searchIcon)
		corner(lens, 6)
		stroke(lens, C.muted, 0.45, 1.4)
		new("Frame", {
			BackgroundColor3 = C.muted,
			BorderSizePixel = 0,
			Position = UDim2.new(0, 11, 0, 11),
			Size = UDim2.new(0, 6, 0, 1.5),
			Rotation = 45,
			ZIndex = 6,
		}, searchIcon)
		view.searchInput = new("TextBox", {
			Name = "SearchInput",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ClearTextOnFocus = false,
			ClipsDescendants = true,
			Position = UDim2.new(0, 38, 0, 0),
			Size = UDim2.new(1, -120, 1, 0),
			Text = "",
			PlaceholderText = "搜索指令、功能或关键词",
			PlaceholderColor3 = C.muted,
			TextColor3 = C.ink,
			Font = FONT,
			TextSize = 14,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
			ZIndex = 5,
		}, view.searchBar)
		view.searchClear = makeButton(view.searchBar, "×", "ghost", nil, {
			Position = UDim2.new(1, -72, 0, 4),
			Size = UDim2.new(0, 26, 0, 28),
			TextSize = 18,
			Visible = false,
			BackgroundTransparency = 1,
			ZIndex = 6,
		})
		view.searchScope = makeButton(view.searchBar, "全局", "quiet", nil, {
			Position = UDim2.new(1, -46, 0, 4),
			Size = UDim2.new(0, 42, 0, 28),
			TextSize = 11,
			ZIndex = 6,
		})
		corner(view.searchScope, 9)

		view.docsButton = makeButton(view.header, "文档", "ghost", nil, {
			Position = UDim2.new(1, -250, 0, 14),
			Size = UDim2.new(0, 48, 0, 36),
			ZIndex = 4,
		})
		view.manualButton = makeButton(view.header, "直接输入指令", "primary", nil, {
			Position = UDim2.new(1, -194, 0, 14),
			Size = UDim2.new(0, 112, 0, 36),
			ZIndex = 4,
		})
		view.minimizeButton = makeButton(view.header, "收起", "ghost", nil, {
			Position = UDim2.new(1, -74, 0, 14),
			Size = UDim2.new(0, 56, 0, 36),
			ZIndex = 4,
		})
		view.manualButton:SetAttribute("StyleName", "primary")

		-- Circular widget that carries minimized state in the bottom-right corner.
		view.miniButton = makeButton(root, "LY", "primary", nil, {
			Name = "MiniButton",
			Position = UDim2.new(1, -72, 1, -72),
			Size = UDim2.new(0, 54, 0, 54),
			TextSize = 14,
			Visible = false,
			ZIndex = 20,
		})
		corner(view.miniButton, 27)
		view.miniButton.AnchorPoint = Vector2.new(1, 1)
		stroke(view.miniButton, C.white, 0.72, 1)

		view.legacyReturn = makeButton(root, "‹ 返回 LY 图鉴", "primary", nil, {
			Name = "LegacyReturn",
			Position = UDim2.new(0, 14, 0, 14),
			Size = UDim2.new(0, 142, 0, 38),
			TextSize = 13,
			Visible = false,
			ZIndex = 22,
		})

		view.toastArea = new("Frame", {
			Name = "Toasts",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -22, 0, 22),
			Size = UDim2.new(0, 340, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			ZIndex = 500,
		}, root)
		listLayout(view.toastArea, 8, false)

		-- Notifications from the real command engine are routed to the new toast
		-- system. The command handlers themselves keep calling notify() unchanged.
		local toastItems = {}
		local function removeToast(item)
			toastItems[item] = nil
			pcall(function() item.frame:Destroy() end)
		end
		showToast = function(title, text, duration)
			if not view.toastArea then return end
			local titleText = title ~= nil and tostring(title) or "通知"
			local bodyText = text ~= nil and tostring(text) or ""
			if bodyText == "" then
				bodyText = titleText
				titleText = "LY"
			end
			local frame = new("Frame", {
				BackgroundColor3 = C.toast,
				BackgroundTransparency = 0.06,
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
			}, view.toastArea)
			corner(frame, 14)
			pad(frame, 12, 14, 12, 14)
			local l = listLayout(frame, 5, false)
			addTo(frame, label(frame, titleText, {
				Font = FONT_BOLD,
				TextSize = 12,
				TextColor3 = C.toastTitle,
				AutomaticSize = Enum.AutomaticSize.Y,
			}))
			addTo(frame, label(frame, bodyText, {
				Font = FONT,
				TextSize = 13,
				TextColor3 = C.white,
				AutomaticSize = Enum.AutomaticSize.Y,
			}))
			local item = { frame = frame }
			toastItems[item] = true
			local count = 0
			for _ in pairs(toastItems) do count += 1 end
			if count > 3 then
				local oldest
				for k in pairs(toastItems) do
					if k ~= item then oldest = k break end
				end
				if oldest then removeToast(oldest) end
			end
			local ttl = tonumber(duration) or 6
			ttl = clamp(ttl, 2.5, 10)
			task.delay(ttl, function()
				if toastItems[item] then removeToast(item) end
			end)
			return item
		end

		notify = function(text, text2, length)
			local title, body = text, text2
			if body == nil then
				title = "通知"
				body = text
			end
			local ok = safeCall(function()
				showToast(title, body, length)
			end)
			if not ok and LY_previousNotify then
				pcall(LY_previousNotify, text, text2, length)
			end
		end

		local function setupScroll(scroll, padding)
			scroll.BackgroundTransparency = 1
			scroll.BorderSizePixel = 0
			scroll.ClipsDescendants = true
			scroll.ScrollBarThickness = 4
			scroll.ScrollBarImageColor3 = C.line
			scroll.ScrollBarImageTransparency = 0.15
			scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
			scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
			scroll.ScrollingEnabled = true
			scroll.ElasticBehavior = Enum.ElasticBehavior.Never
			pad(scroll, padding, padding, padding, padding)
			local l = listLayout(scroll, 14, false)
			scroll:SetAttribute("__LYLayout", true)
			return l
		end

		view.mainPane = full(view.body)
		view.listPane = full(view.mainPane, { ClipsDescendants = true })
		view.detailPane = full(view.mainPane, { BackgroundColor3 = C.surfaceAlt, ClipsDescendants = true })
		view.detailCorner = corner(view.detailPane, 18)
		view.divider = new("Frame", {
			BackgroundColor3 = C.line,
			BorderSizePixel = 0,
			Size = UDim2.new(0, 1, 1, 0),
			Position = UDim2.new(0, 0, 0, 0),
			ZIndex = 2,
		}, view.mainPane)

		-- Left: categories, list heading, virtualized vertical command list.
		view.catScroller = new("ScrollingFrame", {
			Name = "Categories",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.new(0, 0, 0, 0),
			Size = UDim2.new(1, 0, 0, 38),
			CanvasSize = UDim2.new(0, 0, 0, 0),
			ScrollingDirection = Enum.ScrollingDirection.X,
			ScrollingEnabled = true,
			ScrollBarThickness = 0,
			ElasticBehavior = Enum.ElasticBehavior.Never,
			ClipsDescendants = true,
			ZIndex = 2,
		}, view.listPane)
		view.catLeft = makeButton(view.listPane, "‹", "ghost", nil, {
			Size = UDim2.new(0, 26, 0, 28),
			TextSize = 18,
			ZIndex = 3,
		})
		view.catRight = makeButton(view.listPane, "›", "ghost", nil, {
			Size = UDim2.new(0, 26, 0, 28),
			TextSize = 18,
			ZIndex = 3,
		})
		view.catLeft.Visible = false
		view.catRight.Visible = false
		view.categoryChips = {}

		view.browseLabel = new("TextLabel", {
			Name = "BrowseLabel",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Text = "浏览指令",
			Font = FONT,
			TextSize = 11,
			TextColor3 = C.muted,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			Size = UDim2.new(1, 0, 0, 16),
			ZIndex = 2,
		}, view.listPane)
		view.listSubtitle = new("TextLabel", {
			Name = "ListSubtitle",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Text = "",
			Font = FONT,
			TextSize = 13,
			TextColor3 = C.muted,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			TextYAlignment = Enum.TextYAlignment.Top,
			Size = UDim2.new(1, 0, 0, 20),
			ZIndex = 2,
		}, view.listPane)
		view.listTabLine = new("Frame", {
			Name = "TabLine",
			BackgroundColor3 = C.lineSoft,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, 1),
			ZIndex = 2,
		}, view.listPane)

		view.listTitle = new("TextLabel", {
			Name = "ListTitle",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.new(0, 2, 0, 0),
			Size = UDim2.new(1, -88, 0, 24),
			Text = "全部指令",
			Font = FONT_BOLD,
			TextSize = 27,
			TextColor3 = C.ink,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 2,
		}, view.listPane)
		view.listCount = new("TextLabel", {
			Name = "ListCount",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.new(1, -84, 0, 2),
			Size = UDim2.new(0, 82, 0, 20),
			Text = "",
			Font = FONT,
			TextSize = 12,
			TextColor3 = C.muted,
			TextXAlignment = Enum.TextXAlignment.Right,
			TextYAlignment = Enum.TextYAlignment.Center,
			ZIndex = 2,
		}, view.listPane)

		view.listScroll = new("ScrollingFrame", {
			Name = "CommandList",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.new(0, 16, 0, 82),
			Size = UDim2.new(1, -32, 1, -98),
			CanvasSize = UDim2.new(0, 0, 0, 0),
			ScrollingDirection = Enum.ScrollingDirection.Y,
			ScrollingEnabled = true,
			ScrollBarThickness = 4,
			ScrollBarImageColor3 = C.line,
			ScrollBarImageTransparency = 0.2,
			ElasticBehavior = Enum.ElasticBehavior.Never,
			ClipsDescendants = true,
			ZIndex = 2,
		}, view.listPane)
		view.listRows = {}
		view.listRowPool = 0
		view.listRowHeight = 86
		view.listRowGap = 0
		view.listPadY = 0
		view.listResults = {}

		view.listEmpty = new("Frame", {
			Name = "ListEmpty",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.new(0, 22, 0, 96),
			Size = UDim2.new(1, -44, 1, -116),
			Visible = false,
			ZIndex = 3,
		}, view.listPane)
		view.emptyTitle = new("TextLabel", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.new(0, 0, 0.32, -30),
			Size = UDim2.new(1, 0, 0, 26),
			Text = "该分类暂无指令",
			Font = FONT_BOLD,
			TextSize = 16,
			TextColor3 = C.ink,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
			ZIndex = 3,
		}, view.listEmpty)
		view.emptyBody = new("TextLabel", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.new(0, 0, 0.32, 2),
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Text = "",
			TextWrapped = true,
			Font = FONT,
			TextSize = 13,
			TextColor3 = C.muted,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			ZIndex = 3,
		}, view.listEmpty)

		-- Right: independent reading pane with sticky actions at the bottom.
		view.detailTopBar = new("Frame", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.new(0, 0, 0, 0),
			Size = UDim2.new(1, 0, 0, 44),
			Visible = false,
			ZIndex = 3,
		}, view.detailPane)
		view.detailBack = makeButton(view.detailTopBar, "‹ 返回列表", "ghost", nil, {
			Position = UDim2.new(0, 14, 0, 4),
			Size = UDim2.new(0, 104, 0, 34),
			TextSize = 13,
		})
		view.detailScroll = new("ScrollingFrame", {
			Name = "DetailScroll",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.new(0, 0, 0, 0),
			Size = UDim2.new(1, 0, 1, 0),
			ZIndex = 2,
		}, view.detailPane)
		setupScroll(view.detailScroll, 24)

		view.detailActions = new("Frame", {
			Name = "DetailActions",
			BackgroundColor3 = C.surfaceAlt,
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			Position = UDim2.new(0, 0, 1, -70),
			Size = UDim2.new(1, 0, 0, 70),
			Visible = false,
			ZIndex = 4,
		}, view.detailPane)
		new("Frame", {
			BackgroundColor3 = C.line,
			BorderSizePixel = 0,
			Position = UDim2.new(0, 0, 0, 0),
			Size = UDim2.new(1, 0, 0, 1),
			ZIndex = 4,
		}, view.detailActions)
		view.favButton = makeButton(view.detailActions, "收藏", "ghost", nil, {
			Position = UDim2.new(0, 0, 0, 14),
			Size = UDim2.new(0, 74, 0, 40),
			TextSize = 12,
			ZIndex = 5,
		})
		view.configButton = makeButton(view.detailActions, "配置参数", "secondary", nil, {
			Position = UDim2.new(0, 0, 0, 14),
			Size = UDim2.new(0, 120, 0, 40),
			TextSize = 13,
			ZIndex = 5,
		})
		new("TextLabel", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -14, 0.5, 0),
			Size = UDim2.new(0, 16, 0, 18),
			Text = "›",
			Font = FONT,
			TextSize = 16,
			TextColor3 = C.muted,
			TextXAlignment = Enum.TextXAlignment.Right,
			TextYAlignment = Enum.TextYAlignment.Center,
			ZIndex = 6,
		}, view.configButton)
		view.executeButton = makeButton(view.detailActions, "执行指令", "primary", nil, {
			Position = UDim2.new(0, 0, 0, 14),
			Size = UDim2.new(0, 120, 0, 40),
			TextSize = 13,
			ZIndex = 5,
		})

		-- Parameter page. Every control is generated from command data below.
		view.paramPane = full(view.body, { BackgroundColor3 = C.bg, ClipsDescendants = true, Visible = false })
		view.paramTopBar = new("Frame", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.new(0, 0, 0, 0),
			Size = UDim2.new(1, 0, 0, 106),
			ZIndex = 3,
		}, view.paramPane)
		view.paramBack = makeButton(view.paramTopBar, "‹ 返回指令详情", "ghost", nil, {
			Position = UDim2.new(0, 24, 0, 8),
			Size = UDim2.new(0, 132, 0, 28),
			TextSize = 12,
		})
		view.paramTitle = label(view.paramTopBar, "配置参数", {
			Font = FONT_BOLD,
			TextSize = 28,
			TextColor3 = C.ink,
			Position = UDim2.new(0, 24, 0, 36),
			Size = UDim2.new(1, -48, 0, 38),
			AutomaticSize = Enum.AutomaticSize.None,
			ZIndex = 3,
		})
		view.paramSubtitle = label(view.paramTopBar, "调整当前指令的参数，所有更改都会实时反映在预览中。", {
			Font = FONT,
			TextSize = 13,
			TextColor3 = C.muted,
			Position = UDim2.new(0, 24, 0, 76),
			Size = UDim2.new(1, -48, 0, 18),
			AutomaticSize = Enum.AutomaticSize.None,
			ZIndex = 3,
		})
		view.paramHeaderLine = new("Frame", {
			BackgroundColor3 = C.line,
			BorderSizePixel = 0,
			Position = UDim2.new(0, 24, 0, 104),
			Size = UDim2.new(1, -48, 0, 1),
			ZIndex = 3,
		}, view.paramTopBar)
		view.paramScroll = new("ScrollingFrame", {
			Name = "ParamScroll",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.new(0, 0, 0, 46),
			Size = UDim2.new(1, 0, 1, -46),
			ZIndex = 2,
		}, view.paramPane)
		setupScroll(view.paramScroll, 20)
		view.paramFooter = new("Frame", {
			Name = "ParamFooter",
			BackgroundColor3 = C.surfaceAlt,
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			Position = UDim2.new(0, 0, 1, -128),
			Size = UDim2.new(1, 0, 0, 128),
			ZIndex = 4,
		}, view.paramPane)
		corner(view.paramFooter, 16)
		view.paramFooter.ClipsDescendants = true
		view.previewBg = new("Frame", {
			BackgroundColor3 = C.surface,
			BorderSizePixel = 0,
			Position = UDim2.new(0, 0, 0, 0),
			Size = UDim2.new(1, 0, 0, 0),
			ZIndex = 5,
		}, view.paramFooter)
		corner(view.previewBg, 12)
		pad(view.previewBg, 8, 12, 8, 12)
		view.previewLabel = new("TextLabel", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.new(0, 0, 0, 0),
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Text = "",
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			Font = FONT_MONO,
			TextSize = 12,
			TextColor3 = C.ink,
			ZIndex = 6,
		}, view.previewBg)
		view.previewCaption = label(view.paramFooter, "指令实时预览", {
			Font = FONT_BOLD,
			TextSize = 11,
			TextColor3 = C.muted,
			Position = UDim2.new(0, 14, 0, 12),
			Size = UDim2.new(0, 100, 0, 16),
			AutomaticSize = Enum.AutomaticSize.None,
			ZIndex = 6,
		})
		view.previewHint = new("TextLabel", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -14, 0, 12),
			Size = UDim2.new(0, 152, 0, 16),
			Text = "不会自动执行",
			Font = FONT,
			TextSize = 10,
			TextColor3 = C.muted,
			TextXAlignment = Enum.TextXAlignment.Right,
			Visible = false,
			ZIndex = 6,
		}, view.paramFooter)
		view.previewLine = new("Frame", {
			BackgroundColor3 = C.line,
			BorderSizePixel = 0,
			Position = UDim2.new(0, 14, 0, 0),
			Size = UDim2.new(1, -28, 0, 1),
			ZIndex = 6,
		}, view.paramFooter)
		view.copyButton = makeButton(view.paramFooter, "复制指令", "ghost", nil, {
			Size = UDim2.new(0, 92, 0, 38),
			TextSize = 11,
			ZIndex = 6,
		})
		view.resetButton = makeButton(view.paramFooter, "恢复默认值", "ghost", nil, {
			Size = UDim2.new(0, 104, 0, 38),
			TextSize = 11,
			ZIndex = 6,
		})
		view.paramExecuteButton = makeButton(view.paramFooter, "执行指令", "primary", nil, {
			Size = UDim2.new(0, 112, 0, 38),
			TextSize = 13,
			ZIndex = 6,
		})
		view.paramFooterH = 128
		view.paramErrorLabels = {}
		view.paramControlLayouts = {}
		view.paramTop = 106

		view.paramScroll.ScrollingEnabled = true

		view.rowParts = {}

		local function categoryCount(id)
			if id == "all" then return #commands end
			if id == "common" then
				local n = 0
				for _, cmd in ipairs(commands) do
					if state.favorites[cmd.id] then n += 1 end
				end
				return n
			end
			local group = byCategory[id]
			return group and #group or 0
		end

		computeResults = function()
			local q = lower(trim(state.query))
			local searching = q ~= ""
			local results = {}
			if searching then
				for _, cmd in ipairs(commands) do
					if state.scopeGlobal or categoryAllows(cmd, state.category) then
						local score = scoreCommand(cmd, q)
						if score > 0 then
							table.insert(results, { cmd = cmd, score = score })
						end
					end
				end
				table.sort(results, function(a, b)
					if a.score ~= b.score then return a.score > b.score end
					return a.cmd.order < b.cmd.order
				end)
				for i, item in ipairs(results) do
					results[i] = item.cmd
				end
			else
				for _, cmd in ipairs(commands) do
					if categoryAllows(cmd, state.category) then
						results[#results + 1] = cmd
					end
				end
			end
			state.results = results
			state.resultVersion += 1
		end

		local function updateSearchPlaceholder()
			local cat = categoryById[state.category]
			local localScope = (not state.scopeGlobal) and state.category ~= "all"
			if localScope and cat then
				view.searchInput.PlaceholderText = state.compact
					and ("搜索" .. tostring(cat.short))
					or ("在「" .. cat.zh .. "」中搜索")
			else
				view.searchInput.PlaceholderText = state.compact
					and "搜索指令"
					or "搜索指令、功能或关键词"
			end
			view.searchScope.Text = state.scopeGlobal and "全局" or "本类"
			styleButton(view.searchScope, "ghost")
			view.searchScope.TextSize = 11
			view.searchClear.Visible = trim(state.query) ~= ""
		end

		local function updateListEmpty(searching)
			local cat = categoryById[state.category]
			local title, body
			if searching then
				title = "没有找到匹配指令"
				body = "可以切换为全局搜索，或检查指令别名、中文名称与分类关键词。"
			elseif cat and cat.id == "common" and categoryCount("common") == 0 then
				title = "还没有常用指令"
				body = "打开任意指令详情，点击底部的「收藏」把它加入常用。"
			elseif cat and (cat.emptyTitle ~= "" or cat.emptyBody ~= "") then
				title = cat.emptyTitle ~= "" and cat.emptyTitle or "该分类暂无指令"
				body = cat.emptyBody ~= "" and cat.emptyBody or cat.description
			else
				title = "该分类暂无指令"
				body = cat and cat.description or "官方指令库中没有可显示的指令。"
			end
			view.emptyTitle.Text = title
			view.emptyBody.Text = body
			view.listEmpty.Visible = true
			view.listScroll.Visible = false
		end

		local function paintListRow(row)
			local selected = row:GetAttribute("Selected") == true
			local hovered = row:GetAttribute("Hover") == true
			local bg = C.surface
			if selected then
				bg = C.surfaceAlt
			elseif hovered then
				bg = C.surfaceHover
			end
			row.BackgroundColor3 = bg
			local parts = view.rowParts[row]
			if parts then
				parts.icon.BackgroundColor3 = selected and C.surface or C.surfaceAlt
				parts.iconLabel.TextColor3 = selected and C.ink or C.inkSoft
				parts.title.TextColor3 = C.ink
				parts.summary.TextColor3 = C.muted
				parts.meta.TextColor3 = C.muted
				parts.chevron.TextColor3 = C.muted
			end
		end

		local function createListRow()
			local row = new("TextButton", {
				Name = "CommandRow",
				BackgroundColor3 = C.surface,
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				AutoButtonColor = false,
				Text = "",
				Size = UDim2.new(1, 0, 0, view.listRowHeight),
				Position = UDim2.new(0, 0, 0, 0),
				ClipsDescendants = true,
				Visible = false,
				ZIndex = 2,
			}, view.listScroll)
			local icon = new("Frame", {
				Name = "RowIcon",
				BackgroundColor3 = C.surfaceAlt,
				BorderSizePixel = 0,
				Position = UDim2.new(0, 0, 0, 25),
				Size = UDim2.new(0, 36, 0, 36),
				ZIndex = 3,
			}, row)
			corner(icon, 10)
			local iconLabel = new("TextLabel", {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 1, 0),
				Text = "◇",
				Font = FONT,
				TextSize = 15,
				TextColor3 = C.inkSoft,
				TextXAlignment = Enum.TextXAlignment.Center,
				TextYAlignment = Enum.TextYAlignment.Center,
				ZIndex = 4,
			}, icon)
			local title = new("TextLabel", {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Position = UDim2.new(0, 50, 0, 12),
				Size = UDim2.new(1, -80, 0, 22),
				Text = "",
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Center,
				Font = FONT_BOLD,
				TextSize = 16,
				TextColor3 = C.ink,
				ZIndex = 3,
			}, row)
			local summary = new("TextLabel", {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Position = UDim2.new(0, 50, 0, 35),
				Size = UDim2.new(1, -80, 0, 18),
				Text = "",
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Center,
				Font = FONT,
				TextSize = 12,
				TextColor3 = C.muted,
				ZIndex = 3,
			}, row)
			local meta = new("TextLabel", {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Position = UDim2.new(0, 50, 0, 55),
				Size = UDim2.new(1, -80, 0, 14),
				Text = "",
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Center,
				Font = FONT,
				TextSize = 10,
				TextColor3 = C.muted,
				ZIndex = 3,
			}, row)
			local chevron = new("TextLabel", {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, -22, 0, 29),
				Size = UDim2.new(0, 18, 0, 24),
				Text = "›",
				Font = FONT,
				TextSize = 20,
				TextColor3 = C.muted,
				TextXAlignment = Enum.TextXAlignment.Right,
				TextYAlignment = Enum.TextYAlignment.Center,
				ZIndex = 3,
			}, row)
			local line = new("Frame", {
				Name = "RowLine",
				BackgroundColor3 = C.lineSoft,
				BorderSizePixel = 0,
				Position = UDim2.new(0, 0, 1, -1),
				Size = UDim2.new(1, 0, 0, 1),
				ZIndex = 3,
			}, row)
			row.MouseEnter:Connect(function()
				row:SetAttribute("Hover", true)
				paintListRow(row)
			end)
			row.MouseLeave:Connect(function()
				row:SetAttribute("Hover", false)
				paintListRow(row)
			end)
			row.MouseButton1Click:Connect(function()
				local cmd = byId[row:GetAttribute("CommandId") or ""]
				if cmd then
					safeCall(selectCommand, cmd)
				end
			end)
			view.rowParts[row] = {
				icon = icon,
				iconLabel = iconLabel,
				title = title,
				summary = summary,
				meta = meta,
				chevron = chevron,
				line = line,
			}
			return row
		end

		local function ensureRowPool(amount)
			while #view.listRows < amount do
				table.insert(view.listRows, createListRow())
			end
		end

		local function bindListRow(row, cmd)
			local parts = view.rowParts[row]
			row:SetAttribute("CommandId", cmd.id)
			row:SetAttribute("Hover", false)
			row:SetAttribute("Selected", state.selectedId == cmd.id)
			parts.title.Text = cmd.zh
			parts.summary.Text = cmd.summary ~= "" and cmd.summary or "官方文档暂未提供"
			local count = #cmd.params
			local metaParts = { cmd.name, cmd.categoryName }
			metaParts[#metaParts + 1] = count > 0 and (count .. " 个参数") or "无参数"
			if #cmd.aliases > 0 then
				metaParts[#metaParts + 1] = #cmd.aliases .. " 个别名"
			end
			parts.meta.Text = table.concat(metaParts, "  ·  ")
			parts.iconLabel.Text = count > 0 and "◆" or "◇"
			paintListRow(row)
		end

		local function updateListRows()
			local results = state.results
			local n = #results
			for _, row in ipairs(view.listRows) do
				row.Visible = false
			end
			if n == 0 then
				view.listScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
				return
			end
			local block = view.listRowHeight + view.listRowGap
			local canvasHeight = math.max(0, n * block - view.listRowGap + view.listPadY * 2)
			view.listScroll.CanvasSize = UDim2.new(0, 0, 0, canvasHeight)
			local viewHeight = view.listScroll.AbsoluteSize.Y
			local needed = math.max(1, math.ceil((viewHeight + block) / block) + 1)
			ensureRowPool(needed)
			local scrollY = view.listScroll.CanvasPosition.Y
			local first = math.floor(math.max(0, scrollY - view.listPadY) / block) + 1
			first = clamp(first, 1, n)
			for slot = 1, needed do
				local row = view.listRows[slot]
				local index = first + slot - 1
				if index <= n then
					local cmd = results[index]
					bindListRow(row, cmd)
					row.Visible = true
					row.Position = UDim2.new(0, 0, 0, view.listPadY + (index - 1) * block)
					row.Size = UDim2.new(1, 0, 0, view.listRowHeight)
				end
			end
		end

		local function flashList()
			if view.listFlash then
				pcall(function() view.listFlash:Destroy() end)
				view.listFlash = nil
			end
			local flash = new("Frame", {
				BackgroundColor3 = C.accent,
				BackgroundTransparency = 0.94,
				BorderSizePixel = 0,
				Position = view.listScroll.Position,
				Size = view.listScroll.Size,
				ZIndex = 8,
				Active = false,
			}, view.listPane)
			view.listFlash = flash
			tween(flash, 0.24, { BackgroundTransparency = 1 })
			task.delay(0.28, function()
				if view.listFlash == flash then view.listFlash = nil end
				pcall(function() flash:Destroy() end)
			end)
		end

		refreshList = function(resetScroll, animate)
			computeResults()
			local searching = trim(state.query) ~= ""
			local cat = categoryById[state.category]
			if searching then
				view.browseLabel.Text = "搜索指令"
				view.listTitle.Text = state.scopeGlobal and "全局搜索" or ((cat and cat.zh or "") .. " · 搜索")
				view.listSubtitle.Text = state.scopeGlobal
					and "按指令名、中文名、别名与功能关键词查找。"
					or ("在「" .. tostring(cat and cat.zh or "") .. "」中查找。")
			else
				view.browseLabel.Text = "浏览指令"
				view.listTitle.Text = cat and cat.zh or "指令"
				view.listSubtitle.Text = cat and (cat.subtitle or cat.description) or ""
			end
			view.listCount.Text = tostring(#state.results) .. " 条"
			updateSearchPlaceholder()
			if resetScroll then
				state.listScroll = 0
				view.listScroll.CanvasPosition = Vector2.new(0, 0)
			end
			if #state.results == 0 then
				updateListEmpty(searching)
			else
				view.listEmpty.Visible = false
				view.listScroll.Visible = true
				updateListRows()
				if resetScroll then
					view.listScroll.CanvasPosition = Vector2.new(0, 0)
				end
			end
			if animate then flashList() end
		end

		updateCategoryChips = function()
			local totalX = 6
			for _, cat in ipairs(categories) do
				local entry = view.categoryChips[cat.id]
				if not entry then
					local button = new("TextButton", {
						Name = "CategoryChip_" .. cat.id,
						BackgroundTransparency = 1,
						BackgroundColor3 = C.surfaceAlt,
						BorderSizePixel = 0,
						AutoButtonColor = false,
						Text = "",
						TextXAlignment = Enum.TextXAlignment.Center,
						TextYAlignment = Enum.TextYAlignment.Center,
						Font = FONT,
						TextSize = 13,
						TextColor3 = C.inkSoft,
						Size = UDim2.new(0, 80, 0, 34),
						Position = UDim2.new(0, 0, 0, 2),
						ZIndex = 2,
					}, view.catScroller)
					corner(button, 17)
					entry = { button = button, x = 0, width = 80 }
					view.categoryChips[cat.id] = entry
					button.MouseButton1Click:Connect(function()
						safeCall(selectCategory, cat.id)
					end)
					button.MouseEnter:Connect(function()
						if state.category ~= cat.id then
							button.BackgroundTransparency = 0
							button.BackgroundColor3 = C.surfaceAlt
						end
					end)
					button.MouseLeave:Connect(function()
						if state.category ~= cat.id then
							button.BackgroundTransparency = 1
						end
					end)
				end
				local selected = state.category == cat.id
				local count = categoryCount(cat.id)
				local button = entry.button
				button.Text = tostring(cat.short) .. "  " .. tostring(count)
				button.Font = selected and FONT_BOLD or FONT
				button.TextColor3 = selected and C.white or C.inkSoft
				button.BackgroundTransparency = selected and 0 or 1
				button.BackgroundColor3 = selected and C.accent or C.surfaceAlt
				button:SetAttribute("Selected", selected)
				local w = measure(button.Text, 13, button.Font) + 30
				entry.width = w
				entry.x = totalX
				button.Position = UDim2.new(0, totalX, 0, 2)
				button.Size = UDim2.new(0, w, 0, 34)
				totalX += w + 6
			end
			view.catScroller.CanvasSize = UDim2.new(0, totalX, 0, 0)
		end

		selectCategory = function(id)
			if not categoryById[id] then return end
			state.category = id
			if trim(state.query) ~= "" then state.scopeGlobal = false end
			refreshList(true, true)
			updateCategoryChips()
			updateSearchPlaceholder()
			local entry = view.categoryChips[id]
			if entry then
				local x = entry.x
				local current = view.catScroller.CanvasPosition.X
				local viewWidth = view.catScroller.AbsoluteSize.X
				if viewWidth > 0 then
					if x < current then
						view.catScroller.CanvasPosition = Vector2.new(math.max(0, x - 8), 0)
					elseif x + entry.width > current + viewWidth then
						view.catScroller.CanvasPosition = Vector2.new(x + entry.width - viewWidth + 8, 0)
					end
				end
			end
		end

		local TYPE_LABELS = {
			text = "文本输入",
			number = "数字",
			range = "范围数值",
			boolean = "下拉选择",
			enum = "下拉选择",
			multi = "多选下拉",
			player = "玩家下拉",
			part = "部件下拉",
			class = "类名下拉",
			team = "队伍下拉",
			waypoint = "路径点下拉",
			command = "指令下拉",
			stateType = "状态下拉",
			vector3 = "坐标（X Y Z）",
			object = "对象选择",
			color = "颜色选择",
		}

		local function clearScrollContent(scroll)
			for _, child in ipairs(scroll:GetChildren()) do
				if not child:IsA("UIListLayout") and not child:IsA("UIPadding") then
					child:Destroy()
				end
			end
		end

		local function paramNameMap(params)
			local counts = {}
			for _, p in ipairs(params) do
				counts[p.zh] = (counts[p.zh] or 0) + 1
			end
			local names = {}
			for i, p in ipairs(params) do
				if (counts[p.zh] or 0) > 1 then
					names[i] = p.zh .. " " .. tostring(i)
				else
					names[i] = p.zh
				end
			end
			return names
		end

		local function joinNames(names)
			if #names == 0 then return "无" end
			return table.concat(names, "、")
		end

		local function customAliasesFor(cmd)
			local out = {}
			local allNames = { [lower(cmd.name)] = true }
			for _, a in ipairs(cmd.aliases) do allNames[lower(a)] = true end
			local aliasTable = rawget(_G, "aliases")
			if type(aliasTable) ~= "table" then
				local ok, value = pcall(function() return aliases end)
				if ok then aliasTable = value end
			end
			if type(aliasTable) == "table" then
				for _, entry in ipairs(aliasTable) do
					if type(entry) == "table" and entry.ALIAS and entry.CMD and allNames[lower(entry.CMD)] then
						out[#out + 1] = tostring(entry.ALIAS)
					end
				end
			end
			return out
		end

		local function defaultLabel(p)
			if p.default == nil then return "官方文档暂未提供" end
			local source = ""
			if p.defaultSource == "description" then
				source = "（官方说明）"
			elseif p.defaultSource == "both" then
				source = "（官方说明与实现）"
			elseif p.defaultSource == "implementation" then
				source = "（官方实现）"
			end
			return tostring(p.default) .. source
		end

		local function requiredLabel(p)
			if p.required then return "是（依据官方实现）" end
			return "官方文档未单独标注（按可选处理）"
		end

		local function optionList(p)
			if p.type == "stateType" and (not p.options or #p.options == 0) then
				local ok, values = pcall(function()
					local out = {}
					for _, item in ipairs(Enum.HumanoidStateType:GetEnumItems()) do
						out[#out + 1] = item.Name
					end
					return out
				end)
				if ok and values then return values end
			end
			return p.options or {}
		end

		local function addText(container, text, props)
			return addTo(container, label(nil, text, props))
		end

		local function addTintedBlock(container, text, props, background)
			local f = new("Frame", {
				BackgroundColor3 = background or C.surfaceAlt,
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
			})
			corner(f, 11)
			pad(f, 12, 14, 12, 14)
			listLayout(f, 0, false)
			local base = {
				TextColor3 = C.inkSoft,
				TextSize = 13,
				Font = FONT,
				TextWrapped = true,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
			}
			if props then
				for k, v in pairs(props) do base[k] = v end
			end
			addTo(f, label(nil, text, base))
			addTo(container, f)
			return f
		end

		local function addSection(container, title)
			local sec = new("Frame", {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
			})
			listLayout(sec, 7, false)
			addTo(sec, label(nil, title, {
				Font = FONT_BOLD,
				TextSize = 12,
				TextColor3 = C.muted,
				Size = UDim2.new(1, 0, 0, 18),
				AutomaticSize = Enum.AutomaticSize.None,
			}))
			addTo(container, sec)
			return sec
		end

		local function addCodeBlock(container, text, monoSize)
			return addTintedBlock(container, text, {
				Font = FONT_MONO,
				TextSize = monoSize or 12,
				TextColor3 = C.ink,
			}, C.surfaceAlt)
		end

		local function addParamSummary(container, names, value, color)
			local line = new("Frame", {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
			})
			listLayout(line, 2, false)
			addTo(line, label(nil, names, {
				Font = FONT_BOLD,
				TextSize = 11,
				TextColor3 = C.muted,
				Size = UDim2.new(1, 0, 0, 14),
				AutomaticSize = Enum.AutomaticSize.None,
			}))
			addTo(line, label(nil, value, {
				Font = FONT,
				TextSize = 13,
				TextColor3 = color or C.inkSoft,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
			}))
			addTo(container, line)
			return line
		end

		local function renderEmptyDetail()
			clearScrollContent(view.detailScroll)
			local hero = new("Frame", {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
			})
			listLayout(hero, 10, false)
			addTo(view.detailScroll, hero)
			addTo(hero, label(nil, "指令详情 / 当前选择", {
				Font = FONT,
				TextSize = 11,
				TextColor3 = C.muted,
				Size = UDim2.new(1, 0, 0, 16),
				AutomaticSize = Enum.AutomaticSize.None,
			}))
			local icon = new("Frame", {
				BackgroundColor3 = C.surface,
				BorderSizePixel = 0,
				Size = UDim2.new(0, 46, 0, 46),
			})
			corner(icon, 12)
			new("TextLabel", {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 1, 0),
				Text = "◇",
				Font = FONT,
				TextSize = 20,
				TextColor3 = C.inkSoft,
				TextXAlignment = Enum.TextXAlignment.Center,
				TextYAlignment = Enum.TextYAlignment.Center,
			}, icon)
			addTo(hero, icon)
			addTo(hero, label(nil, "选择一条指令", {
				Font = FONT_BOLD,
				TextSize = 28,
				TextColor3 = C.ink,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
			}))
			addTo(hero, label(nil, "COMMAND NAME", {
				Font = FONT_MONO,
				TextSize = 11,
				TextColor3 = C.muted,
				Size = UDim2.new(1, 0, 0, 16),
				AutomaticSize = Enum.AutomaticSize.None,
			}))
			addTo(hero, label(nil, "从左侧列表选择一条指令，查看它的功能说明、完整语法和可配置参数。", {
				Font = FONT,
				TextSize = 14,
				TextColor3 = C.inkSoft,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
			}))
			local samplePrefix = prefix ~= nil and tostring(prefix) or ""
			addTintedBlock(hero, samplePrefix .. "command [参数]", {
				Font = FONT_MONO,
				TextSize = 13,
				TextColor3 = C.ink,
			}, C.surface)
			addTo(hero, label(nil, "所有浏览、搜索和选择都不会执行指令；执行前会再次要求确认。", {
				Font = FONT,
				TextSize = 11,
				TextColor3 = C.muted,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
			}))
			addTo(hero, label(nil, tostring(#commands) .. " 条官方来源指令  ·  " .. tostring(#categories) .. " 个分类  ·  官方指令库 v" .. tostring(DATA.meta.version or "6.5"), {
				Font = FONT,
				TextSize = 11,
				TextColor3 = C.muted,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
			}))
			view.detailScroll.CanvasPosition = Vector2.new(0, 0)
			view.detailTopBar.Visible = false
			view.detailActions.Visible = false
			view.detailActionsH = 0
		end

		updateDetailActions = function()
			local cmd = state.selectedId and byId[state.selectedId]
			if not cmd then
				view.detailActions.Visible = false
				view.detailActionsH = 0
				return
			end
			local favorite = state.favorites[cmd.id] == true
			view.favButton.Text = favorite and "已收藏" or "收藏"
			styleButton(view.favButton, "ghost")
			view.configButton.Visible = #cmd.params > 0
			styleButton(view.configButton, "secondary")
			styleButton(view.executeButton, "primary")
			view.detailActions.Visible = true
			view.detailActionsH = #cmd.params > 0 and 142 or 98
		end

		renderDetail = function(cmd)
			clearScrollContent(view.detailScroll)
			if not cmd then
				renderEmptyDetail()
				return
			end
			local names = paramNameMap(cmd.params)
			local configurable = #cmd.params > 0

			local head = new("Frame", {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
			})
			listLayout(head, 7, false)
			addTo(view.detailScroll, head)
			addTo(head, label(nil, "指令详情 / 当前选择", {
				Font = FONT,
				TextSize = 11,
				TextColor3 = C.muted,
				Size = UDim2.new(1, 0, 0, 16),
				AutomaticSize = Enum.AutomaticSize.None,
			}))
			local icon = new("Frame", {
				BackgroundColor3 = C.surface,
				BorderSizePixel = 0,
				Size = UDim2.new(0, 44, 0, 44),
			})
			corner(icon, 12)
			new("TextLabel", {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 1, 0),
				Text = configurable and "◆" or "◇",
				Font = FONT,
				TextSize = 19,
				TextColor3 = C.ink,
				TextXAlignment = Enum.TextXAlignment.Center,
				TextYAlignment = Enum.TextYAlignment.Center,
			}, icon)
			addTo(head, icon)
			addTo(head, label(nil, cmd.zh, {
				Font = FONT_BOLD,
				TextSize = 28,
				TextColor3 = C.ink,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
			}))
			addTo(head, label(nil, "COMMAND  " .. string.upper(tostring(cmd.name)), {
				Font = FONT_MONO,
				TextSize = 11,
				TextColor3 = C.muted,
				Size = UDim2.new(1, 0, 0, 16),
				AutomaticSize = Enum.AutomaticSize.None,
			}))
			addTo(head, label(nil, cmd.summary ~= "" and cmd.summary or "官方文档暂未提供", {
				Font = FONT,
				TextSize = 14,
				TextColor3 = C.inkSoft,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
			}))
			local meta = { cmd.categoryName }
			if cmd.group and cmd.group ~= "" then meta[#meta + 1] = cmd.group end
			meta[#meta + 1] = configurable and (#cmd.params .. " 个参数") or "无参数"
			if cmd.client then meta[#meta + 1] = "CLIENT" end
			if cmd.tool then meta[#meta + 1] = "TOOL" end
			meta[#meta + 1] = "前缀 " .. ((prefix and prefix ~= "") and tostring(prefix) or "（空）")
			addTo(head, label(nil, table.concat(meta, "  ·  "), {
				Font = FONT,
				TextSize = 11,
				TextColor3 = C.muted,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
			}))
			local aliasList = {}
			for _, alias in ipairs(cmd.aliases) do aliasList[#aliasList + 1] = alias end
			for _, alias in ipairs(customAliasesFor(cmd)) do aliasList[#aliasList + 1] = alias .. "（自定义）" end
			addTo(head, label(nil, "别名  " .. (#aliasList > 0 and table.concat(aliasList, "、") or "无"), {
				Font = FONT,
				TextSize = 11,
				TextColor3 = C.muted,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
			}))
			local headLine = new("Frame", {
				BackgroundColor3 = C.line,
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 0, 1),
			})
			addTo(head, headLine)

			local syntax = addSection(view.detailScroll, "语法")
			addCodeBlock(syntax, ((prefix and prefix ~= "" and tostring(prefix)) or "") .. cmd.syntax, 13)
			addText(syntax, "官方占位符与参数顺序保持不变。", {
				TextSize = 11,
				TextColor3 = C.muted,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
			})

			local info = addSection(view.detailScroll, "官方说明")
			addText(info, "官方原文", {
				Font = FONT,
				TextSize = 10,
				TextColor3 = C.muted,
				Size = UDim2.new(1, 0, 0, 14),
				AutomaticSize = Enum.AutomaticSize.None,
			})
			addText(info, cmd.desc ~= "" and cmd.desc or "官方文档暂未提供", {
				Font = FONT,
				TextSize = 13,
				TextColor3 = C.inkSoft,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
			})

			local paramsSection = addSection(view.detailScroll, "参数")
			if not configurable then
				addText(paramsSection, "此指令不需要参数。", {
					TextSize = 13,
					TextColor3 = C.inkSoft,
					Size = UDim2.new(1, 0, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
				})
			else
				local requiredNames, optionalNames = {}, {}
				for i, p in ipairs(cmd.params) do
					if p.required then requiredNames[#requiredNames + 1] = names[i]
					else optionalNames[#optionalNames + 1] = names[i] end
				end
				local reqText = #requiredNames > 0 and joinNames(requiredNames) or "官方文档暂未单独标注必填项"
				addParamSummary(paramsSection, "必填参数", reqText, #requiredNames > 0 and C.bad or C.muted)
				addParamSummary(paramsSection, "可选参数", #optionalNames > 0 and joinNames(optionalNames) or "无", C.inkSoft)
				addText(paramsSection, "官方文档暂未提供逐参数说明；下面保留官方占位符与官方实现可确认的默认值、范围与可选值。", {
					TextSize = 11,
					TextColor3 = C.muted,
					Size = UDim2.new(1, 0, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
				})
				for i, p in ipairs(cmd.params) do
					local block = new("Frame", {
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						Size = UDim2.new(1, 0, 0, 0),
						AutomaticSize = Enum.AutomaticSize.Y,
					})
					listLayout(block, 4, false)
					addTo(block, label(nil, tostring(i) .. ".  " .. names[i], {
						Font = FONT_BOLD,
						TextSize = 13,
						TextColor3 = C.ink,
						Size = UDim2.new(1, 0, 0, 18),
						AutomaticSize = Enum.AutomaticSize.None,
					}))
					local typeLabel = TYPE_LABELS[p.type] or p.type
					addTo(block, label(nil, "官方占位符 [" .. p.raw .. "]  ·  " .. typeLabel .. "  ·  " .. (p.required and "必填" or "可选"), {
						Font = FONT,
						TextSize = 11,
						TextColor3 = C.muted,
						Size = UDim2.new(1, 0, 0, 0),
						AutomaticSize = Enum.AutomaticSize.Y,
					}))
					addTo(block, label(nil, "默认值：" .. defaultLabel(p), {
						Font = FONT,
						TextSize = 11,
						TextColor3 = C.inkSoft,
						Size = UDim2.new(1, 0, 0, 0),
						AutomaticSize = Enum.AutomaticSize.Y,
					}))
					if p.defaultNote then
						addTo(block, label(nil, "⚠ " .. p.defaultNote, {
							Font = FONT,
							TextSize = 11,
							TextColor3 = C.warn,
							Size = UDim2.new(1, 0, 0, 0),
							AutomaticSize = Enum.AutomaticSize.Y,
						}))
					end
					if p.type == "number" or p.type == "range" then
						local rangeText = "官方文档暂未提供"
						if p.min ~= nil and p.max ~= nil then
							rangeText = formatNumber(p.min) .. " 至 " .. formatNumber(p.max)
						end
						addTo(block, label(nil, "范围：" .. rangeText, {
							Font = FONT,
							TextSize = 11,
							TextColor3 = C.inkSoft,
							Size = UDim2.new(1, 0, 0, 0),
							AutomaticSize = Enum.AutomaticSize.Y,
						}))
					elseif p.type == "enum" or p.type == "stateType" or p.type == "multi" or p.type == "player" then
						local opts = optionList(p)
						if #opts > 0 then
							addTo(block, label(nil, "可选值：" .. table.concat(opts, "、"), {
								Font = FONT,
								TextSize = 11,
								TextColor3 = C.inkSoft,
								Size = UDim2.new(1, 0, 0, 0),
								AutomaticSize = Enum.AutomaticSize.Y,
							}))
						elseif p.type == "player" or p.type == "multi" then
							addTo(block, label(nil, "可选值：官方玩家选择器（all、others、me、@username 等）或在线玩家；多条可用逗号分隔。", {
								Font = FONT,
								TextSize = 11,
								TextColor3 = C.inkSoft,
								Size = UDim2.new(1, 0, 0, 0),
								AutomaticSize = Enum.AutomaticSize.Y,
							}))
						end
					end
					local sep = new("Frame", {
						BackgroundColor3 = C.lineSoft,
						BorderSizePixel = 0,
						Size = UDim2.new(1, 0, 0, 1),
					})
					addTo(block, sep)
					addTo(paramsSection, block)
				end
			end

			local examples = addSection(view.detailScroll, "使用示例")
			if #cmd.examples > 0 then
				for _, example in ipairs(cmd.examples) do
					addCodeBlock(examples, example, 12)
				end
				addText(examples, "以上为官方文档中出现的示例。", {
					TextSize = 11,
					TextColor3 = C.muted,
					Size = UDim2.new(1, 0, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
				})
			else
				addText(examples, "官方文档暂未提供", {
					TextSize = 13,
					TextColor3 = C.muted,
					Size = UDim2.new(1, 0, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
				})
			end

			local limits = addSection(view.detailScroll, "使用限制")
			if #cmd.limits > 0 then
				for _, item in ipairs(cmd.limits) do
					addText(limits, "·  " .. item, {
						TextSize = 12,
						TextColor3 = C.inkSoft,
						Size = UDim2.new(1, 0, 0, 0),
						AutomaticSize = Enum.AutomaticSize.Y,
					})
				end
			else
				addText(limits, "官方文档暂未提供", {
					TextSize = 13,
					TextColor3 = C.muted,
					Size = UDim2.new(1, 0, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
				})
			end

			local notes = addSection(view.detailScroll, "注意事项")
			if #cmd.notes > 0 then
				for _, note in ipairs(cmd.notes) do
					addText(notes, "[" .. tostring(note.source or "官方源码") .. "]  " .. tostring(note.text or ""), {
						TextSize = 11,
						TextColor3 = C.inkSoft,
						Size = UDim2.new(1, 0, 0, 0),
						AutomaticSize = Enum.AutomaticSize.Y,
					})
				end
			else
				addText(notes, "官方文档暂未提供", {
					TextSize = 13,
					TextColor3 = C.muted,
					Size = UDim2.new(1, 0, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
				})
			end

			local source = addSection(view.detailScroll, "官方文档来源")
			addText(source, "Infinite Yield 官方文档 · 版本 " .. tostring(DATA.meta.version or "6.5") .. " · 文档更新 " .. tostring(DATA.meta.docUpdatedAt or "未提供"), {
				TextSize = 11,
				TextColor3 = C.muted,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
			})
			local linkRow = new("Frame", {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 0, 34),
			})
			makeButton(linkRow, "官方文档 · 复制链接", "secondary", function()
				copyText(DATA.meta.docUrl or DOCS.meta.documentationUrl)
			end, {
				Position = UDim2.new(0, 0, 0, 0),
				Size = UDim2.new(0.49, 0, 0, 32),
				TextSize = 11,
			})
			makeButton(linkRow, "官方源码 · 复制链接", "ghost", function()
				copyText(DATA.meta.sourceUrl or DOCS.meta.sourceUrl)
			end, {
				Position = UDim2.new(0.51, 0, 0, 0),
				Size = UDim2.new(0.49, 0, 0, 32),
				TextSize = 11,
			})
			addTo(source, linkRow)
			addText(source, "详细介绍优先取自官方文档与官方指令源码；官方来源中没有的内容会显示「官方文档暂未提供」。", {
				TextSize = 11,
				TextColor3 = C.muted,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
			})
			view.detailScroll.CanvasPosition = Vector2.new(0, 0)
			updateDetailActions()
		end

		local function flashDetail()
			if view.detailFlash then
				pcall(function() view.detailFlash:Destroy() end)
				view.detailFlash = nil
			end
			local flash = new("Frame", {
				BackgroundColor3 = C.bg,
				BackgroundTransparency = 0.78,
				BorderSizePixel = 0,
				Position = UDim2.new(0, 0, 0, 0),
				Size = UDim2.new(1, 0, 1, 0),
				ZIndex = 60,
				Active = false,
			}, view.detailPane)
			view.detailFlash = flash
			tween(flash, 0.2, { BackgroundTransparency = 1 })
			task.delay(0.24, function()
				if view.detailFlash == flash then view.detailFlash = nil end
				pcall(function() flash:Destroy() end)
			end)
		end

		selectCommand = function(cmd)
			if not cmd then return end
			state.selectedId = cmd.id
			state.mobileView = "detail"
			view.detailScroll.CanvasPosition = Vector2.new(0, 0)
			renderDetail(cmd)
			updateListRows()
			updatePageVisibility()
			if state.compact then
				view.detailPane.Position = UDim2.new(0, 26, 0, 0)
				tween(view.detailPane, 0.18, { Position = UDim2.new(0, 0, 0, 0) })
			else
				flashDetail()
			end
		end

		local function ensureCommandParams(cmd)
			local saved = state.params[cmd.id]
			if type(saved) ~= "table" then
				saved = { values = {}, touched = {} }
				state.params[cmd.id] = saved
			end
			saved.values = type(saved.values) == "table" and saved.values or {}
			saved.touched = type(saved.touched) == "table" and saved.touched or {}
			for i, p in ipairs(cmd.params) do
				local value = saved.values[i]
				if value == nil then value = saved.values[tostring(i)] end
				if value == nil then
					if p.default ~= nil then
						value = tostring(p.default)
					elseif p.type == "boolean" then
						value = "false"
					else
						value = ""
					end
				end
				saved.values[i] = tostring(value)
				if saved.touched[i] == nil then
					saved.touched[i] = saved.touched[tostring(i)] == true or false
				end
				saved.values[tostring(i)] = nil
				saved.touched[tostring(i)] = nil
			end
			return saved
		end

		local function validateParamValue(p, value)
			if value == "" then return nil end
			if p.type == "vector3" then
				local parts = {}
				for token in string.gmatch(value, "%S+") do parts[#parts + 1] = token end
				if #parts ~= 3 then return "坐标需要填写 X Y Z 三个数字。" end
				for _, token in ipairs(parts) do
					if not tonumber(token) then return "坐标需要填写三个有效数字。" end
				end
				return nil
			end
			if not p.allowSpaces and value:find("%s") then
				return "该参数以空格分隔，不能包含空白。"
			end
			if p.type == "number" or p.type == "range" then
				local n = tonumber(value)
				if not n then return "请输入有效数字。" end
				if p.min ~= nil and n < p.min then
					return "数值不能小于 " .. formatNumber(p.min) .. "。"
				end
				if p.max ~= nil and n > p.max then
					return "数值不能大于 " .. formatNumber(p.max) .. "。"
				end
			elseif p.type == "boolean" then
				if value ~= "true" and value ~= "false" then
					return "只能选择开启或关闭。"
				end
			elseif p.type == "enum" or p.type == "stateType" then
				local options = optionList(p)
				if #options > 0 then
					local valid = false
					for _, item in ipairs(options) do
						if item == value then valid = true break end
					end
					if not valid then return "请选择官方列出的可选值。" end
				end
			elseif p.type == "color" then
				local hex = tostring(value):gsub("#", "")
				if #hex ~= 6 or not hex:match("^%x+$") then
					return "请输入 6 位十六进制颜色，例如 #2A2925。"
				end
			end
			return nil
		end

		local function validateCommandParams(cmd)
			local st = ensureCommandParams(cmd)
			local errors = {}
			local args = {}
			local firstEmpty
			local names = paramNameMap(cmd.params)
			for i, p in ipairs(cmd.params) do
				local value = tostring(st.values[i] or "")
				if value == "" then
					if p.required then
						errors[i] = "必填参数，请填写。"
					end
					if not firstEmpty then firstEmpty = i end
				else
					local valueError = validateParamValue(p, value)
					if valueError then errors[i] = valueError end
					if firstEmpty and st.touched[i] and not errors[i] then
						errors[i] = "需要先填写参数「" .. tostring(names[firstEmpty]) .. "」。"
					end
					if not firstEmpty then
						args[#args + 1] = value
					end
				end
			end
			return args, errors
		end

		local function buildCommandString(cmd, args, withPrefix)
			local text = cmd.name
			if #args > 0 then
				text = text .. " " .. table.concat(args, " ")
			end
			if withPrefix then
				local pfx = prefix ~= nil and tostring(prefix) or ";"
				text = pfx .. text
			end
			return text
		end

		local function fitParamFooter()
			local paneW = view.paramPane.AbsoluteSize.X
			local paneH = view.paramPane.AbsoluteSize.Y
			if paneW <= 0 then paneW = state.win.w end
			if paneH <= 0 then paneH = state.win.h - state.headerH end
			if paneW <= 0 or paneH <= 0 then return end
			local compact = state.compact
			local headerH = view.paramTop or (compact and 86 or 104)
			local side
			local contentW
			if compact then
				side = 16
				contentW = math.max(200, paneW - side * 2)
			else
				side = math.max(24, math.floor((paneW - 1080) / 2))
				contentW = math.max(260, paneW - side * 2)
			end
			-- On short but wide mobile windows (usually landscape), the preview
			-- stays beside the form. Narrow portrait windows stack it under a
			-- compact form so the preview/action card remains reachable.
			local sideCard = (not compact) or (paneW >= 560)
			local previewW
			if compact and not sideCard then
				previewW = math.max(220, paneW - 16)
			elseif compact then
				previewW = clamp(math.floor(contentW * 0.34), 220, 300)
			else
				previewW = clamp(math.floor(contentW * 0.32), 280, 360)
			end
			local padX = compact and 12 or 16
			local inner = math.max(120, previewW - padX * 2)
			local bounds = TextService:GetTextSize(view.previewLabel.Text, 12, FONT_MONO, Vector2.new(math.max(80, inner - 24), 10000))
			local sideCompact = compact and sideCard
			local previewH = clamp(
				math.ceil((bounds and bounds.Y or 20) + 16),
				sideCompact and 30 or (compact and 36 or 40),
				sideCompact and 56 or (compact and 88 or 140)
			)
			local padTop = sideCompact and 8 or (compact and 10 or 14)
			local captionGap = sideCompact and 6 or 8
			local lineGap = sideCompact and 8 or 12
			local executeH = sideCompact and 36 or (compact and 40 or 42)
			local copyGap = sideCompact and 6 or 8
			local copyH = sideCompact and 18 or (compact and 22 or 24)
			local bottomPad = sideCompact and 8 or (compact and 10 or 12)
			local captionY = padTop
			local previewY = captionY + 16 + captionGap
			local lineY = previewY + previewH + lineGap
			local executeY = lineY + lineGap
			local copyY = executeY + executeH + copyGap
			local footerH = copyY + copyH + bottomPad
			view.paramFooterH = footerH
			view.previewCaption.Position = UDim2.new(0, padX, 0, captionY)
			view.previewCaption.Size = UDim2.new(1, -padX * 2, 0, 16)
			view.previewBg.Position = UDim2.new(0, padX, 0, previewY)
			view.previewBg.Size = UDim2.new(1, -padX * 2, 0, previewH)
			view.previewBg.ClipsDescendants = true
			view.previewLabel.Position = UDim2.new(0, 0, 0, 0)
			view.previewLabel.Size = UDim2.new(1, 0, 0, math.max(18, previewH - 16))
			view.previewLabel.AutomaticSize = Enum.AutomaticSize.None
			view.previewLine.Position = UDim2.new(0, padX, 0, lineY)
			view.previewLine.Size = UDim2.new(1, -padX * 2, 0, 1)
			view.paramExecuteButton.Position = UDim2.new(0, padX, 0, executeY)
			view.paramExecuteButton.Size = UDim2.new(1, -padX * 2, 0, executeH)
			view.paramExecuteButton.TextSize = compact and 13 or 14
			local halfW = math.floor((inner - 8) / 2)
			view.copyButton.Position = UDim2.new(0, padX, 0, copyY)
			view.copyButton.Size = UDim2.new(0, halfW, 0, copyH)
			view.copyButton.TextSize = 11
			view.resetButton.Position = UDim2.new(0, padX + halfW + 8, 0, copyY)
			view.resetButton.Size = UDim2.new(0, halfW, 0, copyH)
			view.resetButton.TextSize = 11
			view.previewHint.Visible = false
			for _, child in ipairs(view.paramScroll:GetChildren()) do
				if child:IsA("UIPadding") then
					child.PaddingLeft = UDim.new(0, (compact and not sideCard) and 16 or 0)
					child.PaddingRight = UDim.new(0, compact and (sideCard and 12 or 16) or 24)
					child.PaddingTop = UDim.new(0, 4)
					child.PaddingBottom = UDim.new(0, 20)
				end
			end
			if compact and not sideCard then
				view.paramScroll.Position = UDim2.new(0, 0, 0, headerH)
				view.paramScroll.Size = UDim2.new(0, paneW, 0, math.max(60, paneH - headerH - footerH - 16))
				view.paramFooter.Position = UDim2.new(0, 8, 0, paneH - footerH - 8)
				view.paramFooter.Size = UDim2.new(0, paneW - 16, 0, footerH)
			else
				local gap = compact and 20 or 32
				local leftW = math.max(140, contentW - previewW - gap)
				view.paramScroll.Position = UDim2.new(0, side, 0, headerH)
				view.paramScroll.Size = UDim2.new(0, leftW, 0, math.max(60, paneH - headerH))
				view.paramFooter.Position = UDim2.new(0, paneW - side - previewW, 0, headerH)
				view.paramFooter.Size = UDim2.new(0, previewW, 0, footerH)
			end
		end

		updateParamPreview = function()
			local cmd = byId[view.paramCommandId or ""]
			if not cmd then return end
			local st = ensureCommandParams(cmd)
			local args, errors = validateCommandParams(cmd)
			view.previewLabel.Text = buildCommandString(cmd, args, true)
			for i in pairs(cmd.params) do
				local err = view.paramErrorLabels[i]
				if err then
					if errors[i] then
						err.Text = errors[i]
						err.Visible = true
					else
						err.Visible = false
					end
				end
			end
			fitParamFooter()
			return errors
		end

		local function setParamValue(cmd, index, value, touched)
			local st = ensureCommandParams(cmd)
			st.values[index] = value
			if touched then st.touched[index] = true end
			savePrefs()
			updateParamPreview()
		end

		local function decorateInput(box)
			local s = stroke(box, C.line, 1, 0)
			box.Focused:Connect(function()
				s.Color = C.accent
				s.Transparency = 0.72
				box.BackgroundColor3 = C.white
			end)
			box.FocusLost:Connect(function()
				s.Color = C.line
				s.Transparency = 1
				box.BackgroundColor3 = C.field
			end)
			return box
		end

		local selectorCache = nil
		local function getOfficialSelectorOptions()
			if selectorCache then return selectorCache end
			local out = {}
			local seen = {}
			for _, section in ipairs(DOCS.sections or {}) do
				if section.id == "player-selectors" then
					for _, item in ipairs(section.items or {}) do
						local key = tostring(item.key or "")
						local variants = {}
						if key:find(" / ", 1, true) then
							for part in string.gmatch(key, "[^/]+") do
								variants[#variants + 1] = trim(part)
							end
						else
							variants[1] = key
						end
						for _, value in ipairs(variants) do
							if value ~= "" and not value:find("[%[@#]") and not seen[value] then
								seen[value] = true
								out[#out + 1] = { value = value, label = value, hint = tostring(item.text or "") }
							end
						end
					end
				end
			end
			selectorCache = out
			return out
		end

		local function collectPartNames()
			local seen, out = {}, {}
			pcall(function()
				local scanned = 0
				for _, item in ipairs(workspace:GetDescendants()) do
					scanned += 1
					if scanned > 1500 then break end
					if item:IsA("BasePart") then
						local n = item.Name
						if n ~= "" and not seen[n] then
							seen[n] = true
							out[#out + 1] = { value = n, label = n, hint = "workspace 部件" }
						end
					end
				end
			end)
			table.sort(out, function(a, b) return lower(a.value) < lower(b.value) end)
			return out
		end

		local function collectClassNames()
			local seen, out = {}, {}
			pcall(function()
				local scanned = 0
				for _, item in ipairs(workspace:GetDescendants()) do
					scanned += 1
					if scanned > 1500 then break end
					local n = item.ClassName
					if n and not seen[n] then
						seen[n] = true
						out[#out + 1] = { value = n, label = n, hint = "workspace 类名" }
					end
				end
			end)
			table.sort(out, function(a, b) return lower(a.value) < lower(b.value) end)
			return out
		end

		local function collectTeamNames()
			local out = {}
			pcall(function()
				for _, team in ipairs(Teams:GetTeams()) do
					out[#out + 1] = { value = tostring(team.Name), label = tostring(team.Name), hint = "当前游戏队伍" }
				end
			end)
			return out
		end

		local function collectWaypointNames()
			local seen, out = {}, {}
			local function consume(list)
				if type(list) ~= "table" then return end
				for _, entry in ipairs(list) do
					if type(entry) == "table" and entry.NAME and not seen[entry.NAME] then
						seen[entry.NAME] = true
						out[#out + 1] = { value = tostring(entry.NAME), label = tostring(entry.NAME), hint = "已保存路径点" }
					end
				end
			end
			pcall(function() consume(WayPoints) end)
			pcall(function() consume(pWayPoints) end)
			pcall(function() consume(AllWaypoints) end)
			return out
		end

		local function collectPlayerOptions(multiName)
			local out, seen = {}, {}
			local ok, players = pcall(function() return Players:GetPlayers() end)
			if ok and players then
				for _, player in ipairs(players) do
					local name = tostring(player.Name)
					if not seen[name] then
						seen[name] = true
						out[#out + 1] = {
							value = name,
							label = name,
							hint = player == LocalPlayer and "在线玩家 · 你" or "在线玩家",
						}
					end
				end
			end
			for _, item in ipairs(getOfficialSelectorOptions()) do
				if not seen[item.value] then
					seen[item.value] = true
					out[#out + 1] = item
				end
			end
			return out
		end

		local function buildPickerOptions(p)
			local options, allowCustom, multi, hint = {}, false, false, ""
			if p.type == "player" or p.type == "multi" then
				options = collectPlayerOptions()
				multi = p.type == "multi"
				allowCustom = true
				hint = "在线玩家或官方选择器。"
			elseif p.type == "part" then
				options = collectPartNames()
				allowCustom = true
				hint = "当前 workspace 部件。"
			elseif p.type == "class" then
				options = collectClassNames()
				allowCustom = true
				hint = "当前 workspace 类名。"
			elseif p.type == "team" then
				options = collectTeamNames()
				hint = "只接受当前游戏中的队伍。"
			elseif p.type == "waypoint" then
				options = collectWaypointNames()
				allowCustom = true
				hint = "已保存路径点。"
			elseif p.type == "command" then
				for _, cmd in ipairs(commands) do
					options[#options + 1] = { value = cmd.name, label = cmd.name, hint = cmd.zh }
				end
				hint = "官方指令名。"
			elseif p.type == "enum" or p.type == "stateType" then
				for _, item in ipairs(optionList(p)) do
					options[#options + 1] = { value = tostring(item), label = tostring(item), hint = "" }
				end
				hint = p.type == "stateType" and "HumanoidStateType 枚举值。" or "官方实现接受的可选值。"
			elseif p.type == "boolean" then
				options = {
					{ value = "false", label = "关闭", hint = "" },
					{ value = "true", label = "开启", hint = "" },
				}
				hint = "开关参数。"
			else
				hint = "请选择。"
			end
			return options, allowCustom, multi, hint
		end

		local function attachTriggerText(trigger, placeholder)
			trigger.Font = FONT
			trigger.TextSize = 13
			pad(trigger, 0, 34, 0, 14)
			trigger.TextXAlignment = Enum.TextXAlignment.Left
			trigger.TextTruncate = Enum.TextTruncate.AtEnd
			local suffix = new("TextLabel", {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -12, 0.5, 0),
				Size = UDim2.new(0, 16, 0, 18),
				Text = "▾",
				TextSize = 14,
				Font = FONT,
				TextColor3 = C.muted,
				TextXAlignment = Enum.TextXAlignment.Right,
				ZIndex = 4,
			}, trigger)
			local function refresh(value)
				if value == nil or value == "" then
					trigger.Text = placeholder or "请选择"
					trigger.TextColor3 = C.muted
				else
					trigger.Text = tostring(value)
					trigger.TextColor3 = C.ink
				end
			end
			refresh(nil)
			return refresh
		end

		local function paramChoiceControl(card, cmd, p, i, value, names)
			local options, allowCustom, multi, hint = buildPickerOptions(p)
			local placeholder = multi and "选择玩家（可多选）" or "请选择"
			local trigger
			local refresh
			local displayByValue = {}
			if p.type == "boolean" then
				displayByValue["false"] = "关闭"
				displayByValue["true"] = "开启"
			end
			trigger = makeButton(nil, "", "secondary", function()
				local st = ensureCommandParams(cmd)
				openPicker({
					title = names[i],
					hint = hint,
					options = options,
					allowCustom = allowCustom,
					multi = multi,
					anchor = trigger,
					current = st.values[i],
					onSelect = function(selected)
						setParamValue(cmd, i, selected, true)
						refresh(displayByValue[selected] or selected)
					end,
				})
			end, {
				Size = UDim2.new(1, 0, 0, 42),
			})
			refresh = attachTriggerText(trigger, placeholder)
			if value == nil or value == "" then
				refresh(nil)
			else
				refresh(displayByValue[value] or value)
			end
			addTo(card, trigger)
			return trigger
		end

		local function paramBooleanControl(card, cmd, p, i, value)
			local state = ensureCommandParams(cmd)
			local on = state.values[i] == "true"
			local row = new("Frame", {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 0, 34),
			})
			local switch = new("TextButton", {
				BackgroundTransparency = 0,
				BackgroundColor3 = on and C.accent or C.line,
				BorderSizePixel = 0,
				AutoButtonColor = false,
				Text = "",
				Size = UDim2.new(0, 50, 0, 28),
				Position = UDim2.new(0, 0, 0, 3),
				ZIndex = 3,
			}, row)
			corner(switch, 14)
			local knob = new("Frame", {
				BackgroundColor3 = C.white,
				BorderSizePixel = 0,
				Size = UDim2.new(0, 22, 0, 22),
				Position = on and UDim2.new(0, 25, 0, 3) or UDim2.new(0, 3, 0, 3),
				ZIndex = 4,
			}, switch)
			corner(knob, 11)
			local stateLabel = new("TextLabel", {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Position = UDim2.new(0, 62, 0, 4),
				Size = UDim2.new(1, -62, 0, 26),
				Text = on and "开启" or "关闭",
				Font = FONT_BOLD,
				TextSize = 13,
				TextColor3 = on and C.accentDark or C.muted,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Center,
				ZIndex = 3,
			}, row)
			switch.MouseButton1Click:Connect(function()
				on = not on
				switch.BackgroundColor3 = on and C.accent or C.line
				stateLabel.Text = on and "开启" or "关闭"
				stateLabel.TextColor3 = on and C.accentDark or C.muted
				tween(knob, 0.14, { Position = on and UDim2.new(0, 25, 0, 3) or UDim2.new(0, 3, 0, 3) })
				setParamValue(cmd, i, on and "true" or "false", true)
			end)
			addTo(card, row)
		end

		local function paramVectorControl(card, cmd, p, i, value)
			local st = ensureCommandParams(cmd)
			local parts = { "", "", "" }
			local n = 0
			for token in string.gmatch(value or "", "%S+") do
				n += 1
				if n <= 3 then parts[n] = token end
			end
			local row = new("Frame", {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 0, 42),
			})
			for axis = 1, 3 do
				local box = makeInput(row, {
					Text = parts[axis],
					PlaceholderText = ({ "X", "Y", "Z" })[axis],
					Position = UDim2.new((axis - 1) * 0.34, 0, 0, 0),
					Size = UDim2.new(0.32, 0, 0, 42),
				})
				decorateInput(box)
				box:GetPropertyChangedSignal("Text"):Connect(function()
					parts[axis] = box.Text
					local joined = table.concat(parts, " ")
					if parts[1] == "" and parts[2] == "" and parts[3] == "" then joined = "" end
					setParamValue(cmd, i, joined, true)
				end)
			end
			addTo(card, row)
		end

		local function paramRangeControl(card, cmd, p, i, value)
			local st = ensureCommandParams(cmd)
			local min = p.min or 0
			local max = p.max or (min + 10)
			if max <= min then max = min + 1 end
			local current = tonumber(value) or min
			local guard = false
			local row = new("Frame", {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 0, 42),
			})
			local area = new("Frame", {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Position = UDim2.new(0, 0, 0, 0),
				Size = UDim2.new(1, -88, 0, 42),
			}, row)
			local track = new("Frame", {
				BackgroundColor3 = C.line,
				BorderSizePixel = 0,
				Position = UDim2.new(0, 0, 0, 17),
				Size = UDim2.new(1, 0, 0, 8),
				ZIndex = 2,
			}, area)
			corner(track, 4)
			local fill = new("Frame", {
				BackgroundColor3 = C.accent,
				BorderSizePixel = 0,
				Size = UDim2.new(0, 0, 1, 0),
				ZIndex = 3,
			}, track)
			corner(fill, 4)
			local thumb = new("Frame", {
				BackgroundColor3 = C.white,
				BorderSizePixel = 0,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Size = UDim2.new(0, 22, 0, 22),
				Position = UDim2.new(0, 0, 0.5, 0),
				ZIndex = 4,
			}, track)
			corner(thumb, 11)
			stroke(thumb, C.accent, 0.35, 1)
			local tap = new("TextButton", {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				AutoButtonColor = false,
				Text = "",
				Position = UDim2.new(0, 0, 0, 0),
				Size = UDim2.new(1, 0, 1, 0),
				ZIndex = 6,
			}, area)
			local box = makeInput(row, {
				Text = value,
				PlaceholderText = formatNumber(min) .. "–" .. formatNumber(max),
				Position = UDim2.new(1, -78, 0, 0),
				Size = UDim2.new(0, 78, 0, 42),
			})
			decorateInput(box)
			local function paint(n)
				local frac = clamp((n - min) / (max - min), 0, 1)
				fill.Size = UDim2.new(frac, 0, 1, 0)
				thumb.Position = UDim2.new(frac, 0, 0.5, 0)
			end
			local function setFromSlider(n)
				n = clamp(n, min, max)
				n = math.floor(n * 100 + 0.5) / 100
				local v = formatNumber(n, 2)
				guard = true
				box.Text = v
				guard = false
				paint(n)
				setParamValue(cmd, i, v, true)
			end
			box:GetPropertyChangedSignal("Text"):Connect(function()
				if guard then return end
				local raw = box.Text
				local n = tonumber(raw)
				if n then paint(clamp(n, min, max)) end
				setParamValue(cmd, i, raw, true)
			end)
			tap.InputBegan:Connect(function(input)
				local inputTypes = { Enum.UserInputType.MouseButton1, Enum.UserInputType.Touch }
				if not table.find(inputTypes, input.UserInputType) then return end
				local function apply()
					local width = area.AbsoluteSize.X
					if width <= 0 then return end
					local frac = clamp((input.Position.X - area.AbsolutePosition.X) / width, 0, 1)
					setFromSlider(min + frac * (max - min))
				end
				apply()
				input.Changed:Connect(function()
					if input.UserInputState == Enum.UserInputState.End then return end
					apply()
				end)
			end)
			paint(current)
			addTo(card, row)
		end

		local function paramColorControl(card, cmd, p, i, value)
			local row = new("Frame", {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 0, 42),
			})
			local swatch = new("Frame", {
				BackgroundColor3 = C.surfaceAlt,
				BorderSizePixel = 0,
				Position = UDim2.new(1, -50, 0, 0),
				Size = UDim2.new(0, 50, 0, 42),
				ZIndex = 3,
			}, row)
			corner(swatch, 10)
			stroke(swatch, C.line, 0.15, 1)
			local box = makeInput(row, {
				Text = value,
				PlaceholderText = "#2A2925",
				Position = UDim2.new(0, 0, 0, 0),
				Size = UDim2.new(1, -60, 0, 42),
			})
			decorateInput(box)
			local function paintColor(raw)
				local hex = tostring(raw or ""):gsub("#", "")
				if #hex == 6 and hex:match("^%x+$") then
					local ok, c = pcall(function() return Color3.fromHex(hex) end)
					if ok then swatch.BackgroundColor3 = c end
				end
			end
			paintColor(value)
			box:GetPropertyChangedSignal("Text"):Connect(function()
				paintColor(box.Text)
				setParamValue(cmd, i, box.Text, true)
			end)
			addTo(card, row)
		end

		local function paramTextControl(card, cmd, p, i, value, name)
			local box = makeInput(nil, {
				Text = value or "",
				PlaceholderText = p.type == "number" and "输入数字" or ("输入 " .. tostring(name)),
				Size = UDim2.new(1, 0, 0, 42),
			})
			decorateInput(box)
			box:GetPropertyChangedSignal("Text"):Connect(function()
				setParamValue(cmd, i, box.Text, true)
			end)
			addTo(card, box)
			return box
		end

		local function makeErrorLabel(card)
			local err = label(nil, "", {
				Font = FONT,
				TextSize = 11,
				TextColor3 = C.bad,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				Visible = false,
			})
			return err
		end

		local function renderParamCard(cmd, p, index, name, st)
			local card = new("Frame", {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				LayoutOrder = index,
				ZIndex = 2,
			})
			pad(card, 2, 0, 18, 0)
			listLayout(card, 7, false)

			local titleRow = new("Frame", {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 0, 22),
			})
			new("TextLabel", {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Position = UDim2.new(0, 0, 0, 0),
				Size = UDim2.new(1, -74, 0, 22),
				Text = name,
				Font = FONT_BOLD,
				TextSize = 15,
				TextColor3 = C.ink,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Center,
				TextTruncate = Enum.TextTruncate.AtEnd,
			}, titleRow)
			new("TextLabel", {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, 0, 0, 0),
				Size = UDim2.new(0, 66, 0, 22),
				Text = p.required and "必填" or "可选",
				Font = FONT,
				TextSize = 11,
				TextColor3 = p.required and C.bad or C.muted,
				TextXAlignment = Enum.TextXAlignment.Right,
				TextYAlignment = Enum.TextYAlignment.Center,
			}, titleRow)
			addTo(card, titleRow)

			local metaParts = {
				"官方占位符 [" .. p.raw .. "]",
				TYPE_LABELS[p.type] or tostring(p.type),
				"默认值 " .. defaultLabel(p),
			}
			if p.type == "number" or p.type == "range" then
				if p.min ~= nil and p.max ~= nil then
					metaParts[#metaParts + 1] = "范围 " .. formatNumber(p.min) .. " – " .. formatNumber(p.max)
				else
					metaParts[#metaParts + 1] = "范围：官方文档暂未提供"
				end
			elseif p.type == "enum" or p.type == "stateType" then
				local options = optionList(p)
				if #options > 0 then
					if #options <= 8 then
						metaParts[#metaParts + 1] = "可选值 " .. table.concat(options, " / ")
					else
						metaParts[#metaParts + 1] = (#options .. " 个可选值")
					end
				end
			end
			local meta = label(nil, table.concat(metaParts, "  ·  "), {
				Font = FONT,
				TextSize = 11,
				TextColor3 = C.muted,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				ZIndex = 3,
			})
			addTo(card, meta)

			local value = tostring(st.values[index] or "")
			local ptype = p.type
			if ptype == "range" then
				paramRangeControl(card, cmd, p, index, value)
			elseif ptype == "vector3" then
				paramVectorControl(card, cmd, p, index, value)
			elseif ptype == "boolean" or ptype == "enum" or ptype == "stateType" or ptype == "player" or ptype == "multi"
				or ptype == "part" or ptype == "class" or ptype == "team" or ptype == "waypoint" or ptype == "command" then
				paramChoiceControl(card, cmd, p, index, value, { [index] = name })
			elseif ptype == "color" then
				paramColorControl(card, cmd, p, index, value)
			else
				paramTextControl(card, cmd, p, index, value, name)
			end

			local errorLabel = makeErrorLabel(card)
			addTo(card, errorLabel)
			view.paramErrorLabels[index] = errorLabel
			addTo(card, new("Frame", {
				BackgroundColor3 = C.lineSoft,
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 0, 1),
			}))
			addTo(view.paramScroll, card)
		end

		renderParamsPage = function()
			local cmd = byId[state.selectedId or ""]
			if not cmd then return end
			view.paramCommandId = cmd.id
			clearScrollContent(view.paramScroll)
			view.paramErrorLabels = {}
			view.paramControlLayouts = {}
			local st = ensureCommandParams(cmd)
			local names = paramNameMap(cmd.params)
			for index, p in ipairs(cmd.params) do
				renderParamCard(cmd, p, index, names[index], st)
			end

			addText(view.paramScroll, "官方文档暂未提供逐参数说明；控件中的默认值、范围和可选值来自官方说明或官方实现。参数顺序与官方语法一致，留空的可选参数不会写入指令。", {
				Font = FONT,
				TextSize = 11,
				TextColor3 = C.muted,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
			})

			updateParamPreview()
		end

		openParams = function(cmd)
			cmd = cmd or byId[state.selectedId or ""]
			if not cmd or #cmd.params == 0 then return end
			state.selectedId = cmd.id
			state.detailScroll = view.detailScroll.CanvasPosition.Y
			state.page = "params"
			view.paramCommandId = cmd.id
			ensureCommandParams(cmd)
			updatePageVisibility()
			renderParamsPage()
			layoutParams()
			view.paramScroll.CanvasPosition = Vector2.new(0, 0)
			view.paramPane.Position = UDim2.new(0, 24, 0, 0)
			tween(view.paramPane, 0.18, { Position = UDim2.new(0, 0, 0, 0) })
		end

		closeParams = function()
			if state.page ~= "params" then return end
			state.page = "main"
			if state.compact then state.mobileView = "detail" end
			updatePageVisibility()
			if view.paramScroll then
				state.paramScroll = view.paramScroll.CanvasPosition.Y
			end
			view.mainPane.Position = UDim2.new(0, -24, 0, 0)
			tween(view.mainPane, 0.18, { Position = UDim2.new(0, 0, 0, 0) })
			task.defer(function()
				view.detailScroll.CanvasPosition = Vector2.new(0, state.detailScroll or 0)
			end)
		end

		--------------- Manual input palette (original command syntax) ---------------

		view.manualOverlay = new("Frame", {
			Name = "ManualInputOverlay",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.new(0, 0, 0, 0),
			Size = UDim2.new(1, 0, 1, 0),
			Visible = false,
			ZIndex = 300,
		}, root)
		view.manualBackdrop = new("TextButton", {
			BackgroundColor3 = C.overlay,
			BackgroundTransparency = 0.55,
			BorderSizePixel = 0,
			AutoButtonColor = false,
			Text = "",
			Active = true,
			Size = UDim2.new(1, 0, 1, 0),
			ZIndex = 300,
		}, view.manualOverlay)
		view.manualCard = new("Frame", {
			Name = "ManualCard",
			BackgroundColor3 = C.surface,
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			Active = true,
			Position = UDim2.new(0, 0, 0, 0),
			Size = UDim2.new(0, 640, 0, 480),
			ZIndex = 301,
		}, view.manualOverlay)
		corner(view.manualCard, 20)
		stroke(view.manualCard, C.line, 0.15, 1)
		view.manualTitle = new("TextLabel", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.new(0, 20, 0, 12),
			Size = UDim2.new(0, 260, 0, 28),
			Text = "直接输入指令",
			Font = FONT_BOLD,
			TextSize = 19,
			TextColor3 = C.ink,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 302,
		}, view.manualCard)
		view.manualClose = makeButton(view.manualCard, "取消", "ghost", nil, {
			Position = UDim2.new(1, -86, 0, 10),
			Size = UDim2.new(0, 68, 0, 34),
			TextSize = 12,
			ZIndex = 302,
		})
		view.manualInputRow = new("Frame", {
			BackgroundColor3 = C.field,
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			Position = UDim2.new(0, 16, 0, 50),
			Size = UDim2.new(1, -32, 0, 52),
			ZIndex = 302,
		}, view.manualCard)
		corner(view.manualInputRow, 14)
		view.manualInputStroke = stroke(view.manualInputRow, C.line, 1, 1)
		view.manualPrefixBadge = new("Frame", {
			BackgroundColor3 = C.surface,
			BorderSizePixel = 0,
			Position = UDim2.new(0, 7, 0, 8),
			Size = UDim2.new(0, 32, 0, 36),
			ZIndex = 303,
		}, view.manualInputRow)
		corner(view.manualPrefixBadge, 9)
		view.manualPrefix = new("TextLabel", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 1, 0),
			Text = ";",
			Font = FONT_MONO,
			TextSize = 14,
			TextColor3 = C.ink,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextYAlignment = Enum.TextYAlignment.Center,
			ZIndex = 304,
		}, view.manualPrefixBadge)
		view.manualInput = new("TextBox", {
			Name = "ManualInput",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ClearTextOnFocus = false,
			ClipsDescendants = true,
			Position = UDim2.new(0, 46, 0, 0),
			Size = UDim2.new(1, -124, 1, 0),
			Text = "",
			PlaceholderText = "输入原始指令或别名",
			PlaceholderColor3 = C.muted,
			TextColor3 = C.ink,
			Font = FONT,
			TextSize = 15,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
			ZIndex = 305,
		}, view.manualInputRow)
		view.manualRun = makeButton(view.manualInputRow, "执行", "primary", nil, {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -8, 0, 8),
			Size = UDim2.new(0, 64, 0, 36),
			TextSize = 12,
			ZIndex = 304,
		})
		view.manualHint = new("TextLabel", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.new(0, 20, 0, 108),
			Size = UDim2.new(1, -40, 0, 30),
			Text = "",
			TextWrapped = true,
			Font = FONT,
			TextSize = 11,
			TextColor3 = C.inkSoft,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			ClipsDescendants = true,
			ZIndex = 303,
		}, view.manualCard)
		view.manualTabFill = makeButton(view.manualCard, "补全", "soft", nil, {
			Position = UDim2.new(0, 18, 0, 142),
			Size = UDim2.new(0, 62, 0, 30),
			TextSize = 12,
			ZIndex = 302,
		})
		view.manualTabHistory = makeButton(view.manualCard, "输入历史", "quiet", nil, {
			Position = UDim2.new(0, 88, 0, 142),
			Size = UDim2.new(0, 82, 0, 30),
			TextSize = 12,
			ZIndex = 302,
		})
		view.manualTabHint = new("TextLabel", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -20, 0, 147),
			Size = UDim2.new(0, 240, 0, 20),
			Text = "Tab 补全 · 上下键历史",
			Font = FONT,
			TextSize = 10,
			TextColor3 = C.muted,
			TextXAlignment = Enum.TextXAlignment.Right,
			ZIndex = 302,
		}, view.manualCard)
		view.manualList = new("ScrollingFrame", {
			Name = "ManualList",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.new(0, 12, 0, 178),
			Size = UDim2.new(1, -24, 1, -210),
			CanvasSize = UDim2.new(0, 0, 0, 0),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			ScrollingEnabled = true,
			ScrollBarThickness = 4,
			ScrollBarImageColor3 = C.line,
			ElasticBehavior = Enum.ElasticBehavior.Never,
			ClipsDescendants = true,
			ZIndex = 302,
		}, view.manualCard)
		pad(view.manualList, 4, 4, 4, 4)
		listLayout(view.manualList, 4, false)
		view.manualRows = {}
		view.manualRowActions = {}
		view.manualRowParts = {}
		view.manualEmpty = new("TextLabel", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.new(0, 20, 0, 260),
			Size = UDim2.new(1, -40, 0, 36),
			Text = "",
			TextWrapped = true,
			Font = FONT,
			TextSize = 12,
			TextColor3 = C.muted,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextYAlignment = Enum.TextYAlignment.Center,
			Visible = false,
			ZIndex = 303,
		}, view.manualCard)
		view.manualFooter = new("TextLabel", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.new(0, 20, 1, -30),
			Size = UDim2.new(1, -40, 0, 18),
			Text = "浏览和补全不会执行指令；按 Enter 或「执行」后仍需确认。",
			Font = FONT,
			TextSize = 10,
			TextColor3 = C.muted,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
			ZIndex = 303,
		}, view.manualCard)
		view.manualSettingText = false
		view.manualHistoryIndex = 0
		view.manualDraft = ""
		view.manualSuggestions = {}

		local function manualRow(index)
			local row = view.manualRows[index]
			if row then return row end
			row = new("TextButton", {
				Name = "ManualSuggestion",
				BackgroundColor3 = C.surfaceAlt,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				AutoButtonColor = false,
				Text = "",
				Size = UDim2.new(1, -8, 0, 46),
				LayoutOrder = index,
				ZIndex = 302,
			}, view.manualList)
			corner(row, 10)
			local primary = new("TextLabel", {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Position = UDim2.new(0, 10, 0, 4),
				Size = UDim2.new(1, -20, 0, 20),
				Text = "",
				Font = FONT_MONO,
				TextSize = 13,
				TextColor3 = C.ink,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Center,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 303,
			}, row)
			local secondary = new("TextLabel", {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Position = UDim2.new(0, 10, 0, 23),
				Size = UDim2.new(1, -20, 0, 17),
				Text = "",
				Font = FONT,
				TextSize = 11,
				TextColor3 = C.muted,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Center,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 303,
			}, row)
			row.MouseEnter:Connect(function()
				row.BackgroundTransparency = 0
			end)
			row.MouseLeave:Connect(function()
				row.BackgroundTransparency = 1
			end)
			row.MouseButton1Click:Connect(function()
				local action = view.manualRowActions[index]
				if action then safeCall(action) end
			end)
			view.manualRows[index] = row
			view.manualRowParts[index] = { primary = primary, secondary = secondary }
			return row
		end

		local function ensureManualRows(count)
			for i = 1, count do
				if not view.manualRows[i] then manualRow(i) end
			end
		end

		local function currentPrefix()
			if prefix == nil then return ";" end
			return tostring(prefix)
		end

		local function manualClean(raw, keepTrailing)
			local pfx = currentPrefix()
			local text = tostring(raw or ""):gsub("^%s+", "")
			if pfx ~= "" and text:sub(1, #pfx) == pfx then
				text = text:sub(#pfx + 1):gsub("^%s+", "")
			end
			if not keepTrailing then text = trim(text) end
			return text
		end

		local function getManualHistory()
			local ok, value = pcall(function() return cmdHistory end)
			if ok and type(value) == "table" then return value end
			return {}
		end

		local function dispatchCommand(raw)
			local clean = trim(raw)
			if clean == "" then return end
			if not execCmd then
				showToast("执行不可用", "原生命令引擎尚未就绪。")
				return
			end
			local ok, err = pcall(execCmd, clean, Players.LocalPlayer, true)
			if not ok then
				showToast("执行失败", tostring(err))
				return
			end
			showToast("已提交执行", currentPrefix() .. clean, 3)
		end

		local function parseManualLoop(text)
			local body = text
			local loop = nil
			local count, rest = body:match("^(%d+)%^(.*)$")
			if count then
				loop = { count = count }
				body = rest
				local delayValue, after = body:match("^(%d+%.?%d*)%^(.*)$")
				if delayValue then
					loop.delay = delayValue
					body = after
				end
			else
				local restInf = body:match("^inf%^(.*)$")
				if restInf then
					loop = { count = "inf" }
					body = restInf
					local delayValue, after = body:match("^(%d+%.?%d*)%^(.*)$")
					if delayValue then
						loop.delay = delayValue
						body = after
					end
				end
			end
			return loop, body
		end

		local function manualCommandSuggestions(q, limit)
			local out = {}
			if q == "" then return out, 0 end
			local total = 0
			for _, cmd in ipairs(commands) do
				local score = 0
				local lname = lower(cmd.name)
				if lname == q then
					score = 1000
				elseif lname:sub(1, #q) == q then
					score = 900
				end
				for _, alias in ipairs(cmd.aliases) do
					local la = lower(alias)
					if la == q then
						score = math.max(score, 970)
					elseif la:sub(1, #q) == q then
						score = math.max(score, 860)
					end
				end
				if lower(cmd.zh):sub(1, #q) == q then
					score = math.max(score, 710)
				end
				if score == 0 and cmd._q:find(q, 1, true) then
					score = 260
				end
				if score > 0 then
					total += 1
					out[#out + 1] = { cmd = cmd, score = score }
				end
			end
			table.sort(out, function(a, b)
				if a.score ~= b.score then return a.score > b.score end
				return a.cmd.order < b.cmd.order
			end)
			local limited = {}
			for i = 1, math.min(#out, limit or 10) do
				limited[i] = { kind = "command", cmd = out[i].cmd, score = out[i].score }
			end
			return limited, total
		end

		local function manualArgCandidates(p)
			local out = {}
			local options = {}
			if p.type == "boolean" then
				options = {
					{ value = "true", hint = "开启" },
					{ value = "false", hint = "关闭" },
				}
			elseif p.type == "enum" or p.type == "stateType" then
				for _, item in ipairs(optionList(p)) do
					options[#options + 1] = { value = item, hint = "官方可选值" }
				end
			elseif p.type == "player" or p.type == "multi" then
				options = collectPlayerOptions()
			elseif p.type == "command" then
				for _, cmd in ipairs(commands) do
					options[#options + 1] = { value = cmd.name, hint = cmd.zh }
				end
			elseif p.type == "team" then
				options = collectTeamNames()
			elseif p.type == "waypoint" then
				options = collectWaypointNames()
			elseif (p.type == "number" or p.type == "range") and p.default then
				options[1] = { value = tostring(p.default), hint = "官方默认值" }
			end
			if #options == 0 then return out end
			return options
		end

		local function manualAnalyze(raw)
			local text = manualClean(raw, true)
			local clean = trim(text)
			local result = { hint = "", suggestions = {}, empty = "" }
			if clean == "" then
				result.hint = "输入原始指令、指令名或别名；浏览和补全不会执行，确认后才会执行。"
				result.empty = "输入指令名称、别名或参数以获取补全"
				return result
			end
			if clean:find("\\", 1, true) then
				result.hint = "检测到批量语法：官方使用 \\ 一次执行多条指令；确认后由原生命令引擎解析。"
				result.empty = "原生命令语法不会在此被改写"
				return result
			end
			local loop, body = parseManualLoop(text)
			if loop then
				result.hint = "检测到循环语法：" .. (loop.count == "inf" and "无限循环" or ("循环 " .. tostring(loop.count) .. " 次")) ..
					(loop.delay and ("，间隔 " .. tostring(loop.delay) .. " 秒") or "") ..
					"。停止循环可使用原指令 breakloops；确认后交由原生命令引擎执行。"
				result.empty = "循环语法将由原生命令引擎解析"
				return result
			end
			local tokens = {}
			for token in string.gmatch(body, "%S+") do tokens[#tokens + 1] = token end
			local trailingSpace = body:match("%s$") ~= nil
			if #tokens == 0 then
				result.hint = "输入指令名称或别名。"
				result.empty = "输入指令以获取补全"
				return result
			end
			local commandToken = tokens[1]
			local lookup = byToken[lower(commandToken)]
			local externalCommand = nil
			if not lookup then
				local ok, registered = pcall(function() return findCmd(commandToken, Players.LocalPlayer) end)
				if ok and registered and registered.NAME then
					lookup = byToken[lower(registered.NAME)]
					-- The original alias map can resolve to a registry entry whose
					-- primary name differs from the display-list primary.
					if not lookup then
						for _, alias in ipairs(registered.ALIAS or {}) do
							if byToken[lower(alias)] then lookup = byToken[lower(alias)] break end
						end
					end
					if not lookup then externalCommand = tostring(registered.NAME) end
				end
			end
			if #tokens == 1 and not trailingSpace then
				local suggestions, total = manualCommandSuggestions(lower(commandToken), 10)
				result.suggestions = suggestions
				if lookup then
					result.hint = "已识别：" .. lookup.name .. " · " .. lookup.zh .. " · " .. lookup.categoryName ..
						"；按 Tab 填入指令并查看参数，按 Enter 确认执行。"
				elseif externalCommand then
					result.hint = "已识别为原生命令：" .. externalCommand .. "（可能来自经典插件或自定义指令）；可按原生命令语法继续输入，参数补全只覆盖图鉴数据。"
				elseif #suggestions > 0 then
					result.hint = "按 Tab 补全首个匹配；当前内容不会自动执行，确认后才会交给原生命令引擎。"
				else
					result.hint = "未在官方指令库中找到匹配名称；仍可确认后交给原生命令引擎解析。"
				end
				if total > #suggestions then
					result.hint = result.hint .. "（仅显示前 " .. tostring(#suggestions) .. " 项）"
				end
				result.empty = "没有匹配的指令，仍可确认执行原始输入"
				return result
			end
			if not lookup then
				if externalCommand then
					result.hint = "已识别为原生命令：" .. externalCommand .. "（可能来自经典插件或自定义指令）；参数补全只覆盖图鉴数据，可直接输入并按原语法确认执行。"
				else
					result.hint = "未在官方指令库中找到该指令名；仍可确认后交给原生命令引擎解析。"
				end
				result.empty = "没有可补全项"
				return result
			end
			local args = {}
			for i = 2, #tokens do args[#args + 1] = tokens[i] end
			local targetIndex = trailingSpace and (#args + 1) or #args
			if targetIndex < 1 then targetIndex = 1 end
			local names = paramNameMap(lookup.params)
			if targetIndex > #lookup.params then
				result.hint = "已识别：" .. lookup.name .. "（" .. lookup.zh .. "）。官方语法只声明了 " .. tostring(#lookup.params) ..
					" 个参数；多余内容会按原生命令语法处理。"
				result.empty = "没有可补全项"
				return result
			end
			local p = lookup.params[targetIndex]
			local typeName = TYPE_LABELS[p.type] or tostring(p.type)
			local partial = trailingSpace and "" or args[#args]
			local baseTokens = {}
			local completedArgs = trailingSpace and #args or (#args - 1)
			for i = 1, 1 + completedArgs do baseTokens[i] = tokens[i] end
			local candidates = manualArgCandidates(p)
			local filtered = {}
			local total = 0
			local q = lower(partial)
			for _, option in ipairs(candidates) do
				local value = tostring(option.value)
				local lv = lower(value)
				local score = 0
				if q == "" then score = 1
				elseif lv == q then score = 1000
				elseif lv:sub(1, #q) == q then score = 800
				elseif lv:find(q, 1, true) then score = 400
				end
				if score > 0 then
					if p.type == "player" or p.type == "multi" then
						local isPlayer = false
						local ok, players = pcall(function() return Players:GetPlayers() end)
						if ok and players then
							for _, plr in ipairs(players) do
								if plr.Name == value then isPlayer = true break end
							end
						end
						if isPlayer then score += 50 end
					end
					total += 1
					filtered[#filtered + 1] = { option = option, score = score }
				end
			end
			table.sort(filtered, function(a, b)
				if a.score ~= b.score then return a.score > b.score end
				return tostring(a.option.value) < tostring(b.option.value)
			end)
			for i = 1, math.min(10, #filtered) do
				local option = filtered[i].option
				result.suggestions[#result.suggestions + 1] = {
					kind = "arg",
					value = tostring(option.value),
					hint = tostring(option.hint or ""),
					baseTokens = baseTokens,
				}
			end
			result.hint = "参数 " .. tostring(targetIndex) .. "/" .. tostring(#lookup.params) .. " · " .. tostring(names[targetIndex]) ..
				"（" .. typeName .. "）" .. (p.required and " · 必填" or " · 可选") ..
				(#result.suggestions > 0 and "；Tab 应用首个候选，或继续输入。" or "；此类型没有自动补全，请直接输入。")
			if total > #result.suggestions then
				result.hint = result.hint .. "（仅显示前 " .. tostring(#result.suggestions) .. " 项）"
			end
			result.empty = "该参数没有可补全值，请直接输入"
			return result
		end

		local function focusManualInput()
			task.defer(function()
				if state.manualOpen and view.manualInput then
					view.manualInput:CaptureFocus()
					pcall(function() view.manualInput.CursorPosition = #view.manualInput.Text + 1 end)
				end
			end)
		end

		local function refreshManualInput()
			if not state.manualOpen then return end
			local historyMode = state.manualHistoryMode
			for _, row in ipairs(view.manualRows or {}) do row.Visible = false end
			view.manualRowActions = {}
			local count = 0
			local emptyText, hintText
			view.manualTabFill:SetAttribute("ActiveTab", not historyMode)
			styleButton(view.manualTabFill, not historyMode and "secondary" or "ghost")
			view.manualTabHistory:SetAttribute("ActiveTab", historyMode)
			styleButton(view.manualTabHistory, historyMode and "secondary" or "ghost")
			if historyMode then
				local history = getManualHistory()
				for i = 1, math.min(#history, 30) do
					local raw = tostring(history[i])
					count += 1
					local row = manualRow(count)
					row.Visible = true
					row.LayoutOrder = count
					local parts = view.manualRowParts[count]
					parts.primary.Text = raw
					parts.secondary.Text = "输入历史 #" .. tostring(i)
					view.manualRowActions[count] = function()
						state.manualHistoryMode = false
						state.manualSettingText = true
						view.manualInput.Text = raw
						state.manualSettingText = false
						pcall(function() view.manualInput.CursorPosition = #raw + 1 end)
						focusManualInput()
						refreshManualInput()
					end
				end
				emptyText = "暂无输入历史"
				hintText = "最近的原生命令输入。点击一条只会填入输入框，仍需确认才会执行。"
			else
				local analysis = manualAnalyze(view.manualInput.Text)
				view.manualSuggestions = analysis.suggestions
				hintText = analysis.hint
				emptyText = analysis.empty
				for i = 1, math.min(#analysis.suggestions, 12) do
					local item = analysis.suggestions[i]
					count += 1
					local row = manualRow(count)
					row.Visible = true
					row.LayoutOrder = count
					local parts = view.manualRowParts[count]
					if item.kind == "command" then
						parts.primary.Text = item.cmd.name
						parts.secondary.Text = item.cmd.zh .. " · " .. item.cmd.categoryName
						view.manualRowActions[count] = function()
							state.manualSettingText = true
							view.manualInput.Text = item.cmd.name .. " "
							state.manualSettingText = false
							pcall(function() view.manualInput.CursorPosition = #view.manualInput.Text + 1 end)
							focusManualInput()
							refreshManualInput()
						end
					else
						parts.primary.Text = tostring(item.value)
						parts.secondary.Text = tostring(item.hint or "")
						view.manualRowActions[count] = function()
							local partsList = {}
							for _, token in ipairs(item.baseTokens) do partsList[#partsList + 1] = token end
							partsList[#partsList + 1] = tostring(item.value)
							state.manualSettingText = true
							view.manualInput.Text = table.concat(partsList, " ") .. " "
							state.manualSettingText = false
							pcall(function() view.manualInput.CursorPosition = #view.manualInput.Text + 1 end)
							focusManualInput()
							refreshManualInput()
						end
					end
				end
				if #analysis.suggestions > 12 then
					hintText = hintText .. "（仅显示前 12 项）"
				end
			end
			view.manualHint.Text = hintText or ""
			view.manualEmpty.Text = emptyText or ""
			view.manualEmpty.Visible = count == 0
			if view.manualRun then
				setButtonDisabled(view.manualRun, trim(manualClean(view.manualInput.Text, true)) == "")
			end
		end

		openManual = function()
			if state.legacyOpen then return end
			if view.docsOverlay and view.docsOverlay.Visible then return end
			if view.pickerOverlay and view.pickerOverlay.Visible then return end
			if view.confirmOverlay and view.confirmOverlay.Visible then return end
			state.manualOpen = true
			state.manualHistoryMode = false
			state.manualHistoryIndex = 0
			state.manualDraft = view.manualInput.Text
			view.manualPrefix.Text = currentPrefix() ~= "" and currentPrefix() or "无"
			view.manualOverlay.Visible = true
			layoutManual()
			refreshManualInput()
			focusManualInput()
		end

		closeManual = function()
			if not state.manualOpen then return end
			state.manualOpen = false
			view.manualOverlay.Visible = false
			if view.manualInput then
				pcall(function() view.manualInput:ReleaseFocus() end)
			end
		end

		local function manualApplyTopSuggestion()
			if state.manualHistoryMode then return end
			local top = view.manualSuggestions and view.manualSuggestions[1]
			if not top then return end
			if top.kind == "command" then
				state.manualSettingText = true
				view.manualInput.Text = top.cmd.name .. " "
				state.manualSettingText = false
			else
				local list = {}
				for _, token in ipairs(top.baseTokens or {}) do list[#list + 1] = token end
				list[#list + 1] = tostring(top.value)
				state.manualSettingText = true
				view.manualInput.Text = table.concat(list, " ") .. " "
				state.manualSettingText = false
			end
			pcall(function() view.manualInput.CursorPosition = #view.manualInput.Text + 1 end)
			focusManualInput()
			refreshManualInput()
		end

		--------------- Confirmation dialog ---------------

		closeConfirm = function(cancelled)
			local confirm = view.confirmState
			if view.confirmOverlay then
				pcall(function() view.confirmOverlay:Destroy() end)
			end
			view.confirmOverlay = nil
			view.confirmState = nil
			if cancelled and confirm and confirm.onCancel then
				safeCall(confirm.onCancel)
			end
		end

		openConfirm = function(opts)
			opts = opts or {}
			if view.confirmOverlay then closeConfirm(false) end
			if state.manualOpen and view.manualInput then
				pcall(function() view.manualInput:ReleaseFocus() end)
			end
			local W = view.root.AbsoluteSize.X
			local cardW = math.min(500, W - 28)
			local overlay = new("Frame", {
				Name = "ConfirmOverlay",
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 1, 0),
				ZIndex = 330,
			}, root)
			view.confirmOverlay = overlay
			local backdrop = new("TextButton", {
				BackgroundColor3 = C.overlay,
				BackgroundTransparency = 0.56,
				BorderSizePixel = 0,
				AutoButtonColor = false,
				Text = "",
				Active = true,
				Size = UDim2.new(1, 0, 1, 0),
				ZIndex = 330,
			}, overlay)
			local card = new("Frame", {
				Name = "ConfirmCard",
				BackgroundColor3 = C.surface,
				BorderSizePixel = 0,
				Active = true,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				Size = UDim2.new(0, cardW, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				ZIndex = 331,
			}, overlay)
			corner(card, 20)
			stroke(card, C.line, 0.15, 1)
			pad(card, 20, 20, 18, 20)
			listLayout(card, 10, false)
			addTo(card, label(nil, opts.title or "确认执行", {
				Font = FONT_BOLD,
				TextSize = 20,
				TextColor3 = C.ink,
				Size = UDim2.new(1, 0, 0, 26),
				AutomaticSize = Enum.AutomaticSize.None,
			}))
			addTo(card, label(nil, opts.body or "将通过原生命令引擎执行以下指令。", {
				Font = FONT,
				TextSize = 13,
				TextColor3 = C.inkSoft,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
			}))
			addTintedBlock(card, opts.code or "", {
				Font = FONT_MONO,
				TextSize = 13,
				TextColor3 = C.ink,
			}, C.surfaceAlt)
			addTo(card, label(nil, "浏览、搜索、选中或查看详情不会执行任何指令；这是一次显式确认。", {
				Font = FONT,
				TextSize = 11,
				TextColor3 = C.muted,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
			}))
			local buttons = new("Frame", {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 0, 40),
			})
			local cancel = makeButton(buttons, "取消", "secondary", function()
				closeConfirm(true)
			end, {
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, -140, 0, 0),
				Size = UDim2.new(0, 86, 0, 40),
				TextSize = 13,
				ZIndex = 3,
			})
			makeButton(buttons, "确认执行", "primary", function()
				local fn = view.confirmState and view.confirmState.onConfirm
				closeConfirm(false)
				if fn then safeCall(fn) end
			end, {
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, 0, 0, 0),
				Size = UDim2.new(0, 132, 0, 40),
				TextSize = 13,
				ZIndex = 3,
			})
			addTo(card, buttons)
			view.confirmState = { onConfirm = opts.onConfirm, onCancel = opts.onCancel }
			backdrop.MouseButton1Click:Connect(function()
				closeConfirm(true)
			end)
			local scale = new("UIScale", { Scale = 0.97 }, card)
			tween(scale, 0.16, { Scale = 1 })
			view.confirmCard = card
			view.confirmBackdrop = backdrop
			if view.confirmOverlay then layoutConfirm() end
		end

		--------------- Official documentation reader ---------------

		local function buildDocsModal()
			local overlay = new("Frame", {
				Name = "DocsOverlay",
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 1, 0),
				Visible = false,
				ZIndex = 310,
			}, root)
			view.docsOverlay = overlay
			local backdrop = new("TextButton", {
				BackgroundColor3 = C.overlay,
				BackgroundTransparency = 0.56,
				BorderSizePixel = 0,
				AutoButtonColor = false,
				Text = "",
				Active = true,
				Size = UDim2.new(1, 0, 1, 0),
				ZIndex = 310,
			}, overlay)
			view.docsBackdrop = backdrop
			local card = new("Frame", {
				Name = "DocsCard",
				BackgroundColor3 = C.surface,
				BorderSizePixel = 0,
				Active = true,
				Position = UDim2.new(0, 0, 0, 0),
				Size = UDim2.new(0, 760, 0, 680),
				ZIndex = 311,
			}, overlay)
			corner(card, 20)
			stroke(card, C.line, 0.15, 1)
			view.docsCard = card
			new("TextLabel", {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Position = UDim2.new(0, 22, 0, 15),
				Size = UDim2.new(1, -110, 0, 26),
				Text = "官方文档",
				Font = FONT_BOLD,
				TextSize = 20,
				TextColor3 = C.ink,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 312,
			}, card)
			new("TextLabel", {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Position = UDim2.new(0, 22, 0, 42),
				Size = UDim2.new(1, -44, 0, 18),
				Text = tostring(DOCS.meta.title or "Infinite Yield 官方文档") .. " · " .. tostring(DOCS.meta.version or "6.5") ..
					" · 更新 " .. tostring(DOCS.meta.docUpdatedAt or "未提供"),
				Font = FONT,
				TextSize = 11,
				TextColor3 = C.muted,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 312,
			}, card)
			makeButton(card, "关闭", "secondary", function()
				closeDocs()
			end, {
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, -16, 0, 12),
				Size = UDim2.new(0, 64, 0, 34),
				TextSize = 12,
				ZIndex = 312,
			})
			new("Frame", {
				BackgroundColor3 = C.lineSoft,
				BorderSizePixel = 0,
				Position = UDim2.new(0, 0, 0, 66),
				Size = UDim2.new(1, 0, 0, 1),
				ZIndex = 312,
			}, card)
			local scroll = new("ScrollingFrame", {
				Name = "DocsScroll",
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Position = UDim2.new(0, 14, 0, 76),
				Size = UDim2.new(1, -28, 1, -88),
				ZIndex = 312,
			}, card)
			view.docsScroll = scroll
			setupScroll(scroll, 22)
			addText(scroll, tostring(DOCS.meta.note or "官方文档提供通用用法与命令列表。"), {
				Font = FONT,
				TextSize = 12,
				TextColor3 = C.inkSoft,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
			})
			local listed = tonumber(DOCS.commandList and DOCS.commandList.count) or 463
			addText(scroll, "官方命令列表 " .. tostring(listed) .. " 条；图鉴共收录 " .. tostring(#commands) ..
				" 条（另有 " .. tostring(math.max(0, #commands - listed)) .. " 条只见于官方注册代码、没有说明文字的指令）。", {
				Font = FONT,
				TextSize = 11,
				TextColor3 = C.muted,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
			})
			for _, section in ipairs(DOCS.sections or {}) do
				local sec = addSection(scroll, tostring(section.title or section.id or "官方说明"))
				for _, paragraph in ipairs(section.paragraphs or {}) do
					addText(sec, tostring(paragraph), {
						Font = FONT,
						TextSize = 12,
						TextColor3 = C.inkSoft,
						Size = UDim2.new(1, 0, 0, 0),
						AutomaticSize = Enum.AutomaticSize.Y,
					})
				end
				for _, item in ipairs(section.items or {}) do
					addText(sec, "·  " .. tostring(item.key) .. "  —  " .. tostring(item.text), {
						Font = FONT,
						TextSize = 12,
						TextColor3 = C.inkSoft,
						Size = UDim2.new(1, 0, 0, 0),
						AutomaticSize = Enum.AutomaticSize.Y,
					})
				end
				if #(section.examples or {}) > 0 then
					addText(sec, "官方示例", {
						Font = FONT_BOLD,
						TextSize = 11,
						TextColor3 = C.muted,
						Size = UDim2.new(1, 0, 0, 14),
						AutomaticSize = Enum.AutomaticSize.None,
					})
					for _, example in ipairs(section.examples or {}) do
						addCodeBlock(sec, tostring(example), 12)
					end
				end
			end
			local links = addSection(scroll, "官方链接")
			for _, link in ipairs(DOCS.links or {}) do
				local labelText = tostring(link.label or "链接") .. "  ·  " .. tostring(link.url or "")
				local btn = makeButton(scroll, labelText, "ghost", function()
					copyText(tostring(link.url or ""))
				end, {
					Size = UDim2.new(1, 0, 0, 34),
					TextSize = 11,
					Font = FONT_MONO,
					ZIndex = 3,
				})
				btn.TextXAlignment = Enum.TextXAlignment.Left
				pad(btn, 0, 10, 0, 12)
				addTo(links, btn)
			end
			addText(links, "点击链接即可复制地址。官方文档只提供通用用法与命令列表，逐指令的默认值、范围与示例多数没有单独说明。", {
				Font = FONT,
				TextSize = 11,
				TextColor3 = C.muted,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
			})
			local legacy = addSection(scroll, "经典面板")
			addText(legacy, "原 IY 界面仍然保留：键位、路径点、插件、主题与经典设置可以在经典面板中访问。新图鉴不会删除这些功能。", {
				Font = FONT,
				TextSize = 12,
				TextColor3 = C.inkSoft,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
			})
			addTo(legacy, makeButton(legacy, "打开经典面板", "secondary", function()
				openLegacy()
			end, {
				Size = UDim2.new(1, 0, 0, 38),
				TextSize = 13,
				ZIndex = 3,
			}))
			local credits = addSection(scroll, "致谢")
			addText(credits, table.concat(DOCS.credits or {}, " / "), {
				Font = FONT,
				TextSize = 11,
				TextColor3 = C.muted,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
			})
			backdrop.MouseButton1Click:Connect(function()
				closeDocs()
			end)
		end

		openDocs = function()
			if state.legacyOpen then return end
			if not view.docsOverlay then buildDocsModal() end
			if not view.docsOverlay then return end
			view.docsOverlay.Visible = true
			layoutDocs()
		end

		closeDocs = function()
			if view.docsOverlay then
				view.docsOverlay.Visible = false
			end
		end

		--------------- Searchable object / option picker ---------------

		closePicker = function()
			if view.pickerOverlay then
				pcall(function() view.pickerOverlay:Destroy() end)
			end
			view.pickerOverlay = nil
			view.pickerUI = nil
			view.pickerOptions = {}
			view.pickerFiltered = {}
			view.pickerSelected = {}
			view.pickerSelectedOrder = {}
			view.pickerRows = {}
			view.pickerRowParts = {}
			view.pickerRowActions = {}
			view.pickerOpts = nil
		end

		local function pickerRow(index)
			local ui = view.pickerUI
			if not ui then return nil end
			local row = view.pickerRows[index]
			if row then return row end
			row = new("TextButton", {
				BackgroundColor3 = C.surface,
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				AutoButtonColor = false,
				Text = "",
				Size = UDim2.new(1, -8, 0, 40),
				LayoutOrder = index,
				ZIndex = 323,
			}, ui.list)
			corner(row, 8)
			local primary = new("TextLabel", {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Position = UDim2.new(0, 10, 0, 2),
				Size = UDim2.new(1, -44, 0, 20),
				Text = "",
				Font = FONT,
				TextSize = 13,
				TextColor3 = C.ink,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Center,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 324,
			}, row)
			local secondary = new("TextLabel", {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Position = UDim2.new(0, 10, 0, 21),
				Size = UDim2.new(1, -44, 0, 15),
				Text = "",
				Font = FONT,
				TextSize = 10,
				TextColor3 = C.muted,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Center,
				TextTruncate = Enum.TextTruncate.AtEnd,
				Visible = false,
				ZIndex = 324,
			}, row)
			local check = new("TextLabel", {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -12, 0.5, 0),
				Size = UDim2.new(0, 24, 0, 24),
				Text = "✓",
				Font = FONT_BOLD,
				TextSize = 15,
				TextColor3 = C.accent,
				TextXAlignment = Enum.TextXAlignment.Right,
				TextYAlignment = Enum.TextYAlignment.Center,
				Visible = false,
				ZIndex = 325,
			}, row)
			row.MouseButton1Click:Connect(function()
				local action = view.pickerRowActions[index]
				if action then safeCall(action) end
			end)
			row.MouseEnter:Connect(function()
				row:SetAttribute("Hover", true)
				row.BackgroundColor3 = C.surfaceAlt
			end)
			row.MouseLeave:Connect(function()
				row:SetAttribute("Hover", false)
				local selected = view.pickerSelected[row:GetAttribute("PickerValue") or ""] == true
				row.BackgroundColor3 = selected and C.surfaceAlt or C.surface
			end)
			view.pickerRows[index] = row
			view.pickerRowParts[index] = { primary = primary, secondary = secondary, check = check }
			return row
		end

		local function pickerEnsureRows(count)
			for i = 1, count do
				if not view.pickerRows[i] then pickerRow(i) end
			end
		end

		local function pickerApplyRow(index)
			local ui = view.pickerUI
			local row = view.pickerRows[index]
			local parts = view.pickerRowParts[index]
			if not ui or not row or not parts then return end
			local selected = view.pickerSelected[row:GetAttribute("PickerValue") or ""] == true
			local hovered = row:GetAttribute("Hover") == true
			row.BackgroundColor3 = (selected or hovered) and C.surfaceAlt or C.surface
			parts.check.Visible = selected
		end

		local function pickerCommitSelected()
			local opts = view.pickerOpts
			if not opts then return end
			local value = table.concat(view.pickerSelectedOrder, ",")
			closePicker()
			if opts.onSelect then safeCall(opts.onSelect, value) end
		end

		local function pickerChooseValue(value)
			local opts = view.pickerOpts
			if not opts then return end
			if opts.multi then
				local map = view.pickerSelected
				local order = view.pickerSelectedOrder
				if map[value] then
					map[value] = nil
					for i = #order, 1, -1 do
						if order[i] == value then table.remove(order, i) end
					end
				else
					map[value] = true
					order[#order + 1] = value
				end
				if view.pickerUI then
					view.pickerUI.footerLabel.Text = "已选 " .. tostring(#order) .. " 项"
				end
				for i = 1, #view.pickerFiltered do pickerApplyRow(i) end
				return
			end
			closePicker()
			if opts.onSelect then safeCall(opts.onSelect, value) end
		end

		local function pickerRefresh()
			local ui = view.pickerUI
			if not ui then return end
			local query = lower(trim(ui.search.Text))
			local filtered = {}
			for _, option in ipairs(view.pickerOptions) do
				local value = tostring(option.value or "")
				local label = tostring(option.label or value)
				local hint = tostring(option.hint or "")
				if query == "" or lower(label):find(query, 1, true) or lower(value):find(query, 1, true) or lower(hint):find(query, 1, true) then
					filtered[#filtered + 1] = option
				end
			end
			view.pickerFiltered = filtered
			local shown = math.min(#filtered, 80)
			for _, row in ipairs(view.pickerRows) do row.Visible = false end
			pickerEnsureRows(shown)
			view.pickerRowActions = {}
			for i = 1, shown do
				local option = filtered[i]
				local value = tostring(option.value or "")
				local row = view.pickerRows[i]
				local parts = view.pickerRowParts[i]
				row.Visible = true
				row.LayoutOrder = i
				row:SetAttribute("PickerValue", value)
				row:SetAttribute("Hover", false)
				parts.primary.Text = tostring(option.label or value)
				local hintText = tostring(option.hint or "")
				parts.secondary.Text = hintText
				parts.secondary.Visible = hintText ~= ""
				if hintText ~= "" then
					parts.primary.Position = UDim2.new(0, 10, 0, 2)
					parts.primary.Size = UDim2.new(1, -44, 0, 20)
				else
					parts.primary.Position = UDim2.new(0, 10, 0, 0)
					parts.primary.Size = UDim2.new(1, -44, 0, 1)
				end
				row.BackgroundTransparency = 0
				pickerApplyRow(i)
				view.pickerRowActions[i] = function()
					pickerChooseValue(value)
				end
			end
			ui.empty.Visible = shown == 0
			if shown == 0 then
				ui.empty.Text = "没有匹配选项" .. (view.pickerOpts.allowCustom and "，可直接使用输入值" or "")
			end
			local allowCustom = view.pickerOpts and view.pickerOpts.allowCustom
			if ui.custom then
				local hasText = trim(ui.search.Text) ~= ""
				setButtonDisabled(ui.custom, not hasText)
				ui.custom.Text = (view.pickerOpts.multi and "添加" or "使用输入")
			end
			if ui.footerLabel then
				ui.footerLabel.Text = "已选 " .. tostring(#view.pickerSelectedOrder) .. " 项"
			end
		end

		local function pickerUseCustom()
			local ui = view.pickerUI
			local opts = view.pickerOpts
			if not ui or not opts or not opts.allowCustom then return end
			local value = trim(ui.search.Text)
			if value == "" then return end
			if opts.multi then
				if not view.pickerSelected[value] then
					view.pickerSelected[value] = true
					view.pickerSelectedOrder[#view.pickerSelectedOrder + 1] = value
				end
				ui.search.Text = ""
				pickerRefresh()
				ui.search:CaptureFocus()
			else
				closePicker()
				if opts.onSelect then safeCall(opts.onSelect, value) end
			end
		end

		openPicker = function(opts)
			opts = opts or {}
			closePicker()
			view.pickerOpts = opts
			view.pickerOptions = opts.options or {}
			local showSearch = (#view.pickerOptions > 20) or opts.allowCustom == true
			opts.showSearch = showSearch
			view.pickerSelected = {}
			view.pickerSelectedOrder = {}
			local current = tostring(opts.current or "")
			if opts.multi then
				for item in string.gmatch(current, "[^,]+") do
					local v = trim(item)
					if v ~= "" and not view.pickerSelected[v] then
						view.pickerSelected[v] = true
						view.pickerSelectedOrder[#view.pickerSelectedOrder + 1] = v
					end
				end
			elseif current ~= "" then
				view.pickerSelected[current] = true
			end
			local overlay = new("Frame", {
				Name = "PickerOverlay",
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 1, 0),
				ZIndex = 320,
			}, root)
			view.pickerOverlay = overlay
			local backdrop = new("TextButton", {
				BackgroundColor3 = C.overlay,
				BackgroundTransparency = 0.82,
				BorderSizePixel = 0,
				AutoButtonColor = false,
				Text = "",
				Active = true,
				Size = UDim2.new(1, 0, 1, 0),
				ZIndex = 320,
			}, overlay)
			local card = new("Frame", {
				BackgroundColor3 = C.surface,
				BorderSizePixel = 0,
				Active = true,
				Position = UDim2.new(0, 0, 0, 0),
				Size = UDim2.new(0, 360, 0, 280),
				ZIndex = 321,
			}, overlay)
			corner(card, 14)
			stroke(card, C.line, 0, 1)
			local search = makeInput(card, {
				Text = "",
				PlaceholderText = "搜索 " .. tostring(#view.pickerOptions) .. " 项",
				Position = UDim2.new(0, 8, 0, 8),
				Size = UDim2.new(1, -16, 0, 38),
				Visible = showSearch,
				ZIndex = 322,
			})
			decorateInput(search)
			local custom
			if opts.allowCustom then
				custom = makeButton(card, "自定义", "secondary", function()
					pickerUseCustom()
				end, {
					AnchorPoint = Vector2.new(1, 0),
					Position = UDim2.new(1, -8, 0, 8),
					Size = UDim2.new(0, 84, 0, 38),
					TextSize = 11,
					Visible = showSearch,
					ZIndex = 322,
				})
			end
			local list = new("ScrollingFrame", {
				Name = "PickerList",
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Position = UDim2.new(0, 8, 0, 8),
				Size = UDim2.new(1, -16, 0, 120),
				CanvasSize = UDim2.new(0, 0, 0, 0),
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				ScrollingEnabled = true,
				ScrollBarThickness = 4,
				ScrollBarImageColor3 = C.line,
				ElasticBehavior = Enum.ElasticBehavior.Never,
				ClipsDescendants = true,
				ZIndex = 322,
			}, card)
			pad(list, 4, 4, 4, 4)
			listLayout(list, 4, false)
			local empty = new("TextLabel", {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Position = UDim2.new(0, 24, 0, 60),
				Size = UDim2.new(1, -48, 0, 42),
				Text = "没有匹配选项",
				Font = FONT,
				TextSize = 12,
				TextColor3 = C.muted,
				TextXAlignment = Enum.TextXAlignment.Center,
				TextYAlignment = Enum.TextYAlignment.Center,
				Visible = false,
				ZIndex = 323,
			}, card)
			local footer, footerLabel
			if opts.multi then
				footer = new("Frame", {
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Position = UDim2.new(0, 8, 1, -50),
					Size = UDim2.new(1, -16, 0, 42),
					ZIndex = 322,
				}, card)
				footerLabel = new("TextLabel", {
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Position = UDim2.new(0, 4, 0, 0),
					Size = UDim2.new(0.55, 0, 0, 42),
					Text = "已选 0 项",
					Font = FONT,
					TextSize = 12,
					TextColor3 = C.muted,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Center,
					ZIndex = 323,
				}, footer)
				makeButton(footer, "完成", "primary", function()
					pickerCommitSelected()
				end, {
					AnchorPoint = Vector2.new(1, 0),
					Position = UDim2.new(1, 0, 0, 0),
					Size = UDim2.new(0, 96, 0, 40),
					TextSize = 13,
					ZIndex = 323,
				})
			end
			view.pickerUI = {
				overlay = overlay,
				card = card,
				search = search,
				custom = custom,
				list = list,
				empty = empty,
				footer = footer,
				footerLabel = footerLabel,
			}
			backdrop.MouseButton1Click:Connect(function()
				closePicker()
			end)
			search:GetPropertyChangedSignal("Text"):Connect(function()
				if view.pickerUI then pickerRefresh() end
			end)
			search.FocusLost:Connect(function(enterPressed)
				if not enterPressed or not view.pickerOpts then return end
				local q = trim(search.Text)
				if view.pickerOpts.allowCustom and q ~= "" then
					pickerUseCustom()
				elseif #view.pickerFiltered > 0 then
					pickerChooseValue(tostring(view.pickerFiltered[1].value or ""))
				end
			end)
			layoutPicker()
			pickerRefresh()
		end

		--------------- Layout ---------------

		updatePageTitle = function()
			local title = "指令图鉴"
			if state.page == "params" then
				title = "参数设置"
			elseif state.compact and state.mobileView == "detail" and state.selectedId then
				title = "指令详情"
			end
			view.pageTitle.Text = title
		end

		local function refreshCategoryArrows()
			if not view.catScroller.Visible then return end
			local total = view.catScroller.CanvasSize.X.Offset
			local width = view.catScroller.AbsoluteSize.X
			local maxX = math.max(0, total - width)
			setButtonDisabled(view.catLeft, view.catScroller.CanvasPosition.X <= 1)
			setButtonDisabled(view.catRight, view.catScroller.CanvasPosition.X >= maxX - 1)
		end

		layoutHeader = function()
			local W = state.win.w
			local compact = state.compact
			local headerH = compact and 84 or 92
			view.header.Size = UDim2.new(1, 0, 0, headerH)
			state.headerH = headerH
			view.body.Position = UDim2.new(0, 0, 0, headerH)
			view.body.Size = UDim2.new(1, 0, 1, -headerH)
			view.brandMark.Visible = false
			view.brandDot.Visible = false
			view.pageTitle.Visible = false
			view.dragHandle.Visible = compact
			view.brandName.Text = "LY."
			if compact then
				-- Compact mobile header: one brand row, then a pair of a smaller
				-- search field and the direct-input action. The search field is no
				-- longer a near-full-width row.
				view.brandName.Position = UDim2.new(0, 14, 0, 4)
				view.brandName.Size = UDim2.new(0, 84, 0, 24)
				view.brandName.TextSize = 20
				view.brandSubtitle.Position = UDim2.new(0, 15, 0, 27)
				view.brandSubtitle.Size = UDim2.new(0, 92, 0, 12)
				view.brandSubtitle.TextSize = 9
				view.manualButton.Position = UDim2.new(1, -12 - 104, 0, 44)
				view.manualButton.Size = UDim2.new(0, 104, 0, 36)
				view.manualButton.Text = "直接输入指令"
				view.manualButton.TextSize = 11
				view.docsButton.Position = UDim2.new(1, -12 - 26 - 4 - 32, 0, 6)
				view.docsButton.Size = UDim2.new(0, 32, 0, 28)
				view.docsButton.Text = "文档"
				view.docsButton.TextSize = 10
				view.minimizeButton.Position = UDim2.new(1, -12 - 26, 0, 6)
				view.minimizeButton.Size = UDim2.new(0, 26, 0, 28)
				view.minimizeButton.Text = "—"
				view.minimizeButton.TextSize = 14
				local availableSearch = math.max(60, W - 24 - 104 - 8)
				local searchW = math.min(math.max(150, math.floor(W * 0.52)), 320, availableSearch)
				searchW = math.max(60, searchW)
				view.searchBar.Position = UDim2.new(0, 12, 0, 44)
				view.searchBar.Size = UDim2.new(0, searchW, 0, 36)
				view.searchClear.Position = UDim2.new(1, -76, 0, 4)
				view.searchClear.Size = UDim2.new(0, 26, 0, 28)
				view.searchScope.Position = UDim2.new(1, -48, 0, 4)
				view.searchScope.Size = UDim2.new(0, 42, 0, 28)
				view.searchIcon.Visible = false
				view.searchInput.Position = UDim2.new(0, 12, 0, 0)
				view.searchInput.Size = UDim2.new(1, -94, 1, 0)
				view.searchInput.TextSize = 12
			else
				view.brandName.Position = UDim2.new(0, 28, 0, 18)
				view.brandName.Size = UDim2.new(0, 112, 0, 36)
				view.brandName.TextSize = 26
				view.brandSubtitle.Position = UDim2.new(0, 30, 0, 54)
				view.brandSubtitle.Size = UDim2.new(0, 120, 0, 16)
				view.brandSubtitle.TextSize = 11
				view.manualButton.Position = UDim2.new(1, -24 - 150, 0, 24)
				view.manualButton.Size = UDim2.new(0, 150, 0, 44)
				view.manualButton.Text = "直接输入指令"
				view.manualButton.TextSize = 14
				view.docsButton.Position = UDim2.new(1, -24 - 150 - 8 - 46, 0, 24)
				view.docsButton.Size = UDim2.new(0, 46, 0, 44)
				view.docsButton.Text = "文档"
				view.docsButton.TextSize = 11
				view.minimizeButton.Position = UDim2.new(1, -24 - 150 - 8 - 46 - 8 - 30, 0, 24)
				view.minimizeButton.Size = UDim2.new(0, 30, 0, 44)
				view.minimizeButton.Text = "—"
				view.minimizeButton.TextSize = 17
				local searchW = clamp(math.floor(W * 0.44), 300, 600)
				view.searchBar.Position = UDim2.new(0, 148, 0, 24)
				view.searchBar.Size = UDim2.new(0, searchW, 0, 44)
				view.searchIcon.Visible = true
				view.searchInput.Position = UDim2.new(0, 38, 0, 0)
				view.searchInput.Size = UDim2.new(1, -120, 1, 0)
				view.searchInput.TextSize = 14
				view.searchClear.Position = UDim2.new(1, -76, 0, 8)
				view.searchClear.Size = UDim2.new(0, 26, 0, 28)
				view.searchScope.Position = UDim2.new(1, -48, 0, 8)
				view.searchScope.Size = UDim2.new(0, 42, 0, 28)
			end
		end

		local function updateCategoryVisibilityInLayout()
			local compact = state.compact
			local bodyW = state.win.w
			local bodyH = state.win.h - state.headerH
			local listW, detailW, detailH
			if compact then
				listW, detailW, detailH = bodyW, bodyW, bodyH
				view.listPane.Position = UDim2.new(0, 0, 0, 0)
				view.listPane.Size = UDim2.new(1, 0, 1, 0)
				view.detailPane.Position = UDim2.new(0, 0, 0, 0)
				view.detailPane.Size = UDim2.new(1, 0, 1, 0)
			else
				listW = clamp(math.floor(bodyW * 0.55), 380, 700)
				local gap, right, top = 18, 22, 18
				detailW = math.max(260, bodyW - listW - gap - right)
				detailH = math.max(160, bodyH - top * 2)
				view.listPane.Position = UDim2.new(0, 0, 0, 0)
				view.listPane.Size = UDim2.new(0, listW, 1, 0)
				view.detailPane.Position = UDim2.new(0, listW + gap, 0, top)
				view.detailPane.Size = UDim2.new(0, detailW, 0, detailH)
			end
			view.detailPane.BackgroundColor3 = compact and C.bg or C.surfaceAlt
			if view.detailCorner then
				view.detailCorner.CornerRadius = UDim.new(0, compact and 0 or 18)
			end
			view.detailActions.BackgroundColor3 = compact and C.bg or C.surfaceAlt
			view.divider.Visible = false
			return listW, detailW, detailH
		end

		layoutMain = function()
			if not view.mainPane then return end
			updateDetailActions()
			local compact = state.compact
			local bodyW = state.win.w
			local bodyH = state.win.h - state.headerH
			local listW, detailW, detailH = updateCategoryVisibilityInLayout()
			local tight = compact and state.win.h < 540
			local side = tight and 12 or (compact and 16 or 28)
			local browseY = compact and 14 or 22
			local titleY = tight and 8 or (compact and 29 or 40)
			local subtitleY = compact and 60 or 78
			local catY = tight and 42 or (compact and 85 or 106)
			local tabH = 36
			local tabLineY = tight and 84 or (compact and 124 or 148)
			local listY = tight and 90 or (compact and 131 or 155)
			local available = math.max(140, listW - side * 2)

			view.browseLabel.Visible = not tight
			view.listSubtitle.Visible = not tight
			view.browseLabel.Position = UDim2.new(0, side, 0, browseY)
			view.browseLabel.Size = UDim2.new(1, -side * 2, 0, 16)
			view.browseLabel.TextSize = compact and 10 or 11
			view.listTitle.Position = UDim2.new(0, side, 0, titleY)
			view.listTitle.Size = UDim2.new(1, -(side * 2 + 84), 0, tight and 30 or (compact and 32 or 38))
			view.listTitle.TextSize = tight and 22 or (compact and 24 or 27)
			view.listCount.Position = UDim2.new(1, -side - 72, 0, titleY + (tight and 5 or (compact and 7 or 10)))
			view.listCount.Size = UDim2.new(0, 72, 0, 20)
			view.listCount.TextSize = compact and 11 or 12
			view.listSubtitle.Position = UDim2.new(0, side, 0, subtitleY)
			view.listSubtitle.Size = UDim2.new(1, -side * 2, 0, 20)
			view.listSubtitle.TextSize = compact and 12 or 13

			local totalShelf = view.catScroller.CanvasSize.X.Offset
			local showArrows = (not compact) and totalShelf > available
			view.catLeft.Visible = showArrows
			view.catRight.Visible = showArrows
			if showArrows then
				view.catScroller.Position = UDim2.new(0, side, 0, catY)
				view.catScroller.Size = UDim2.new(0, math.max(80, available - 56), 0, tabH)
				view.catLeft.Position = UDim2.new(0, listW - side - 48, 0, catY + 3)
				view.catRight.Position = UDim2.new(0, listW - side - 24, 0, catY + 3)
			else
				view.catScroller.Position = UDim2.new(0, side, 0, catY)
				view.catScroller.Size = UDim2.new(0, available, 0, tabH)
			end
			view.listTabLine.Position = UDim2.new(0, side, 0, tabLineY)
			view.listTabLine.Size = UDim2.new(0, available, 0, 1)

			local listH = math.max(60, bodyH - listY - (compact and 10 or 14))
			view.listScroll.Position = UDim2.new(0, side, 0, listY)
			view.listScroll.Size = UDim2.new(0, available, 0, listH)
			view.listEmpty.Position = UDim2.new(0, side + 4, 0, listY + 22)
			view.listEmpty.Size = UDim2.new(0, math.max(80, available - 8), 0, math.max(40, listH - 22))
			if showArrows then refreshCategoryArrows() end

			local topbarVisible = compact and state.page == "main" and state.mobileView == "detail"
				and state.selectedId ~= nil
			view.detailTopBar.Visible = topbarVisible
			local topbarH = topbarVisible and 44 or 0
			local actionsH = view.detailActions.Visible and (tight and 64 or (view.detailActionsH or 142)) or 0
			view.detailTopBar.Position = UDim2.new(0, 0, 0, 0)
			view.detailTopBar.Size = UDim2.new(0, detailW, 0, 44)
			view.detailScroll.Position = UDim2.new(0, 0, 0, topbarH)
			view.detailScroll.Size = UDim2.new(0, detailW, 0, math.max(40, detailH - topbarH - actionsH))
			view.detailActions.Position = UDim2.new(0, 0, 1, -(actionsH > 0 and actionsH or 142))
			view.detailActions.Size = UDim2.new(0, detailW, 0, actionsH)

			local actionSide = compact and 16 or 24
			local btnW = math.max(120, detailW - actionSide * 2)
			local favW = math.min(96, btnW)
			view.favButton.TextSize = 11
			if tight and view.detailActions.Visible then
				-- Short windows (typically phone landscape) use one action row
				-- so the detail reading area keeps enough vertical space.
				local rowSide = 12
				local rowW = math.max(120, detailW - rowSide * 2)
				local rowFavW = 44
				local gap = 6
				view.favButton.Position = UDim2.new(0, rowSide, 0, 12)
				view.favButton.Size = UDim2.new(0, rowFavW, 0, 40)
				if view.configButton.Visible then
					local configW = 96
					local execW = math.max(60, rowW - rowFavW - configW - gap * 2)
					view.configButton.Position = UDim2.new(0, rowSide + rowFavW + gap, 0, 12)
					view.configButton.Size = UDim2.new(0, configW, 0, 40)
					view.configButton.TextSize = 12
					view.executeButton.Position = UDim2.new(0, rowSide + rowFavW + gap + configW + gap, 0, 12)
					view.executeButton.Size = UDim2.new(0, execW, 0, 40)
					view.executeButton.TextSize = 13
				else
					local execW = math.max(60, rowW - rowFavW - gap)
					view.executeButton.Position = UDim2.new(0, rowSide + rowFavW + gap, 0, 12)
					view.executeButton.Size = UDim2.new(0, execW, 0, 40)
					view.executeButton.TextSize = 13
				end
			else
				view.favButton.Size = UDim2.new(0, favW, 0, 22)
				if view.configButton.Visible then
					view.configButton.Position = UDim2.new(0, actionSide, 0, 14)
					view.configButton.Size = UDim2.new(0, btnW, 0, 38)
					view.configButton.TextSize = 13
					view.executeButton.Position = UDim2.new(0, actionSide, 0, 60)
					view.executeButton.Size = UDim2.new(0, btnW, 0, 44)
					view.executeButton.TextSize = 14
					view.favButton.Position = UDim2.new(0, actionSide, 0, 112)
				else
					view.executeButton.Position = UDim2.new(0, actionSide, 0, 14)
					view.executeButton.Size = UDim2.new(0, btnW, 0, 44)
					view.executeButton.TextSize = 14
					view.favButton.Position = UDim2.new(0, actionSide, 0, 66)
				end
			end

			task.defer(function()
				if view.listScroll.Visible then updateListRows() end
			end)
		end

		layoutParams = function()
			local bodyW = state.win.w
			local compact = state.compact
			local tight = compact and state.win.h < 540
			local headerH = tight and 40 or (compact and 86 or 104)
			view.paramTop = headerH
			view.paramPane.Size = UDim2.new(1, 0, 1, 0)
			view.paramTopBar.Size = UDim2.new(1, 0, 0, headerH)
			view.paramTopBar.Position = UDim2.new(0, 0, 0, 0)
			local side
			local contentW
			if compact then
				side = 16
				contentW = math.max(200, bodyW - side * 2)
			else
				side = math.max(24, math.floor((bodyW - 1080) / 2))
				contentW = math.max(260, bodyW - side * 2)
			end
			if tight then
				-- Short windows keep the back link and title on one row.
				view.paramBack.Position = UDim2.new(0, side, 0, 4)
				view.paramBack.Size = UDim2.new(0, 132, 0, 28)
				view.paramBack.TextSize = 12
				view.paramTitle.Position = UDim2.new(0, side + 140, 0, 0)
				view.paramTitle.Size = UDim2.new(0, math.max(40, contentW - 140), 0, 40)
				view.paramTitle.TextSize = 18
				view.paramTitle.TextYAlignment = Enum.TextYAlignment.Center
				view.paramTitle.Visible = true
				view.paramSubtitle.Visible = false
			else
				view.paramBack.Position = UDim2.new(0, side, 0, compact and 0 or 4)
				view.paramBack.Size = UDim2.new(0, 132, 0, compact and 26 or 28)
				view.paramBack.TextSize = 12
				view.paramTitle.Position = UDim2.new(0, side, 0, compact and 28 or 36)
				view.paramTitle.Size = UDim2.new(0, contentW, 0, compact and 32 or 38)
				view.paramTitle.TextSize = compact and 24 or 28
				view.paramTitle.TextYAlignment = Enum.TextYAlignment.Top
				view.paramTitle.Visible = true
				view.paramSubtitle.Position = UDim2.new(0, side, 0, compact and 62 or 76)
				view.paramSubtitle.Size = UDim2.new(0, contentW, 0, compact and 16 or 18)
				view.paramSubtitle.TextSize = compact and 11 or 13
				view.paramSubtitle.Visible = true
				view.paramSubtitle.Text = compact
					and "所有更改都会实时反映在预览中。"
					or "调整当前指令的参数，所有更改都会实时反映在预览中。"
			end
			view.paramHeaderLine.Position = UDim2.new(0, side, 0, headerH - 1)
			view.paramHeaderLine.Size = UDim2.new(0, contentW, 0, 1)
			fitParamFooter()
		end

		layoutManual = function()
			if not view.manualCard then return end
			local W, H = view.root.AbsoluteSize.X, view.root.AbsoluteSize.Y
			local compact = state.compact
			local cardW = compact and math.max(280, W - 16) or math.min(660, W - 40)
			local cardH = compact and math.max(330, math.min(560, H - 16)) or math.min(500, H - 80)
			local x = (W - cardW) / 2
			local y
			if state.expanded then
				y = state.win.y + state.headerH + 8
			else
				y = math.max(8, (H - cardH) / 2)
			end
			y = math.min(y, math.max(8, H - cardH - 8))
			view.manualCard.Position = UDim2.new(0, x, 0, y)
			view.manualCard.Size = UDim2.new(0, cardW, 0, cardH)
			view.manualTitle.Position = UDim2.new(0, 20, 0, 12)
			view.manualClose.Position = UDim2.new(1, -86, 0, 10)
			view.manualInputRow.Position = UDim2.new(0, 16, 0, 50)
			view.manualInputRow.Size = UDim2.new(1, -32, 0, 52)
			local prefixW = clamp(measure(view.manualPrefix.Text, 14, FONT_MONO) + 20, 32, 76)
			view.manualPrefixBadge.Position = UDim2.new(0, 7, 0, 8)
			view.manualPrefixBadge.Size = UDim2.new(0, prefixW, 0, 36)
			local inputX = 7 + prefixW + 7
			view.manualInput.Position = UDim2.new(0, inputX, 0, 0)
			view.manualInput.Size = UDim2.new(1, -(inputX + 80), 1, 0)
			view.manualRun.Position = UDim2.new(1, -8, 0, 8)
			view.manualHint.Position = UDim2.new(0, 20, 0, 108)
			view.manualHint.Size = UDim2.new(1, -40, 0, 42)
			view.manualTabFill.Position = UDim2.new(0, 18, 0, 154)
			view.manualTabHistory.Position = UDim2.new(0, 88, 0, 154)
			view.manualTabHint.Position = UDim2.new(1, -20, 0, 159)
			view.manualTabHint.Visible = cardW >= 430
			local listY = 190
			local footerH = 30
			local listH = math.max(40, cardH - listY - footerH)
			view.manualList.Position = UDim2.new(0, 12, 0, listY)
			view.manualList.Size = UDim2.new(1, -24, 0, listH)
			view.manualEmpty.Position = UDim2.new(0, 24, 0, listY + math.max(0, listH * 0.35))
			view.manualEmpty.Size = UDim2.new(1, -48, 0, 46)
			view.manualFooter.Position = UDim2.new(0, 20, 1, -28)
			view.manualFooter.Size = UDim2.new(1, -40, 0, 18)
		end

		layoutDocs = function()
			if not view.docsCard then return end
			local W, H = view.root.AbsoluteSize.X, view.root.AbsoluteSize.Y
			local cardW = state.compact and math.max(280, W - 16) or math.min(820, W - 80)
			local cardH = state.compact and math.max(300, H - 16) or math.min(740, H - 80)
			view.docsCard.Position = UDim2.new(0, (W - cardW) / 2, 0, (H - cardH) / 2)
			view.docsCard.Size = UDim2.new(0, cardW, 0, cardH)
		end

		layoutPicker = function()
			local ui = view.pickerUI
			if not ui then return end
			local W, H = view.root.AbsoluteSize.X, view.root.AbsoluteSize.Y
			local opts = view.pickerOpts or {}
			local anchor = opts.anchor
			local multi = opts.multi == true
			local showSearch = ui.search.Visible == true
			local allowCustom = opts.allowCustom == true and ui.custom ~= nil
			local count = #(view.pickerOptions or {})
			local visibleRows = clamp(count, 2, 7)
			local desiredListH = visibleRows * 40 + math.max(0, visibleRows - 1) * 4 + 8
			local listY = showSearch and 54 or 8
			local footerBlock = multi and 50 or 0
			local desiredH = listY + desiredListH + footerBlock + 8
			local cardW, cardH, x, y
			if anchor then
				local ax = anchor.AbsolutePosition.X - view.root.AbsolutePosition.X
				local ay = anchor.AbsolutePosition.Y - view.root.AbsolutePosition.Y
				local aw = anchor.AbsoluteSize.X
				local ah = anchor.AbsoluteSize.Y
				cardW = clamp(aw, 260, 520)
				local belowSpace = math.max(0, H - (ay + ah + 6) - 8)
				local aboveSpace = math.max(0, ay - 6 - 8)
				local placeBelow = desiredH <= belowSpace or belowSpace >= aboveSpace
				local available = placeBelow and belowSpace or aboveSpace
				local maxH = math.max(80, H - 16)
				cardH = math.min(desiredH, maxH)
				if cardH > available and available >= 80 then
					cardH = available
				end
				if cardH < 80 then cardH = math.min(maxH, 80) end
				x = clamp(ax, 8, math.max(8, W - cardW - 8))
				y = placeBelow and (ay + ah + 6) or (ay - 6 - cardH)
				y = clamp(y, 8, math.max(8, H - cardH - 8))
			else
				cardW = math.min(420, math.max(260, W - 40))
				cardH = math.min(desiredH, math.max(120, H - 40))
				x = (W - cardW) / 2
				y = (H - cardH) / 2
			end
			ui.card.Position = UDim2.new(0, x, 0, y)
			ui.card.Size = UDim2.new(0, cardW, 0, cardH)
			if showSearch then
				ui.search.Visible = true
				ui.search.Position = UDim2.new(0, 8, 0, 8)
				ui.search.Size = UDim2.new(1, -(16 + (allowCustom and 92 or 0)), 0, 38)
				if ui.custom then
					ui.custom.Visible = allowCustom
					ui.custom.Position = UDim2.new(1, -8, 0, 8)
					ui.custom.Size = UDim2.new(0, 84, 0, 38)
				end
			else
				ui.search.Visible = false
				if ui.custom then ui.custom.Visible = false end
			end
			local listH = math.max(40, cardH - listY - footerBlock - 8)
			ui.list.Position = UDim2.new(0, 8, 0, listY)
			ui.list.Size = UDim2.new(1, -16, 0, listH)
			ui.empty.Position = UDim2.new(0, 24, 0, listY + math.max(8, listH * 0.32))
			ui.empty.Size = UDim2.new(1, -48, 0, 42)
			if ui.footer then
				ui.footer.Position = UDim2.new(0, 8, 1, -50)
				ui.footer.Size = UDim2.new(1, -16, 0, 42)
			end
		end

		layoutConfirm = function()
			local card = view.confirmCard
			if not card then return end
			local W = view.root.AbsoluteSize.X
			card.Position = UDim2.new(0.5, 0, 0.5, 0)
			card.Size = UDim2.new(0, math.min(500, W - 28), 0, 0)
		end

		updatePageVisibility = function()
			local showParams = state.page == "params"
			view.mainPane.Visible = not showParams
			view.paramPane.Visible = showParams
			if not showParams then
				if state.compact then
					local showDetail = state.mobileView == "detail" and state.selectedId ~= nil
					view.listPane.Visible = not showDetail
					view.detailPane.Visible = showDetail
					view.detailTopBar.Visible = showDetail
				else
					view.listPane.Visible = true
					view.detailPane.Visible = true
					view.detailTopBar.Visible = false
				end
			else
				view.detailTopBar.Visible = false
			end
			updateDetailActions()
			layoutMain()
			layoutParams()
			updatePageTitle()
			task.defer(function()
				if state.page == "main" and view.listPane.Visible and view.listScroll.Visible then
					updateListRows()
				end
			end)
		end

		layoutWindow = function()
			if state.animating then return end
			local W, H = view.root.AbsoluteSize.X, view.root.AbsoluteSize.Y
			if W <= 0 or H <= 0 then return end
			local compact = IsOnMobile == true or W < 900 or H < 560
			state.compact = compact
			local shellW, shellH, x, y
			if compact then
				-- Mobile is a floating window, not a full-screen page. Keeping some
				-- game visible around it also makes the drag gesture useful.
				shellW = math.min(680, math.max(260, W - 32))
				shellW = math.min(shellW, math.max(200, W - 16))
				shellH = math.min(760, math.max(260, H - 28))
				shellH = math.min(shellH, math.max(200, H - 16))
				x = (W - shellW) / 2
				y = (H - shellH) / 2
			else
				shellW = math.min(1240, W - 80)
				shellH = math.min(840, H - 72)
				x = (W - shellW) / 2
				y = (H - shellH) / 2
			end
			if state.windowPos then
				x = clamp(state.windowPos.x, 0, math.max(0, W - shellW))
				y = clamp(state.windowPos.y, 0, math.max(0, H - shellH))
				state.windowPos = { x = x, y = y }
			end
			state.win = { x = x, y = y, w = shellW, h = shellH }
			local miniMargin = compact and 14 or 22
			state.miniRect = { x = W - miniMargin - 54, y = H - miniMargin - 54, w = 54, h = 54 }
			view.miniButton.AnchorPoint = Vector2.new(1, 1)
			view.miniButton.Position = UDim2.new(1, -miniMargin, 1, -miniMargin)
			view.miniButton.Size = UDim2.new(0, 54, 0, 54)
			layoutHeader()
			if state.legacyOpen then
				view.backdrop.Visible = false
				view.shadow.Visible = false
				view.shell.Visible = false
				view.miniButton.Visible = false
				view.legacyReturn.Visible = true
			elseif state.expanded then
				-- The main codex is a floating, non-modal window. It only blocks
				-- input inside its own rectangle (the shell is Active); the game
				-- remains visible and usable around it.
				view.backdrop.Visible = false
				view.shadow.Visible = true
				view.shell.Visible = true
				view.miniButton.Visible = false
				view.legacyReturn.Visible = false
				view.shell.Position = UDim2.new(0, x, 0, y)
				view.shell.Size = UDim2.new(0, shellW, 0, shellH)
				view.shadow.Position = UDim2.new(0, x, 0, y + 8)
				view.shadow.Size = UDim2.new(0, shellW, 0, shellH)
			else
				view.backdrop.Visible = false
				view.shadow.Visible = false
				view.shell.Visible = false
				view.miniButton.Visible = true
				view.legacyReturn.Visible = false
			end
			if view.manualOverlay.Visible then layoutManual() end
			if view.docsCard then layoutDocs() end
			if view.pickerUI then layoutPicker() end
			if view.confirmCard then layoutConfirm() end
			local toastW = math.min(340, W - 20)
			view.toastArea.Size = UDim2.new(0, toastW, 0, 0)
			if compact then
				view.toastArea.AnchorPoint = Vector2.new(0.5, 0)
				view.toastArea.Position = UDim2.new(0.5, 0, 0, 12)
			else
				view.toastArea.AnchorPoint = Vector2.new(1, 0)
				view.toastArea.Position = UDim2.new(1, -22, 0, 22)
			end
			updatePageVisibility()
		end

		--------------- Execution requests ---------------

		local function hasErrors(errors)
			for _ in pairs(errors) do return true end
			return false
		end

		local function requestParamsExecution()
			local cmd = byId[view.paramCommandId or ""]
			if not cmd then return end
			local args, errors = validateCommandParams(cmd)
			updateParamPreview()
			if hasErrors(errors) then
				showToast("参数未完成", "请先修正标红的参数，再确认执行。", 4)
				return
			end
			openConfirm({
				title = "确认执行",
				body = "将调用原生命令引擎执行下面的完整指令。",
				code = buildCommandString(cmd, args, true),
				onConfirm = function()
					dispatchCommand(buildCommandString(cmd, args, false))
				end,
			})
		end

		local function requestDetailExecution(cmd)
			if not cmd then return end
			ensureCommandParams(cmd)
			local args, errors = validateCommandParams(cmd)
			if hasErrors(errors) then
				openParams(cmd)
				showToast("参数未完成", "这条指令需要先完善参数；已打开参数设置页。", 4)
				return
			end
			openConfirm({
				title = "确认执行",
				body = "将调用原生命令引擎执行下面的指令。",
				code = buildCommandString(cmd, args, true),
				onConfirm = function()
					dispatchCommand(buildCommandString(cmd, args, false))
				end,
			})
		end

		local function requestManualExecution()
			local raw = view.manualInput.Text
			local clean = manualClean(raw)
			if clean == "" then
				showToast("直接输入指令", "请输入要执行的指令。", 3)
				return
			end
			openConfirm({
				title = "确认执行",
				body = "将调用原生命令引擎执行这条原始指令。prefix、别名、参数与循环语法会原样交给执行引擎。",
				code = currentPrefix() .. clean,
				onConfirm = function()
					closeManual()
					state.manualSettingText = true
					view.manualInput.Text = ""
					state.manualSettingText = false
					dispatchCommand(clean)
				end,
				onCancel = function()
					if state.manualOpen then focusManualInput() end
				end,
			})
		end

		local function resetParamDefaults()
			local cmd = byId[view.paramCommandId or ""]
			if not cmd then return end
			local st = ensureCommandParams(cmd)
			local keepY = view.paramScroll.CanvasPosition.Y
			for i, p in ipairs(cmd.params) do
				if p.default ~= nil then
					st.values[i] = tostring(p.default)
				elseif p.type == "boolean" then
					st.values[i] = "false"
				else
					st.values[i] = ""
				end
				st.touched[i] = false
			end
			savePrefs()
			renderParamsPage()
			layoutParams()
			task.defer(function()
				view.paramScroll.CanvasPosition = Vector2.new(0, keepY)
			end)
			showToast("已恢复默认值", "参数已恢复为官方说明或官方实现中可确认的默认值。", 3)
		end

		local function toggleFavorite(cmd)
			if not cmd then return end
			state.favorites[cmd.id] = not state.favorites[cmd.id] or nil
			savePrefs()
			updateCategoryChips()
			refreshList(false, false)
			updatePageVisibility()
			showToast("常用指令", state.favorites[cmd.id] and ("已收藏 " .. cmd.zh) or ("已取消收藏 " .. cmd.zh), 2.5)
		end

		--------------- Minimize / restore to bottom-right widget ---------------

		local function closeAllOverlays()
			closeManual()
			closeDocs()
			closePicker()
			closeConfirm(false)
		end

		minimizeWindow = function()
			if state.legacyOpen or state.animating or not state.expanded then return end
			state.drag = nil
			closeAllOverlays()
			state.animating = true
			local target = state.miniRect
			if not target then
				state.animating = false
				return
			end
			view.header.Visible = false
			view.body.Visible = false
			view.shadow.Visible = false
			tween(view.shell, 0.22, {
				Position = UDim2.new(0, target.x, 0, target.y),
				Size = UDim2.new(0, target.w, 0, target.h),
				BackgroundColor3 = C.accent,
			})
			task.delay(0.24, function()
				state.animating = false
				state.expanded = false
				view.header.Visible = true
				view.body.Visible = true
				view.shell.Visible = false
				view.shadow.Visible = false
				view.backdrop.Visible = false
				view.miniButton.Visible = true
				layoutWindow()
			end)
		end

		expandWindow = function()
			if state.legacyOpen or state.animating or state.expanded then return end
			closeAllOverlays()
			state.animating = true
			local target = state.win
			local mini = state.miniRect
			view.header.Visible = false
			view.body.Visible = false
			view.shadow.Visible = false
			view.miniButton.Visible = false
			view.backdrop.Visible = false
			view.shell.Visible = true
			view.shell.BackgroundColor3 = C.accent
			view.shell.Position = UDim2.new(0, mini.x, 0, mini.y)
			view.shell.Size = UDim2.new(0, mini.w, 0, mini.h)
			tween(view.shell, 0.22, {
				Position = UDim2.new(0, target.x, 0, target.y),
				Size = UDim2.new(0, target.w, 0, target.h),
				BackgroundColor3 = C.bg,
			})
			task.delay(0.24, function()
				state.animating = false
				state.expanded = true
				view.header.Visible = true
				view.body.Visible = true
				view.shadow.Visible = true
				layoutWindow()
			end)
		end

		toggleWindow = function()
			if state.legacyOpen then return end
			if state.expanded then
				minimizeWindow()
			else
				expandWindow()
			end
		end

		openLegacy = function()
			if state.legacyOpen then return end
			closeManual()
			closeDocs()
			closePicker()
			closeConfirm(false)
			state.legacyOpen = true
			view.backdrop.Visible = false
			view.shadow.Visible = false
			view.shell.Visible = false
			view.miniButton.Visible = false
			view.legacyReturn.Visible = true
			pcall(function() legacyRoot.Visible = true end)
			pcall(function() if maximizeHolder then maximizeHolder() end end)
			showToast("经典面板", "键位、路径点、插件、主题与经典设置已保留；点击左上角可返回图鉴。", 4)
		end

		closeLegacy = function()
			if not state.legacyOpen then return end
			state.legacyOpen = false
			pcall(function() legacyRoot.Visible = false end)
			view.legacyReturn.Visible = false
			layoutWindow()
		end

		local function patchUiCommand(primary, wrapper)
			local list = cmds
			if type(list) ~= "table" then
				local ok, value = pcall(function() return cmds end)
				if ok then list = value end
			end
			if type(list) ~= "table" then return end
			for _, entry in ipairs(list) do
				if entry and entry.NAME == primary and not entry.__LY_CODEX_PATCHED then
					entry.__LY_CODEX_PATCHED = true
					local original = entry.FUNC
					if original then
						entry.FUNC = function(args, speaker)
							local result = original(args, speaker)
							pcall(wrapper)
							return result
						end
					end
					break
				end
			end
		end

		patchUiCommand("hideiy", function()
			if not state.legacyOpen then minimizeWindow() end
		end)
		patchUiCommand("showiy", function()
			if not state.legacyOpen then expandWindow() end
		end)
		for _, name in ipairs({ "logs", "chatlogs", "joinlogs", "serverinfo", "findfriendgroups", "hovername" }) do
			patchUiCommand(name, function()
				if not state.legacyOpen then openLegacy() end
			end)
		end

		--------------- Wire the interface ---------------

		updateCategoryChips()
		renderDetail(nil)
		refreshList(false, false)

		do
			local function manualInputFocused()
				if not state.manualOpen then return false end
				local ok, value = pcall(function() return view.manualInput:IsFocused() end)
				if ok and value then return true end
				local ok2, focused = pcall(function() return UserInputService:GetFocusedTextBox() end)
				return ok2 and focused == view.manualInput
			end

			view.docsButton.MouseButton1Click:Connect(function()
				safeCall(openDocs)
			end)
			view.manualButton.MouseButton1Click:Connect(function()
				safeCall(openManual)
			end)
			view.minimizeButton.MouseButton1Click:Connect(function()
				safeCall(minimizeWindow)
			end)
			view.miniButton.MouseButton1Click:Connect(function()
				safeCall(expandWindow)
			end)
			view.legacyReturn.MouseButton1Click:Connect(function()
				safeCall(closeLegacy)
			end)

			view.searchInput:GetPropertyChangedSignal("Text"):Connect(function()
				state.query = view.searchInput.Text
				local searching = trim(state.query) ~= ""
				safeCall(refreshList, true, true)
				if state.compact and state.page == "main" and searching and state.mobileView ~= "list" then
					state.mobileView = "list"
					updatePageVisibility()
				end
			end)
			view.searchInput.Focused:Connect(function()
				view.searchStroke.Color = C.accent
				view.searchStroke.Transparency = 0.65
			end)
			view.searchInput.FocusLost:Connect(function()
				view.searchStroke.Color = C.line
				view.searchStroke.Transparency = 1
			end)
			view.searchClear.MouseButton1Click:Connect(function()
				safeCall(function()
					view.searchInput.Text = ""
					task.defer(function()
						if view.searchInput then view.searchInput:CaptureFocus() end
					end)
				end)
			end)
			view.searchScope.MouseButton1Click:Connect(function()
				safeCall(function()
					state.scopeGlobal = not state.scopeGlobal
					refreshList(true, true)
				end)
			end)

			view.catLeft.MouseButton1Click:Connect(function()
				if view.catLeft:GetAttribute("Disabled") then return end
				local scroller = view.catScroller
				local step = math.max(120, scroller.AbsoluteSize.X * 0.7)
				scroller.CanvasPosition = Vector2.new(math.max(0, scroller.CanvasPosition.X - step), 0)
			end)
			view.catRight.MouseButton1Click:Connect(function()
				if view.catRight:GetAttribute("Disabled") then return end
				local scroller = view.catScroller
				local step = math.max(120, scroller.AbsoluteSize.X * 0.7)
				local maxX = math.max(0, scroller.CanvasSize.X.Offset - scroller.AbsoluteSize.X)
				scroller.CanvasPosition = Vector2.new(math.min(maxX, scroller.CanvasPosition.X + step), 0)
			end)
			view.catScroller:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
				safeCall(refreshCategoryArrows)
			end)
			view.listScroll:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
				state.listScroll = view.listScroll.CanvasPosition.Y
				safeCall(updateListRows)
			end)

			view.favButton.MouseButton1Click:Connect(function()
				local cmd = byId[state.selectedId or ""]
				if cmd then safeCall(toggleFavorite, cmd) end
			end)
			view.configButton.MouseButton1Click:Connect(function()
				local cmd = byId[state.selectedId or ""]
				if cmd and #cmd.params > 0 then safeCall(openParams, cmd) end
			end)
			view.executeButton.MouseButton1Click:Connect(function()
				local cmd = byId[state.selectedId or ""]
				if cmd then safeCall(requestDetailExecution, cmd) end
			end)
			view.detailBack.MouseButton1Click:Connect(function()
				state.mobileView = "list"
				updatePageVisibility()
				if state.compact then
					view.listPane.Position = UDim2.new(0, -24, 0, 0)
					tween(view.listPane, 0.18, { Position = UDim2.new(0, 0, 0, 0) })
				end
			end)
			view.paramBack.MouseButton1Click:Connect(function()
				safeCall(closeParams)
			end)
			view.copyButton.MouseButton1Click:Connect(function()
				safeCall(function()
					copyText(view.previewLabel.Text)
				end)
			end)
			view.resetButton.MouseButton1Click:Connect(function()
				safeCall(resetParamDefaults)
			end)
			view.paramExecuteButton.MouseButton1Click:Connect(function()
				safeCall(requestParamsExecution)
			end)

			view.manualClose.MouseButton1Click:Connect(function()
				safeCall(closeManual)
			end)
			view.manualBackdrop.MouseButton1Click:Connect(function()
				safeCall(closeManual)
			end)
			view.manualTabFill.MouseButton1Click:Connect(function()
				safeCall(function()
					state.manualHistoryMode = false
					refreshManualInput()
					focusManualInput()
				end)
			end)
			view.manualTabHistory.MouseButton1Click:Connect(function()
				safeCall(function()
					state.manualHistoryMode = true
					refreshManualInput()
					pcall(function() view.manualInput:ReleaseFocus() end)
				end)
			end)
			view.manualRun.MouseButton1Click:Connect(function()
				if view.manualRun:GetAttribute("Disabled") then return end
				safeCall(requestManualExecution)
			end)
			view.manualInput:GetPropertyChangedSignal("Text"):Connect(function()
				if not state.manualOpen or state.manualSettingText then return end
				state.manualHistoryMode = false
				state.manualHistoryIndex = 0
				state.manualDraft = view.manualInput.Text
				safeCall(refreshManualInput)
			end)
			view.manualInput.Focused:Connect(function()
				if view.manualInputStroke then
					view.manualInputStroke.Color = C.accent
					view.manualInputStroke.Transparency = 0.72
				end
			end)
			view.manualInput.FocusLost:Connect(function(enterPressed)
				if view.manualInputStroke then
					view.manualInputStroke.Color = C.line
					view.manualInputStroke.Transparency = 1
				end
				if enterPressed and state.manualOpen then
					safeCall(requestManualExecution)
				end
			end)

			-- Let the floating window be dragged by its title bar. The hit test
			-- explicitly excludes every interactive header control, so buttons,
			-- the search box and the documentation link keep their own gestures.
			local function pointInGui(gui, px, py)
				if not gui then return false end
				local position = gui.AbsolutePosition
				local size = gui.AbsoluteSize
				return px >= position.X and px <= position.X + size.X
					and py >= position.Y and py <= position.Y + size.Y
			end

			UserInputService.InputBegan:Connect(function(input)
				if state.drag then return end
				if not state.expanded or state.legacyOpen or state.animating then return end
				if state.manualOpen or (view.docsOverlay and view.docsOverlay.Visible)
					or view.pickerOverlay or view.confirmOverlay then return end
				local inputType = input.UserInputType
				if inputType ~= Enum.UserInputType.MouseButton1 and inputType ~= Enum.UserInputType.Touch then return end
				local px = input.Position and input.Position.X or 0
				local py = input.Position and input.Position.Y or 0
				if not pointInGui(view.header, px, py) then return end
				for _, control in ipairs({ view.searchBar, view.docsButton, view.manualButton, view.minimizeButton }) do
					if control and control.Visible and pointInGui(control, px, py) then return end
				end
				state.drag = {
					startX = px,
					startY = py,
					windowX = state.win.x,
					windowY = state.win.y,
				}
			end)

			UserInputService.InputChanged:Connect(function(input)
				if not state.drag then return end
				local inputType = input.UserInputType
				if inputType ~= Enum.UserInputType.MouseMovement and inputType ~= Enum.UserInputType.Touch then return end
				local px = input.Position and input.Position.X or 0
				local py = input.Position and input.Position.Y or 0
				local W = view.root.AbsoluteSize.X
				local H = view.root.AbsoluteSize.Y
				local nextX = clamp(state.drag.windowX + (px - state.drag.startX), 0, math.max(0, W - state.win.w))
				local nextY = clamp(state.drag.windowY + (py - state.drag.startY), 0, math.max(0, H - state.win.h))
				if nextX ~= state.win.x or nextY ~= state.win.y then
					state.win.x = nextX
					state.win.y = nextY
					state.windowPos = { x = nextX, y = nextY }
					view.shell.Position = UDim2.new(0, nextX, 0, nextY)
					view.shadow.Position = UDim2.new(0, nextX, 0, nextY + 8)
				end
			end)

			UserInputService.InputEnded:Connect(function(input)
				if not state.drag then return end
				local inputType = input.UserInputType
				if inputType == Enum.UserInputType.MouseButton1 or inputType == Enum.UserInputType.Touch then
					state.drag = nil
				end
			end)

			UserInputService.InputBegan:Connect(function(input)
				if input.KeyCode == Enum.KeyCode.Escape then
					if view.confirmOverlay then
						closeConfirm(true)
					elseif view.pickerOverlay then
						closePicker()
					elseif view.docsOverlay and view.docsOverlay.Visible then
						closeDocs()
					elseif state.manualOpen then
						closeManual()
					end
					return
				end
				if not state.manualOpen or not manualInputFocused() then return end
				if input.KeyCode == Enum.KeyCode.Tab then
					if not state.manualHistoryMode then safeCall(manualApplyTopSuggestion) end
				elseif input.KeyCode == Enum.KeyCode.Up or input.KeyCode == Enum.KeyCode.Down then
					local history = getManualHistory()
					if #history == 0 then return end
					local index = state.manualHistoryIndex or 0
					local target
					if input.KeyCode == Enum.KeyCode.Up then
						if index == 0 then state.manualDraft = view.manualInput.Text end
						index = math.min(#history, index + 1)
						target = tostring(history[index])
					else
						index = math.max(0, index - 1)
						target = index == 0 and tostring(state.manualDraft or "") or tostring(history[index])
					end
					state.manualHistoryIndex = index
					state.manualHistoryMode = false
					state.manualSettingText = true
					view.manualInput.Text = target
					state.manualSettingText = false
					pcall(function() view.manualInput.CursorPosition = #target + 1 end)
					safeCall(refreshManualInput)
					focusManualInput()
				end
			end)

			if IYMouse and IYMouse.KeyDown then
				IYMouse.KeyDown:Connect(function(key)
					local pfx = currentPrefix()
					if pfx == "" or tostring(key) ~= pfx then return end
					local ok, focused = pcall(function() return UserInputService:GetFocusedTextBox() end)
					if state.legacyOpen then
						if not (ok and focused) then
							pcall(function()
								if Cmdbar then Cmdbar:CaptureFocus() end
								if maximizeHolder then maximizeHolder() end
							end)
						end
						return
					end
					if ok and focused then return end
					if view.confirmOverlay or view.pickerOverlay or (view.docsOverlay and view.docsOverlay.Visible) then return end
					if state.manualOpen then
						focusManualInput()
					else
						safeCall(openManual)
					end
				end)
			end

			local layoutQueued = false
			view.root:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
				if layoutQueued then return end
				layoutQueued = true
				task.defer(function()
					layoutQueued = false
					safeCall(layoutWindow)
				end)
			end)
		end

		-- The UI is ready. Keep the original IY interface alive but hidden so that
		-- every classic feature remains available from the documentation / legacy
		-- entry. The classic prefix handler is redirected in the source patch.
		LY_CODEX_UI_ACTIVE = true
		pcall(function() _G.LY_CODEX_UI_ACTIVE = true end)
		pcall(function() legacyRoot.Visible = false end)
		pcall(function()
			for _, child in ipairs(parentGui:GetChildren()) do
				if child:IsA("TextButton") and child.Text == "IY" then
					child.Visible = false
				end
			end
		end)
		view.root.Visible = true
		local api = {
			version = DATA.meta.uiVersion,
			commands = #commands,
			categories = #categories,
			open = expandWindow,
			minimize = minimizeWindow,
			toggle = toggleWindow,
			docs = openDocs,
			legacy = openLegacy,
			returnFromLegacy = closeLegacy,
		}
		LY_CODEX_UI = api
		pcall(function() _G.LY_CODEX_UI = api end)
		pcall(function()
			if getgenv then getgenv().LY_CODEX_UI = api end
		end)
		layoutWindow()
		-- Some executors report a zero AbsoluteSize on the very first frame after
		-- a ScreenGui is created. Re-run once the engine has laid the frame out.
		task.defer(function()
			safeCall(layoutWindow)
		end)
		task.delay(0.35, function()
			safeCall(layoutWindow)
		end)
		if workspace.CurrentCamera then
			workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
				safeCall(function()
					layoutWindow()
				end)
			end)
		end

	end, function(err)
		return debug.traceback(tostring(err), 2)
	end)
	if not LY_initOk then
		if LY_rootRef then
			pcall(function() LY_rootRef.Visible = false end)
		end
		notify = LY_previousNotify
		LY_CODEX_UI_ACTIVE = nil
		LY_CODEX_UI = nil
		pcall(function() _G.LY_CODEX_UI_ACTIVE = nil end)
		pcall(function() _G.LY_CODEX_UI = nil end)
		pcall(function()
			if ScaledHolder then ScaledHolder.Visible = true end
			if Holder then Holder.Visible = true end
			if PARENT then
				for _, child in ipairs(PARENT:GetChildren()) do
					if child:IsA("TextButton") and child.Text == "IY" then child.Visible = true end
				end
			end
		end)
		warn("[LY Codex] 初始化失败：" .. tostring(LY_initErr))
		if LY_previousNotify then
			pcall(LY_previousNotify, "LY 图鉴", "界面初始化失败，已保留经典界面。\n" .. tostring(LY_initErr))
		end
	end
end)

