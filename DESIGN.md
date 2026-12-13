# Primeval Life — prehistory gameplay design

Goal: make the time **before and around the first city** feel like prehistory, and tie every
system to Primeval's own techs and civics so the trees grow out of what your people do.

Core idea: **the land teaches you.** In prehistory you don't "research" fire, you find it.

---

## 1. Nomads (start)
- Start with **one Nomads unit** and nothing else. (The game spawns a Settler on the start
  tile; `LUA/PrimevalBands.lua` swaps it for Nomads on turn 1 - a non-founding unit on the
  start tile never spawns.)
- **Survive:** each Nomads group eats 1 Food a turn. It gathers the best visible resource on
  its tile, or in water next to it (each tile once per 8 turns; AI groups, which never walk to food,
  also gather from land next to them) and +1 Food on any 2+ Food tile. No food for
  8 turns and the group dies (never your last one).
- **Multiply:** with 15 Food stored, a new Nomads group splits off (up to 3).
- **Settle:** when you know **Shelter**, every Nomads group becomes a Settler.
  Safety net: no city by turn 30 and one group settles anyway. Campfire research goes on until its city stands.
- The Scout is the base-game Scout again.

## 2. Campfire Lore (knowledge without cities)
- A civ with no city normally earns 0 science and culture. Bands fix that.
- Each Nomads group adds **+2 science** to your current tech and **+2 culture** to your current civic each turn.
- A group that **rests** that turn tells stories by the fire: **+1 culture** more.
- So the prehistoric techs and civics move forward while you wander.

## 3. Discovery — eurekas and inspirations from the land
Every Primeval tech and civic gets a eureka or inspiration that fires from what your units actually do:

| Tech / civic | Trigger (any of your land units) |
|---|---|
| Way of the Earth | Units have stood on 4 different terrain types |
| Way of the Heavens | Next to a mountain or a natural wonder |
| Way of Fire | Next to a volcano, a burning or burnt forest/jungle |
| Hunting | Find hidden game (or kill a barbarian) |
| Stone Tools | End a turn on Hills |
| Shelter | End a turn in Forest or Jungle during Winter |
| Zodiac | Live through a full year of seasons (12 turns) |
| Fire | Next to a volcano or burning forest *with* Way of Fire |
| Cooking | Eat a meal from an animal resource *with* Fire |
| Agriculture | End a turn on Floodplains or Grassland by a river |
| Metallurgy | Next to a Copper or Iron deposit (even a hidden one) |
| Cave Painting (civic) | End a turn on Hills next to a Mountain (a cave) |
| Ceremonial Burial (civic) | Lose a unit (the first burial) |
| Division of Labour (civic) | Have 5 or more units |
| Foraging | End a turn in Forest, Jungle or Marsh in Summer or Autumn |
| Fishing | End a turn on a river or next to a lake in Spring |
| Axes and Querns | End a turn on Hills beside a river |
| Beachcombing | End a turn on the coast |
| Dugout Canoes | End a turn on a river beside a Forest |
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
| Lower Palaeolithic | Zodiac, Stone Tools, Foraging, Fire | Slinger; Stone, woods; wild fruit, honey, truffles; Peat; fire halves cold |
| Upper Palaeolithic | Shelter, Hunting, Fishing, Cooking | Settler, Palisade, cities; Warrior, Camp, big game; Fishing Boats, shore food; herbs, cocoa, coffee |
| Mesolithic / Neolithic | Ground Stone, Domestication, Agriculture, Hide Working | Quarry, clear Forest, Jade, Quartz; Scout, Sheep; Builder, grains, Neolithic Revolution; Furs, Ivory, no cold damage |
| Legacy hooks | | Shelter+Fishing → Sailing; Zodiac → Astrology; Ground Stone+Fire → Mining; Domestication → Animal Husbandry; Agriculture+Fire → Pottery; Agriculture → Irrigation; Cooking+Mining → Metalergy |

Shelter needs Foraging: people settle where wild food is rich (the Natufian path).
Agriculture needs Shelter: you farm where you live.

**Civics**

