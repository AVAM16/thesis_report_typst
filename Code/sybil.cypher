MATCH (u:User)-[r:SENT]->(v:User)
WITH v,
    toString(date(datetime({epochSeconds: toInteger(r.src_timestamp)}))) AS burst_date,
    u.blockchain AS origin_blockchain,
    r.bridge AS bridge,
    r.amount_usd AS amount_usd,
    u AS sender

WITH v, burst_date, count(DISTINCT sender) AS distinct_senders,
    collect(DISTINCT origin_blockchain) AS origin_blockchains,
    collect(DISTINCT bridge) AS used_bridges,
    sum(amount_usd) AS total_amount_usd
WHERE distinct_senders > 10
RETURN v.address AS userId, 
    v.blockchain AS blockchain, 
    burst_date,
    distinct_senders,
    origin_blockchains,
    used_bridges,
    total_amount_usd
ORDER BY distinct_senders DESC