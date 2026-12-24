
# S2-03 — Сетевая защита: VLAN и ACL

## Вариант

- Вариант: 1.1
- Код: TS-11
- Компания: TechStore
- Подразделение: Магазин №1

## Цель

Настроить сегментацию сети с помощью VLAN и ограничить межсетевой доступ с помощью расширенных ACL.

## Топология

Использованы маршрутизатор Cisco 1941 (R1), коммутатор Cisco 2960 (SW1), два компьютера PC-CASH и PC-ADMIN, сервер SRV.

## Адресный план

| Устройство | IP-адрес | Маска | Шлюз | VLAN | Порт SW1 |
|---|---|---|---|---|---|
| PC-CASH | 10.11.10.10 | /24 | 10.11.10.1 | 10 | Fa0/1 |
| PC-ADMIN | 10.11.20.10 | /24 | 10.11.20.1 | 20 | Fa0/3 |
| SRV | 10.11.30.10 | /24 | 10.11.30.1 | 30 | Fa0/5 |

Trunk: SW1 Gi0/1 — R1 Gi0/0.
Разрешённые VLAN: 10, 20, 30.
Инкапсуляция: 802.1Q.

## Настройка маршрутизации

На R1 созданы подинтерфейсы:

- Gi0/0.10 — 10.11.10.1/24
- Gi0/0.20 — 10.11.20.1/24
- Gi0/0.30 — 10.11.30.1/24

На сервере включён HTTP.

## Настройка ACL

CASH_ACL:

```text
permit tcp 10.11.10.0 0.0.0.255 host 10.11.30.10 eq 80
permit icmp 10.11.10.0 0.0.0.255 host 10.11.10.1 echo
deny ip 10.11.10.0 0.0.0.255 10.11.30.0 0.0.0.255
deny ip 10.11.10.0 0.0.0.255 10.11.20.0 0.0.0.255
```

ADMIN_ACL:

```text
permit tcp 10.11.20.0 0.0.0.255 host 10.11.30.10 eq 80
permit icmp 10.11.20.0 0.0.0.255 host 10.11.30.10 echo
permit icmp 10.11.20.0 0.0.0.255 host 10.11.20.1 echo
deny ip 10.11.20.0 0.0.0.255 10.11.30.0 0.0.0.255
deny ip 10.11.20.0 0.0.0.255 10.11.10.0 0.0.0.255
```

CASH_ACL применён на Gi0/0.10, ADMIN_ACL — на Gi0/0.20. Направление применения — in.

Трафик между VLAN проходит через R1 и проверяется входящими ACL. Остальной явно не разрешённый трафик блокируется неявным deny.

## Результаты проверок

| Источник | Назначение | Проверка | До ACL | После ACL |
|---|---|---|---|---|
| PC-CASH | SRV | HTTP | да | да |
| PC-CASH | SRV | ping | да | нет |
| PC-ADMIN | SRV | HTTP | да | да |
| PC-ADMIN | SRV | ping | да | да |
| PC-CASH | PC-ADMIN | ping | да | нет |
| PC-ADMIN | PC-CASH | ping | да | нет |
| PC-CASH | свой шлюз | ping | да | да |
| PC-ADMIN | свой шлюз | ping | да | да |

До применения ACL все ping выполнены без потерь, HTTP доступен с обоих компьютеров.

После применения ACL запрещённые ICMP-запросы блокируются, разрешённые соединения работают.

## Фактические проверки оборудования

### SW1 — show vlan brief

```text
10   CASH     active   Fa0/1
20   ADMIN    active   Fa0/3
30   SERVER   active   Fa0/5
```

### SW1 — show interfaces trunk

```text
Port     Mode   Encapsulation   Status     Native vlan
Gig0/1   on     802.1q          trunking   1

Vlans allowed on trunk: 10,20,30
Vlans allowed and active: 10,20,30
Vlans in forwarding state: 10,20,30
```

### R1 — show ip interface brief

```text
GigabitEthernet0/0     unassigned   up   up
GigabitEthernet0/0.10  10.11.10.1   up   up
GigabitEthernet0/0.20  10.11.20.1   up   up
GigabitEthernet0/0.30  10.11.30.1   up   up
```

### R1 — show ip route

```text
C 10.11.10.0/24 is directly connected, GigabitEthernet0/0.10
L 10.11.10.1/32 is directly connected, GigabitEthernet0/0.10
C 10.11.20.0/24 is directly connected, GigabitEthernet0/0.20
L 10.11.20.1/32 is directly connected, GigabitEthernet0/0.20
C 10.11.30.0/24 is directly connected, GigabitEthernet0/0.30
L 10.11.30.1/32 is directly connected, GigabitEthernet0/0.30
```

### R1 — show access-lists

Счётчики срабатывания правил:

| ACL | Правило | Срабатывания |
|---|---|---|
| CASH_ACL | HTTP к SRV | 5 |
| CASH_ACL | ping шлюза | 4 |
| CASH_ACL | запрет доступа к VLAN 30 | 4 |
| CASH_ACL | запрет доступа к VLAN 20 | 4 |
| ADMIN_ACL | HTTP к SRV | 5 |
| ADMIN_ACL | ping SRV | 4 |
| ADMIN_ACL | ping шлюза | 4 |
| ADMIN_ACL | запрет доступа к VLAN 10 | 4 |

### R1 — show ip interface

На Gi0/0.10 применяется входящий список CASH_ACL.
На Gi0/0.20 настроен входящий список ADMIN_ACL.

## Файлы

- work/sprint-02/TS-11/network.pkt
- work/sprint-02/TS-11/network.md

## Вывод

Настроены три VLAN, trunk-соединение и межсетевая маршрутизация. Расширенные ACL обеспечивают разграничение доступа кассира и администратора согласно политике TechStore.
