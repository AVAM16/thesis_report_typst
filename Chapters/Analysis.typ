#import "@preview/thesist:1.1.0": flex-caption, subfigure-grid
#import "@preview/glossarium:0.5.10": gls, glspl

= Data Analysis
The #gls("cctx") data was converted from a tabular format in PostgreSQL to a graph format in Neo4j, as described on @sec:final-implementation. Now that the data is in a more analyzable format, we can start analyzing it to identify patterns and insights about interoperability protocols and #gls("cctx") behavior.

== Cross-Chain Mixing Detection <sec:cross-chain-mixing-detection>
Malicious actors often use cross-chain transactions to obfuscate the origin and destination of funds, making it difficult to trace illicit activities. This process, known as cross-chain mixing, involves routing transactions through multiple chains and bridges to create complex transaction paths that hinder traceability. Detecting cross-chain mixing is crucial for enhancing the security and transparency of blockchain ecosystems.

An heuristic needed to be defined to identify potential cross-chain mixing patterns in the dataset. This heuristic is based on the following criteria:
- *Path Length*: A transaction path that involves multiple hops across different chains and bridges is more likely to be indicative of mixing behavior. We can adjust the *minimum* and *maximum path length* parameters to capture a range of potential mixing patterns.
- *Number of Different Bridges*: A transaction that utilizes multiple different bridges in its path may be more likely to be involved in mixing activities. We can set a threshold for the *minimum number of different bridges used* in a path consisting of multiple transactions.
- *Time Between Hops*: A short time interval between consecutive hops in a transaction path may suggest an attempt to quickly obfuscate the transaction trail, which is a common characteristic of mixing behavior. Also, the timestamps must be in chronological order, meaning that the timestamp of each hop must be greater than or equal to the timestamp of the previous hop in the path. We can adjust the *maximum time interval between hops* parameter.
- *Amount Consistency*: Transactions that involve similar amounts across different hops may indicate an attempt to maintain a consistent value while obfuscating the transaction path, which is a common tactic in mixing activities. We can set a threshold for the *maximum allowed variance in transaction amounts* across the hops in a path.

To find potential cross-chain mixing paths in the dataset, we can use Neo4j's _Cypher_ query language to search for transaction paths that meet the defined heuristic criteria. Neo4j's _APOC_ library #footnote[https://neo4j.com/labs/apoc/] provides the _Expand paths with config_ procedure, which allows us to efficiently explore transaction paths in the graph database with length between $x$ and $y$, with $x in [0, y[ " and" y in ]x, infinity[$ .

=== Performance Evaluation
After adjusting the heuristic parameters defined in the @sec:cross-chain-mixing-detection, we can find the number of potential cross-chain mixing paths in the dataset.

== Artificial Cross-Chain Transaction Detection
To inflate #gls("TVL") or create the illusion of activity on a bridge, some actors may perform artificial cross-chain transactions, which involve moving assets back and forth between chains without any real economic purpose. Detecting artificial cross-chain transactions is important for maintaining the integrity of blockchain ecosystems and preventing fraudulent activities. This detection can be performed by community detection algorithms. In the next subsections, various community detection algorithms are explored, all of them present on the _Graph Data Science_ library of Neo4j #footnote[https://neo4j.com/docs/graph-data-science/current/algorithms/community/].

=== Strongly Connected Components
Strongly Connected Components (SCC) are subgraphs in which every node is reachable from every other node. This algorithm @Mehlhorn:2017 fits well for detecting artificial cross-chain transactions, as it has a low false positive rate, meaning that it is less likely to incorrectly identify legitimate transactions as artificial. Given that the moved amounts are substantial, those amounts are never completely lost, but rather moved back and forth between chains, which creates a strongly connected component in the transaction graph. However, this algorithm has a high false negative rate, meaning that it may fail to identify some artificial transactions that do not form strongly connected components.

=== Louvain
