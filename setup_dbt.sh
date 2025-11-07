#!/bin/bash
set -e
LOG_FILE="schemaforge.$(date +%Y-%m-%d-%H-%M-%S).log"
log_and_echo() { echo "$1" | tee -a "$LOG_FILE"; }
{ echo "=== SchemaForge DBT Setup Log ==="; echo "Started at: $(date)"; echo "Dataset: EHR_Data"; echo "==============================="; echo; } > "$LOG_FILE"
log_and_echo "🔧 Setting up DBT local development environment..."
if ! command -v uv &> /dev/null; then log_and_echo "❌ Error: uv is not installed. Please install it first."; exit 1; fi
log_and_echo "🔄 Converting dataset to CSV format..."; uv run convert.py 2>&1 | tee -a "$LOG_FILE"
log_and_echo "🎯 Initializing DBT project..."; export DBT_PROFILES_DIR=$(pwd); export dbt='uvx --with dbt-core,dbt-duckdb dbt'
log_and_echo "📦 Installing DBT dependencies..."; $dbt deps 2>&1 | tee -a "$LOG_FILE"
log_and_echo "🔗 Testing DBT connection..."; $dbt debug 2>&1 | tee -a "$LOG_FILE"
log_and_echo "🌱 Loading seeds into database..."; $dbt seed 2>&1 | tee -a "$LOG_FILE"
log_and_echo "🏗️ Running DBT models..."; $dbt run 2>&1 | tee -a "$LOG_FILE"
log_and_echo "🧪 Running DBT tests..."; $dbt test 2>&1 | tee -a "$LOG_FILE"
log_and_echo "📖 Generating DBT documentation..."; $dbt docs generate 2>&1 | tee -a "$LOG_FILE"
{ echo; echo "==============================="; echo "Completed at: $(date)"; echo "==============================="; } >> "$LOG_FILE"
log_and_echo "🎉 DBT local development setup complete!"
log_and_echo "📁 Project structure created with EHR_Data.duckdb database"
log_and_echo "🚀 Run 'dbt docs serve' to view documentation"
log_and_echo "📝 Full log saved to: $LOG_FILE"