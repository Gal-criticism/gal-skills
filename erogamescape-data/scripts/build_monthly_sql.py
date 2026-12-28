"""Create a dated SQL file from the EGS monthly release template."""
from argparse import ArgumentParser
from calendar import monthrange
from datetime import date
from pathlib import Path

BASE = Path(__file__).resolve().parents[1]
TEMPLATE = BASE / "queries" / "monthly-releases.sql"

parser = ArgumentParser()
parser.add_argument("--month", required=True, help="YYYY-MM")
parser.add_argument("--output", type=Path)
args = parser.parse_args()

try:
    first = date.fromisoformat(args.month + "-01")
except ValueError as exc:
    raise SystemExit("--month must use YYYY-MM") from exc

last = first.replace(day=monthrange(first.year, first.month)[1])
text = TEMPLATE.read_text(encoding="utf-8")
text = text.replace("{{START_DATE}}", first.isoformat()).replace("{{END_DATE}}", last.isoformat())
target = args.output or Path.cwd() / f"EGS_{args.month}.sql"
target.parent.mkdir(parents=True, exist_ok=True)
target.write_text(text, encoding="utf-8")
print(target.resolve())
