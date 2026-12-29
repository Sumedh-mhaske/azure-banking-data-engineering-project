import json
from pyspark.sql.functions import *

storage_account = 'sfinanceprojectadlssa'

dbutils.widgets.text('batch_id', '')
dbutils.widgets.text('batch_info', '[]')
dbutils.widgets.text('container', 'landing')

batch_id = dbutils.widgets.get('batch_id')
batch_info = json.loads(dbutils.widgets.get('batch_info'))
container = dbutils.widgets.get('container')

source_root = (
    f'abfss://{container}@{storage_account}.dfs.core.windows.net/'
    f'banking/sql/{batch_id}'
)

for item in batch_info:

    table_name = item['table_name']
    expected_rows = int(item['copied_rows'] or 0)

    print(f"Processing table: {table_name}")
    print(f"Expected rows: {expected_rows}")

    if expected_rows == 0:
        print(f"Skipping {table_name}: No source rows")
        continue

    target = f"sfinanceprojectadbws.bronze.{table_name}"

    source_path = f"{source_root}/{table_name}"

    print("Source path:", source_path)
    print("Target table:", target)

    df = spark.read.parquet(source_path)

    print("Actual rows:", df.count())

    bronze_df = df.select(
        '*',
        lit(batch_id).alias('batch_id'),
        lit(item['load_mode']).alias('load_mode'),
        col('_metadata.file_path').alias('source'),
        current_timestamp().alias('ingestion_time')
    )

    bronze_df.write \
        .format('delta') \
        .mode('append') \
        .option('mergeSchema', 'true') \
        .saveAsTable(target)

    print(f"Successfully loaded: {target}")
