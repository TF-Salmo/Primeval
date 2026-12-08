-- ============================================================
-- Resources added by other mods: hidden until a fitting tech.
-- Resourceful 2 (workshop 1369684991) and BD - Wetlands (2135724456)
-- add these with no PrereqTech, so they showed on the map at start.
-- Groups follow Primeval's own choices for base resources (Sql/Resources.sql).
-- Loads last (LoadOrder 900000) so their rows already exist.
-- Rows that do not exist (mod not enabled) are simply skipped.
-- ============================================================

-- WAY OF THE EARTH - wild fruit any forager knows (like Bananas, Citrus)
UPDATE Resources SET PrereqTech = 'TECH_WAYOFTHEEARTH'
	WHERE ResourceType IN ('RESOURCE_BERRIES', 'RESOURCE_STRAWBERRY', 'RESOURCE_DATES');

-- HUNTING - wild game and pelts, poisons for the hunt,
-- and fish and shellfish taken from the shore (like Deer, Fish, Crabs)
UPDATE Resources SET PrereqTech = 'TECH_HUNTING'
	WHERE ResourceType IN ('RESOURCE_WOLF', 'RESOURCE_LION', 'RESOURCE_TIGER', 'RESOURCE_TOXINS',
	                       'RESOURCE_SALMON', 'RESOURCE_COD', 'RESOURCE_MACKEREL',
	                       'RESOURCE_MUSSELS', 'RESOURCE_SEASHELLS', 'RESOURCE_ALGAE');

-- STONE TOOLS - timber felled and worked with stone axes (like Furs, Ivory, Stone)
UPDATE Resources SET PrereqTech = 'TECH_STONE_TOOLS'
	WHERE ResourceType IN ('RESOURCE_PINE', 'RESOURCE_OAK', 'RESOURCE_BAMBOO',
	                       'RESOURCE_EBONY', 'RESOURCE_SANDALWOOD');

-- ZODIAC - blossom that marks the turning year
UPDATE Resources SET PrereqTech = 'TECH_ZODIAC'
	WHERE ResourceType = 'RESOURCE_SAKURA';

-- FIRE - fuel
UPDATE Resources SET PrereqTech = 'TECH_FIRE'
	WHERE ResourceType = 'RESOURCE_JNR_PEAT';

-- COOKING - plants made safe or useful by preparing them:
-- food, spices, remedies and drugs (like Salt, Cinnamon, Cloves)
UPDATE Resources SET PrereqTech = 'TECH_COOKING'
	WHERE ResourceType IN ('RESOURCE_MUSHROOMS', 'RESOURCE_MAPLE', 'RESOURCE_SAFFRON',
	                       'RESOURCE_ALOE', 'RESOURCE_MEDIHERBS', 'RESOURCE_POPPIES');

-- AGRICULTURE - sown crops (like Rice, Cotton, Sugar)
UPDATE Resources SET PrereqTech = 'TECH_AGRICULTURE'
	WHERE ResourceType IN ('RESOURCE_BARLEY', 'RESOURCE_POTATO', 'RESOURCE_SORGHUM',
	                       'RESOURCE_TOMATO', 'RESOURCE_MAIZE');

-- ANIMAL HUSBANDRY - herds and hives (like Cattle, Sheep, Horses)
UPDATE Resources SET PrereqTech = 'TECH_ANIMAL_HUSBANDRY'
	WHERE ResourceType IN ('RESOURCE_HAM', 'RESOURCE_OXEN', 'RESOURCE_CASHMERE', 'RESOURCE_HONEY');

-- MINING - gems and crystals dug from the ground (like Diamonds, Jade)
UPDATE Resources SET PrereqTech = 'TECH_MINING'
	WHERE ResourceType IN ('RESOURCE_QUARTZ', 'RESOURCE_LAPIS', 'RESOURCE_RUBY');

-- MASONRY - cut building and carving stone (like Marble)
UPDATE Resources SET PrereqTech = 'TECH_MASONRY'
	WHERE ResourceType IN ('RESOURCE_LIMESTONE', 'RESOURCE_GRANITE', 'RESOURCE_TRAVERTINE', 'RESOURCE_ALABASTER');

-- METALERGY - metals smelted from ore (like Copper, Silver, Mercury)
UPDATE Resources SET PrereqTech = 'TECH_METALERGY'
	WHERE ResourceType IN ('RESOURCE_LEAD', 'RESOURCE_PLATINUM');

-- BRONZE WORKING - tin, alloyed with copper to make bronze (like Iron)
UPDATE Resources SET PrereqTech = 'TECH_BRONZE_WORKING'
	WHERE ResourceType = 'RESOURCE_TIN';

-- SAILING - open-water and diving harvests (like Pearls)
UPDATE Resources SET PrereqTech = 'TECH_SAILING'
	WHERE ResourceType IN ('RESOURCE_ORCA', 'RESOURCE_CAVIAR', 'RESOURCE_SPONGE',
	                       'RESOURCE_SEA_URCHIN', 'RESOURCE_CORAL');

-- INDUSTRIALIZATION - rubber, useful once it can be vulcanised (like Coal)
UPDATE Resources SET PrereqTech = 'TECH_INDUSTRIALIZATION'
	WHERE ResourceType = 'RESOURCE_RUBBER';

-- Tech-gated only: clear any civic gate on all of the above
UPDATE Resources SET PrereqCivic = NULL
	WHERE ResourceType IN (
		'RESOURCE_BERRIES', 'RESOURCE_STRAWBERRY', 'RESOURCE_DATES',
		'RESOURCE_WOLF', 'RESOURCE_LION', 'RESOURCE_TIGER', 'RESOURCE_TOXINS',
		'RESOURCE_SALMON', 'RESOURCE_COD', 'RESOURCE_MACKEREL', 'RESOURCE_MUSSELS', 'RESOURCE_SEASHELLS', 'RESOURCE_ALGAE',
		'RESOURCE_PINE', 'RESOURCE_OAK', 'RESOURCE_BAMBOO', 'RESOURCE_EBONY', 'RESOURCE_SANDALWOOD',
		'RESOURCE_SAKURA', 'RESOURCE_JNR_PEAT',
		'RESOURCE_MUSHROOMS', 'RESOURCE_MAPLE', 'RESOURCE_SAFFRON', 'RESOURCE_ALOE', 'RESOURCE_MEDIHERBS', 'RESOURCE_POPPIES',
		'RESOURCE_BARLEY', 'RESOURCE_POTATO', 'RESOURCE_SORGHUM', 'RESOURCE_TOMATO', 'RESOURCE_MAIZE',
		'RESOURCE_HAM', 'RESOURCE_OXEN', 'RESOURCE_CASHMERE', 'RESOURCE_HONEY',
		'RESOURCE_QUARTZ', 'RESOURCE_LAPIS', 'RESOURCE_RUBY',
		'RESOURCE_LIMESTONE', 'RESOURCE_GRANITE', 'RESOURCE_TRAVERTINE', 'RESOURCE_ALABASTER',
		'RESOURCE_LEAD', 'RESOURCE_PLATINUM', 'RESOURCE_TIN',
		'RESOURCE_ORCA', 'RESOURCE_CAVIAR', 'RESOURCE_SPONGE', 'RESOURCE_SEA_URCHIN', 'RESOURCE_CORAL',
		'RESOURCE_RUBBER');
