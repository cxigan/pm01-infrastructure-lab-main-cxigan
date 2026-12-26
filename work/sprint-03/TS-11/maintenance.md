# Версия и среда

Компания: TechStore  
Вариант: 1.1  
Код: TS-11  
Подразделение: Магазин №1

Дата выполнения: 26.12.2026  
Среда: личный GitHub Codespace  
Ветка: sprint-03/base

Операционная система:

```text
PRETTY_NAME="Ubuntu 24.04.5 LTS"
VERSION_ID="24.04"
VERSION_CODENAME=noble
```

Проверяемый пакет curl установлен в рабочей среде Codespace, а не внутри Docker-контейнера.

Версия до обновления:

```text
curl    8.5.0-2ubuntu10.16
```

Результат apt-cache policy curl до обновления индексов:

```text
Installed: 8.5.0-2ubuntu10.16
Candidate: 8.5.0-2ubuntu10.16
```

После обновления индексов доступна версия 8.5.0-2ubuntu10.17.

Версия после обслуживания: 8.5.0-2ubuntu10.17.

# CVE и применимость

Идентификатор: CVE-2024-7264.

Дата публикации: 31.07.2024.

Источник: https://ubuntu.com/security/CVE-2024-7264

Оценка CVSS: 6.3 (Medium), по данным официального каталога Ubuntu Security.

Уязвимость связана с некорректной обработкой поля времени ASN.1 в libcurl. Возможны аварийное завершение приложения и раскрытие содержимого памяти.

Для Ubuntu 24.04 исправление включено в пакет версии 8.5.0-2ubuntu10.2.

До обслуживания была установлена версия 8.5.0-2ubuntu10.16, которая уже содержит исправление.

Проверка сравнения версий:

```bash
dpkg --compare-versions "$(dpkg-query -W -f='${Version}' curl)" ge 8.5.0-2ubuntu10.2 && echo "CVE-2024-7264: FIXED"
```

Результат:

```text
CVE-2024-7264: FIXED
```

Применимость определена по версии пакета и официальной записи Ubuntu. Эксплуатация уязвимости не проводилась.

# Обновление или симуляция

Выполнена команда:

```bash
sudo apt update
```

Фрагмент результата:

```text
Fetched 36.1 MB in 3s (14.0 MB/s)
Reading package lists... Done
Building dependency tree... Done
Reading state information... Done
179 packages can be upgraded.
```

После обновления индексов выполнена команда apt-cache policy curl.

```text
Installed: 8.5.0-2ubuntu10.16
Candidate: 8.5.0-2ubuntu10.17
```

Кандидат доступен в репозиториях noble-updates и noble-security.

Выполнена симуляция:

```bash
apt-get -s install --only-upgrade curl
```

Результат:

```text
The following packages will be upgraded:
  curl libcurl3t64-gnutls libcurl4-openssl-dev libcurl4t64
4 upgraded, 0 newly installed, 0 to remove and 175 not upgraded.
```

Симуляция показала обновление четырёх связанных пакетов без удаления других пакетов.

Выполнено обновление:

```bash
sudo apt-get install --only-upgrade curl
```

Фрагмент результата установки:

```text
Setting up libcurl4t64:amd64 (8.5.0-2ubuntu10.17) ...
Setting up libcurl3t64-gnutls:amd64 (8.5.0-2ubuntu10.17) ...
Setting up libcurl4-openssl-dev:amd64 (8.5.0-2ubuntu10.17) ...
Setting up curl (8.5.0-2ubuntu10.17) ...
```

Обновление завершено успешно. Массовое обновление системы не проводилось.

# Проверка работоспособности

До и после обслуживания выполнены команды:

```bash
dpkg-query -W curl
curl --version
docker compose ps
curl -sS --max-time 10 -w '\nHTTP: %{http_code}\n' http://127.0.0.1:8080/api/health
```

Версия curl до обновления:

```text
curl 8.5.0-2ubuntu10.16
Release-Date: 2023-12-06, security patched: 8.5.0-2ubuntu10.16
```

Версия curl после обновления:

```text
curl 8.5.0-2ubuntu10.17
Release-Date: 2023-12-06, security patched: 8.5.0-2ubuntu10.17
```

Результат apt-cache policy curl после обновления:

```text
Installed: 8.5.0-2ubuntu10.17
Candidate: 8.5.0-2ubuntu10.17
```

Сравнение состояния стенда:

