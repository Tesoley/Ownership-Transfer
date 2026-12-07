#!/usr/bin/env bash
# Використання: ./run.sh <reset|module1|module2|module3|history|story|psql>
set -euo pipefail
cd "$(dirname "$0")"
 
# run <файл> [ON_ERROR_STOP: 1 (типово) або 0]
run() {
  echo; echo ">>> $1"
  docker compose exec -T db psql -U postgres -d regdb \
    -v ON_ERROR_STOP="${2:-1}" -f "/sql/$1"
}
 
case "${1:-}" in
  reset)   # чиста база
    docker compose down -v
    docker compose up -d --wait ;;
  module1) # схема, дані, перевірки обмежень (03 навмисно дає помилки)
    run 01_schema.sql; run 02_insert.sql
    run 03_constraint_checks.sql 0; run 04_current_owner.sql ;;
  module2) # порядок з README_module_2 (після module1, без 03)
    for f in 04a_module_setup 04b_document_test_data 05_add_document \
             06_missing_documents 07_add_document_verification \
             08_add_person_verification 09_add_vehicle_verification \
             10_update_inheritance_details 10b_resume_application \
             11_create_inheritance; do
      run "$f.sql"; done
    run 12_transaction_rollback_test.sql 0 ;;   # містить навмисну помилку
  module3) # 13-16; 17 вручну у двох вкладках, потім ./run.sh history
    run 13_module_setup.sql; run 14_complete_application.sql
    run 15_rollback_test.sql 0                  # очікувана помилка ownership_pkey
    run 16_withdraw_application.sql
    echo; echo "Далі виконайте 17_concurrency.sql вручну у двох вкладках, потім: ./run.sh history" ;;
  module4) # модуль 4: потрібна чиста база після ./run.sh reset і module1 (без 03)
    run 21_claude_population.sql
    run 22_explain.sql
    run 23_index_testing.sql ;;
  history) run 18_ownership_history.sql ;;
  story)   # паралельний сценарій: чиста база + підготовка
    "$0" reset
    run 01_schema.sql; run 02_insert.sql
    run 04b_document_test_data.sql; run 13_module_setup.sql
    echo; echo "Готово. Відкрийте два термінали: ./run.sh psql  — і виконуйте 19 (А) та 20 (Б) по кроках." ;;
  psql)    # інтерактивна сесія
    docker compose exec db psql -U postgres -d regdb ;;
  *) echo "Використання: $0 {reset|module1|module2|module3|module4|history|story|psql}"; exit 1 ;;
esac