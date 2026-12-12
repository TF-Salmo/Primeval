-- =====================================================================
-- PrimevalLife.sql  -  data for the Primeval Life prehistory systems
-- Must load after Tech_Tree.xml, Civic_Tree.xml and Units.sql.
-- See ../DESIGN.md. All boosts here are fired by LUA/PrimevalLife.lua.
-- =====================================================================

-- ---------------------------------------------------------------------
-- Eurekas and inspirations ("the land teaches you")
-- BOOST_TRIGGER_NONE_LATE_GAME_CRITICAL_TECH = shown in the tree, fired by script.
-- ---------------------------------------------------------------------
DELETE FROM Boosts WHERE TechnologyType IN ('TECH_WAYOFTHEEARTH','TECH_WAYOFTHEHEAVENS','TECH_WAYOFTHEFIRE',
	'TECH_HUNTING','TECH_STONE_TOOLS','TECH_SHELTER','TECH_ZODIAC','TECH_FIRE','TECH_COOKING','TECH_AGRICULTURE','TECH_METALERGY','TECH_GATHERING','TECH_FISHING','TECH_GROUND_STONE','TECH_DOMESTICATION','TECH_HIDEWORKING','TECH_BEACHCOMBING','TECH_CANOES','TECH_WRITING','TECH_ASTROLOGY')
	OR CivicType IN ('CIVIC_CAVE_PAINTING','CIVIC_CEREMONIAL_BURIAL','CIVIC_DIVISION_OF_LABOUR','CIVIC_KINSHIP','CIVIC_ORAL_TRADITION','CIVIC_COUNCIL_OF_ELDERS','CIVIC_ANIMISM','CIVIC_FOREIGN_TRADE');

INSERT INTO Boosts (TechnologyType, Boost, TriggerDescription, TriggerLongDescription, BoostClass)
	SELECT TechnologyType, 40, 'LOC_PRIMEVAL_BOOST_' || TechnologyType, 'LOC_PRIMEVAL_BOOST_LONG_' || TechnologyType,
	       'BOOST_TRIGGER_NONE_LATE_GAME_CRITICAL_TECH'
	FROM Technologies WHERE TechnologyType IN ('TECH_WAYOFTHEEARTH','TECH_WAYOFTHEHEAVENS','TECH_WAYOFTHEFIRE',
		'TECH_HUNTING','TECH_STONE_TOOLS','TECH_SHELTER','TECH_ZODIAC','TECH_FIRE','TECH_COOKING','TECH_AGRICULTURE','TECH_METALERGY','TECH_GATHERING','TECH_FISHING','TECH_GROUND_STONE','TECH_DOMESTICATION','TECH_HIDEWORKING','TECH_BEACHCOMBING','TECH_CANOES','TECH_WRITING','TECH_ASTROLOGY');

INSERT INTO Boosts (CivicType, Boost, TriggerDescription, TriggerLongDescription, BoostClass)
	SELECT CivicType, 40, 'LOC_PRIMEVAL_BOOST_' || CivicType, 'LOC_PRIMEVAL_BOOST_LONG_' || CivicType,
	       'BOOST_TRIGGER_NONE_LATE_GAME_CRITICAL_TECH'
	FROM Civics WHERE CivicType IN ('CIVIC_CAVE_PAINTING','CIVIC_CEREMONIAL_BURIAL','CIVIC_DIVISION_OF_LABOUR','CIVIC_KINSHIP','CIVIC_ORAL_TRADITION','CIVIC_COUNCIL_OF_ELDERS','CIVIC_ANIMISM','CIVIC_FOREIGN_TRADE');

-- ---------------------------------------------------------------------
-- Summer Roaming: +1 movement for Wandering Bands in Spring and Summer
-- (switched on and off per unit by the script)
-- ---------------------------------------------------------------------
INSERT INTO Types (Type, Kind) VALUES ('ABILITY_PRIMEVAL_SUMMER_ROAMING', 'KIND_ABILITY');
INSERT INTO Tags (Tag, Vocabulary) VALUES ('CLASS_PRIMEVAL_BAND', 'ABILITY_CLASS');
INSERT INTO TypeTags (Type, Tag) VALUES
	('UNIT_PRIMEVAL_BAND',              'CLASS_PRIMEVAL_BAND'),
	('ABILITY_PRIMEVAL_SUMMER_ROAMING', 'CLASS_PRIMEVAL_BAND');