| Stage | Civics | Effect |
|---|---|---|
| Root | Kinship | +1 Culture from Campfire Lore; Nomads multiply at 3 less Food and starve 2 turns later; The Hunt, Rites of Passage |
| Band life | Division of Labour, Oral Tradition, Cave Painting | Neolithic hook; +1 Science from Campfire Lore; Monument |
| Tribe | Council of Elders, Ceremonial Burial | permanent Wildcard slot; faith from the dead |
| Spirit | Animism | double spirit faith |
| Legacy hooks | | Council of Elders → Customary Law; Division of Labour+Hammurabi → Craftsmanship; Burial → Foreign Trade; Animism → Mysticism |

**Resources** (`Sql/EarlyAdvances.sql`, at most about five per advance): the three Ways show the
first basics (known from the start: wild fruit eaten raw - Berries, Strawberries, Cherries (Sakura), Bananas, Citrus, Dates, Plums, Mangosteen, Pomegranates; Foraging: Mushrooms; Earth: Pine, Oak; Heavens: Opal, Lapis; Fire: Peat,
Tobacco, Incense). Civics reveal some too: Cave Painting Toys, Ceremonial Burial Amber, Animism the
healing and ritual plants, Foreign Trade the spices, Craftsmanship the fibres and dyes.

**New in this pass:** Beachcombing (shore food, before Fishing), Dugout Canoes (land units starting
on a river: +1 Movement, free river crossing), Ground Stone renamed **Axes and Querns**.

**Nomad food bonuses:** Foraging +1 Food in Forest/Jungle/Marsh in Summer and Autumn;
Beachcombing +1 Food on the coast; Fishing +1 Food on a river or by a lake;
Domestication +2 Food from animal resources; Gerontocracy +1 Food.
Eaten resources leave the tile and regrow on a random empty tile of the same terrain.

**Nomad housing** (how many Nomads groups you can keep): 1 (caves and rock shelters), +1 for each
shelter your people learn: Windbreak (Way of the Earth), Mammoth-bone House like Mezhyrich
(Hunting). Max 3. Usual result at Shelter: 1-2 groups (so 1-2 Settlers), 3 only with luck and Hunting.

**Governments** (the government screen puts them in columns by slot count, one per step):
Geniocracy (start, 1 Wildcard) -> Gerontocracy, rule by the elders (Kinship, 2 Wildcard; Nomads +1 Food) -> Kraterocracy (Military + Economic + Wildcard) -> Chiefdom (Military + Economic + 2 Wildcard). Council of Elders: +1 Wildcard slot for good. Never add slots that come and go (government modifiers, requirement sets): switching government with one froze the game
-> Kraterocracy, rule by the strong (Customary Law, Military + Wildcard)
-> Chiefdom (Foreign Trade, Military + Economic + Wildcard) -> Classical governments (4 slots).

**Eurekas:** a eureka fires only once all its prerequisites are known, never on turn 1, and at
most one tech eureka and one civic inspiration a turn (a blocked one fires next time).
Writing: have 2 cities. Astrology: Zodiac + a natural wonder. Foreign Trade: meet another civ.

**Pacing into the Ancient era:** Writing needs Pottery *and* Irrigation (cost 80);
Foreign Trade needs Ceremonial Burial *and* Customary Law.

**Meals:** an eaten resource regrows at least 8 tiles away. Nomads eat a resource the moment they stop on it (one meal a turn). Only food the player can see (its revealing tech or civic is known) is eaten. 15 Food to multiply (12 with Kinship).
A new Nomads group splits off the moment the store is full; all Nomads become Settlers the
moment Shelter is learned. Civics finished by the script unlock their governments and
policy cards at once (the engine skips that step for scripted civics).

**Policy cards**
| Card | Civic | Slot | Effect |
|---|---|---|---|
| The Hunt | Kinship | Military | Nomads +1 Movement; +1 Food in the capital |
| Songlines | Oral Tradition | Economic | Nomads +1 Movement, +1 Science from Campfire Lore; +1 Science in the capital |
| Rites of Passage | Kinship | Military | +50% combat XP; Nomads heal 10 a turn |
| Spirit Animals | Cave Painting | Economic | +2 Faith per animal meal; +1 Faith in the capital |

Shelter turns every Nomads group into a Settler, around turn 20. So anything with a Nomads bonus
must unlock from Kinship, Oral Tradition or Cave Painting: Council of Elders, Ceremonial Burial and
Animism normally come after settling. With no pick from the player, civics go Kinship, Oral Tradition,
Cave Painting first while there is no city.

