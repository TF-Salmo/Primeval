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
local LORE_CULTURE   = 1;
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

local function TechBoost(pPlayer, techType)
	local t = GameInfo.Technologies[techType];
	if t == nil or pPlayer:GetTechs():HasTech(t.Index) then return; end
	local key = "PL_TB_" .. techType;
	if pPlayer:GetProperty(key) == 1 then return; end
	pPlayer:SetProperty(key, 1);
	pcall(function() pPlayer:GetTechs():TriggerBoost(t.Index, 0); end);
end

local function CivicBoost(pPlayer, civicType)
	local c = GameInfo.Civics[civicType];
	if c == nil or pPlayer:GetCulture():HasCivic(c.Index) then return; end
	local key = "PL_CB_" .. civicType;
	if pPlayer:GetProperty(key) == 1 then return; end
	pPlayer:SetProperty(key, 1);
	pcall(function() pPlayer:GetCulture():TriggerBoost(c.Index, 0); end);
end

local function AddFaith(pPlayer, n) pcall(function() pPlayer:GetReligion():ChangeFaithBalance(n); end); end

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
			local faith = WONDER_FAITH + (HasTech(pPlayer, "TECH_ZODIAC") and WONDER_FAITH or 0);
			AddFaith(pPlayer, faith);
			Notify(playerID, Locale.Lookup("LOC_PRIMEVAL_SACRED_TITLE"), Locale.Lookup("LOC_PRIMEVAL_SACRED_BODY", faith), wonderPlot:GetX(), wonderPlot:GetY());
		end
	elseif nearMountain then
		local last = pPlayer:GetProperty("PL_MountainTurn") or -99;
		if ElapsedTurns() - last >= MOUNTAIN_COOLDOWN then
			pPlayer:SetProperty("PL_MountainTurn", ElapsedTurns());
			AddFaith(pPlayer, MOUNTAIN_FAITH);
		end
	end

	-- Winter
	if season == 3 then
		local cold = (terrain == "TERRAIN_TUNDRA" or terrain == "TERRAIN_TUNDRA_HILLS" or terrain == "TERRAIN_SNOW" or terrain == "TERRAIN_SNOW_HILLS");
		if cold and plot:GetOwner() ~= playerID and not HasTech(pPlayer, "TECH_FIRE") then
			pUnit:SetDamage(math.min(90, pUnit:GetDamage() + WINTER_DAMAGE));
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
local function AutoTech(pPlayer)
	local t = pPlayer:GetTechs();
	local best = nil;
	for row in GameInfo.Technologies() do
		if not t:HasTech(row.Index) and (best == nil or row.Cost < best.Cost)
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
local function AutoCivic(pPlayer)
	local c = pPlayer:GetCulture();
	local best = nil;
	for row in GameInfo.Civics() do
		if not c:HasCivic(row.Index) and (best == nil or row.Cost < best.Cost)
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
local function AddScience(pPlayer, n)
	if n <= 0 then return; end
	Try("AddScience", function()
		local t = pPlayer:GetTechs();
		local tech = TargetTech(pPlayer);
		if tech == nil then return; end
		local prog = (t:GetResearchProgress(tech) or 0) + n;
		local cost = t:GetResearchCost(tech) or 0;
		if cost > 0 and prog >= cost then
			t:SetResearchProgress(tech, cost);
			t:SetTech(tech, true);
		else
			t:SetResearchProgress(tech, prog);
		end
	end);
end

-- Add culture to the current civic; finish it when it is paid for.
local function AddCulture(pPlayer, n)
	if n <= 0 then return; end
	Try("AddCulture", function()
		local c = pPlayer:GetCulture();
		local civic = TargetCivic(pPlayer);
		if civic == nil then return; end
		if c:GetProgressingCivic() ~= civic then c:SetProgressingCivic(civic); end
		c:ChangeCurrentCulturalProgress(n);
		local cost = c:GetCultureCost(civic) or 0;
		if cost > 0 and (c:GetCulturalProgress(civic) or 0) >= cost then c:SetCivic(civic, true); end
	end);
end

local function CampfireLore(pPlayer, pUnit)
	local here = Map.GetPlot(pUnit:GetX(), pUnit:GetY()):GetIndex();
	local rested = (pUnit:GetProperty("PL_LastPlot") == here);
	pUnit:SetProperty("PL_LastPlot", here);
	local bonus = (pUnit:GetProperty("PL_Size") or 1) - 1;   -- bigger bands know more
	AddScience(pPlayer, LORE_SCIENCE + bonus);
	AddCulture(pPlayer, LORE_CULTURE + bonus + (rested and LORE_REST_BONUS or 0));
end

