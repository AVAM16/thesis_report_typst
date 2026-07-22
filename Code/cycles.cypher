// 1. find a starting relationship with amount above threshold
MATCH (u:User)-[first:SENT]->(n1:User)
WHERE first.amount_usd > $min_amount_usd

// 2. Find any ending relationship that points back to the original user
MATCH (n_last:User)-[last:SENT]->(u)

// 3. Filter by max time window and max loss percentage before graph traversal (reduces time)
WHERE last.src_timestamp > first.src_timestamp
  AND toInteger(last.src_timestamp) - toInteger(first.src_timestamp) <= $max_time_window
  AND abs(first.amount_usd - last.amount_usd) / first.amount_usd <= $max_loss_prct

// 4. Using APOC, worked fine for obfuscated paths
CALL apoc.path.expandConfig(n1, {
    relationshipFilter: "SENT>",
    labelFilter: "User",
    minLevel: 1,    // we need to change this here, min path length of 3
    maxLevel: 3,    // we need to change this here, max path length of 5
    terminatorNodes: [n_last],
    uniqueness: "NODE_PATH" // Prevents getting stuck in repetitive loops
})
YIELD path
WITH u, first, last, relationships(path) AS mid_rels

// 5. Iterate through all middle relationships to make sure they are chronological
WHERE head(mid_rels).src_timestamp > first.src_timestamp 
  AND last(mid_rels).src_timestamp < last.src_timestamp
  AND ALL(i IN range(0, size(mid_rels)-2) 
  WHERE mid_rels[i].src_timestamp < mid_rels[i+1].src_timestamp)

WITH u, first, last, [first] + mid_rels + [last] AS rels
RETURN u.address AS userId,
    u.blockchain AS blockchain,
    size(rels) AS path_length,
    [rel IN rels | rel.amount_usd] AS amounts_usd,
    [rel IN rels | rel.src_timestamp] AS timestamps,
    [rel IN rels | rel.bridge] AS bridges,
    (first.amount_usd - last.amount_usd) / first.amount_usd AS percentage_lost
LIMIT $limit