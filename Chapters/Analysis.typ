#import "@preview/thesist:1.1.0": flex-caption, subfigure-grid
#import "@preview/glossarium:0.5.10": gls, glspl
#import "@preview/zero:0.7.0": num

= Data Analysis <sec:data-analysis>
The #gls("cctx") data was converted from a tabular format in PostgreSQL to a graph format in Neo4j, as described on @sec:final-implementation. Now that the data is in a more analyzable format, we can start analyzing it to identify patterns and insights about interoperability protocols and #gls("cctx") behavior.

This chapter presents the core analytical work of this thesis. Leveraging the graph representation described above, it investigates interoperability protocols from two complementary perspectives. From an *economic* standpoint, it characterizes how these protocols are actually used in practice: how much value they move, which source-destination chain pairs dominate their traffic, and how their fee structures shape user routing decisions. From a *security* standpoint, it studies how #glspl("cctx") can be abused for illicit purposes, such as money laundering, market manipulation, and theft. To that end, the analysis does not rely on a single technique; instead, it combines well-established graph algorithms, such as community detection and PageRank-based ranking, with heuristics specifically designed for the cross-chain context and expressed as Cypher queries over the graph database. Because no labeled ground truth is available, the entire analysis is *unsupervised*: every result derives from the structural properties of the transaction graph. The findings should therefore be read as candidate indicators of suspicious behavior that warrant deeper investigation, rather than as definitive proof of malicious intent.

The analysis is intended as a proof of work rather than a performance evaluation: the objective is to show that each class of misbehavior leaves a structural signature that can be recovered at scale from raw node data, and to provide the pipelines that recover it. The counts reported in this chapter therefore enumerate candidate structures satisfying each heuristic over the full dataset; they are not validated detections (see the limitations discussed in @sec:conclusion).

These candidates are not expected to arise from ordinary bridge usage: organic activity terminates in economically explicable ways, and no legitimate user has an incentive to (i) route value through three or more hops across at least two bridges while keeping the amount nearly constant, (ii) cycle funds back to the originating node while absorbing fees and price risk, (iii) split a payment into dozens of near-identical transfers within minutes, or (iv) move an address's balance across a bridge seconds after the first withdrawal. Each behavior costs the sender with no plausible benefit, which is why they serve as behavioral signatures of obfuscation, incentive farming, and automated exit. This reasoning motivates the heuristics but does not replace ground truth.

The remainder of this chapter is organized as follows. @sec:cross-chain-mixing-detection looks for potential *cross-chain mixing* paths, that is, multi-hop routes that may be used to obfuscate the provenance and destination of funds. @sec:misbehavior-detection then targets *artificial* #glspl("cctx"), comparing three community detection algorithms (Strongly Connected Components, Weakly Connected Components, and Louvain) and refining their output with conductance sweeps to isolate transaction rings that serve no real economic purpose. The analysis subsequently moves to the economic dimension of interoperability: @sec:protocol-fee-analysis examines the fee structure of each protocol, and @sec:protocol-usage-analysis quantifies how transaction volume and moved value are distributed across chain pairs. Afterwards, @sec:security-analysis investigates four widely recognized kinds of illicit activity in the cross-chain setting: Sybil attacks, wash trading, smurfing, and fast wallet drainage. Finally, the chapter positions the proposed approach against existing solutions and concludes with a summary of the main findings.

== Cross-Chain Mixing Detection <sec:cross-chain-mixing-detection>
Malicious actors often use #glspl("cctx") to obfuscate the origin and destination of funds, making it difficult to trace illicit activities. This process, known as cross-chain mixing, involves routing transactions through multiple chains and bridges to create complex transaction paths that hinder traceability. Detecting cross-chain mixing is crucial for enhancing the security and transparency of blockchain ecosystems.

In what follows, a *hop* refers to a single cross-chain transaction: one `SENT` relationship between two `User` nodes as modeled in @sec:final-implementation. A *transaction path* is a sequence of consecutive hops in which the destination of one transaction is also the source of the next, and the *path length* is the number of hops it contains. Since each individual transaction only ever links a sender on one blockchain to a recipient on another, no single blockchain shows the full route by itself; the path only becomes visible when we traverse the graph and stitch together the transactions that share intermediate addresses.

A heuristic needed to be defined to identify potential cross-chain mixing patterns in the dataset. This heuristic is based on the following criteria:
- *Path Length*: A transaction path that involves multiple hops across different chains and bridges is more likely to be indicative of mixing behavior. We can adjust the *minimum* and *maximum path length* parameters to capture a range of potential mixing patterns.
- *Number of Different Bridges*: A transaction that utilizes multiple different bridges in its path may be more likely to be involved in mixing activities. We can set a threshold for the *minimum number of different bridges used* in a path consisting of multiple transactions.
- *Time Between Hops*: A short time interval between consecutive hops in a transaction path may suggest an attempt to quickly obfuscate the transaction trail, which is a common characteristic of mixing behavior. Also, the timestamps must be in chronological order, meaning that the timestamp of each hop must be greater than or equal to the timestamp of the previous hop in the path. We can adjust the *maximum time interval between hops* parameter.
- *Amount Consistency*: Transactions that involve similar amounts across different hops may indicate an attempt to maintain a consistent value while obfuscating the transaction path, which is a common tactic in mixing activities. We can set a threshold for the *maximum allowed variance in transaction amounts* across the hops in a path.

Each criterion captures a property that a deliberate obfuscation chain must have and an ordinary transfer does not: enough hops to break the direct counterparty link between origin and cash-out, more than one bridge to cross trust domains and disrupt any single provider's view, hops close in time to belong to one deliberate sequence, and a value preserved across hops, which distinguishes a chain of transfers from unrelated payments.

To find potential cross-chain mixing paths in the dataset, we use Neo4j's _Cypher_ query language to search for transaction paths that meet the defined heuristic criteria. Neo4j's _APOC_ library #footnote[https://neo4j.com/labs/apoc/] provides the _Expand paths with config_ procedure, which allows us to efficiently explore transaction paths in the graph database with length between $x$ and $y$, with $x in [0, y[ " and" y in ]x, infinity[$ . Operationally, the query expands the `SENT` relationships from each source node, pruning a branch as soon as the hop count or the elapsed time exceeds the configured bounds, accumulating the bridges and amounts used along each surviving branch, and emitting a path once it has traversed at least two distinct bridges while keeping the transferred values within the amount tolerance.

