-- GameData1
-- Author: Owner
-- DateCreated: 5/25/2017 5:22:51 PM
--------------------------------------------------------------

-- Set each goodyhut sub-type weight randomly between 0 & 99
SELECT * FROM GoodyHutSubTypes ORDER BY RANDOM() % 16;
UPDATE GoodyHutSubTypes SET Weight = RANDOM() % 16;