-- LuaScript1
-- Author: Owner
-- DateCreated: 6/18/2017 2:42:56 PM
--------------------------------------------------------------

local numSettlers = 2  --------------------------------------------set number of extra starting settlers for player
local numScouts   = 5  --------------------------------------------set number of extra starting scouts
local numBuilders = 1 ---------------------------------------------set number of extra starting builders
-- local TechOne = GameInfo.Technologies["TECH_POTTERY"]; ------------set technology
-- local TechTwo = GameInfo.Technologies["TECH_ANIMAL_HUSBANDRY"]; ---set technology
-- local TechThree = GameInfo.Technologies["TECH_MINING"]; -----------set technology to start with less techs, local TechThree;
-- local PlayerGold = 100--------------------------------------------set gold

--local iHunter = GameInfo.Units["UNIT_HUNTER"].Index -------------set unit
local iScout = GameInfo.Units["UNIT_SCOUT"].Index -----------------set unit
local iSettler = GameInfo.Units["UNIT_SETTLER"].Index -------------set unit
local iBuilder = GameInfo.Units["UNIT_BUILDER"].Index -------------set unit


local function pplayer(sFromUnit, sToUnit, pPlayer)
	print("PRIMEVAL ChangeAllUnits: Entered ChangeAllUnits ")
	-- make a table of units to work with
	local pUnit
	local unitType
	local tPlayerUnits
	if ( pPlayer ~= nil ) then
		tPlayerUnits = pPlayer:GetUnits()
		print("PRIMEVAL ChangeAllUnits: Working with player ", tostring(pPlayer), " units only")
	else
		tPlayerUnits = GameInfo.Units()
		print("PRIMEVAL ChangeAllUnits: Working with all game units ")
	end

	-- for each game unit in the table (except settlers)
	-- for k, v in pairs(arr) do
	local minorPlayers = PlayerManager.GetAliveMinors()
	local minorStartPos
	for j, player in ipairs(minorPlayers) do
		local units = player:GetUnits();
		for k, unit in units:Members() do
		local unitTypeName = UnitManager.GetTypeName(unit)
		if unitTypeName == "LOC_UNIT_SETTLER_NAME" then
			table.insert(minorStartPos, Map.GetPlot(unit:GetX(), unit:GetY()))
		end
		local unitOwner = UnitManager.GetOwnerName(unit)
	end

	local majorPlayers = PlayerManager.GetAliveMajors()
		
	local allPlayers = TableConcat(minorPlayers, majorPlayers)
	for j, player in ipairs(allPlayers) do
			local units = player:GetUnits();
			for k, unit in units:Members() do
				local unitTypeName = UnitManager.GetTypeName(unit)
				local unitOwner = UnitManager.GetOwnerName(unit)


				print("PRIMEVAL: ", tostring(j), tostring(k), tostring(unitTypeName), tostring(unitOwner))
				--print("PRIMEVAL: ", tostring(j), tostring(k), tostring(player:TypeName()), 
				--tostring(player:GetEra()), tostring(unit:GetTypeName()))
			end
	end

		
	for pUnit in tPlayerUnits do		-- tPlayerUnits do   -- attempt to index a nil value
		if pUnit ~= nil then
			local unit = UnitManager.GetUnit(pUnit)
			print("PRIMEVAL: loop = ", pUnit.Index, " typename ", tostring(unit:GetTypeName())) -- just for debugging
		end
	end
	
	-- for each game unit in the table (except settlers)
	for pUnit in pPlayer:GetUnits() do		-- tPlayerUnits do   -- attempt to index a nil value
		print("PRIMEVAL: loop = ", pUnit.Index); -- just for debugging
		print("ChangeAllUnits: TypeName = ", pUnit:GetTypeName()) -- function expected instead of nil

		--pUnit = tPlayerUnits[unit] -- ERROR: attempt to index a function value

		if pUnit then
			unitType = pUnit:GetType() -- *** ERROR: function expected instead of nil ***
			if unitType ~= "UNIT_SETTLER" then
				-- 
				print("PRIMEVAL ChangeAllUnits: unitType = ", tostring(unitType), " sFromUnit = ", tostring(sFromUnit) )
				if (unitType == sFromUnit) then
					-- get data related to the unit
					local unitID 	= pUnit:GetID()
					local unitKey   = pUnit:GetKey()
					local player    = pUnit:GetOwner()
					local pPlayerUnits = player:GetUnits()
					local pPlot = Map.GetPlot(unit:GetX(), unit:GetY());
					local iUnit = GameInfo.Units[sToUnit].Index
					-- destroy the unit & replace it with another unit
					UnitManager.Kill(pUnit)
					print("ChangeAllUnits: Deleted unit ", tostring(unitType), " for player ", 
						  tostring(player), " [ID ", tostring(unitID), "]")
					local pNewUnit = pPlayerUnits:Create(iUnit, pPlot:GetX(), pPlot:GetY())
					print("ChangeAllUnits: Spawned new unit ", tostring(pNewUnit:GetType()), " for player ", 
						  tostring(player), " [ID ", tostring(unitID), "]")
				end
			end
		else
			print ("PRIMEVAL ChangeAllUnits: WARNING - tried to initialize nil unit at index ", pUnit.Index)
		end
	end
