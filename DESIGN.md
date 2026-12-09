# Primeval Life — prehistory gameplay design

Goal: make the time **before and around the first city** feel like prehistory, and tie every
system to Primeval's own techs and civics so the trees grow out of what your people do.

Core idea: **the land teaches you.** In prehistory you don't "research" fire, you find it.

---

## 1. Nomads (start)
- Start with **one Nomads unit** and nothing else. (The game spawns a Settler on the start
  tile; `LUA/PrimevalBands.lua` swaps it for Nomads on turn 1 - a non-founding unit on the
  start tile never spawns.)
- **Survive:** each Nomads group eats 1 Food a turn. It gathers the best visible resource on or
  next to its tile (each tile once per 8 turns) and +1 Food on any 2+ Food tile. No food for
  8 turns and the group dies (never your last one).
- **Multiply:** with 15 Food stored, a new Nomads group splits off (up to 6).
- **Settle:** when you know **Shelter**, every Nomads group becomes a Settler.
  Safety net: no city by turn 30 and one group settles anyway.
- The Scout is the base-game Scout again.

## 2. Campfire Lore (knowledge without cities)
- A civ with no city normally earns 0 science and culture. Bands fix that.
- Each Nomads group adds **+2 science** to your current tech and **+1 culture** to your current civic each turn.
- A group that **rests** that turn tells stories by the fire: **+1 culture** more.
- So the prehistoric techs and civics move forward while you wander.

## 3. Discovery — eurekas and inspirations from the land
Every Primeval tech and civic gets a eureka or inspiration that fires from what your units actually do:

| Tech / civic | Trigger (any of your land units) |
|---|---|
| Way of the Earth | Units have stood on 4 different terrain types |
| Way of the Heavens | Next to a mountain or a natural wonder |
| Way of Fire | Next to a volcano, a burning or burnt forest/jungle |
| Hunting | Kill a barbarian unit |
| Stone Tools | End a turn on Hills |
| Shelter | End a turn in Forest or Jungle during Winter |
| Zodiac | Live through a full year of seasons (12 turns) |
| Fire | Next to a volcano or burning forest *with* Way of Fire |
| Cooking | Kill a barbarian unit *with* Fire |
| Agriculture | End a turn on Floodplains or Grassland by a river |
| Metallurgy | Next to a Copper or Iron deposit (even a hidden one) |
| Cave Painting (civic) | End a turn on Hills next to a Mountain (a cave) |
| Ceremonial Burial (civic) | Lose a unit (the first burial) |
| Division of Labour (civic) | Have 5 or more units |
| Gathering | End a turn in Forest, Jungle or Marsh in Summer or Autumn |
| Fishing | End a turn on a river or next to water in Spring |
| Ground Stone | End a turn on Hills beside a river |
| Domestication | Nomads eat 5 meals (wolves follow the scraps) |
| Hide Working | End a turn on Tundra or Snow in Winter |
| Kinship (civic) | Have 2 Nomads groups |
| Oral Tradition (civic) | A Nomads group rests a turn without moving |
| Council of Elders (civic) | Have 3 Nomads groups |
| Animism (civic) | Visit a natural wonder |

**Hidden resources, found by accident:** when any of your units stands on or next to a resource that
is still hidden from you, you get the **eureka for the tech that reveals it**.
So hidden resources (Section 6 of the original mod) become a trail of clues that pull you through the tree.

## 4. Seasons (Ice Age year)
- The year has 4 seasons of 3 turns each: Spring, Summer, Autumn, Winter.
- **Spring/Summer:** Nomads get **+1 movement** (Summer Roaming).
- **Winter:** land units on Tundra or Snow outside your borders take **10 damage** each turn.
  - Tech hook: **Fire** halves winter damage; **Hide Working** (warm clothes) stops it.
  - Tech hook: **Shelter** — units in Forest or Jungle heal 10 in Winter.
- A notification marks each change of season.

## 5. Sacred Places (faith before religion)
- The first time each of your civs' units reaches a **natural wonder**: **+15 faith** (+15 more with Zodiac).
- Each mountain range you camp beside (a unit next to a mountain, at most once per 10 turns): +2 faith.
- Civic hook: with **Ceremonial Burial**, each of your units killed gives **+5 faith** (the remembered dead).
- Civic hook: **Animism** doubles all faith from wonders, mountains and the dead.

