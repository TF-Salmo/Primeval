-- =====================================================================
-- PrimevalDates.lua  -  included by every screen that shows a date.
-- The engine always counts from 4000 BC at turn 1 (it ignores
-- StartEras.Year when that is earlier). This shows 12,000 BC at turn 1,
-- longer steps early on, and the game's own dates again from 500 AD.
-- Display only: turns and game length stay.
-- Each screen has its own Lua environment, so each one includes this file.
-- =====================================================================
local START_YEAR = -12000;
local DATE_STEPS = { {45, 125}, {30, 100}, {25, 85}, {35, 50} };   -- {turns, years a turn}, Standard speed
local DATE_TURNS = 135;                                             -- turns in DATE_STEPS
-- turns until the game's own calendar reaches 500 AD, by game speed
local JOIN_TURNS = {
	GAMESPEED_ONLINE = 70, GAMESPEED_QUICK = 90, GAMESPEED_STANDARD = 135,
	GAMESPEED_EPIC = 620 / 3, GAMESPEED_MARATHON = 400,
};
local m_JoinTurns = nil;   -- false: leave the dates alone

local function FindJoinTurns()
	local era   = GameInfo.Eras[GameConfiguration.GetStartEra()];
	local speed = GameInfo.GameSpeeds[GameConfiguration.GetGameSpeedType()];
	if era == nil or era.EraType ~= "ERA_PREHISTORIC" or speed == nil then return false; end
	return JOIN_TURNS[speed.GameSpeedType] or false;
end

-- Year on a turn (negative = BC), or nil once the game's own dates take over.
local function PrehistoricYear(turn, joinTurns)
	local left = turn - 1;
	if left < 0 or left >= joinTurns then return nil; end
	left = left * DATE_TURNS / joinTurns;
	local year = START_YEAR;
	for _, step in ipairs(DATE_STEPS) do
		local n = math.min(left, step[1]);
		year = year + n * step[2];
		left = left - n;
	end
	year = math.floor(year / 5 + 0.5) * 5;
	return year == 0 and 1 or year;
end

-- Date text for a turn, or nil when the game's own date is right.
function PrimevalYearStr(turn)
	if m_JoinTurns == nil then m_JoinTurns = FindJoinTurns(); end
	if not m_JoinTurns or type(turn) ~= "number" then return nil; end
	local year = PrehistoricYear(turn, m_JoinTurns);
	if year == nil then return nil; end
	return Locale.Lookup(year < 0 and "LOC_TIME_BC" or "LOC_TIME_AD", math.abs(year));
end

-- Never let a date problem stop the screen that includes this file.
local ok, err = pcall(function()
	if Calendar ~= nil and not Calendar.PrimevalDates then
		Calendar.PrimevalDates = true;
		local MakeYearStr, MakeDateStr = Calendar.MakeYearStr, Calendar.MakeDateStr;
		local function Ours(turn)
			local ok, date = pcall(PrimevalYearStr, turn);
			return ok and date or nil;
		end
		Calendar.MakeYearStr = function(turn, ...) return Ours(turn) or MakeYearStr(turn, ...); end
		Calendar.MakeDateStr = function(turn, ...) return Ours(turn) or MakeDateStr(turn, ...); end
	end
end);
if not ok then print("PRIMEVAL_DATES: ERROR " .. tostring(err)); end
