-- =====================================================================
-- PrimevalPre.sql  -  runs FIRST in DatabaseAction (after the expansions).
-- 1) Gathering Storm's Future Era uses ChronologyIndex 9. Move it to 10
--    before Eras.xml renumbers Information to 9 (the index is UNIQUE).
-- 2) Code of Laws is deleted in Civic_Tree.xml. Point everything that
--    needs it (base game, expansions, earlier mods) at Code of Hammurabi.
-- =====================================================================
UPDATE Eras SET ChronologyIndex = 10 WHERE EraType = 'ERA_FUTURE';

UPDATE OR IGNORE "Adjacency_YieldChanges" SET "PrereqCivic" = 'CIVIC_CODE_OF_HAMMURABI' WHERE "PrereqCivic" = 'CIVIC_CODE_OF_LAWS';
UPDATE OR IGNORE "Buildings" SET "PrereqCivic" = 'CIVIC_CODE_OF_HAMMURABI' WHERE "PrereqCivic" = 'CIVIC_CODE_OF_LAWS';
UPDATE OR IGNORE "DiplomaticActions" SET "InitiatorPrereqCivic" = 'CIVIC_CODE_OF_HAMMURABI' WHERE "InitiatorPrereqCivic" = 'CIVIC_CODE_OF_LAWS';
UPDATE OR IGNORE "DiplomaticActions" SET "TargetPrereqCivic" = 'CIVIC_CODE_OF_HAMMURABI' WHERE "TargetPrereqCivic" = 'CIVIC_CODE_OF_LAWS';
UPDATE OR IGNORE "Districts" SET "PrereqCivic" = 'CIVIC_CODE_OF_HAMMURABI' WHERE "PrereqCivic" = 'CIVIC_CODE_OF_LAWS';
UPDATE OR IGNORE "Governments" SET "PrereqCivic" = 'CIVIC_CODE_OF_HAMMURABI' WHERE "PrereqCivic" = 'CIVIC_CODE_OF_LAWS';
UPDATE OR IGNORE "Improvements" SET "PrereqCivic" = 'CIVIC_CODE_OF_HAMMURABI' WHERE "PrereqCivic" = 'CIVIC_CODE_OF_LAWS';
UPDATE OR IGNORE "Improvement_BonusYieldChanges" SET "PrereqCivic" = 'CIVIC_CODE_OF_HAMMURABI' WHERE "PrereqCivic" = 'CIVIC_CODE_OF_LAWS';
UPDATE OR IGNORE "Improvement_Tourism" SET "PrereqCivic" = 'CIVIC_CODE_OF_HAMMURABI' WHERE "PrereqCivic" = 'CIVIC_CODE_OF_LAWS';
UPDATE OR IGNORE "Improvement_ValidFeatures" SET "PrereqCivic" = 'CIVIC_CODE_OF_HAMMURABI' WHERE "PrereqCivic" = 'CIVIC_CODE_OF_LAWS';
UPDATE OR IGNORE "Improvement_ValidTerrains" SET "PrereqCivic" = 'CIVIC_CODE_OF_HAMMURABI' WHERE "PrereqCivic" = 'CIVIC_CODE_OF_LAWS';
UPDATE OR IGNORE "Policies" SET "PrereqCivic" = 'CIVIC_CODE_OF_HAMMURABI' WHERE "PrereqCivic" = 'CIVIC_CODE_OF_LAWS';
UPDATE OR IGNORE "Projects" SET "PrereqCivic" = 'CIVIC_CODE_OF_HAMMURABI' WHERE "PrereqCivic" = 'CIVIC_CODE_OF_LAWS';
UPDATE OR IGNORE "Resources" SET "PrereqCivic" = 'CIVIC_CODE_OF_HAMMURABI' WHERE "PrereqCivic" = 'CIVIC_CODE_OF_LAWS';
UPDATE OR IGNORE "Units" SET "PrereqCivic" = 'CIVIC_CODE_OF_HAMMURABI' WHERE "PrereqCivic" = 'CIVIC_CODE_OF_LAWS';
UPDATE OR IGNORE "UnitCommands" SET "PrereqCivic" = 'CIVIC_CODE_OF_HAMMURABI' WHERE "PrereqCivic" = 'CIVIC_CODE_OF_LAWS';
UPDATE OR IGNORE "UnitOperations" SET "PrereqCivic" = 'CIVIC_CODE_OF_HAMMURABI' WHERE "PrereqCivic" = 'CIVIC_CODE_OF_LAWS';

-- prereq pairs that would now duplicate are dropped by the delete cascade
