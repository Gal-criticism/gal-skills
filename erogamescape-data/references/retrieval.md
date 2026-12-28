# Retrieval workflow

## Preferred path

Run `scripts/build_monthly_sql.py` to create a dated SQL file. Then run `scripts/fetch_egs.py` with that file.

```powershell
python scripts/build_monthly_sql.py --month 2026-08 --output work/egs-2026-08.sql
python scripts/fetch_egs.py --sql work/egs-2026-08.sql --output-dir outputs
```

The fetch script uses a fresh Playwright browser. It defaults to headless Chrome and writes a UTF-8 CSV with a BOM for spreadsheet compatibility. It preserves the columns from the SQL aliases and checks the result before writing it.

Use `--headed` when the site presents a Cloudflare challenge and a user can complete the page in a normal browser. The script does not solve CAPTCHAs or bypass challenges. If a challenge remains, keep the SQL and report the incomplete retrieval.

## Verification checklist

- The result table has the expected header.
- Every row has the expected number of columns.
- Every release date belongs to the requested month when the query is monthly.
- Every EGS game URL contains a unique numeric game ID.
- The selected boolean predicate is visible in the SQL and is checked against the output.
- External-site columns are empty when the query intentionally does not visit those sites.
- Unknown `okazu` values are separated for review when the task claims to exclude nukige.

## Data boundary

The SQL form returns EGS data. It does not validate release dates against VNDB, 2DFan, official sites, or stores. Do not silently fill those columns from another site.
