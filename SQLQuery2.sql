USE dataco;
DROP TABLE IF EXISTS dbo.dataco_raw;

CREATE TABLE dbo.dataco_raw (
    payment_type                  NVARCHAR(30),
    days_for_shipping_real        INT,
    days_for_shipment_scheduled   INT,
    benefit_per_order             FLOAT,
    sales_per_customer            FLOAT,
    delivery_status               NVARCHAR(30),
    late_delivery_risk            INT,
    category_id                   INT,
    category_name                 NVARCHAR(100),
    customer_city                 NVARCHAR(100),
    customer_country              NVARCHAR(100),
    customer_id                   INT,
    customer_segment              NVARCHAR(50),
    customer_state                NVARCHAR(100),
    department_id                 INT,
    department_name               NVARCHAR(100),
    latitude                      FLOAT,
    longitude                     FLOAT,
    market                        NVARCHAR(50),
    order_city                    NVARCHAR(100),
    order_country                 NVARCHAR(100),
    order_id                      INT,
    order_item_discount           FLOAT,
    order_item_discount_rate      FLOAT,
    order_item_id                 INT,
    order_item_product_price      FLOAT,
    order_item_profit_ratio       FLOAT,
    order_item_quantity           INT,
    sales                         FLOAT,
    order_item_total              FLOAT,
    order_profit_per_order        FLOAT,
    order_region                  NVARCHAR(100),
    order_state                   NVARCHAR(100),
    order_status                  NVARCHAR(30),
    product_card_id               INT,
    product_name                  NVARCHAR(200),
    product_price                 FLOAT,
    product_status                INT,
    shipping_mode                 NVARCHAR(50),
    order_date                    DATETIME2,
    shipping_date                 DATETIME2,
    delay_days                    INT,
    is_canceled_shipping          INT,
    is_late                       INT,
    order_year                    INT,
    order_month                   NVARCHAR(7)
);


BULK INSERT dbo.dataco_raw
FROM 'C:\Users\Seifm\Downloads\Supply chain and operations analysis project\dataco_clean.csv'
WITH (
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDQUOTE = '"',
    CODEPAGE = '65001',
    TABLOCK
);


SELECT COUNT(*) AS total_rows,
       COUNT(DISTINCT order_id) AS total_orders,
       SUM(CASE WHEN latitude  IS NULL THEN 1 ELSE 0 END) AS null_latitude,
       SUM(CASE WHEN longitude IS NULL THEN 1 ELSE 0 END) AS null_longitude
FROM dbo.dataco_raw;

WITH orders AS (
    SELECT
        order_id,
        MAX(CASE WHEN delivery_status = 'Late delivery' THEN 1 ELSE 0 END) AS is_late
    FROM dbo.dataco_raw
    WHERE delivery_status <> 'Shipping canceled'
    GROUP BY order_id
)
SELECT
    COUNT(*)           AS shipped_orders,
    AVG(is_late * 1.0) AS late_rate
FROM orders;

SELECT SUM(sales) AS total_sales, SUM(order_profit_per_order) AS total_profit
FROM dbo.dataco_raw;




SELECT COUNT(*) AS inconsistent_orders
FROM (
    SELECT order_id
    FROM dbo.dataco_raw
    GROUP BY order_id
    HAVING COUNT(DISTINCT shipping_mode) > 1
        OR COUNT(DISTINCT order_region) > 1
        OR COUNT(DISTINCT market) > 1
        OR COUNT(DISTINCT order_date) > 1
        OR COUNT(DISTINCT customer_id) > 1
        OR COUNT(DISTINCT days_for_shipping_real) > 1
        OR COUNT(DISTINCT days_for_shipment_scheduled) > 1
) x;

--hena ehna 3arfen en kol order mtkrar f kaza saf l2en kol order bib2a feh aktar mn item fa kol item biakhod saf fa ehna b elquery de bnshof law fe ay order mn ely zahro kaza mara dol 3ndo msln shipping mode mo5tlf aw order date mo5tlf hagat kda baa




SELECT
    order_id,
    COUNT(DISTINCT delivery_status) AS status_count
FROM dbo.dataco_raw
GROUP BY order_id
HAVING COUNT(DISTINCT delivery_status) > 1;