## 6. Neolithic Revolution (the bridge to the base game)
- When a civ has **Agriculture** (tech) and **Division of Labour** (civic):
  - all cities get **+1 Housing** (permanent),
  - a free **Builder** appears in the capital,
  - a notification: "The Neolithic Revolution".
- This hands the player into the base game's Ancient era with a clear payoff.

## 7. The prehistoric trees (hominid to Neolithic)
All Primeval techs and civics are in **ERA_PREHISTORIC**, so the legacy Ancient Era starts
where the base game starts. Each column is one stage of human development.

**Techs** (cost 10 / 14 / 17 / 20, then legacy)

| Stage | Techs | Unlocks |
|---|---|---|
| The Ways | Heavens, Earth, Fire | roots |
| Lower Palaeolithic | Zodiac, Stone Tools, Gathering, Fire | Slinger; Stone, woods; wild fruit, honey, truffles; Peat; fire halves cold |
| Upper Palaeolithic | Shelter, Hunting, Fishing, Cooking | Settler, Palisade, cities; Warrior, Camp, big game; Fishing Boats, shore food; herbs, cocoa, coffee |
| Mesolithic / Neolithic | Ground Stone, Domestication, Agriculture, Hide Working | Quarry, clear Forest, Jade, Quartz; Scout, Sheep; Builder, grains, Neolithic Revolution; Furs, Ivory, no cold damage |
| Legacy hooks | | Shelter+Fishing → Sailing; Zodiac → Astrology; Ground Stone+Fire → Mining; Domestication → Animal Husbandry; Agriculture+Fire → Pottery; Agriculture → Irrigation; Cooking+Mining → Metalergy |

Shelter needs Gathering: people settle where wild food is rich (the Natufian path).
Agriculture needs Shelter: you farm where you live.

**Civics**

| Stage | Civics | Effect |
|---|---|---|
| Root | Kinship | +1 Culture from Campfire Lore |
| Band life | Division of Labour, Oral Tradition, Cave Painting | Neolithic hook; +1 Science from Campfire Lore; Monument |
| Tribe | Council of Elders, Ceremonial Burial | Nomads multiply at 3 less Food and starve 2 turns later; faith from the dead |
| Spirit | Animism | double spirit faith |
| Legacy hooks | | Council of Elders → Code of Hammurabi; Division of Labour+Hammurabi → Craftsmanship; Burial → Foreign Trade; Animism → Mysticism |

**Nomad food bonuses:** Gathering +1 Food in Forest/Jungle/Marsh in Summer and Autumn;
Fishing +1 Food next to water; Domestication +2 Food from animal resources.
Eaten resources leave the tile and regrow on a random empty tile of the same terrain.

Ideas taken from the Prehistoric Era mod (re-made here with Primeval's own rows, no copied assets):
Gathering, Fishing, Ground Stone, Domestication (Scout), Hide Working, Oral Tradition, the Quarry at
ground stone, Fishing Boats before Sailing. `Sql/EarlyAdvances.sql` (loads last) holds the unlocks.

---

## How it hooks into the trees
- Every Primeval tech and civic gets a real `Boosts` row (shown in the tech/civic tree as normal
  eureka/inspiration text). The script triggers them.
- Base-game techs that reveal hidden resources (Animal Husbandry, Mining, Bronze Working, …) get their
  eureka via the hidden-resource rule automatically, so the hook reaches past Primeval's own trees.
- Shelter, Fire, Zodiac, Agriculture, Ceremonial Burial and Division of Labour each change how
  prehistory plays, not just what you can build.

## Files
- `Primeval/Sql/PrimevalLife.sql` — boosts, abilities, modifiers.
- `Primeval/LUA/PrimevalLife.lua` — seasons, campfire lore, discovery, sacred places, Neolithic.
- `Primeval/LUA/PrimevalBands.lua` — band settling rule.
- `Primeval/Xml/Life_Text.xml` — all text.
