-- =====================================================================
-- PrimevalUI.lua  -  UI context, no visible controls.
-- Before the first city the gameplay scripts cannot always see which tech
-- and civic a human picked, so Campfire Lore and foraging had nothing to
-- add progress to. This sends the choice over whenever it may change.
-- =====================================================================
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
