-- =====================================================================
-- PrimevalLife.lua  -  prehistory systems for Primeval (see ../DESIGN.md)
--   Campfire Lore   bands make science/culture before the first city
--   Discovery       eurekas/inspirations from what units find
--   Hidden finds    standing on/next to a hidden resource = its tech's eureka
--   Seasons         3-turn seasons; Summer Roaming; Winter cold
--   Sacred Places   faith from natural wonders, mountains, the dead
--   Neolithic       Agriculture + Division of Labour = housing + Builder
-- Gameplay context. All state in Game/Player/Plot/Unit properties.
-- =====================================================================

local SEASON_TURNS   = 3;      -- turns per season, 4 seasons a year
local LORE_SCIENCE   = 2;      -- per band per turn, before the first city
local AI_LORE_BONUS  = 1;      -- extra science per AI band per turn
local LORE_CULTURE   = 2;      -- keeps civics level with techs, so the Nomad cards come before Shelter
local LORE_REST_BONUS= 1;      -- extra culture when the band rested
local WINTER_DAMAGE  = 10;
local SHELTER_HEAL   = 10;
local WONDER_FAITH   = 15;
local MOUNTAIN_FAITH = 2;
local MOUNTAIN_COOLDOWN = 10;
local BURIAL_FAITH   = 5;
local LABOUR_UNITS   = 5;

local BAND    = GameInfo.Units["UNIT_PRIMEVAL_BAND"];
local BUILDER = GameInfo.Units["UNIT_BUILDER"];
local BAND_INDEX = BAND and BAND.Index or -2;
local SETTLER_INDEX = GameInfo.Units["UNIT_SETTLER"] and GameInfo.Units["UNIT_SETTLER"].Index or -2;

local function Log(m) print("PRIMEVAL_LIFE: " .. tostring(m)); end

-- ---------------------------------------------------------------------
-- Helpers
-- ---------------------------------------------------------------------
local function TypeOf(tbl, idx) local r = tbl[idx]; return r and (r.TerrainType or r.FeatureType) or nil; end
local function TerrainOf(plot) return TypeOf(GameInfo.Terrains, plot:GetTerrainType()); end
local function FeatureOf(plot) local f = plot:GetFeatureType(); if f < 0 then return nil; end return TypeOf(GameInfo.Features, f); end

local function PrimevalStartTurn()
	local st = Game:GetProperty("PRIMEVAL_StartTurn");
	if st == nil then
		local ok, v = pcall(function() return GameConfiguration.GetStartTurn(); end);
		st = (ok and type(v) == "number") and v or Game.GetCurrentGameTurn();
		Game:SetProperty("PRIMEVAL_StartTurn", st);
	end
	return st;
end
local function ElapsedTurns() return Game.GetCurrentGameTurn() - PrimevalStartTurn() + 1; end
local function Season() return math.floor((ElapsedTurns() - 1) / SEASON_TURNS) % 4; end   -- 0 Spring 1 Summer 2 Autumn 3 Winter
local SEASON_KEYS = { [0] = "SPRING", [1] = "SUMMER", [2] = "AUTUMN", [3] = "WINTER" };

local function HasTech(pPlayer, techType)
	local t = GameInfo.Technologies[techType];
	return t ~= nil and pPlayer:GetTechs():HasTech(t.Index);
end
local function HasCivic(pPlayer, civicType)
	local c = GameInfo.Civics[civicType];
	return c ~= nil and pPlayer:GetCulture():HasCivic(c.Index);
end
local function HasPolicy(pPlayer, policyType)
	local p = GameInfo.Policies[policyType];
	if p == nil then return false; end
	local ok, on = pcall(function() return pPlayer:GetCulture():IsPolicyActive(p.Index); end);
	return ok and on == true;
end
local function InGovernment(pPlayer, govType)
	local g = GameInfo.Governments[govType];
	if g == nil then return false; end
	local ok, cur = pcall(function() return pPlayer:GetCulture():GetCurrentGovernment(); end);
	return ok and cur == g.Index;
end

-- ---------------------------------------------------------------------
-- Progress bookkeeping.
-- Gameplay Lua cannot read research/culture progress or cost reliably
-- (GetCultureCost / GetCulturalProgress only exist in the UI), so Primeval
-- keeps its own count per tech/civic (player properties PL_TP_<idx> and
-- PL_CP_<idx>) and finishes them with SetTech / SetCivic.
-- ---------------------------------------------------------------------
local function SpeedPct()
	local pct = 100;
	pcall(function()
		local sp = GameInfo.GameSpeeds[GameConfiguration.GetGameSpeedType()];
		if sp and sp.CostMultiplier then pct = sp.CostMultiplier; end
	end);
	return pct;
end
local function ReadNum(fn)
	local v = 0;
	pcall(function() v = fn(); end);
	return tonumber(v) or 0;
end
local function TechCost(pPlayer, idx)
	local cost = ReadNum(function() return pPlayer:GetTechs():GetResearchCost(idx); end);
	if cost <= 0 then cost = math.floor(GameInfo.Technologies[idx].Cost * SpeedPct() / 100); end
	return math.max(cost, 1);
end
local function CivicCost(pPlayer, idx)
	local cost = ReadNum(function() return pPlayer:GetCulture():GetCultureCost(idx); end);
	if cost <= 0 then cost = math.floor(GameInfo.Civics[idx].Cost * SpeedPct() / 100); end
	return math.max(cost, 1);
end
local function BoostPct(col, typeName)
	for row in GameInfo.Boosts() do
		if row[col] == typeName then return row.Boost or 50; end
	end
	return 50;
end

-- Eureka pacing: an idea only comes once it is within reach (all its
-- prerequisites known), never on the first turn, and at most one tech
-- eureka and one civic inspiration per turn. A blocked eureka is not used
-- up: it fires the next time its condition is met.
local TECH_PREREQS, CIVIC_PREREQS = {}, {};
for row in GameInfo.TechnologyPrereqs() do
	TECH_PREREQS[row.Technology] = TECH_PREREQS[row.Technology] or {};
	table.insert(TECH_PREREQS[row.Technology], row.PrereqTech);
end
for row in GameInfo.CivicPrereqs() do
	CIVIC_PREREQS[row.Civic] = CIVIC_PREREQS[row.Civic] or {};
	table.insert(CIVIC_PREREQS[row.Civic], row.PrereqCivic);
end
local function BoostAllowed(pPlayer, turnKey, prereqs, has)
	if ElapsedTurns() <= 1 then return false; end
	if pPlayer:GetProperty(turnKey) == ElapsedTurns() then return false; end
	for _, p in ipairs(prereqs or {}) do
		if not has(p) then return false; end
	end
	return true;
end

local function TechBoost(pPlayer, techType)
	local t = GameInfo.Technologies[techType];
	if t == nil or pPlayer:GetTechs():HasTech(t.Index) then return; end
	local key = "PL_TB_" .. techType;
	if pPlayer:GetProperty(key) == 1 then return; end
	if not BoostAllowed(pPlayer, "PL_TB_Turn", TECH_PREREQS[techType], function(p)
		local r = GameInfo.Technologies[p]; return r ~= nil and pPlayer:GetTechs():HasTech(r.Index); end) then return; end
	pPlayer:SetProperty("PL_TB_Turn", ElapsedTurns());
	pPlayer:SetProperty(key, 1);
	pcall(function() pPlayer:GetTechs():TriggerBoost(t.Index, 0); end);
	-- credit the eureka to Primeval's own count too
	local pk = "PL_TP_" .. t.Index;
	pPlayer:SetProperty(pk, (pPlayer:GetProperty(pk) or 0) + math.floor(TechCost(pPlayer, t.Index) * BoostPct("TechnologyType", techType) / 100));
end

