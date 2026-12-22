"""Build the SQLite database, run the five KPI reports, and verify totals."""
from pathlib import Path
import sqlite3

BASE_DIR = Path(__file__).resolve().parent
DB_PATH = BASE_DIR / "retail_kpi.db"
SCHEMA_PATH = BASE_DIR / "schema.sql"
QUERIES_PATH = BASE_DIR / "queries.sql"
REPORT_PATH = BASE_DIR / "report.md"
LOG_PATH = BASE_DIR / "test_output.txt"


def markdown_table(columns, rows):
    if not rows:
        return "_No rows returned._"
    header = "| " + " | ".join(columns) + " |"
    divider = "| " + " | ".join(["---"] * len(columns)) + " |"
    body = ["| " + " | ".join(str(value) for value in row) + " |" for row in rows]
    return "\n".join([header, divider, *body])


def read_sql_statements(path):
    """Read complete SQL statements while ignoring blank/comment-only lines."""
    statements, buffer = [], ""
    for line in path.read_text(encoding="utf-8").splitlines():
        stripped = line.strip()
        if not stripped or stripped.startswith("--"):
            continue
        buffer += line + "\n"
        if sqlite3.complete_statement(buffer):
            if buffer.strip():
                statements.append(buffer.strip())
            buffer = ""
    if buffer.strip():
        raise ValueError(f"Incomplete SQL statement in {path.name}: {buffer}")
    return statements


def main():
    if DB_PATH.exists():
        DB_PATH.unlink()

    connection = sqlite3.connect(DB_PATH)
    connection.execute("PRAGMA foreign_keys = ON")
    connection.executescript(SCHEMA_PATH.read_text(encoding="utf-8"))

    statements = read_sql_statements(QUERIES_PATH)
    if len(statements) != 6:
        raise RuntimeError(f"Expected 5 reports + 1 reconciliation query; found {len(statements)}")

    report_titles = [
        "1. Category performance",
        "2. Product performance (includes unsold products)",
        "3. Region performance (missing region shown as Unknown)",
        "4. Monthly sales trend",
        "5. Customer performance",
    ]
    report_parts = [
        "# Retail KPI Query Collection — Results",
        "\n## Dataset overview",
        "- Categories: 3 (Furniture, Office Supplies, Technology)",
        "- Products: 6 (including one intentionally unsold product)",
        "- Sales records: 15 fictional transactions",
        "- Currency: integer Indian rupees (INR)",
        "- Dates: ISO format (`YYYY-MM-DD`)",
        "- Missing region: one transaction; reported as `Unknown`.",
    ]
    log_parts = ["RETAIL KPI QUERY COLLECTION — TEST OUTPUT", ""]

    for index, title in enumerate(report_titles):
        cursor = connection.execute(statements[index])
        columns = [item[0] for item in cursor.description]
        rows = cursor.fetchall()
        report_parts.extend([f"\n## {title}", markdown_table(columns, rows)])
        log_parts.extend([title, markdown_table(columns, rows), ""])

    check_cursor = connection.execute(statements[5])
    check_columns = [item[0] for item in check_cursor.description]
    check_rows = check_cursor.fetchall()
    raw_total, category_total, product_total = check_rows[0]
    passed = raw_total == category_total == product_total
    check_status = "PASS" if passed else "FAIL"
    report_parts.extend([
        "\n## 6. Reconciliation check",
        markdown_table(check_columns, check_rows),
        f"\n**Reconciliation status: {check_status}.** Category and product report totals are checked against the raw sales total.",
        "\n## Key observations",
        "- The product report retains the unsold product and shows zero revenue and zero units.",
        "- The region report groups the missing region under `Unknown` rather than dropping that sale.",
        "- Revenue is calculated as `quantity × unit_price_rupees`.",
        "- Category and product totals reconcile to the raw sales total.",
    ])
    log_parts.extend([
        "6. RECONCILIATION CHECK",
        markdown_table(check_columns, check_rows),
        f"Reconciliation status: {check_status}",
        "",
    ])

    report_text = "\n".join(report_parts) + "\n"
    log_text = "\n".join(log_parts) + "\n"
    REPORT_PATH.write_text(report_text, encoding="utf-8")
    LOG_PATH.write_text(log_text, encoding="utf-8")
    connection.close()

    print(log_text)
    print(f"Database created: {DB_PATH.name}")
    print(f"Report created: {REPORT_PATH.name}")
    print(f"Verification log created: {LOG_PATH.name}")
    if not passed:
        raise SystemExit("Reconciliation failed")


if __name__ == "__main__":
    main()
