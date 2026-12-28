# Focused ErogameScape schema

This is a task-focused guide for read-only queries through the public SQL form. The official table list remains the complete reference.

## Core game metadata

### `gamelist`

| Field | Meaning | Query use |
|---|---|---|
| `id` | Primary key | Stable EGS game ID |
| `gamename` | Game title | Display title |
| `furigana` | Reading | Japanese title search and sorting |
| `sellday` | Release date | Date windows and release calendars |
| `brandname` | Foreign key to `brandlist.id` | Brand join |
| `median`, `stdev`, `count2` | Cached score statistics | Ranking and heat indicators |
| `shoukai` | Official game URL | Source link |
| `model` | Platform or device string | Platform filtering |
| `erogame` | Adult-game flag | Adult and all-ages partition |
| `okazu` | Boolean classifier | Nukige-related filtering, with NULL possible |
| `genre` | Genre text | Coarse genre search |
| `tourokubi` | Registration date | Newly registered entries |

### `brandlist`

| Field | Meaning |
|---|---|
| `id` | Primary key |
| `brandname` | Brand name |
| `url` | Brand official URL |
| `kind` | `CORPORATION` or `CIRCLE` in the public description |
| `lost` | Whether the brand is dissolved |
| `median` | Cached median score for the brand's games |

The join is `gamelist.brandname = brandlist.id`.

## Creators and roles

### `createrlist`

Stores creator names and external profile fields. `id` is the creator key and `name` is the display name.

### `shokushu`

Associates a game and a creator.

| Field | Meaning |
|---|---|
| `game` | Foreign key to `gamelist.id` |
| `creater` | Foreign key to `createrlist.id` |
| `shubetu` | Role code |
| `shubetu_detail_name` | Role detail or voice character name |
| `shubetu_detail` | Main, sub, or other detail code |
| `sort_num` | Display ordering field |

The public table list documents role codes as `1` artist, `2` scenario, `3` music, `4` character design, `5` voice actor, `6` singer, and `7` other. For code `7`, use `shubetu_detail_name` to distinguish producer, director, and other labels. Real data can contain inconsistent punctuation and Japanese role text, so use tolerant regular expressions and preserve the raw name.

## Reviews and statistics

### `userreview`

Links a user to a game review and score. Important fields include `game`, `uid`, `tokuten`, `tourokubi`, `hitokoto`, `memo`, `play`, `giveup`, `possession`, `netabare`, and `okazu_tokuten`.

### `toukei_temp_table`

A daily generated summary. It contains `game_id`, `brand_id`, `gamename`, `brandname`, `sellday`, `median`, `average`, `stddev`, `count`, `allcount`, `coterie`, `erogame`, and `model`. Use it for broad rankings when the cached summary is sufficient. Use `userreview` when the task needs raw review semantics.

### `reviewpagelist` and `homepagelist`

`homepagelist` stores review-site metadata. `reviewpagelist` links a game to a review page and stores `tokuten`, `tourokubi`, `memo`, and `link`.

## Tags, POVs, attributes, platforms, and groups

- `taglist` stores tag names.
- `userreview_with_tag` links tags, users, and games.
- `povlist` stores POV definitions.
- `povgroups` links users, POVs, and games with an A/B/C rank.
- `attributelist` stores attributes such as genre and system tags.
- `attributegroupsboolean` links attributes to games. The public table list calls the linking table `attributegroupsboolean`.
- `platformlist` stores candidate operating systems.
- `support_platform` links users, games, and platforms with operation status.
- `gamegrouplist` stores game groups.
- `belong_to_gamegroup_list` links games to groups and includes `reservation_del`.

## Related game entries

The recurring release query uses `connection_between_lists_of_games` with `game_subject`, `kind`, and `reservation_del`. The public table list and ER snapshot have changed over time, so verify this table with a small live query before building a new relationship query.

Common `kind` values used by the release workflow are `fandisk`, `remake`, `transplant`, `bundling`, `sequel`, `apend`, and `spinoff`.

## Query semantics

- Use `IS TRUE`, `IS FALSE`, and `IS NOT TRUE` for nullable booleans.
- Use `LEFT JOIN` when missing brand or creator metadata should keep the game row.
- Use `string_agg(DISTINCT ...)` when a game can have several creators in a role.
- Keep link fields as text unless the page has an actual hyperlink cell. The EGS game URL can be built from `g.id`.
