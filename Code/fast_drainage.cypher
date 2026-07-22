// 1. Calculate totals and filter users globally first
MATCH (u:User)-[r:SENT]->()
WHERE u.blockchain IN keys($block_times)
WITH u, count(r) AS tx_count, sum(r.amount_usd) AS total_amount
WHERE tx_count >= $min_tx_count AND total_amount >= $min_volume_usd

// 2. Cypher Subquery executes ONCE PER USER keeping max RAM usage limited
CALL (u) {
    MATCH (u)-[r:SENT]->(dst:User)
    // Sort only this specific user's transactions
    WITH r, dst
    ORDER BY r.src_timestamp ASC
    // Collect them already chronologically sorted
    WITH collect({
         amount: r.amount_usd, 
         time: r.src_timestamp, 
         dest: dst.blockchain, 
         hash: r.src_transaction_hash
    }) AS txs
    // Grab the first and last timestamps from the sorted list
    RETURN txs, txs[0].time AS first_tx, txs[size(txs)-1].time AS last_tx
}

// 3. Calculate timing metrics
WITH u, txs, first_tx, last_tx, total_amount, tx_count,
     (last_tx - first_tx) AS total_duration_seconds,
     $block_times[u.blockchain] AS avg_block_time
// Calculate the average time gap between outgoing transactions
WITH u, txs, first_tx, last_tx, total_amount, tx_count, total_duration_seconds, avg_block_time,
     (CASE WHEN tx_count > 1 THEN toFloat(total_duration_seconds) / (tx_count - 1) ELSE 0.0 END) 
     AS avg_time_between_txs

// 4. Check if the speed is suspiciously close to the block limitations.
WHERE avg_time_between_txs <= (avg_block_time * $block_multiplier)
RETURN u.address AS source_address,
       u.blockchain AS source_blockchain,
       tx_count,
       total_amount AS total_drained_usd,
       total_duration_seconds,
       avg_block_time,
       round(avg_time_between_txs, 2) AS avg_time_between_txs,
       [tx IN txs | tx.hash] AS tx_hashes
ORDER BY total_amount DESC, avg_time_between_txs ASC