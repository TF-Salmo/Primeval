-- GameData1
-- Author: Owner
-- DateCreated: 6/19/2017 5:36:16 PM
--------------------------------------------------------------

-- BUILDING MONUMENT ---
-- Cave Painting (art = first culture building), so a new city has a culture build.
UPDATE Buildings SET PrereqTech = NULL, PrereqCivic = "CIVIC_CAVE_PAINTING" WHERE BuildingType = "BUILDING_MONUMENT";