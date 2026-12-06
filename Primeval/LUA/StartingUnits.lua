-- LuaScript2
-- Author: Owner
-- DateCreated: 1/3/2018 4:30:35 PM
-- ---------------------------------------------------------------------------------

function OnPlayerTurnActivated(ePlayer:number, bFirstTimeThisTurn:boolean)
	-- local variables
	local pPlayer = Players[ ePlayer ];
    local pPlayerConfig :table = PlayerConfigurations[ePlayer];

	-- Only on the player's 1st turn
	local currentTurn = Game.GetCurrentGameTurn();
	print("PRIMEVAL: currentTurn = ", currentTurn);
	if currentTurn == GameConfiguration.GetStartTurn() then
		-- It's the first game turn for the player
		pPlayer = PlayerManager.GetPlayer(player);
		pPlayerUnits = pPlayer:GetUnits();

		if (pPlayer ~= nil) then
			for i, pUnit in pPlayerUnits:Members() do
				-- get data related to the unit
				local unitID 	= pUnit:GetID()
				--local unitKey   = pUnit:GetKey()
				local player    = pUnit:GetOwner()
				local unitTypeName = UnitManager.GetTypeName(pUnit);
				local pPlot = Map.GetPlot(pUnit:GetX(), pUnit:GetY());
				--local iUnit = GameInfo.Units[sToUnit].Index
				local playerStartPlot = pPlayer:GetStartingPlot();

				-- Warrior units
				if "LOC_UNIT_WARRIOR_NAME" == unitTypeName then
					print("PRIMEVAL: I ", tostring(i));
					--print("PRIMEVAL: PLAYER ", tostring(pPlayer));
					--print("PRIMEVAL: pUNIT ", tostring(pUnit));
					--print("Type of pUNIT is ", type(pUnit));
					print("PRIMEVAL: STARTPLOT [" .. tostring(playerStartPlot:GetX()) .. "," .. tostring(playerStartPlot:GetY()) .. "]");
					--ChangeAllUnits(pUnit, "UNIT_SCOUT", null)				
			
					local iScout = GameInfo.Units["UNIT_SCOUT"].Index -----------------set unit
					--player:InitUnit (GameInfoTypes["UNIT_SCOUT"], playerStartPlot:GetX(), playerStartPlot:GetY());
					local pStartUnit = pPlayerUnits:Create(iScout, pUnit:GetX(), pUnit:GetY());
					-- REMOVE LEGACY GAME START UNITS
					UnitManager.Kill(pUnit);
					print("PRIMEVAL: Deleted legacy warrior [", unitID, "]");
				end

				-- Settler units
				if  unitTypeName == "LOC_UNIT_SETTLER_NAME" then
					--pUnit.HasHiddenVisibility = true;
					--UnitManager.Kill(pUnit);
					--print("PRIMEVAL: Deleted legacy settler [", unitID, "]");
				end
			end
		end
	else
		print("PRIMEVAL: pPlayer is NULL");
	end
end


function Initialize()
	Events.PlayerTurnActivated.Add(OnPlayerTurnActivated);
	print("PRIMEVAL: Added OnPlayerTurnActivated event");
	--Events.LoadScreenClose.Add(OnLoadScreenClose)
end

Initialize();