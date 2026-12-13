-- =====================================================================
-- PrimevalWorld.lua  -  world pacing for prehistory (see ../DESIGN.md section 8)
--   Goody huts   hidden at the start; they appear once the first people
--                know Shelter (or after HUTS_TURN turns).
--   Barbarians   no camps until a city has stood RAIDER_DELAY turns
--                (or after RAIDERS_TURN turns) and half the civs know
--                Hunting; no barbarian ships until
--                someone has learned Sailing (the Maori start with it for
--                free, which does not count).
-- Gameplay context. State in Game properties.
-- =====================================================================

local HUTS_TURN     = 30;   -- huts appear by this turn at the latest
local RAIDER_DELAY  = 10;   -- turns after the first city before camps may appear
local RAIDERS_TURN  = 50;   -- camps may appear by this turn at the latest

local HUT  = GameInfo.Improvements["IMPROVEMENT_GOODY_HUT"];
local CAMP = GameInfo.Improvements["IMPROVEMENT_BARBARIAN_CAMP"];

local function Log(m) print("PRIMEVAL_WORLD: " .. tostring(m)); end

local function Elapsed()
	local st = Game:GetProperty("PRIMEVAL_StartTurn");
	if st == nil then
		local ok, v = pcall(function() return GameConfiguration.GetStartTurn(); end);
		st = (ok and type(v) == "number") and v or Game.GetCurrentGameTurn();
		Game:SetProperty("PRIMEVAL_StartTurn", st);
	end
	return Game.GetCurrentGameTurn() - st + 1;
end

local function NotifyAll(titleTag, bodyTag)
	local n = GameInfo.Notifications["NOTIFICATION_USER_DEFINED_2"] or GameInfo.Notifications["NOTIFICATION_USER_DEFINED_1"];
	if n == nil then return; end
	for _, id in ipairs(PlayerManager.GetAliveMajorIDs()) do
		if Players[id]:IsHuman() then
			pcall(function() NotificationManager.SendNotification(id, n.Hash, Locale.Lookup(titleTag), Locale.Lookup(bodyTag), -1, -1); end);
		end
	end
end

local function AnyMajorHasTech(techType)
	local t = GameInfo.Technologies[techType];
	if t == nil then return false; end
	for _, id in ipairs(PlayerManager.GetAliveMajorIDs()) do
		if Players[id]:GetTechs():HasTech(t.Index) then return true; end
	end
	return false;
end