=== Performance Evaluation
After adjusting the heuristic parameters defined in @sec:cross-chain-mixing-detection, we can evaluate the number of candidate cross-chain mixing paths in the dataset. With the parameters set to:
- `min_hops`: 3,
- `max_hops`: -1 ($infinity$ hops),
- `min_distinct_bridges`: 2
- `max_time_diff`: 24 $times$ 60 $times$ 60 = 86400 seconds (1 day)
- `max_amount_variation`: 1000

These values follow from the reasoning above. A single hop links an origin directly to a cash-out address, and a path of two hops already introduces one intermediate address, so three hops is not a structural requirement but the shortest length that forces the value through *two* intermediate addresses and two relay steps. A single relay step is common enough in ordinary bridging (receiving funds on one chain and forwarding them to another) that it carries little evidential weight on its own, whereas requiring two relays filters those cases out while still leaving paths that are cheap to enumerate. Two distinct bridges is the smallest number that leaves a single trust domain, one day covers typical settlement latency while excluding dormant funds, and 1000 USD tolerates fee and price drift across stable-value transfers without admitting unrelated amounts.

We ran the Cypher query available in @cypher-obfuscating and found *221* heuristically confident cross-chain mixing paths in the dataset in 1 min 17.2 s. The longest path comprised *43* sequential hops and crossed up to *3* different bridges. The distribution of potential cross-chain mixing paths by source and destination chains can be visualized in a heatmap, as shown in @obfuscating_transactions_heatmap.

#figure(
  caption: [Heatmap showing the distribution of potential cross-chain mixing paths by source and destination chains.],
  image("../Images/obfuscating_transactions_heatmap.svg", width: 80%),
) <obfuscating_transactions_heatmap>

As we can see in @obfuscating_transactions_heatmap, the most common start and end pairs for potential cross-chain mixing paths are from Base to Arbitrum and from Arbitrum to Arbitrum. This suggests that these chain pairs may be particularly popular for cross-chain mixing activities in the dataset. However, these findings are based on the defined heuristic and may not capture all potential cross-chain mixing paths, nor do they confirm that the identified paths are indeed involved in mixing activities. Further analysis and investigation would be needed to validate these findings and understand the underlying behaviors.

== Artificial Cross-Chain Transaction Detection <sec:misbehavior-detection>
To inflate #gls("TVL") or create the illusion of activity on a bridge, some actors may perform artificial #glspl("cctx"), which involve moving assets back and forth between chains without any real economic purpose. Detecting artificial #glspl("cctx") is important for maintaining the integrity of blockchain ecosystems and preventing fraudulent activities. This detection can be performed by community detection algorithms. In the next subsections, various community detection algorithms are explored, all of them present on the _Graph Data Science_ library of Neo4j #footnote[https://neo4j.com/docs/graph-data-science/current/algorithms/community/]. The algorithms are evaluated over the global graph topology, unweighted, since component structure follows from connectivity rather than from transfer value. Before applying them, we capped the size of a candidate community at 5000 nodes. This cap is a scoping decision for the candidate set rather than a claim about how large an artificial #gls("TVL") ring may be: the conductance-refinement step described below requires one Personalized PageRank computation per candidate, so an upper bound keeps the candidate set inspectable and the sweeps affordable, while a component spanning a large fraction of the graph is by construction an aggregate of unrelated activity rather than a coherent community. The cap does not affect SCC, the algorithm ultimately chosen, and only prunes the largest components returned by WCC and Louvain, so the counts reported below are independent of this threshold. Because the value itself is a compromise between feasibility and coverage, the results should be read as a ranking of candidates rather than as a partition of the graph.

This analysis is purely unsupervised, meaning that we do not have any labeled data to train a model. Instead, we rely on the structural properties of the transaction graph to identify potential artificial #glspl("cctx"). Therefore, the choice of community detection algorithm is crucial, as it can significantly impact the results of the analysis. Otherwise, we could have used a supervised learning approach, where we would need to label a subset of the data as artificial or not, and then train a model to classify the transactions.

=== Strongly Connected Components
Strongly Connected Components (SCC) are subgraphs in which every node is reachable from every other node. This algorithm @Mehlhorn:2017 fits well for detecting artificial #glspl("cctx"), as it has a low false positive rate, meaning that it is less likely to incorrectly identify legitimate transactions as artificial. Given that the moved amounts are substantial, those amounts are never completely lost, but rather moved back and forth between chains, which creates a strongly connected component in the transaction graph. However, this algorithm has a high false negative rate, meaning that it may fail to identify some artificial transactions that do not form strongly connected components.

After doing this analysis, shown in @gds-queries, we found *#num[34655]* strongly connected components. The graph projection took 4.1 s and the SCC computation 1 min 31.7 s. The biggest strongly connected component (no community crossed the 5000 node threshold) contains *#num[194]* nodes and *#num[337]* edges.

We then analyzed, for the top 500 strongly connected components by number of nodes, the relationship between the number of nodes and the total moved value in USD for all the transactions in the component. The results of this analysis can be found in @scc_nodes_vs_moved_value, which shows a scatter plot of the number of nodes and the total moved value in USD (in $log$ Scale) for the top 500 strongly connected components.

@scc_nodes_vs_moved_value showcases that most of the top 500 strongly connected components are relatively small in terms of the number of nodes, but they can still contain widely varying total moved values. Larger strongly connected components do not necessarily correspond to higher total moved values, which suggests that the size of a strongly connected component is not a strong predictor of the total moved value.

#figure(
  caption: [Scatter plot showing the relationship between the number of nodes and the total moved value in USD for the top 500 strongly connected components.],
  image("../Images/total_transaction_volume_vs_SCC_500_community_size.svg", width: 90%),
) <scc_nodes_vs_moved_value>