end
end


function OnPlayerTurnActivated(player, bIsFirstTime)
	-- 
	local currentTurn = Game.GetCurrentGameTurn()
	print("PRIMEVAL: currentTurn = ", currentTurn)
	if currentTurn == GameConfiguration.GetStartTurn() then
		ChangeAllUnits("UNIT_WARRIOR", "UNIT_SCOUT", null)
	end
end

function OnPlayerEraChanged(player, bIsFirstTime)
	print("PRIMEVAL: OnPlayerEraChanged event entered");
	local pPlayer = PlayerManager.GetPlayer(player);
	local Era = pPlayer.GetEra.TypeName;
	if Era == "ERA_ANCIENT_NAME" then
		print("PRIMEVAL: OnPlayerEraChanged era is ERA_ANCIENT_NAME");
		local pPlayerUnits = pPlayer:GetUnits();
		for i, pUnit in pPlayerUnits:Members() do
			unitTypeName = UnitManager.GetTypeName(pUnit);
			if unitTypeName == "LOC_UNIT_SCOUT_NAME" then
				
			end
		end
	end
end

function Initialize()
	--GameEvents.OnGameTurnStarted.Add(OnGameTurnStarted);
	--GameCoreEvent.TurnBegin.Add(OnTurnBegin);
	--Events.LocalPlayerChanged.Add(OnPlayerTurnActivated);
	--print("PRIMEVAL: Initialise start");
	Events.PlayerTurnActivated.Add(OnPlayerTurnActivated);
	print("PRIMEVAL: Added OnPlayerTurnActivated event");
	Events.LoadScreenClose.Add(OnLoadScreenClose)


	-- OnPlayerEraChanged event
	--GameCoreEvent.PlayerEraChanged.Add(OnPlayerEraChanged);
	--print("PRIMEVAL: Added OnPlayerEraChanged event");
	
end

function OnLoadScreenClose()
	Events.PlayerEraChanged.Add(PlayerProgressedEras)
end


function PlayerProgressedEras(iPlayer, iPlayerEra)
	--fires on game start / game load so needs to be delayed to LoadScreenClose activation
	print("PRIMEVAL Events.PlayerEraChanged fired for function PlayerProgressedEras")
	if PlayerConfigurations[iPlayer]:GetCivilizationTypeName() == sRequiredPlayerCivName then
		local pPlayer = Players[iPlayer]
		local pCities = pPlayer:GetCities();
		if pCities:GetCount() > 0 then
			print("[PlayerProgressedEras] Player # " .. iPlayer .. " has some cities")
			for i, pCity in pCities:Members() do
				--do stuff for each city here such as call a function like the one here:
				UpdateEraBuildingsLockersAndProgresses(pCity, iPlayer, iPlayerEra)
			end
		else
			print("[PlayerProgressedEras] Player # " .. iPlayer .. " has no cities")
		end
	end
end

function GetRandomPlot()
	local mapsize = _G_MAP_SIZE

end

function TableConcat(t1,t2)
    for i=1,#t2 do
        t1[#t1+1] = t2[i]
    end
    return t1
end

local function IsEmpty(s)
  return s == nil or s == ''
end

local function IsNotEmpty(s)
  return s ~= nil or s ~= ''
end

local function IsNull(s)
  return s == nil
end


Initialize();
