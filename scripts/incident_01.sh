#!/usr/bin/env bash
set -euo pipefail
# Запускайте только после S1-02. Сценарий меняет права локального файла.
if [ ! -f .env ]; then echo 'Сначала выберите вариант: python3 scripts/select_variant.py 1.1'; exit 2; fi
set -a; source .env; set +a
file="web/public/variants/${UNIT_CODE}/index.html"
if [ ! -f "$file" ]; then echo "Сначала создайте страницу по заданию S1-02: $file"; exit 2; fi
chmod 000 "$file"
echo "Инцидент активирован для /variants/${UNIT_CODE}/"
echo 'Проверьте HTTP-код и журналы. Не меняйте права других файлов.'
