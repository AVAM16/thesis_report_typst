#import "@preview/thesist:1.1.0": flex-caption, subfigure-grid
#import "@preview/glossarium:0.5.10": gls, glspl
#import "@preview/zero:0.7.0": num

= A Data Collection Solution for Cross-Chain Transactions <sec:data-collection>
Given that there is no standard methodology for collecting #glspl("cctx") data, the chosen method to move forward with this thesis was a transaction searcher using *Direct Node Access*. Other approaches were considered, but ignored for these reasons:
- *Blockchain Data Aggregators*: Platforms such as _DeFiLlama_ and _Dune Analytics_ store and provide access to blockchain data, including #glspl("cctx"). These tools were used for research purposes, but they were not suitable for data collection due to their pricing models, curated data (which may not include all relevant transactions) and lack of real-time access. These limitations were also reported by other researchers in the field @Shankar:2024, where even dedicated bridge aggregators (designed to unify cross-chain protocols) rely on proprietary routing #gls("api")s that do not operate in real-time and the benchmarking revealed that #gls("api")-based aggregators can experience downtime and are not always available.
- *Bridge #gls("api")s*: Many interoperability protocols offer #gls("api")s that provide access to transaction data. However, these #gls("api")s often have limitations in terms of data granularity, rate limits, and may not provide comprehensive coverage of all #glspl("cctx"). The data is also curated by the protocol developers, which may lead to biases or omissions in the dataset.
- *Blockchain Explorers*: Public blockchain explorers such as _Etherscan_ and _Arbiscan_ allow users to search for transactions, including #glspl("cctx"). However, issues with this approach are common with *Blockchain Data Aggregators*.

*Direct Node Access* involves connecting directly to the nodes of the blockchains involved in #glspl("cctx"). This method allows for comprehensive data collection, as it provides access to all transaction data without relying on third-party services. It covers #gls("EVM") blockchains, which are the most relevant for this thesis and concentrate the largest share of cross-chain volume. This is a deliberate scope decision: the #gls("EVM") ecosystem provides the mature tooling (RPC providers, log decoding, and ABI registries) required for direct node ingestion, whereas every non-EVM network (such as Solana) would require a bespoke parser and matching implementation. Extending the framework to non-EVM networks is left for future work. The main drawback of this approach is the complexity of implementation and the need for significant computational resources to process and store the data.

This chapter will cover the research and implementation of the data collection infrastructure. The aim of this infrastructure is to provide security researchers, #gls("defi") analysts, regulators and Web3 developers with a comprehensive and accurate dataset of #glspl("cctx") that can be used for various analyses, such as misbehavior detection, #gls("defi") analytics, usage patterns and performance evaluation of interoperability protocols, among others. A use case diagram of the data collection infrastructure is shown in @use-case-diagram.

== Data Collection Solution Architecture
The #gls("cctx") data collection infrastructure is designed to facilitate the gathering of comprehensive and accurate information across multiple blockchain networks and bridges. This infrastructure leverages *Direct Node Access* to ensure that all relevant transaction data is captured, providing a solid foundation for the subsequent analysis and evaluation of interoperability protocols and #gls("cctx") patterns. The infrastructure covers the following steps:
+ *RPC Selection*: Choosing the appropriate Remote Procedure Call (RPC) endpoints for each blockchain network to ensure reliable and efficient access to transaction data. #link("https://chainlist.org")[chainlist.org] is a useful resource for finding free RPC endpoints.
+ *Block Number Selection*: Obtaining the start and end block numbers for each network given timestamps for a search period. #link("https://api.findblock.xyz")[findblock.xyz] is a free (but sometimes unreliable) resource for finding block numbers corresponding to specific timestamps.
+ *Log Retrieval*: For each network, logs are retrieved for the specified block range, filtering for source or destination addresses that match the known contact addresses of the bridges being analyzed.
+ *Receipt Retrieval*: For each transaction, the corresponding receipt is retrieved to access detailed information, something that is important for a more in-depth analysis of the transaction's execution and its effects on the blockchain state.
+ *Event Retrieval*: The collected transactions are analyzed to identify events that are bridge-specific, which is crucial for transaction matching later on. This involves parsing the transaction data and receipts. A code snippet of the event retrieval and decoding logic for the _Circle CCTP V2_ bridge is in @rust-cctp-events(small prototype to demonstrate the concept).
+ *Data Decoding*: The fields from the transactions and events are decoded to extract meaningful information, such as the involved addresses, amounts, and other relevant parameters. This step is essential for understanding the context and implications of each transaction.
+ *Transaction Matching*: Transactions are matched across different blockchains to identify #glspl("cctx"). This step is essential for understanding the flow of assets and data between chains and for analyzing interoperability patterns.
+ *Data Storage*: The collected and processed data is stored in a structured format, such as a database, to facilitate efficient querying and analysis in later stages of the research.

