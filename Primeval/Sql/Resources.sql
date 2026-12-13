
-- GameData1
-- Author: Owner
-- DateCreated: 5/24/2017 7:25:15 PM
--------------------------------------------------------------

-- ============================================================
-- Hunter-gatherer food resources
-- Foods stay RESOURCECLASS_BONUS. The map script gives the bonus class about
-- 18% of the land and the strategic class about 6%, so strategic foods were rare
-- (3 Bananas on a Small map) and Copper filled the whole bonus share.
-- ============================================================

-- ------------------------------------------------------------
-- Fruits & nuts
-- for hunter gatherers
-- ------------------------------------------------------------
-- Print("*** Fruits & nuts")
-- RESOURCE_BANANAS
UPDATE Resources SET PrereqTech = "TECH_WAYOFTHEEARTH" WHERE ResourceType = "RESOURCE_BANANAS"; -- hidden until TECH_WAYOFTHEEARTH
UPDATE Resources SET PrereqCivic = NULL WHERE ResourceType = "RESOURCE_BANANAS";
UPDATE Resources SET ResourceClassType = "RESOURCECLASS_BONUS" WHERE ResourceType = "RESOURCE_BANANAS";
UPDATE Resources SET Frequency = "8" WHERE ResourceType = "RESOURCE_BANANAS"; -- legacy value = 4

-- RESOURCE_CITRUS
UPDATE Resources SET PrereqTech = "TECH_WAYOFTHEEARTH" WHERE ResourceType = "RESOURCE_CITRUS"; -- hidden until TECH_WAYOFTHEEARTH
UPDATE Resources SET PrereqCivic = NULL WHERE ResourceType = "RESOURCE_CITRUS";
UPDATE Resources SET ResourceClassType = "RESOURCECLASS_BONUS" WHERE ResourceType = "RESOURCE_CITRUS";
UPDATE Resources SET Frequency = "4" WHERE ResourceType = "RESOURCE_CITRUS"; -- legacy value = 2
UPDATE Resources SET Happiness = "0" WHERE ResourceType = "RESOURCE_CITRUS"; -- legacy value = 4

-- RESOURCE_COCOA
UPDATE Resources SET PrereqTech = "TECH_COOKING" WHERE ResourceType = "RESOURCE_COCOA"; -- hidden until TECH_COOKING
UPDATE Resources SET PrereqCivic = NULL WHERE ResourceType = "RESOURCE_COCOA";
UPDATE Resources SET ResourceClassType = "RESOURCECLASS_STRATEGIC" WHERE ResourceType = "RESOURCE_COCOA";
UPDATE Resources SET Frequency = "3" WHERE ResourceType = "RESOURCE_COCOA"; -- legacy value = 2
UPDATE Resources SET Happiness = "0" WHERE ResourceType = "RESOURCE_COCOA"; -- legacy value = 4

-- RESOURCE_COFFEE
UPDATE Resources SET PrereqTech = "TECH_COOKING" WHERE ResourceType = "RESOURCE_COFFEE"; -- hidden until TECH_COOKING
UPDATE Resources SET PrereqCivic = NULL WHERE ResourceType = "RESOURCE_COFFEE";
UPDATE Resources SET ResourceClassType = "RESOURCECLASS_STRATEGIC" WHERE ResourceType = "RESOURCE_COFFEE";
UPDATE Resources SET Frequency = "4" WHERE ResourceType = "RESOURCE_COFFEE"; -- legacy value = 2

-- RESOURCE_TRUFFLES
UPDATE Resources SET PrereqTech = "TECH_HUNTING" WHERE ResourceType = "RESOURCE_TRUFFLES"; -- hidden until TECH_HUNTING
UPDATE Resources SET PrereqCivic = NULL WHERE ResourceType = "RESOURCE_TRUFFLES";
UPDATE Resources SET ResourceClassType = "RESOURCECLASS_LUXURY" WHERE ResourceType = "RESOURCE_TRUFFLES";
UPDATE Resources SET Frequency = "4" WHERE ResourceType = "RESOURCE_TRUFFLES"; -- legacy value = 2

