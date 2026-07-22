MATCH (u1:User)-[r:SENT]->(u2:User)
WITH u1, u2, 
    r.amount_usd AS amount,
    r.src_timestamp AS timestamp,
    r.bridge AS bridge,
    r.src_transaction_hash AS src_hash,
    r.dst_transaction_hash AS dst_hash

// Aggregate transactions and compute statistics in one phase
WITH u1, u2,
    collect({
        amount: amount,
        timestamp: timestamp,
        bridge: bridge,
        src_hash: src_hash,
        dst_hash: dst_hash}) AS transactions,
    min(timestamp) AS min_timestamp,
    max(timestamp) AS max_timestamp,
    avg(amount) AS avg_amount,
    stdev(amount) AS std_dev,
    sum(amount) AS total_amount

// Filter by transaction count, time window, and uniformity
WHERE size(transactions) >= $min_transaction_count
  AND max_timestamp - min_timestamp <= $time_window_seconds
  AND std_dev / avg_amount <= $max_coefficient_of_variation
  AND total_amount >= $min_total_usd

WITH u1, u2, transactions, avg_amount, std_dev, total_amount,
    max_timestamp - min_timestamp AS duration

RETURN u1.address AS source_address,
    u1.blockchain AS source_blockchain,
    u2.address AS destination_address,
    u2.blockchain AS dest_blockchain,
    size(transactions) AS transaction_count,
    total_amount AS total_amount_usd,
    avg_amount AS avg_amount_per_tx,
    std_dev AS std_dev_amount,
    round(std_dev / avg_amount, 3) AS coefficient_of_variation,
    duration AS time_span_seconds,
    transactions
ORDER BY coefficient_of_variation ASC, transaction_count DESC
LIMIT $limit