To test how well the SCC algorithm isolates these candidate structures, we evaluated the structural isolation of the flagged networks using a conductance sweep analysis. Because obfuscation rings and fraudulent networks typically limit their exposure to the broader graph, their true communities should exhibit low conductance: meaning the vast majority of their transaction volume is strictly internal. To verify this, we took the top 500 components by number of nodes identified by the SCC algorithm, expanded them to include their immediate 1-hop neighborhoods, and ranked the nodes using Personalized PageRank @Brin:1998. Ranking by size targets the components carrying the most activity, and limiting the sweep to 500 candidates keeps the computation feasible, since it requires one Personalized PageRank computation and one conductance evaluation per candidate. One hop suffices because conductance is determined by the boundary of a set: nodes one hop away define that boundary, whereas further nodes add volume from unrelated activity without revealing additional internal structure. The expansion is therefore a bounded approximation of the local neighborhood, not an exhaustive search. PageRank assigns a higher score to nodes that receive more weighted transaction flow from the SCC core. The Personalized PageRank computation for the 500 candidates took 3 min 50.7 s.

In this implementation, the Personalized PageRank update for a node $A$ can be expressed as:

$
  "PR"(A) = (1-d)v_A + d sum_(T in M_A) "PR"(T)/C(T)
$ <page_rank_formula>

where $d$ is the damping factor, set to 0.85 as per the original PageRank paper. $M_A$ is the set of nodes pointing to $A$, and $C(T)$ is the out-degree of node $T$. The crucial difference from standard PageRank is the personalization vector $v_A$. In our case, $v_A = 1 slash abs(S)$ if node $A$ belongs to our original SCC core $S$, and $v_A = 0$ otherwise. This ensures that the random walk constantly restarts within the suspected community, keeping the highest scores localized strictly to the relevant neighborhood.

By iteratively calculating the conductance across these clusters, we can plot a profile that reveals the optimal mathematical boundary of each suspected fraud community.

Conductance($Phi$) evaluates the proportion of a cluster's transaction volume that leaks outside of its boundaries. For a given set of nodes $S$, the conductance is defined as:

$
  Phi(S) = "Cut"(S) / "Vol"(S)
$ <conductance_formula>

Where:
- $"Cut"(S)$ is the total weight of the edges with exactly one endpoint in $S$ and the other endpoint outside of $S$.
- $"Vol"(S)$ is the total volume (sum of degrees or transaction weights) of all nodes within the set $S$.

In our localized subgraph implementation, the cut is computationally derived as $"Cut"(S) = "Vol"(S) - 2 times "InternalEdges"(S)$. A strict obfuscation ring isolating its funds will naturally seek to minimize this ratio, yielding a low conductance close to $0$. The cutoff $Phi < 0.35$ used below is a reporting threshold, not a validated decision boundary: because $"Vol"(S)$ aggregates the weight incident to $S$, it requires at least 65% of a candidate's transaction weight to stay inside the set, which is stricter than the even split at $Phi = 0.5$, while keeping the candidate set large enough to inspect.

@scc_conductance_sweep shows the average conductance sweep profile for the top 500 strongly connected components. The x-axis represents the percentage of nodes in the cluster, and the y-axis represents the average conductance value.

This approach follows the local graph partitioning framework of @Andersen:2007, which proposed using personalized PageRank sweeps in directed graphs to find sets of small conductance. The theoretical foundations for diffusion-based rankings are rooted in concepts such as the heat kernel PageRank @Chung:2007, but, in practice, personalized PageRank serves as an effective and computationally efficient substitute that produces high quality cuts.

#figure(
  caption: [Conductance sweep analysis for the Top 500 strongly connected components. The x-axis represents the percentage of nodes in cluster, and the y-axis represents the average conductance value.],
  image("../Images/average_conductance_sweep_profile_scc.svg", width: 80%),
) <scc_conductance_sweep>

@scc_conductance_sweep indicates that the algorithm is finding non-trivial, meaningful clusters rather than just returning isolated nodes or the entire graph. The standard deviation (shaded area) is quite wide, but it is normal for real-world datasets. Expanding an SCC to its 1-hop neighborhood and using Personalized PageRank to sweep for conductance identifies structurally cohesive sub-clusters within the transaction data.

The final phase of the evaluation isolated the optimal topological boundaries for each candidate community using the local minimum cut criterion derived from the Personalized PageRank sweep. Applying this boundary-setting method pruned an average of *15.25* peripheral 1-hop nodes per component, effectively stripping away noise and extracting the densely interacting structural core.

Across the resulting optimal subgraphs, the procedure yielded a median optimal conductance of *0.208*, indicating strong internal cohesion with minimal outbound linkage. Furthermore, 417 of the 500 top cores met the heuristic isolation threshold (Conductance($Phi$) < 0.35), a *#num[#(417 / 500)]* ratio. This distribution of optimal clusters by size and conductance is visualized in @optimal_clusters_distribution_scc, indicating that the isolated interaction rings maintain strong topological independence regardless of their node count.

#figure(
  caption: [Scatter plot detailing the distribution of optimal communities derived from the PageRank sweep for SCC. The red dashed line represents the heuristic isolation threshold ($Phi$ < 0.35).],
  image("../Images/optimal_clusters_distribution_scc.svg"),
) <optimal_clusters_distribution_scc>

Analyzing the prevalence of a single bridge per community (in the top 500), we found that *100%* of these communities contain transactions from a single bridge, which suggests that they are candidates for artificial #glspl("cctx"), as they are not diversified across multiple bridges.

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

To further refine the SCC candidate set, we also performed a local seed expansion analysis around the most structurally important nodes. For each strongly connected component, we performed the following steps:
+ Ranking nodes by a combined score of weighted degree and cumulative transaction volume
+ Expanding the top-ranked seeds to their 1-hop neighborhoods
+ Recomputing the Personalized PageRank and conductance on these subgraphs

This procedure took 16 min 12.8 s and generated *3783* seed expansions, of which *2493* produced conductance values below the heuristic isolation threshold $Phi < 0.35$. These low-conductance expansions identify tighter and more internally cohesive substructures than the raw SCC cores alone, and therefore provide a practical way to prioritize the most suspicious neighborhoods in an otherwise unsupervised setting. Importantly, this step should be interpreted as a candidate-ranking mechanism rather than a definitive proof of artificial activity: it highlights the SCC neighborhoods that are most structurally isolated and most likely to contain obfuscation behavior, but it does not by itself establish malicious intent.

