-- =====================================================================
-- PrimevalUI.lua  -  UI context: Nomads tags and sounds, campfire meetings,
-- prehistoric date, and the research/civic choice for the gameplay scripts.
-- Before the first city the gameplay scripts cannot always see which tech
-- and civic a human picked, so Campfire Lore and foraging had nothing to
-- add progress to. This sends the choice over whenever it may change.
-- =====================================================================
include("InstanceManager");
include("PrimevalDates");
include("PopupDialog");
local m_lastTech, m_lastCivic = nil, nil;

local function SendTargets(force)
	local pid = Game.GetLocalPlayer();
	if pid == nil or pid < 0 then return; end
	local p = Players[pid];
	if p == nil or not p:IsHuman() then return; end
	local tech, civic = -1, -1;
	pcall(function() tech  = p:GetTechs():GetResearchingTech() or -1; end);
	pcall(function() civic = p:GetCulture():GetProgressingCivic() or -1; end);
	if not force and tech == m_lastTech and civic == m_lastCivic then return; end
	m_lastTech, m_lastCivic = tech, civic;
	local ok, err = pcall(function()
		UI.RequestPlayerOperation(pid, PlayerOperations.EXECUTE_SCRIPT,
			{ OnStart = "PrimevalTargets", Tech = tech, Civic = civic });
	end);
	if not ok then print("PRIMEVAL_UI: ERROR " .. tostring(err)); end
end

local function OnAny() SendTargets(false); end
local function OnPlayer(playerID) if playerID == Game.GetLocalPlayer() then SendTargets(false); end end

Events.LoadScreenClose.Add(function() SendTargets(true); end);
Events.LocalPlayerTurnBegin.Add(OnAny);
Events.LocalPlayerTurnEnd.Add(OnAny);
Events.ResearchChanged.Add(OnPlayer);
Events.CivicChanged.Add(OnPlayer);
pcall(function() Events.ResearchQueueChanged.Add(OnPlayer); end);
pcall(function() Events.CivicQueueChanged.Add(OnPlayer); end);
print("PRIMEVAL_UI: loaded");

-- ---------------------------------------------------------------------
-- Tag under each of the local player's Nomads: meals eaten, then the food
-- store against what the group needs to split ("9/12"; orange = full, no room).
-- Reads only plain numbers that PrimevalLife.lua publishes in
-- ExposedMembers.PrimevalNomads; it never touches live units (reading the
-- unit list from here every half second crashed the game).
-- ---------------------------------------------------------------------
local m_LabelIM = InstanceManager:new("NomadLabel", "Anchor", Controls.NomadLabels);
local m_Timer, m_Version = 0, -1;

-- Stock sounds: no 2D eating sound exists, so a meal uses the health cue and a
-- new group the population cue. The first look at a player only takes the counts.
local SOUND_MEAL      = "Receive_HP_Boost";
local SOUND_NEW_GROUP = "Receive_Population";
local m_Heard = {};
local function PlayNomadSounds(pid, groups)
	local meals = ExposedMembers.PrimevalMeals and ExposedMembers.PrimevalMeals[pid] or 0;
	local last = m_Heard[pid];
	m_Heard[pid] = { meals = meals, groups = groups };
	if last == nil then return; end
	if last.groups > 0 and groups > last.groups then UI.PlaySound(SOUND_NEW_GROUP);
	elseif meals > last.meals then UI.PlaySound(SOUND_MEAL); end
end

-- Floating text over the eaten tile, for example "[Citrus] +6 [Food]".
local function ShowMeals(pid, lastMeals)
	local shown = ExposedMembers.PrimevalMealText and ExposedMembers.PrimevalMealText[pid] or {};
	for _, m in ipairs(shown) do
		if m.n > lastMeals then
			UI.AddWorldViewText(EventSubTypes.PLOT, "[ICON_" .. m.resource .. "] +" .. m.food .. " [ICON_Food]", m.x, m.y, 0);
		end
	end
end

