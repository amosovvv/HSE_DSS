# DDS-слой по методологии Data Vault на TPC-H

Итоговое задание модуля 2по курсу "Системы хранения данных".

Цель — построить слой DDS (Detail Data Storage) по методологии Data Vault 2.0
с загрузкой данных из бенчмарка TPC-H (схема tiny) в PostgreSQL с помощью Trino.

---

## Стек

| Компонент                | Версия / роль              |
|--------------------------|----------------------------|
| Docker + Docker Compose  | запуск инфраструктуры      |
| Trino                    | слой федеративных запросов |
| PostgreSQL               | целевая СУБД, схема dds    |
| TPC-H (коннектор tpch)   | источник, схема tiny       |

Запуск:

    docker compose up -d

После старта Trino доступен по адресу http://localhost:8080

### Подключение DBeaver

| Параметр | Значение       |
|----------|----------------|
| Driver   | Trino          |
| Host     | localhost      |
| Port     | 8080           |
| User     | guest          |
| Password | (пусто)        |
| Database | (пусто)        |

---

## Источник данных: TPC-H tiny

Схема tpch.tiny содержит 8 таблиц:

| Таблица  | Кол-во строк |
|----------|-------------:|
| region   | 5            |
| nation   | 25           |
| supplier | 100          |
| customer | 1500         |
| part     | 2000         |
| partsupp | 8000         |
| orders   | 15000        |
| lineitem | 60175        |

Диапазон дат в tiny:

- orders.orderdate — 1992-01-01 ... 1998-08-02
- lineitem.shipdate — 1992-01-04 ... 1998-11-29

---

## Модель Data Vault

Все таблицы находятся в схеме postgresql.dds.

### Соглашения

- Хеш-ключи (*_hk) — VARCHAR(32), вычисляются как
  lower(to_hex(md5(to_utf8(<бизнес-ключ>)))).
- Хеш линка — lower(to_hex(md5(to_utf8(hk1 || '|' || hk2 || ...)))),
  конкатенация хешей родителей через разделитель "|".
- load_date — TIMESTAMP, момент загрузки.
- record_source — VARCHAR(100), имя исходной таблицы (tpch.tiny.*).
- Первичный ключ сателлита — (hk, load_date): новая версия строки
  добавляется при изменении любого описательного атрибута.

### Хабы (Hubs)

| Таблица      | Бизнес-ключ | Хеш-ключ    |
|--------------|-------------|-------------|
| hub_region   | regionkey   | region_hk   |
| hub_nation   | nationkey   | nation_hk   |
| hub_customer | custkey     | customer_hk |
| hub_supplier | suppkey     | supplier_hk |
| hub_part     | partkey     | part_hk     |
| hub_order    | orderkey    | order_hk    |

### Линки (Links)

| Таблица                | Связь                       | Состав хеш-ключа                                       |
|------------------------|-----------------------------|--------------------------------------------------------|
| link_nation_region     | nation -> region            | nation_hk | region_hk                                  |
| link_customer_nation   | customer -> nation          | customer_hk | nation_hk                                |
| link_supplier_nation   | supplier -> nation          | supplier_hk | nation_hk                                |
| link_partsupp          | part <-> supplier           | part_hk | supplier_hk                                    |
| link_order_customer    | order -> customer           | order_hk | customer_hk                                   |
| link_lineitem          | order <-> part <-> supplier | order_hk | part_hk | supplier_hk | linenumber             |

В link_lineitem дополнительно хранится line_number — это часть
бизнес-ключа строки lineitem.

### Сателлиты (Satellites)

| Таблица       | Родитель       | Описательные атрибуты                                                                                  |
|---------------|----------------|---------------------------------------------------------------------------------------------------------|
| sat_region    | hub_region     | name, comment                                                                                           |
| sat_nation    | hub_nation     | name, comment                                                                                           |
| sat_customer  | hub_customer   | name, address, phone, acctbal, mktsegment, comment                                                      |
| sat_supplier  | hub_supplier   | name, address, phone, acctbal, comment                                                                  |
| sat_part      | hub_part       | name, mfgr, brand, type, size, container, retailprice, comment                                          |
| sat_order     | hub_order      | orderstatus, totalprice, orderdate, orderpriority, clerk, shippriority, comment                         |
| sat_partsupp  | link_partsupp  | availqty, supplycost, comment                                                                           |
| sat_lineitem  | link_lineitem  | quantity, extendedprice, discount, tax, returnflag, linestatus, shipdate, commitdate, receiptdate, shipinstruct, shipmode, comment |

