#import "@preview/thesist:1.1.0": flex-caption, subfigure-grid
#import "@preview/glossarium:0.5.10": gls, glspl
#import "@preview/zero:0.6.1": num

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
After adjusting the heuristic parameters defined in the @sec:cross-chain-mixing-detection, we can find the number of potential cross-chain mixing paths in the dataset. With the parameters set to:
- `min_hops`: 3,
- `max_hops`: -1 (no maximum)
- `min_distinct_bridges`: 2
- `max_time_diff`: 24 $times$ 60 $times$ 60 = 86400 seconds (1 day)
- `max_amount_variation`: 1000

We run the Cypher query available in @cypher-obfuscating and find *221* potential cross-chain mixing paths in the dataset. The maximum path length is *43* hops and the maximum number of different bridges used in a path is *3*. The distribution of potential cross-chain mixing paths by source and destination chains can be visualized in a heatmap, as shown in @obfuscating_transactions_heatmap.

#figure(
  caption: [Heatmap showing the distribution of potential cross-chain mixing paths by source and destination chains.],
  image("../Images/obfuscating_transactions_heatmap.svg", width: 80%),
) <obfuscating_transactions_heatmap>

As we can see in @obfuscating_transactions_heatmap, the most common start and end pairs for potential cross-chain mixing paths are from Base to Arbitrum and from Arbitrum to Arbitrum. This suggests that these chain pairs may be particularly popular for cross-chain mixing activities in the dataset. However, it is important to note that these findings are based on the defined heuristic and may not capture all potential cross-chain mixing paths, nor do they confirm that the identified paths are indeed involved in mixing activities. Further analysis and investigation would be needed to validate these findings and understand the underlying behaviors.

== Artificial Cross-Chain Transaction Detection
To inflate #gls("TVL") or create the illusion of activity on a bridge, some actors may perform artificial cross-chain transactions, which involve moving assets back and forth between chains without any real economic purpose. Detecting artificial cross-chain transactions is important for maintaining the integrity of blockchain ecosystems and preventing fraudulent activities. This detection can be performed by community detection algorithms. In the next subsections, various community detection algorithms are explored, all of them present on the _Graph Data Science_ library of Neo4j #footnote[https://neo4j.com/docs/graph-data-science/current/algorithms/community/]. Before applying the algorithms, we defined that no community should have more than 5000 nodes, as we consider that communities larger than that are unlikely to be involved in artificial cross-chain transactions. This threshold can be adjusted based on the specific characteristics of the dataset and the goals of the analysis.

This analysis is purely non-supervised, meaning that we do not have any labeled data to train a model. Instead, we rely on the structural properties of the transaction graph to identify potential artificial cross-chain transactions. Therefore, the choice of community detection algorithm is crucial, as it can significantly impact the results of the analysis. Otherwise, we could have used a supervised learning approach, where we would need to label a subset of the data as artificial or not, and then train a model to classify the transactions.

=== Strongly Connected Components
Strongly Connected Components (SCC) are subgraphs in which every node is reachable from every other node. This algorithm @Mehlhorn:2017 fits well for detecting artificial cross-chain transactions, as it has a low false positive rate, meaning that it is less likely to incorrectly identify legitimate transactions as artificial. Given that the moved amounts are substantial, those amounts are never completely lost, but rather moved back and forth between chains, which creates a strongly connected component in the transaction graph. However, this algorithm has a high false negative rate, meaning that it may fail to identify some artificial transactions that do not form strongly connected components.

After doing this analysis, we found *#num[34655]* strongly connected components. The biggest strongly connected component (no community crossed the 5000 node threshold) contains *#num[194]* nodes and *#num[337]* edges.

We then analyzed, for the top 500 strongly connected components by number of nodes, the relationship between the number of nodes and the total moved value in USD for all the transactions in the component. The results of this analysis can be found in @scc_nodes_vs_moved_value, which shows a scatter plot of the number of nodes and the total moved value in USD (in $log$ Scale) for the top 500 strongly connected components.

@scc_nodes_vs_moved_value showcases that most of the top 500 strongly connected components are relatively small in terms of the number of nodes, but they can still contain widely varying total moved values. Larger strongly connected components do not necessarily correspond to higher total moved values, which suggests that the size of a strongly connected component is not a strong predictor of the total moved value.

#figure(
  caption: [Scatter plot showing the relationship between the number of nodes and the total moved value in USD for the top 500 strongly connected components.],
  image("../Images/total_transaction_volume_vs_SCC_500_community_size.png", width: 90%),
) <scc_nodes_vs_moved_value>

