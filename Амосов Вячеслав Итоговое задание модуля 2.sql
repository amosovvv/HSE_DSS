-- =============================================================
-- Курс: Системы хранения данных
-- Задание: слой DDS по методологии Data Vault (TPC-H, схема tiny)
-- СУБД: PostgreSQL, исполнение через Trino
-- =============================================================

-- -------------------------------------------------------------
-- 1. СХЕМА DDS
-- -------------------------------------------------------------
CREATE SCHEMA IF NOT EXISTS postgresql.dds;

-- -------------------------------------------------------------
-- 2. ХАБЫ
-- -------------------------------------------------------------
CREATE TABLE IF NOT EXISTS postgresql.dds.hub_region (
    region_hk       VARCHAR(32)  NOT NULL,
    region_id       BIGINT       NOT NULL,
    load_date       TIMESTAMP    NOT NULL,
    record_source   VARCHAR(100) NOT NULL
);
CREATE TABLE IF NOT EXISTS postgresql.dds.hub_nation (
    nation_hk       VARCHAR(32)  NOT NULL,
    nation_id       BIGINT       NOT NULL,
    load_date       TIMESTAMP    NOT NULL,
    record_source   VARCHAR(100) NOT NULL
);
CREATE TABLE IF NOT EXISTS postgresql.dds.hub_customer (
    customer_hk     VARCHAR(32)  NOT NULL,
    customer_id     BIGINT       NOT NULL,
    load_date       TIMESTAMP    NOT NULL,
    record_source   VARCHAR(100) NOT NULL
);
CREATE TABLE IF NOT EXISTS postgresql.dds.hub_supplier (
    supplier_hk     VARCHAR(32)  NOT NULL,
    supplier_id     BIGINT       NOT NULL,
    load_date       TIMESTAMP    NOT NULL,
    record_source   VARCHAR(100) NOT NULL
);
CREATE TABLE IF NOT EXISTS postgresql.dds.hub_part (
    part_hk         VARCHAR(32)  NOT NULL,
    part_id         BIGINT       NOT NULL,
    load_date       TIMESTAMP    NOT NULL,
    record_source   VARCHAR(100) NOT NULL
);
CREATE TABLE IF NOT EXISTS postgresql.dds.hub_order (
    order_hk        VARCHAR(32)  NOT NULL,
    order_id        BIGINT       NOT NULL,
    load_date       TIMESTAMP    NOT NULL,
    record_source   VARCHAR(100) NOT NULL
);

-- -------------------------------------------------------------
-- 3. ЛИНКИ
-- -------------------------------------------------------------
CREATE TABLE IF NOT EXISTS postgresql.dds.link_nation_region (
    link_hk         VARCHAR(32)  NOT NULL,
    nation_hk       VARCHAR(32)  NOT NULL,
    region_hk       VARCHAR(32)  NOT NULL,
    load_date       TIMESTAMP    NOT NULL,
    record_source   VARCHAR(100) NOT NULL
);
CREATE TABLE IF NOT EXISTS postgresql.dds.link_customer_nation (
    link_hk         VARCHAR(32)  NOT NULL,
    customer_hk     VARCHAR(32)  NOT NULL,
    nation_hk       VARCHAR(32)  NOT NULL,
    load_date       TIMESTAMP    NOT NULL,
    record_source   VARCHAR(100) NOT NULL
);
CREATE TABLE IF NOT EXISTS postgresql.dds.link_supplier_nation (
    link_hk         VARCHAR(32)  NOT NULL,
    supplier_hk     VARCHAR(32)  NOT NULL,
    nation_hk       VARCHAR(32)  NOT NULL,
    load_date       TIMESTAMP    NOT NULL,
    record_source   VARCHAR(100) NOT NULL
);
CREATE TABLE IF NOT EXISTS postgresql.dds.link_partsupp (
    link_hk         VARCHAR(32)  NOT NULL,
    part_hk         VARCHAR(32)  NOT NULL,
    supplier_hk     VARCHAR(32)  NOT NULL,
    load_date       TIMESTAMP    NOT NULL,
    record_source   VARCHAR(100) NOT NULL
);
CREATE TABLE IF NOT EXISTS postgresql.dds.link_order_customer (
    link_hk         VARCHAR(32)  NOT NULL,
    order_hk        VARCHAR(32)  NOT NULL,
    customer_hk     VARCHAR(32)  NOT NULL,
    load_date       TIMESTAMP    NOT NULL,
    record_source   VARCHAR(100) NOT NULL
);
CREATE TABLE IF NOT EXISTS postgresql.dds.link_lineitem (
    link_hk         VARCHAR(32)  NOT NULL,
    order_hk        VARCHAR(32)  NOT NULL,
    part_hk         VARCHAR(32)  NOT NULL,
    supplier_hk     VARCHAR(32)  NOT NULL,
    line_number     INTEGER      NOT NULL,
    load_date       TIMESTAMP    NOT NULL,
    record_source   VARCHAR(100) NOT NULL
);

