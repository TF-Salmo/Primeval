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


function OnPlayerTurnActivated(player, bIsFirstTime)
	-- local variables
	local currentTurn = Game.GetCurrentGameTurn();
	print("PRIMEVAL: currentTurn = ", currentTurn);
	if currentTurn == GameConfiguration.GetStartTurn() then

		local SpawnTurn = 0;
		local pPlayer;
		local pPlayerUnits;	
		local adjacentPlot;
		local unitPlot;
		local pUnit;
		local pNewUnit;
		local unitTypeName;
		local Hunter = GameInfo.Units["UNIT_SCOUT"];
		local ID;
		local pGameUnits;
		local LegacyUnits = {};


		--pPlayer = Players[player];
		pPlayer = PlayerManager.GetPlayer(player);
		pPlayerUnits = pPlayer:GetUnits();
		--print("PRIMEVAL: player = ", pPlayer:TypeName());

		for i, pUnit in pPlayerUnits:Members() do
			print("PRIMEVAL: loop = ", i);
			unitTypeName = UnitManager.GetTypeName(pUnit);
			pPlot = Map.GetPlot(pUnit:GetX(), pUnit:GetY());
			ID = pUnit:GetID();
			
			-- New scout unit
			if i == 1 then
				pNewUnit = pPlayerUnits:Create(iScout, pPlot:GetX(), pPlot:GetY());
				print("PRIMEVAL: Created scout [", pNewUnit:GetID(), "]");
			end
			-- Warrior units
			if "LOC_UNIT_WARRIOR_NAME" == unitTypeName then
				UnitManager.Kill(pUnit);
				print("PRIMEVAL: Deleted legacy warrior [", ID, "]");
			end

			-- Settler units
			if  unitTypeName == "LOC_UNIT_SETTLER_NAME" then
				--pUnit.HasHiddenVisibility = true;
				--UnitManager.Kill(pUnit);
				print("PRIMEVAL: Deleted legacy settler [", ID, "]");
			end
		end
		-- destroy legacy units
		--for i, pUnit in LegacyUnits:Members() do
		--	UnitManager.Kill(pUnit);
		--end
	end
end

function Initialize()
	--GameEvents.OnGameTurnStarted.Add(OnGameTurnStarted);
	--GameCoreEvent.TurnBegin.Add(OnTurnBegin);
	--Events.LocalPlayerChanged.Add(OnPlayerTurnActivated);
	--print("PRIMEVAL: Initialise start");
	Events.PlayerTurnActivated.Add(OnPlayerTurnActivated);
	print("PRIMEVAL: Added OnPlayerTurnActivated event");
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
