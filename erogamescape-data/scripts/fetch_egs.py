"""Execute a read-only EGS SELECT through Playwright and export the result."""
from argparse import ArgumentParser
import csv
import re
from pathlib import Path
from playwright.sync_api import TimeoutError, sync_playwright

URL = "https://erogamescape.org/~ap2/ero/toukei_kaiseki/sql_for_erogamer_form.php"

def expected_headers(sql):
    return re.findall(r'\bAS\s+"([^"]+)"', sql, flags=re.I)

def read_result(page, expected):
    candidates = []
    for table in page.locator("table").all():
        rows = table.evaluate("(t) => Array.from(t.rows, r => Array.from(r.cells, c => c.innerText.trim()))")
        if rows:
            candidates.append(rows)
    if expected:
        for rows in candidates:
            if rows[0] == expected:
                return rows
    if candidates:
        return candidates[-1]
    raise TimeoutError("No result table")

parser = ArgumentParser()
parser.add_argument("--sql", type=Path, required=True)
parser.add_argument("--output-dir", type=Path, default=Path("outputs"))
parser.add_argument("--headed", action="store_true", help="Use a visible browser when manual challenge handling is needed")
parser.add_argument("--timeout", type=int, default=30000)
args = parser.parse_args()
sql = args.sql.read_text(encoding="utf-8-sig").strip()
headers = expected_headers(sql)

with sync_playwright() as p:
    browser = p.chromium.launch(channel="chrome", headless=not args.headed)
    page = browser.new_page()
    challenged = []

    def observe(response):
        if response.request.is_navigation_request() and response.frame == page.main_frame:
            if response.headers.get("cf-mitigated") == "challenge":
                challenged.append(response.url)
            print(response.request.method, response.status, response.url)

    page.on("response", observe)
    try:
        page.goto(URL, wait_until="domcontentloaded", timeout=args.timeout)
        if challenged:
            if not args.headed:
                raise RuntimeError("Cloudflare challenge page returned. Use --headed for a user-operated session.")
            print("Complete the challenge in the visible browser, then press Enter here.")
            input()
            challenged.clear()
        box = page.get_by_role("textbox")
        box.wait_for(state="visible", timeout=args.timeout)
        box.fill(sql)
        page.get_by_role("button", name="実行", exact=True).click(timeout=args.timeout)
        if challenged:
            if not args.headed:
                raise RuntimeError("Cloudflare challenge page returned after submission. Use --headed for a user-operated session.")
            print("Complete the challenge in the visible browser, then press Enter here.")
            input()
            challenged.clear()
        page.wait_for_load_state("domcontentloaded", timeout=args.timeout)
        rows = read_result(page, headers)
        if headers and rows[0] != headers:
            raise ValueError("Result header differs from SQL aliases")
        if not rows or any(len(row) != len(rows[0]) for row in rows):
            raise ValueError("Result rows do not have a consistent column count")
        args.output_dir.mkdir(parents=True, exist_ok=True)
        output = args.output_dir / f"{args.sql.stem}.csv"
        with output.open("w", encoding="utf-8-sig", newline="") as stream:
            csv.writer(stream).writerows(rows)
        print(f"saved {output.resolve()} rows={len(rows)-1} columns={len(rows[0])}")
    except TimeoutError:
        print(page.locator("body").inner_text(timeout=3000)[:500])
        raise
    finally:
        browser.close()