To scientifically test the performance of the SCC algorithm in detecting artificial #glspl("cctx"), we evaluated the structural isolation of the detected networks using a conductance sweep analysis. Because obfuscation rings and fraudulent networks typically limit their exposure to the broader graph, their true communities should exhibit low conductance—meaning the vast majority of their transaction volume is strictly internal. To verify this, we took the core loops identified by the SCC algorithm, expanded them to include their immediate 1-hop neighborhoods (to minimize computational complexity), and ranked the nodes using Personalized PageRank @Brin:1998. PageRank assigns a higher score to nodes that receive more weighted transaction flow from the SCC core.

In this implementation, the Personalized PageRank update for a node $A$ can be expressed as:

$
  "PR"(A) = (1-d)v_A + d sum_(T in M_A) "PR"(T)/C(T)
$

Where $d$ is the damping factor, set to 0.85 as per the original PageRank paper. $M_A$ is the set of nodes pointing to $A$, and $C(T)$ is the out-degree of node $T$. The crucial difference from standard PageRank is the personalization vector $v_A$. In our case, $v_A = 1 slash abs(S)$ if node $A$ belongs to our original SCC core $S$, and $v_A = 0$ otherwise. This ensures that the random walk constantly restarts within the suspected community, keeping the highest scores localized strictly to the relevant neighborhood.

By iteratively calculating the conductance across these clusters, we can plot a profile that reveals the optimal mathematical boundary of each suspected fraud community.

Conductance($Phi$) evaluates the proportion of a cluster's transaction volume that leaks outside of its boundaries. For a given set of nodes $S$, the conductance is defined as:

$
  Phi(S) = "Cut"(S) / "Vol"(S)
$

Where:
- $"Cut"(S)$ is the total weight of the edges with exactly one endpoint in $S$ and the other endpoint outside of $S$.
- $"Vol"(S)$ is the total volume (sum of degrees or transaction weights) of all nodes within the set $S$.

In our localized subgraph implementation, the cut is computationally derived as $"Cut"(S) = "Vol"(S) - 2 times "InternalEdges"(S)$. A strict obfuscation ring isolating its funds will naturally seek to minimize this ratio, yielding a low conductance close to $0$.

@scc_conductance_sweep shows the average conductance sweep profile for the top 500 strongly connected components. The x-axis represents the percentage of nodes in the cluster, and the y-axis represents the average conductance value.

This approach follows the local graph partitioning framework of @Andersen:2007, which proposed using personalized PageRank sweeps in directed graphs to find sets of small conductance. The theoretical foundations for diffusion-based rankings are rooted in concepts such as the heat kernel PageRank @Chung:2007, but, in practice, personalized PageRank serves as an effective and computationally efficient substitute that produces high quality cuts.

#figure(
  caption: [Conductance sweep analysis for the Top 500 strongly connected components. The x-axis represents the percentage of nodes in cluster, and the y-axis represents the average conductance value.],
  image("../Images/average_conductance_sweep_profile_scc.png", width: 80%),
) <scc_conductance_sweep>

@scc_conductance_sweep proves that the algorithm is finding non-trivial, meaningful clusters rather than just returning isolated nodes or the entire graph. The Standard Deviation (shaded area) is quite wide, but it is normal for real-world datasets. Taking an SCC, expanding it to its 1-hop neighborhood, and using Personalized PageRank to sweep for conductance successfully identifies strong, mathematically sound sub-clusters within your transactional data.

The final phase of the evaluation isolated the optimal topological boundaries for each candidate community using the local minimum cut criterion derived from the Personalized PageRank sweep. Applying this boundary-setting method pruned an average of 15.25 peripheral 1-hop nodes per component, effectively stripping away noise and extracting the densely interacting structural core.

Across the resulting optimal subgraphs, the procedure yielded a highly distinct median conductance of *0.208*, indicating extremely strong internal cohesion with minimal outbound linkage. Furthermore, when evaluating these finalized clusters against a strict modularity threshold (Conductance($Phi$) < 0.35), 417 distinct high-confidence transactional hubs were definitively identified out of the 500 top cores. This is a *#num[#(417 / 500)]* ratio, which indicates a high level of confidence in the detected communities. This distribution of optimal clusters by size and conductance is visualized in @optimal_clusters_distribution, confirming that the isolated interaction rings maintain strong topological independence regardless of their node count.

