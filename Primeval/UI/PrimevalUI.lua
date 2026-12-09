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
-- Meal counter: a small "[ICON_Food] meals eaten" tag under each of the
-- local player's Nomads (unit property PL_MealsEaten, set by PrimevalLife).
-- Hover it to see the food store. Refreshed twice a second.
-- ---------------------------------------------------------------------
local BAND = GameInfo.Units["UNIT_PRIMEVAL_BAND"];
local m_LabelIM = InstanceManager:new("NomadLabel", "Anchor", Controls.NomadLabels);
local m_Timer = 0;

local function RefreshNomadLabels()
	m_LabelIM:ResetInstances();
	local pid = Game.GetLocalPlayer();
	local p = (pid ~= nil and pid >= 0) and Players[pid] or nil;
	if p == nil or BAND == nil then return; end
	for _, u in p:GetUnits():Members() do
		if u:GetType() == BAND.Index and u:GetX() >= 0 then
			local meals, food = 0, 0;
			pcall(function() meals = u:GetProperty("PL_MealsEaten") or 0; food = u:GetProperty("PL_Food") or 0; end);
			local inst = m_LabelIM:GetInstance();
			local wx, wy, wz = UI.GridToWorld(u:GetX(), u:GetY());
			inst.Anchor:SetWorldPositionVal(wx, wy, wz);
			inst.Text:SetText("[ICON_Food]" .. tostring(meals));
			inst.Back:SetToolTipString(Locale.Lookup("LOC_PRIMEVAL_NOMAD_LABEL_TT", meals, food));
		end
	end
end

ContextPtr:SetUpdate(function(dt)
	m_Timer = m_Timer + (dt or 0);
	if m_Timer < 0.5 then return; end
	m_Timer = 0;
	pcall(RefreshNomadLabels);
end);
