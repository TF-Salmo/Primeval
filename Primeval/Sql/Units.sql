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

-- Add new starting units (adapted from the Prehistoric Era mod's Nomadic Start):
-- no Settler at the start - you begin as a Wandering Band that roams before it settles.
-- The band becomes a Settler once it rests for a turn from turn 5 (see LUA/PrimevalBands.lua).
DELETE FROM MajorStartingUnits WHERE Era = "ERA_PREHISTORIC";

INSERT INTO MajorStartingUnits (Unit, Era, Quantity, NotStartTile, OnDistrictCreated, AiOnly, DifficultyDelta)
	VALUES ("UNIT_PRIMEVAL_BAND", "ERA_PREHISTORIC", "1", "0", "0", "0", "0");
INSERT INTO MajorStartingUnits (Unit, Era, Quantity, NotStartTile, OnDistrictCreated, AiOnly, DifficultyDelta)
	VALUES ("UNIT_SCOUT", "ERA_PREHISTORIC", "1", "1", "0", "0", "0");
INSERT INTO MajorStartingUnits (Unit, Era, Quantity, NotStartTile, OnDistrictCreated, AiOnly, DifficultyDelta)
	VALUES ("UNIT_WARRIOR", "ERA_PREHISTORIC", "1", "1", "0", "0", "0");

-- ===============================================================================
--                        WANDERING BAND UNIT				--
-- ===============================================================================
-- Civilian, cannot be trained, cannot found a city itself (it turns into a Settler).
-- Uses the Settler's 3D model (Art/ArtDefs/Units.artdef) and icons (Xml/Units/Band_Icons.xml).
INSERT INTO Types (Type, Kind) VALUES ("UNIT_PRIMEVAL_BAND", "KIND_UNIT");

INSERT INTO Units (UnitType, Name, Description, Cost, BaseMoves, BaseSightRange, Combat, ZoneOfControl,
                   Domain, FormationClass, FoundCity, AdvisorType, CanCapture, CanTrain, PurchaseYield, Maintenance)
	VALUES ("UNIT_PRIMEVAL_BAND", "LOC_UNIT_PRIMEVAL_BAND_NAME", "LOC_UNIT_PRIMEVAL_BAND_DESCRIPTION", 80, 3, 3, 0, 0,
	        "DOMAIN_LAND", "FORMATION_CLASS_CIVILIAN", 0, "ADVISOR_GENERIC", 0, 0, NULL, 0);

INSERT INTO TypeTags (Type, Tag) VALUES ("UNIT_PRIMEVAL_BAND", "CLASS_LANDCIVILIAN");
INSERT INTO UnitAiInfos (UnitType, AiType) VALUES ("UNIT_PRIMEVAL_BAND", "UNITTYPE_CIVILIAN");