-- -------------------------------------------------------------
-- 4. САТЕЛЛИТЫ
-- -------------------------------------------------------------
CREATE TABLE IF NOT EXISTS postgresql.dds.sat_region (
    region_hk       VARCHAR(32)  NOT NULL,
    load_date       TIMESTAMP    NOT NULL,
    name            VARCHAR(25),
    comment         VARCHAR(152),
    record_source   VARCHAR(100) NOT NULL
);
CREATE TABLE IF NOT EXISTS postgresql.dds.sat_nation (
    nation_hk       VARCHAR(32)  NOT NULL,
    load_date       TIMESTAMP    NOT NULL,
    name            VARCHAR(25),
    comment         VARCHAR(152),
    record_source   VARCHAR(100) NOT NULL
);
CREATE TABLE IF NOT EXISTS postgresql.dds.sat_customer (
    customer_hk     VARCHAR(32)  NOT NULL,
    load_date       TIMESTAMP    NOT NULL,
    name            VARCHAR(25),
    address         VARCHAR(40),
    phone           VARCHAR(15),
    acctbal         DOUBLE,
    mktsegment      VARCHAR(10),
    comment         VARCHAR(117),
    record_source   VARCHAR(100) NOT NULL
);
CREATE TABLE IF NOT EXISTS postgresql.dds.sat_supplier (
    supplier_hk     VARCHAR(32)  NOT NULL,
    load_date       TIMESTAMP    NOT NULL,
    name            VARCHAR(25),
    address         VARCHAR(40),
    phone           VARCHAR(15),
    acctbal         DOUBLE,
    comment         VARCHAR(101),
    record_source   VARCHAR(100) NOT NULL
);
CREATE TABLE IF NOT EXISTS postgresql.dds.sat_part (
    part_hk         VARCHAR(32)  NOT NULL,
    load_date       TIMESTAMP    NOT NULL,
    name            VARCHAR(55),
    mfgr            VARCHAR(25),
    brand           VARCHAR(10),
    type            VARCHAR(25),
    size            INTEGER,
    container       VARCHAR(10),
    retailprice     DOUBLE,
    comment         VARCHAR(23),
    record_source   VARCHAR(100) NOT NULL
);
CREATE TABLE IF NOT EXISTS postgresql.dds.sat_order (
    order_hk        VARCHAR(32)  NOT NULL,
    load_date       TIMESTAMP    NOT NULL,
    orderstatus     VARCHAR(1),
    totalprice      DOUBLE,
    orderdate       DATE,
    orderpriority   VARCHAR(15),
    clerk           VARCHAR(15),
    shippriority    INTEGER,
    comment         VARCHAR(79),
    record_source   VARCHAR(100) NOT NULL
);
CREATE TABLE IF NOT EXISTS postgresql.dds.sat_partsupp (
    link_hk         VARCHAR(32)  NOT NULL,
    load_date       TIMESTAMP    NOT NULL,
    availqty        INTEGER,
    supplycost      DOUBLE,
    comment         VARCHAR(199),
    record_source   VARCHAR(100) NOT NULL
);
CREATE TABLE IF NOT EXISTS postgresql.dds.sat_lineitem (
    link_hk         VARCHAR(32)  NOT NULL,
    load_date       TIMESTAMP    NOT NULL,
    quantity        DOUBLE,
    extendedprice   DOUBLE,
    discount        DOUBLE,
    tax             DOUBLE,
    returnflag      VARCHAR(1),
    linestatus      VARCHAR(1),
    shipdate        DATE,
    commitdate      DATE,
    receiptdate     DATE,
    shipinstruct    VARCHAR(25),
    shipmode        VARCHAR(10),
    comment         VARCHAR(44),
    record_source   VARCHAR(100) NOT NULL
);

-- -------------------------------------------------------------
-- 5. ТЕХНИЧЕСКАЯ ТАБЛИЦА ПАРАМЕТРОВ ETL
-- -------------------------------------------------------------
CREATE TABLE IF NOT EXISTS postgresql.dds.etl_params (
    param_name  VARCHAR(64)  NOT NULL,
    param_value VARCHAR(256) NOT NULL
);

-- -------------------------------------------------------------
-- 6. ПЕРВИЧНАЯ (ПОЛНАЯ) ЗАГРУЗКА
--    Выполняется один раз. Идемпотентно: NOT EXISTS по хеш-ключам.
-- -------------------------------------------------------------

-- 6.1. Хабы
INSERT INTO postgresql.dds.hub_region
SELECT lower(to_hex(md5(to_utf8(cast(regionkey AS varchar))))), regionkey,
       TIMESTAMP '2024-01-01 00:00:00', 'tpch.tiny.region'
FROM tpch.tiny.region r
WHERE NOT EXISTS (SELECT 1 FROM postgresql.dds.hub_region h
                  WHERE h.region_hk = lower(to_hex(md5(to_utf8(cast(r.regionkey AS varchar))))));

INSERT INTO postgresql.dds.hub_nation
SELECT lower(to_hex(md5(to_utf8(cast(nationkey AS varchar))))), nationkey,
       TIMESTAMP '2024-01-01 00:00:00', 'tpch.tiny.nation'
FROM tpch.tiny.nation n
WHERE NOT EXISTS (SELECT 1 FROM postgresql.dds.hub_nation h
                  WHERE h.nation_hk = lower(to_hex(md5(to_utf8(cast(n.nationkey AS varchar))))));

