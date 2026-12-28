# ErogameScape source map

Use these pages as the source of truth for the public SQL interface and schema.

- SQL form
  https://erogamescape.org/~ap2/ero/toukei_kaiseki/sql_for_erogamer_form.php
- SQL documentation and examples
  https://erogamescape.org/~ap2/ero/toukei_kaiseki/sql_for_erogamer_index.php
- Public table list
  https://erogamescape.org/~ap2/ero/toukei_kaiseki/sql_for_erogamer_tablelist.php
- Official ER diagram PDF
  https://erogamescape.org/~ap2/ero/toukei_kaiseki/sql_doc/A5_ER.pdf
- A5:ER source file
  https://erogamescape.org/~ap2/ero/toukei_kaiseki/sql_doc/erogamescape_20140102.a5er

Local copies of the ER PDF and A5:ER source are included under `assets/` for offline inspection.

The public table list describes `gamelist.sellday` as the release date, with `2050-01-01` used when the release date is undecided. It describes `gamelist.brandname` as a foreign key to `brandlist.id`, `gamelist.count2` as the number of score records, `gamelist.erogame` as the adult-game flag, and `gamelist.okazu` as a separate boolean field.

The official ER diagram and A5:ER file are older snapshots. Use them to understand relationships, then verify a field or table against a live query when a current behavior matters.
