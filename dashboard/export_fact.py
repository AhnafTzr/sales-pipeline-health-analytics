from pathlib import Path
import duckdb

database_path = Path("warehouse/sales_pipeline.duckdb")
output_path = Path("dashboard/fct_sales_pipeline_health.csv")

if not database_path.exists():
    raise FileNotFoundError(f"Database not found: {database_path}")

con = duckdb.connect(str(database_path), read_only=True)

try:
    row_count = con.execute(
        "SELECT COUNT(*) FROM main.fct_sales_pipeline_health"
    ).fetchone()[0]

    con.execute("""
        COPY (
            SELECT *
            FROM main.fct_sales_pipeline_health
            ORDER BY opportunity_id
        )
        TO 'dashboard/fct_sales_pipeline_health.csv'
        (HEADER, DELIMITER ',')
    """)

    print(f"Export successful: {output_path}")
    print(f"Rows exported: {row_count}")

finally:
    con.close()