-- ------------------------------------------------------------
-- Animals & animal products
-- Animal husbandry
-- Domestication
-- Trapping
-- ------------------------------------------------------------
-- Print("*** Animals & animal products")
-- RESOURCE_CATTLE
UPDATE Resources SET PrereqTech = "TECH_ANIMAL_HUSBANDRY" WHERE ResourceType = "RESOURCE_CATTLE";
UPDATE Resources SET PrereqCivic = NULL WHERE ResourceType = "RESOURCE_CATTLE";
UPDATE Resources SET ResourceClassType = "RESOURCECLASS_BONUS" WHERE ResourceType = "RESOURCE_CATTLE";
UPDATE Resources SET Frequency = "8" WHERE ResourceType = "RESOURCE_CATTLE"; -- legacy value = 8

-- RESOURCE_CRABS
UPDATE Resources SET PrereqTech = "TECH_HUNTING" WHERE ResourceType = "RESOURCE_CRABS";
UPDATE Resources SET PrereqCivic = NULL WHERE ResourceType = "RESOURCE_CRABS";
UPDATE Resources SET ResourceClassType = "RESOURCECLASS_BONUS" WHERE ResourceType = "RESOURCE_CRABS";
UPDATE Resources SET Frequency = "0" WHERE ResourceType = "RESOURCE_CRABS"; -- sea only: SeaFrequency (17) places it; a land Frequency only wastes land tiles
UPDATE Resource_Harvests SET YieldType = "YIELD_FOOD" WHERE ResourceType = "RESOURCE_CRABS";
UPDATE Resource_Harvests SET PrereqTech = "TECH_ANIMAL_HUSBANDRY" WHERE ResourceType = "RESOURCE_CRABS";

-- RESOURCE_DEER
UPDATE Resources SET PrereqTech = "TECH_HUNTING" WHERE ResourceType = "RESOURCE_DEER";
UPDATE Resources SET PrereqCivic = NULL WHERE ResourceType = "RESOURCE_DEER";
UPDATE Resources SET ResourceClassType = "RESOURCECLASS_BONUS" WHERE ResourceType = "RESOURCE_DEER";
UPDATE Resources SET Frequency = "8" WHERE ResourceType = "RESOURCE_DEER"; -- legacy value = 4
UPDATE Resource_Harvests SET YieldType = "YIELD_FOOD" WHERE ResourceType = "RESOURCE_DEER";
UPDATE Resource_Harvests SET PrereqTech = "TECH_ANIMAL_HUSBANDRY" WHERE ResourceType = "RESOURCE_DEER";

-- RESOURCE_FISH
UPDATE Resources SET PrereqTech = "TECH_HUNTING" WHERE ResourceType = "RESOURCE_FISH";
UPDATE Resources SET PrereqCivic = NULL WHERE ResourceType = "RESOURCE_FISH";
UPDATE Resources SET ResourceClassType = "RESOURCECLASS_BONUS" WHERE ResourceType = "RESOURCE_FISH";
UPDATE Resources SET Frequency = "0" WHERE ResourceType = "RESOURCE_FISH"; -- sea only: SeaFrequency (23) places it; a land Frequency only wastes land tiles
UPDATE Resource_Harvests SET YieldType = "YIELD_FOOD" WHERE ResourceType = "RESOURCE_FISH";
UPDATE Resource_Harvests SET PrereqTech = "TECH_ANIMAL_HUSBANDRY" WHERE ResourceType = "RESOURCE_FISH";

