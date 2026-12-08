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

**Hidden resources, found by accident:** when any of your units stands on or next to a resource that
is still hidden from you, you get the **eureka for the tech that reveals it**.
So hidden resources (Section 6 of the original mod) become a trail of clues that pull you through the tree.

## 4. Seasons (Ice Age year)
- The year has 4 seasons of 3 turns each: Spring, Summer, Autumn, Winter.
- **Spring/Summer:** Nomads get **+1 movement** (Summer Roaming).
- **Winter:** land units on Tundra or Snow outside your borders take **10 damage** each turn.
  - Tech hook: **Fire** keeps your people warm — no winter damage.
  - Tech hook: **Shelter** — units in Forest or Jungle heal 10 in Winter.
- A notification marks each change of season.

## 5. Sacred Places (faith before religion)
- The first time each of your civs' units reaches a **natural wonder**: **+15 faith** (+15 more with Zodiac).
- Each mountain range you camp beside (a unit next to a mountain, at most once per 10 turns): +2 faith.
- Civic hook: with **Ceremonial Burial**, each of your units killed gives **+5 faith** (the remembered dead).

## 6. Neolithic Revolution (the bridge to the base game)
- When a civ has **Agriculture** (tech) and **Division of Labour** (civic):
  - all cities get **+1 Housing** (permanent),
  - a free **Builder** appears in the capital,
  - a notification: "The Neolithic Revolution".
- This hands the player into the base game's Ancient era with a clear payoff.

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
