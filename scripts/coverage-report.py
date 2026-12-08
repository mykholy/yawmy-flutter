"""Produce deterministic line-coverage evidence from Flutter LCOV."""
import argparse
import json
from pathlib import Path

def summarize(text):
    files = {}
    source = None
    for line in text.splitlines():
        if line.startswith("SF:"):
            source = line[3:]
            files.setdefault(source, {})
        elif line.startswith("DA:") and source is not None:
            number, hits, *_ = line[3:].split(",")
            lines = files[source]
            lines[int(number)] = lines.get(int(number), 0) + int(hits)
        elif line == "end_of_record":
            source = None
    if not files or not any(files.values()):
        raise ValueError("LCOV contains no executable lines")
    rows = []
    for path, lines in sorted(files.items()):
        total = len(lines)
        covered = sum(hits > 0 for hits in lines.values())
        if total:
            rows.append({"file": path, "covered": covered, "total": total, "percent": round(100 * covered / total, 2)})
    total = sum(row["total"] for row in rows)
    covered = sum(row["covered"] for row in rows)
    return {"covered": covered, "total": total, "percent": round(100 * covered / total, 2), "files": rows}

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("lcov", type=Path)
    parser.add_argument("--json", type=Path, required=True)
    parser.add_argument("--markdown", type=Path, required=True)
    parser.add_argument("--minimum", type=float)
    args = parser.parse_args()
    result = summarize(args.lcov.read_text())
    args.json.write_text(json.dumps(result, indent=2) + "\n")
    with args.markdown.open("a") as out:
        out.write(f"## Dart line coverage: {result['percent']:.2f}%\n\n")
        out.write(f"{result['covered']} / {result['total']} instrumented executable lines. Uninstrumented files are not counted.\n\n")
        out.write("| File | Covered | Total | Coverage |\n|---|---:|---:|---:|\n")
        for row in result["files"]:
            out.write(f"| `{row['file']}` | {row['covered']} | {row['total']} | {row['percent']:.2f}% |\n")
    if args.minimum is not None and result["percent"] < args.minimum:
        raise SystemExit(f"Coverage {result['percent']}% below {args.minimum}%")

if __name__ == "__main__":
    main()
