-- GameData1
-- Author: Owner
-- DateCreated: 5/25/2017 5:22:51 PM
--------------------------------------------------------------

-- Give each goody hut sub-type a random weight from 1 to 16.
-- (RANDOM() is signed: plain RANDOM() % 16 gives negative weights,
--  which crashed map generation at "Adding Goodies".)
UPDATE GoodyHutSubTypes SET Weight = ABS(RANDOM() % 16) + 1 WHERE Weight > 0;
