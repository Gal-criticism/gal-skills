---
name: erogamescape-data
description: "Query and organize ErogameScape data through its public SQL form. Use this skill for database schema questions, ER relationships, reusable SQL, monthly release collection, creator and review analysis, and validated CSV exports."
---

# ErogameScape data

Use this skill when the task concerns ErogameScape, the EGS SQL form, the 批評空間 database, its tables and fields, or repeatable collection of game information.

## Choose the route

- For database structure, read `references/schema.md` and `references/er-diagram.md`.
- For a new SQL request, read `references/sql-recipes.md` and inspect `queries/monthly-releases.sql` when a release query is a useful starting point.
- For automated collection, use `scripts/fetch_egs.py`. Read `references/retrieval.md` first.
- For a selected month, generate a dated SQL file with `scripts/build_monthly_sql.py`.
- For an existing result file, use `scripts/validate_egs_csv.py` before analysis.

## Working rules

1. Treat the official EGS table list and ER files as the schema references. Link to the official source URLs in the result when schema facts matter.
2. Use `gamelist.id` as the stable game identifier. Preserve it through every export, usually as an EGS verification URL.
3. Distinguish `gamelist.sellday`, `gamelist.erogame`, and `gamelist.okazu`. `sellday` is the EGS release field. `erogame` describes the adult-game partition. `okazu` is a boolean classifier that can be NULL.
4. State the filter semantics. `g.okazu IS NOT TRUE` keeps `false` and NULL. `g.okazu IS FALSE` keeps only explicitly false rows. A NULL value is unresolved and must not be described as a confirmed non-nukige classification.
5. Treat `2050-01-01` as an EGS placeholder for an unfixed release date when it occurs in `gamelist.sellday`.
6. Keep cross-site fields empty or mark them unverified unless the user explicitly asks for another source and that source is actually checked.
7. Validate the result before delivery. Check the header, row count, date range, game IDs, duplicate IDs, and the applied `okazu` predicate.
8. Cloudflare behavior can vary. Start with the direct headless Playwright script. If a challenge page appears, report the challenge and switch to a user-operated browser session or stop. Do not add stealth plugins, CAPTCHA solving, or challenge-bypass code.

## Deliverables

For a data collection request, provide the SQL used, the retrieval method, the number of rows and distinct titles, the meaning of unresolved fields, and a CSV or other requested file. Keep query code and output data separate.

For schema questions, use the focused schema and ER references first. Consult the official full table list when a table is outside the core game, brand, creator, review, tag, POV, platform, attribute, or group relationships.
