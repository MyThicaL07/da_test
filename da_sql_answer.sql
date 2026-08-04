##Query
##1.1.a.
SELECT 
    CAST(act.snapshot_date AS DATE) AS period,
    hp.region,
    ROUND(
        SUM(CASE WHEN act.active = 'ever' THEN 1 ELSE 0 END) * 100 
        / COUNT(hp.homeid), 
    2) AS penrate
FROM (
    SELECT homeid, region
    FROM homepass_fin
) hp
LEFT JOIN (
    SELECT snapshot_date, homeid,
           CASE WHEN SUM(active_flag) > 0 THEN 'ever'
                ELSE 'never' END AS active
    FROM subscription_snapshot_fin
    GROUP BY snapshot_date, homeid
) act
ON hp.homeid = act.homeid
GROUP BY act.snapshot_date, hp.region
ORDER BY act.snapshot_date, hp.region
;

##1.1.b.
SELECT 
    CAST(act.snapshot_date AS DATE) AS period,
    hp.technology,
    ROUND(
        SUM(CASE WHEN act.active = 'ever' THEN 1 ELSE 0 END) * 100 
        / COUNT(hp.homeid), 
    2) AS penrate
FROM (
    SELECT homeid, region, technology
    FROM homepass_fin
) hp
LEFT JOIN (
    SELECT snapshot_date, homeid,
           CASE WHEN SUM(active_flag) > 0 THEN 'ever'
                ELSE 'never' END AS active
    FROM subscription_snapshot_fin
    GROUP BY snapshot_date, homeid
) act
ON hp.homeid = act.homeid
GROUP BY act.snapshot_date, hp.technology
ORDER BY act.snapshot_date, hp.technology
;

##1.1.c.
SELECT 
    CAST(act.snapshot_date AS DATE) AS period,
    hp.exclusive_flag,
    ROUND(
        SUM(CASE WHEN act.active = 'ever' THEN 1 ELSE 0 END) * 100 
        / COUNT(hp.homeid), 
    2) AS penrate
FROM (
    SELECT homeid, region, exclusive_flag
    FROM homepass_fin
) hp
LEFT JOIN (
    SELECT snapshot_date, homeid,
           CASE WHEN SUM(active_flag) > 0 THEN 'ever'
                ELSE 'never' END AS active
    FROM subscription_snapshot_fin
    GROUP BY snapshot_date, homeid
) act
ON hp.homeid = act.homeid
GROUP BY act.snapshot_date, hp.exclusive_flag
ORDER BY act.snapshot_date, hp.exclusive_flag
;

##1.2.a.
SELECT 
    CAST(act.snapshot_date AS DATE) AS period,
    hp.fibernode,
    SUM(capex_cost) AS capex_cost,
    ROUND(
        SUM(CASE WHEN act.active = 'ever' THEN 1 ELSE 0 END) * 100 
        / COUNT(hp.homeid), 2) AS penrate, 
        ROUND(SUM(CASE WHEN act.active = 'ever' THEN 1 ELSE 0 END) * 1000000000 / (SUM(capex_cost) * COUNT(hp.homeid)), 2) AS performance
FROM (
    SELECT fibernode, homeid, SUM(capex_cost) AS capex_cost
    FROM homepass_fin
    GROUP BY fibernode, homeid
) hp
LEFT JOIN (
    SELECT snapshot_date, homeid,
           CASE WHEN SUM(active_flag) > 0 THEN 'ever'
                ELSE 'never' END AS active
    FROM subscription_snapshot_fin
    GROUP BY snapshot_date ASC, homeid
) act
ON hp.homeid = act.homeid
GROUP BY act.snapshot_date, hp.fibernode
ORDER BY 1, 5
;

##1.2.b.
SELECT 
    CAST(act.snapshot_date AS DATE) AS period,
    hp.fibernode,
    ROUND(
        SUM(CASE WHEN act.active = 'ever' THEN 1 ELSE 0 END) * 100 
        / COUNT(hp.homeid), 2) AS penrate
FROM (
    SELECT fibernode, homeid, SUM(capex_cost) AS capex_cost
    FROM homepass_fin
    GROUP BY fibernode, homeid
) hp
LEFT JOIN (
    SELECT snapshot_date, homeid,
           CASE WHEN SUM(active_flag) > 0 THEN 'ever'
                ELSE 'never' END AS active
    FROM subscription_snapshot_fin
    GROUP BY snapshot_date ASC, homeid
) act
ON hp.homeid = act.homeid
GROUP BY act.snapshot_date, hp.fibernode
ORDER BY 1, 3
;
	
##1.3.a.
SELECT 
    CAST(act.snapshot_date AS DATE) AS period,
    hp.exclusivity,
    SUM(amount) AS monetize,
    COUNT(DISTINCT hp.fibernode) AS total_node,
    COUNT(DISTINCT hp.homeid) AS total_hp,
    ROUND(SUM(amount)/COUNT(DISTINCT hp.fibernode), 2) AS monetize_node, 
    ROUND(SUM(amount)/COUNT(DISTINCT hp.homeid), 2) AS monetize_hp
FROM (
    SELECT fibernode, homeid,
    CASE WHEN exclusive_flag = 'Y' THEN 'exclusive'
	WHEN exclusive_flag = 'N' THEN 'open access'
	ELSE 'others' END AS exclusivity
    FROM homepass_fin
) hp
LEFT JOIN (
    SELECT snapshot_date, homeid, contract_account,
           CASE WHEN SUM(active_flag) > 0 THEN 'ever'
                ELSE 'never' END AS active
    FROM subscription_snapshot_fin
    GROUP BY snapshot_date, homeid, contract_account
) act
ON hp.homeid = act.homeid
LEFT JOIN (
    SELECT contract_account, SUM(package_price + ao_wholesale_price + ao_rrp_price) AS amount
    FROM media_package_fin
    GROUP BY contract_account
) ctr
ON act.contract_account = ctr.contract_account
GROUP BY act.snapshot_date, hp.exclusivity
ORDER BY 1, 6 DESC
;

##1.3.b.
SELECT 
    CAST(act.snapshot_date AS DATE) AS period,
    hp.exclusivity,
    SUM(amount) AS monetize,
    COUNT(DISTINCT hp.fibernode) AS total_node,
    COUNT(DISTINCT hp.homeid) AS total_hp,
    ROUND(SUM(amount)/COUNT(DISTINCT hp.fibernode), 2) AS monetize_node, 
    ROUND(SUM(amount)/COUNT(DISTINCT hp.homeid), 2) AS monetize_hp
FROM (
    SELECT fibernode, homeid, technology
    FROM homepass_fin
) hp
LEFT JOIN (
    SELECT snapshot_date, homeid, contract_account,
           CASE WHEN SUM(active_flag) > 0 THEN 'ever'
                ELSE 'never' END AS active
    FROM subscription_snapshot_fin
    GROUP BY snapshot_date, homeid, contract_account
) act
ON hp.homeid = act.homeid
LEFT JOIN (
    SELECT contract_account, SUM(package_price + ao_wholesale_price + ao_rrp_price) AS amount
    FROM media_package_fin
    GROUP BY contract_account
) ctr
ON act.contract_account = ctr.contract_account
GROUP BY act.snapshot_date, hp.exclusivity
ORDER BY 1, 6 DESC
;