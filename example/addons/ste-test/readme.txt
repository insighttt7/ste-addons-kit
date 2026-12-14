STE Test - example add-on for Skyrim Tracker Extreme

This example uses all 14 add-on tables in STE 2.2.0. STETest.esp is fictional.
STE can list the add-on in Settings (F6), but it stays inactive without the
plugin in the loaded save. The examples below describe what would change
if the plugin were present.

Each of the nine categories adds two rows, replaces one vanilla row and
removes another through remove.csv. This readme.txt is optional.

Quests
  added:     testQuests1 (Daedric Quests, after DA03)
  added:     testQuests2 (Test Quests)
  replaced:  DA03 -> A Daedra's Best Friend (rewrite)
  removed:   dunAnsilvundQST (A Love Beyond Death)

Locations
  added:     testLocations1 (Caves)
  added:     testLocations2 (Test Locations)
  replaced:  Dragonborn.esm:0143E4 -> Earth Stone (rewrite)
  removed:   Dragonborn.esm:0143E5 (Sun Stone)

Spells
  added:     testSpells1 (Alteration)
  added:     testSpells2 (Test Spells)
  replaced:  Candlelight -> Candlelight (rewrite)
  removed:   Fury (Fury)

Shouts
  added:     testShouts1 (Animal Allegiance)
  added:     testShouts2 (Test Shouts)
  replaced:  WordRaan -> Raan - Animal (rewrite)
  removed:   WordMir (Mir - Allegiance)

Enchanting
  added:     testEnchanting1 (All Enchanting Effects)
  added:     testEnchanting2 (Test Enchanting)
  replaced:  EnchWeaponAbsorbHealthBase -> Absorb Health (rewrite)
  removed:   EnchWeaponAbsorbStaminaBase (Absorb Stamina)

Ingredients
  added:     testIngredients1 (All Ingredients)
  added:     testIngredients2 (Test Ingredients)
  replaced:  CritterPondFish02Ingredient -> Abecean Longfin (rewrite)
  removed:   BearClaws (Bear Claws)

Perks
  added:     testPerks1 (Warrior / Archery)
  added:     testPerks2 (Test Perks)
  replaced:  Overdraw00 -> Overdraw I (rewrite)
  removed:   Overdraw20 (Overdraw II)

Books
  added:     testBooks1 (Warrior / Archery)
  added:     testBooks2 (OTHER BOOKS)
  replaced:  SkillMarksman4 -> Father Of The Niben (rewrite)
  removed:   SkillMarksman5 (The Black Arrow, v2)

Collectibles
  added:     testCollectibles1 (Twin Seals, both distinct seals required)
  added:     testCollectibles2 (Three Tokens, three copies of testToken)
  replaced:  PortalGemPurpleKey -> Amethyst Paragon (rewrite)
  removed:   PortalGemWhiteKey (Diamond Paragon)

  Twin Seals uses ALL. Two copies of the left seal cannot replace the right
  seal. Three Tokens uses COUNT and follows Twin Seals through After.

Homes (collectibles_houses.csv)
  added:     testHouse - cell testHouseCell, container testHouses1, mannequin testHouses2

Map markers (map_markers.csv)
  STETest.esp:05000803 - open from the start of the game
  STETest.esp:05000804 - not open from the start

  The marker IDs above are full FormIDs. The location keys use the local
  IDs STETest.esp:000803 and STETest.esp:000804.

Statistics (stats_forms.csv)
  The two new spells use the same plugin and local IDs as in spells_tracker.csv.
  testSpells1 belongs to Alteration and testSpells2 to Illusion. The existing
  Candlelight record keeps its school and gets the same name as its replacement.

Quest outcomes (rules.csv)
  testQuests1 uses saved quest flags. The stage labels 100 and 200 appear in
  Save Details (F7). They do not trigger the rules.

  Before either outcome, both collectible rows count normally.
  Completed - Twin Seals counts. Three Tokens becomes an excluded alternative.
  Failed    - Three Tokens counts. Twin Seals becomes an excluded alternative.

  Each outcome uses two rules, one per target. The player still needs to store
  the required items in a tracked home. The rules do not award the items or
  mark them as obtained.