-- True once a major has the tech AND every tech leading to it. A tech granted at
-- the start (Kupe's Sailing) does not count until its civ catches up.
local function AnyMajorLearned(techType)
	local t = GameInfo.Technologies[techType];
	if t == nil then return false; end
	local need = { t.Index };
	for row in GameInfo.TechnologyPrereqs() do
		if row.Technology == techType then
			local pre = GameInfo.Technologies[row.PrereqTech];
			if pre ~= nil then table.insert(need, pre.Index); end
		end
	end
	for _, id in ipairs(PlayerManager.GetAliveMajorIDs()) do
		local techs, all = Players[id]:GetTechs(), true;
		for _, index in ipairs(need) do
			if not techs:HasTech(index) then all = false; break; end
		end
		if all then return true; end
	end
	return false;
end

-- Barbarians know a tech once half the major civs do (BARBARIAN_TECH_PERCENT).
-- Before Hunting they have no Warriors, so a new camp would stand empty.
local function HalfKnow(techType)
	local t = GameInfo.Technologies[techType];
	if t == nil then return true; end
	local n, k = 0, 0;
	for _, id in ipairs(PlayerManager.GetAliveMajorIDs()) do
		n = n + 1;
		if Players[id]:GetTechs():HasTech(t.Index) then k = k + 1; end
	end
	return k * 2 >= n;
end

local function AnyMajorHasCity()
	for _, id in ipairs(PlayerManager.GetAliveMajorIDs()) do
		if Players[id]:GetCities():GetCount() > 0 then return true; end
	end
	return false;
end

local function SetImprovement(plot, idx)
	return pcall(function() ImprovementBuilder.SetImprovementType(plot, idx, -1); end);
end

-- ---------------------------------------------------------------------
-- Goody huts
-- ---------------------------------------------------------------------
local function HideHuts()
	if HUT == nil or Game:GetProperty("PRIMEVAL_HutsState") ~= nil then return; end
	local list = {};
	for i = 0, Map.GetPlotCount() - 1 do
		local plot = Map.GetPlotByIndex(i);
		if plot and plot:GetImprovementType() == HUT.Index and SetImprovement(plot, -1) then
			table.insert(list, i);
		end
	end
	Game:SetProperty("PRIMEVAL_Huts", table.concat(list, ","));
	Game:SetProperty("PRIMEVAL_HutsState", 1);
	Log("hid " .. #list .. " goody huts until Shelter");
end

local function RestoreHuts()
	if HUT == nil or Game:GetProperty("PRIMEVAL_HutsState") ~= 1 then return; end
	if not (AnyMajorHasTech("TECH_SHELTER") or Elapsed() >= HUTS_TURN) then return; end
	local placed = 0;
	for s in string.gmatch(Game:GetProperty("PRIMEVAL_Huts") or "", "%d+") do
		local plot = Map.GetPlotByIndex(tonumber(s));
		if plot and plot:GetImprovementType() < 0 and plot:GetResourceType() < 0
		   and not plot:IsCity() and not plot:IsOwned() and #(Units.GetUnitsInPlot(plot) or {}) == 0 then
			if SetImprovement(plot, HUT.Index) then placed = placed + 1; end
		end
	end
	Game:SetProperty("PRIMEVAL_HutsState", 2);
	NotifyAll("LOC_PRIMEVAL_HUTS_TITLE", "LOC_PRIMEVAL_HUTS_BODY");
	Log("restored " .. placed .. " goody huts");
end

-- ---------------------------------------------------------------------
-- Barbarians
-- ---------------------------------------------------------------------
local function RaidersAllowed()
	if Game:GetProperty("PRIMEVAL_Raiders") == 1 then return true; end
	local first = Game:GetProperty("PRIMEVAL_FirstCityTurn");
	if first == nil and AnyMajorHasCity() then
		first = Elapsed();
		Game:SetProperty("PRIMEVAL_FirstCityTurn", first);
	end
	if ((first ~= nil and Elapsed() - first >= RAIDER_DELAY) or Elapsed() >= RAIDERS_TURN) and HalfKnow("TECH_HUNTING") then
		Game:SetProperty("PRIMEVAL_Raiders", 1);
		NotifyAll("LOC_PRIMEVAL_RAIDERS_TITLE", "LOC_PRIMEVAL_RAIDERS_BODY");
		Log("barbarian camps allowed from turn " .. Elapsed());
		return true;
	end
	return false;
end

local function ShipsAllowed()
	if Game:GetProperty("PRIMEVAL_BarbShips") == 1 then return true; end
	if not AnyMajorLearned("TECH_SAILING") then return false; end
	Game:SetProperty("PRIMEVAL_BarbShips", 1);
	Log("barbarian ships allowed from turn " .. Elapsed());
	return true;
end

local function HoldBackBarbarians()
	local campsOK = RaidersAllowed();
	local shipsOK = ShipsAllowed();
	if campsOK and shipsOK then return; end

	if not campsOK and CAMP ~= nil then
		for i = 0, Map.GetPlotCount() - 1 do
			local plot = Map.GetPlotByIndex(i);
			if plot and plot:GetImprovementType() == CAMP.Index then SetImprovement(plot, -1); end
		end
	end
	for id = 0, 63 do
		local p = Players[id];
		if p and p:IsBarbarian() then
			local doomed = {};
			for _, u in p:GetUnits():Members() do
				local info = GameInfo.Units[u:GetType()];
				local sea = info and info.Domain == "DOMAIN_SEA";
				if (sea and not shipsOK) or ((not sea) and not campsOK) then table.insert(doomed, u); end
			end
			for _, u in ipairs(doomed) do pcall(function() UnitManager.Kill(u); end); end
		end
	end
end

local function Try(name, fn)
	local ok, err = pcall(fn);
	if not ok then Log("ERROR " .. name .. ": " .. tostring(err)); end
end
local function OnTurn()
	Try("HideHuts", HideHuts);
	Try("RestoreHuts", RestoreHuts);
	Try("HoldBackBarbarians", HoldBackBarbarians);
end
GameEvents.OnGameTurnStarted.Add(OnTurn);
-- The game adds its camp and ship for the turn after OnGameTurnStarted, so clear
-- them again before a human sees them.
GameEvents.PlayerTurnStarted.Add(function(playerID)
	local p = Players[playerID];
	if p and p:IsHuman() then Try("HoldBackBarbarians", HoldBackBarbarians); end
end);
OnTurn();   -- also at load (turn 1 of a new game)

Log("loaded");