@scc_seed_conductance_distribution shows the distribution of conductance values for the seed expansions of the top 500 strongly connected components. The red dashed line represents the heuristic isolation threshold ($Phi$ < 0.35). The distribution shows that a significant portion of the seed expansions have conductance values below the threshold, which suggests that they are well isolated from the rest of the graph and therefore more plausible candidates for artificial #glspl("cctx"). However, there are still many seed expansions with conductance values above the threshold, which suggests that they are not as well isolated and therefore less likely to be involved in artificial #glspl("cctx").

#figure(
  caption: [Bar chart showing the distribution of conductance values for the seed expansions of the top 500 strongly connected components. The red dashed line represents the heuristic isolation threshold ($Phi$ < 0.35).],
  image("../Images/scc_seed_conductance_distribution.svg", width: 80%),
  placement: bottom,
) <scc_seed_conductance_distribution>

=== Weakly Connected Components
Weakly Connected Components (WCC) are subgraphs in which every node is reachable from every other node if the direction of edges is ignored. This algorithm @Anderson:1991 has a lower false negative rate than SCC, meaning that it is more likely to identify artificial transactions that do not form strongly connected components. However, it also has a higher false positive rate, meaning that it may incorrectly identify legitimate transactions as artificial.

After doing this analysis, we found *#num[163027]* weakly connected components. The biggest weakly connected component (under the 5000 node threshold) contains *#num[1339]* nodes and *#num[1339]* edges. Overall, bigger communities were found using WCC than SCC, which suggests a higher false positive rate, as expected.

@wcc_nodes_vs_moved_value differs from @scc_nodes_vs_moved_value in that there is a wider vertical distribution of communities, even for smaller communities, which suggests that the size of a weakly connected component is an even weaker predictor of the total moved value compared to strongly connected components.

#figure(
  caption: [Scatter plot showing the relationship between the number of nodes and the total moved value in USD for the top 500 weakly connected components.],
  image("../Images/total_transaction_volume_vs_WCC_500_community_size.svg", width: 90%),
  placement: bottom,
) <wcc_nodes_vs_moved_value>

Using the same formula as in @avg_dominant_bridge_proportion, we found that the Average Dominant Bridge Proportion of the top 500 weakly connected components is *#num[#(0.9823767378355475 * 100)]%* (*57* communities used at least one non-dominant bridge), which suggests less confidence in the detected communities compared to SCC, as they are more diversified across multiple bridges.

=== Louvain
Louvain is a community detection algorithm that optimizes modularity, which measures the density of edges within communities compared to edges between communities. This algorithm @Lu:2015 is a hierarchical clustering algorithm and a popular choice for community detection in large graphs due to its efficiency and scalability.

After doing this analysis, we found *#num[244091]* communities. The biggest community (under the 5000 node threshold) contains *#num[1614]* nodes and *#num[7717]* edges. Overall, bigger communities were found using Louvain than SCC, which suggests a higher false positive rate, as expected.

@louvain_nodes_vs_moved_value has an even bigger vertical distribution of communities compared to @wcc_nodes_vs_moved_value, which suggests that the size of a Louvain community is an even weaker predictor of the total moved value compared to strongly and weakly connected components.

#figure(
  caption: [Scatter plot showing the relationship between the number of nodes and the total moved value in USD for the top 500 Louvain communities.],
  image("../Images/total_transaction_volume_vs_Louvain_500_community_size.svg", width: 90%),
  placement: top,
) <louvain_nodes_vs_moved_value>

Using the same formula as in @avg_dominant_bridge_proportion, we found that the Average Dominant Bridge Proportion of the top 500 Louvain communities is *#num[#(0.9322787497029056 * 100)]%* (*194* communities used at least one non-dominant bridge), which suggests less confidence in the detected communities compared to SCC and WCC, as they are more diversified across multiple bridges.

=== Chosen Algorithm
Given the trade-offs between false positive and false negative rates of the different algorithms, we chose to use the Strongly Connected Components (SCC) algorithm for detecting artificial #glspl("cctx") in our dataset. This choice is based on our preference for minimizing false positives, as we want to avoid incorrectly labeling legitimate transactions as artificial.

Using the seed expansion technique described previously, we can further refine the detected communities and prioritize the most suspicious ones for further investigation. This approach allows us to identify tightly-knit clusters of transactions that are structurally isolated from the rest of the graph, which is a strong indicator of potential artificial #glspl("cctx").

However, it is important to acknowledge that this choice may result in some false negatives, meaning that some artificial transactions may not be detected if they do not form strongly connected components. Future work could explore combining multiple algorithms or adjusting parameters to balance the trade-offs between false positives and false negatives more effectively.

== Protocol Fee Analysis <sec:protocol-fee-analysis>
Fees are an important aspect of cross-chain interoperability, as they can impact the cost and efficiency of using interoperability protocols. Analyzing protocol fees can provide insights into the economic incentives for users.

The first step in analyzing protocol fees was to obtain the average fee (in USD and for the src and dst chains) for each bridge in the dataset, as seen in @cypher-fee-analysis. Outliers (transactions where $"src_fee_usd" + "dst_fee_usd" > "fee_usd"$, with `NULL` fees treated as 0) were removed. The results of this analysis can be found in @avg_fees_table.

#figure(
  caption: [Average fee (in USD) for each bridge in the dataset. Outliers have been removed. Rounded to 3 decimal places.],
  placement: none,
)[
  #set text(size: 9pt, hyphenate: false)
  #set table(fill: (x, y) => if y == 0 { gray })
  #table(
    columns: 3,
    table.header([*Bridge*], [*Avg Src Fee (USD)*], [*Avg Dst Fee (USD)*]),
    [CCTP], num[0.7984717421998093], num[4.524504408323653],
    [Stargate Taxi], num[0.9208073542296791], num[0.09544459715292201],
    [CCIP], num[2.214479035941734], num[1.3843577449398234],
    [Across], num[0.49827542708321987], num[0.504067162527289],
  )
] <avg_fees_table>

