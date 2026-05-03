MATCH (u:User)

// Find paths of SENT between min_hops and max_hops hops
CALL apoc.path.expandConfig(u, {
    relationshipFilter: "SENT>",
    labelFilter: "User",
    minLevel: $min_hops,
    maxLevel: $max_hops,
    uniqueness: "NODE_GLOBAL"
})
YIELD path

WITH path, relationships(path) AS rels
WITH path, rels,
    [rel IN rels | rel.bridge] AS bridges,
    [rel IN rels | rel.src_timestamp] AS timestamps,
    [rel IN rels | rel.amount_usd] AS amounts

// Minimum number of distinct bridges
WHERE size(coll.distinct(bridges)) >= $min_distinct_bridges

// Timestamps must be in increasing order and no more than max_time_diff apart
AND all(idx IN range(0, size(timestamps)-2) 
        WHERE timestamps[idx] <= timestamps[idx+1] 
        AND timestamps[idx+1] - timestamps[idx] <= $max_time_diff)

// Maximum variation in amount_usd
AND all(idx IN range(0, size(amounts)-2) 
        WHERE abs(amounts[idx] - amounts[idx+1]) <= $max_amount_variation)

RETURN path