A pipeline that covers these steps is shown in @data-collection-pipeline.

#figure(
  caption: [Data Collection Pipeline],
  image(
    "../Diagrams/DataCollection.svg",
    width: 80%,
  ),
  placement: top,
) <data-collection-pipeline>

== Implementation <sec:final-implementation>
The implementation is a modified version of #gls("XCDG"), due to its maturity and flexibility. #gls("XCDG") is written in _Python_ and uses _web3.py_, a Python library for interacting with the Ethereum blockchain, together with _SQLAlchemy_, an object-relational mapping (ORM) library, for database interactions. Given that the project was 2 years old at the time of this thesis, some of the code was outdated and had to be modified, but the overall structure and design of the project was maintained. Both #gls("XCDG") and this work therefore share the same #gls("EVM")-only data coverage; the distinction is not the data scope but the analysis layer, since #gls("XCDG") stops at data generation, whereas this thesis turns the resulting corpus into a graph and applies structural analytics to it.

To start testing with data produced by #gls("XCDG"), a #link("https://zenodo.org/records/15341722")[dataset] was used, which contains data from June to December 2024  covering #num[11285753] #glspl("cctx") that moved over *28 billion USD* in the following bridges and modes:
- _CCTP_ (V1) by _Circle_
- _CCIP_ by _Chainlink_
- _Across Protocol_
- _Stargate Finance_ (_Taxi_ and _Bus_ modes)

and these blockchains:
#align(center)[#grid(
    columns: 4,
    align: left,
    gutter: 4em,
    [
      - _Ethereum_
      - _Avalanche_
      - _BNB_
    ],
    [
      - _Base_
      - _Linea_
      - _Scroll_
    ],
    [
      - _Optimism_
      - _Arbitrum_
      - _Polygon_
    ],
    [
      - _Ronin_
      - _Gnosis_
    ],
  )
]

The eleven networks span the Ethereum L1, its major rollups (Base, Linea, Scroll, Optimism, and Arbitrum), and EVM sidechains (BNB Chain, Avalanche, Polygon, Gnosis, and Ronin), all of which are EVM-compatible. The analysis in this thesis is scoped to four protocols: CCTP, CCIP, Across, and Stargate Finance in _Taxi_ mode. The _Bus_ mode is excluded, as explained below.

The dataset was in the `.dump` format, a text format used to export data from _PostgreSQL_, a relational database management system (DBMS). The data was imported into a local PostgreSQL database using `psql`, the PostgreSQL command-line client, running one import command per dump. On my personal computer (running Linux, with an AMD Ryzen 7 7840HS processor and 16 GB of RAM), the import process took around 11 minutes. This was timed using the `time` command in the terminal, which measures the duration of `python load_dumps.py` (the script that runs the import commands, shown in @dump-import).

The dataset was then processed and normalized into a `Neo4j` graph database, a database management system that stores data as nodes and relationships, which is more suitable for analyzing the relationships between transactions and addresses in the context of #glspl("cctx"). Addresses in blockchains were mapped into nodes named `User`, while transactions were mapped into directed relationships named `SENT`. This can be seen in @python-import, where a handler is defined with a `create_transactions_batch` method. The resulting graph database contains *#num[3612029]* nodes (Users: unique `address + blockchain`) and *#num[7759703]* directed relationships (`SENT` #glspl("cctx")), providing a large dataset for analyzing interoperability patterns and evaluating the performance of different protocols. After the exclusion of Stargate Bus transactions, these relationships represent a total moved value of approximately 24.92 billion USD; these filtered graph-level figures are the ones used throughout the remainder of this thesis. @into-neo4j shows the pipeline for processing and normalizing the data into `Neo4j`. @sample-neo4j shows a sample of the `User` nodes and `SENT` relationships in the Neo4j graph database.

