# API · curl, Bruno, Postman или Insomnia

Для обязательных заданий достаточно `curl` в терминале Codespaces. API-клиент с графическим окном — дополнительное знакомство; используйте **один** на выбор.

## Адреса

При запуске **локального** Docker: `http://127.0.0.1:8080`. В Codespaces браузер открывает приватный перенаправленный HTTPS-адрес порта 8080 во вкладке **Ports**. GUI-приложение на вашем локальном компьютере не всегда сможет обратиться к приватному URL из-за GitHub-аутентификации. **Не делайте порт публичным только ради Postman!**

## Проверка GET

```bash
curl -i http://127.0.0.1:8080/api/health
curl -i http://127.0.0.1:8080/api/info
curl -i http://127.0.0.1:8080/api/tickets
```

## Создание POST

```bash
curl -i -X POST http://127.0.0.1:8080/api/tickets \
  -H 'Content-Type: application/json' \
  -d '{"title":"Не работает принтер на складе","unit_code":"TS-11","priority":"normal"}'
```

**TS-11 замените на свой код подразделения.** Ожидается HTTP 201; запишите ID заявки. При HTTP 400 внимательно прочитайте поле `error`.

## В GUI-клиенте

Создать запрос → метод `GET` или `POST` → URL → Headers `Content-Type: application/json` → Body (JSON) → Send → смотреть Status/Response. Применяется тот же REST API. Для повторной практики есть файлы запросов в `requests/`.
