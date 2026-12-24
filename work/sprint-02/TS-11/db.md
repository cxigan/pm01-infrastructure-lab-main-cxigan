# S2-02. Пользователи, роли и привилегии PostgreSQL

Вариант: 1.1  
Компания: TechStore  
Код: TS-11  
Подразделение: Магазин №1

## Цель

Настроить права читателя и редактора в отдельной схеме PostgreSQL и проверить ограничения доступа.

## Выполненные действия

- проверена работа PostgreSQL
- запущен скрипт prepare-db.py
- проверена таблица s2_ts.inventory в базе labdb
- созданы роли s2_reader и s2_editor без LOGIN и суперправ
- настроены права доступа к таблице
- выполнены проверки с SET ROLE и SET LOCAL ROLE
- тестовые изменения отменены через ROLLBACK

## Матрица прав

| Операция | s2_reader | s2_editor |
|---|---|---|
| SELECT | разрешено | разрешено |
| INSERT | запрещено | разрешено |
| UPDATE | запрещено | разрешено |
| DELETE | запрещено | запрещено |

## Фактические проверки

| Роль | Операция | Результат |
|---|---|---|
| s2_reader | UPDATE | permission denied for table inventory |
| s2_reader | DELETE | permission denied for table inventory |
| s2_editor | SELECT | получены 2 записи |
| s2_editor | INSERT | INSERT 0 1 |
| s2_editor | UPDATE | UPDATE 1 |
| s2_editor | DELETE | permission denied for table inventory |

Тестовые изменения отменены через ROLLBACK.

## Проверка API

Команда:

    curl -i http://127.0.0.1:8080/api/health

Результат:

    HTTP/1.1 200 OK
    {"status":"ok","database":"connected","service":"pm01-tickets"}

## Файлы и коммит

- work/sprint-02/TS-11/roles.sql
- work/sprint-02/TS-11/db.md

Коммит настройки ролей: 49d755a

## Вывод

Настроено разграничение прав доступа к таблице s2_ts.inventory. Читателю разрешено чтение, редактору — чтение, добавление и изменение записей. Удаление запрещено обеим ролям. Тестовые изменения отменены, API работает.