These results show that Across has the lowest average source fee, while Stargate Taxi has the lowest average destination fee. Across's average source fee is almost equal to its average destination fee, which suggests that it has a more balanced fee structure compared to the other bridges. CCTP has an incredibly high average destination fee compared to its average source fee, which may indicate that it is more expensive to receive assets on the destination chain than to send them from the source chain. This issue was tackled by CCTP V2, where standard transfer fees are 0. But @avg_fees_table does not show the entire picture due to ignoring the frequency of transactions to/from each blockchain. For example, if most transactions on CCTP are from a chain with a low source fee to a chain with a high destination fee, the average fees may not accurately reflect the typical cost of using CCTP for #glspl("cctx"). Therefore, a more detailed analysis of the fee structure and transaction patterns for each bridge is shown in @avg_fee_by_chain_pair_and_bridge, which shows the average fee (in USD) by chain pair for each bridge in the dataset. Outliers have been removed following the same criteria as above, and values are rounded to 2 decimal places.

#figure(
  caption: [Average Fee (in USD) by chain pair for each bridge in the dataset. Outliers have been removed. Rounded to 2 decimal places.],
  image("../Images/avg_fee_by_chain_pair_and_bridge.png"),
)<avg_fee_by_chain_pair_and_bridge>

We can see that Polygon has a substantially high average destination fee on CCTP. In Stargate Taxi, the average source fee for transactions from Ethereum stands out as particularly high, especially with low fees all across the board for the other chains. In CCIP and Across, the average source fee for transactions both from and to Ethereum is also notably high, with low fees for the other chains. This graph also shows that CCTP supports fewer chain pairs than the other bridges.

== Protocol Usage Analysis <sec:protocol-usage-analysis>
This study analyzes *#num[3864421]* Across transactions, *#num[3291711]* Stargate Taxi transactions, *#num[592141]* CCTP transactions, and *#num[11430]* CCIP transactions. It shows a substantial difference in the number of transactions for each bridge, with Across and Stargate Taxi having significantly more transactions than CCTP and CCIP. This can make the analysis of CCTP and CCIP more challenging due to the smaller sample size.

The total moved value in USD for each bridge in the dataset is as follows: Stargate Taxi has the highest total moved value of *#num[10413349757.499273]*, followed by CCTP with *#num[8567499547.37248]*, Across with *#num[5513691572.699947]*, and CCIP with *#num[427714608.21757627]*. This indicates that Stargate Taxi is the most widely used bridge in terms of total value moved, even while having fewer transactions than Across. CCTP has a higher total moved value than Across, despite having significantly fewer transactions, which suggests that CCTP is used for larger transactions on average compared to Across.

To further analyze the usage of each bridge, we can look at the percentage of total transactions by chain pair for each bridge, as shown in @cypher-usage-analysis. This analysis can provide insights into which chain pairs are most commonly used for #glspl("cctx") on each bridge, and how the usage patterns differ between bridges. The results of this analysis can be found in @percentage_by_chain_pair_and_bridge, which shows the percentage of total transactions by chain pair for each bridge in the dataset. Values are rounded to a single decimal place.

#figure(
  caption: [Percentage of Total Transactions by Chain Pair for Each Bridge. Rounded to 1 decimal place.],
  image("../Images/route_percentage_by_chain_pair.png"),
)<percentage_by_chain_pair_and_bridge>

In @percentage_by_chain_pair_and_bridge, we can see that the most common chain pair for Across is from Arbitrum to Base. For CCIP, the most common chain pair is from BNB Chain to Base. For CCTP, the most common chain pairs are from Base to Arbitrum and vice versa. For Stargate Taxi, the most common chain pairs are from Arbitrum to Base and from Arbitrum to Optimism. The prevalence of transactions from Arbitrum to Base across multiple bridges suggests that this chain pair is particularly popular for #glspl("cctx").

== Security Analysis <sec:security-analysis>
The blockchain ecosystem is often used for illicit activities, such as money laundering, ransomware payments, and fraud. The detection of these activities is crucial for maintaining the integrity of the ecosystem and protecting users. The increasing use of interoperability protocols for #glspl("cctx") has introduced new challenges for security analysis, as malicious actors can exploit these protocols to obfuscate their activities and make it more difficult to trace illicit transactions. Therefore, analyzing the security of interoperability protocols is an important aspect of understanding the risks and vulnerabilities associated with #glspl("cctx").

The following subsections present techniques for detecting well-known kinds of illicit activities. There are many other kinds of illicit activities that can be performed using interoperability protocols, but we focus on these specific ones for the sake of this thesis. Future work could explore additional techniques for detecting other kinds of illicit activities in #glspl("cctx").

=== Sybil Detection (Fan-in/Fan-out patterns)
Sybil attacks @Iqbal:2021 are a type of attack where the attacker creates numerous Sybil nodes and connects with the honest nodes that disconnect genuine connections of honest nodes with other honest nodes on the P2P network. The attacker takes control over the P2P network when he gains a disproportionately large influence on the network. Eventually, the attacker uses Sybil nodes and attack method to trigger various threats that damage the reputation system of a P2P network.

These attacks are identified by high Fan-out (number of outgoing transactions) and Fan-in (number of incoming transactions) values for a single node, which can be detected using graph analysis techniques. This same pattern can be applied to detect Sybil attacks in #glspl("cctx"), where a single node is involved in a disproportionately large number of transactions, both incoming and outgoing, which may indicate that it is a Sybil node controlled by an attacker.

A heuristic was defined to identify potential Sybil attacks in the dataset. It is based on the following criteria:
- *Detection Time Interval*: A defined time interval during which the number of distinct senders/receivers is calculated.
- *Minimum number of distinct senders/receivers*: During the defined time interval, any node that receives transactions from at least a certain number of distinct senders or sends transactions to at least a certain number of distinct receivers may be considered a potential Sybil node. This means that the same node can be involved in multiple potential Sybil attacks.