-- RESOURCE_SHEEP
UPDATE Resources SET PrereqTech = "TECH_ANIMAL_HUSBANDRY" WHERE ResourceType = "RESOURCE_SHEEP";
UPDATE Resources SET PrereqCivic = NULL WHERE ResourceType = "RESOURCE_SHEEP";
UPDATE Resources SET ResourceClassType = "RESOURCECLASS_BONUS" WHERE ResourceType = "RESOURCE_SHEEP";
UPDATE Resources SET Frequency = "6" WHERE ResourceType = "RESOURCE_SHEEP"; -- legacy value = 4
UPDATE Resource_Harvests SET YieldType = "YIELD_FOOD" WHERE ResourceType = "RESOURCE_SHEEP";
UPDATE Resource_Harvests SET PrereqTech = "TECH_ANIMAL_HUSBANDRY" WHERE ResourceType = "RESOURCE_SHEEP";

-- RESOURCE_FURS
UPDATE Resources SET PrereqTech = "TECH_STONE_TOOLS" WHERE ResourceType = "RESOURCE_FURS";
UPDATE Resources SET PrereqCivic = NULL WHERE ResourceType = "RESOURCE_FURS";
UPDATE Resources SET ResourceClassType = "RESOURCECLASS_BONUS" WHERE ResourceType = "RESOURCE_FURS";
UPDATE Resources SET Frequency = "10" WHERE ResourceType = "RESOURCE_FURS"; -- legacy value = 2

-- RESOURCE_IVORY
UPDATE Resources SET PrereqTech = "TECH_STONE_TOOLS" WHERE ResourceType = "RESOURCE_IVORY";
UPDATE Resources SET PrereqCivic = NULL WHERE ResourceType = "RESOURCE_IVORY";
UPDATE Resources SET ResourceClassType = "RESOURCECLASS_LUXURY" WHERE ResourceType = "RESOURCE_IVORY";
UPDATE Resources SET Frequency = "2" WHERE ResourceType = "RESOURCE_IVORY"; -- legacy value = 2

-- RESOURCE_WHALES
UPDATE Resources SET PrereqTech = "TECH_HUNTING" WHERE ResourceType = "RESOURCE_WHALES";
UPDATE Resources SET PrereqCivic = NULL WHERE ResourceType = "RESOURCE_WHALES";
UPDATE Resources SET ResourceClassType = "RESOURCECLASS_STRATEGIC" WHERE ResourceType = "RESOURCE_WHALES";
UPDATE Resources SET Frequency = "0" WHERE ResourceType = "RESOURCE_WHALES"; -- sea only: SeaFrequency (1) places it; a land Frequency only wastes land tiles

-- RESOURCE_HORSES
UPDATE Resources SET PrereqTech = "TECH_ANIMAL_HUSBANDRY" WHERE ResourceType = "RESOURCE_HORSES";
UPDATE Resources SET PrereqCivic = NULL WHERE ResourceType = "RESOURCE_HORSES";
UPDATE Resources SET ResourceClassType = "RESOURCECLASS_STRATEGIC" WHERE ResourceType = "RESOURCE_HORSES";
UPDATE Resources SET Frequency = "10" WHERE ResourceType = "RESOURCE_HORSES"; -- legacy value = 10 (fixed: was targeting WHALES)

-- ------------------------------------------------------------
-- Cereals & textiles
-- Agriculture
-- ------------------------------------------------------------
-- Print("*** Cereals & textiles")
-- RESOURCE_RICE
UPDATE Resources SET PrereqTech = "TECH_AGRICULTURE" WHERE ResourceType = "RESOURCE_RICE";
UPDATE Resources SET PrereqCivic = NULL WHERE ResourceType = "RESOURCE_RICE";
UPDATE Resources SET ResourceClassType = "RESOURCECLASS_BONUS" WHERE ResourceType = "RESOURCE_RICE";
UPDATE Resources SET Frequency = "8" WHERE ResourceType = "RESOURCE_RICE"; -- legacy value = 6

