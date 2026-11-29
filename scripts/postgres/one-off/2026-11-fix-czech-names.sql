-- One-off fix: Czech letters in stock names.
-- FinSharp.PragueStockExchange up to 0.0.4-alpha.1 read the exchange's Windows-1250 CSV files as ASCII,
-- so every Czech letter was stored as "?" ("KOMER?N? BANKA"). 0.0.4-alpha.2 decodes them correctly.
-- Run this only after pse-api runs on 0.0.4-alpha.2 or later, otherwise new days still get "?" names.
--
-- The correct names come from the exchange's own files: for each (ISIN, stored name) the AK file of the
-- first and of the last day with that name was decoded as Windows-1250, and the decoded name had to turn
-- into the stored one when its non-ASCII letters are replaced by "?". All 74 names matched on both days
-- (72871 trade rows up to 2026-11-27, 57 stocks).
--
-- Back up first:
--   pg_dump -Fc -d pse -f pse-before-czech-names.dump
-- Run:
--   psql -v ON_ERROR_STOP=1 -d pse -f 2026-11-fix-czech-names.sql

\set ON_ERROR_STOP on
BEGIN;

CREATE TEMP TABLE name_fix (isin text NOT NULL, stored text NOT NULL, fixed text NOT NULL, rows_seen int NOT NULL) ON COMMIT DROP;
INSERT INTO name_fix (isin, stored, fixed, rows_seen) VALUES
    ('CS0008418869', 'PHILIP MORRIS ?R', 'PHILIP MORRIS ČR', 3409),
    ('CS0008446753', 'J?CHYMOV PM', 'JÁCHYMOV PM', 1463),
    ('CZ0002000623', 'HZL ?S 4,75/15', 'HZL ČS 4,75/15', 670),
    ('CZ0002000656', 'HZL ?MHB VAR/15', 'HZL ČMHB VAR/15', 684),
    ('CZ0002000755', 'HZL ?S 4,80/16', 'HZL ČS 4,80/16', 762),
    ('CZ0002000904', 'HZL ?S 3,65/14', 'HZL ČS 3,65/14', 430),
    ('CZ0002001068', 'HZL ?S 4,50/15', 'HZL ČS 4,50/15', 669),
    ('CZ0002001084', 'HZL ?S VAR/14', 'HZL ČS VAR/14', 352),
    ('CZ0002001134', 'HZL ?S VAR/17', 'HZL ČS VAR/17', 1134),
    ('CZ0002001191', 'HZL ?S VAR/22', 'HZL ČS VAR/22', 2426),
    ('CZ0002001274', 'HZL ?S VAR/14', 'HZL ČS VAR/14', 440),
    ('CZ0002001282', 'HZL ?S 5,90/17', 'HZL ČS 5,90/17', 1192),
    ('CZ0002001407', 'HZL ?S VAR/22', 'HZL ČS VAR/22', 2469),
    ('CZ0002001415', 'HZL ?S 6,15/23', 'HZL ČS 6,15/23', 2709),
    ('CZ0002001423', 'HZL ?S 5,85/17', 'HZL ČS 5,85/17', 1214),
    ('CZ0002010267', 'HZL ?S 4,875/31', 'HZL ČS 4,875/31', 1),
    ('CZ0003501058', '?EZ VAR/14', 'ČEZ VAR/14', 245),
    ('CZ0003501603', 'DALKIA ?R 4,24/15', 'DALKIA ČR 4,24/15', 691),
    ('CZ0003501736', 'CETELEM ?R VAR/14', 'CETELEM ČR VAR/14', 317),
    ('CZ0003510844', 'CETELEM  ?R VAR/16', 'CETELEM  ČR VAR/16', 728),
    ('CZ0003510885', '?ESK? DR?HY VAR/18', 'ČESKÉ DRÁHY VAR/18', 1229),
    ('CZ0003511529', 'CETELEM ?R VAR/19', 'CETELEM ČR VAR/19', 1226),
    ('CZ0003513533', '?.ZBROJOVKA VAR/22', 'Č.ZBROJOVKA VAR/22', 1481),
    ('CZ0003515033', '?EPS 0,25/21', 'ČEPS 0,25/21', 1228),
    ('CZ0003515611', '?D CARGO 1,26/23', 'ČD CARGO 1,26/23', 1732),
    ('CZ0003519456', '?D CARGO 2,55/25', 'ČD CARGO 2,55/25', 1660),
    ('CZ0003522617', 'PRA?SK? SL.1,94/26', 'PRAŽSKÉ SL.1,94/26', 109),
    ('CZ0003532590', 'BABI?KIN D.5,75/25', 'BABIČKIN D.5,75/25', 854),
    ('CZ0003532590', 'BABI?KIN D.9,50/26', 'BABIČKIN D.9,50/26', 249),
    ('CZ0003542458', '?SNF SICAV VAR/26', 'ČSNF SICAV VAR/26', 638),
    ('CZ0003542466', '?SNF SICAV 7,80/26', 'ČSNF SICAV 7,80/26', 638),
    ('CZ0003548893', '?SNF SICAV 8,30/27', 'ČSNF SICAV 8,30/27', 582),
    ('CZ0003548901', '?SNF SICAV 9,00/26', 'ČSNF SICAV 9,00/26', 582),
    ('CZ0003548919', '?SNF SICAV 6,90/27', 'ČSNF SICAV 6,90/27', 582),
    ('CZ0003548927', '?SNF SICAV 9,00/25', 'ČSNF SICAV 9,00/25', 423),
    ('CZ0003562340', '?S DR?HY 5,50/29', 'ČS DRÁHY 5,50/29', 536),
    ('CZ0003562555', '?ANTOVKA F 8,00/28', 'ŠANTOVKA F 8,00/28', 534),
    ('CZ0003701054', '?S KOMB/17', 'ČS KOMB/17', 1155),
    ('CZ0003701062', '?S KOMB/13', 'ČS KOMB/13', 177),
    ('CZ0003701799', '?SOB VAR/18', 'ČSOB VAR/18', 812),
    ('CZ0003702276', 'W?ST.ST.SP.VAR/20', 'WÜST.ST.SP.VAR/20', 497),
    ('CZ0003702359', '?S 3,00/13', 'ČS 3,00/13', 45),
    ('CZ0003702367', '?S VAR/13', 'ČS VAR/13', 45),
    ('CZ0003703555', '?P 1,83/17', 'ČP 1,83/17', 1218),
    ('CZ0003707291', '?S 7,41/27', 'ČS 7,41/27', 908),
    ('CZ0003707689', '?SNF SICAV 8,10/26', 'ČSNF SICAV 8,10/26', 638),
    ('CZ0005084459', 'SM PLYN?RENSK?', 'SM PLYNÁRENSKÁ', 134),
    ('CZ0005092551', 'V? PLYN?RENSK?', 'VČ PLYNÁRENSKÁ', 135),
    ('CZ0005092858', 'SPOLEK CH.HUT.V?R.', 'SPOLEK CH.HUT.VÝR.', 307),
    ('CZ0005112300', '?EZ', 'ČEZ', 3409),
    ('CZ0005138826', 'MMCIT?', 'MMCITÉ', 761),
    ('CZ0008019106', 'KOMER?N? BANKA', 'KOMERČNÍ BANKA', 3409),
    ('CZ0008041381', 'BUD?JOVICK? IFPZK', 'BUDĚJOVICKÁ IFPZK', 2909),
    ('CZ0008041423', 'IMP?SD IFPZK', 'IMPŽSD IFPZK', 172),
    ('CZ0008041704', '1POD IMP?SD IFPZK', '1POD IMPŽSD IFPZK', 531),
    ('CZ0008041712', '2POD IMP?SD IFPZK', '2POD IMPŽSD IFPZK', 531),
    ('CZ0008041720', '3POD IMP?SD IFPZK', '3POD IMPŽSD IFPZK', 531),
    ('CZ0008041787', '?EZ OZ UIF', 'ČEZ OZ UIF', 2660),
    ('CZ0008041795', '4POD IMP?SD IFPZK', '4POD IMPŽSD IFPZK', 509),
    ('CZ0008041860', 'OUTULN? IFPZK', 'OUTULNÝ IFPZK', 2656),
    ('CZ0008042090', '1.REZIDEN?N? IFPZK', '1.REZIDENČNÍ IFPZK', 443),
    ('CZ0008042751', 'INFOND IFPZK T?. B', 'INFOND IFPZK TŘ. B', 2205),
    ('CZ0008042801', '1.REZIDEN?N? IFPZK', '1.REZIDENČNÍ IFPZK', 428),
    ('CZ0008042876', 'STING T?. B SICAV', 'STING TŘ. B SICAV', 2194),
    ('CZ0008043700', '?SNF SICAV - PIA', 'ČSNF SICAV - PIA', 554),
    ('CZ0008044856', 'J&TI SICAV T?CZKH', 'J&TI SICAV TŘCZKH', 1),
    ('CZ0008044864', 'J&TI SICAV T?EURH', 'J&TI SICAV TŘEURH', 1),
    ('CZ0008045549', 'CB SICAV T?. A EUR', 'CB SICAV TŘ. A EUR', 167),
    ('CZ0008050317', 'J&TI SICAV T?CZKHD', 'J&TI SICAV TŘCZKHD', 8),
    ('CZ0009000121', 'KOFOLA ?S', 'KOFOLA ČS', 2721),
    ('CZ0009009874', 'PILULKA L?K?RNY', 'PILULKA LÉKÁRNY', 1453),
    ('CZ0009055158', 'PRA?SK? SLU?BY', 'PRAŽSKÉ SLUŽBY', 1486),
    ('CZ0009093209', 'TELEF?NICA C.R.', 'TELEFÓNICA C.R.', 368),
    ('CZ1008000310', 'DOOSAN ?KODA POWER', 'DOOSAN ŠKODA POWER', 405);