local function CivicBoost(pPlayer, civicType)
	local c = GameInfo.Civics[civicType];
	if c == nil or pPlayer:GetCulture():HasCivic(c.Index) then return; end
	local key = "PL_CB_" .. civicType;
	if pPlayer:GetProperty(key) == 1 then return; end
	if not BoostAllowed(pPlayer, "PL_CB_Turn", CIVIC_PREREQS[civicType], function(p)
		local r = GameInfo.Civics[p]; return r ~= nil and pPlayer:GetCulture():HasCivic(r.Index); end) then return; end
	pPlayer:SetProperty("PL_CB_Turn", ElapsedTurns());
	pPlayer:SetProperty(key, 1);
	pcall(function() pPlayer:GetCulture():TriggerBoost(c.Index, 0); end);
	local pk = "PL_CP_" .. c.Index;
	pPlayer:SetProperty(pk, (pPlayer:GetProperty(pk) or 0) + math.floor(CivicCost(pPlayer, c.Index) * BoostPct("CivicType", civicType) / 100));
end

local function AddFaith(pPlayer, n) pcall(function() pPlayer:GetReligion():ChangeFaithBalance(n); end); end
-- Animism: every spirit-place gives double faith.
local function SpiritFaith(pPlayer, n)
	local c = GameInfo.Civics["CIVIC_ANIMISM"];
	if c ~= nil and pPlayer:GetCulture():HasCivic(c.Index) then n = n * 2; end
	AddFaith(pPlayer, n);
	return n;
end

local function Notify(playerID, title, body, x, y)
	local p = Players[playerID];
	if p == nil or not p:IsHuman() then return; end
	local n = GameInfo.Notifications["NOTIFICATION_USER_DEFINED_2"] or GameInfo.Notifications["NOTIFICATION_USER_DEFINED_1"];
	if n then NotificationManager.SendNotification(playerID, n.Hash, title, body, x or -1, y or -1); end
end

local function ForAdjacent(plot, fn)
	for dir = 0, DirectionTypes.NUM_DIRECTION_TYPES - 1 do
		local adj = Map.GetAdjacentPlot(plot:GetX(), plot:GetY(), dir);
		if adj and fn(adj) then return true; end
	end
	return false;
end

local function IsLandUnit(pUnit)
	local info = GameInfo.Units[pUnit:GetType()];
	return info ~= nil and info.Domain == "DOMAIN_LAND";
end

-- ---------------------------------------------------------------------
-- Discovery checks for one unit
-- ---------------------------------------------------------------------
local FIRE_FEATURES = { FEATURE_VOLCANO = true, FEATURE_BURNING_FOREST = true, FEATURE_BURNING_JUNGLE = true,
                        FEATURE_BURNT_FOREST = true, FEATURE_BURNT_JUNGLE = true };
local METALS = { RESOURCE_COPPER = true, RESOURCE_IRON = true };
local COLD_TERRAINS = { TERRAIN_TUNDRA = true, TERRAIN_TUNDRA_HILLS = true, TERRAIN_SNOW = true, TERRAIN_SNOW_HILLS = true };
local WILD_FOOD_FEATURES = { FEATURE_FOREST = true, FEATURE_JUNGLE = true, FEATURE_MARSH = true };

-- On a river, or next to a lake or the coast.
local function NextToWater(plot)
	if plot:IsRiver() then return true; end
	return ForAdjacent(plot, function(adj) return adj:IsWater(); end);
end
-- On a river or next to a lake.
local function NextToFreshWater(plot)
	if plot:IsRiver() then return true; end
	return ForAdjacent(plot, function(adj) return adj:IsLake(); end);
end

local function HiddenResourceClue(pPlayer, plot)
	local r = plot:GetResourceType();
	if r < 0 then return false; end
	local info = GameInfo.Resources[r];
	if info == nil then return false; end
	if info.PrereqTech ~= nil and not HasTech(pPlayer, info.PrereqTech) then
		TechBoost(pPlayer, info.PrereqTech);
	end
	if METALS[info.ResourceType] then TechBoost(pPlayer, "TECH_METALERGY"); end
	return false;   -- keep scanning
end

local function RecordTerrain(pPlayer, terrain)
	if terrain == nil then return; end
	local seen = pPlayer:GetProperty("PL_Terrains") or "";
	if string.find(seen, "|" .. terrain .. "|", 1, true) then return; end
	if seen == "" then seen = "|"; end
	seen = seen .. terrain .. "|";
	pPlayer:SetProperty("PL_Terrains", seen);
	local _, count = string.gsub(seen, "|", "|");
	if count - 1 >= 4 then TechBoost(pPlayer, "TECH_WAYOFTHEEARTH"); end
end

local function CheckUnit(playerID, pPlayer, pUnit, season)
	local plot = Map.GetPlot(pUnit:GetX(), pUnit:GetY());
	if plot == nil then return; end
	local terrain, feature = TerrainOf(plot), FeatureOf(plot);
	RecordTerrain(pPlayer, terrain);

	-- hidden resources here and next door
	HiddenResourceClue(pPlayer, plot);
	ForAdjacent(plot, function(adj) return HiddenResourceClue(pPlayer, adj); end);

	local nearMountain = ForAdjacent(plot, function(adj) return adj:IsMountain(); end);
	local nearWonder   = plot:IsNaturalWonder() or ForAdjacent(plot, function(adj) return adj:IsNaturalWonder(); end);
	local nearFire     = (feature and FIRE_FEATURES[feature]) or ForAdjacent(plot, function(adj) local f = FeatureOf(adj); return f ~= nil and FIRE_FEATURES[f] == true; end);

	if nearMountain or nearWonder then TechBoost(pPlayer, "TECH_WAYOFTHEHEAVENS"); end
	if nearWonder then TechBoost(pPlayer, "TECH_ASTROLOGY"); end   -- needs Zodiac
	if nearFire then
		TechBoost(pPlayer, "TECH_WAYOFTHEFIRE");
		if HasTech(pPlayer, "TECH_WAYOFTHEFIRE") then TechBoost(pPlayer, "TECH_FIRE"); end
	end
	if plot:IsHills() then
		TechBoost(pPlayer, "TECH_STONE_TOOLS");
		if nearMountain then CivicBoost(pPlayer, "CIVIC_CAVE_PAINTING"); end
	end
	if season == 3 and (feature == "FEATURE_FOREST" or feature == "FEATURE_JUNGLE") then
		TechBoost(pPlayer, "TECH_SHELTER");
	end
	-- Foraging: berries ripen in the woods in Summer and Autumn
	if (season == 1 or season == 2) and WILD_FOOD_FEATURES[feature] then TechBoost(pPlayer, "TECH_GATHERING"); end
	-- Beachcombing: the shore at low tide
	if plot:IsCoastalLand() then TechBoost(pPlayer, "TECH_BEACHCOMBING"); end
	-- Fishing: the spring fish run up the rivers
	if season == 0 and NextToFreshWater(plot) then TechBoost(pPlayer, "TECH_FISHING"); end
	-- Dugout Canoes: a river with big trees beside it
	if plot:IsRiver() and (feature == "FEATURE_FOREST" or ForAdjacent(plot, function(adj) return FeatureOf(adj) == "FEATURE_FOREST"; end)) then
		TechBoost(pPlayer, "TECH_CANOES");
	end
	-- Ground Stone: river pebbles below the hills
	if plot:IsHills() and plot:IsRiver() then TechBoost(pPlayer, "TECH_GROUND_STONE"); end
	-- Hide Working: the cold teaches you to dress
	if season == 3 and COLD_TERRAINS[terrain] then TechBoost(pPlayer, "TECH_HIDEWORKING"); end
	if feature == "FEATURE_FLOODPLAINS" or feature == "FEATURE_FLOODPLAINS_GRASSLAND" or feature == "FEATURE_FLOODPLAINS_PLAINS"
		or (terrain == "TERRAIN_GRASS" and plot:IsRiver()) then
		TechBoost(pPlayer, "TECH_AGRICULTURE");
	end

	-- Sacred places
	if nearWonder then
		local wonderPlot = plot:IsNaturalWonder() and plot or nil;
		if wonderPlot == nil then
			ForAdjacent(plot, function(adj) if adj:IsNaturalWonder() then wonderPlot = adj; return true; end return false; end);
		end
		local key = "PL_Sacred_" .. playerID;
		if wonderPlot and wonderPlot:GetProperty(key) ~= 1 then
			wonderPlot:SetProperty(key, 1);
			local faith = SpiritFaith(pPlayer, WONDER_FAITH + (HasTech(pPlayer, "TECH_ZODIAC") and WONDER_FAITH or 0));
			CivicBoost(pPlayer, "CIVIC_ANIMISM");
			Notify(playerID, Locale.Lookup("LOC_PRIMEVAL_SACRED_TITLE"), Locale.Lookup("LOC_PRIMEVAL_SACRED_BODY", faith), wonderPlot:GetX(), wonderPlot:GetY());
		end
	elseif nearMountain then
		local last = pPlayer:GetProperty("PL_MountainTurn") or -99;
		if ElapsedTurns() - last >= MOUNTAIN_COOLDOWN then
			pPlayer:SetProperty("PL_MountainTurn", ElapsedTurns());
			SpiritFaith(pPlayer, MOUNTAIN_FAITH);
		end
	end

	-- Winter
	if season == 3 then
		-- Hide Working (warm clothes) stops the cold; Fire halves it.
		if COLD_TERRAINS[terrain] and plot:GetOwner() ~= playerID and not HasTech(pPlayer, "TECH_HIDEWORKING") then
			local dmg = HasTech(pPlayer, "TECH_FIRE") and math.floor(WINTER_DAMAGE / 2) or WINTER_DAMAGE;
			pUnit:SetDamage(math.min(90, pUnit:GetDamage() + dmg));
		end
		if HasTech(pPlayer, "TECH_SHELTER") and (feature == "FEATURE_FOREST" or feature == "FEATURE_JUNGLE") then
			pUnit:SetDamage(math.max(0, pUnit:GetDamage() - SHELTER_HEAL));
		end
	end