-- ---------------------------------------------------------------------
-- Band Growth: a band eats what it lands on and grows until it can
-- found a city.
--   Eating a visible resource (each tile once per FORAGE_COOLDOWN turns):
--     Food  -> the band's Food (unit property PL_Food) + RESOURCE_MEAL
--     Food + Production -> Science, Gold -> Gold, Faith -> Faith,
--     luxuries -> Culture.
--   Any other tile with 2+ Food: +1 Food (gathering on the move).
--   Size (unit property PL_Size) from Food:
--     1 Family  ->  2 Clan (15)  ->  3 Tribe (35)  ->  4 Great Tribe (60)
--   Each size above 1 adds +1 Science and +1 Culture to Campfire Lore.
--   PrimevalBands.lua settles a Tribe (or a Clan that knows Shelter).
--   First city population = band size: Family/Clan 1, Tribe 2, Great Tribe 3.
-- ---------------------------------------------------------------------
local FORAGE_COOLDOWN = 8;
local RESOURCE_MEAL   = 4;
local LUXURY_CULTURE  = 2;
local SIZE_FOOD       = { 0, 15, 35, 60 };   -- food needed for size 1..4
local SIZE_KEYS       = { "FAMILY", "CLAN", "TRIBE", "GREAT_TRIBE" };

local function Yield(plot, yieldType)
	local y = GameInfo.Yields[yieldType];
	local v = 0;
	if y then Try("GetYield", function() v = plot:GetYield(y.Index) or 0; end); end
	return v;
end

local function ResourceVisible(pPlayer, res)
	return res.PrereqTech == nil or HasTech(pPlayer, res.PrereqTech);
end

local function SizeForFood(food)
	local size = 1;
	for s = 1, #SIZE_FOOD do if food >= SIZE_FOOD[s] then size = s; end end
	return size;
end

local function BandSize(pUnit) return pUnit:GetProperty("PL_Size") or 1; end

local function Feed(playerID, pPlayer, pUnit, amount)
	if amount <= 0 then return; end
	local food = (pUnit:GetProperty("PL_Food") or 0) + amount;
	pUnit:SetProperty("PL_Food", food);
	local old, new = BandSize(pUnit), SizeForFood(food);
	if new > old then
		pUnit:SetProperty("PL_Size", new);
		Notify(playerID, Locale.Lookup("LOC_PRIMEVAL_SIZE_" .. SIZE_KEYS[new] .. "_TITLE"),
			Locale.Lookup("LOC_PRIMEVAL_SIZE_" .. SIZE_KEYS[new] .. "_BODY"), pUnit:GetX(), pUnit:GetY());
		Log("p" .. playerID .. " band grew to size " .. new);
	end
end

local function Forage(playerID, pPlayer, pUnit)
	local plot = Map.GetPlot(pUnit:GetX(), pUnit:GetY());
	if plot == nil then return; end
	local food = Yield(plot, "YIELD_FOOD");

	local r = plot:GetResourceType();
	local res = (r ~= nil and r >= 0) and GameInfo.Resources[r] or nil;
	local key = "PL_Forage_" .. playerID;
	local last = plot:GetProperty(key);
	local canEat = res ~= nil and ResourceVisible(pPlayer, res)
		and (last == nil or ElapsedTurns() - last >= FORAGE_COOLDOWN);
	if not canEat then
		if food >= 2 then Feed(playerID, pPlayer, pUnit, 1); end
		return;
	end
	plot:SetProperty(key, ElapsedTurns());

	local meal = food + RESOURCE_MEAL;
	local sci  = food + Yield(plot, "YIELD_PRODUCTION") + Yield(plot, "YIELD_SCIENCE");
	local cul  = Yield(plot, "YIELD_CULTURE") + (res.ResourceClassType == "RESOURCECLASS_LUXURY" and LUXURY_CULTURE or 0);
	local gold = Yield(plot, "YIELD_GOLD");
	local fai  = Yield(plot, "YIELD_FAITH");
	AddScience(pPlayer, sci);
	AddCulture(pPlayer, cul);
	if gold > 0 then Try("Gold", function() pPlayer:GetTreasury():ChangeGoldBalance(gold); end); end
	if fai > 0 then AddFaith(pPlayer, fai); end
	Feed(playerID, pPlayer, pUnit, meal);
	local total = pUnit:GetProperty("PL_Food") or 0;
	local size = BandSize(pUnit);
	local nextFood = SIZE_FOOD[size + 1];
	Notify(playerID, Locale.Lookup("LOC_PRIMEVAL_FORAGE_TITLE", Locale.Lookup(res.Name)),
		Locale.Lookup("LOC_PRIMEVAL_FORAGE_BODY", meal, sci, cul, gold, fai,
			Locale.Lookup("LOC_PRIMEVAL_SIZE_" .. SIZE_KEYS[size] .. "_NAME"), total,
			nextFood and Locale.Lookup("LOC_PRIMEVAL_FORAGE_NEXT", nextFood - total) or ""),
		plot:GetX(), plot:GetY());
