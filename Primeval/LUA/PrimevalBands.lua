-- =====================================================================
-- PrimevalBands.lua  -  Wandering Bands at the Prehistoric start
-- Adapted from the idea of the Prehistoric Era mod's Nomadic Start.
--
-- Every civ starts with a Wandering Band instead of a Settler.
-- A band roams freely and earns Campfire Lore (PrimevalLife.lua), so the
-- prehistoric techs progress before any city exists.
-- A band grows by eating what it lands on (Band Growth, PrimevalLife.lua):
-- Family -> Clan -> Tribe -> Great Tribe (unit property PL_Size).
-- It settles (becomes a Settler on the same tile) when it is ready:
--   * a Tribe (size 3+), or a Clan (size 2) whose civ knows SHELTER, and
--   * a human's band rests a turn (starts a turn where it started the last);
--     AI bands settle as soon as they are ready.
-- Safety net: any band still wandering at turn PRIMEVAL_WANDER_MAX settles.
-- City-states settle at once. The band's size is kept in player property
-- PL_SettleSize: the first city starts with Tribe 2 / Great Tribe 3 pop.
--
-- Gameplay context, MP-safe: only synced events and unit properties.
-- =====================================================================

local PRIMEVAL_SETTLE_TECH = "TECH_SHELTER";
local PRIMEVAL_WANDER_MAX  = 30;
local SIZE_TRIBE = 3;
local SIZE_CLAN  = 2;

local BAND    = GameInfo.Units["UNIT_PRIMEVAL_BAND"];
local SETTLER = GameInfo.Units["UNIT_SETTLER"];
local TECH    = GameInfo.Technologies[PRIMEVAL_SETTLE_TECH];

local function Log(m) print("PRIMEVAL_BANDS: " .. tostring(m)); end

if BAND == nil or SETTLER == nil then
	Log("band or settler unit missing - inactive");
	return;
end

local function Notify(playerID, x, y)
	local pPlayer = Players[playerID];
	if pPlayer == nil or not pPlayer:IsHuman() then return; end
	local n = GameInfo.Notifications["NOTIFICATION_USER_DEFINED_1"];
	if n then
		NotificationManager.SendNotification(playerID, n.Hash,
			Locale.Lookup("LOC_PRIMEVAL_BAND_SETTLES_TITLE"),
			Locale.Lookup("LOC_PRIMEVAL_BAND_SETTLES_BODY"), x, y);
	end
end

local function SettleBand(playerID, pPlayer, pUnit)
	local x, y = pUnit:GetX(), pUnit:GetY();
	local damage = pUnit:GetDamage();
	local size = pUnit:GetProperty("PL_Size") or 1;
	if size > (pPlayer:GetProperty("PL_SettleSize") or 0) then pPlayer:SetProperty("PL_SettleSize", size); end
	pcall(function() UnitManager.Kill(pUnit); end);
	local pSettler = pPlayer:GetUnits():Create(SETTLER.Index, x, y);
	if pSettler then pSettler:SetDamage(damage); end
	Notify(playerID, x, y);
	Log("p" .. playerID .. " band settled at " .. x .. "," .. y);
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

local function OnPlayerTurnStarted(playerID)
	local pPlayer = Players[playerID];
	if pPlayer == nil or pPlayer:IsBarbarian() then return; end
	local turn = Game.GetCurrentGameTurn() - PrimevalStartTurn() + 1;
	local isMinor = not pPlayer:IsMajor();   -- city-states settle at once
	local knowsShelter = (TECH == nil) or pPlayer:GetTechs():HasTech(TECH.Index);

	-- collect first: never change the unit list while looping over it
	local toSettle = {};
	for _, pUnit in pPlayer:GetUnits():Members() do
		if pUnit:GetType() == BAND.Index then
			local here = Map.GetPlot(pUnit:GetX(), pUnit:GetY()):GetIndex();
			local last = pUnit:GetProperty("PRIMEVAL_LastPlot");
			pUnit:SetProperty("PRIMEVAL_LastPlot", here);
			local rested = (last == here);
			local size = pUnit:GetProperty("PL_Size") or 1;
			local ready = size >= SIZE_TRIBE or (knowsShelter and size >= SIZE_CLAN);
			if isMinor or turn >= PRIMEVAL_WANDER_MAX or (ready and (rested or not pPlayer:IsHuman())) then
				table.insert(toSettle, pUnit);
			end
		end
	end
	for _, pUnit in ipairs(toSettle) do SettleBand(playerID, pPlayer, pUnit); end
end

GameEvents.PlayerTurnStarted.Add(OnPlayerTurnStarted);
Log("loaded (settle as a Tribe, or a Clan with " .. PRIMEVAL_SETTLE_TECH .. "; forced at turn " .. PRIMEVAL_WANDER_MAX .. ")");
