-- =====================================================================
-- EarlyAdvances.sql  -  what each prehistoric advance unlocks.
-- Loads last (LoadOrder 900001), after Resources.sql and ModResources.sql,
-- so the rows here win. See ../DESIGN.md section 7.
-- Rows for resources from other mods are skipped when that mod is off.
-- =====================================================================

-- ---------------------------------------------------------------------
-- Resources: you only see what your people know how to use.
-- At most about five per advance; the three Ways show the first basics.
-- ---------------------------------------------------------------------
CREATE TABLE PrimevalResourceLadder (ResourceType TEXT PRIMARY KEY, Tech TEXT, Civic TEXT);

INSERT INTO PrimevalResourceLadder (ResourceType, Tech) VALUES
	-- The Ways
	-- Wild fruit anyone can see and eat raw is known from the start
	('RESOURCE_BERRIES',NULL), ('RESOURCE_STRAWBERRY',NULL), ('RESOURCE_SAKURA',NULL),
	('RESOURCE_BANANAS',NULL), ('RESOURCE_CITRUS',NULL), ('RESOURCE_DATES',NULL),
	('RESOURCE_P0K_PLUMS',NULL), ('RESOURCE_CSE_MANGOSTEEN',NULL), ('RESOURCE_CVS_POMEGRANATES',NULL),
	('RESOURCE_PINE','TECH_WAYOFTHEEARTH'), ('RESOURCE_OAK','TECH_WAYOFTHEEARTH'),
	('RESOURCE_P0K_OPAL','TECH_WAYOFTHEHEAVENS'), ('RESOURCE_LAPIS','TECH_WAYOFTHEHEAVENS'),
	('RESOURCE_JNR_PEAT','TECH_WAYOFTHEFIRE'), ('RESOURCE_TOBACCO','TECH_WAYOFTHEFIRE'), ('RESOURCE_INCENSE','TECH_WAYOFTHEFIRE'),
	-- Lower Palaeolithic
	('RESOURCE_TM_TORTOISE','TECH_ZODIAC'),
	('RESOURCE_STONE','TECH_STONE_TOOLS'), ('RESOURCE_BAMBOO','TECH_STONE_TOOLS'), ('RESOURCE_EBONY','TECH_STONE_TOOLS'), ('RESOURCE_SANDALWOOD','TECH_STONE_TOOLS'),
	('RESOURCE_MUSHROOMS','TECH_GATHERING'),   -- knowing which ones are safe
	('RESOURCE_MUSSELS','TECH_BEACHCOMBING'), ('RESOURCE_SEASHELLS','TECH_BEACHCOMBING'), ('RESOURCE_CRABS','TECH_BEACHCOMBING'),
	('RESOURCE_ALGAE','TECH_BEACHCOMBING'), ('RESOURCE_TURTLES','TECH_BEACHCOMBING'),
	('RESOURCE_HONEY','TECH_FIRE'), ('RESOURCE_HONEY2','TECH_FIRE'), ('RESOURCE_CSE_BEESWAX','TECH_FIRE'),
	-- Upper Palaeolithic
	('RESOURCE_DEER','TECH_HUNTING'), ('RESOURCE_WOLF','TECH_HUNTING'), ('RESOURCE_LION','TECH_HUNTING'),
	('RESOURCE_TIGER','TECH_HUNTING'), ('RESOURCE_LEU_P0K_CAPYBARAS','TECH_HUNTING'),
	('RESOURCE_FISH','TECH_FISHING'), ('RESOURCE_SALMON','TECH_FISHING'), ('RESOURCE_CSE_SALMON','TECH_FISHING'),
	('RESOURCE_COD','TECH_FISHING'), ('RESOURCE_MACKEREL','TECH_FISHING'),
	('RESOURCE_SALT','TECH_COOKING'), ('RESOURCE_MAPLE','TECH_COOKING'),
	('RESOURCE_P0K_MAPLE','TECH_COOKING'), ('RESOURCE_SAFFRON','TECH_COOKING'),
	-- Mesolithic / Neolithic
	('RESOURCE_JADE','TECH_GROUND_STONE'), ('RESOURCE_QUARTZ','TECH_GROUND_STONE'),
	('RESOURCE_SHEEP','TECH_DOMESTICATION'), ('RESOURCE_CSE_WOOL','TECH_DOMESTICATION'),
	('RESOURCE_HAM','TECH_DOMESTICATION'), ('RESOURCE_TRUFFLES','TECH_DOMESTICATION'),
	('RESOURCE_WHEAT','TECH_AGRICULTURE'), ('RESOURCE_BARLEY','TECH_AGRICULTURE'), ('RESOURCE_RICE','TECH_AGRICULTURE'),
	('RESOURCE_MAIZE','TECH_AGRICULTURE'), ('RESOURCE_MAIZE2','TECH_AGRICULTURE'), ('RESOURCE_LEU_P0K_QUINOA','TECH_AGRICULTURE'),
	('RESOURCE_FURS','TECH_HIDEWORKING'), ('RESOURCE_IVORY','TECH_HIDEWORKING'), ('RESOURCE_CSE_LEATHER','TECH_HIDEWORKING'),
	('RESOURCE_PEARLS','TECH_CANOES'), ('RESOURCE_SEA_URCHIN','TECH_CANOES'),
	('RESOURCE_CSE_WALRUS','TECH_CANOES'), ('RESOURCE_P0K_PENGUINS','TECH_CANOES'),
	-- Legacy Ancient and later
	('RESOURCE_WHALES','TECH_SAILING'), ('RESOURCE_CAVIAR','TECH_SAILING'), ('RESOURCE_CORAL','TECH_SAILING'),
	('RESOURCE_SPONGE','TECH_SAILING'), ('RESOURCE_ORCA','TECH_SAILING'),
	('RESOURCE_CATTLE','TECH_ANIMAL_HUSBANDRY'), ('RESOURCE_HORSES','TECH_ANIMAL_HUSBANDRY'), ('RESOURCE_CASHMERE','TECH_ANIMAL_HUSBANDRY'),
	('RESOURCE_OXEN','TECH_ANIMAL_HUSBANDRY'), ('RESOURCE_LEU_P0K_LLAMAS','TECH_ANIMAL_HUSBANDRY'),
	('RESOURCE_WINE','TECH_POTTERY'), ('RESOURCE_SORGHUM','TECH_POTTERY'), ('RESOURCE_OLIVES','TECH_POTTERY'),
	('RESOURCE_P0K_PAPYRUS','TECH_WRITING'),
	('RESOURCE_TEA','TECH_IRRIGATION'), ('RESOURCE_SUGAR','TECH_IRRIGATION'), ('RESOURCE_POTATO','TECH_IRRIGATION'),
	('RESOURCE_LEU_P0K_POTATOES','TECH_IRRIGATION'),
	('RESOURCE_TOXINS','TECH_ARCHERY'),
	('RESOURCE_DIAMONDS','TECH_MINING'), ('RESOURCE_GYPSUM','TECH_MINING'), ('RESOURCE_MARBLE','TECH_MINING'), ('RESOURCE_RUBY','TECH_MINING'),
	('RESOURCE_COPPER','TECH_METALERGY'), ('RESOURCE_SILVER','TECH_METALERGY'), ('RESOURCE_MERCURY','TECH_METALERGY'),
	('RESOURCE_LEAD','TECH_METALERGY'), ('RESOURCE_GOLD2','TECH_METALERGY'), ('RESOURCE_GOLD','TECH_METALERGY'),
	('RESOURCE_COFFEE','TECH_CURRENCY'), ('RESOURCE_LEU_P0K_YERBAMATE','TECH_CURRENCY'),
	('RESOURCE_TOMATO','TECH_CURRENCY'), ('RESOURCE_PLATINUM','TECH_CURRENCY'),
	('RESOURCE_TM_SYLVITE','TECH_CHEMISTRY'), ('RESOURCE_TM_LITHIUM','TECH_ELECTRICITY');

