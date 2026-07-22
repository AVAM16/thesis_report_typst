gds.run_cypher("CALL gds.graph.drop('obfuscating_transactions', false) YIELD graphName")
GDS, _ = gds.graph.project(
    "obfuscating_transactions",  #  Graph name
    "User",  #  Node projection
    {
        "SENT": {"properties": ["amount_usd_log"]}
    },  # Relationship projection with properties
)
df_scc: pl.DataFrame = pl.from_pandas(gds.scc.stream(GDS))