CREATE VIEW dbo.vw_orders AS
SELECT
    order_id,
    MAX(customer_id)                  AS customer_id,
    MAX(order_date)                   AS order_date,
    MAX(shipping_mode)                AS shipping_mode,
    MAX(market)                       AS market,
    MAX(order_region)                 AS order_region,
    MAX(delivery_status)              AS delivery_status,
    MAX(days_for_shipping_real)       AS days_real,
    MAX(days_for_shipment_scheduled)  AS days_scheduled,
    MAX(CASE WHEN delivery_status = 'Late delivery' THEN 1 ELSE 0 END) AS is_late
FROM dbo.dataco_raw
GROUP BY order_id;
--hena 3mlna view w da zy gdwal 5aialy nst5dmo f elta7lel el view da feh saf wahed bas le kol order b est5dam max de btgeb kema wahda mn elkeyam el mokrra w ehna kda kda f elquery ely ablha et2kdna en mfesh order 3ndo aktr mn saf msln w feh ekhtlaf f ay column mn el sfof de 



SELECT
    shipping_mode,
    COUNT(*)                          AS shipped_orders,
    SUM(is_late)                      AS late_orders,
    ROUND(AVG(is_late * 1.0) * 100, 2) AS late_rate_pct
FROM dbo.vw_orders
WHERE delivery_status <> 'Shipping canceled'
GROUP BY shipping_mode
ORDER BY late_rate_pct DESC;



SELECT
    shipping_mode,
    AVG(days_scheduled * 1.0)               AS avg_scheduled_days,
    AVG(days_real * 1.0)                    AS avg_real_days,
    AVG((days_real - days_scheduled) * 1.0) AS avg_gap_days
FROM dbo.vw_orders
WHERE delivery_status <> 'Shipping canceled'
GROUP BY shipping_mode
ORDER BY avg_gap_days DESC;


SELECT shipping_mode, days_real, COUNT(*) AS orders
FROM dbo.vw_orders
WHERE delivery_status <> 'Shipping canceled'
GROUP BY shipping_mode, days_real
ORDER BY shipping_mode, days_real;


SELECT
    COUNT(*) AS orders,
    SUM(CASE WHEN days_real > 4 THEN 1 ELSE 0 END) AS late_if_4_days,
    ROUND(AVG(CASE WHEN days_real > 4 THEN 1.0 ELSE 0 END) * 100, 2) AS late_rate_pct
FROM dbo.vw_orders
WHERE shipping_mode = 'Second Class'
  AND delivery_status <> 'Shipping canceled';
  --hena bnshof lw kona w3dna customers b 4 ayam twsel msh 2 fe second class shipping type kant htb2a nsbet el takher kam wl2ena enha kant htb2a 40% bdal haga w sb3en



SELECT market, shipping_mode,
       COUNT(*) AS shipped_orders,
       ROUND(AVG(is_late * 1.0) * 100, 2) AS late_rate_pct
FROM dbo.vw_orders
WHERE delivery_status <> 'Shipping canceled'
GROUP BY market, shipping_mode
ORDER BY shipping_mode, market;



SELECT
    YEAR(order_date)  AS order_year,
    MONTH(order_date) AS order_month,
    COUNT(*)          AS shipped_orders,
    ROUND(AVG(is_late * 1.0) * 100, 2) AS late_rate_pct
FROM dbo.vw_orders
WHERE delivery_status <> 'Shipping canceled'
GROUP BY YEAR(order_date), MONTH(order_date)
ORDER BY order_year, order_month;


SELECT
    YEAR(order_date)  AS yr,
    MONTH(order_date) AS mth,
    COUNT(*)          AS all_orders,
    SUM(CASE WHEN delivery_status = 'Shipping canceled' THEN 1 ELSE 0 END) AS canceled,
    COUNT(DISTINCT customer_id) AS customers
FROM dbo.vw_orders
WHERE order_date >= '2017-07-01'
GROUP BY YEAR(order_date), MONTH(order_date)
ORDER BY yr, mth;
--elquery de btwarena en f shahr october hasal zyada 20% fe hagm el orders w elno2ta eltanya ely nakhod balna mnha eno hasal nafs el zyada f 3dad el customers y3ne elorders elgdeda kant mn customers godad f ovtober w enta tal3 baa f 11 w 12  w 1