These thresholds separate programmatic fan-in/fan-out from organic usage: an ordinary address rarely interacts with ten distinct counterparties through the same bridge in one day, whereas a distributor or collector address does so routinely, which is why the count is paired with a temporal window rather than applied to the full history.

The analysis was run with the parameters below, using the query available in @cypher-sybil-detection (the same query detects fan-out by replacing `v` with `u` on line 2):
- `min_distinct_senders`: 10
- `min_distinct_receivers`: 10
- `detection_time_interval`: 1 day (24 hours)

The query ran in 53.3 s. We found *792* potential Fan-in instances (could be the same node receiving large numbers multiple times) and *#num[10775]* potential Fan-out instances (could be the same node sending large numbers multiple times). In @fan_in_out_behavior, we can see scatter plots of cluster size vs Fan-in and Fan-out total sum of transaction values in USD for potential Sybil nodes.

#figure(
  caption: [Scatter plots of cluster size vs Fan-in and Fan-out financial values for potential Sybil nodes. The x-axis represents the size of the all the distinct senders/receivers for each node, and the y-axis represents the total incoming/outgoing transaction value in USD for each node.],
  image("../Images/fan_in_out_behavior.png"),
) <fan_in_out_behavior>

@fan_in_out_behavior shows that there is a clear positive correlation between the size of the cluster and the total incoming/outgoing transaction value in USD for potential Sybil nodes. This suggests that the flagged nodes tend to mimic the behavior of legitimate nodes. There are a few small clusters with high total incoming/outgoing transaction value in USD.

@fan_in_out_blockchain shows the distribution of potential Sybil nodes by the chain where they are located. The most common chains for potential Fan-in Sybil nodes are Base and Polygon, while the most common chains for potential Fan-out Sybil nodes are Base and Arbitrum.

#figure(
  caption: [Bar chart showing the distribution of potential Sybil nodes by blockchain],
  image("../Images/fan_in_out_blockchain.png", width: 80%),
) <fan_in_out_blockchain>

=== Wash Trading Detection
Wash trading @Cong:2023 is a form of market manipulation where investors simultaneously sell and buy the same financial assets to create artificial activity in the marketplace. This practice is used to distort prices, volumes, and volatility, which ultimately reduces investor confidence and participation in financial markets.

In the context of #glspl("cctx"), wash trading can occur when an entity repeatedly moves assets back and forth between chains using interoperability protocols, creating the illusion of high trading volume and activity. This can be detected by analyzing cycles in the transaction graph, where a cycle is a path that starts and ends at the same node.
A heuristic was defined to identify potential wash trading patterns in the dataset. It is based on the following criteria:
- *Minimum Cycle Length*: A cycle must have at least a certain number of hops to be considered a potential wash trading pattern. This is because short cycles may be more likely to occur naturally in the transaction graph, while longer cycles may be more indicative of intentional wash trading behavior.
- *Maximum Cycle Length*: Maximum limit for computational feasibility.
- *Minimum USD Value*: The value of the first transaction in the cycle must be above a certain threshold in USD to be considered a potential wash trading pattern. This is because wash trading typically involves significant amounts of money to create the illusion of high trading volume and activity.
- *Maximum USD Value % Loss*: The total loss (in %) from the first transaction to the last transaction in the cycle must be below a certain threshold. This is because wash trading typically involves moving assets back and forth without incurring significant losses, as the goal is to create the illusion of activity rather than to make a profit.
- *Maximum Time Interval*: The time interval between the first and last transaction in the cycle must be below a certain threshold. This is because wash trading typically involves moving assets back and forth within a short period of time to create the illusion of activity.

The bounds follow the economics of the pattern: to inflate volume, a cycle must return to its origin within a few hops while retaining its value net of fees, and automated cycles complete well within a day. A closed transfer cycle is necessary but not sufficient for a trade, since asset transfers are not trades in themselves; the heuristic therefore only flags cycles whose apparent purpose is to move funds in a loop.

Like in @sec:cross-chain-mixing-detection, we can use Neo4j's _APOC_ library and its _Expand paths with config_ procedure to efficiently explore transaction paths in the graph database with length between $x$ and $y$, with $x in [0, y[ " and" y in ]x, infinity[$ . We can also set the `terminatorNodes` parameter to limit the search to paths that start and end at the same node.

To avoid computational complexity issues, we find for each node, a pair of transactions (one incoming and one outgoing) that meet the defined heuristic criteria, then we check if there is a path between the two transactions that meets the defined heuristic criteria. All the transactions must be in chronological order. The query is available in @cypher-wash-trading-detection.
Running the analysis with the parameters set to:
- `min_cycle_length`: 3 hops
- `max_cycle_length`: 5 hops
- `min_usd_value`: 100 USD
- `max_usd_value_loss`: 5%
- `max_time_interval`: 1 day (24 hours)

The query ran in 1 min 16.5 s. We found at least *50* candidate cycles consistent with wash trading in the dataset. Due to the computational complexity of this analysis, we limited the search to 50 cycles and did not explore cycles with more than 5 hops, which means that there may be more such cycles in the dataset that we did not detect.

From those *50*, we found *3* completely unique cycles. The average execution speed was *#num[#(66101.33 / (60 * 60))]* hours per cycle, which shows the computational complexity of this analysis. The average initial amount in USD for the flagged cycles was *#num[60179.02]* USD. This suggests that cycles with these characteristics typically involve significant amounts of money, which is consistent with the goal of creating the illusion of high trading volume and activity.

=== Smurfing Detection
Smurfing @Thommandru:2023, also known as structure, is a common method of money laundering, which involves dividing large amounts of money into smaller amounts to avoid being detected. Criminals often use smurfing to deposit illicit funds into bank accounts in a way that makes it appear as though the money was obtained legally.