end

-- ---------------------------------------------------------------------
-- Campfire Lore
-- ---------------------------------------------------------------------
-- Errors are logged (once per message) instead of swallowed.
local m_logged = {};
local function Try(what, fn)
	local ok, err = pcall(fn);
	if not ok then
		local msg = what .. ": " .. tostring(err);
		if not m_logged[msg] then m_logged[msg] = true; Log("ERROR " .. msg); end
	end
	return ok;
end

-- The tech/civic the player is working on. A human's choice is sent by
-- UI/PrimevalUI.lua (the gameplay side does not always see it before the
-- first city); the AI's comes from the game.
-- Before the first city the game may leave research/civic blank (-1).
-- Then the cheapest tech/civic whose prerequisites are known is chosen and
-- set as current, so progress always has somewhere to go.
local function PrereqsMet(prereqTable, keyCol, prereqCol, rowType, hasFn)
	for p in prereqTable() do
		if p[keyCol] == rowType and not hasFn(p[prereqCol]) then return false; end
	end
	return true;
end
-- Shelter and every tech before it: the AI heads there first, as a person would
-- (picking the cheapest tech left the AI settling 11-14 turns after the player).
local SHELTER_PATH = {};
do
	local function Walk(tt)
		if SHELTER_PATH[tt] then return; end
		SHELTER_PATH[tt] = true;
		for p in GameInfo.TechnologyPrereqs() do
			if p.Technology == tt then Walk(p.PrereqTech); end
		end
	end
	if GameInfo.Technologies["TECH_SHELTER"] then Walk("TECH_SHELTER"); end
end
local function AutoTech(pPlayer)
	local t = pPlayer:GetTechs();
	local best = nil;
	local onPath = false;
	if not pPlayer:IsHuman() then
		for tt in pairs(SHELTER_PATH) do
			local r = GameInfo.Technologies[tt];
			if r ~= nil and not t:HasTech(r.Index) then onPath = true; break; end
		end
	end
	for row in GameInfo.Technologies() do
		if not t:HasTech(row.Index) and (best == nil or row.Cost < best.Cost)
		   and (not onPath or SHELTER_PATH[row.TechnologyType])
		   and PrereqsMet(GameInfo.TechnologyPrereqs, "Technology", "PrereqTech", row.TechnologyType,
		                  function(pt) return HasTech(pPlayer, pt); end) then
			best = row;
		end
	end
	if best then
		Try("SetResearchingTech", function() t:SetResearchingTech(best.Hash); end);
		if pPlayer:GetProperty("PL_AutoTech") ~= best.Index then
			pPlayer:SetProperty("PL_AutoTech", best.Index);
			Log("auto research " .. best.TechnologyType);
		end
	end
	return best and best.Index or nil;
end
-- Civics with Nomad cards: first choice while the people still wander.
local NOMAD_CIVICS = { "CIVIC_KINSHIP", "CIVIC_ORAL_TRADITION", "CIVIC_CAVE_PAINTING" };
local function AutoCivic(pPlayer)
	local c = pPlayer:GetCulture();
	local best = nil;
	if pPlayer:GetCities():GetCount() == 0 then
		for _, ct in ipairs(NOMAD_CIVICS) do
			local r = GameInfo.Civics[ct];
			if best == nil and r ~= nil and not c:HasCivic(r.Index)
			   and PrereqsMet(GameInfo.CivicPrereqs, "Civic", "PrereqCivic", ct,
			                  function(pc) return HasCivic(pPlayer, pc); end) then
				best = r;
			end
		end
	end
	local nomadPick = best ~= nil;
	for row in GameInfo.Civics() do
		if not nomadPick and not c:HasCivic(row.Index) and (best == nil or row.Cost < best.Cost)
		   and PrereqsMet(GameInfo.CivicPrereqs, "Civic", "PrereqCivic", row.CivicType,
		                  function(pc) return HasCivic(pPlayer, pc); end) then
			best = row;
		end
	end
	if best then
		Try("SetProgressingCivic", function() c:SetProgressingCivic(best.Index); end);
		if pPlayer:GetProperty("PL_AutoCivic") ~= best.Index then
			pPlayer:SetProperty("PL_AutoCivic", best.Index);
			Log("auto civic " .. best.CivicType);
		end
	end
	return best and best.Index or nil;
end

-- A civic finished by script can stay the AI's "current" civic. The AI then never
-- picks another one and all its Culture piles up unused (3 of 5 AIs, for 12+
-- turns). Two turn starts in a row without a live civic: pick one. One turn is
-- normal, the AI chooses during its own turn.
local function UnstickCivic(playerID, pPlayer)
	if pPlayer:IsHuman() or pPlayer:GetCities():GetCount() == 0 then return; end
	local c = pPlayer:GetCulture();
	local id = c:GetProgressingCivic();
	if id ~= nil and id >= 0 and not c:HasCivic(id) then
		if (pPlayer:GetProperty("PL_CivicIdle") or 0) ~= 0 then pPlayer:SetProperty("PL_CivicIdle", 0); end
		return;
	end
	local idle = (pPlayer:GetProperty("PL_CivicIdle") or 0) + 1;
	if idle < 2 then pPlayer:SetProperty("PL_CivicIdle", idle); return; end
	pPlayer:SetProperty("PL_CivicIdle", 0);
	local pick = AutoCivic(pPlayer);
	Log("p" .. playerID .. " civic was stuck on " .. tostring(id) .. ", now " .. (pick and GameInfo.Civics[pick].CivicType or "none"));
end

local function TargetTech(pPlayer)
	local t = pPlayer:GetTechs();
	local id = pPlayer:IsHuman() and pPlayer:GetProperty("PL_TargetTech") or nil;
	if id == nil or id < 0 then id = t:GetResearchingTech(); end
	local row = (id ~= nil and id >= 0) and GameInfo.Technologies[id] or nil;
	if row == nil or t:HasTech(row.Index) then return AutoTech(pPlayer); end
	return row.Index;
end
local function TargetCivic(pPlayer)
	local c = pPlayer:GetCulture();
	local id = pPlayer:IsHuman() and pPlayer:GetProperty("PL_TargetCivic") or nil;
	if id == nil or id < 0 then id = c:GetProgressingCivic(); end
	local row = (id ~= nil and id >= 0) and GameInfo.Civics[id] or nil;
	if row == nil or c:HasCivic(row.Index) then return AutoCivic(pPlayer); end
	return row.Index;
end

