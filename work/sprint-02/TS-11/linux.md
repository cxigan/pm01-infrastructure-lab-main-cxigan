# S2-01 · linux.md

**Вариант:** `TS-11`

## Матрица

**Ресурс, владелец, группа, права каталога и файла:**
* Каталог: `/opt/pm01-s2`, владелец `root`, группа `s2readers`, права `750` (`drwxr-x---`)
* Файл: `/opt/pm01-s2/status.txt`, владелец `root`, группа `s2readers`, права `640` (`-rw-r-----`)

**Этап проверки (исходно / с ACL):** Исходно (до выдачи ACL)

| Субъект | Чтение файла | Запись файла | Вход в каталог |
| :--- | :--- | :--- | :--- |
| **Оператор (`s2operator`)** | ожидаю доступ / получил доступ (`unit=TS-11`) | ожидаю отказ / получил отказ (код `1`) | ожидаю доступ / подтверждено чтением файла |
| **Гость (`s2guest`)** | ожидаю отказ / получил отказ (`Permission denied`) | ожидаю отказ / доступ к каталогу закрыт | ожидаю отказ / получил отказ (`Permission denied`) |

**Этап проверки (исходно / с ACL):** С ACL (временный доступ: `--x` на каталог, `r--` на файл)

| Субъект | Чтение файла | Запись файла | Вход в каталог |
| :--- | :--- | :--- | :--- |
| **Оператор (`s2operator`)** | ожидаю доступ / получил доступ (`unit=TS-11`) | ожидаю отказ / получил отказ (код `1`) | ожидаю доступ / подтверждено чтением файла |
| **Гость (`s2guest`)** | ожидаю доступ / получил доступ (`unit=TS-11`) | ожидаю отказ / получил отказ (ACL только `r--`) | ожидаю доступ / подтверждено чтением файла (ACL `--x`) |


## Команды

```bash
# Создание группы и пользователей
sudo groupadd s2readers
sudo useradd -m -s /bin/bash s2operator
sudo useradd -m -s /bin/bash s2guest
sudo usermod -aG s2readers s2operator

# Проверка групп пользователей
id s2operator
id s2guest

# Создание каталога, файла и настройка владельцев/прав
sudo mkdir -p /opt/pm01-s2
sudo chown root:s2readers /opt/pm01-s2
sudo chmod 750 /opt/pm01-s2

echo "unit=TS-11" | sudo tee /opt/pm01-s2/status.txt
sudo chown root:s2readers /opt/pm01-s2/status.txt
sudo chmod 640 /opt/pm01-s2/status.txt

# Проверка установленных прав
ls -ld /opt/pm01-s2
sudo ls -l /opt/pm01-s2/status.txt
```

## Проверка доступа

```bash
# Проверка чтения от имени оператора (успешно)
sudo sudo -u s2operator cat /opt/pm01-s2/status.txt
# Вывод: unit=TS-11

# Проверка записи от имени оператора (отказ, т.к. права 640)
sudo sudo -u s2operator test -w /opt/pm01-s2/status.txt; echo \$?
# Вывод: 1

# Проверка чтения от имени гостя (отказ, не состоит в s2readers)
sudo sudo -u s2guest cat /opt/pm01-s2/status.txt
# Вывод: cat: /opt/pm01-s2/status.txt: Permission denied
```

## ACL

```bash
# Установка пакета ACL
sudo apt-get update && sudo apt-get install -y acl

# До выдачи: команда чтения от имени гостя и фактический результат
sudo sudo -u s2guest cat /opt/pm01-s2/status.txt
# Вывод: cat: /opt/pm01-s2/status.txt: Permission denied

# Временный доступ: ACL каталога и файла, проверка списка и повтор чтения
sudo setfacl -m u:s2guest:--x /opt/pm01-s2
sudo setfacl -m u:s2guest:r-- /opt/pm01-s2/status.txt
sudo getfacl /opt/pm01-s2/status.txt

sudo sudo -u s2guest cat /opt/pm01-s2/status.txt
# Вывод: unit=TS-11

# После отзыва: удаление ACL, проверка гостя и оператора
sudo setfacl -x u:s2guest /opt/pm01-s2/status.txt
sudo setfacl -x u:s2guest /opt/pm01-s2
sudo getfacl /opt/pm01-s2/status.txt

sudo sudo -u s2guest cat /opt/pm01-s2/status.txt
# Вывод: cat: /opt/pm01-s2/status.txt: Permission denied

sudo sudo -u s2operator cat /opt/pm01-s2/status.txt
# Вывод: unit=TS-11
```

## check-service.sh

```bash
# Выдача прав на исполнение и проверка синтаксиса
chmod +x work/sprint-02/TS-11/check-service.sh
bash -n work/sprint-02/TS-11/check-service.sh

# 1. Рабочий URL: команда, сообщение, код из echo \$?
bash work/sprint-02/TS-11/check-service.sh
# Сообщение: HTTP-код 200
echo "\$?"
# Вывод: 0

# 2. Несуществующий путь: команда, сообщение, код из echo \$?
bash work/sprint-02/TS-11/check-service.sh http://127.0.0.1:8080/does-not-exist
# Сообщение: HTTP-код 404
echo "\$?"
# Вывод: 1