WITH before AS (
    SELECT DISTINCT customer_id FROM dbo.vw_orders WHERE order_date < '2017-10-01'
),
after AS (
    SELECT DISTINCT customer_id FROM dbo.vw_orders WHERE order_date >= '2017-10-01'
)
SELECT
    COUNT(*) AS customers_oct17_jan18,
    SUM(CASE WHEN b.customer_id IS NOT NULL THEN 1 ELSE 0 END) AS also_ordered_before
FROM after a
LEFT JOIN before b ON a.customer_id = b.customer_id;
--81 3amel bas kano mshtryen abl kda mn abl october w elba2y 8403 godad fa msh hnftrd haga w hnkml


SELECT TOP 10
    sales, order_item_total, sales_per_customer,
    benefit_per_order, order_profit_per_order,
    order_item_product_price, order_item_quantity,
    order_item_discount, order_item_discount_rate, order_item_profit_ratio
FROM dbo.dataco_raw;

SELECT
    SUM(CASE WHEN ABS(benefit_per_order - order_profit_per_order) < 0.01 THEN 1 ELSE 0 END) AS same_profit_cols,
    SUM(CASE WHEN ABS(sales - order_item_total) < 0.01 THEN 1 ELSE 0 END)                   AS sales_eq_item_total,
    SUM(CASE WHEN ABS(sales - order_item_product_price * order_item_quantity) < 0.01 THEN 1 ELSE 0 END) AS sales_eq_price_x_qty,
    SUM(CASE WHEN ABS(order_item_total - (sales - order_item_discount)) < 0.01 THEN 1 ELSE 0 END) AS total_eq_sales_minus_disc
FROM dbo.dataco_raw;

--hena bnt2kd en f awl no2ta msln 3amoden benefit_per_order - order_profit_per_order homa nafs el haga tara7nahom mn ba3d f kol el rows w gebna el sum tel3lna 180519 row fa kda t2rebn zy b3d bzbt 
--tany no2ta kona bnshof sales - order_item_total homa homa wla la tel3 enhom motshabhen fe 10028 row bas w el far2 da bsabb el discount ghaleban bikhaly 3mod fehom a2al mn el tany f el keyam
--talet no2ta et2kdna en sales 3bara 3n order_item_product_price * order_item_quantity elkemeya fe el se3r
--rab3 no2ta gena nshof law shelna el disc mn el sales haisawy el order_item_total ely kona bnkarenhom f tany no2ta dol tel3o bitsawo f3lan m3ada f 1200 order



SELECT COUNT(*) AS zero_discount_rows
FROM dbo.dataco_raw
WHERE order_item_discount = 0;

SELECT TOP 15
    sales, order_item_discount, order_item_total,
    sales - order_item_discount                        AS expected_total,
    order_item_total - (sales - order_item_discount)   AS diff
FROM dbo.dataco_raw
WHERE ABS(order_item_total - (sales - order_item_discount)) >= 0.01
ORDER BY ABS(order_item_total - (sales - order_item_discount)) DESC;
--hena gbna el far2 ben el total le elorder w el expected total 3shan nsof el 1200 order dol eh el moshkla fehom w leh el sales bt3thom mbtsawesh el order item total +discount la2ena en da bsbb fro2 fe cent w akbr far2 kan cent wahed wlaw takhod balak enena kouna mrtben column el diff tanazoly w akbr kema feh 1 cent fa hn3tmd en klamna sah w eftradna sah w 1200 column mfhomsh moshkla



--هل التاخير بيكلف فلوس ؟
WITH o AS (
    SELECT
        order_id,
        MAX(CASE WHEN delivery_status = 'Late delivery' THEN 1 ELSE 0 END) AS is_late,
        SUM(order_item_total)        AS revenue,
        SUM(order_profit_per_order)  AS profit
    FROM dbo.dataco_raw
    WHERE delivery_status <> 'Shipping canceled'
    GROUP BY order_id
)
SELECT
    is_late,
    COUNT(*)                                     AS orders,
    ROUND(AVG(revenue), 2)                       AS avg_revenue_per_order,
    ROUND(AVG(profit), 2)                        AS avg_profit_per_order,
    ROUND(SUM(profit), 2)                        AS total_profit,
    ROUND(SUM(profit) / SUM(revenue) * 100, 2)   AS margin_pct
