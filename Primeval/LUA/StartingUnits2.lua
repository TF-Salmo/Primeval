-- LuaScript2
-- Author: Owner
-- DateCreated: 6/19/2017 7:18:49 PM
--------------------------------------------------------------

function OnPlayerTurnActivated(player, bIsFirstTime)
	-- local variables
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
	local LegacyUnits = {};

	local currentTurn = Game.GetCurrentGameTurn();
	print("PRIMEVAL: currentTurn = ", currentTurn);
	if currentTurn == GameConfiguration.GetStartTurn() then
		-- It's the first game turn for the player
		-- make a table of units to work with
		local pUnit
		local unitType
		local tPlayerUnits
		if (pPlayer ~= nil ) then
			tPlayerUnits = pPlayer:GetUnits()
			print("PRIMEVAL ChangeAllUnits: Working with player ", tostring(pPlayer), " units only")
		else
			tPlayerUnits = GameInfo.Units()
			print("PRIMEVAL ChangeAllUnits: Working with all game units ")
		end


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
				print("PRIMEVAL: PLAYER ", tostring(pPlayer));
				print("PRIMEVAL: pUNIT ", tostring(pUnit));
				print("Type of pUNIT is ", type(pUnit));
				print("PRIMEVAL: iSCOUT ", iScout);
				ChangeAllUnits(pUnit, "UNIT_SCOUT"); --------------------------
				print("PRIMEVAL: DEBUG E", i);
				--pNewUnit = pPlayerUnits:Create(iScout, pPlot:GetX(), pPlot:GetY());
				--print("PRIMEVAL: Created scout [", pNewUnit:GetID(), "]");
			end
			-- Warrior units
			if "LOC_UNIT_WARRIOR_NAME" == unitTypeName then
				UnitManager.Kill(pUnit);
				print("PRIMEVAL: Deleted legacy warrior [", ID, "]");
			end

			-- Settler units
			if  unitTypeName == "LOC_UNIT_SETTLER_NAME" then
				--pUnit.HasHiddenVisibility = true;
				UnitManager.Kill(pUnit);
				print("PRIMEVAL: Deleted legacy settler [", ID, "]");
			end
		end
		-- destroy legacy units
		--for i, pUnit in LegacyUnits:Members() do
		--	UnitManager.Kill(pUnit);
		--end
	end
end


	-- sanity checks --------
	print("ChangeAllUnits: type of player ", type(player)); -- table --
	if ( player == nil ) or ( type(player) ~= "table" ) or ( target.removeSelf == nil ) then
      print("ChangeAllUnits Error: player is not a player object!" )
      return false
    end
	print("ChangeAllUnits: type of fromunit ", type(fromUnit)); -- 
	if ( FromUnit == nil ) or ( type(FromUnit) ~= "table" ) or ( target.removeSelf == nil ) then
      print("ChangeAllUnits Error: FromUnit is not a unit object!" )
      return false
    end
	print("ChangeAllUnits: type of iToUnit ", type(iTounit)); -- 
	if ( iToUnit == nil ) or ( type(iToUnit) ~= "number" ) or ( target.removeSelf == nil ) then
      print("ChangeAllUnits Error: iToUnit is not an index object!" )
      return false
    end
	-- ---------------------			


function Initialize()
	Events.PlayerTurnActivated.Add(OnPlayerTurnActivated);
	print("PRIMEVAL: Added OnPlayerTurnActivated event");
	Events.LoadScreenClose.Add(OnLoadScreenClose)
end

Initialize();