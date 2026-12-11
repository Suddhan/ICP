#!/bin/bash
# Merge the coverage databases written by run_regression.sh and write a report.
# Usage: ./coverage_merge.sh      (run "source sourceme" first)
# Output: cov/merged.ucdb and cov/coverage_report.txt
cd "$(dirname "$0")" || exit 1
if ! ls cov/*_seed*.ucdb > /dev/null 2>&1; then
    echo "No coverage databases found in cov/ - run ./run_regression.sh first"
    exit 1
fi
vcover merge -out cov/merged.ucdb cov/*_seed*.ucdb || exit 1
vcover report -details -output cov/coverage_report.txt cov/merged.ucdb || exit 1
echo "Merged database: cov/merged.ucdb"
echo "Report:          cov/coverage_report.txt"
