class Neo4jHandler:
    def __init__(self, uri, user, password) -> None:
        self.driver = GraphDatabase.driver(uri, auth=(user, password))
        self.driver.verify_connectivity()
        self.driver.execute_query("MATCH (n) DETACH DELETE n")  # Clear the database
        self.driver.execute_query(
            (
                "CREATE CONSTRAINT user_address_chain IF NOT EXISTS FOR (u:User) "
                "REQUIRE (u.address, u.blockchain) IS UNIQUE"
            )
        )

    def close(self) -> None:
        self.driver.close()

    def create_transactions_batch(self, batch: list[dict]) -> None:
        self.driver.execute_query(
            """//cypher
            UNWIND $batch AS row
            MERGE (a: User {address: row.depositor, blockchain: row.src_blockchain})
            MERGE (b: User {address: row.recipient, blockchain: row.dst_blockchain})
            CREATE (a)-[r:SENT {
                amount_usd: row.amount_usd, 
                src_transaction_hash: row.src_transaction_hash,
                dst_transaction_hash: row.dst_transaction_hash,
                src_fee_usd: row.src_fee_usd, 
                dst_fee_usd: row.dst_fee_usd,
                src_timestamp: row.src_timestamp,
                dst_timestamp: row.dst_timestamp,
                bridge: row.bridge
            }]->(b)
            """,
            batch=batch,
        )
