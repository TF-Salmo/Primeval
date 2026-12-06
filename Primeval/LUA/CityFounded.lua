-- LuaScript3
-- Author: Owner
-- DateCreated: 6/20/2017 11:56:20 AM
--------------------------------------------------------------

--local iHunter = GameInfo.Units["UNIT_HUNTER"].Index -------------set unit
local iScout = GameInfo.Units["UNIT_SCOUT"].Index -----------------set unit
local iSettler = GameInfo.Units["UNIT_SETTLER"].Index -------------set unit
local iBuilder = GameInfo.Units["UNIT_BUILDER"].Index -------------set unit
local playerID;
local cityID;
local pCity;
local x;
local y;
local pPlayer;
local pUnit;

local function OnCityAddedToMap(playerID, cityID, x, y)
	print("PRIMEVAL: DEBUG A");
	pPlayer = PlayerManager.GetPlayer(playerID);
	print("PRIMEVAL: DEBUG B");
	pNewUnit = pPlayerUnits:Create(iSettler, x, y);
	print("PRIMEVAL: DEBUG C");
	pCity = CityManager.DestroyCity(cityID);
	print("PRIMEVAL: DEBUG D");
end

function Initialize()
	--GameCoreEvent.CityAddedToMap.Add(OnCityAddedToMap);
	--print("PRIMEVAL: Added OnCityAddedToMap event");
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