#figure(
  caption: [Scatter plot detailing the distribution of optimal communities derived from the PageRank sweep. The red dashed line represents the high-confidence modularity threshold ($Phi$ < 0.35).],
  image("../Images/optimal_clusters_distribution.png"),
) <optimal_clusters_distribution>

Analyzing the prevalence of a single bridge per community (in the top 500), we found that *100%* of the communities contain transactions from a single bridge, which suggests that the detected communities are likely to be involved in artificial cross-chain transactions, as they are not diversified across multiple bridges.

The formula for calculating the statistic above is as follows:

Let $C$ be the set of all evaluated communities, and let $T_c$ be the set of all transactions within a specific community $c in C$. Furthermore, let $B_c$ represent the set of all unique bridges utilized in community $c$, and let $"bridge"(t)$ denote the bridge used by transaction $t$.

First, we calculate the proportion of transactions utilizing the most frequent bridge for a single community $c$, denoted as $P(c)$:


$
  P(c) = ( max_(b in B_c) |{ t in T_c | "bridge"(t) = b }| ) / (|T_c|)
$

Finally, we compute the average of these proportions across all detected communities:

$
  "Average Dominant Bridge Proportion" = 1 / (|C|) sum_(c in C) P(c)
$ <avg_dominant_bridge_proportion>

=== Weakly Connected Components
Weakly Connected Components (WCC) are subgraphs in which every node is reachable from every other node if the direction of edges is ignored. This algorithm @Anderson:1991 has a lower false negative rate than SCC, meaning that it is more likely to identify artificial transactions that do not form strongly connected components. However, it also has a higher false positive rate, meaning that it may incorrectly identify legitimate transactions as artificial.

After doing this analysis, we found *#num[163027]* weakly connected components. The biggest weakly connected component (under the 5000 node threshold) contains *#num[1339]* nodes and *#num[1339]* edges. Overall, bigger communities were found using WCC than SCC, which suggests a higher false positive rate, as expected.

Using the same formula as in @avg_dominant_bridge_proportion, we found that the Average Dominant Bridge Proportion of the top 500 weakly connected components contain transactions is *#num[#(0.9823767378355475 * 100)]%* (*57* communities had at least a different bridge from the dominant one), which suggests less confidence in the detected communities compared to SCC, as they are more diversified across multiple bridges.

=== Louvain
Louvain is a community detection algorithm that optimizes modularity, which measures the density of edges within communities compared to edges between communities. This algorithm @Lu:2015 is a hierarchical clustering algorithm and a popular choice for community detection in large graphs due to its efficiency and scalability

After doing this analysis, we found *#num[244091]* communities. The biggest community (under the 5000 node threshold) contains *#num[1614]* nodes and *#num[7717]* edges. Overall, bigger communities were found using Louvain than SCC, which suggests a higher false positive rate, as expected.

Using the same formula as in @avg_dominant_bridge_proportion, we found that the Average Dominant Bridge Proportion of the top 500 Louvain communities contain transactions is *#num[#(0.9322787497029056 * 100)]%* (*194* communities had at least a different bridge from the dominant one), which suggests less confidence in the detected communities compared to SCC and WCC, as they are more diversified across multiple bridges.

=== Chosen Algorithm
Given the trade-offs between false positive and false negative rates of the different algorithms, we chose to use the Strongly Connected Components (SCC) algorithm for detecting artificial cross-chain transactions in our dataset. This choice is based on our preference for minimizing false positives, as we want to avoid incorrectly labeling legitimate transactions as artificial. However, it is important to acknowledge that this choice may result in some false negatives, meaning that some artificial transactions may not be detected if they do not form strongly connected components. Future work could explore combining multiple algorithms or adjusting parameters to balance the trade-offs between false positives and false negatives more effectively.

== Protocol Fee Analysis
Fees are an important aspect of cross-chain transactions, as they can impact the cost and efficiency of using interoperability protocols. Analyzing protocol fees can provide insights into the economic incentives for users.

The first step in analyzing protocol fees was to obtain the average fee (in USD and for the src and dst chains) for each bridge in the dataset. Outliers (transactions where $"src_fee_usd" + "dst_fee_usd" > "fee_usd"$ and NULL fees were treated as 0) were removed. The results of this analysis can be found in @avg_fees_table.