-- Add science to the current tech; finish it when it is paid for.
-- Progress = the larger of Primeval's own count and the engine's (if readable).
local function AddScience(pPlayer, n)
	if n <= 0 then return; end
	Try("AddScience", function()
		local t = pPlayer:GetTechs();
		local tech = TargetTech(pPlayer);
		if tech == nil then return; end
		local key = "PL_TP_" .. tech;
		local engine = ReadNum(function() return t:GetResearchProgress(tech); end);
		local prog = math.max((pPlayer:GetProperty(key) or 0), engine) + n;
		local cost = TechCost(pPlayer, tech);
		pPlayer:SetProperty(key, prog);
		if prog >= cost then
			pcall(function() t:SetResearchProgress(tech, cost); end);
			t:SetTech(tech, true);
			Log("tech done " .. GameInfo.Technologies[tech].TechnologyType);
		else
			pcall(function() t:SetResearchProgress(tech, prog); end);
		end
	end);
end

-- A civic finished by script does not unlock its governments and policy
-- cards in the engine (they only appeared with the next normal civic), so
-- unlock them here.
local function UnlockForCivic(pPlayer, civicIndex)
	local civic = GameInfo.Civics[civicIndex];
	if civic == nil then return; end
	local c = pPlayer:GetCulture();
	for g in GameInfo.Governments() do
		if g.PrereqCivic == civic.CivicType then
			-- (never call IsGovernmentUnlocked here: with a Hash it crashed the game)
			pcall(function() c:UnlockGovernment(g.Index); end);
			Log("p" .. pPlayer:GetID() .. " government " .. g.GovernmentType .. " unlocked");
		end
	end
	for p in GameInfo.Policies() do
		if p.PrereqCivic == civic.CivicType then pcall(function() c:UnlockPolicy(p.Index); end); end
	end
end

-- The engine does not treat a scripted civic as completed this turn, so the
-- player could not change cards or government for free, and got no prompt, until
-- a city finished a civic the normal way. Firaxis' scenarios set the same flag.
local function OfferCards(pPlayer, civicIndex)
	if not pPlayer:IsHuman() then return; end
	Try("SetCivicCompletedThisTurn", function() pPlayer:GetCulture():SetCivicCompletedThisTurn(true); end);
	local civic = GameInfo.Civics[civicIndex];
	local names = {};
	for p in GameInfo.Policies() do
		if p.PrereqCivic == civic.CivicType then table.insert(names, Locale.Lookup(p.Name)); end
	end
	if #names > 0 then
		Notify(pPlayer:GetID(), Locale.Lookup("LOC_PRIMEVAL_CARDS_TITLE"),
			Locale.Lookup("LOC_PRIMEVAL_CARDS_BODY", Locale.Lookup(civic.Name), table.concat(names, ", ")));
	end
end

-- Nomads settle the moment Shelter is known (PrimevalBands.lua does the swap).
local function SettleIfReady(playerID)
	local f = ExposedMembers and ExposedMembers.PrimevalSettleAll;
	if f then Try("SettleAll", function() f(playerID); end); end
end

-- Add culture to the current civic; finish it when it is paid for.
local function AddCulture(pPlayer, n)
	if n <= 0 then return; end
	Try("AddCulture", function()
		local c = pPlayer:GetCulture();
		local civic = TargetCivic(pPlayer);
		if civic == nil then return; end
		pcall(function() if c:GetProgressingCivic() ~= civic then c:SetProgressingCivic(civic); end end);
		local key = "PL_CP_" .. civic;
		local engine = ReadNum(function() return c:GetCulturalProgress(civic); end);
		local prog = math.max((pPlayer:GetProperty(key) or 0), engine) + n;
		local cost = CivicCost(pPlayer, civic);
		pPlayer:SetProperty(key, prog);
		if prog >= cost then
			c:SetCivic(civic, true);
			UnlockForCivic(pPlayer, civic);
			OfferCards(pPlayer, civic);
			Log("civic done " .. GameInfo.Civics[civic].CivicType);
		else
			-- keep the civics-tree bar moving where the engine allows it
			if not pcall(function() c:SetCulturalProgress(civic, prog); end) then
				pcall(function() c:ChangeCurrentCulturalProgress(n); end);
			end
		end
	end);
end

local function CampfireLore(pPlayer, pUnit)
	local here = Map.GetPlot(pUnit:GetX(), pUnit:GetY()):GetIndex();
	local rested = (pUnit:GetProperty("PL_LastPlot") == here);
	pUnit:SetProperty("PL_LastPlot", here);
	if rested then CivicBoost(pPlayer, "CIVIC_ORAL_TRADITION"); end   -- a night of stories
	local sci = LORE_SCIENCE + (HasCivic(pPlayer, "CIVIC_ORAL_TRADITION") and 1 or 0)
		+ (pPlayer:IsHuman() and 0 or AI_LORE_BONUS)   -- AI bands find little food: help them keep pace
		+ (HasPolicy(pPlayer, "POLICY_PRIMEVAL_SONGLINES") and 1 or 0);
	local cul = LORE_CULTURE + (HasCivic(pPlayer, "CIVIC_KINSHIP") and 1 or 0);
	AddScience(pPlayer, sci);
	AddCulture(pPlayer, cul + (rested and LORE_REST_BONUS or 0));
end

-- ---------------------------------------------------------------------
-- Nomads: gather food to survive and multiply.
--   Each turn a Nomads group gathers the best visible resource on or next
--   to its tile (each tile once per FORAGE_COOLDOWN turns):
--     Food  -> the group's food store (unit property PL_Food) + RESOURCE_MEAL
--     Food + Production -> Science, Gold -> Gold, Faith -> Faith,
--     luxuries -> Culture.
--   Standing on a tile with 2+ Food gathers +1 Food (on the move).
--   Survive: each group eats HUNGER Food a turn. With an empty store it
--   goes hungry; after STARVE_TURNS hungry turns it dies (never your last).
--   Multiply: at MULTIPLY_FOOD stored, a new Nomads group splits off
--   (up to the Nomad housing, see NomadHousing). PrimevalBands.lua turns Nomads into Settlers once
--   the civ knows Shelter.
-- ---------------------------------------------------------------------
local FORAGE_COOLDOWN = 8;
local RESOURCE_MEAL   = 4;
local LUXURY_CULTURE  = 2;
local MULTIPLY_FOOD   = 15;
local HUNGER          = 1;
local AI_FORAGE_BONUS = 1;   -- AI bands never walk to food, so they never multiplied: one city to the human's two
local STARVE_TURNS    = 8;
-- Nomad housing: how many Nomads groups a people can keep. Caves and rock
-- shelters house 2; each kind of shelter your people learn adds 1.
local HOUSING_BASE = 1;
local HOUSING = {
	{ tech = "TECH_WAYOFTHEEARTH", name = "LOC_PRIMEVAL_HOUSING_WINDBREAK" },
	{ tech = "TECH_HUNTING",       name = "LOC_PRIMEVAL_HOUSING_MAMMOTH_HOUSE" },
};
local function NomadHousing(pPlayer)
	local n = HOUSING_BASE;
	for _, h in ipairs(HOUSING) do if HasTech(pPlayer, h.tech) then n = n + 1; end end
	return n;
end

local function Yield(plot, yieldType)
	local y = GameInfo.Yields[yieldType];
	local v = 0;
	if y then Try("GetYield", function() v = plot:GetYield(y.Index) or 0; end); end
	return v;
end

local function ResourceVisible(pPlayer, res)
	return res.PrereqTech == nil or HasTech(pPlayer, res.PrereqTech);
end

local function MultiplyNeed(pPlayer)
	return MULTIPLY_FOOD - (HasCivic(pPlayer, "CIVIC_KINSHIP") and 3 or 0);
end
local function StarveTurns(pPlayer)
	return STARVE_TURNS + (HasCivic(pPlayer, "CIVIC_KINSHIP") and 2 or 0);
end

local function CountNomads(pPlayer)
	local n = 0;
	for _, u in pPlayer:GetUnits():Members() do
		if u:GetType() == BAND_INDEX then n = n + 1; end
	end
	return n;
end