INSERT INTO UnitAbilities (UnitAbilityType, Name, Description, Inactive) VALUES
	('ABILITY_PRIMEVAL_SUMMER_ROAMING', 'LOC_ABILITY_PRIMEVAL_SUMMER_ROAMING_NAME', 'LOC_ABILITY_PRIMEVAL_SUMMER_ROAMING_DESCRIPTION', 1);
INSERT INTO UnitAbilityModifiers (UnitAbilityType, ModifierId) VALUES
	('ABILITY_PRIMEVAL_SUMMER_ROAMING', 'PRIMEVAL_SUMMER_ROAMING_MOVE');
INSERT INTO Modifiers (ModifierId, ModifierType) VALUES
	('PRIMEVAL_SUMMER_ROAMING_MOVE', 'MODIFIER_PLAYER_UNIT_ADJUST_MOVEMENT');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
	('PRIMEVAL_SUMMER_ROAMING_MOVE', 'Amount', '1');

-- ---------------------------------------------------------------------
-- Neolithic Revolution: +1 Housing in all cities (attached once by script)
-- ---------------------------------------------------------------------
INSERT INTO Modifiers (ModifierId, ModifierType) VALUES
	('PRIMEVAL_NEOLITHIC_HOUSING', 'MODIFIER_PLAYER_CITIES_ADJUST_POLICY_HOUSING');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
	('PRIMEVAL_NEOLITHIC_HOUSING', 'Amount', '1');

-- ---------------------------------------------------------------------
-- Songlines policy: +1 movement for Nomads (switched per unit by the script)
-- ---------------------------------------------------------------------
INSERT INTO Types (Type, Kind) VALUES ('ABILITY_PRIMEVAL_SONGLINES', 'KIND_ABILITY');
INSERT INTO TypeTags (Type, Tag) VALUES ('ABILITY_PRIMEVAL_SONGLINES', 'CLASS_PRIMEVAL_BAND');
INSERT INTO UnitAbilities (UnitAbilityType, Name, Description, Inactive) VALUES
	('ABILITY_PRIMEVAL_SONGLINES', 'LOC_POLICY_PRIMEVAL_SONGLINES_NAME', 'LOC_POLICY_PRIMEVAL_SONGLINES_DESCRIPTION', 1);
INSERT INTO UnitAbilityModifiers (UnitAbilityType, ModifierId) VALUES
	('ABILITY_PRIMEVAL_SONGLINES', 'PRIMEVAL_SONGLINES_MOVE');
INSERT INTO Modifiers (ModifierId, ModifierType) VALUES
	('PRIMEVAL_SONGLINES_MOVE', 'MODIFIER_PLAYER_UNIT_ADJUST_MOVEMENT');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
	('PRIMEVAL_SONGLINES_MOVE', 'Amount', '1');

-- ---------------------------------------------------------------------
-- The Hunt policy: +1 movement for Nomads (switched per unit by the script)
-- ---------------------------------------------------------------------
INSERT INTO Types (Type, Kind) VALUES ('ABILITY_PRIMEVAL_THE_HUNT', 'KIND_ABILITY');
INSERT INTO TypeTags (Type, Tag) VALUES ('ABILITY_PRIMEVAL_THE_HUNT', 'CLASS_PRIMEVAL_BAND');
INSERT INTO UnitAbilities (UnitAbilityType, Name, Description, Inactive) VALUES
	('ABILITY_PRIMEVAL_THE_HUNT', 'LOC_POLICY_THE_HUNT_NAME', 'LOC_POLICY_THE_HUNT_DESCRIPTION', 1);
INSERT INTO UnitAbilityModifiers (UnitAbilityType, ModifierId) VALUES
	('ABILITY_PRIMEVAL_THE_HUNT', 'PRIMEVAL_THE_HUNT_MOVE');
INSERT INTO Modifiers (ModifierId, ModifierType) VALUES
	('PRIMEVAL_THE_HUNT_MOVE', 'MODIFIER_PLAYER_UNIT_ADJUST_MOVEMENT');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
	('PRIMEVAL_THE_HUNT_MOVE', 'Amount', '1');