INSERT INTO postgresql.dds.hub_customer
SELECT lower(to_hex(md5(to_utf8(cast(custkey AS varchar))))), custkey,
       TIMESTAMP '2024-01-01 00:00:00', 'tpch.tiny.customer'
FROM tpch.tiny.customer c
WHERE NOT EXISTS (SELECT 1 FROM postgresql.dds.hub_customer h
                  WHERE h.customer_hk = lower(to_hex(md5(to_utf8(cast(c.custkey AS varchar))))));

INSERT INTO postgresql.dds.hub_supplier
SELECT lower(to_hex(md5(to_utf8(cast(suppkey AS varchar))))), suppkey,
       TIMESTAMP '2024-01-01 00:00:00', 'tpch.tiny.supplier'
FROM tpch.tiny.supplier s
WHERE NOT EXISTS (SELECT 1 FROM postgresql.dds.hub_supplier h
                  WHERE h.supplier_hk = lower(to_hex(md5(to_utf8(cast(s.suppkey AS varchar))))));

INSERT INTO postgresql.dds.hub_part
SELECT lower(to_hex(md5(to_utf8(cast(partkey AS varchar))))), partkey,
       TIMESTAMP '2024-01-01 00:00:00', 'tpch.tiny.part'
FROM tpch.tiny.part p
WHERE NOT EXISTS (SELECT 1 FROM postgresql.dds.hub_part h
                  WHERE h.part_hk = lower(to_hex(md5(to_utf8(cast(p.partkey AS varchar))))));

INSERT INTO postgresql.dds.hub_order
SELECT lower(to_hex(md5(to_utf8(cast(orderkey AS varchar))))), orderkey,
       TIMESTAMP '2024-01-01 00:00:00', 'tpch.tiny.orders'
FROM tpch.tiny.orders o
WHERE NOT EXISTS (SELECT 1 FROM postgresql.dds.hub_order h
                  WHERE h.order_hk = lower(to_hex(md5(to_utf8(cast(o.orderkey AS varchar))))));

-- 6.2. Линки
INSERT INTO postgresql.dds.link_nation_region
SELECT lower(to_hex(md5(to_utf8(n.nation_hk || '|' || r.region_hk)))),
       n.nation_hk, r.region_hk,
       TIMESTAMP '2024-01-01 00:00:00', 'tpch.tiny.nation'
FROM (SELECT lower(to_hex(md5(to_utf8(cast(nationkey AS varchar))))) AS nation_hk, regionkey
      FROM tpch.tiny.nation) n
JOIN (SELECT lower(to_hex(md5(to_utf8(cast(regionkey AS varchar))))) AS region_hk, regionkey
      FROM tpch.tiny.region) r ON n.regionkey = r.regionkey
WHERE NOT EXISTS (SELECT 1 FROM postgresql.dds.link_nation_region l
                  WHERE l.link_hk = lower(to_hex(md5(to_utf8(n.nation_hk || '|' || r.region_hk)))));

INSERT INTO postgresql.dds.link_customer_nation
SELECT lower(to_hex(md5(to_utf8(c.customer_hk || '|' || n.nation_hk)))),
       c.customer_hk, n.nation_hk,
       TIMESTAMP '2024-01-01 00:00:00', 'tpch.tiny.customer'
FROM (SELECT lower(to_hex(md5(to_utf8(cast(custkey AS varchar))))) AS customer_hk, nationkey
      FROM tpch.tiny.customer) c
JOIN (SELECT lower(to_hex(md5(to_utf8(cast(nationkey AS varchar))))) AS nation_hk, nationkey
      FROM tpch.tiny.nation) n ON c.nationkey = n.nationkey
WHERE NOT EXISTS (SELECT 1 FROM postgresql.dds.link_customer_nation l
                  WHERE l.link_hk = lower(to_hex(md5(to_utf8(c.customer_hk || '|' || n.nation_hk)))));

INSERT INTO postgresql.dds.link_supplier_nation
SELECT lower(to_hex(md5(to_utf8(s.supplier_hk || '|' || n.nation_hk)))),
       s.supplier_hk, n.nation_hk,
       TIMESTAMP '2024-01-01 00:00:00', 'tpch.tiny.supplier'
FROM (SELECT lower(to_hex(md5(to_utf8(cast(suppkey AS varchar))))) AS supplier_hk, nationkey
      FROM tpch.tiny.supplier) s
JOIN (SELECT lower(to_hex(md5(to_utf8(cast(nationkey AS varchar))))) AS nation_hk, nationkey
      FROM tpch.tiny.nation) n ON s.nationkey = n.nationkey
WHERE NOT EXISTS (SELECT 1 FROM postgresql.dds.link_supplier_nation l
                  WHERE l.link_hk = lower(to_hex(md5(to_utf8(s.supplier_hk || '|' || n.nation_hk)))));

INSERT INTO postgresql.dds.link_partsupp
SELECT lower(to_hex(md5(to_utf8(p.part_hk || '|' || s.supplier_hk)))),
       p.part_hk, s.supplier_hk,
       TIMESTAMP '2024-01-01 00:00:00', 'tpch.tiny.partsupp'
FROM tpch.tiny.partsupp ps
JOIN (SELECT lower(to_hex(md5(to_utf8(cast(partkey AS varchar))))) AS part_hk, partkey
      FROM tpch.tiny.part) p ON ps.partkey = p.partkey
