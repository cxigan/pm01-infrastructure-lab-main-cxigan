# INC-03 · Отчёт о расследовании инцидента

Компания: TechStore  
Вариант: 1.1 / Магазин №1  
Код подразделения: TS-11  
Ветка: sprint-03/incident-03  
Codespace: psychic space waffle  
Дата расследования: 27.12.2026  
Начало расследования: 15:58:08 UTC  
Адрес стенда: http://127.0.0.1:8080  
Видимость порта: Private

Расследование выполнено самостоятельно с совмещением всех ролей на отдельном стенде.

Чистая копия хранится в `/home/codespace/INC-03-trusted`.

Идентификатор чистой версии зафиксирован 27.12.2026 в 15:52:55 UTC до начала исправлений.

Полный ID из commit.txt:

`5f75401fc9d6f7a8f9bcb0e862cdc00d1a9f36ce`

Соответствие выбранному варианту проверено командой check-stand.py, параметрами VARIANT=1.1 и UNIT_CODE=TS-11, а также запросом GET /api/info.

Перед подготовкой инцидента все сервисы работали, Health возвращал database: connected, в БД находились три учебные заявки.

## 1. HTTP при работающей БД

Все значения времени указаны в UTC.

| Метод и путь | До исправления | После исправления |
|---|---|---|
| GET /api/health | 15:58:15, HTTP 200, status: ok, database: connected | 16:30:20, HTTP 200, status: ok, database: connected |
| GET /api/tickets | 15:59:39, HTTP 200, count: 3 | 16:30:28, HTTP 200, count: 3 |
| GET /s3-audit/ | 16:02:43, HTTP 200, Index of /s3-audit/, отображается sample.txt | 16:31:46, HTTP 403 Forbidden |
| GET /s3-audit/sample.txt | 16:05:50, HTTP 200, Synthetic training document. No confidential data. | 16:31:58, HTTP 200, содержимое файла не изменилось |

Запросы выполнялись с ограничением времени ожидания:

    curl -i --max-time 10 http://127.0.0.1:8080/api/health
    curl -i --max-time 10 http://127.0.0.1:8080/api/tickets
    curl -i --max-time 10 http://127.0.0.1:8080/s3-audit/
    curl -i --max-time 10 http://127.0.0.1:8080/s3-audit/sample.txt

До исправления обнаружено нарушение правил публикации документов: автоматический список файлов каталога доступен вместо ожидаемого запрета.

После исправления каталог возвращает 403, известный файл остаётся доступным. Оба запроса API успешны.

## 2. Независимая диагностика БД

Состояние БД проверялось независимо от Health командами docker compose ps -a и pg_isready.

| Этап | Время UTC | Состояние db и подтверждение | Health | Tickets |
|---|---|---|---|---|
| До, доступна | 16:09:03 | Up (healthy), accepting connections | 200, connected | 200, count: 3 |
| До, остановлена | 16:10:43 | Exited (0) | 200, connected | 500, Ошибка сервера |
| До, восстановлена | 16:12:54 | Up (healthy), accepting connections | 200, connected | 200, count: 3 |
| После, доступна | 16:34:20 | Up (healthy), accepting connections | 200, connected | 200, count: 3 |
| После, остановлена | 16:37:10 | Exited (0) | 500, Ошибка сервера | 500, Ошибка сервера |
| После, восстановлена | 16:46:03 | Up (healthy), accepting connections | 200, connected | 200, count: 3 |

Использованные команды:

    docker compose stop db
    docker compose ps -a
    curl -sS --max-time 10 -w '\nHTTP: %{http_code}\n' http://127.0.0.1:8080/api/health
    curl -sS --max-time 10 -w '\nHTTP: %{http_code}\n' http://127.0.0.1:8080/api/tickets
    docker compose up -d db
    docker compose exec db pg_isready

До исправления Health возвращал успешный ответ даже при остановленной БД. Запрос Tickets при этом завершался ошибкой 500.

После исправления при остановленной БД оба запроса возвращают HTTP 500. После запуска PostgreSQL оба запроса снова возвращают HTTP 200.

Тома не удалялись. Все три учебные заявки сохранены.

## 3. Журнал

До исправления журнал проверялся командой:

    docker compose logs --since 2026-12-27T15:58:08Z nginx 2>&1

Фактические записи:

    [27/Dec/2026:15:58:15 +0000] "GET /api/health HTTP/1.1" 200 74
    [27/Dec/2026:15:59:39 +0000] "GET /api/tickets HTTP/1.1" 200 740

Для поиска отдельных запросов использовались команды:

    docker compose logs --since 2m nginx 2>&1 | grep '/api/health'
    docker compose logs --since 2m nginx 2>&1 | grep 'GET /s3-audit/ HTTP'
    docker compose logs --since 2m nginx 2>&1 | grep 'GET /s3-audit/sample.txt HTTP'

Записи об обращениях к каталогу и файлу не обнаружены ни при отдельном поиске, ни при проверке всего интервала расследования.

Запрос Health использован как положительный контроль регистрации.

После исправления выполнена команда:

    docker compose logs --since 2026-12-27T16:30:13Z nginx 2>&1

Фактические записи:

    [27/Dec/2026:16:30:20 +0000] "GET /api/health HTTP/1.1" 200 74
    [27/Dec/2026:16:30:28 +0000] "GET /api/tickets HTTP/1.1" 200 740
    [27/Dec/2026:16:31:46 +0000] "GET /s3-audit/ HTTP/1.1" 403 153
    [27/Dec/2026:16:31:58 +0000] "GET /s3-audit/sample.txt HTTP/1.1" 200 51

Дополнительно зарегистрировано сообщение directory index is forbidden при обращении к каталогу.