local function RefreshNomadLabels()
	local ver = ExposedMembers and ExposedMembers.PrimevalNomadsVersion or 0;
	if ver == m_Version then return; end
	m_Version = ver;
	m_LabelIM:ResetInstances();
	local pid = Game.GetLocalPlayer();
	local all = ExposedMembers and ExposedMembers.PrimevalNomads;
	local list = (all and pid ~= nil and pid >= 0) and all[pid] or nil;
	if list == nil then return; end
	local heard = m_Heard[pid];
	pcall(PlayNomadSounds, pid, #list);
	if heard == nil then print("PRIMEVAL_UI: Nomad tags on (" .. #list .. ")"); end
	if heard ~= nil then pcall(ShowMeals, pid, heard.meals); end
	for _, n in ipairs(list) do
		local inst = m_LabelIM:GetInstance();
		local wx, wy, wz = UI.GridToWorld(n.x, n.y);
		inst.Anchor:SetWorldPositionVal(wx, wy, wz);
		inst.Text:SetText("[ICON_Food]" .. tostring(n.meals));
		local need = n.need or 0;
		local store = math.min(n.food, need);
		inst.Growth:SetText((n.full and "[COLOR:255,170,60,255]" or "") .. store .. "/" .. need .. (n.full and "[ENDCOLOR]" or ""));
		local tip = Locale.Lookup("LOC_PRIMEVAL_NOMAD_LABEL_TT", n.meals, store, need);
		if n.full then tip = tip .. "[NEWLINE]" .. Locale.Lookup("LOC_PRIMEVAL_NOMAD_LABEL_FULL"); end
		inst.Back:SetToolTipString(tip);
	end
end

-- ---------------------------------------------------------------------
-- Campfire meeting: first contact while either people has no city yet
-- (sent by PrimevalDiplomacyActionView.lua instead of the leader screen).
-- ---------------------------------------------------------------------
local m_Meetings, m_MeetingOpen = {}, false;
local ShowNextMeeting;

local function ChooseMeeting(other, choice)
	m_MeetingOpen = false;
	local ok, err = pcall(function()
		UI.RequestPlayerOperation(Game.GetLocalPlayer(), PlayerOperations.EXECUTE_SCRIPT,
			{ OnStart = "PrimevalMeeting", Other = other, Choice = choice });
	end);
	if not ok then print("PRIMEVAL_UI: ERROR " .. tostring(err)); end
	ShowNextMeeting();
end

ShowNextMeeting = function()
	if m_MeetingOpen or #m_Meetings == 0 then return; end
	local other = table.remove(m_Meetings, 1);
	local people = Locale.Lookup(PlayerConfigurations[other]:GetCivilizationShortDescription());
	local body = Players[other]:GetCities():GetCount() > 0 and "LOC_PRIMEVAL_MEET_VILLAGE_BODY" or "LOC_PRIMEVAL_MEET_NOMADS_BODY";
	m_MeetingOpen = true;
	local popup = PopupDialogInGame:new("PrimevalMeeting");
	popup:AddTitle(Locale.ToUpper(Locale.Lookup("LOC_PRIMEVAL_MEET_TITLE")));
	popup:AddText(Locale.Lookup(body, people));
	popup:AddDefaultButton(Locale.Lookup("LOC_PRIMEVAL_MEET_STORIES"), function() ChooseMeeting(other, 1); end);
	popup:AddCustomButton(Locale.Lookup("LOC_PRIMEVAL_MEET_TOOLS"), function() ChooseMeeting(other, 2); end);
	popup:Open();
end

LuaEvents.Primeval_NomadsMeet.Add(function(other)
	table.insert(m_Meetings, other);
	local ok, err = pcall(ShowNextMeeting);
	if not ok then m_MeetingOpen = false; print("PRIMEVAL_UI: ERROR " .. tostring(err)); end
end);

-- Date in the top panel (see PrimevalDates.lua). Rewritten from here so it works
-- whichever mod supplies the top panel.
local m_DateLabel = nil;
local function RefreshDate()
	local date = PrimevalYearStr and PrimevalYearStr(Game.GetCurrentGameTurn());
	if date == nil then return; end
	if m_DateLabel == nil then m_DateLabel = ContextPtr:LookUpControl("/InGame/TopPanel/CurrentDate"); end
	if m_DateLabel ~= nil then m_DateLabel:SetText(date); end
end

local m_LastError = nil;
ContextPtr:SetUpdate(function(dt)
	m_Timer = m_Timer + (dt or 0);
	if m_Timer < 0.5 then return; end
	m_Timer = 0;
	local ok, err = pcall(RefreshNomadLabels);
	if not ok and err ~= m_LastError then m_LastError = err; print("PRIMEVAL_UI: ERROR " .. tostring(err)); end
	pcall(RefreshDate);
end);

-- The game loads added interface files hidden, and a hidden context gets no
-- updates and draws nothing: no tags, meal text, sounds or date.
ContextPtr:SetHide(false);
-- The tags belong with the unit flags, so panels and full screens cover them.
Events.LoadScreenClose.Add(function()
	local world = ContextPtr:LookUpControl("/InGame/WorldViewControls");
	if world ~= nil then pcall(function() Controls.NomadLabels:ChangeParent(world); end); end
end);
