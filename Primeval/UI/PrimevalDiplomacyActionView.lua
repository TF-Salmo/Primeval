-- =====================================================================
-- PrimevalDiplomacyActionView.lua  -  meeting another people while either
-- side is still Nomads (no city yet). The leader screen with its palace and
-- speech is skipped; PrimevalUI.lua shows a campfire meeting instead.
-- =====================================================================

-- The Quick Deals mod replaces this screen too and ships its file for others
-- to include (it brings in the normal screen itself).
include("diplomacyactionview_qd");
if OnDiplomacyStatement == nil then include("DiplomacyActionView_Expansion2"); end
if OnDiplomacyStatement == nil then include("DiplomacyActionView_Expansion1"); end
if OnDiplomacyStatement == nil then include("DiplomacyActionView"); end

local BASE_OnDiplomacyStatement = OnDiplomacyStatement;
local BASE_LateInitialize = LateInitialize;

local function HasCity(playerID)
	return Players[playerID]:GetCities():GetCount() > 0;
end

-- Returns the other player when this statement is a first meeting with Nomads.
local function NomadMeeting(fromPlayer, toPlayer, kVariants)
	local me = Game.GetLocalPlayer();
	if me == nil or me < 0 or (fromPlayer ~= me and toPlayer ~= me) then return nil; end
	local name = DiplomacyManager.GetKeyName(kVariants.StatementType);
	if name == nil or string.sub(name, 1, 10) ~= "FIRST_MEET" then return nil; end
	local other = (toPlayer == me) and fromPlayer or toPlayer;
	if Players[other] == nil or Players[other]:IsHuman() then return nil; end
	if HasCity(me) and HasCity(other) then return nil; end
	return other;
end

local function OnPrimevalStatement(fromPlayer, toPlayer, kVariants)
	local ok, other = pcall(NomadMeeting, fromPlayer, toPlayer, kVariants);
	if ok and other ~= nil then
		DiplomacyManager.CloseSession(kVariants.SessionID);   -- same as the "goodbye" reply
		LuaEvents.Primeval_NomadsMeet(other);
		return;
	end
	if not ok then print("PRIMEVAL_UI: ERROR meeting " .. tostring(other)); end
	BASE_OnDiplomacyStatement(fromPlayer, toPlayer, kVariants);
end

function LateInitialize()
	BASE_LateInitialize();
	-- the base screen and Quick Deals each register the handler once
	Events.DiplomacyStatement.Remove(BASE_OnDiplomacyStatement);
	Events.DiplomacyStatement.Remove(BASE_OnDiplomacyStatement);
	Events.DiplomacyStatement.Add(OnPrimevalStatement);
end
