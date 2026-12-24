# Resource inventory and tag compliance tool

Lists EC2 instances and S3 buckets (read-only), checks that each has the required tags, and writes a CSV report plus an optional SQLite snapshot.

## Run it

    cd app
    python -m src.main --regions ap-southeast-2
    python -m src.main --help

Run it from this folder: the imports (`from src...`) only resolve here. AWS credentials come from the environment, never from the code.

## Exit codes

| Code | Meaning |
|---|---|
| 0 | finished, nothing wrong |
| 1 | non-compliant resources found (only with `--fail-on-noncompliant`) |
| 2 | could not talk to AWS (credentials or permissions) |

## Tests

    cd app && python -m pytest -q

18 tests. The pipeline runs them on every push.

## How the code is organised

- `src/main.py`: reads the options and calls the others in order, then returns the exit code.
- `src/inventory.py`: asks AWS (read-only) for EC2 instances and S3 buckets.
- `src/compliance.py`: checks each resource for the required tags and marks it compliant or not.
- `src/export.py`: writes the results to a CSV file and, optionally, an SQLite snapshot. Free-text values are prefixed with a quote so spreadsheets cannot run them as formulas (CSV injection).
- `src/summary.py`: counts the results and formats a short summary for the terminal.

Data flows in that order: inventory, compliance, export, summary.

