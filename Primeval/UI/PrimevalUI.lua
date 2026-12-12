-- =====================================================================
-- PrimevalUI.lua  -  UI context, no visible controls.
-- Before the first city the gameplay scripts cannot always see which tech
-- and civic a human picked, so Campfire Lore and foraging had nothing to
-- add progress to. This sends the choice over whenever it may change.
-- =====================================================================
include("InstanceManager");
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
-- Meal tag under each of the local player's Nomads: "[ICON_Food] meals".
-- Reads only plain numbers that PrimevalLife.lua publishes in
-- ExposedMembers.PrimevalNomads; it never touches live units (reading the
-- unit list from here every half second crashed the game).
-- ---------------------------------------------------------------------
local m_LabelIM = InstanceManager:new("NomadLabel", "Anchor", Controls.NomadLabels);
local m_Timer, m_Version = 0, -1;

local function RefreshNomadLabels()
	local ver = ExposedMembers and ExposedMembers.PrimevalNomadsVersion or 0;
	if ver == m_Version then return; end
	m_Version = ver;
	m_LabelIM:ResetInstances();
	local pid = Game.GetLocalPlayer();
	local all = ExposedMembers and ExposedMembers.PrimevalNomads;
	local list = (all and pid ~= nil and pid >= 0) and all[pid] or nil;
	if list == nil then return; end
	for _, n in ipairs(list) do
		local inst = m_LabelIM:GetInstance();
		local wx, wy, wz = UI.GridToWorld(n.x, n.y);
		inst.Anchor:SetWorldPositionVal(wx, wy, wz);
		inst.Text:SetText("[ICON_Food]" .. tostring(n.meals));
		inst.Back:SetToolTipString(Locale.Lookup("LOC_PRIMEVAL_NOMAD_LABEL_TT", n.meals, n.food));
	end
end

-- ---------------------------------------------------------------------
-- Prehistoric dates. The engine always counts from 4000 BC at turn 1 (it
-- ignores StartEras.Year when that is earlier), so the date in the top panel
-- is rewritten here: 12,000 BC at turn 1, longer steps early on, and back on
-- the game's own dates at 500 AD. Display only: turns and game length stay.
-- ---------------------------------------------------------------------
local START_YEAR = -12000;
local DATE_STEPS = { {45, 125}, {30, 100}, {25, 85}, {35, 50} };   -- {turns, years a turn}, Standard speed
local DATE_TURNS = 135;                                             -- turns in DATE_STEPS
-- turns until the game's own calendar reaches 500 AD, by game speed
local JOIN_TURNS = {
	GAMESPEED_ONLINE = 70, GAMESPEED_QUICK = 90, GAMESPEED_STANDARD = 135,
	GAMESPEED_EPIC = 620 / 3, GAMESPEED_MARATHON = 400,
};
local m_JoinTurns = nil;   -- false: leave the dates alone
local m_DateLabel = nil;

local function FindJoinTurns()
	local era   = GameInfo.Eras[GameConfiguration.GetStartEra()];
	local speed = GameInfo.GameSpeeds[GameConfiguration.GetGameSpeedType()];
	if era == nil or era.EraType ~= "ERA_PREHISTORIC" or speed == nil then return false; end
	return JOIN_TURNS[speed.GameSpeedType] or false;
end

-- Year on a turn (negative = BC), or nil once the game's own dates take over.
local function PrehistoricYear(turn, joinTurns)
	local left = turn - 1;
	if left < 0 or left >= joinTurns then return nil; end
	left = left * DATE_TURNS / joinTurns;
	local year = START_YEAR;
	for _, step in ipairs(DATE_STEPS) do
		local n = math.min(left, step[1]);
		year = year + n * step[2];
		left = left - n;
	end
	year = math.floor(year / 5 + 0.5) * 5;
	return year == 0 and 1 or year;
end

local function RefreshDate()
	if m_JoinTurns == nil then m_JoinTurns = FindJoinTurns(); end
	if not m_JoinTurns then return; end
	local year = PrehistoricYear(Game.GetCurrentGameTurn(), m_JoinTurns);
	if year == nil then return; end
	if m_DateLabel == nil then m_DateLabel = ContextPtr:LookUpControl("/InGame/TopPanel/CurrentDate"); end
	if m_DateLabel == nil then return; end
	m_DateLabel:SetText(Locale.Lookup(year < 0 and "LOC_TIME_BC" or "LOC_TIME_AD", math.abs(year)));
end

ContextPtr:SetUpdate(function(dt)
	m_Timer = m_Timer + (dt or 0);
	if m_Timer < 0.5 then return; end
	m_Timer = 0;
	pcall(RefreshNomadLabels);
	pcall(RefreshDate);
end);