JOIN (SELECT lower(to_hex(md5(to_utf8(cast(suppkey AS varchar))))) AS supplier_hk, suppkey
      FROM tpch.tiny.supplier) s ON ps.suppkey = s.suppkey
WHERE NOT EXISTS (SELECT 1 FROM postgresql.dds.link_partsupp l
                  WHERE l.link_hk = lower(to_hex(md5(to_utf8(p.part_hk || '|' || s.supplier_hk)))));

INSERT INTO postgresql.dds.link_order_customer
SELECT lower(to_hex(md5(to_utf8(o.order_hk || '|' || c.customer_hk)))),
       o.order_hk, c.customer_hk,
       TIMESTAMP '2024-01-01 00:00:00', 'tpch.tiny.orders'
FROM (SELECT lower(to_hex(md5(to_utf8(cast(orderkey AS varchar))))) AS order_hk, custkey
      FROM tpch.tiny.orders) o
JOIN (SELECT lower(to_hex(md5(to_utf8(cast(custkey AS varchar))))) AS customer_hk, custkey
      FROM tpch.tiny.customer) c ON o.custkey = c.custkey
WHERE NOT EXISTS (SELECT 1 FROM postgresql.dds.link_order_customer l
                  WHERE l.link_hk = lower(to_hex(md5(to_utf8(o.order_hk || '|' || c.customer_hk)))));

INSERT INTO postgresql.dds.link_lineitem
SELECT lower(to_hex(md5(to_utf8(
           l.order_hk || '|' || l.part_hk || '|' || l.supplier_hk || '|' || cast(l.linenumber AS varchar))))),
       l.order_hk, l.part_hk, l.supplier_hk, l.linenumber,
       TIMESTAMP '2024-01-01 00:00:00', 'tpch.tiny.lineitem'
FROM (SELECT orderkey, partkey, suppkey, linenumber,
             lower(to_hex(md5(to_utf8(cast(orderkey AS varchar))))) AS order_hk,
             lower(to_hex(md5(to_utf8(cast(partkey  AS varchar))))) AS part_hk,
             lower(to_hex(md5(to_utf8(cast(suppkey  AS varchar))))) AS supplier_hk
      FROM tpch.tiny.lineitem) l
WHERE NOT EXISTS (SELECT 1 FROM postgresql.dds.link_lineitem x
                  WHERE x.link_hk = lower(to_hex(md5(to_utf8(
                      l.order_hk || '|' || l.part_hk || '|' || l.supplier_hk || '|' || cast(l.linenumber AS varchar))))));

-- 6.3. Сателлиты
INSERT INTO postgresql.dds.sat_region
SELECT lower(to_hex(md5(to_utf8(cast(regionkey AS varchar))))),
       TIMESTAMP '2024-01-01 00:00:00', name, comment, 'tpch.tiny.region'
FROM tpch.tiny.region r
WHERE NOT EXISTS (SELECT 1 FROM postgresql.dds.sat_region s
                  WHERE s.region_hk = lower(to_hex(md5(to_utf8(cast(r.regionkey AS varchar)))))
                    AND s.load_date = TIMESTAMP '2024-01-01 00:00:00');

INSERT INTO postgresql.dds.sat_nation
SELECT lower(to_hex(md5(to_utf8(cast(nationkey AS varchar))))),
       TIMESTAMP '2024-01-01 00:00:00', name, comment, 'tpch.tiny.nation'
FROM tpch.tiny.nation n
WHERE NOT EXISTS (SELECT 1 FROM postgresql.dds.sat_nation s
                  WHERE s.nation_hk = lower(to_hex(md5(to_utf8(cast(n.nationkey AS varchar)))))
                    AND s.load_date = TIMESTAMP '2024-01-01 00:00:00');

INSERT INTO postgresql.dds.sat_customer
SELECT lower(to_hex(md5(to_utf8(cast(custkey AS varchar))))),
       TIMESTAMP '2024-01-01 00:00:00',
       name, address, phone, acctbal, mktsegment, comment, 'tpch.tiny.customer'
FROM tpch.tiny.customer c
WHERE NOT EXISTS (SELECT 1 FROM postgresql.dds.sat_customer s
                  WHERE s.customer_hk = lower(to_hex(md5(to_utf8(cast(c.custkey AS varchar)))))
                    AND s.load_date = TIMESTAMP '2024-01-01 00:00:00');

INSERT INTO postgresql.dds.sat_supplier
SELECT lower(to_hex(md5(to_utf8(cast(suppkey AS varchar))))),
       TIMESTAMP '2024-01-01 00:00:00',
       name, address, phone, acctbal, comment, 'tpch.tiny.supplier'
FROM tpch.tiny.supplier s
WHERE NOT EXISTS (SELECT 1 FROM postgresql.dds.sat_supplier x
                  WHERE x.supplier_hk = lower(to_hex(md5(to_utf8(cast(s.suppkey AS varchar)))))
                    AND x.load_date = TIMESTAMP '2024-01-01 00:00:00');

INSERT INTO postgresql.dds.sat_part
SELECT lower(to_hex(md5(to_utf8(cast(partkey AS varchar))))),
       TIMESTAMP '2024-01-01 00:00:00',
       name, mfgr, brand, type, size, container, retailprice, comment, 'tpch.tiny.part'
