-- =====================================================================
-- PrimevalConfig.sql  -  game-setup (front end) database
-- Adds "Prehistoric Era" to the Start Era list and makes it the default.
-- =====================================================================
INSERT OR IGNORE INTO Eras (EraType, Name, Description, SortIndex)
	VALUES ('ERA_PREHISTORIC', 'LOC_ERA_PREHISTORIC_NAME', 'LOC_ERA_PREHISTORIC_DESCRIPTION', 5);

UPDATE Parameters SET DefaultValue = 'ERA_PREHISTORIC' WHERE ParameterId = 'GameStartEra';

-- Force it: while Primeval is enabled, Prehistoric is the only start era.
-- (The setup screen remembers the last era picked; removing the others
-- makes it fall back to Prehistoric every time.)
DELETE FROM Eras WHERE Domain = 'StandardEras' AND EraType <> 'ERA_PREHISTORIC';