CREATE TEMP TABLE stock_fix (id bigint NOT NULL, isin text NOT NULL, stored text NOT NULL, fixed text NOT NULL) ON COMMIT DROP;
INSERT INTO stock_fix (id, isin, stored, fixed) VALUES
    (2334, 'CZ0003702367', '?S VAR/13', 'ČS VAR/13'),
    (2337, 'CZ0003702359', '?S 3,00/13', 'ČS 3,00/13'),
    (2340, 'CZ0002001423', 'HZL ?S 5,85/17', 'HZL ČS 5,85/17'),
    (2343, 'CZ0002001407', 'HZL ?S VAR/22', 'HZL ČS VAR/22'),
    (2345, 'CZ0002001415', 'HZL ?S 6,15/23', 'HZL ČS 6,15/23'),
    (2349, 'CZ0002001282', 'HZL ?S 5,90/17', 'HZL ČS 5,90/17'),
    (2351, 'CZ0002001274', 'HZL ?S VAR/14', 'HZL ČS VAR/14'),
    (2353, 'CZ0002001191', 'HZL ?S VAR/22', 'HZL ČS VAR/22'),
    (2354, 'CZ0002001134', 'HZL ?S VAR/17', 'HZL ČS VAR/17'),
    (2377, 'CZ0002001084', 'HZL ?S VAR/14', 'HZL ČS VAR/14'),
    (2380, 'CZ0002001068', 'HZL ?S 4,50/15', 'HZL ČS 4,50/15'),
    (2382, 'CZ0002000904', 'HZL ?S 3,65/14', 'HZL ČS 3,65/14'),
    (2384, 'CZ0002000656', 'HZL ?MHB VAR/15', 'HZL ČMHB VAR/15'),
    (2387, 'CZ0002000755', 'HZL ?S 4,80/16', 'HZL ČS 4,80/16'),
    (2390, 'CZ0003701062', '?S KOMB/13', 'ČS KOMB/13'),
    (2392, 'CZ0002000623', 'HZL ?S 4,75/15', 'HZL ČS 4,75/15'),
    (2396, 'CZ0003701054', '?S KOMB/17', 'ČS KOMB/17'),
    (2425, 'CZ0003501058', '?EZ VAR/14', 'ČEZ VAR/14'),
    (2426, 'CZ0003519456', '?D CARGO 2,55/25', 'ČD CARGO 2,55/25'),
    (2431, 'CZ0003701799', '?SOB VAR/18', 'ČSOB VAR/18'),
    (2432, 'CZ0003515611', '?D CARGO 1,26/23', 'ČD CARGO 1,26/23'),
    (2438, 'CZ0003501603', 'DALKIA ?R 4,24/15', 'DALKIA ČR 4,24/15'),
    (2444, 'CZ0003511529', 'CETELEM ?R VAR/19', 'CETELEM ČR VAR/19'),
    (2455, 'CZ0003703555', '?P 1,83/17', 'ČP 1,83/17'),
    (2457, 'CZ0003510844', 'CETELEM  ?R VAR/16', 'CETELEM  ČR VAR/16'),
    (2467, 'CZ0003702276', 'W?ST.ST.SP.VAR/20', 'WÜST.ST.SP.VAR/20'),
    (2530, 'CZ0003513533', '?.ZBROJOVKA VAR/22', 'Č.ZBROJOVKA VAR/22'),
    (2531, 'CZ0003501736', 'CETELEM ?R VAR/14', 'CETELEM ČR VAR/14'),
    (2532, 'CZ0003510885', '?ESK? DR?HY VAR/18', 'ČESKÉ DRÁHY VAR/18'),
    (2533, 'CZ0003515033', '?EPS 0,25/21', 'ČEPS 0,25/21'),
    (2554, 'CZ0008041795', '4POD IMP?SD IFPZK', '4POD IMPŽSD IFPZK'),
    (2555, 'CZ0008041720', '3POD IMP?SD IFPZK', '3POD IMPŽSD IFPZK'),
    (2556, 'CZ0008041712', '2POD IMP?SD IFPZK', '2POD IMPŽSD IFPZK'),
    (2558, 'CZ0008042876', 'STING T?. B SICAV', 'STING TŘ. B SICAV'),
    (2559, 'CZ0008042801', '1.REZIDEN?N? IFPZK', '1.REZIDENČNÍ IFPZK'),
    (2560, 'CZ0009000121', 'KOFOLA ?S', 'KOFOLA ČS'),
    (2561, 'CZ0008042751', 'INFOND IFPZK T?. B', 'INFOND IFPZK TŘ. B'),
    (2562, 'CZ0008041704', '1POD IMP?SD IFPZK', '1POD IMPŽSD IFPZK'),
    (2564, 'CZ0008041381', 'BUD?JOVICK? IFPZK', 'BUDĚJOVICKÁ IFPZK'),
    (2567, 'CZ0005092551', 'V? PLYN?RENSK?', 'VČ PLYNÁRENSKÁ'),
    (2576, 'CS0008418869', 'PHILIP MORRIS ?R', 'PHILIP MORRIS ČR'),
    (2579, 'CZ0005092858', 'SPOLEK CH.HUT.V?R.', 'SPOLEK CH.HUT.VÝR.'),
    (2581, 'CZ0005084459', 'SM PLYN?RENSK?', 'SM PLYNÁRENSKÁ'),
    (2586, 'CZ0008042090', '1.REZIDEN?N? IFPZK', '1.REZIDENČNÍ IFPZK'),
    (2587, 'CZ0009055158', 'PRA?SK? SLU?BY', 'PRAŽSKÉ SLUŽBY'),
    (2597, 'CZ0008041860', 'OUTULN? IFPZK', 'OUTULNÝ IFPZK'),
    (2605, 'CS0008446753', 'J?CHYMOV PM', 'JÁCHYMOV PM'),
    (2606, 'CZ0008019106', 'KOMER?N? BANKA', 'KOMERČNÍ BANKA'),
    (2609, 'CZ0008041423', 'IMP?SD IFPZK', 'IMPŽSD IFPZK'),
    (2634, 'CZ0008041787', '?EZ OZ UIF', 'ČEZ OZ UIF'),
    (2635, 'CZ0005112300', '?EZ', 'ČEZ'),
    (3053, 'CZ0003522617', 'PRA?SK? SL.1,94/26', 'PRAŽSKÉ SL.1,94/26'),
    (3433, 'CZ0003532590', 'BABI?KIN D.5,75/25', 'BABIČKIN D.5,75/25'),
    (3456, 'CZ0003707291', '?S 7,41/27', 'ČS 7,41/27'),
    (3460, 'CZ0008043700', '?SNF SICAV - PIA', 'ČSNF SICAV - PIA'),
    (3469, 'CZ0009009874', 'PILULKA L?K?RNY', 'PILULKA LÉKÁRNY'),
    (3487, 'CZ1008000310', 'DOOSAN ?KODA POWER', 'DOOSAN ŠKODA POWER');