FROM tpch.tiny.part p
WHERE NOT EXISTS (SELECT 1 FROM postgresql.dds.sat_part s
                  WHERE s.part_hk = lower(to_hex(md5(to_utf8(cast(p.partkey AS varchar)))))
                    AND s.load_date = TIMESTAMP '2024-01-01 00:00:00');

INSERT INTO postgresql.dds.sat_order
SELECT lower(to_hex(md5(to_utf8(cast(orderkey AS varchar))))),
       TIMESTAMP '2024-01-01 00:00:00',
       orderstatus, totalprice, orderdate, orderpriority, clerk, shippriority, comment,
       'tpch.tiny.orders'
FROM tpch.tiny.orders o
WHERE NOT EXISTS (SELECT 1 FROM postgresql.dds.sat_order s
                  WHERE s.order_hk = lower(to_hex(md5(to_utf8(cast(o.orderkey AS varchar)))))
                    AND s.load_date = TIMESTAMP '2024-01-01 00:00:00');

INSERT INTO postgresql.dds.sat_partsupp
SELECT lower(to_hex(md5(to_utf8(
           lower(to_hex(md5(to_utf8(cast(ps.partkey AS varchar))))) || '|' ||
           lower(to_hex(md5(to_utf8(cast(ps.suppkey AS varchar))))))))),
       TIMESTAMP '2024-01-01 00:00:00', availqty, supplycost, comment, 'tpch.tiny.partsupp'
FROM tpch.tiny.partsupp ps
WHERE NOT EXISTS (SELECT 1 FROM postgresql.dds.sat_partsupp s
                  WHERE s.link_hk = lower(to_hex(md5(to_utf8(
                        lower(to_hex(md5(to_utf8(cast(ps.partkey AS varchar))))) || '|' ||
                        lower(to_hex(md5(to_utf8(cast(ps.suppkey AS varchar)))))))))
                    AND s.load_date = TIMESTAMP '2024-01-01 00:00:00');

INSERT INTO postgresql.dds.sat_lineitem
SELECT lower(to_hex(md5(to_utf8(
           lower(to_hex(md5(to_utf8(cast(l.orderkey AS varchar))))) || '|' ||
           lower(to_hex(md5(to_utf8(cast(l.partkey  AS varchar))))) || '|' ||
           lower(to_hex(md5(to_utf8(cast(l.suppkey  AS varchar))))) || '|' ||
           cast(l.linenumber AS varchar))))),
       TIMESTAMP '2024-01-01 00:00:00',
       quantity, extendedprice, discount, tax, returnflag, linestatus,
       shipdate, commitdate, receiptdate, shipinstruct, shipmode, comment,
       'tpch.tiny.lineitem'
FROM tpch.tiny.lineitem l
WHERE NOT EXISTS (SELECT 1 FROM postgresql.dds.sat_lineitem s
                  WHERE s.link_hk = lower(to_hex(md5(to_utf8(
                        lower(to_hex(md5(to_utf8(cast(l.orderkey AS varchar))))) || '|' ||
                        lower(to_hex(md5(to_utf8(cast(l.partkey  AS varchar))))) || '|' ||
                        lower(to_hex(md5(to_utf8(cast(l.suppkey  AS varchar))))) || '|' ||
                        cast(l.linenumber AS varchar)))))
                    AND s.load_date = TIMESTAMP '2024-01-01 00:00:00');

-- -------------------------------------------------------------
-- 7. ЗАГРУЗКА ЗА ДЕНЬ (ПАРАМЕТРИЗОВАННАЯ)
--    Перед запуском задайте дату:
-- -------------------------------------------------------------
DELETE FROM postgresql.dds.etl_params WHERE param_name = 'load_day';
INSERT INTO postgresql.dds.etl_params VALUES ('load_day', '1998-01-01');  -- <-- дата дня

-- 7.1. Хабы за день
INSERT INTO postgresql.dds.hub_order
WITH p AS (SELECT cast(param_value AS DATE) AS load_day FROM postgresql.dds.etl_params WHERE param_name='load_day')
SELECT lower(to_hex(md5(to_utf8(cast(o.orderkey AS varchar))))), o.orderkey, current_timestamp, 'tpch.tiny.orders'
FROM tpch.tiny.orders o, p
WHERE o.orderdate = p.load_day
  AND NOT EXISTS (SELECT 1 FROM postgresql.dds.hub_order h
                  WHERE h.order_hk = lower(to_hex(md5(to_utf8(cast(o.orderkey AS varchar))))));

INSERT INTO postgresql.dds.hub_customer
WITH p AS (SELECT cast(param_value AS DATE) AS load_day FROM postgresql.dds.etl_params WHERE param_name='load_day'),
day_orders AS (SELECT o.custkey FROM tpch.tiny.orders o, p WHERE o.orderdate = p.load_day)
SELECT lower(to_hex(md5(to_utf8(cast(c.custkey AS varchar))))), c.custkey, current_timestamp, 'tpch.tiny.customer'
FROM tpch.tiny.customer c
WHERE c.custkey IN (SELECT custkey FROM day_orders)
  AND NOT EXISTS (SELECT 1 FROM postgresql.dds.hub_customer h
                  WHERE h.customer_hk = lower(to_hex(md5(to_utf8(cast(c.custkey AS varchar))))));