end

-- The first city starts with the band's people: Tribe +1, Great Tribe +2.
-- PrimevalBands.lua stores the size in player property PL_SettleSize.
local function OnCityBuilt(playerID, cityID, x, y)
	local pPlayer = Players[playerID];
	if pPlayer == nil or not pPlayer:IsMajor() then return; end
	if pPlayer:GetCities():GetCount() ~= 1 then return; end
	local size = pPlayer:GetProperty("PL_SettleSize") or 1;
	pPlayer:SetProperty("PL_SettleSize", 0);
	local pop = math.max(0, size - 2);
	if pop <= 0 then return; end
	Try("SettlePop", function()
		local city = CityManager.GetCity(playerID, cityID);
		if city then city:ChangePopulation(pop); end
	end);
	Notify(playerID, Locale.Lookup("LOC_PRIMEVAL_STORES_TITLE"), Locale.Lookup("LOC_PRIMEVAL_STORES_BODY", Locale.Lookup("LOC_PRIMEVAL_SIZE_" .. SIZE_KEYS[math.min(size, #SIZE_KEYS)] .. "_NAME"), pop + 1), x, y);
end
GameEvents.CityBuilt.Add(OnCityBuilt);

-- A human's research/civic choice, sent from UI/PrimevalUI.lua.
local function OnTargets(playerID, params)
	local pPlayer = Players[playerID];
	if pPlayer == nil or params == nil then return; end
	if params.Tech  ~= nil then pPlayer:SetProperty("PL_TargetTech",  tonumber(params.Tech)  or -1); end
	if params.Civic ~= nil then pPlayer:SetProperty("PL_TargetCivic", tonumber(params.Civic) or -1); end
end
GameEvents.PrimevalTargets.Add(OnTargets);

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
	Notify(playerID, Locale.Lookup("LOC_PRIMEVAL_NEOLITHIC_TITLE"), Locale.Lookup("LOC_PRIMEVAL_NEOLITHIC_BODY"), capital:GetX(), capital:GetY());
	Log("p" .. playerID .. " Neolithic Revolution");
end

-- ---------------------------------------------------------------------
-- Turn driver
-- ---------------------------------------------------------------------
local function OnPlayerTurnStarted(playerID)
	SeasonTick();
	local pPlayer = Players[playerID];
	if pPlayer == nil or not pPlayer:IsMajor() then return; end

	local season = Season();
	local noCity = pPlayer:GetCities():GetCount() == 0;
	local units = 0;

	for _, pUnit in pPlayer:GetUnits():Members() do
		units = units + 1;
		if IsLandUnit(pUnit) then
			CheckUnit(playerID, pPlayer, pUnit, season);
			if pUnit:GetType() == BAND_INDEX then
				SetRoaming(pUnit, season == 0 or season == 1);
				if noCity then CampfireLore(pPlayer, pUnit); end
				Forage(playerID, pPlayer, pUnit);
			end
		end
	end

	if pPlayer:IsHuman() then
		Try("ProgressLog", function()
			local t, c = pPlayer:GetTechs(), pPlayer:GetCulture();
			local tech, civic = t:GetResearchingTech(), c:GetProgressingCivic();
			local tn = (tech and tech >= 0) and GameInfo.Technologies[tech].TechnologyType or "none";
			local cn = (civic and civic >= 0) and GameInfo.Civics[civic].CivicType or "none";
			Log(string.format("p%d turn %d: cities %d, tech %s %s/%s (UI %s), civic %s %s/%s (UI %s)",
				playerID, ElapsedTurns(), pPlayer:GetCities():GetCount(),
				tn, tostring(tech and tech >= 0 and t:GetResearchProgress(tech) or "-"), tostring(tech and tech >= 0 and t:GetResearchCost(tech) or "-"),
				tostring(pPlayer:GetProperty("PL_TargetTech")),
				cn, tostring(civic and civic >= 0 and c:GetCulturalProgress(civic) or "-"), tostring(civic and civic >= 0 and c:GetCultureCost(civic) or "-"),
				tostring(pPlayer:GetProperty("PL_TargetCivic"))));
		end);
	end
	if units >= LABOUR_UNITS then CivicBoost(pPlayer, "CIVIC_DIVISION_OF_LABOUR"); end
	if ElapsedTurns() > 4 * SEASON_TURNS then TechBoost(pPlayer, "TECH_ZODIAC"); end
	CheckNeolithic(playerID, pPlayer);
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
		if HasCivic(killed, "CIVIC_CEREMONIAL_BURIAL") then AddFaith(killed, BURIAL_FAITH); end
	end
end
pcall(function() Events.UnitKilledInCombat.Add(OnUnitKilled); end);

Log("loaded");
