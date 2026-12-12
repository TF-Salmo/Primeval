-- =====================================================================
-- PrimevalUI.lua  -  UI context, no visible controls.
-- Before the first city the gameplay scripts cannot always see which tech
-- and civic a human picked, so Campfire Lore and foraging had nothing to
-- add progress to. This sends the choice over whenever it may change.
-- =====================================================================
include("InstanceManager");
include("PrimevalDates");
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

-- Date in the top panel (see PrimevalDates.lua). Rewritten from here so it works
-- whichever mod supplies the top panel.
local m_DateLabel = nil;
local function RefreshDate()
	local date = PrimevalYearStr and PrimevalYearStr(Game.GetCurrentGameTurn());
	if date == nil then return; end
	if m_DateLabel == nil then m_DateLabel = ContextPtr:LookUpControl("/InGame/TopPanel/CurrentDate"); end
	if m_DateLabel ~= nil then m_DateLabel:SetText(date); end
end

ContextPtr:SetUpdate(function(dt)
	m_Timer = m_Timer + (dt or 0);
	if m_Timer < 0.5 then return; end
	m_Timer = 0;
	pcall(RefreshNomadLabels);
	pcall(RefreshDate);
end);