INSERT INTO postgresql.dds.hub_part
WITH p AS (SELECT cast(param_value AS DATE) AS load_day FROM postgresql.dds.etl_params WHERE param_name='load_day'),
day_orders AS (SELECT o.orderkey FROM tpch.tiny.orders o, p WHERE o.orderdate = p.load_day),
day_parts AS (SELECT DISTINCT l.partkey FROM tpch.tiny.lineitem l WHERE l.orderkey IN (SELECT orderkey FROM day_orders))
SELECT lower(to_hex(md5(to_utf8(cast(pt.partkey AS varchar))))), pt.partkey, current_timestamp, 'tpch.tiny.part'
FROM tpch.tiny.part pt
WHERE pt.partkey IN (SELECT partkey FROM day_parts)
  AND NOT EXISTS (SELECT 1 FROM postgresql.dds.hub_part h
                  WHERE h.part_hk = lower(to_hex(md5(to_utf8(cast(pt.partkey AS varchar))))));

INSERT INTO postgresql.dds.hub_supplier
WITH p AS (SELECT cast(param_value AS DATE) AS load_day FROM postgresql.dds.etl_params WHERE param_name='load_day'),
day_orders AS (SELECT o.orderkey FROM tpch.tiny.orders o, p WHERE o.orderdate = p.load_day),
day_suppliers AS (SELECT DISTINCT l.suppkey FROM tpch.tiny.lineitem l WHERE l.orderkey IN (SELECT orderkey FROM day_orders))
SELECT lower(to_hex(md5(to_utf8(cast(s.suppkey AS varchar))))), s.suppkey, current_timestamp, 'tpch.tiny.supplier'
FROM tpch.tiny.supplier s
WHERE s.suppkey IN (SELECT suppkey FROM day_suppliers)
  AND NOT EXISTS (SELECT 1 FROM postgresql.dds.hub_supplier h
                  WHERE h.supplier_hk = lower(to_hex(md5(to_utf8(cast(s.suppkey AS varchar))))));

-- 7.2. Линки за день
INSERT INTO postgresql.dds.link_order_customer
WITH p AS (SELECT cast(param_value AS DATE) AS load_day FROM postgresql.dds.etl_params WHERE param_name='load_day'),
day_orders AS (SELECT o.orderkey, o.custkey FROM tpch.tiny.orders o, p WHERE o.orderdate = p.load_day)
SELECT lower(to_hex(md5(to_utf8(
           lower(to_hex(md5(to_utf8(cast(d.orderkey AS varchar))))) || '|' ||
           lower(to_hex(md5(to_utf8(cast(d.custkey  AS varchar))))))))),
       lower(to_hex(md5(to_utf8(cast(d.orderkey AS varchar))))),
       lower(to_hex(md5(to_utf8(cast(d.custkey  AS varchar))))),
       current_timestamp, 'tpch.tiny.orders'
FROM day_orders d
WHERE NOT EXISTS (SELECT 1 FROM postgresql.dds.link_order_customer l
                  WHERE l.link_hk = lower(to_hex(md5(to_utf8(
                        lower(to_hex(md5(to_utf8(cast(d.orderkey AS varchar))))) || '|' ||
                        lower(to_hex(md5(to_utf8(cast(d.custkey  AS varchar))))))))));

INSERT INTO postgresql.dds.link_lineitem
WITH p AS (SELECT cast(param_value AS DATE) AS load_day FROM postgresql.dds.etl_params WHERE param_name='load_day'),
day_orders AS (SELECT o.orderkey FROM tpch.tiny.orders o, p WHERE o.orderdate = p.load_day),
day_lines AS (SELECT l.orderkey, l.partkey, l.suppkey, l.linenumber
              FROM tpch.tiny.lineitem l WHERE l.orderkey IN (SELECT orderkey FROM day_orders))
SELECT lower(to_hex(md5(to_utf8(
           lower(to_hex(md5(to_utf8(cast(d.orderkey  AS varchar))))) || '|' ||
           lower(to_hex(md5(to_utf8(cast(d.partkey   AS varchar))))) || '|' ||
           lower(to_hex(md5(to_utf8(cast(d.suppkey   AS varchar))))) || '|' ||
           cast(d.linenumber AS varchar))))),
       lower(to_hex(md5(to_utf8(cast(d.orderkey AS varchar))))),
       lower(to_hex(md5(to_utf8(cast(d.partkey  AS varchar))))),
       lower(to_hex(md5(to_utf8(cast(d.suppkey  AS varchar))))),
       d.linenumber, current_timestamp, 'tpch.tiny.lineitem'
FROM day_lines d
WHERE NOT EXISTS (SELECT 1 FROM postgresql.dds.link_lineitem x
                  WHERE x.link_hk = lower(to_hex(md5(to_utf8(
                        lower(to_hex(md5(to_utf8(cast(d.orderkey AS varchar))))) || '|' ||
                        lower(to_hex(md5(to_utf8(cast(d.partkey  AS varchar))))) || '|' ||
                        lower(to_hex(md5(to_utf8(cast(d.suppkey  AS varchar))))) || '|' ||
                        cast(d.linenumber AS varchar))))));