DO $$
DECLARE
    affected bigint;
    missing text;
BEGIN
    -- Every name still has at least the rows seen when this script was generated (the nightly job may have added more)
    SELECT string_agg(f.isin || ' ' || f.stored, ', ') INTO missing
    FROM name_fix f
    WHERE (SELECT count(*) FROM trades t WHERE t."ISIN" = f.isin AND t."Name" = f.stored) < f.rows_seen;
    IF missing IS NOT NULL THEN RAISE EXCEPTION 'Trades differ from the analysis: %', missing; END IF;

    UPDATE trades t SET "Name" = f.fixed
    FROM name_fix f
    WHERE t."ISIN" = f.isin AND t."Name" = f.stored;
    GET DIAGNOSTICS affected = ROW_COUNT;
    IF affected < 72871 THEN RAISE EXCEPTION 'Expected at least 72871 trade rows updated, updated %', affected; END IF;
    RAISE NOTICE 'Trade rows updated: %', affected;

    UPDATE "Stocks" s SET "Name" = f.fixed
    FROM stock_fix f
    WHERE s."Id" = f.id AND s."ISIN" = f.isin AND s."Name" = f.stored;
    GET DIAGNOSTICS affected = ROW_COUNT;
    IF affected <> 57 THEN RAISE EXCEPTION 'Expected 57 stocks updated, updated %', affected; END IF;

    -- No "?" name of these instruments is left
    IF EXISTS (SELECT 1 FROM trades t JOIN name_fix f ON t."ISIN" = f.isin AND t."Name" = f.stored) THEN
        RAISE EXCEPTION 'Trade rows with the old names are left';
    END IF;
END $$;

COMMIT;