### ER-обзор

                hub_region
                    ^
                    | link_nation_region
                    |
                hub_nation
                 ^      ^
    link_cust_   |      |   link_supp_nation
    nation       |      |
                 |      |
         hub_customer   hub_supplier
                 ^            ^
    link_order_  |            |   link_partsupp
    customer     |            |
                 |            |
             hub_order --------+---- hub_part
                    ^                  ^
                    +-- link_lineitem --+

---

## Стратегия загрузки

### 1. Первичная (полная) загрузка

Раздел 6 SQL-файла.

Порядок:

1. Хабы.
2. Линки (подтягивают хеш-ключи хабов).
3. Сателлиты.

Используется INSERT ... SELECT ... WHERE NOT EXISTS, поэтому скрипт
идемпотентен: повторный запуск не создаёт дублей. Значение load_date
фиксировано (2024-01-01 00:00:00).

### 2. Параметризованная загрузка за день

Раздел 7 SQL-файла.

- Параметр load_day хранится в таблице postgresql.dds.etl_params.
- Перед запуском задаётся:

      DELETE FROM postgresql.dds.etl_params WHERE param_name = 'load_day';
      INSERT INTO postgresql.dds.etl_params VALUES ('load_day', '1998-01-01');

- "Факт дня" — заказы с orders.orderdate = load_day и связанные с ними
  строки lineitem.
- Грузятся только хабы/линки/сателлиты, относящиеся к этому дню.
- Сателлиты сравнивают атрибуты с последней версией
  (IS NOT DISTINCT FROM); если ничего не изменилось — новая версия
  не создаётся.

---

## Порядок выполнения

1. docker compose up -d
2. Открыть DBeaver, подключиться к Trino (localhost:8086, пользователь guest).
3. Проверить доступность источника:

       SHOW CATALOGS;
       SHOW TABLES FROM tpch.tiny;
       SHOW SCHEMAS FROM postgresql;

4. Выполнить разделы 1–6 SQL-файла — создание схемы и полная загрузка.
5. Выполнить раздел 7 — параметризованная загрузка за день
   (дату задать в блоке 7.0).
6. Выполнить раздел 8 — контрольные COUNT(*).

---

## Ожидаемые результаты

После полной загрузки (раздел 6):

| Объект                 | Ожидаемое кол-во |
|------------------------|-----------------:|
| hub_region             | 5                |
| hub_nation             | 25               |
| hub_customer           | 1500             |
| hub_supplier           | 100              |
| hub_part               | 2000             |
| hub_order              | 15000            |
| link_nation_region     | 25               |
| link_customer_nation   | 1500             |
| link_supplier_nation   | 100              |
| link_partsupp          | 8000             |
| link_order_customer    | 15000            |
| link_lineitem          | 60175            |
| sat_region             | 5                |
| sat_nation             | 25               |
| sat_customer           | 1500             |
| sat_supplier           | 100              |
| sat_part               | 2000             |
| sat_order              | 15000            |
| sat_partsupp           | 8000             |
| sat_lineitem           | 60175            |

Параметризованная загрузка (раздел 7) на уже загруженной базе должна
давать 0 новых строк — это подтверждает идемпотентность.

Проверка параметризации:

    SELECT 'orders_of_day'   AS metric, count(*) AS cnt
    FROM tpch.tiny.orders o, postgresql.dds.etl_params p
    WHERE p.param_name = 'load_day' AND o.orderdate = cast(p.param_value AS DATE)
    UNION ALL
    SELECT 'lineitems_of_day', count(*)
    FROM tpch.tiny.lineitem l
    WHERE l.orderkey IN (
        SELECT o.orderkey FROM tpch.tiny.orders o, postgresql.dds.etl_params p
        WHERE p.param_name = 'load_day' AND o.orderdate = cast(p.param_value AS DATE)
    );

Пример для 1992-01-01: orders_of_day = 9, lineitems_of_day = 33.
Пример для 1998-01-01: orders_of_day = 2, lineitems_of_day = 2.

---

## Структура SQL-файла

| Раздел | Содержимое                                               |
|--------|----------------------------------------------------------|
| 1      | CREATE SCHEMA postgresql.dds                             |
| 2      | DDL хабов (6 таблиц)                                     |
| 3      | DDL линков (6 таблиц)                                    |
| 4      | DDL сателлитов (8 таблиц)                                |
| 5      | Техническая таблица etl_params                           |
| 6      | Первичная полная загрузка (хабы -> линки -> сателлиты)   |
| 7      | Параметризованная загрузка за день (load_day)            |
| 8      | Контрольные запросы COUNT(*)                             |

Файл: "Амосов Вячеслав Итоговое задание модуля 2.sql"
