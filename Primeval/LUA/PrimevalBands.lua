-- =====================================================================
-- PrimevalBands.lua  -  Nomads at the Prehistoric start
--
-- Every civ starts with one Nomads unit (UNIT_PRIMEVAL_BAND).
-- The game can only place a city-founding unit on the start tile, so the
-- civ is given a Settler (Sql/Units.sql) and on its first turn that Settler
-- is swapped for Nomads here.
--
-- Nomads gather food to survive and multiply (PrimevalLife.lua) and earn
-- Campfire Lore, so the prehistoric techs and civics progress before any
-- city exists.
-- When the civ knows SHELTER every Nomads group becomes a Settler.
-- Safety net: a civ with no city at turn PRIMEVAL_WANDER_MAX has one
-- Nomads group settle anyway, so nobody is stuck.
-- City-states settle at once.
--
-- Gameplay context, MP-safe: only synced events and unit/player properties.
-- =====================================================================

local PRIMEVAL_SETTLE_TECH = "TECH_SHELTER";
local PRIMEVAL_WANDER_MAX  = 30;

local BAND    = GameInfo.Units["UNIT_PRIMEVAL_BAND"];
local SETTLER = GameInfo.Units["UNIT_SETTLER"];
local TECH    = GameInfo.Technologies[PRIMEVAL_SETTLE_TECH];

local function Log(m) print("PRIMEVAL_BANDS: " .. tostring(m)); end

if BAND == nil or SETTLER == nil then
	Log("nomads or settler unit missing - inactive");
	return;
end

local function Notify(playerID, x, y, titleKey, bodyKey)
	local pPlayer = Players[playerID];
	if pPlayer == nil or not pPlayer:IsHuman() then return; end
	local n = GameInfo.Notifications["NOTIFICATION_USER_DEFINED_1"];
	if n then
		NotificationManager.SendNotification(playerID, n.Hash,
			Locale.Lookup(titleKey), Locale.Lookup(bodyKey), x, y);
	end
end

-- Replace one unit with another on the same tile.
local function Swap(pPlayer, pUnit, newIndex)
	local x, y = pUnit:GetX(), pUnit:GetY();
	pcall(function() UnitManager.Kill(pUnit, false); end);
	local pNew = nil;
	pcall(function() pNew = pPlayer:GetUnits():Create(newIndex, x, y); end);
	return pNew;
end

local function PrimevalStartTurn()
	local st = Game:GetProperty("PRIMEVAL_StartTurn");
	if st == nil then
		local ok, v = pcall(function() return GameConfiguration.GetStartTurn(); end);
		st = (ok and type(v) == "number") and v or Game.GetCurrentGameTurn();
		Game:SetProperty("PRIMEVAL_StartTurn", st);
	end
	return st;
end

local function UnitsOfType(pPlayer, index)
	local list = {};
	for _, pUnit in pPlayer:GetUnits():Members() do
		if pUnit:GetType() == index then table.insert(list, pUnit); end
	end
	return list;
end

-- First turn: the starting Settler becomes Nomads (major civs, before any city).
local function StartSwap(playerID)
	local pPlayer = Players[playerID];
	if pPlayer == nil or pPlayer:IsBarbarian() then return; end   -- majors and city-states
	if pPlayer:GetProperty("PL_StartSwap") == 1 then return; end
	if Game.GetCurrentGameTurn() - PrimevalStartTurn() > 1 then
		pPlayer:SetProperty("PL_StartSwap", 1);   -- old save / late join: leave it alone
		return;
	end
	if pPlayer:GetCities():GetCount() > 0 then return; end
	local settlers = UnitsOfType(pPlayer, SETTLER.Index);
	if #settlers == 0 then return; end   -- units not placed yet: try again next call
	pPlayer:SetProperty("PL_StartSwap", 1);
	for _, pUnit in ipairs(settlers) do
		if Swap(pPlayer, pUnit, BAND.Index) then
			Log("p" .. playerID .. " starts as Nomads");
		end
	end
end