-- A free land tile next to the group for a new group (one civilian per tile).
local function FreeLandNear(plot)
	local found = nil;
	ForAdjacent(plot, function(adj)
		if not adj:IsWater() and not adj:IsImpassable() and #(Units.GetUnitsInPlot(adj) or {}) == 0 then
			found = adj; return true;
		end
		return false;
	end);
	return found;
end

local function Multiply(playerID, pPlayer, pUnit)
	local food = pUnit:GetProperty("PL_Food") or 0;
	local need = MultiplyNeed(pPlayer);
	if food < need then return; end
	if CountNomads(pPlayer) >= NomadHousing(pPlayer) then
		if pPlayer:GetProperty("PL_HousingFull") ~= NomadHousing(pPlayer) then
			pPlayer:SetProperty("PL_HousingFull", NomadHousing(pPlayer));
			Notify(playerID, Locale.Lookup("LOC_PRIMEVAL_HOUSING_FULL_TITLE"),
				Locale.Lookup("LOC_PRIMEVAL_HOUSING_FULL_BODY", NomadHousing(pPlayer)), pUnit:GetX(), pUnit:GetY());
		end
		pUnit:SetProperty("PL_Food", need);   -- full store, no room to grow
		return;
	end
	local spot = FreeLandNear(Map.GetPlot(pUnit:GetX(), pUnit:GetY()));
	if spot == nil then return; end
	local pNew = nil;
	Try("Multiply", function() pNew = pPlayer:GetUnits():Create(BAND_INDEX, spot:GetX(), spot:GetY()); end);
	if pNew == nil then return; end
	pUnit:SetProperty("PL_Food", food - need);
	pNew:SetProperty("PL_Food", 0);
	Notify(playerID, Locale.Lookup("LOC_PRIMEVAL_MULTIPLY_TITLE"), Locale.Lookup("LOC_PRIMEVAL_MULTIPLY_BODY"), spot:GetX(), spot:GetY());
	Log("p" .. playerID .. " nomads multiplied (" .. CountNomads(pPlayer) .. ")");
end

-- Edible resources: anything with a food yield (not salt/niter) plus game,
-- seafood and wild plants that give other yields.
local EDIBLE_EXTRA = {
	RESOURCE_DEER = true, RESOURCE_CRABS = true, RESOURCE_BARLEY = true, RESOURCE_TRUFFLES = true,
	RESOURCE_SALMON = true, RESOURCE_CSE_SALMON = true, RESOURCE_OXEN = true, RESOURCE_TURTLES = true,
	RESOURCE_TM_TORTOISE = true, RESOURCE_SEA_URCHIN = true, RESOURCE_CAVIAR = true, RESOURCE_OLIVES = true,
	RESOURCE_COCOA = true, RESOURCE_CSE_MANGOSTEEN = true, RESOURCE_CSE_WALRUS = true, RESOURCE_SEASHELLS = true,
	RESOURCE_LEU_P0K_LLAMAS = true, RESOURCE_P0K_PENGUINS = true, RESOURCE_WHALES = true, RESOURCE_ALGAE = true,
	RESOURCE_SAKURA = true,   -- wild cherries
};
local NOT_EDIBLE = { RESOURCE_SALT = true, RESOURCE_NITER = true };
local ANIMALS = {
	RESOURCE_DEER = true, RESOURCE_SHEEP = true, RESOURCE_CATTLE = true, RESOURCE_HORSES = true, RESOURCE_FURS = true,
	RESOURCE_HAM = true, RESOURCE_OXEN = true, RESOURCE_LEU_P0K_CAPYBARAS = true, RESOURCE_LEU_P0K_LLAMAS = true,
	RESOURCE_CSE_WALRUS = true, RESOURCE_P0K_PENGUINS = true, RESOURCE_TURTLES = true, RESOURCE_TM_TORTOISE = true,
};
local EDIBLE = {};
for row in GameInfo.Resource_YieldChanges() do
	if row.YieldType == "YIELD_FOOD" and row.YieldChange > 0 and not NOT_EDIBLE[row.ResourceType] then
		EDIBLE[row.ResourceType] = true;
	end
end
for k in pairs(EDIBLE_EXTRA) do EDIBLE[k] = true; end

local function Rand(n)
	local r = nil;
	pcall(function() r = TerrainBuilder.GetRandomNumber(n, "Primeval relocate"); end);
	if r == nil then r = math.random(0, n - 1); end
	return r;
end