INSERT INTO PrimevalResourceLadder (ResourceType, Civic) VALUES
	('RESOURCE_TOYS','CIVIC_CAVE_PAINTING'),
	('RESOURCE_AMBER','CIVIC_CEREMONIAL_BURIAL'),
	('RESOURCE_ALOE','CIVIC_ANIMISM'), ('RESOURCE_MEDIHERBS','CIVIC_ANIMISM'), ('RESOURCE_POPPIES','CIVIC_ANIMISM'),
	('RESOURCE_LEU_P0K_COCA','CIVIC_ANIMISM'), ('RESOURCE_CSE_BETEL_NUT','CIVIC_ANIMISM'),
	('RESOURCE_CINNAMON','CIVIC_FOREIGN_TRADE'), ('RESOURCE_CLOVES','CIVIC_FOREIGN_TRADE'),
	('RESOURCE_SPICES','CIVIC_FOREIGN_TRADE'), ('RESOURCE_COCOA','CIVIC_FOREIGN_TRADE'),
	('RESOURCE_DYES','CIVIC_CRAFTSMANSHIP'), ('RESOURCE_SILK','CIVIC_CRAFTSMANSHIP'), ('RESOURCE_COTTON','CIVIC_CRAFTSMANSHIP'),
	('RESOURCE_CSE_ABACA','CIVIC_CRAFTSMANSHIP'), ('RESOURCE_CSE_GLASS','CIVIC_CRAFTSMANSHIP');

UPDATE Resources
	SET PrereqTech  = (SELECT Tech  FROM PrimevalResourceLadder l WHERE l.ResourceType = Resources.ResourceType),
	    PrereqCivic = (SELECT Civic FROM PrimevalResourceLadder l WHERE l.ResourceType = Resources.ResourceType)
	WHERE ResourceType IN (SELECT ResourceType FROM PrimevalResourceLadder);

DROP TABLE PrimevalResourceLadder;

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