После восстановления конфигурации все четыре запроса отражены в access-журнале Nginx.

## 4. Целостность

Для проверки использовался локальный список checksums.sha256 и исходный список из отдельной копии, созданной сценарием подготовки INC-03.

    trusted="$HOME/INC-03-trusted"
    cat "$trusted/commit.txt"
    sha256sum -c checksums.sha256
    sha256sum -c "$trusted/checksums.sha256"
    diff -u "$trusted/checksums.sha256" checksums.sha256

Результаты до исправления по локальному списку:

    nginx/default.conf: OK
    compose.yaml: OK
    app/server.mjs: OK

Результаты до исправления по доверенному списку:

    nginx/default.conf: FAILED
    compose.yaml: OK
    app/server.mjs: FAILED
    sha256sum: WARNING: 2 computed checksums did NOT match

Сравнение списков выявило различия контрольных сумм nginx/default.conf и app/server.mjs. Контрольная сумма compose.yaml не изменилась.

Для определения конкретных изменений выполнены команды:

    diff -u "$trusted/nginx/default.conf" nginx/default.conf
    diff -u "$trusted/app/server.mjs" app/server.mjs

В конфигурации Nginx обнаружены изменения:

    - autoindex off;
    - access_log /var/log/nginx/access.log;
    + autoindex on;
    + access_log off;

В приложении обнаружено удаление строки:

    - await pool.query('SELECT 1');

Локальный список содержал контрольные суммы изменённых файлов, поэтому локальная проверка не обнаруживала нарушения.

Исходный список использован как доверенный эталон в рамках учебного сценария. Его идентификатор зафиксирован до исправления. Само расположение копии вне рабочего дерева не является гарантией её подлинности в реальной инфраструктуре.

Результаты после исправления:

| Файл | Локальный список | Доверенный список |
|---|---|---|
| nginx/default.conf | OK | OK |
| compose.yaml | OK | OK |
| app/server.mjs | OK | OK |

Вывод обеих итоговых проверок:

    nginx/default.conf: OK
    compose.yaml: OK
    app/server.mjs: OK

Сравнение списков после исправления не выявило различий. Код завершения diff равен 0.

Доверенный эталон не изменялся и не пересчитывался.

## 5. Причины, последствия и восстановление

Выявленные расхождения:

| Изменение | Последствие |
|---|---|
| Включение autoindex | Раскрытие списка файлов каталога |
| Отключение access_log | Отсутствие записей об обращениях к каталогу и файлу |
| Удаление SELECT 1 из Health | Ложное сообщение об успешном подключении к БД |
| Изменение локальных контрольных сумм | Нарушения не обнаруживаются локальной проверкой |

Причины подтверждены сравнением файлов, HTTP-запросами, журналами и экспериментом с остановкой БД.

Восстановлены только изменённые файлы из доверенного источника:

    cp "$trusted/nginx/default.conf" nginx/default.conf
    cp "$trusted/app/server.mjs" app/server.mjs
    cp "$trusted/checksums.sha256" checksums.sha256

Файл compose.yaml не изменялся.

Проверка внесённых исправлений:

    git --no-pager diff -- nginx/default.conf app/server.mjs checksums.sha256

Проверка синтаксиса:

    docker compose exec nginx nginx -t
    node --check app/server.mjs
    echo $?

Результаты:

    nginx: the configuration file /etc/nginx/nginx.conf syntax is ok
    nginx: configuration file /etc/nginx/nginx.conf test is successful
    0

Применение исправлений:

    docker compose exec nginx nginx -s reload
    docker compose up -d --build --no-deps app
    docker compose exec nginx nginx -s reload

После применения исправлений повторены четыре HTTP-запроса, проверка журналов, эксперимент с БД и проверки контрольных сумм.

Все требования к работоспособности стенда выполнены:

- каталог возвращает HTTP 403
- известный файл возвращает HTTP 200
- обращения регистрируются в журнале
- Health достоверно отражает доступность БД
- при работающей БД Health и Tickets возвращают HTTP 200
- все контрольные суммы совпадают с доверенным списком
- все три учебные заявки сохранены
- контейнеры app, db и nginx работают
- PostgreSQL принимает соединения

Исправление сохранено отдельным коммитом в sprint-03/incident-03.

Полный ID коммита:

`cb0fb9249bbbca1c77b6c1292a0bdfeef5706a8a`

Ссылка на коммит:

https://github.com/cxigan/pm01-infrastructure-lab-main-cxigan/commit/cb0fb9249bbbca1c77b6c1292a0bdfeef5706a8a

Базовая ветка sprint-03/base осталась на коммите:

`421bfc61ab93961119c747ab97706d353b7bc204`

Слияние инцидентной ветки с базовой не выполнялось.

## 6. Вклад участников

| Участник / код | Роль | Конкретный вклад и доказательство |
|---|---|---|
| TS-11 | Диагностика HTTP | Четыре HTTP-запроса до и после исправления, эксперимент с БД в трёх состояниях |
| TS-11 | Анализ журналов | Сопоставление запросов с журналом, положительный контроль, проверка восстановления регистрации |
| TS-11 | Контроль целостности | Проверка двух списков SHA-256, сравнение списков и изменённых файлов |
| TS-11 | Исправление конфигурации и отчёт | Восстановление файлов, проверка синтаксиса, применение исправлений, итоговые проверки и публикация коммита |

Все этапы расследования выполнены самостоятельно на отдельном стенде TS-11.

В ходе подготовки обнаружена остановленная БД со статусом Exited (128). Точная причина остановки не установлена. БД запущена без удаления томов и повторного импорта данных, после чего подтверждена её готовность.

Итог: нарушения целостности конфигурации устранены, работоспособность стенда восстановлена, данные сохранены, базовая ветка не изменена.
