-- GameData1
-- Author: Owner
-- DateCreated: 6/18/2017 1:15:31 PM
--------------------------------------------------------------

-- ===============================================================================
--                        LEGACY UNITS TECH REQUIREMENTS						--
-- ===============================================================================
-- UNIT SETTLER ---
UPDATE Units SET PrereqTech = "TECH_SHELTER" WHERE UnitType = "UNIT_SETTLER";

-- UNIT SLINGER ---
UPDATE Units SET PrereqTech = "TECH_STONE_TOOLS" WHERE UnitType = "UNIT_SLINGER";

-- UNIT BUILDER ---
UPDATE Units SET PrereqTech = "TECH_ZODIAC" WHERE UnitType = "UNIT_BUILDER";

-- UNIT WARRIOR ---
UPDATE Units SET PrereqTech = "TECH_HUNTING" WHERE UnitType = "UNIT_WARRIOR";


-- ===============================================================================
--                        LEGACY CIVILISATION STARTING UNITS				--
-- ===============================================================================
-- SUMARIA CIVILISATION
UPDATE Units SET PrereqTech = "TECH_POTTERY" WHERE UnitType = "UNIT_SUMERIAN_WAR_CART";
-- AZTEC CIVILISATION
UPDATE Units SET PrereqTech = "TECH_POTTERY" WHERE UnitType = "UNIT_AZTEC_EAGLE_WARRIOR";

-- DEBUGGING SETTLER NEEDED???
--UPDATE Units SET Name = "Nomad" WHERE UnitType = "UNIT_SETTLER";

-- ===============================================================================
--                        NEW STARTING UNITS				--
-- ===============================================================================
-- Remove any previous Pre-History Era Units
--DELETE * FROM MajorStartingUnits WHERE Era = "ERA_PREHISTORIC";

-- Add new starting units
INSERT INTO MajorStartingUnits (Unit, Era, District, Quantity, NotStartTile, OnDistrictCreated, AiOnly, MinDifficulty, DifficultyDelta ) 
	   VALUES ("UNIT_SCOUT", "ERA_PREHISTORIC", "DISTRICT_CITY_CENTER", "1", "1", "0", "0", NULL, "0"); 

INSERT INTO MajorStartingUnits (Unit, Era, District, Quantity, NotStartTile, OnDistrictCreated, AiOnly, MinDifficulty, DifficultyDelta ) 
	   VALUES ("UNIT_WARRIOR", "ERA_PREHISTORIC", "DISTRICT_CITY_CENTER", "2", "1", "0", "0", NULL, "0"); 


