#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p dist

"${PANDOC:-pandoc}" --from=gfm --to=docx \
    --metadata title='Статистика оценок из CSV' \
    --metadata subtitle='Итоговый проект · отчёт о работе с языковой моделью' \
    --metadata lang=ru-RU \
    --output dist/grade-stats-report.docx \
    docs/report-front.md docs/requirements-v1.md docs/process-v1.1.md \
    docs/audit-decisions.md docs/report-contracts.md docs/journal.md \
    docs/defect-D01.md docs/results.md docs/acceptance.md