#figure(
  caption: [Average fee (in USD) for each bridge in the dataset. Outliers have been removed. Rounded to 3 decimal places.],
  placement: none,
)[
  #set text(size: 9pt, hyphenate: false)
  #set table(fill: (x, y) => if y == 0 { gray })
  #table(
    columns: 3,
    table.header([*Bridge*], [*Avg Src Fee (USD)*], [*Avg Dst Fee (USD)*]),
    [CTTP], num[0.7984717421998093], num[4.524504408323653],
    [Stargate Taxi], num[0.9208073542296791], num[0.09544459715292201],
    [CCIP], num[2.214479035941734], num[1.3843577449398234],
    [Across], num[0.49827542708321987], num[0.504067162527289],
  )
] <avg_fees_table>

These results show that Across has the lowest average source fee, while Stargate Taxi has the lowest average destination fee. Across's average source fee is almost equal to its average destination fee, which suggests that it has a more balanced fee structure compared to the other bridges. CCTP has an incredibly high average destination fee compared to its average source fee, which may indicate that it is more expensive to receive assets on the destination chain than to send them from the source chain. This issue was tackled by CCTP V2, where standard transfer fees are 0. But @avg_fees_table does not show the entire picture due to ignoring the frequency of transactions to/from each blockchain. For example, if most transactions on CCTP are from a chain with a low source fee to a chain with a high destination fee, the average fees may not accurately reflect the typical cost of using CCTP for cross-chain transactions. Therefore, a more detailed analysis of the fee structure and transaction patterns for each bridge is in @avg_fee_by_chain_pair_and_bridge, which shows the average fee (in USD) by chain pair for each bridge in the dataset. Outliers have been removed following the same criteria as above, and values are rounded to 2 decimal places.

#figure(
  caption: [Average Fee (in USD) by chain pair for each bridge in the dataset. Outliers have been removed. Rounded to 2 decimal places.],
  image("../Images/avg_fee_by_chain_pair_and_bridge.png"),
)<avg_fee_by_chain_pair_and_bridge>

We can see that Polygon has an substantially high average destination fee on CCTP. In Stargate Taxi, the average source fee for transactions from Ethereum stands out as particularly high, specially with low fees all across the board for the other chains. In CCIP and Across, the average source fee for transactions both from and to Ethereum is also notably high, also with low fees for the other chains. This graph also shows that CCTP supports less chain pairs than the other bridges.

== Protocol Usage Analysis
This study analyzes *#num[3864421]* Across transactions, *#num[3291711]* Stargate Taxi transactions, *#num[592141]* CCTP transactions, and *#num[11430]* CCIP transactions. It shows a substantial difference in the number of transactions for each bridge, with Across and Stargate Taxi having significantly more transactions than CCTP and CCIP. This can make the analysis of CCTP and CCIP more challenging due to the smaller sample size.

The total moved value in USD for each bridge in the dataset is as follows: Stargate Taxi has the highest total moved value of *#num[10413349757.499273]*, followed by CCTP with *#num[8567499547.37248]*, Across with *#num[5513691572.699947]*, and CCIP with *#num[427714608.21757627]*. This indicates that Stargate Taxi is the most widely used bridge in terms of total value moved, even while having less transactions than Across.CCTP has a higher total moved value than Across, despite having significantly fewer transactions, which suggests that CCTP is used for larger transactions on average compared to Across.

To further analyze the usage of each bridge, we can look at the percentage of total transactions by chain pair for each bridge. This analysis can provide insights into which chain pairs are most commonly used for cross-chain transactions on each bridge, and how the usage patterns differ between bridges. The results of this analysis can be found in @percentage_by_chain_pair_and_bridge, which shows the percentage of total transactions by chain pair for each bridge in the dataset. Values are rounded to a single decimal place.

#figure(
  caption: [Percentage of Total Transactions by Chain Pair for Each Bridge. Rounded to 1 decimal place.],
  image("../Images/route_percentage_by_chain_pair.png"),
)<percentage_by_chain_pair_and_bridge>

In @percentage_by_chain_pair_and_bridge, we can see that the most common chain pair for Across is from Arbitrum to Base. For CCIP, the most common chain pair is from BNB Chain to Base. For CCTP, the most common chain pairs are from Base to Arbitrum and vice versa. For Stargate Taxi, the most common chain pairs are from Arbitrum to Base and from Arbitrum to Optimism. The prevalence of transactions from Arbitrum to Base across multiple bridges suggests that this chain pair is particularly popular for cross-chain transactions.

== Asset Flow Analysis