| Проверка | До обновления | После обновления |
|---|---|---|
| curl | 8.5.0-2ubuntu10.16 | 8.5.0-2ubuntu10.17 |
| app | Up | Up |
| db | Up (healthy) | Up (healthy) |
| nginx | Up | Up |
| GET /api/health | 200 | 200 |
| Подключение к БД | connected | connected |

Ответ health до и после обслуживания:

```text
{"status":"ok","database":"connected","service":"pm01-tickets"}
HTTP: 200
```

После обновления работоспособность стенда сохранилась. Docker-образы не изменялись. Обновление пакета рабочей среды не означает обновление ПО внутри контейнеров.

# Контроль целостности

Из корня репозитория создан список контрольных сумм:

```bash
sha256sum nginx/default.conf compose.yaml app/server.mjs > work/sprint-03/TS-11/checksums.sha256
```

В списке содержатся три файла с относительными путями:

- nginx/default.conf
- compose.yaml
- app/server.mjs

Проверка из корня репозитория:

```bash
sha256sum -c work/sprint-03/TS-11/checksums.sha256
```

Результат:

```text
nginx/default.conf: OK
compose.yaml: OK
app/server.mjs: OK
```

Все три файла соответствуют созданному эталону.

## Учебный эксперимент

Источник учебных материалов: sprint-03/examples/integrity/.

Согласно docs/sprint-03/guides/INTEGRITY.md, trusted.sha256 является исходным независимым эталоном учебного примера. second.sha256 относится к изменённой версии файла.

Содержимое trusted.sha256:

```text
a39fda11ed43a92283625193334d7a0ccbf2201a682947a2c929388782b592f4  demo.txt
```

Содержимое second.sha256:

```text
2d55706a36cd9ccf20f72e996c430600a9e2d5aea65698c4d700e3de88a854ae  demo.txt
```

Создан временный каталог для исходной копии:

```bash
src="$PWD/sprint-03/examples/integrity"
tmp=$(mktemp -d)
cp "$src/original.txt" "$tmp/demo.txt"
(cd "$tmp" && sha256sum -c "$src/trusted.sha256")
```

Результат:

```text
demo.txt: OK
```

Сравнение исходной и изменённой версий:

```bash
diff -u "$src/original.txt" "$src/changed.txt"
```

Фрагмент результата:

```diff
@@ -1,2 +1,2 @@
 mode=training
-limit=20
+limit=30
```

Значение параметра limit изменилось с 20 на 30.

Для изменённой копии создан отдельный временный каталог:

```bash
tmp_changed=$(mktemp -d)
cp "$src/changed.txt" "$tmp_changed/demo.txt"
```

Проверка изменённой копии по исходному эталону:

```bash
(cd "$tmp_changed" && sha256sum -c "$src/trusted.sha256")
```

Результат:

```text
demo.txt: FAILED
sha256sum: WARNING: 1 computed checksum did NOT match
```

Проверка изменённой копии по второму списку:

```bash
(cd "$tmp_changed" && sha256sum -c "$src/second.sha256")
```

Результат:

```text
demo.txt: OK
```

Итоговая таблица:

| Версия файла | Список хешей | Результат |
|---|---|---|
| Исходная | trusted.sha256 | OK |
| Изменённая | trusted.sha256 | FAILED |
| Изменённая | second.sha256 | OK |

Исходная копия и доверенный список сохранены без изменений.

Повторная проверка исходной копии:

```bash
(cd "$tmp" && sha256sum -c "$src/trusted.sha256")
```

Результат:

```text
demo.txt: OK
```

Проверка отсутствия изменений рабочих файлов и учебных материалов:

```bash
git diff --exit-code HEAD -- sprint-03/examples/integrity/ nginx/default.conf compose.yaml app/server.mjs
```

Команда не вывела различий.

Повторная проверка рабочего эталона:

```text
nginx/default.conf: OK
compose.yaml: OK
app/server.mjs: OK
```

## Вывод

Совпадение контрольной суммы подтверждает соответствие файла конкретному списку хешей, но не подтверждает доверие к самому списку.

Изменённый файл успешно проверяется по второму списку, однако не соответствует исходному доверенному состоянию. Поэтому эталон необходимо хранить независимо от проверяемых файлов и защищать от изменений.

Несовпадение хеша показывает изменение содержимого, но не определяет причину изменения или его автора.

Обслуживание curl завершено успешно, стенд работает, целостность трёх рабочих файлов подтверждена относительно созданного эталона.
