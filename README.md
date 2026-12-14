# Skyrim Tracker Extreme - Add-on Kit

Use this kit to add a mod's quests, locations, spells, books and other content to
[Skyrim Tracker Extreme](https://www.nexusmods.com/skyrimspecialedition/mods/193801)
(STE). Add-ons work in STE 2.2.0 and later.

Start with the [example add-on](example/addons/ste-test/readme.txt), copy the
[templates](templates/) you need and look up existing keys in the
[vanilla tables](vanilla_tables/README.md).

## Contents

1. [What an add-on is](#1-what-an-add-on-is)
2. [The folder](#2-the-folder)
3. [addon.json](#3-addonjson)
4. [Tables](#4-tables)
5. [Where the rows appear](#5-where-the-rows-appear)
6. [Replacing and removing vanilla rows](#6-replacing-and-removing-vanilla-rows)
7. [Optional, Mark and alternative lines](#7-optional-mark-and-alternative-lines)
8. [Homes and map markers](#8-homes-and-map-markers)
9. [Protected vanilla content](#9-protected-vanilla-content)
10. [What the player sees](#10-what-the-player-sees)
11. [Translations](#11-translations)
12. [Making the tables with xEdit](#12-making-the-tables-with-xedit)
13. [Templates and the example add-on](#13-templates-and-the-example-add-on)
14. [License](#14-license)
15. [Limits](#15-limits)
16. [Thank you](#16-thank-you)

## 1. What an add-on is

- One add-on describes **one mod** (one plugin: `.esp`, `.esm` or `.esl`).
- It is a folder in `addons\` next to `Skyrim Tracker Extreme.exe`. Nothing is installed
  into the game.
- Its rows join the tracker's own lists and follow the same counting rules as vanilla rows.
  Books have their own counter and do not affect overall completion. A tag shows the
  add-on's short name.
- The player switches an add-on on and off in Settings (F6). An add-on is off by itself while
  its plugin is not in the loaded save.
- The tracker only reads the save. The add-on author is responsible for the data: check every
  row on real saves made with the mod.

## 2. The folder

```
addons\
  northern-shores\              the folder name is the add-on id
    addon.json                  the manifest (required)
    quests_tracker.csv          include only the checklist tables you need
    locations_tracker.csv
    spells_tracker.csv
    shouts_tracker.csv
    enchanting_tracker.csv
    ingredients_tracker.csv
    perks_tracker.csv
    books_tracker.csv
    collectibles_tracker.csv
    remove.csv                  rows or rules the mod removes
    collectibles_houses.csv     homes where books and collectibles count
    map_markers.csv             default fast travel states
    stats_forms.csv             record names and spell schools for statistics
    rules.csv                   conditions that change status or counting
    readme.txt                  optional, for players; the tracker does not read it
```

- Only `.json` and `.csv` files are read; anything else in the folder is ignored.
- `readme.txt`: list what the add-on adds, replaces and removes; name each quest by its Editor
  ID and its name, for example `dunAnsilvundQST (A Love Beyond Death)` (see the example add-on).
- Save the files as **UTF-8 without BOM**. Separate columns with `;` and list entries
  within a cell with `~`. Keep `|` in compound keys. For example, *Fetch me that Book!*
  has two `EditorIDs` (`MGR20~MGR20B`) and one `Key` (`MGR20|MGR20B`).
- Share the add-on as one archive with the folder inside, so that unpacking it next to the
  exe gives `addons\<id>\`. Name it `STE - <Name>.zip`, for example `STE - Bruma.zip`
  (the language packs are named the same way: `STE - RU.zip`).

**Editing CSV files**

For a few changes, Windows Notepad or [Notepad++](https://notepad-plus-plus.org/)
works well. Keep the `.csv` extension, leading zeros in IDs and empty fields,
including the final `;` when the last column is empty.

For larger tables, I use [Visual Studio Code](https://code.visualstudio.com/) with
the [Edit CSV](https://marketplace.visualstudio.com/items?itemName=janisdd.vscode-edit-csv)
extension. I recommend it when you want to see the file as a table. Run **Edit as CSV**
and check that the column separator is `;`.

When editing the CSV as plain text, wrap any field that contains a semicolon,
a double quote or a line break in double quotes. Inside that field, write each
literal double quote twice (`""`).

| Name in the game | Field in the CSV file |
|---|---|
| `Dragonborn` | `Dragonborn` |
| `The "Lost" Book` | `"The ""Lost"" Book"` |
| `Fire; Ice` | `"Fire; Ice"` |

**Avoid saving these tables in Excel.** It can turn `000801` into `801` or change the
file encoding. STE accepts a UTF-8 BOM, but the kit uses **UTF-8 without BOM**.
In VS Code, click the encoding in the status bar and choose **Save with Encoding > UTF-8**.

## 3. addon.json

```json
{
  "format": "ste-addon/1",
  "id": "northern-shores",
  "name": "Northern Shores Quests",
  "version": "1.0.0",
  "author": "Author A",
  "tracker": "2.2.0",
  "plugin": "NorthernShores.esp",
  "tag": "Northern Shores"
}
```

| Field | Required | Meaning |
|---|---|---|
| `format` | yes | The version of this format. Always `"ste-addon/1"` for now. |
| `id` | yes | The add-on's permanent name for the program: lower-case Latin letters, digits and `-`. **Must be the folder name.** Other add-ons refer to it in `requires`; the player's on / off choice is kept under it. Never change it between versions. |
| `name` | yes | The name the player sees in Settings. Any language. |
| `version` | yes | Your add-on's version, shown in Settings ("v1.0.0 - Author A"). |
| `author` | yes | Shown in Settings next to the version. |
| `tracker` | yes | The oldest tracker version the add-on works with. An older tracker does not load it. |
| `plugin` | yes | The mod's plugin file name. The add-on is off while this plugin is not in the save. Its place in the save's load order also decides which add-on wins when two of them replace the same row (the later one). |
| `tag` | yes | A short label on the add-on's rows, such as `"Bruma"`. |
| `requires` | no | IDs of required add-ons, for example `["beyond-skyrim-bruma"]`. Leave it out when there are none. |

## 4. Tables

The [vanilla table guide](vanilla_tables/README.md)
explains the vanilla columns. Use the headers below for the nine add-on checklist tables.
Keep the column names exactly as shown.

| File | Columns | Row key |
|---|---|---|
| `quests_tracker.csv` | `Tab;Section;Block;SubBlock;Name;EditorIDs;Key;NoCount;FormIDCandidates;OverrideMap;StageComplete;StageFailed;Category;ContentPlugin;Tags;After` | `Key` |
| `locations_tracker.csv` | `Block;SubBlock;Name;Tags;MarkerFormIDs;Key;After` | `Key` |
| `spells_tracker.csv` | `Block;SubBlock;Name;Tags;Plugin;LocalID;EditorID;After` | `EditorID` |
| `shouts_tracker.csv` | `Block;Name;Tags;Plugin;LocalID;EditorID;After` | `EditorID` |
| `enchanting_tracker.csv` | `Block;Name;Tags;Plugin;LocalID;EditorID;After` | `EditorID` |
| `ingredients_tracker.csv` | `Block;Name;Tags;Plugin;LocalID;EditorID;AltCandidates;ContentPlugin;After` | `EditorID` |
| `perks_tracker.csv` | `Block;SubBlock;Name;Tags;Plugin;LocalID;EditorID;Source;After` | `EditorID` |
| `books_tracker.csv` | `Block;SubBlock;Name;Tags;BaseKeys;BaseEditorIDs;Key;PersistentRefs;After` | `Key` |
| `collectibles_tracker.csv` | `Block;Name;Tags;Mode;Required;BaseKeys;BaseEditorIDs;Key;PersistentRefs;After` | `Key` |

- Include **`After`** in every checklist header. Leave the cell empty for default placement
  or enter the key of the row this one follows (section 5).
- Give quests, locations, books and collectibles an explicit **`Key`**. Keep it when you
  rename the entry or change the records it tracks.
- Use `Tags` for quest labels, `Optional` and `Alternative` (section 7).
  A `Source` column in a quest table causes a loading error. In perks, `Source` is the
  record type (`PERK` or `SPEL`).
- A key must be unique in your table. A key that is already in the tracker's table means
  "replace that row" (section 6).

Quest columns in short:

- `Tab` can be `Skyrim`, `Dawnguard`, `Dragonborn`, `Townsfolk Requests`, `Hidden Bosses` or `Treasures`.
- `Section`, `Block`, `SubBlock`: where the row is shown (section 5).
- `EditorIDs`: the quest's Editor ID (several with `~`). Always fill it, not only `Name`:
  without it the row shows no Editor ID, the search does not find it by Editor ID and it can not
  be copied for the console. The tracker does not check it.
- `FormIDCandidates`: `Plugin:LocalID=EditorID`, for example
  `NorthernShores.esp:000801=NSMQ01`.
- `Category`: how the quest counts -
  `flag` (done when the quest is completed in the save),
  `override` (a stage threshold can also confirm completion, so `NSMQ01:200` in
  `OverrideMap` means stage 200 or higher), or `handle` (the player ticks it by hand).
- `StageComplete` and `StageFailed` label stages in Save Details (F7). They do not decide
  whether a quest is complete. Separate multiple stages with `~`.
- `NoCount`: `1` for a copy of a quest that is listed in another block too; it counts there
  only.
- `ContentPlugin`: the plugin the content comes from when it is not the plugin of the record.

For books and collectibles, list records in `BaseKeys` and their Editor IDs in the same
order in `BaseEditorIDs`. Collectibles use `ANY` for interchangeable items, `ALL` for a set
or `COUNT` for a quantity. Set `Required` to a positive integer.

Use `stats_forms.csv` to add or update statistics records by `Plugin` and `LocalID`.
Its header is `Signature;Plugin;LocalID;EditorID;Name;School`.

## 5. Where the rows appear

The add-on's rows join the tracker's lists, they are not shown apart. The place of each row:

1. **A row with the key of a vanilla row** replaces it and takes its place.
2. **A row with `After=<key>`** goes right after that row. The key can be a vanilla row or a
   row of your own add-on, so a chain of new quests keeps your order. Both rows must be in the
   same block: the same `Block` and `SubBlock` (quests also `Tab` and `Section`); otherwise
   `After` is not used and the row follows rule 3, so a block is never cut in two.
3. **Otherwise** the row goes into the block named in `Block` (and `SubBlock`):
   - Locations, Spells, Enchanting, Ingredients and Books: in alphabetical
     order of the English name, like the vanilla rows;
   - Quests, Shouts, Perks and Collectibles: at the end of the block, in the order of your table (these
     follow the story, the words of a shout or the skill tree - use `After` to put a row in
     the middle).
4. **A block name the tracker does not have** makes a new block: in Locations in alphabetical
   order among the blocks, elsewhere at the end of the tab. A new quest `Section` is added at
   the end of its tab.

If the tracker cannot find the key in `After` when placing the row, rule 3 applies.
Placement happens before rows are hidden, so a removed row can still mark a position.

## 6. Replacing and removing vanilla rows

**Replace:** put a row with the same key as the vanilla row into your table. A mod that changes
a vanilla quest, spell or location edits the same record, so its Editor ID and FormID stay the
same: copy the vanilla row from `vanilla_tables\` and change what the mod changes (name,
stage, block...). It stays in its place (section 5, rule 1). Do not put the vanilla key into
`remove.csv`: the vanilla row is hidden by itself while your add-on is on, and comes back when
it is off. See section 11 for translations.

**Remove:** list the rows the mod deletes in `remove.csv`:

```
Category;Key
books;Book1CheapBiographyofBarenziahvI
locations;Skyrim.esm:0177D7
rules;bittercup_40
```

The last row disables the vanilla rule `bittercup_40` while the add-on is active.
The rule returns when you disable the add-on.

Copy the keys from `vanilla_tables\`: a key that is not there is ignored without an error.

`Category` is one of `quests`, `locations`, `spells`, `shouts`, `enchanting`, `ingredients`,
`perks`, `books`, `collectibles` or `rules`. For a rule, put its `RuleID` in `Key`.

**A vanilla quest replaced by a new one** (a new record with another Editor ID): remove the
vanilla row in `remove.csv` and add the new quest with `After=<the removed key>` - a removed
row still marks its old place.

If you change or remove a quest, check the [protected quest table](#9-protected-vanilla-content)
for rules that depend on it.

You can also replace or remove another add-on's rows. List its ID in `requires`
and make sure your plugin loads after its plugin.

## 7. Optional, Mark and alternative lines

You decide how your own rows count:

- **Optional** (not needed for 100%, counts only when done): `Optional` in `Tags`.
- **Mark** (the player ticks the quest by hand): `Category` `handle`. Use it only for quests
  that leave no reliable trace in the save (radiant, repeatable).
  `Category` decides in every tab: in Townsfolk Requests and Hidden Bosses all vanilla quests
  are Mark quests, but a quest of yours there with `flag` or `override` is read from the save.
- **Alternative lines** - use `Alternative` in `Tags` for the initial status and
  `rules.csv` to decide which quests become available and which leave the count.

**How to set up two mutually exclusive quest lines**

1. In [`quests_tracker.csv`](templates/quests_tracker.csv), add `Alternative` to
   `Tags` on each quest that depends on the choice. Omit `Alternative` from
   the quest where the player makes the choice. The tag alone does not
   exclude a quest from the count.
2. Find the record that stores the choice. In [`rules.csv`](templates/rules.csv),
   use `QUEST` for `TypeFB`, then fill in `PluginFB`, `LocalIDFB` and `EditorIDFB`
   for that record. Use its checklist key in `KeyFB` if it has one.
3. Write two rules for each outcome. Give them different `RuleID` values and
   the same source condition. Set `TypeRL` to `QUEST` and put the affected
   quest keys in `KeyRL`, separated by `~` if a path has several quests.
   - On the chosen path, `StatusRL=normal` and `CountRL=keep` restore ordinary tracking.
     The player still has to complete the quests.
   - On the other path, `StatusRL=alternative` and `CountRL=exclude` keep the quests
     visible as *Alternative line* and remove them from the counters.

**Vanilla example - Bittercup**

In the [vanilla quest table](vanilla_tables/quests_tracker.csv), *The Pit* and
*Fortunate Son* both start with `Alternative`. Four [vanilla rules](vanilla_tables/rules.csv)
read the highest stage reached in *A Dying Wish* (`ccKRTSSE001_zQuest`).

| Highest stage in A Dying Wish | The Pit | Fortunate Son |
|---|---|---|
| Before the choice | Alternative, counted | Alternative, counted |
| 40 (Power) | Normal, counted | Alternative, excluded |
| 50 (Fortune) | Alternative, excluded | Normal, counted |

Look up `bittercup_40` and `bittercup_40_other` for the first pair. The second
pair, `bittercup_50` and `bittercup_50_other`, swaps the targets. These rules
match exact stages. If neither stage matches, both quests return to their
initial state. For your own mod, choose a condition that still identifies the
player's choice in later saves.

**Rules and `RuleID` validation**

Use [`rules.csv`](templates/rules.csv) when a fact in the save changes another
entry's status or whether it counts. Each row defines one action.

- Give every rule a nonempty `RuleID`. Use only `A-Z`, `a-z`, `0-9`, `_` and `-`.
  For example, `shores_ferry-01` is valid. `shores ferry` and `shores.ferry` are invalid.
- Keep IDs unique within your file. STE treats `Ferry_01` and `ferry_01` as duplicates.
  An invalid or duplicate ID marks the add-on as **Damaged**. See `data\error.log`
  for the file and row.
- For a new rule, start the ID with your add-on ID to avoid accidental replacements.
  To replace an existing rule, copy its exact `RuleID`. To remove one, use `rules`
  as the category and its `RuleID` as the key in [`remove.csv`](templates/remove.csv).
  Never remove and replace the same ID in one add-on. The removal wins.

**Conditions and actions**

`ConditionFB` accepts `done`, `not_done`, `failed` or `stage`. Only quests support
`failed` and `stage`. For `stage`, enter the exact quest stage number in `StageFB`.
You can find the available stages in the `AllStages` column of `quests_info.csv`.
The highest stage reached must match exactly. A rule for stage 40 stops matching
at 41. Leave `StageFB` empty for the other conditions.

Separate target keys in `KeyRL` with `~`. Choose `normal`, `alternative`, `done` or
`failed` (quests only) for `StatusRL`, and `keep`, `include` or `exclude` for `CountRL`.
STE reads the saved facts before applying any actions. One rule cannot trigger another.

See the [example rules](example/addons/ste-test/rules.csv) for a quest with two outcomes
and the [column guide](vanilla_tables/README.md#tags) for the source and target fields.

## 8. Homes and map markers

**`collectibles_houses.csv`** - a mod that adds a player home where collectibles and books
should count. Same columns as the tracker's file:

```
Kind;House;Plugin;LocalID
CELL;Northcliff House;NorthernShores.esp;000D01
CONTAINER;Northcliff House;NorthernShores.esp;000D02
MANNEQUIN;Northcliff House;NorthernShores.esp;000D03
```

**`map_markers.csv`** - a location counts once the player can fast travel to it. When
the save has no marker override, the tracker looks up the marker in this table.

```
FormID;Plugin;MarkerName;CanTravelTo
01000905;NorthernShores.esp;Northcliff House;1
01000906;NorthernShores.esp;Seaview;
```

Only `1` confirms discovery. Keep rows with a blank value or `0` for undiscovered markers.
A missing row can leave the location unknown. Unreadable marker data stays unknown.

## 9. Protected vanilla content

**If your mod removes one of the quests below or changes how it records the outcome,
create a replacement rule in your add-on's `rules.csv` for every affected vanilla rule.**
A change to the displayed name alone leaves the saved condition intact.

STE 2.2.0 uses these 14 quest records as sources for 38 [vanilla rules](vanilla_tables/rules.csv).
The [protected quest list](protected_quests.csv) includes the row keys and FormIDs.
The two Civil War sieges share one record, `CWSiegeObj`, with a separate key for each side.

| Quest | Editor ID | Saved condition | What depends on it |
|---|---|---|---|
| The Jagged Crown (Imperial) | `CW02A` | `done` | Imperial quests and military camps |
| The Jagged Crown (Stormcloak) | `CW02B` | `done` | Stormcloak quests and military camps |
| Battle for Windhelm / Battle for Solitude | `CWSiegeObj` | `done` | Completion of A False Front and Rescue from Fort |
| A New Order | `DLC1HunterBaseIntro` | `done` | Dawnguard quests and spells |
| The Bloodstone Chalice | `DLC1VampireBaseIntro` | `done` | Vampire quests and spells |
| Unseen Visions | `DLC1VQ06` | `done` | Completion of Scroll Scouting |
| With Friends Like These... | `DB02` | `done` or `failed` | Choice to join or destroy the Brotherhood |
| Destroy the Dark Brotherhood! | `DBDestroy` | `done` | Destruction of the Brotherhood |
| The Chief of Thirsk Hall | `DLC2MH02` | `done` | Riekling path and related Nord quests |
| Retaking Thirsk | `DLC2MH01` | `done` | Nord path and related quests |
| A Dying Wish | `ccKRTSSE001_zQuest` | `stage 40` or `stage 50` | Power at 40, Fortune at 50 and Master Transmute at 40 |
| Fortunate Son | `ccKRTSSE001_QuestFortune` | `stage 400` or `stage 1000` | Master Transmute excluded at 400 and included at 1000 |
| The Pit | `ccKRTSSE001_QuestPower` | `done` | Master Transmute excluded |
| Dragon Research | `FreeformSkyHavenTempleD` | `stage 100` | Completion of Dragon Hunting |

**How to replace a rule**

1. Find the quest's `EditorIDFB` in [`vanilla_tables/rules.csv`](vanilla_tables/rules.csv).
   Check every matching row. For example, `CW02A` controls four actions covering
   both sides' quests and camps.
2. Copy the affected rows into your own `rules.csv`. Keep each `RuleID` so STE
   replaces the corresponding vanilla action. If the original quest is gone, choose
   a surviving record that reliably identifies the same outcome.
3. Set `PluginFB` and `LocalIDFB` to that record. Update `EditorIDFB`, `KeyFB`,
   `ConditionFB` and `StageFB` as needed. Check that the keys in `KeyRL` still exist.
4. Test a save before the choice and one after each outcome. Check the affected
   entries and their counters.

For example, suppose a mod changes the Power choice in *A Dying Wish* from stage
40 to 45. Copy `bittercup_40`, `bittercup_40_other` and `master_transmute_power_choice`.
Keep those IDs and change `StageFB` to `45` in all three rows. This preserves the
quest and spell actions for that choice.

Removing a quest row in `remove.csv` hides it from the checklist. The rules still read
the original game record. If the mod removes the outcome entirely and there is no
replacement action, remove the obsolete rule by its `RuleID` as described in
[section 7](#7-optional-mark-and-alternative-lines).

## 10. What the player sees

Settings (gear button or F6), section ADD-ONS, one row per add-on:

| State | Shown |
|---|---|
| On | name, "v1.0.0 - Author", box ticked |
| Off | name, "v1.0.0 - Author", box clear (the player cleared it) |
| Damaged | red, "Damaged - details in data\error.log", box disabled; the add-on is not loaded |

An add-on that is on still shows its rows only while its plugin is in the loaded save, and
while every add-on in `requires` is working too. Otherwise its rows are simply not shown and
the vanilla rows stay as they are; the row in Settings does not change.

Why an add-on is damaged is written to `data\error.log`: a broken `addon.json`, a missing
field, the folder name is not the id, the tracker is too old, a table is not UTF-8 or lacks a
column, a required add-on is not installed, a row the tracker can not read.

## 11. Translations

Language packs can reuse a vanilla translation when a replacement keeps the same name
and identifiers. Supply translations for new names. Keep the **same `id` and folder**,
keys, Editor IDs and plugin names. Translate the display names and credit the translator.
Players install one language at a time. Name the archive `STE - <Name>_<language>.zip`,
for example `STE - Bruma_PL.zip`.

The quickest way to get the translated names: run the same scripts (section 12) in xEdit
with the game in that language, and take the `Name` column from there.

## 12. Making the tables with xEdit

The `scripts\` folder has xEdit scripts that write the tables for you. Copy them into
`Edit Scripts\` next to `SSEEdit.exe`.

**Running a script**

1. Load your mod and its masters in xEdit in the same order as in the game.
2. Open the script (right click - Apply Script - pick it - Edit) and write your plugin into
   the constant at the top: `ADDON = 'NorthernShores.esp';`. Leave `ADDON = ''` to export
   matching records from your selection without filtering by plugin.
3. Select the whole tree (Ctrl+A) or only your plugin, right click - Apply Script.
4. Find the exported files next to `SSEEdit.exe`. The Messages tab shows the row counts.

For a reproducible export, load only the plugins you want to account for. The
`ADDON` filter selects records the plugin adds or overrides. Some fields, including
quest stages and map marker flags, come from the winning override. Check the
`WinningFile` column in the corresponding report if another plugin loads later.

| Script | Writes |
|---|---|
| `ExportAddonQuests.pas` | `quests_tracker.csv`, `quests_info.csv` |
| `ExportAddonLocations.pas` | `locations_tracker.csv`, `locations_info.csv` |
| `ExportAddonMapMarkers.pas` | `map_markers.csv`, `map_markers_info.csv` |
| `ExportAddonSpells.pas` | `spells_tracker.csv`, `spells_info.csv` |
| `ExportAddonShouts.pas` | `shouts_tracker.csv`, `shouts_info.csv` |
| `ExportAddonEnchantments.pas` | `enchanting_tracker.csv`, `enchanting_info.csv` |
| `ExportAddonIngredients.pas` | `ingredients_tracker.csv`, `ingredients_info.csv` |
| `ExportAddonPerks.pas` | `perks_tracker.csv`, `perks_info.csv` |
| `ExportAddonBooks.pas` | `books_tracker.csv`, `books_info.csv` |
| `ExportAddonCollectibles.pas` | `collectibles_tracker.csv`, `collectibles_info.csv` |
| `ExportAddonHouses.pas` | `collectibles_houses.csv`, `houses_info.csv` |
| `ExportAddonStatsForms.pas` | `stats_forms.csv`, `stats_forms_info.csv` |

`ExportAddonHouses.pas` needs one more constant: a word from the Editor ID or the name of
each home cell, `HOUSES = 'northcliff~seaview';`. It exports the cell, its containers and
mannequins.

**What you get**

- Treat the exported files as drafts. Compare the headers and keys with section 4.
  Fill in `Block` for every new row and `Tab` and `Section` for new quests.
  Write [rules](templates/rules.csv) and [removals](templates/remove.csv) by hand.
- For books and collectibles, include placed references (`REFR`) in your selection
  to populate `PersistentRefs`. With `ADDON` set, the export includes references
  that the selected plugin adds or overrides.
- The collectibles script exports `ARMO`, `MISC` and `WEAP` records.
  Keep the items you want to track. Each starts as `ANY` with `Required` set to `1`.
  Group variants and set quantities by hand.
- The statistics script exports `WEAP`, `SHOU`, `SPEL` and `SCRL`. For spells it
  checks the start of the half-cost perk's Editor ID for a school name. If that
  fails, or for scrolls, it checks the first effect's magic skill. Unknown schools
  stay blank. The report lists each effect as `skill:baseCost:magnitude:duration:area`.
- For locations, run both the location and map marker scripts with the same plugin
  selection. Review `Verdict` in `locations_info.csv` before grouping markers. Keep
  blank `CanTravelTo` values in `map_markers.csv` (section 8).
- Each script writes its own table and a separate `*_info.csv` report. Both use `;`
  between columns and `~` between list entries. Back up any edits before running the
  same script again.
- Exports can include NPC abilities, scene quests and other technical records. Keep
  only the entries you want players to track.
- Rows of records your plugin overrides (for example vanilla spells) are exported too: keep
  them only if you replace that vanilla row (section 6).
- Quests: `Category` is `flag` when the quest has a stage that completes it. Otherwise it is
  empty: decide yourself, with the stages in `quests_info.csv` (`CompleteStages`,
  `ShutdownStages`, `AllStages`).
- The `*_info.csv` files are for you, not for the tracker. Their column `Overrides` lists
  every plugin that changes the record, in load order.

**Names and encoding**

- Names come from the strings xEdit loads, so in the language of your game. Make
  the add-on in English and check the names before you copy them.
- Check accented letters and other non-English characters before saving. If letters
  have already turned into question marks, recover the names from xEdit first. Save
  the finished tables as UTF-8 without BOM (section 2).

## 13. Templates and the example add-on

- [`vanilla_tables/`](vanilla_tables/) contains reference rows and a guide to their
  columns. These files have their own terms (section 14).
- [`templates/`](templates/) contains [`addon.json`](templates/addon.json) and 14 CSV
  files with headers only. Copy the manifest and the tables you need into
  `addons/<id>/`. Replace the Northern Shores details with your own (section 3).
  Make sure the folder name matches `id`.
- [`example/addons/ste-test/`](example/addons/ste-test/) uses all 14 tables for a
  fictional plugin (`STETest.esp`). It stays inactive without that plugin in the save.
  The [example readme](example/addons/ste-test/readme.txt) lists the changes in each
  category and explains how the outcome of `testQuests1` affects two collectibles.

## 14. License

[CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) with an additional permission;
`vanilla_tables\` has its own terms - see [LICENSE](LICENSE):

- **Add-ons:** making, using and sharing add-ons for Skyrim Tracker Extreme is free, with any
  part of this repository, including rows copied from `vanilla_tables\`, no attribution
  needed. Your add-on is yours.
- **Anything else, except `vanilla_tables\`** (other trackers, tools, formats, a copy of this
  kit): CC BY 4.0, credit "Skyrim Tracker Extreme Add-on Kit" with a link to this repository.
- **`vanilla_tables\`:** part of Skyrim Tracker Extreme, all rights reserved. Any use other
  than making add-ons needs the author's permission.
- Names, Editor IDs and FormIDs from Skyrim belong to Bethesda Softworks / ZeniMax Media.

## 15. Limits

- **Protected quests.** If the mod removes a quest or changes its saved outcome,
  replace the affected rules as described in [section 9](#9-protected-vanilla-content).
- **Ingredients with fewer than 4 effects.** An ingredient counts once all four effects
  are known on a single version. Leave out ingredients that cannot meet this condition.
- **One plugin per add-on** (section 3): the rows show only while that plugin is in the
  loaded save.
- **Record checks** (section 1). The tracker checks file structure but cannot verify that
  the IDs point to the records you intended. Test on saves made with the mod.
- **Translations** (section 11). New names need their own translations.

## 16. Thank you

Every add-on makes the tracker useful to more players. I am grateful to each author who takes
the time to make one.