#figure(caption: [PostgreSQL into Neo4j (PostgreSQL dumps already in their respective databases)], image(
  "../Diagrams/IntoNeo4j.pdf",
  width: 45%,
))<into-neo4j>

In @into-neo4j, we can see that a `User` has the following properties:
- `address`: The blockchain address of the user.
- `blockchain`: The blockchain network the user is on (Ethereum, Arbitrum, Base, etc.).

The `SENT` relationship has the following properties:
- `amount_usd`: The amount of the transaction in USD.
- `src_timestamp`: The timestamp of the transaction on the source blockchain.
- `dst_timestamp`: The timestamp of the transaction on the destination blockchain.
- `src_fee_usd`: The fee paid for the transaction on the source blockchain in USD.
- `dst_fee_usd`: The fee paid for the transaction on the destination blockchain in USD.
- `src_transaction_hash`: The hash of the transaction on the source blockchain.
- `dst_transaction_hash`: The hash of the transaction on the destination blockchain.
- `bridge`: The bridge used for the transaction.

The relational dump is taken as the source of truth and no deduplication is applied, so repeated transfers between the same pair of nodes are preserved as distinct relationships; repetition is itself analytically relevant, and the matching pipeline is trusted as-is. Where an algorithm requires edge weights, the weight of a transaction is $log_10 ("amount_usd"+1)$, which compresses the heavy-tailed value distribution so that a few large transfers do not dominate a structural metric.

#figure(
  caption: [Sample of the `User` nodes and `SENT` relationships in the Neo4j graph database, focusing only on `amount_usd` and `bridge` properties of the `SENT` relationships for clarity.],
)[
  #set text(size: 9pt, hyphenate: false)
  #set table(fill: (x, y) => if y == 0 { gray })
  #table(
    columns: 6,
    table.header(
      [*Src_address*], [*Src_blockchain*], [*Amount (USD)*], [*Bridge*], [*Dst_address*], [*Dst_blockchain*]
    ),
    [0x2703...], [Arbitrum], [$approx$ #num[15363]], [CCTP], [0x4cb6...], [Base],
    [0x2703...], [Arbitrum], num[100], [CCTP], [0x4cb6...], [Avalanche],
    [0x2703...], [Arbitrum], num[20], [CCTP], [0x5367...], [Avalanche],
    [0x2703...], [Arbitrum], num[300], [CCTP], [0x5367...], [Avalanche],
  )
] <sample-neo4j>

Stargate _Bus_ transactions are excluded from the analysis because the _Bus_ configuration groups multiple transactions into a single one, which hides user-level interactions and makes it hard to analyze individual transactions and their patterns. This exclusion is why the graph totals reported above are lower than the source dataset totals (#num[11285753] #glspl("cctx") and over *28 billion USD*). Transferring the data into `Neo4j` took less than 5 minutes (once again on my personal computer, timed via the `time` command) due to the combined use of `Neo4j`'s batch import tool, which is optimized for large data imports, and `polars`, a data-frame library that enables efficient data manipulation. Instead of using an object-relational mapper such as `SQLAlchemy`, the data was read directly from the PostgreSQL database using the `read_database_uri` function of `polars`, backed by the `ADBC` (Arrow Database Connectivity) engine, a data-access interface for transferring data between databases and data-frame libraries. `ADBC` showcased even better performance than `connectorx` (the standard engine for reading from databases into `polars`), which was already very fast on a personal computer.

This entire process of importing the data into PostgreSQL and then normalizing it into `Neo4j` can be avoided if the insertion in `Neo4j` is done directly in #gls("XCDG"), in the transaction matching step. But given the fast processing time of the current pipeline, this was not a priority for this thesis and was left for future work.
