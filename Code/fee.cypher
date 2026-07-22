// query to see the AVG src_fee and dst_fee grouped by bridge
MATCH (u:User)-[s:SENT]->(u2:User)
WHERE s.amount_usd IS NOT NULL 
  AND coalesce(s.src_fee_usd, 0) + coalesce(s.dst_fee_usd, 0) < s.amount_usd
RETURN s.bridge AS bridge, 
       AVG(coalesce(s.src_fee_usd, 0)) AS avg_src_fee, 
       AVG(coalesce(s.dst_fee_usd, 0)) AS avg_dst_fee

// query to see the AVG src_fee and dst_fee grouped by bridge and (src_chain, dst_chain)
MATCH (u:User)-[s:SENT]->(u2:User)
WHERE s.amount_usd IS NOT NULL 
  AND coalesce(s.src_fee_usd, 0) + coalesce(s.dst_fee_usd, 0) < s.amount_usd
RETURN s.bridge AS bridge, u.blockchain AS src_chain, 
u2.blockchain AS dst_chain, avg(coalesce(s.src_fee_usd, 0) + coalesce(s.dst_fee_usd, 0)) AS avg_fee