-- 7.3. Сателлиты за день
INSERT INTO postgresql.dds.sat_order
WITH p AS (SELECT cast(param_value AS DATE) AS load_day FROM postgresql.dds.etl_params WHERE param_name='load_day')
SELECT lower(to_hex(md5(to_utf8(cast(o.orderkey AS varchar))))), current_timestamp,
       o.orderstatus, o.totalprice, o.orderdate, o.orderpriority, o.clerk, o.shippriority, o.comment,
       'tpch.tiny.orders'
FROM tpch.tiny.orders o, p
WHERE o.orderdate = p.load_day
  AND NOT EXISTS (SELECT 1 FROM postgresql.dds.sat_order s
                  WHERE s.order_hk = lower(to_hex(md5(to_utf8(cast(o.orderkey AS varchar)))))
                    AND s.orderstatus   IS NOT DISTINCT FROM o.orderstatus
                    AND s.totalprice    IS NOT DISTINCT FROM o.totalprice
                    AND s.orderdate     IS NOT DISTINCT FROM o.orderdate
                    AND s.orderpriority IS NOT DISTINCT FROM o.orderpriority
                    AND s.clerk         IS NOT DISTINCT FROM o.clerk
                    AND s.shippriority  IS NOT DISTINCT FROM o.shippriority
                    AND s.comment       IS NOT DISTINCT FROM o.comment);

INSERT INTO postgresql.dds.sat_lineitem
WITH p AS (SELECT cast(param_value AS DATE) AS load_day FROM postgresql.dds.etl_params WHERE param_name='load_day'),
day_orders AS (SELECT o.orderkey FROM tpch.tiny.orders o, p WHERE o.orderdate = p.load_day)
SELECT lower(to_hex(md5(to_utf8(
           lower(to_hex(md5(to_utf8(cast(l.orderkey AS varchar))))) || '|' ||
           lower(to_hex(md5(to_utf8(cast(l.partkey  AS varchar))))) || '|' ||
           lower(to_hex(md5(to_utf8(cast(l.suppkey  AS varchar))))) || '|' ||
           cast(l.linenumber AS varchar))))),
       current_timestamp,
       l.quantity, l.extendedprice, l.discount, l.tax, l.returnflag, l.linestatus,
       l.shipdate, l.commitdate, l.receiptdate, l.shipinstruct, l.shipmode, l.comment,
       'tpch.tiny.lineitem'
FROM tpch.tiny.lineitem l
WHERE l.orderkey IN (SELECT orderkey FROM day_orders)
  AND NOT EXISTS (SELECT 1 FROM postgresql.dds.sat_lineitem s
                  WHERE s.link_hk = lower(to_hex(md5(to_utf8(
                          lower(to_hex(md5(to_utf8(cast(l.orderkey AS varchar))))) || '|' ||
                          lower(to_hex(md5(to_utf8(cast(l.partkey  AS varchar))))) || '|' ||
                          lower(to_hex(md5(to_utf8(cast(l.suppkey  AS varchar))))) || '|' ||
                          cast(l.linenumber AS varchar)))))
                    AND s.quantity      IS NOT DISTINCT FROM l.quantity
                    AND s.extendedprice IS NOT DISTINCT FROM l.extendedprice
                    AND s.discount      IS NOT DISTINCT FROM l.discount
                    AND s.tax           IS NOT DISTINCT FROM l.tax
                    AND s.returnflag    IS NOT DISTINCT FROM l.returnflag
                    AND s.linestatus    IS NOT DISTINCT FROM l.linestatus
                    AND s.shipdate      IS NOT DISTINCT FROM l.shipdate
                    AND s.commitdate    IS NOT DISTINCT FROM l.commitdate
                    AND s.receiptdate   IS NOT DISTINCT FROM l.receiptdate
                    AND s.shipinstruct  IS NOT DISTINCT FROM l.shipinstruct
                    AND s.shipmode      IS NOT DISTINCT FROM l.shipmode
                    AND s.comment       IS NOT DISTINCT FROM l.comment);

INSERT INTO postgresql.dds.sat_customer
WITH p AS (SELECT cast(param_value AS DATE) AS load_day FROM postgresql.dds.etl_params WHERE param_name='load_day'),
day_customers AS (SELECT DISTINCT o.custkey FROM tpch.tiny.orders o, p WHERE o.orderdate = p.load_day)
SELECT lower(to_hex(md5(to_utf8(cast(c.custkey AS varchar))))), current_timestamp,
       c.name, c.address, c.phone, c.acctbal, c.mktsegment, c.comment, 'tpch.tiny.customer'
FROM tpch.tiny.customer c
WHERE c.custkey IN (SELECT custkey FROM day_customers)
  AND NOT EXISTS (SELECT 1 FROM postgresql.dds.sat_customer s
                  WHERE s.customer_hk = lower(to_hex(md5(to_utf8(cast(c.custkey AS varchar)))))
                    AND s.name       IS NOT DISTINCT FROM c.name
                    AND s.address    IS NOT DISTINCT FROM c.address
                    AND s.phone      IS NOT DISTINCT FROM c.phone
                    AND s.acctbal    IS NOT DISTINCT FROM c.acctbal
                    AND s.mktsegment IS NOT DISTINCT FROM c.mktsegment
                    AND s.comment    IS NOT DISTINCT FROM c.comment);