-- RESOURCE_WHEAT
UPDATE Resources SET PrereqTech = "TECH_POTTERY" WHERE ResourceType = "RESOURCE_WHEAT";
UPDATE Resources SET PrereqCivic = NULL WHERE ResourceType = "RESOURCE_WHEAT";
UPDATE Resources SET ResourceClassType = "RESOURCECLASS_BONUS" WHERE ResourceType = "RESOURCE_WHEAT";
UPDATE Resources SET Frequency = "10" WHERE ResourceType = "RESOURCE_WHEAT"; -- legacy value = 10
UPDATE Resource_Harvests SET YieldType = "YIELD_FOOD" WHERE ResourceType = "RESOURCE_WHEAT";
UPDATE Resource_Harvests SET PrereqTech = "TECH_POTTERY" WHERE ResourceType = "RESOURCE_WHEAT";

-- RESOURCE_COTTON
UPDATE Resources SET PrereqTech = "TECH_AGRICULTURE" WHERE ResourceType = "RESOURCE_COTTON"; -- hidden until TECH_AGRICULTURE
UPDATE Resources SET PrereqCivic = NULL WHERE ResourceType = "RESOURCE_COTTON";
UPDATE Resources SET ResourceClassType = "RESOURCECLASS_STRATEGIC" WHERE ResourceType = "RESOURCE_COTTON";

-- ============================================================
-- Metals & stones resources
-- Most need metalergy
-- Stone Masonary
-- Foundary building
-- ============================================================
-- Print("*** Metals & stones resources")
-- RESOURCE_STONE
UPDATE Resources SET PrereqTech = "TECH_STONE_TOOLS" WHERE ResourceType = "RESOURCE_STONE"; -- hidden until TECH_STONE_TOOLS
UPDATE Resources SET PrereqCivic = NULL WHERE ResourceType = "RESOURCE_STONE";
UPDATE Resources SET ResourceClassType = "RESOURCECLASS_BONUS" WHERE ResourceType = "RESOURCE_STONE";
UPDATE Resources SET Frequency = "10" WHERE ResourceType = "RESOURCE_STONE"; -- legacy value = 10

-- RESOURCE_COPPER
UPDATE Resources SET PrereqTech = "TECH_METALERGY" WHERE ResourceType = "RESOURCE_COPPER";
UPDATE Resources SET PrereqCivic = NULL WHERE ResourceType = "RESOURCE_COPPER";

-- RESOURCE_DIAMONDS
UPDATE Resources SET PrereqTech = "TECH_MINING" WHERE ResourceType = "RESOURCE_DIAMONDS";
UPDATE Resources SET PrereqCivic = NULL WHERE ResourceType = "RESOURCE_DIAMONDS";

-- RESOURCE_GYPSUM
UPDATE Resources SET PrereqTech = "TECH_MINING" WHERE ResourceType = "RESOURCE_GYPSUM";
UPDATE Resources SET PrereqCivic = NULL WHERE ResourceType = "RESOURCE_GYPSUM";

-- RESOURCE_MARBLE
UPDATE Resources SET PrereqTech = "TECH_MINING" WHERE ResourceType = "RESOURCE_MARBLE";
UPDATE Resources SET PrereqCivic = NULL WHERE ResourceType = "RESOURCE_MARBLE";

-- RESOURCE_MERCURY
UPDATE Resources SET PrereqTech = "TECH_METALERGY" WHERE ResourceType = "RESOURCE_MERCURY";
UPDATE Resources SET PrereqCivic = NULL WHERE ResourceType = "RESOURCE_MERCURY";

-- RESOURCE_SILVER
UPDATE Resources SET PrereqTech = "TECH_METALERGY" WHERE ResourceType = "RESOURCE_SILVER";
UPDATE Resources SET PrereqCivic = NULL WHERE ResourceType = "RESOURCE_SILVER";

-- RESOURCE_ALUMINUM
UPDATE Resources SET PrereqTech = "TECH_RADIO" WHERE ResourceType = "RESOURCE_ALUMINUM";
UPDATE Resources SET PrereqCivic = NULL WHERE ResourceType = "RESOURCE_ALUMINUM";

