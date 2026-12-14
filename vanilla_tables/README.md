# Skyrim Tracker Extreme - vanilla tables

These are the 13 vanilla tables built into Skyrim Tracker Extreme 2.2.0. They cover
Skyrim Special Edition, its DLCs and the supported Anniversary Edition content.

**These tables are not covered by CC BY 4.0.** They are part of Skyrim Tracker Extreme,
all rights reserved. You may use them freely to make, use and share add-ons for the tracker,
including copying their rows into add-ons; any other use needs the author's permission.
See [LICENSE](../LICENSE).

When you make an add-on, use these tables to:

- **Look up keys** for `After`, `remove.csv` and rule targets. Check that the key of a new row is unique.
- **Copy a row you replace** and keep its key. Change only the fields affected by the mod.
  See [Replacing and removing vanilla rows](../README.md#6-replacing-and-removing-vanilla-rows).
- **Find block and section names** so your rows appear alongside the vanilla entries.

For your own add-on, use the [add-on headers](../README.md#4-tables). Each of the nine
`*_tracker.csv` files needs an extra `After` column. Leave its value empty for default
placement. The four supporting tables use the same headers as the vanilla files.

## Files

Save CSV files as **UTF-8 without BOM**. Separate columns with `;` and list entries
within a cell with `~`. Keep leading zeros in IDs and preserve empty fields. Enclose
fields containing a semicolon, a double quote or a line break in double quotes.
Double each quote inside a quoted field.

A single key can contain `|`. For example, *Fetch me that Book!* has two `EditorIDs`
(`MGR20~MGR20B`) and one `Key` (`MGR20|MGR20B`). Copy the whole key when referring to
this row. Renaming or moving the row does not require a new key.

- Quests, locations, books and collectibles use the explicit `Key` column.
- Spells, shouts, enchanting, ingredients and perks use `EditorID`.
- Rules use `RuleID`. Statistics records use the pair `Plugin` and `LocalID`.

| File | Columns |
|---|---|
| [`quests_tracker.csv`](quests_tracker.csv) | `Tab;Section;Block;SubBlock;Name;EditorIDs;Key;NoCount;FormIDCandidates;OverrideMap;StageComplete;StageFailed;Category;ContentPlugin;Tags` |
| [`locations_tracker.csv`](locations_tracker.csv) | `Block;SubBlock;Name;Tags;MarkerFormIDs;Key` |
| [`spells_tracker.csv`](spells_tracker.csv) | `Block;SubBlock;Name;Tags;Plugin;LocalID;EditorID` |
| [`shouts_tracker.csv`](shouts_tracker.csv) | `Block;Name;Tags;Plugin;LocalID;EditorID` |
| [`enchanting_tracker.csv`](enchanting_tracker.csv) | `Block;Name;Tags;Plugin;LocalID;EditorID` |
| [`ingredients_tracker.csv`](ingredients_tracker.csv) | `Block;Name;Tags;Plugin;LocalID;EditorID;AltCandidates;ContentPlugin` |
| [`perks_tracker.csv`](perks_tracker.csv) | `Block;SubBlock;Name;Tags;Plugin;LocalID;EditorID;Source` |
| [`books_tracker.csv`](books_tracker.csv) | `Block;SubBlock;Name;Tags;BaseKeys;BaseEditorIDs;Key;PersistentRefs` |
| [`collectibles_tracker.csv`](collectibles_tracker.csv) | `Block;Name;Tags;Mode;Required;BaseKeys;BaseEditorIDs;Key;PersistentRefs` |
| [`collectibles_houses.csv`](collectibles_houses.csv) | `Kind;House;Plugin;LocalID` |
| [`map_markers.csv`](map_markers.csv) | `FormID;Plugin;MarkerName;CanTravelTo` |
| [`stats_forms.csv`](stats_forms.csv) | `Signature;Plugin;LocalID;EditorID;Name;School` |
| [`rules.csv`](rules.csv) | `RuleID;TypeFB;PluginFB;EditorIDFB;LocalIDFB;KeyFB;ConditionFB;StageFB;TypeRL;KeyRL;StatusRL;CountRL` |

**Books and collectibles.** `BaseKeys` lists the game records that can satisfy a row,
each written as `Plugin:LocalID`. List the corresponding `BaseEditorIDs` in the same
order. `PersistentRefs` can identify specific placed references. Keep the row's `Key`
when adding another version of an item.

For collectibles, set `Mode` to `ANY` for interchangeable versions, `ALL` for every
distinct item in a set or `COUNT` for a total quantity. Use a positive integer in
`Required`. Any one of Miraak's masks qualifies, while the Kagrumez Resonance Gems
use `COUNT` with `Required` set to `5`. Books have a separate counter and do not
contribute to overall completion.

**Storage.** Both categories use `collectibles_houses.csv`. Its 2,137 entries cover
18 homes. `House` groups the entries by home. `Kind` tells you what `Plugin` and
`LocalID` identify. A `CELL` covers items placed in the room. Each `CONTAINER` or
`MANNEQUIN` needs its own reference. Carrying an item or reading a book does not
count as storing it.

**Statistics.** In `stats_forms.csv`, `Signature` identifies a weapon (`WEAP`),
shout (`SHOU`), spell (`SPEL`) or scroll (`SCRL`). `Name` supplies the display name.
`School` groups casts by school of magic. Leave it empty when no school applies.

## Quests: how a quest counts (`Category`)

- **flag** - the tracker reads the completion and failure flags in the save.
- **override** - the tracker can also confirm completion when the highest stage reached
  meets or exceeds the threshold in `OverrideMap`. A failure flag takes precedence
  for that candidate.
- **handle** - the player ticks the quest by hand with Mark. Use this for quests
  without reliable completion data in the save.

`EditorIDs` lists the IDs shown in the interface. For automatic tracking, give each
candidate in `FormIDCandidates` as `Plugin:LocalID=EditorID`. For example, *The Pale Lady*
uses `Skyrim.esm:0CF915=dunFrostmereCryptQST`. Its `OverrideMap` value,
`dunFrostmereCryptQST:100`, sets the threshold at stage 100.

`StageComplete` and `StageFailed` label stages in **Save Details (F7)**. They do not
determine quest status. Both are empty for *The Pale Lady* even though it has a
threshold. Use `NoCount=1` for a duplicate entry that counts within its block but
stays out of the quest total.

## Grouping and plugins

- `Tab` and `Section` place quests in the interface. `Block` groups rows and
  `SubBlock` adds a nested group. Leave it empty when there is no subgroup.
  Vanilla rows appear in table order.
- `Plugin` and `LocalID` identify the original record. Use its hexadecimal local ID
  without the load order prefix. Each shout row represents one Word of Power.
  For enchanting, use the base enchantment.
- `ContentPlugin` identifies the plugin that supplies a quest or ingredient when it
  differs from the plugin that owns the record. Entries for missing content are
  hidden and do not count.
- `AltCandidates` lists equivalent ingredients as `Plugin:LocalID=EditorID`. All
  versions must have the same four effects in the same order. The player must learn
  all four on one version. Progress from different versions cannot be combined.
- `Source` in perks identifies a perk record (`PERK`) or a learned ability (`SPEL`).
  Each rank has its own row. Quest source labels belong in `Tags`.

## Tags

- `Optional` - the entry joins the count once completed or obtained.
- `Alternative` - the entry starts on an alternative path. Rules can change its
  status and whether it counts.
- `AE`, `Dawnguard`, `Dragonborn`, `Hearthfire`, `Necromantic Grimoire` and
  `Rare Curios` label the source of an entry. For example, *The Reaper* has the
  `Dawnguard` tag. Separate multiple tags with `~`, as in `Optional~AE`.

**Rules.** Each row in `rules.csv` defines one action. Give it a unique `RuleID`
using only ASCII letters, digits, underscores and hyphens. The add-on loader
ignores case when checking for duplicates within a table.

- `TypeFB`, `PluginFB` and `LocalIDFB` identify the source category and record.
  `EditorIDFB` describes the record. `KeyFB` can link it to a tracked row.
- `ConditionFB` accepts `done`, `not_done`, `failed` or `stage`. Only quests support
  the last two. Fill in `StageFB` only for `stage`. The highest reached stage must
  match exactly. For example, `bittercup_40` matches stage 40 and stops matching at 41.
- `TypeRL` identifies the target category. `KeyRL` lists target row keys separated
  by `~`. `StatusRL` sets the status to `normal`, `alternative`, `done` or `failed`
  (quests only). `CountRL` controls counting with `keep`, `include` or `exclude`.

## Locations

A location counts when any marker in `MarkerFormIDs` confirms discovery. Separate
markers with `~`. For example, *Reachwind Eyrie* has two markers,
`Skyrim.esm:000B23A3~Skyrim.esm:000F5FDE`, and one stable key, `Skyrim.esm:0B23A3`.

A visible icon alone does not confirm discovery. The marker must allow fast travel.
When the save has no marker override, the tracker looks up `Plugin` and `FormID`
in `map_markers.csv`. `MarkerName` is for reference. Only `CanTravelTo=1` confirms
discovery. Keep rows with a blank value or `0` for undiscovered markers. A missing
row can leave the result unknown. Unreadable save data stays unknown.

**Fort Dawnguard** has two markers. The main marker (`Dawnguard.esm:013F21`) starts
disabled even though xEdit exports `CanTravelTo=1`. The vanilla table deliberately
uses `0` for that marker to avoid reporting the fort as discovered too early.
Preserve this correction when comparing the table with a fresh export.

**Military Camps** use `Imperial Legion` and `Stormcloaks` as subgroups. The rules
check which version of *The Jagged Crown* the player completed (`CW02A` or `CW02B`).
Until then, both sides' camps are Alternative and count as undiscovered. Afterwards,
the player's own camps remain Alternative and leave the count. The eight opposing
camps count towards completion.
