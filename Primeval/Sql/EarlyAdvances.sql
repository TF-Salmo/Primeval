-- =====================================================================
-- EarlyAdvances.sql  -  what each prehistoric advance unlocks.
-- Loads last (LoadOrder 900001), after Resources.sql and ModResources.sql,
-- so the rows here win. See ../DESIGN.md section 2.
-- Rows for resources from other mods are skipped when that mod is off.
-- =====================================================================

-- ---------------------------------------------------------------------
-- Resources: you only see what your people know how to use
-- ---------------------------------------------------------------------
-- Gathering: wild fruit, nuts, honey, fungi
UPDATE Resources SET PrereqTech = 'TECH_GATHERING', PrereqCivic = NULL
	WHERE ResourceType IN ('RESOURCE_BANANAS','RESOURCE_CITRUS','RESOURCE_TRUFFLES',
		'RESOURCE_BERRIES','RESOURCE_STRAWBERRY','RESOURCE_DATES','RESOURCE_HONEY','RESOURCE_HONEY2');

-- Fishing: shore and shallow-water food
UPDATE Resources SET PrereqTech = 'TECH_FISHING', PrereqCivic = NULL
	WHERE ResourceType IN ('RESOURCE_FISH','RESOURCE_CRABS',
		'RESOURCE_SALMON','RESOURCE_COD','RESOURCE_MACKEREL','RESOURCE_MUSSELS','RESOURCE_SEASHELLS','RESOURCE_ALGAE');

-- Sailing: whales need boats
UPDATE Resources SET PrereqTech = 'TECH_SAILING', PrereqCivic = NULL
	WHERE ResourceType = 'RESOURCE_WHALES';

-- Hide Working: pelts and carving
UPDATE Resources SET PrereqTech = 'TECH_HIDEWORKING', PrereqCivic = NULL
	WHERE ResourceType IN ('RESOURCE_FURS','RESOURCE_IVORY');

-- Domestication: the first herd animal
UPDATE Resources SET PrereqTech = 'TECH_DOMESTICATION', PrereqCivic = NULL
	WHERE ResourceType = 'RESOURCE_SHEEP';

-- Ground Stone: polished stone
UPDATE Resources SET PrereqTech = 'TECH_GROUND_STONE', PrereqCivic = NULL
	WHERE ResourceType IN ('RESOURCE_JADE','RESOURCE_QUARTZ');

-- ---------------------------------------------------------------------
-- Improvements, features and units
-- ---------------------------------------------------------------------
UPDATE Improvements SET PrereqTech = 'TECH_HUNTING'      WHERE ImprovementType = 'IMPROVEMENT_CAMP';
UPDATE Improvements SET PrereqTech = 'TECH_FISHING'      WHERE ImprovementType = 'IMPROVEMENT_FISHING_BOATS';
UPDATE Improvements SET PrereqTech = 'TECH_GROUND_STONE' WHERE ImprovementType = 'IMPROVEMENT_QUARRY';

-- Polished stone axes clear forest (was Mining)
UPDATE Features SET RemoveTech = 'TECH_GROUND_STONE' WHERE FeatureType = 'FEATURE_FOREST';

-- Dogs: the Scout is a hunter with his hound
UPDATE Units SET PrereqTech = 'TECH_DOMESTICATION' WHERE UnitType = 'UNIT_SCOUT';
