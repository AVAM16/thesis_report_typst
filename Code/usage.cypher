// query to see the total financial value of each bridge
MATCH (:User)-[s:SENT]->(:User)
RETURN s.bridge AS bridge, sum(coalesce(s.amount_usd, 0)) AS total_volume_usd
ORDER BY total_volume_usd DESC

// query to get the % of pair (src_chain, dst_chain) for each bridge
MATCH (u:User)-[s:SENT]->(u2:User)
WITH s.bridge AS bridge, u.blockchain AS src_chain, u2.blockchain AS dst_chain,
count(s) AS route_count
WITH bridge, sum(route_count) AS total_bridge_tx, 
collect({src: src_chain, dst: dst_chain, count: route_count}) AS routes
UNWIND routes AS route
RETURN bridge, 
       route.src AS src_chain, 
       route.dst AS dst_chain, 
       (toFloat(route.count) / toFloat(total_bridge_tx)) * 100 AS percentage
ORDER BY bridge, percentage DESC