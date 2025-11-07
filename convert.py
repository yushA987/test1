# /// script
# requires-python = '>=3.12'
# dependencies = ['pandas', 'openpyxl', 'duckdb']
# ///
import pandas as pd, os, re
dataset_file = 'dataset-EHR Data'
sanitized_name = re.sub(r'_{2,}', '_', re.sub(r'^[0-9]+', r'data_\g<0>', re.sub(r'[^a-zA-Z0-9_]', '_', dataset_file.replace('dataset-', '').replace('.xlsx', '').replace('.csv', '')))).strip('_')
output_csv = f'seeds/{sanitized_name}.csv'
print(f'Converting {dataset_file} to {output_csv}...')
os.makedirs('seeds', exist_ok=True)
df = pd.read_csv(dataset_file) if dataset_file.lower().endswith('.csv') else pd.read_excel(dataset_file) if dataset_file.lower().endswith(('.xlsx', '.xls')) else (_ for _ in ()).throw(ValueError(f'Unsupported file format: {dataset_file}'))
df.to_csv(output_csv, index=False)
print(f'✅ Dataset converted and saved to {output_csv}')
print(f'📊 Dataset shape: {df.shape[0]} rows, {df.shape[1]} columns')