-- ---------------------------------------------------------------------
-- Dugout Canoes: land units on a river move faster and cross rivers freely
-- ---------------------------------------------------------------------
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('PRIMEVAL_LAND_UNIT_ON_RIVER', 'REQUIREMENTSET_TEST_ALL'),
	('PRIMEVAL_LAND_UNIT',          'REQUIREMENTSET_TEST_ALL');
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('PRIMEVAL_LAND_UNIT_ON_RIVER', 'REQUIRES_LAND_DOMAIN'),
	('PRIMEVAL_LAND_UNIT_ON_RIVER', 'REQUIRES_PLOT_ADJACENT_TO_RIVER'),
	('PRIMEVAL_LAND_UNIT',          'REQUIRES_LAND_DOMAIN');

INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId) VALUES
	('PRIMEVAL_CANOE_RIVER_MOVE',     'MODIFIER_PLAYER_UNITS_ADJUST_MOVEMENT',      'PRIMEVAL_LAND_UNIT_ON_RIVER'),
	('PRIMEVAL_CANOE_IGNORE_RIVERS',  'MODIFIER_PLAYER_UNITS_ADJUST_IGNORE_RIVERS', 'PRIMEVAL_LAND_UNIT');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
	('PRIMEVAL_CANOE_RIVER_MOVE',    'Amount', '1'),
	('PRIMEVAL_CANOE_IGNORE_RIVERS', 'Ignore', '1');
INSERT INTO TechnologyModifiers (TechnologyType, ModifierId) VALUES
	('TECH_CANOES', 'PRIMEVAL_CANOE_RIVER_MOVE'),
	('TECH_CANOES', 'PRIMEVAL_CANOE_IGNORE_RIVERS');


-- Council of Elders: +1 Wildcard policy slot for good (like the Forbidden City).
-- No requirement: slots that come and go (on a government change or a civic)
-- froze the game.
INSERT OR IGNORE INTO Modifiers (ModifierId, ModifierType)
	VALUES ('PRIMEVAL_ELDERS_WILDCARD_SLOT', 'MODIFIER_PLAYER_CULTURE_ADJUST_GOVERNMENT_SLOTS_MODIFIER');
INSERT OR IGNORE INTO ModifierArguments (ModifierId, Name, Value)
	VALUES ('PRIMEVAL_ELDERS_WILDCARD_SLOT', 'GovernmentSlotType', 'SLOT_WILDCARD');
INSERT OR IGNORE INTO CivicModifiers (CivicType, ModifierId)
	VALUES ('CIVIC_COUNCIL_OF_ELDERS', 'PRIMEVAL_ELDERS_WILDCARD_SLOT');

-- Iron Working: the Iron Age came about 1,500 years after the Bronze Age. Smelting
-- iron needed hotter furnaces (Masonry) and the trade networks of the late Bronze
-- Age (Currency), so it now waits for both, and costs more.
INSERT OR IGNORE INTO TechnologyPrereqs (Technology, PrereqTech) VALUES
	('TECH_IRON_WORKING', 'TECH_MASONRY'),
	('TECH_IRON_WORKING', 'TECH_CURRENCY');
UPDATE Technologies SET Cost = 170 WHERE TechnologyType = 'TECH_IRON_WORKING';

-- Farming first. Farmers dug the first real mines (flint, then copper), grain was
-- parched and baked over a hearth, kilns came before smelting, and copper before
-- bronze. Also stops the AI civs reaching metal with no Agriculture.
INSERT OR IGNORE INTO TechnologyPrereqs (Technology, PrereqTech) VALUES
	('TECH_AGRICULTURE',    'TECH_FIRE'),
	('TECH_MINING',         'TECH_AGRICULTURE'),
	('TECH_METALERGY',      'TECH_POTTERY'),
	('TECH_BRONZE_WORKING', 'TECH_METALERGY'),
	('TECH_THE_WHEEL',      'TECH_POTTERY');

-- AI civs and city-states favour farming and herding.
INSERT OR IGNORE INTO AiListTypes (ListType) VALUES ('PrimevalFarmingTechs');
INSERT OR IGNORE INTO AiLists (ListType, LeaderType, System) VALUES
	('PrimevalFarmingTechs', 'TRAIT_LEADER_MAJOR_CIV',  'Technologies'),
	('PrimevalFarmingTechs', 'MINOR_CIV_DEFAULT_TRAIT', 'Technologies');
INSERT OR IGNORE INTO AiFavoredItems (ListType, Item, Favored) VALUES
	('PrimevalFarmingTechs', 'TECH_AGRICULTURE',      1),
	('PrimevalFarmingTechs', 'TECH_ANIMAL_HUSBANDRY', 1),
	('PrimevalFarmingTechs', 'TECH_POTTERY',          1);

-- Barbarian camps were guarded by Spearmen (bronze spears) from the first camp,
-- long before anyone knew Bronze Working. Guards are now Warriors.
UPDATE BarbarianTribes SET DefenderTag = 'CLASS_MELEE' WHERE DefenderTag = 'CLASS_ANTI_CAVALRY';
