-- ============================================================
-- Resources added by other mods: hidden until the right tech.
-- Resourceful 2 (workshop 1369684991) and BD - Wetlands (2135724456)
-- add these with no PrereqTech, so they showed on the map at start.
-- Loads last (LoadOrder 900000) so their rows already exist.
-- Rows that do not exist (mod not enabled) are simply skipped.
-- ============================================================

-- Gathered first: berries, known to every forager
UPDATE Resources SET PrereqTech = 'TECH_WAYOFTHEEARTH'     WHERE ResourceType = 'RESOURCE_BERRIES';
-- Felled with stone axes
UPDATE Resources SET PrereqTech = 'TECH_STONE_TOOLS'       WHERE ResourceType IN ('RESOURCE_PINE', 'RESOURCE_OAK');
-- Burnt as fuel
UPDATE Resources SET PrereqTech = 'TECH_FIRE'              WHERE ResourceType = 'RESOURCE_JNR_PEAT';
-- Safe to eat once cooked / sap boiled into syrup
UPDATE Resources SET PrereqTech = 'TECH_COOKING'           WHERE ResourceType IN ('RESOURCE_MUSHROOMS', 'RESOURCE_MAPLE');
-- Sown grain
UPDATE Resources SET PrereqTech = 'TECH_AGRICULTURE'       WHERE ResourceType = 'RESOURCE_BARLEY';
-- Domestic pigs
UPDATE Resources SET PrereqTech = 'TECH_ANIMAL_HUSBANDRY'  WHERE ResourceType = 'RESOURCE_HAM';
-- Dug from the ground
UPDATE Resources SET PrereqTech = 'TECH_MINING'            WHERE ResourceType = 'RESOURCE_QUARTZ';
-- Cut building stone
UPDATE Resources SET PrereqTech = 'TECH_MASONRY'           WHERE ResourceType = 'RESOURCE_LIMESTONE';

UPDATE Resources SET PrereqCivic = NULL
	WHERE ResourceType IN ('RESOURCE_BERRIES', 'RESOURCE_PINE', 'RESOURCE_OAK', 'RESOURCE_JNR_PEAT',
	                       'RESOURCE_MUSHROOMS', 'RESOURCE_MAPLE', 'RESOURCE_BARLEY', 'RESOURCE_HAM',
	                       'RESOURCE_QUARTZ', 'RESOURCE_LIMESTONE');