-- An eaten resource leaves its tile and grows again on a random empty tile
-- of the same terrain (and feature) somewhere else in the world.
local REGROW_MIN_DIST = 8;   -- tiles
local function Relocate(plot, res)
	Try("Relocate", function()
		local terrain, feature = plot:GetTerrainType(), plot:GetFeatureType();
		local cands = {};
		for i = 0, Map.GetPlotCount() - 1 do
			local p = Map.GetPlotByIndex(i);
			if p ~= nil and p:GetIndex() ~= plot:GetIndex()
			   and p:GetTerrainType() == terrain and p:GetFeatureType() == feature
			   and p:GetResourceType() < 0 and not p:IsCity() and p:GetImprovementType() < 0 then
				local ok = true;
				pcall(function() ok = ResourceBuilder.CanHaveResource(p, res.Index); end);
				if ok then table.insert(cands, p); end
			end
		end
		ResourceBuilder.SetResourceType(plot, -1);
		if #cands == 0 then Log(res.ResourceType .. " eaten (no free tile to regrow)"); return; end
		-- regrow well away (no walking back and forth between tiles next door);
		-- if nothing is far enough, use the farthest tiles found
		local far, best = {}, -1;
		for _, p in ipairs(cands) do
			local d = Map.GetPlotDistance(plot:GetX(), plot:GetY(), p:GetX(), p:GetY());
			if d >= REGROW_MIN_DIST then table.insert(far, p); end
			if d > best then best = d; end
		end
		if #far == 0 then
			for _, p in ipairs(cands) do
				if Map.GetPlotDistance(plot:GetX(), plot:GetY(), p:GetX(), p:GetY()) == best then table.insert(far, p); end
			end
		end
		local dest = far[Rand(#far) + 1];
		ResourceBuilder.SetResourceType(dest, res.Index, 1);
		Log(string.format("%s eaten at %d,%d, regrows at %d,%d", res.ResourceType, plot:GetX(), plot:GetY(), dest:GetX(), dest:GetY()));
	end);
end

-- Can this player's Nomads eat the resource on this tile now?
local function CanEat(playerID, pPlayer, p)
	local r = p:GetResourceType();
	local res = (r ~= nil and r >= 0) and GameInfo.Resources[r] or nil;
	if res == nil or not EDIBLE[res.ResourceType] then return false; end
	-- only food the player can see: hidden meals made Nomads multiply "out of nowhere"
	if res.PrereqTech ~= nil then
		local t = GameInfo.Technologies[res.PrereqTech];
		if t ~= nil and not pPlayer:GetTechs():HasTech(t.Index) then return false; end
	end
	if res.PrereqCivic ~= nil then
		local c = GameInfo.Civics[res.PrereqCivic];
		if c ~= nil and not pPlayer:GetCulture():HasCivic(c.Index) then return false; end
	end
	if p:IsCity() or p:IsOwned() or p:GetImprovementType() >= 0 then return false; end   -- never eat a city's land
	local last = p:GetProperty("PL_Forage_" .. playerID);
	if last ~= nil and ElapsedTurns() - last < FORAGE_COOLDOWN then return false; end
	return true;
end

-- The best resource this group can gather now: its own tile, or fish and other
-- sea food from the shore. A person walks to food on land (eating it from next
-- door made it vanish the turn before they got there); AI groups never walk to
-- food, so they also gather from the land around them.
local function FindMeal(playerID, pPlayer, plot)
	local best, bestFood = nil, -1;
	local function Consider(p)
		if not CanEat(playerID, pPlayer, p) then return false; end
		local f = Yield(p, "YIELD_FOOD");
		if f > bestFood then best, bestFood = p, f; end
		return false;
	end
	Consider(plot);
	if best == nil then
		local human = pPlayer:IsHuman();
		ForAdjacent(plot, function(p)
			if human and not p:IsWater() then return false; end
			return Consider(p);
		end);
	end
	return best;
end

-- One meal from a resource tile: food, yields, eureka hooks, then the
-- resource leaves the tile. Returns the new food store.
local function EatMeal(playerID, pPlayer, plot, store)
	local res = GameInfo.Resources[plot:GetResourceType()];
	plot:SetProperty("PL_Forage_" .. playerID, ElapsedTurns());
	local food = Yield(plot, "YIELD_FOOD");
	local fai  = Yield(plot, "YIELD_FAITH");
	local meal = food + RESOURCE_MEAL;
	if ANIMALS[res.ResourceType] then
		if HasTech(pPlayer, "TECH_DOMESTICATION") then meal = meal + 2; end
		if HasTech(pPlayer, "TECH_FIRE") then TechBoost(pPlayer, "TECH_COOKING"); end   -- meat over the fire
		if HasPolicy(pPlayer, "POLICY_PRIMEVAL_SPIRIT_ANIMALS") then fai = fai + 2; end
	end
	local meals = (pPlayer:GetProperty("PL_Meals") or 0) + 1;
	pPlayer:SetProperty("PL_Meals", meals);
	if meals >= 5 then TechBoost(pPlayer, "TECH_DOMESTICATION"); end   -- wolves follow the scraps
	local sci  = food + Yield(plot, "YIELD_PRODUCTION") + Yield(plot, "YIELD_SCIENCE");
	local cul  = Yield(plot, "YIELD_CULTURE") + (res.ResourceClassType == "RESOURCECLASS_LUXURY" and LUXURY_CULTURE or 0);
	local gold = Yield(plot, "YIELD_GOLD");
	AddScience(pPlayer, sci);
	AddCulture(pPlayer, cul);
	if gold > 0 then Try("Gold", function() pPlayer:GetTreasury():ChangeGoldBalance(gold); end); end
	if fai > 0 then AddFaith(pPlayer, fai); end
	store = store + meal;
	if ExposedMembers and pPlayer:IsHuman() then   -- floating "+6 Food" over the tile (UI/PrimevalUI.lua)
		ExposedMembers.PrimevalMealText = ExposedMembers.PrimevalMealText or {};
		local shown = ExposedMembers.PrimevalMealText[playerID] or {};
		ExposedMembers.PrimevalMealText[playerID] = shown;
		table.insert(shown, { n = meals, x = plot:GetX(), y = plot:GetY(), food = meal, resource = res.ResourceType });
		if #shown > 6 then table.remove(shown, 1); end
	end
	Notify(playerID, Locale.Lookup("LOC_PRIMEVAL_FORAGE_TITLE", Locale.Lookup(res.Name)),
		Locale.Lookup("LOC_PRIMEVAL_FORAGE_BODY", meal, sci, cul, gold, fai, math.max(store - HUNGER, 0), MultiplyNeed(pPlayer)),
		plot:GetX(), plot:GetY());
	Relocate(plot, res);
	return store;
end

-- Returns true when the group has starved to death this turn (caller kills it).
local function Forage(playerID, pPlayer, pUnit)
	local here = Map.GetPlot(pUnit:GetX(), pUnit:GetY());
	if here == nil then return false; end
	local store = pUnit:GetProperty("PL_Food") or 0;
	if Yield(here, "YIELD_FOOD") >= 2 then store = store + 1; end
	local season = Season();
	if (season == 1 or season == 2) and WILD_FOOD_FEATURES[FeatureOf(here)] and HasTech(pPlayer, "TECH_GATHERING") then store = store + 1; end
	if here:IsCoastalLand() and HasTech(pPlayer, "TECH_BEACHCOMBING") then store = store + 1; end
	if NextToFreshWater(here) and HasTech(pPlayer, "TECH_FISHING") then store = store + 1; end
	if InGovernment(pPlayer, "GOVERNMENT_BAND_SOCIETY") then store = store + 1; end
	if not pPlayer:IsHuman() then
		-- an AI group stays on its start tile: on poor land it only broke even and never multiplied
		store = math.max(store, (pUnit:GetProperty("PL_Food") or 0) + 1) + AI_FORAGE_BONUS;
	end

	-- one meal a turn: skipped if the group already ate on arrival
	if (pUnit:GetProperty("PL_MealTurn") or -1) < ElapsedTurns() then
		local plot = FindMeal(playerID, pPlayer, here);
		if plot ~= nil then
			pUnit:SetProperty("PL_MealTurn", ElapsedTurns());
			pUnit:SetProperty("PL_MealsEaten", (pUnit:GetProperty("PL_MealsEaten") or 0) + 1);
			store = EatMeal(playerID, pPlayer, plot, store);
		end
	end

	-- eat
	store = store - HUNGER;
	if store < 0 then
		store = 0;
		local hungry = (pUnit:GetProperty("PL_Hungry") or 0) + 1;
		pUnit:SetProperty("PL_Hungry", hungry);
		pUnit:SetProperty("PL_Food", 0);
		if hungry == StarveTurns(pPlayer) - 2 then
			Notify(playerID, Locale.Lookup("LOC_PRIMEVAL_HUNGRY_TITLE"), Locale.Lookup("LOC_PRIMEVAL_HUNGRY_BODY", 2), pUnit:GetX(), pUnit:GetY());
		end
		return hungry >= StarveTurns(pPlayer) and CountNomads(pPlayer) > 1;
	end
	pUnit:SetProperty("PL_Hungry", 0);
	pUnit:SetProperty("PL_Food", store);
	Multiply(playerID, pPlayer, pUnit);
	return false;
end

-- (Band sizes and the first-city population bonus were replaced by Nomads multiplying.)

-- A human's research/civic choice, sent from UI/PrimevalUI.lua.
local function OnTargets(playerID, params)
	local pPlayer = Players[playerID];
	if pPlayer == nil or params == nil then return; end
	if params.Tech  ~= nil then pPlayer:SetProperty("PL_TargetTech",  tonumber(params.Tech)  or -1); end
	if params.Civic ~= nil then pPlayer:SetProperty("PL_TargetCivic", tonumber(params.Civic) or -1); end
end
GameEvents.PrimevalTargets.Add(OnTargets);

-- Campfire meeting (UI/PrimevalUI.lua): both peoples learn a little, once per pair.
local MEETING_GIFT = 4;
local function MeetingGift(pPlayer, choice)
	if pPlayer:GetCities():GetCount() == 0 then
		if choice == 2 then AddScience(pPlayer, MEETING_GIFT); else AddCulture(pPlayer, MEETING_GIFT); end
	elseif choice == 2 then   -- settled: the engine keeps the progress, so only add to it
		Try("MeetingScience", function() pPlayer:GetTechs():ChangeCurrentResearchProgress(MEETING_GIFT); end);
	else
		Try("MeetingCulture", function() pPlayer:GetCulture():ChangeCurrentCulturalProgress(MEETING_GIFT); end);
	end
end
local function OnMeeting(playerID, params)
	local other = params and tonumber(params.Other);
	local a, b = Players[playerID], other and Players[other];
	if a == nil or b == nil or a == b or not b:IsMajor() then return; end
	if a:GetProperty("PL_Campfire_" .. other) == 1 or not a:GetDiplomacy():HasMet(other) then return; end
	a:SetProperty("PL_Campfire_" .. other, 1);
	b:SetProperty("PL_Campfire_" .. playerID, 1);
	MeetingGift(a, params.Choice);
	MeetingGift(b, params.Choice);
	Log("p" .. playerID .. " met p" .. other .. " at the campfire, choice " .. tostring(params.Choice));
end
GameEvents.PrimevalMeeting.Add(function(playerID, params) Try("Meeting", function() OnMeeting(playerID, params); end); end);

-- ---------------------------------------------------------------------
-- Seasons (world, once per turn)
-- ---------------------------------------------------------------------
local function SeasonTick()
	local turn = Game.GetCurrentGameTurn();
	if Game:GetProperty("PL_SeasonTurn") == turn then return; end
	Game:SetProperty("PL_SeasonTurn", turn);
	local s = Season();
	if Game:GetProperty("PL_Season") ~= s then
		Game:SetProperty("PL_Season", s);
		for pid = 0, 62 do
			local p = Players[pid];
			if p and p:IsMajor() and p:IsAlive() then Notify(pid,Locale.Lookup("LOC_PRIMEVAL_SEASON_" .. SEASON_KEYS[s] .. "_TITLE"),
				Locale.Lookup("LOC_PRIMEVAL_SEASON_" .. SEASON_KEYS[s] .. "_BODY")); end
		end
	end
end

local function SetAbilityOn(pUnit, ability, on)
	pcall(function()
		local ab = pUnit:GetAbility();
		local n = ab:GetAbilityCount(ability);
		if on and n == 0 then ab:ChangeAbilityCount(ability, 1);
		elseif (not on) and n > 0 then ab:ChangeAbilityCount(ability, -n); end
	end);
end

local function SetRoaming(pUnit, on)
	pcall(function()
		local ab = pUnit:GetAbility();
		local n = ab:GetAbilityCount("ABILITY_PRIMEVAL_SUMMER_ROAMING");
		if on and n == 0 then ab:ChangeAbilityCount("ABILITY_PRIMEVAL_SUMMER_ROAMING", 1);
		elseif (not on) and n > 0 then ab:ChangeAbilityCount("ABILITY_PRIMEVAL_SUMMER_ROAMING", -n); end
	end);
end

-- ---------------------------------------------------------------------
-- Neolithic Revolution
-- ---------------------------------------------------------------------
local function CheckNeolithic(playerID, pPlayer)
	if pPlayer:GetProperty("PL_Neolithic") == 1 then return; end
	if not (HasTech(pPlayer, "TECH_AGRICULTURE") and HasCivic(pPlayer, "CIVIC_DIVISION_OF_LABOUR")) then return; end
	local capital = pPlayer:GetCities():GetCapitalCity();
	if capital == nil then return; end
	pPlayer:SetProperty("PL_Neolithic", 1);
	pPlayer:AttachModifierByID("PRIMEVAL_NEOLITHIC_HOUSING");
	if BUILDER then pcall(function() pPlayer:GetUnits():Create(BUILDER.Index, capital:GetX(), capital:GetY()); end); end
	Try("NeolithicGrowth", function() capital:ChangePopulation(1); end);   -- farming villages boomed
	Notify(playerID, Locale.Lookup("LOC_PRIMEVAL_NEOLITHIC_TITLE"), Locale.Lookup("LOC_PRIMEVAL_NEOLITHIC_BODY"), capital:GetX(), capital:GetY());
	Log("p" .. playerID .. " Neolithic Revolution");
end

-- ---------------------------------------------------------------------
-- First Warriors: a city defends with the strength of its people's best melee
-- unit, less 15. The stock game starts everyone with a Warrior; without one a
-- city has no strength at all and a barbarian Scout takes it in one blow.
-- So each people gets a Warrior with Hunting, or once barbarian camps appear.
-- ---------------------------------------------------------------------
local WARRIOR = GameInfo.Units["UNIT_WARRIOR"];
local function FirstWarriors(playerID, pPlayer)
	if WARRIOR == nil or pPlayer:GetProperty("PL_FirstWarriors") == 1 then return; end
	if not HasTech(pPlayer, "TECH_HUNTING") and Game:GetProperty("PRIMEVAL_Raiders") ~= 1 then return; end
	local capital = pPlayer:GetCities():GetCapitalCity();
	if capital == nil then return; end
	local plot = Map.GetPlot(capital:GetX(), capital:GetY());
	for _, u in ipairs(Units.GetUnitsInPlot(plot) or {}) do   -- one military unit per tile
		local info = GameInfo.Units[u:GetType()];
		if info ~= nil and info.FormationClass == "FORMATION_CLASS_LAND_COMBAT" then plot = FreeLandNear(plot); break; end
	end
	if plot == nil then return; end   -- no room: try again next turn
	local pNew = nil;
	Try("FirstWarriors", function() pNew = pPlayer:GetUnits():Create(WARRIOR.Index, plot:GetX(), plot:GetY()); end);
	if pNew == nil then return; end
	pPlayer:SetProperty("PL_FirstWarriors", 1);
	Notify(playerID, Locale.Lookup("LOC_PRIMEVAL_FIRST_WARRIORS_TITLE"), Locale.Lookup("LOC_PRIMEVAL_FIRST_WARRIORS_BODY"), plot:GetX(), plot:GetY());
	Log("p" .. playerID .. " first Warriors");
end

-- ---------------------------------------------------------------------
-- Turn driver
-- ---------------------------------------------------------------------
-- Meal tags (UI/PrimevalUI.lua): publish plain numbers for the interface,
-- so it never has to read live units (doing that crashed the game).
local function PublishNomads(playerID)
	if not ExposedMembers then return; end
	local p = Players[playerID];
	if p == nil or not p:IsHuman() then return; end
	local list = {};
	local need, full = MultiplyNeed(p), CountNomads(p) >= NomadHousing(p);
	for _, u in p:GetUnits():Members() do
		if u:GetType() == BAND_INDEX and u:GetX() >= 0 then
			table.insert(list, { x = u:GetX(), y = u:GetY(), need = need, full = full,
				meals = u:GetProperty("PL_MealsEaten") or 0, food = u:GetProperty("PL_Food") or 0 });
		end
	end
	ExposedMembers.PrimevalMeals = ExposedMembers.PrimevalMeals or {};   -- meal sound
	ExposedMembers.PrimevalMeals[playerID] = p:GetProperty("PL_Meals") or 0;
	ExposedMembers.PrimevalNomads = ExposedMembers.PrimevalNomads or {};
	ExposedMembers.PrimevalNomads[playerID] = list;
	ExposedMembers.PrimevalNomadsVersion = (ExposedMembers.PrimevalNomadsVersion or 0) + 1;
end

local function OnPlayerTurnStarted(playerID)
	SeasonTick();
	local pPlayer = Players[playerID];
	if pPlayer == nil or not pPlayer:IsMajor() then return; end

	local season = Season();
	local noCity = pPlayer:GetCities():GetCount() == 0;
	local units = 0;
	local starved = {};

	-- work from a snapshot of unit ids: Settlers may replace Nomads mid-loop
	local ids = {};
	for _, u in pPlayer:GetUnits():Members() do table.insert(ids, u:GetID()); end
	if ExposedMembers then ExposedMembers.PrimevalInTurnLoop = true; end
	for _, id in ipairs(ids) do
		local pUnit = pPlayer:GetUnits():FindID(id);
		if pUnit ~= nil and Map.GetPlot(pUnit:GetX(), pUnit:GetY()) ~= nil then
		units = units + 1;
		if IsLandUnit(pUnit) then
			CheckUnit(playerID, pPlayer, pUnit, season);
			if pUnit:GetType() == BAND_INDEX then
				SetRoaming(pUnit, season == 0 or season == 1);
				SetAbilityOn(pUnit, "ABILITY_PRIMEVAL_SONGLINES", HasPolicy(pPlayer, "POLICY_PRIMEVAL_SONGLINES"));
				SetAbilityOn(pUnit, "ABILITY_PRIMEVAL_THE_HUNT", HasPolicy(pPlayer, "POLICY_THE_HUNT"));
				if HasPolicy(pPlayer, "POLICY_PRIMEVAL_RITES_OF_PASSAGE") and pUnit:GetDamage() > 0 then
					pUnit:SetDamage(math.max(0, pUnit:GetDamage() - 10));
				end
				if noCity then CampfireLore(pPlayer, pUnit); end
				if Forage(playerID, pPlayer, pUnit) then table.insert(starved, pUnit); end
			elseif noCity and pUnit:GetType() == SETTLER_INDEX and not HasTech(pPlayer, "TECH_SHELTER") then
				CampfireLore(pPlayer, pUnit);   -- forced to settle at turn 30: research goes on until the city stands
			end
		end
		end
	end
	if ExposedMembers then ExposedMembers.PrimevalInTurnLoop = false; end
	-- never change the unit list while looping over it
	for _, pUnit in ipairs(starved) do
		local x, y = pUnit:GetX(), pUnit:GetY();
		if CountNomads(pPlayer) > 1 then
			pcall(function() UnitManager.Kill(pUnit); end);
			Notify(playerID, Locale.Lookup("LOC_PRIMEVAL_STARVED_TITLE"), Locale.Lookup("LOC_PRIMEVAL_STARVED_BODY"), x, y);
			Log("p" .. playerID .. " nomads starved");
		end
	end

	if pPlayer:IsHuman() then
		Try("ProgressLog", function()
			local t, c = pPlayer:GetTechs(), pPlayer:GetCulture();
			local tech, civic = -1, -1;
			pcall(function() tech = t:GetResearchingTech(); end);
			pcall(function() civic = c:GetProgressingCivic(); end);
			local tn = (tech and tech >= 0) and GameInfo.Technologies[tech].TechnologyType or "none";
			local cn = (civic and civic >= 0) and GameInfo.Civics[civic].CivicType or "none";
			Log(string.format("p%d turn %d: cities %d, tech %s %s/%s (UI %s), civic %s %s/%s (UI %s)",
				playerID, ElapsedTurns(), pPlayer:GetCities():GetCount(),
				tn, tostring((tech and tech >= 0) and (pPlayer:GetProperty("PL_TP_" .. tech) or 0) or "-"), tostring((tech and tech >= 0) and TechCost(pPlayer, tech) or "-"),
				tostring((pPlayer:GetProperty("PL_TargetTech"))),
				cn, tostring((civic and civic >= 0) and (pPlayer:GetProperty("PL_CP_" .. civic) or 0) or "-"), tostring((civic and civic >= 0) and CivicCost(pPlayer, civic) or "-"),
				tostring((pPlayer:GetProperty("PL_TargetCivic")))));
		end);
	end
	if not pPlayer:IsHuman() and ElapsedTurns() % 10 == 0 then
		Try("AILog", function()
			Log("p" .. playerID .. " AI turn " .. ElapsedTurns() .. ": civic " .. tostring(pPlayer:GetCulture():GetProgressingCivic()));
		end);
	end
	-- test log: which prehistoric cards are active, and how far Nomads can move
	if pPlayer:IsHuman() and noCity then
		Try("CardLog", function()
			local on = {};
			for _, pt in ipairs({ "POLICY_THE_HUNT", "POLICY_PRIMEVAL_SONGLINES", "POLICY_PRIMEVAL_RITES_OF_PASSAGE", "POLICY_PRIMEVAL_SPIRIT_ANIMALS" }) do
				if HasPolicy(pPlayer, pt) then table.insert(on, pt); end
			end
			local moves = {};
			for _, u in pPlayer:GetUnits():Members() do
				if u:GetType() == BAND_INDEX then
					local m = "?";
					pcall(function() m = u:GetMaxMoves(); end);
					table.insert(moves, tostring(m));
				end
			end
			Log("p" .. playerID .. " cards [" .. table.concat(on, ", ") .. "] season " .. season .. " nomad moves [" .. table.concat(moves, ", ") .. "]");
		end);
	end
	if units >= LABOUR_UNITS then CivicBoost(pPlayer, "CIVIC_DIVISION_OF_LABOUR"); end
	local groups = CountNomads(pPlayer);
	if groups >= 2 then CivicBoost(pPlayer, "CIVIC_KINSHIP"); end
	if groups >= 3 then CivicBoost(pPlayer, "CIVIC_COUNCIL_OF_ELDERS"); end
	if ElapsedTurns() > 4 * SEASON_TURNS then TechBoost(pPlayer, "TECH_ZODIAC"); end
	-- Writing: tallies kept between two villages
	if pPlayer:GetCities():GetCount() >= 2 then TechBoost(pPlayer, "TECH_WRITING"); end
	-- Foreign Trade: meet another people
	local met = false;
	pcall(function()
		for _, id in ipairs(PlayerManager.GetAliveMajorIDs()) do
			if id ~= playerID and pPlayer:GetDiplomacy():HasMet(id) then met = true; end
		end
	end);
	if met then CivicBoost(pPlayer, "CIVIC_FOREIGN_TRADE"); end
	Try("UnstickCivic", function() UnstickCivic(playerID, pPlayer); end);
	CheckNeolithic(playerID, pPlayer);
	FirstWarriors(playerID, pPlayer);
	SettleIfReady(playerID);
	Try("PublishNomads", function() PublishNomads(playerID); end);
	-- civics finished by script in earlier versions: make sure their unlocks exist
	if pPlayer:GetProperty("PL_UnlockSweep") ~= 1 then
		pPlayer:SetProperty("PL_UnlockSweep", 1);
		for cv in GameInfo.Civics() do
			if pPlayer:GetCulture():HasCivic(cv.Index) then UnlockForCivic(pPlayer, cv.Index); end
		end
	end
end
GameEvents.PlayerTurnStarted.Add(OnPlayerTurnStarted);

-- Kills and deaths: Hunting, Cooking, Ceremonial Burial, remembered dead.
local function OnUnitKilled(killedPlayerID, killedUnitID, killerPlayerID, killerUnitID)
	local killer, killed = Players[killerPlayerID], Players[killedPlayerID];
	if killer and killer:IsMajor() and killed and killed:IsBarbarian() then
		TechBoost(killer, "TECH_HUNTING");
		if HasTech(killer, "TECH_FIRE") then TechBoost(killer, "TECH_COOKING"); end
	end
	if killed and killed:IsMajor() then
		CivicBoost(killed, "CIVIC_CEREMONIAL_BURIAL");
		if HasCivic(killed, "CIVIC_CEREMONIAL_BURIAL") then SpiritFaith(killed, BURIAL_FAITH); end
	end
end
pcall(function() Events.UnitKilledInCombat.Add(OnUnitKilled); end);

-- Nomads eat a resource the moment they stop on it (this counts as next
-- turn's meal, so a group still eats once a turn).
local function OnUnitMoveComplete(playerID, unitID, x, y)
	local pPlayer = Players[playerID];
	if pPlayer == nil or not pPlayer:IsMajor() then return; end
	local pUnit = pPlayer:GetUnits():FindID(unitID);
	if pUnit == nil or pUnit:GetType() ~= BAND_INDEX then return; end
	local due = ElapsedTurns() + 1;
	if (pUnit:GetProperty("PL_MealTurn") or -1) >= due then return; end
	local plot = Map.GetPlot(x, y);
	if plot == nil or not CanEat(playerID, pPlayer, plot) then return; end
	pUnit:SetProperty("PL_MealTurn", due);
	Log("p" .. playerID .. " nomads ate on arrival");
	pUnit:SetProperty("PL_MealsEaten", (pUnit:GetProperty("PL_MealsEaten") or 0) + 1);
	local store = EatMeal(playerID, pPlayer, plot, pUnit:GetProperty("PL_Food") or 0);
	pUnit = pPlayer:GetUnits():FindID(unitID);   -- the meal may have finished Shelter
	if pUnit ~= nil and pUnit:GetType() == BAND_INDEX then
		pUnit:SetProperty("PL_Food", store);
		Multiply(playerID, pPlayer, pUnit);       -- a new group splits off at once
	end
	SettleIfReady(playerID);
end
-- Changing units, techs or the map inside the move event crashed the game,
-- so moves are queued and handled once the engine has finished its events.
local m_MoveQueue = {};
local function OnMoveQueued(a, b, c, d) table.insert(m_MoveQueue, { a, b, c, d }); end
local function FlushMoves()
	if #m_MoveQueue == 0 then return; end
	local q = m_MoveQueue; m_MoveQueue = {};
	local seen = {};
	for _, m in ipairs(q) do
		Try("MoveMeal", function() OnUnitMoveComplete(m[1], m[2], m[3], m[4]); end);
		seen[m[1]] = true;
	end
	for pid in pairs(seen) do Try("PublishNomads", function() PublishNomads(pid); end); end
end
if pcall(function() Events.GameCoreEventPublishComplete.Add(FlushMoves); end) then
	pcall(function() Events.UnitMoveComplete.Add(OnMoveQueued); end);
else
	Log("no GameCoreEventPublishComplete: arrival meals off (turn-start meals still work)");
end



Log("loaded");