FROM o
GROUP BY is_late;




WITH o AS (
    SELECT
        order_id,
        MAX(shipping_mode) AS shipping_mode,
        MAX(CASE WHEN delivery_status = 'Late delivery' THEN 1 ELSE 0 END) AS is_late,
        SUM(order_item_total)        AS revenue,
        SUM(order_profit_per_order)  AS profit
    FROM dbo.dataco_raw
    WHERE delivery_status <> 'Shipping canceled'
    GROUP BY order_id
)
SELECT
    shipping_mode,
    is_late,
    COUNT(*)                                   AS orders,
    ROUND(AVG(profit), 2)                      AS avg_profit_per_order,
    ROUND(SUM(profit) / SUM(revenue) * 100, 2) AS margin_pct
FROM o
GROUP BY shipping_mode, is_late
ORDER BY shipping_mode, is_late;




WITH o AS (
    SELECT
        order_id,
        MAX(shipping_mode) AS shipping_mode,
        MAX(CASE WHEN delivery_status = 'Late delivery' THEN 1 ELSE 0 END) AS is_late,
        SUM(sales)               AS gross_sales,
        SUM(order_item_discount) AS discount
    FROM dbo.dataco_raw
    WHERE delivery_status <> 'Shipping canceled'
    GROUP BY order_id
)
SELECT
    shipping_mode, is_late,
    ROUND(SUM(discount) / SUM(gross_sales) * 100, 2) AS discount_pct_of_sales
FROM o
GROUP BY shipping_mode, is_late
ORDER BY shipping_mode, is_late;



SELECT
    COUNT(*) AS items,
    SUM(CASE WHEN order_profit_per_order < 0 THEN 1 ELSE 0 END) AS loss_items,
    ROUND(AVG(CASE WHEN order_profit_per_order < 0 THEN 1.0 ELSE 0 END) * 100, 2) AS loss_item_pct,
    ROUND(SUM(CASE WHEN order_profit_per_order < 0 THEN order_profit_per_order ELSE 0 END), 2) AS total_loss,
    ROUND(SUM(CASE WHEN order_profit_per_order > 0 THEN order_profit_per_order ELSE 0 END), 2) AS total_gain
FROM dbo.dataco_raw
WHERE delivery_status <> 'Shipping canceled';




SELECT
    category_name,
    COUNT(*) AS items,
    SUM(CASE WHEN order_profit_per_order < 0 THEN 1 ELSE 0 END) AS loss_items,
    ROUND(AVG(CASE WHEN order_profit_per_order < 0 THEN 1.0 ELSE 0 END) * 100, 2) AS loss_item_pct,
    ROUND(SUM(order_profit_per_order), 2) AS net_profit,
    ROUND(SUM(CASE WHEN order_profit_per_order < 0 THEN order_profit_per_order ELSE 0 END), 2) AS total_loss
FROM dbo.dataco_raw
WHERE delivery_status <> 'Shipping canceled'
GROUP BY category_name
ORDER BY total_loss;




WITH b AS (
    SELECT
        order_profit_per_order,
        order_item_discount_rate,
        CASE
            WHEN order_item_discount_rate = 0     THEN '0%'
            WHEN order_item_discount_rate < 0.055 THEN '1-5%'
            WHEN order_item_discount_rate < 0.105 THEN '6-10%'
            WHEN order_item_discount_rate < 0.155 THEN '11-15%'
            WHEN order_item_discount_rate < 0.205 THEN '16-20%'
            WHEN order_item_discount_rate < 0.255 THEN '21-25%'
            ELSE '>25%'
        END AS discount_band
    FROM dbo.dataco_raw
    WHERE delivery_status <> 'Shipping canceled'
)
SELECT
    discount_band,
    COUNT(*) AS items,
    ROUND(AVG(CASE WHEN order_profit_per_order < 0 THEN 1.0 ELSE 0 END) * 100, 2) AS loss_item_pct,
    ROUND(SUM(order_profit_per_order), 2) AS net_profit
FROM b
GROUP BY discount_band
ORDER BY MIN(order_item_discount_rate);