To search for potential smurfing patterns in #glspl("cctx"), we find multiple transactions that are sent from the same source address to the same destination address within a short period of time with relatively uniform amounts. The heuristics for detecting potential smurfing patterns in the dataset are as follows:
- *Minimum Number of Transactions*: There must be at least a certain number of transactions between the same source and destination addresses to be considered a potential smurfing pattern. This is because smurfing typically involves multiple transactions to create the illusion of legitimate activity.
- *Maximum Time Interval*: The time interval between the first and last transaction between the same source and destination addresses must be below a certain threshold. This is because smurfing typically involves making multiple transactions within a short period of time to avoid detection.
- *Maximum Coefficient of Variation*: The coefficient of variation (CV) of the transaction amounts between the same source and destination addresses must be below a certain threshold. This is because smurfing typically involves making transactions with relatively uniform amounts to create the illusion of legitimate activity.
- *Minimum Total USD Value*: The total value of the transactions between the same source and destination addresses must be above a certain threshold in USD to be considered a potential smurfing pattern. This is because smurfing typically involves significant amounts of money to create the illusion of legitimate activity.

Together these describe deliberate splitting rather than ordinary payments: several transfers between the same pair, near-identical amounts (low coefficient of variation), a window short enough to belong to one automated run, and an aggregate large enough that splitting has a purpose.

The query to find potential smurfing patterns in the dataset is simple. It starts by finding all transactions between any pair of source and destination addresses. Then, it groups the transactions by source and destination addresses, calculates the time difference between the first and last transaction, along with other relevant statistics, and applies the defined heuristics to filter the results. The clusters are then returned as potential smurfing patterns. The query is available in @cypher-smurfing-detection.

Running the analysis with the parameters set to:
- `min_number_of_transactions`: 5
- `time_window_seconds`: 3600 (1 hour)
- `max_coefficient_of_variation`: 0.15
- `min_total_usd`: #num[10000]

The query ran in 1 min 8.9 s and found at least *100* potential smurfing patterns in the dataset. We limited the search to 100 patterns due to computational constraints, which means that there may be more potential smurfing patterns in the dataset that we did not detect. The minimum number of transactions in a cluster was 10 transactions, the maximum was *120* transactions, and the average was *#num[22.77]* transactions.

The maximum total USD value for a cluster was *#num[15000000.00]* USD, the minimum was #num[10731.10] USD. The mean was *#num[248963.02]* USD and the median was *#num[35669.84]* USD. This suggests that clusters with these characteristics typically involve significant amounts of money, which is consistent with the goal of creating the illusion of legitimate activity.

The average time interval between the first and last transaction in a cluster was *#num[#(1639.58 / 60)]* minutes and the median was *#num[#(1583.50 / 60)]* minutes, which suggests that such clusters typically involve making multiple transactions within a short period of time to avoid detection.

@smurfing_volume_vs_txcount shows a scatter plot of the number of transactions in the cluster and the total moved value in USD for potential smurfing patterns. The x-axis represents the number of transactions in the cluster, and the y-axis represents the total moved value in USD for the cluster. Different colors represent different chain pairs. As we can see, most clusters are less than 40 transactions and #num[#calc.pow(10, 5)] USD. There are many different chain pairs, with no clear pattern in terms of which chain pairs are more common for potential smurfing patterns.

#figure(
  caption: [Scatter plot showing the relationship between the number of transactions and the total moved value in USD for potential smurfing patterns.],
  image("../Images/smurfing_volume_vs_txcount.png", width: 90%),
) <smurfing_volume_vs_txcount>

=== Fast Drainage Detection
A wallet drainer @He:2025 is a type of phishing scam where users are lured to visit a fraudulent Ethereum service website. Then they mistakenly sign phishing transactions that withdraw all of their tokens. This type of transaction-based phishing scam happens almost every day and has inflicted millions of dollars in losses @SlowMist:2022. To maximize profits, scammers develop phishing toolkits that automatically search users' tokens and generate phishing transactions. Due to its objective of draining users' tokens entirely, the Ethereum anti-phishing community has dubbed the phishing toolkit as “wallet drainers” @MetaMaskDrainer:2023.

The drainage is usually as fast as possible, as the scammers want to drain the tokens before the users notice and react. Therefore, we can look for patterns of transactions that involve a large amount of tokens being transferred from a user's wallet to an address within a short period of time. Given that we are focusing on #glspl("cctx"), we look for the source timestamps of the transactions, as they represent the time when the tokens are being drained from the user's wallet. Also, we analyze the average block time for each analyzed chain to define what a short period of time means for each chain.

The heuristics for detecting potential fast drainage patterns in the dataset are as follows:
- *Minimum USD Value*: The value of the sum of the transactions must be above a certain threshold in USD to be considered a potential fast drainage pattern. This is because wallet drainers typically target significant amounts of money to maximize profits.
- *Minimum Transaction Count*: There must be at least a certain number of transactions from the same source address to the same destination address within a short period of time to be considered a potential fast drainage pattern. This is because wallet drainers typically involve multiple transactions to quickly drain all of the tokens from a user's wallet.
- *Block Time Multiplier*: The time interval between the first and last transaction from the same source address to the same destination address must be below a certain threshold, which is defined as a multiplier of the average block time for the chain. This is because wallet drainers typically involve making multiple transactions within a short period of time to quickly drain all of the tokens from a user's wallet.

The criteria target fully automated exits: transfers large enough to be worth draining, repeated quickly, within a window expressed as a multiple of each network's average block time, so the criterion adapts to the chain's inter-block interval instead of using one absolute duration.

The query to find potential fast drainage patterns in the dataset operates in four main steps:

+ *Global Filtering*: Initially, the query selects all users who have initiated #glspl("cctx") on supported blockchains. It filters out users who do not meet the minimum transaction count and minimum total volume thresholds.
+ *Chronological Sorting*: It gathers all outgoing transactions for a specific user, sorts them chronologically by their source timestamp, and extracts the timestamps of the very first and very last transactions in the sequence.
+ *Timing Metrics Calculation*: Based on the sorted transactions, the query calculates the total duration of the potential attack window and divides it by the number of intervals between transactions to determine the average time gap between them. It also retrieves the standard block creation time for the user's specific blockchain.
+ *Speed Verification*: Finally, the query applies the core heuristic by verifying if the transaction speed is suspiciously fast. If the average time between a user's transactions is less than or equal to the network's average block time magnified by the defined Block Multiplier, the sequence is flagged as a potential fast drainage attack. The results are ultimately ordered by the most severe volume and the fastest consecutive transactions.