-- RESOURCE_COAL
UPDATE Resources SET PrereqTech = "TECH_INDUSTRIALIZATION" WHERE ResourceType = "RESOURCE_COAL"; -- fixed: was targeting SILVER
UPDATE Resources SET PrereqCivic = NULL WHERE ResourceType = "RESOURCE_COAL";

-- RESOURCE_IRON
UPDATE Resources SET PrereqTech = "TECH_BRONZE_WORKING" WHERE ResourceType = "RESOURCE_IRON";
UPDATE Resources SET PrereqCivic = NULL WHERE ResourceType = "RESOURCE_IRON";

-- RESOURCE_NITER
UPDATE Resources SET PrereqTech = "TECH_MILITARY_ENGINEERING" WHERE ResourceType = "RESOURCE_NITER";
UPDATE Resources SET PrereqCivic = NULL WHERE ResourceType = "RESOURCE_NITER";

-- RESOURCE_OIL
UPDATE Resources SET PrereqTech = "TECH_STEEL" WHERE ResourceType = "RESOURCE_OIL";
UPDATE Resources SET PrereqCivic = NULL WHERE ResourceType = "RESOURCE_OIL";

-- RESOURCE_URANIUM
UPDATE Resources SET PrereqTech = "TECH_COMBINED_ARMS" WHERE ResourceType = "RESOURCE_URANIUM"; -- fixed: was targeting OIL
UPDATE Resources SET PrereqCivic = NULL WHERE ResourceType = "RESOURCE_URANIUM";



-- ============================================================
-- Refined & luxury resources
-- Most need refining
-- ============================================================
-- Print("*** Refined & luxury resources")
-- RESOURCE_DYES
UPDATE Resources SET PrereqTech = NULL WHERE ResourceType = "RESOURCE_DYES";
UPDATE Resources SET PrereqCivic = "CIVIC_CRAFTSMANSHIP" WHERE ResourceType = "RESOURCE_DYES";

-- RESOURCE_INCENSE
UPDATE Resources SET PrereqTech = "TECH_AGRICULTURE" WHERE ResourceType = "RESOURCE_INCENSE";
UPDATE Resources SET PrereqCivic = NULL WHERE ResourceType = "RESOURCE_INCENSE";

-- RESOURCE_JADE
UPDATE Resources SET PrereqTech = "TECH_MINING" WHERE ResourceType = "RESOURCE_JADE";
UPDATE Resources SET PrereqCivic = NULL WHERE ResourceType = "RESOURCE_JADE";

-- RESOURCE_PEARLS
UPDATE Resources SET PrereqTech = "TECH_SAILING" WHERE ResourceType = "RESOURCE_PEARLS";
UPDATE Resources SET PrereqCivic = NULL WHERE ResourceType = "RESOURCE_PEARLS";

-- RESOURCE_SALT
UPDATE Resources SET PrereqTech = "TECH_COOKING" WHERE ResourceType = "RESOURCE_SALT";
UPDATE Resources SET PrereqCivic = NULL WHERE ResourceType = "RESOURCE_SALT";

-- RESOURCE_SILK
UPDATE Resources SET PrereqTech = NULL WHERE ResourceType = "RESOURCE_SILK";
UPDATE Resources SET PrereqCivic = "CIVIC_CRAFTSMANSHIP" WHERE ResourceType = "RESOURCE_SILK";

-- RESOURCE_SPICES
UPDATE Resources SET PrereqTech = "TECH_AGRICULTURE" WHERE ResourceType = "RESOURCE_SPICES"; -- hidden until TECH_AGRICULTURE
UPDATE Resources SET PrereqCivic = NULL WHERE ResourceType = "RESOURCE_SPICES";

