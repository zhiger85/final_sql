create database customers_transactions;

update customers set Gender=null where Gender='';
update customers set Age=null where Age='';
alter table customers modify Age int null;

select * from customers;

create table transactions
(date_new DATE,
Id_check INT,
ID_client INT,
Count_products decimal(10,3),
Sum_payment decimal(10,2));

load data infile "C:\\ProgramData\\MySQL\\MySQL Server 8.0\\Uploads\\TRANSACTIONS_final.csv"
into table transactions
fields terminated by ','
lines terminated by '\n'
ignore 1 rows;

select * from transactions;

# 1 задание

SELECT 
    ID_client,
    COUNT(Id_check) AS total_transactions,
    SUM(Sum_payment) AS total_revenue,
    AVG(Sum_payment) AS avg_check,
    SUM(Sum_payment) / 12 AS avg_monthly_sum
FROM transactions
WHERE date_new >= '2015-06-01'
  AND date_new <  '2016-06-01'
GROUP BY ID_client
HAVING COUNT(DISTINCT CONCAT(YEAR(date_new), MONTH(date_new))) = 12;

# 2 задание

SELECT 
    MONTH(t.date_new) AS month,
    AVG(t.sum_payment) AS avg_check,
    COUNT(*) AS ops_cnt,
    COUNT(DISTINCT t.id_client) AS clients_cnt,
    COUNT(*) / (
        SELECT COUNT(*) FROM transactions
        WHERE date_new BETWEEN '2015-06-01' AND '2016-06-01'
    ) AS ops_share,
    SUM(t.sum_payment) / (
        SELECT SUM(sum_payment) FROM transactions
        WHERE date_new BETWEEN '2015-06-01' AND '2016-06-01'
    ) AS sum_share,
    c.gender,
    COUNT(*) / SUM(COUNT(*)) OVER (PARTITION BY MONTH(t.date_new)) AS gender_ops_pct,
    SUM(t.sum_payment) / SUM(SUM(t.sum_payment)) 
        OVER (PARTITION BY MONTH(t.date_new)) AS gender_sum_pct
FROM transactions t
LEFT JOIN customers c ON t.id_client = c.id_client
WHERE t.date_new BETWEEN '2015-06-01' AND '2016-06-01'
GROUP BY month, c.gender
ORDER BY month, c.gender;

# 3 задание

select
    coalesce(quarter, 'total') as quarter,
    age_group,

    sum(ops_total) as ops_total,
    sum(sum_total) as sum_total,
    sum(sum_total)/nullif(sum(ops_total),0) as avg_total,
    sum(ops_total) * 1.0 / sum(sum(ops_total)) over () as ops_pct_total,
    sum(sum_total) * 1.0 / sum(sum(sum_total)) over () as sum_pct_total,

    sum(ops_quarter) as ops_quarter,
    sum(sum_quarter) as sum_quarter,
    sum(sum_quarter)/nullif(sum(ops_quarter),0) as avg_check_quarter,
    sum(ops_quarter) * 1.0 / sum(sum(ops_quarter)) over (partition by quarter) as ops_pct_quarter,
    sum(sum_quarter) * 1.0 / sum(sum(sum_quarter)) over (partition by quarter) as sum_pct_quarter

from (
    select
        quarter(t.date_new) as quarter,
        case
            when c.age is null then 'unknown'
            when c.age >= 90 then '90+'
            else concat(floor(c.age/10)*10, '-', floor(c.age/10)*10 + 9)
        end as age_group,
        count(*) as ops_total,
        sum(t.sum_payment) as sum_total,
        count(*) as ops_quarter,
        sum(t.sum_payment) as sum_quarter
    from transactions t
    left join customers c on t.id_client = c.id_client
    group by quarter(t.date_new), 
             case
                 when c.age is null then 'unknown'
                 when c.age >= 90 then '90+'
                 else concat(floor(c.age/10)*10, '-', floor(c.age/10)*10 + 9)
             end
    with rollup
) as sub
group by quarter, age_group
order by
    case when quarter is null then 5 else quarter end,
    age_group;