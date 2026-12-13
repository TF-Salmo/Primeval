-- =====================================================================
-- PrimevalGovernmentScreen.lua  -  government screen with Nomad cards that
-- drop their Nomads text once the people have settled.
-- The screen reads every card text once, when the game loads, so the text is
-- swapped in its catalog just before cards are drawn.
-- =====================================================================

-- The normal screen first: the Dramatic Ages one when that mode is on.
local dramatic = false;
pcall(function()
	local v = GameConfiguration.GetValue("GAMEMODE_DRAMATICAGES");
	dramatic = (v == true or v == 1);
end);
if dramatic then
	include("GovernmentScreen_Byzantium_Gaul_Expansion2_MODE");
	if RealizePolicyCard == nil then include("GovernmentScreen_Byzantium_Gaul_Expansion1_MODE"); end
end
if RealizePolicyCard == nil then include("GovernmentScreen_Expansion2"); end
if RealizePolicyCard == nil then include("GovernmentScreen_Expansion1"); end
if RealizePolicyCard == nil then include("GovernmentScreen"); end

local NOMAD_CARDS = {
	POLICY_THE_HUNT                   = "LOC_POLICY_THE_HUNT",
	POLICY_PRIMEVAL_SONGLINES         = "LOC_POLICY_PRIMEVAL_SONGLINES",
	POLICY_PRIMEVAL_RITES_OF_PASSAGE  = "LOC_POLICY_PRIMEVAL_RITES_OF_PASSAGE",
	POLICY_PRIMEVAL_SPIRIT_ANIMALS    = "LOC_POLICY_PRIMEVAL_SPIRIT_ANIMALS",
};

-- Shelter turns every Nomads group into Settlers, so it marks the change.
local function IsSettled()
	local pid = Game.GetLocalPlayer();
	local p = (pid ~= nil and pid >= 0) and Players[pid] or nil;
	local shelter = GameInfo.Technologies["TECH_SHELTER"];
	return p ~= nil and shelter ~= nil and p:GetTechs():HasTech(shelter.Index);
end

local function SyncNomadCards()
	local ok, err = pcall(function()
		local suffix = IsSettled() and "_SETTLED" or "_DESCRIPTION";
		for policyType, tag in pairs(NOMAD_CARDS) do
			local card = GetPolicyFromCatalog(policyType);
			if card ~= nil then card.Description = Locale.Lookup(tag .. suffix); end
		end
	end);
	if not ok then print("PRIMEVAL_UI: ERROR cards " .. tostring(err)); end
end

local BASE_RealizePolicyCard = RealizePolicyCard;
function RealizePolicyCard(...)
	SyncNomadCards();
	return BASE_RealizePolicyCard(...);
end
local BASE_RealizePoliciesList = RealizePoliciesList;
function RealizePoliciesList(...)
	SyncNomadCards();
	return BASE_RealizePoliciesList(...);
end