-- RESOURCE_SUGAR
UPDATE Resources SET PrereqTech = "TECH_AGRICULTURE" WHERE ResourceType = "RESOURCE_SUGAR"; -- hidden until TECH_AGRICULTURE
UPDATE Resources SET PrereqCivic = NULL WHERE ResourceType = "RESOURCE_SUGAR";

-- RESOURCE_TEA
UPDATE Resources SET PrereqTech = "TECH_IRRIGATION" WHERE ResourceType = "RESOURCE_TEA";
UPDATE Resources SET PrereqCivic = NULL WHERE ResourceType = "RESOURCE_TEA";

-- RESOURCE_TOBACCO
UPDATE Resources SET PrereqTech = "TECH_FIRE" WHERE ResourceType = "RESOURCE_TOBACCO";
UPDATE Resources SET PrereqCivic = NULL WHERE ResourceType = "RESOURCE_TOBACCO";

-- RESOURCE_WINE
UPDATE Resources SET PrereqTech = "TECH_POTTERY" WHERE ResourceType = "RESOURCE_WINE"; -- hidden until TECH_POTTERY
UPDATE Resources SET PrereqCivic = NULL WHERE ResourceType = "RESOURCE_WINE";

-- RESOURCE_JEANS
UPDATE Resources SET PrereqTech = NULL WHERE ResourceType = "RESOURCE_JEANS";
UPDATE Resources SET PrereqCivic = NULL WHERE ResourceType = "RESOURCE_JEANS";

-- RESOURCE_PERFUME
UPDATE Resources SET PrereqTech = NULL WHERE ResourceType = "RESOURCE_PERFUME";
UPDATE Resources SET PrereqCivic = NULL WHERE ResourceType = "RESOURCE_PERFUME";

-- RESOURCE_COSMETICS
UPDATE Resources SET PrereqTech = NULL WHERE ResourceType = "RESOURCE_COSMETICS";
UPDATE Resources SET PrereqCivic = NULL WHERE ResourceType = "RESOURCE_COSMETICS";

-- RESOURCE_TOYS
UPDATE Resources SET PrereqTech = "TECH_STONE_TOOLS" WHERE ResourceType = "RESOURCE_TOYS";
UPDATE Resources SET PrereqCivic = NULL WHERE ResourceType = "RESOURCE_TOYS";

-- RESOURCE_CINNAMON
UPDATE Resources SET PrereqTech = "TECH_COOKING" WHERE ResourceType = "RESOURCE_CINNAMON";
UPDATE Resources SET PrereqCivic = NULL WHERE ResourceType = "RESOURCE_CINNAMON";

-- RESOURCE_CLOVES
UPDATE Resources SET PrereqTech = "TECH_COOKING" WHERE ResourceType = "RESOURCE_CLOVES";
UPDATE Resources SET PrereqCivic = NULL WHERE ResourceType = "RESOURCE_CLOVES";

-- ============================================================
-- Special resources
-- 
-- ============================================================
-- Print("*** Special resources")
-- RESOURCE_ANTIQUITY_SITE
UPDATE Resources SET PrereqTech = NULL WHERE ResourceType = "RESOURCE_ANTIQUITY_SITE";
UPDATE Resources SET PrereqCivic = "CIVIC_NATURAL_HISTORY" WHERE ResourceType = "RESOURCE_ANTIQUITY_SITE";
UPDATE Resources SET ResourceClassType = "RESOURCECLASS_ARTIFACT" WHERE ResourceType = "RESOURCE_ANTIQUITY_SITE";

-- RESOURCE_SHIPWRECK
UPDATE Resources SET PrereqTech = NULL WHERE ResourceType = "RESOURCE_SHIPWRECK";
UPDATE Resources SET PrereqCivic = "CIVIC_CULTURAL_HERITAGE" WHERE ResourceType = "RESOURCE_SHIPWRECK";
UPDATE Resources SET ResourceClassType = "RESOURCECLASS_ARTIFACT" WHERE ResourceType = "RESOURCE_SHIPWRECK";