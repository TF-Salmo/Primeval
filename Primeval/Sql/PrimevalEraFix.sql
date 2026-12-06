-- =====================================================================
-- PrimevalEraFix.sql  -  make ERA_PREHISTORIC work with Rise & Fall and
-- Gathering Storm. Loads right after Xml/Eras/Eras.xml.
-- Pattern taken from the Prehistoric Era mod (Data/Eras_Reindex.sql).
-- =====================================================================

-- Gathering Storm's Future Era also uses ChronologyIndex 9, which Eras.xml
-- gives to the Information Era. Move Future to 10.
UPDATE Eras SET ChronologyIndex = 10 WHERE EraType = 'ERA_FUTURE';

-- The game also orders eras by table row. Move Prehistoric to the first row.
UPDATE Eras SET rowid = (SELECT MIN(rowid) FROM Eras WHERE EraType <> 'ERA_PREHISTORIC') - 1
	WHERE EraType = 'ERA_PREHISTORIC';
UPDATE StartEras SET rowid = (SELECT MIN(rowid) FROM StartEras WHERE EraType <> 'ERA_PREHISTORIC') - 1
	WHERE EraType = 'ERA_PREHISTORIC';

-- Keep the shifted era numbers consistent for wonder rush and archaeology.
UPDATE UnitCommands SET MaxEra = (SELECT ChronologyIndex FROM Eras WHERE EraType = 'ERA_CLASSICAL')
	WHERE CommandType = 'UNITCOMMAND_WONDER_PRODUCTION';
UPDATE GlobalParameters
	SET Value = CAST((SELECT COUNT(*) FROM Eras WHERE ChronologyIndex < (SELECT ChronologyIndex FROM Eras WHERE EraType = 'ERA_INDUSTRIAL')) AS TEXT)
	WHERE Name = 'ARCHAEOLOGY_MAX_ERA';