-- Shelter: every Nomads group settles down (called the moment Shelter is learned).
local function SettleAll(playerID)
	local pPlayer = Players[playerID];
	if pPlayer == nil or pPlayer:IsBarbarian() then return; end
	if pPlayer:IsMajor() and TECH ~= nil and not pPlayer:GetTechs():HasTech(TECH.Index) then return; end
	for _, pUnit in ipairs(UnitsOfType(pPlayer, BAND.Index)) do
		local x, y = pUnit:GetX(), pUnit:GetY();
		if Swap(pPlayer, pUnit, SETTLER.Index) then
			Notify(playerID, x, y, "LOC_PRIMEVAL_BAND_SETTLES_TITLE", "LOC_PRIMEVAL_BAND_SETTLES_BODY");
			Log("p" .. playerID .. " nomads settled at " .. x .. "," .. y);
		end
	end
	-- no Nomads left: clear their meal tags (UI/PrimevalUI.lua)
	if ExposedMembers and ExposedMembers.PrimevalNomads and #UnitsOfType(pPlayer, BAND.Index) == 0 then
		ExposedMembers.PrimevalNomads[playerID] = {};
		ExposedMembers.PrimevalNomadsVersion = (ExposedMembers.PrimevalNomadsVersion or 0) + 1;
	end
end
if ExposedMembers then ExposedMembers.PrimevalSettleAll = SettleAll; end   -- PrimevalLife.lua calls this when it finishes Shelter

-- City-states wait as Nomads until the first civ learns Shelter.
local function AnyMajorKnowsShelter()
	if TECH == nil then return true; end
	for _, id in ipairs(PlayerManager.GetAliveMajorIDs()) do
		if Players[id]:GetTechs():HasTech(TECH.Index) then return true; end
	end
	return false;
end

local function OnPlayerTurnStarted(playerID)
	local pPlayer = Players[playerID];
	if pPlayer == nil or pPlayer:IsBarbarian() then return; end

	StartSwap(playerID);

	local nomads = UnitsOfType(pPlayer, BAND.Index);
	if #nomads == 0 then return; end

	local turn = Game.GetCurrentGameTurn() - PrimevalStartTurn() + 1;
	local knowsShelter = (TECH == nil) or pPlayer:GetTechs():HasTech(TECH.Index);

	if not pPlayer:IsMajor() then
		if AnyMajorKnowsShelter() or turn >= PRIMEVAL_WANDER_MAX then SettleAll(playerID); end
	elseif knowsShelter then
		SettleAll(playerID);
	elseif turn >= PRIMEVAL_WANDER_MAX and pPlayer:GetCities():GetCount() == 0
	       and #UnitsOfType(pPlayer, SETTLER.Index) == 0 then
		-- Safety net: one group settles so the civ gets its first city.
		local pUnit = nomads[1];
		local x, y = pUnit:GetX(), pUnit:GetY();
		if Swap(pPlayer, pUnit, SETTLER.Index) then
			Notify(playerID, x, y, "LOC_PRIMEVAL_BAND_SETTLES_TITLE", "LOC_PRIMEVAL_BAND_FORCED_BODY");
			Log("p" .. playerID .. " nomads forced to settle at turn " .. turn);
		end
	end
end

GameEvents.PlayerTurnStarted.Add(OnPlayerTurnStarted);
-- Shelter learned: settle once the engine has finished its current events
-- (swapping units inside the research event is unsafe).
local m_SettleQueue = {};
pcall(function() Events.ResearchCompleted.Add(function(playerID, techIndex)
	if TECH ~= nil and techIndex == TECH.Index then
		m_SettleQueue[playerID] = true;
		-- first civ with Shelter: the city-states settle too
		pcall(function() for _, id in ipairs(PlayerManager.GetAliveMinorIDs()) do m_SettleQueue[id] = true; end end);
	end
end); end);
pcall(function() Events.GameCoreEventPublishComplete.Add(function()
	if next(m_SettleQueue) == nil then return; end
	if ExposedMembers and ExposedMembers.PrimevalInTurnLoop then return; end
	local q = m_SettleQueue; m_SettleQueue = {};
	for pid in pairs(q) do pcall(function() SettleAll(pid); end); end
end); end);

-- Also swap at load, so the AI cannot found a city with the start Settler first.
local startIDs = PlayerManager.GetAliveMajorIDs();
pcall(function() for _, id in ipairs(PlayerManager.GetAliveMinorIDs()) do table.insert(startIDs, id); end end);
for _, playerID in ipairs(startIDs) do
	pcall(function() StartSwap(playerID); end);
end

Log("loaded (Nomads settle with " .. PRIMEVAL_SETTLE_TECH .. "; one forced at turn " .. PRIMEVAL_WANDER_MAX .. ")");