WITH p AS (
    SELECT
        product_name,
        SUM(CASE WHEN order_profit_per_order < 0 THEN -order_profit_per_order ELSE 0 END) AS loss
    FROM dbo.dataco_raw
    WHERE delivery_status <> 'Shipping canceled'
    GROUP BY product_name
)
SELECT TOP 10
    product_name,
    ROUND(loss, 2) AS loss,
    ROUND(loss * 100.0 / SUM(loss) OVER (), 2) AS share_pct,
    ROUND(SUM(loss) OVER (ORDER BY loss DESC ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)
          * 100.0 / SUM(loss) OVER (), 2) AS cumulative_share_pct
FROM p
ORDER BY loss DESC;

--cumulative loss nesbet elkhosara bshkl trakomy y3ne bngm3 el loss bta3 el row ely enta wa2f 3ndo za2d kol ely ablo





WITH p AS (
    SELECT
        product_name,
        COUNT(*) AS items,
        SUM(CASE WHEN order_profit_per_order < 0 THEN 1 ELSE 0 END) AS loss_items,
        SUM(CASE WHEN order_profit_per_order < 0 THEN -order_profit_per_order ELSE 0 END) AS loss,
        AVG(order_item_product_price) AS avg_price
    FROM dbo.dataco_raw
    WHERE delivery_status <> 'Shipping canceled'
    GROUP BY product_name
)
SELECT TOP 10
    product_name,
    items,
    ROUND(items * 100.0 / SUM(items) OVER (), 2)       AS item_share_pct,
    ROUND(loss_items * 100.0 / items, 2)               AS loss_item_pct,
    ROUND(loss, 2)                                     AS loss,
    ROUND(loss * 100.0 / SUM(loss) OVER (), 2)         AS loss_share_pct,
    ROUND(avg_price, 2)                                AS avg_price
FROM p
ORDER BY loss DESC;




SELECT 'payment_type' AS dim, payment_type AS val, COUNT(*) AS items,
       ROUND(AVG(CASE WHEN order_profit_per_order < 0 THEN 1.0 ELSE 0 END) * 100, 2) AS loss_pct
FROM dbo.dataco_raw WHERE delivery_status <> 'Shipping canceled'
GROUP BY payment_type

UNION ALL
SELECT 'shipping_mode', shipping_mode, COUNT(*),
       ROUND(AVG(CASE WHEN order_profit_per_order < 0 THEN 1.0 ELSE 0 END) * 100, 2)
FROM dbo.dataco_raw WHERE delivery_status <> 'Shipping canceled'
GROUP BY shipping_mode

UNION ALL
SELECT 'market', market, COUNT(*),
       ROUND(AVG(CASE WHEN order_profit_per_order < 0 THEN 1.0 ELSE 0 END) * 100, 2)
FROM dbo.dataco_raw WHERE delivery_status <> 'Shipping canceled'
GROUP BY market

UNION ALL
SELECT 'customer_segment', customer_segment, COUNT(*),
       ROUND(AVG(CASE WHEN order_profit_per_order < 0 THEN 1.0 ELSE 0 END) * 100, 2)
FROM dbo.dataco_raw WHERE delivery_status <> 'Shipping canceled'
GROUP BY customer_segment

UNION ALL
SELECT 'quantity', CAST(order_item_quantity AS VARCHAR(10)), COUNT(*),
       ROUND(AVG(CASE WHEN order_profit_per_order < 0 THEN 1.0 ELSE 0 END) * 100, 2)
FROM dbo.dataco_raw WHERE delivery_status <> 'Shipping canceled'
GROUP BY order_item_quantity

ORDER BY dim, val;
-- fe union all el sql biakhod asame el a3mda mn awl goz2 bas ely kona katben fe as dim da b3d kda la7z enk btdelo esm elhaga bas mn gher as dim  w b3dha btktb , w tdelo kemet el haga zy hena 'customer_segment', customer_segment
--b3d kda bn7sb loss share le kol value gwa kol mgmo3a 
--el hadaf mn kol da enena n3rf hal fe sbab mo3yn bi2sr 3la el losses w kda wla la
-- tel3 en mfesh 3aaml mo7dd bisbb el khosara l2en kol el 3wamel 3ndha nafs el loss pct w hea nesbet el bnod ely khsrana