Card text says "Until Shelter: ..." for the Nomads part. Once your people know Shelter the government
screen shows only the city part (`_SETTLED` texts, `UI/PrimevalGovernmentScreen.lua`).

Two engine rules for cards:
- A civic finished by script needs `SetCivicCompletedThisTurn(true)`, or the player gets no free card or
  government change until a city finishes a civic (`OfferCards` in `LUA/PrimevalLife.lua`).
- The government screen cannot confirm cards while a slot is empty. Each step needs at least as many
  cards as slots: Kinship (Gerontocracy, 2 slots) gives 2 cards.

Civics Tree and Tech Tree columns are sorted by cost, so do not change one tech's cost to pace it.

## 8. World pacing (`LUA/PrimevalWorld.lua`)
- **AI** researches the Shelter path first and gets +1 Science per band (Campfire Lore),
  so AI civs settle close to the player.
- **City-states** start as Nomads too and settle when half the civs know **Shelter**
  (turn 30 at the latest) (`LUA/PrimevalBands.lua`).
- **Meeting another people** while either side has no city skips the leader screen. A campfire popup offers
  a choice: both peoples gain 4 Culture (stories) or 4 Science (tools), once per pair
  (`UI/PrimevalDiplomacyActionView.lua`, `UI/PrimevalUI.lua`, `PrimevalMeeting` in `LUA/PrimevalLife.lua`).
- **Stock foods, Furs and Stone** are bonus resources (`Sql/Resources.sql`), not strategic. The map script gives
  bonus resources about three times the land, so a Small map has about 26 tiles of starting fruit, not 6.
- **Goody huts** are lifted off the map at the start and put back once the first people know
  **Shelter** (turn 30 at the latest).
- **Barbarian camps** are removed until a city has stood 10 turns (turn 50 at the latest) **and** half the
  civs know Hunting. Barbarians have no Warriors before that, so earlier camps stood empty.
- **First Warriors:** each people gets a free Warrior in its capital with Hunting, or once camps are allowed.
  City strength is the best melee unit less 15, so without a Warrior it is 0 and a Scout takes the city in one blow.
- **Barbarian ships** are removed until anyone has learned **Sailing** (with Shelter and Canoes; the
  Māori's free Sailing at the start does not count).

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

## Icons

`Xml/Primeval_Icons.xml` gives every Primeval tech, civic and government an icon from the game's own painted tech and civic sheets, so they match the base game. Techs also need a 30 px icon and the game has no 30 px civic sheet: `Icons/PrimevalCivics30.dds` is that sheet, same layout as Civics38. A new tech or civic needs its normal and `_FOW` rows there.

## Iron Age

Iron Working needs Bronze Working, Masonry (hotter furnaces) and Currency (late Bronze Age trade); cost 170 (was 120). Keeps a real gap after Bronze Working.

## Farming before metal

- Agriculture needs Fire. Mining needs Agriculture. Metallurgy needs Pottery (kilns) and costs 35. Bronze Working needs Metallurgy. The Wheel needs Pottery.
- AI civs and city-states favour Agriculture, Pottery and Animal Husbandry (`PrimevalFarmingTechs`).
- AI bands always gain at least 1 Food a turn, even on a poor start tile, so they can multiply once before Shelter.
- The Neolithic Revolution adds 1 Citizen to the capital.
- CIVIC_CODE_OF_HAMMURABI is shown as "Customary Law": it comes before Writing.
- Barbarian camp guards are Warriors, not Spearmen (no bronze before Bronze Working).

## Dates

- Turn 1 is 12,000 BC. Standard speed: 45 turns of 125 years, 30 of 100, 25 of 85, 35 of 50, then the game's own dates from 500 AD (turn 136). Other speeds are scaled.
- Display only. The engine always counts from 4000 BC and ignores an earlier `StartEras.Year`, so do not change `GameSpeed_Turns`: it would push the end year off.
- `UI/PrimevalDates.lua` wraps `Calendar.MakeYearStr` / `MakeDateStr`. Every screen has its own Lua environment, so each one includes it: Great People, Great Works (wildcard includes), Historic Moments, the save menu and the Climate screen (ReplaceUIScript). The top panel is rewritten from `UI/PrimevalUI.lua`.