The analysis was run with the parameters below, using the query available in @cypher-fast-drainage-detection:
- `min_usd_value`: #num[50000] USD
- `min_transaction_count`: 3
- `block_multiplier`: 5

The query ran in 40.2 s and flagged *720* candidate fast drainage instances in the dataset, with a total moved value of *#num[149584819.44]* USD. The maximum total moved value for a cluster was exactly *#num[10000000.00]*, the mean was *#num[213083.79]* USD and the median was *#num[71661.08]* USD. This suggests that the flagged instances typically involve significant amounts of money, which is consistent with the goal of wallet drainers to maximize profits.

The average time between #glspl("cctx") is *#num[2.65]* seconds, with a maximum of *60* seconds. In addition, *#num[637]* clusters exhibited no measurable delay between consecutive transfers, indicating that the transactions were executed in the same block. This is consistent with the goal of wallet drainers to quickly drain all of the tokens from a user's wallet before they notice and react. It is usually a highly automated process, which explains the very short time between transactions.

On the left side of @fast_drainage_blockchain_stats we can see the distribution of candidate fast drainage patterns by destination blockchain. Linea concentrated over *600* instances, followed by Ethereum with approximately *50* patterns.

On the right side of @fast_drainage_blockchain_stats we can see the total moved value in USD for each destination blockchain. The blockchain with the highest total moved value is again Linea, with over *$10^8$* USD. However, Ethereum, despite having far fewer patterns, has a very high total moved value, only slightly below Linea, which suggests that fast drainage patterns on Ethereum tend to involve higher amounts of money compared to Linea. This may be because Ethereum has a larger user base and more valuable assets compared to Linea, which can make it a more attractive target for wallet drainers.

#figure(
  caption: [Bar charts showing the distribution of potential fast drainage patterns by blockchain and the total moved value in USD for each blockchain.],
  image("../Images/fast_drainage_blockchain_stats.png"),
  placement: top,
) <fast_drainage_blockchain_stats>

== Comparison with other solutions
As defined in @sec:related-work, there are some existing solutions for analyzing #glspl("cctx"), such as #gls("XCDG") (@sec:xchaindatagen), CrossAAD (@sec:crossaad), and CrossAlert (@sec:crossalert). These solutions have different approaches and focus on different aspects of #glspl("cctx"), but none of them provides a comprehensive analysis of both the economic and security aspects of #glspl("cctx") using graph-based techniques. They either analyze using traditional relational databases or focus on machine learning techniques for anomaly detection, which may not capture the complex relationships and patterns in #glspl("cctx") as effectively as graph-based techniques. The comparison with these systems remains qualitative: they target different bridges, protocols, and time windows, and their label sets are largely unavailable, so a like-for-like quantitative comparison would require reimplementing each method on this dataset, which is left for future work. The advantages also come with explicit trade-offs, since InteropPatterns is batch-oriented rather than real-time and unsupervised, so it can produce false positives. A comparison between these solutions is in @comparison.

Most of the used algorithms and heuristics in this chapter are novel applications of existing graph-based techniques to the specific context of #glspl("cctx"). These algorithms are also better suited than traditional relational queries to analyzing the complex, multi-hop relationships and patterns in #glspl("cctx").

#figure(
  caption: [Comparison of InteropPatterns with the closest related existing solutions],
  placement: none,
)[
  #set par(leading: 0.5em, justify: false)
  #set text(size: 8.5pt, hyphenate: false)
  #set table(fill: (x, y) => if x == 0 or y == 0 { gray })
  #table(
    columns: 5,
    table.header([], [*InteropPatterns*], [*XChainDataGen*], [*CrossAAD*], [*CrossAlert*]),
    [*Dataset size*],
    [7.76M #glspl("cctx"), USD 24.9B],
    [11.3M #glspl("cctx"), USD 28.2B],
    [426K #glspl("cctx")],
    [80M+ #glspl("cctx")],

    [*Bridges / chains*], [4 / 11], [5 / 11], [1 / 93], [13 / 7],
    [*Analysis approach*],
    [Unsupervised graph analytics],
    [Relational extraction and benchmarking],
    [Supervised ML (XGBoost)],
    [Heuristic matching and replay],

    [*Graph-based*], [Yes], [No], [No], [No],
    [*Real-time capability*], [No (batch)], [No (batch)], [No (offline)], [No (forensic)],
    [*Unsupervised*], [Yes], [n/a (no detection)], [No], [Partly (heuristics + manual validation)],
    [*Diversity of detected patterns*], [High (6 classes)], [None], [Low (binary label)], [Medium (4 types)],
  )
] <comparison>

== Summary <sec:summary>
The analysis presented in this chapter demonstrates that modeling #glspl("cctx") as a graph provides a powerful lens for analyzing both network economics and security threats. From an economic standpoint, the data reveals a fragmentation in bridge utility: while Across and Stargate handle the bulk of transaction volume, protocols like CCTP serve as high-value transfer layers. These usage distributions are deeply intertwined with protocol fee structures, highlighting how source and destination fees shape user routing decisions.

Furthermore, the application of heuristics and community detection algorithms surfaced structural patterns consistent with obfuscation and artificial inflation. We showed that the SCC algorithm, refined by Personalized PageRank conductance sweeps, isolates cyclical, single-bridge transaction rings that are strong candidates for artificial activity. Alongside the identification of cross-chain mixing paths and potential Sybil structures, this analysis surfaces patterns consistent with the deliberate obfuscation of funds, concentrated on chains such as Base and Arbitrum. Ultimately, these unsupervised findings provide candidate structural signals that can inform future real-time, cross-chain threat detection systems.

Switching from a relational database to a graph database was instrumental in enabling this analysis, as it allowed us to efficiently model and query the complex relationships between transactions, addresses, and chains. The use of graph algorithms and heuristics provided insights that would have been difficult to obtain using traditional relational database techniques. This highlights the importance of choosing the right data modeling approach for analyzing complex systems like #glspl("cctx"). Further research could explore additional graph-based techniques and algorithms to uncover even more insights into the structure and behavior of #glspl("cctx"), as well as to enhance the detection of illicit activities in this space.