INSERT INTO postgresql.dds.sat_part
WITH p AS (SELECT cast(param_value AS DATE) AS load_day FROM postgresql.dds.etl_params WHERE param_name='load_day'),
day_orders AS (SELECT o.orderkey FROM tpch.tiny.orders o, p WHERE o.orderdate = p.load_day),
day_parts AS (SELECT DISTINCT l.partkey FROM tpch.tiny.lineitem l WHERE l.orderkey IN (SELECT orderkey FROM day_orders))
SELECT lower(to_hex(md5(to_utf8(cast(pt.partkey AS varchar))))), current_timestamp,
       pt.name, pt.mfgr, pt.brand, pt.type, pt.size, pt.container, pt.retailprice, pt.comment,
       'tpch.tiny.part'
FROM tpch.tiny.part pt
WHERE pt.partkey IN (SELECT partkey FROM day_parts)
  AND NOT EXISTS (SELECT 1 FROM postgresql.dds.sat_part s
                  WHERE s.part_hk = lower(to_hex(md5(to_utf8(cast(pt.partkey AS varchar)))))
                    AND s.name        IS NOT DISTINCT FROM pt.name
                    AND s.mfgr        IS NOT DISTINCT FROM pt.mfgr
                    AND s.brand       IS NOT DISTINCT FROM pt.brand
                    AND s.type        IS NOT DISTINCT FROM pt.type
                    AND s.size        IS NOT DISTINCT FROM pt.size
                    AND s.container   IS NOT DISTINCT FROM pt.container
                    AND s.retailprice IS NOT DISTINCT FROM pt.retailprice
                    AND s.comment     IS NOT DISTINCT FROM pt.comment);

INSERT INTO postgresql.dds.sat_supplier
WITH p AS (SELECT cast(param_value AS DATE) AS load_day FROM postgresql.dds.etl_params WHERE param_name='load_day'),
day_orders AS (SELECT o.orderkey FROM tpch.tiny.orders o, p WHERE o.orderdate = p.load_day),
day_suppliers AS (SELECT DISTINCT l.suppkey FROM tpch.tiny.lineitem l WHERE l.orderkey IN (SELECT orderkey FROM day_orders))
SELECT lower(to_hex(md5(to_utf8(cast(s.suppkey AS varchar))))), current_timestamp,
       s.name, s.address, s.phone, s.acctbal, s.comment, 'tpch.tiny.supplier'
FROM tpch.tiny.supplier s
WHERE s.suppkey IN (SELECT suppkey FROM day_suppliers)
  AND NOT EXISTS (SELECT 1 FROM postgresql.dds.sat_supplier x
                  WHERE x.supplier_hk = lower(to_hex(md5(to_utf8(cast(s.suppkey AS varchar)))))
                    AND x.name    IS NOT DISTINCT FROM s.name
                    AND x.address IS NOT DISTINCT FROM s.address
                    AND x.phone   IS NOT DISTINCT FROM s.phone
                    AND x.acctbal IS NOT DISTINCT FROM s.acctbal
                    AND x.comment IS NOT DISTINCT FROM s.comment);

-- -------------------------------------------------------------
-- 8. ПРОВЕРКИ
-- -------------------------------------------------------------
SELECT 'hub_region' AS hub, count(*) AS cnt FROM postgresql.dds.hub_region
UNION ALL SELECT 'hub_nation', count(*) FROM postgresql.dds.hub_nation
UNION ALL SELECT 'hub_customer', count(*) FROM postgresql.dds.hub_customer
UNION ALL SELECT 'hub_supplier', count(*) FROM postgresql.dds.hub_supplier
UNION ALL SELECT 'hub_part', count(*) FROM postgresql.dds.hub_part
UNION ALL SELECT 'hub_order', count(*) FROM postgresql.dds.hub_order
UNION ALL SELECT 'link_nation_region', count(*) FROM postgresql.dds.link_nation_region
UNION ALL SELECT 'link_customer_nation', count(*) FROM postgresql.dds.link_customer_nation
UNION ALL SELECT 'link_supplier_nation', count(*) FROM postgresql.dds.link_supplier_nation
UNION ALL SELECT 'link_partsupp', count(*) FROM postgresql.dds.link_partsupp
UNION ALL SELECT 'link_order_customer', count(*) FROM postgresql.dds.link_order_customer
UNION ALL SELECT 'link_lineitem', count(*) FROM postgresql.dds.link_lineitem
UNION ALL SELECT 'sat_region', count(*) FROM postgresql.dds.sat_region
UNION ALL SELECT 'sat_nation', count(*) FROM postgresql.dds.sat_nation
UNION ALL SELECT 'sat_customer', count(*) FROM postgresql.dds.sat_customer
UNION ALL SELECT 'sat_supplier', count(*) FROM postgresql.dds.sat_supplier
UNION ALL SELECT 'sat_part', count(*) FROM postgresql.dds.sat_part
UNION ALL SELECT 'sat_order', count(*) FROM postgresql.dds.sat_order
UNION ALL SELECT 'sat_partsupp', count(*) FROM postgresql.dds.sat_partsupp
UNION ALL SELECT 'sat_lineitem', count(*) FROM postgresql.dds.sat_lineitem;
