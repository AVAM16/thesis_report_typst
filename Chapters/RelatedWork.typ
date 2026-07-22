#import "@preview/thesist:1.1.0": flex-caption, subfigure-grid
#import "@preview/glossarium:0.5.10": gls, glspl
#import "@preview/zero:0.6.1": num

= Related Work <sec:related-work>
The following subsections present and discuss the most relevant related work regarding cross-chain datasets and analysis tools. These articles provide valuable insights for developing the proposed solution and for future work.

These related works were obtained through an extensive literature review using academic databases such as Google Scholar #footnote[https://scholar.google.com] and these were the few that specifically addressed cross-chain data extraction and analysis, which are directly relevant to our research focus. In other words, building a dataset of #glspl("cctx"). The search was limited to articles published in the 2020's to ensure relevance to the current state of blockchain interoperability. Given the specificity of the topic, there was no minimum citation threshold for inclusion, as the field is still emerging and many relevant works may not have accumulated a large number of citations yet. The search terms included combinations of keywords such as _"cross-chain dataset"_, _"blockchain interoperability analysis"_ and _"cross-chain analysis"_.

== XChainDataGen <sec:xchaindatagen>
_#gls("XCDG")_ @Andre:2025 is a modular and extensible framework to extract cross-chain data from blockchains and generate datasets of #glspl("cctx"). A command line interface is provided with two possible options: extract and generate. The framework, at the time of writing, supports 8 bridges deployed across 11 blockchains. The supported bridges are the following:
- CCTP V1 by Circle
- CCIP by Chainlink
- Stargate Finance (taxi mode, bus mode, hydra mode and cross-chain swaps)
- Omnibridge
- XDAI bridge
- Polygon PoS
- Ronin bridge
- Across

The dataset consists of _#num[11285753]_ #glspl("cctx") that moved a total value of 28.20B USD, involving 5 bridges during the last 7 months of 2024.

The paper provides a comprehensive evaluation of cross-chain bridges, focusing on transaction processing performance, user costs, and security trade-offs. #gls("XCDG") enables reproducible experiments by extracting protocol-specific events and generating large-scale datasets, but its current scope is limited to #gls("EVM")-based blockchains.

Performance analysis is variable, depending on the number of contracts, event volume, and transaction frequency for each bridge, with durations ranging from minutes to days. Results are cross-validated with block explorer data, but the absence of other open cross-chain datasets prevents direct benchmarking. The study highlights key design trade-offs: protocols prioritizing security (such as CCTP, CCIP) experience higher latency, while those optimizing for speed (such as Stargate Taxi, Across) accept different security guarantees. Batching mechanisms (aggregate transfers to save fees) can reduce costs for expensive chains but may be less efficient for low-fee blockchains, and intent-based models introduce liquidity constraints and shift risk to solvers.

Protocols that prioritize security, such as CCTP and CCIP, rely on full-finality: transactions are only processed after the source blockchain reaches irreversible consensus, minimizing risk but increasing latency. In contrast, optimistic-finality protocols (such as Stargate Taxi, Across) accept transactions before full finality, enabling faster cross-chain transfers but introducing additional risk, as transactions may be reverted or challenged. This trade-off directly impacts user experience, protocol cost, and vulnerability to attacks, with optimistic-finality solutions favoring performance and flexibility, while full-finality approaches emphasize safety and reliability.

Key limitations inherent in the #gls("XCDG") framework, which our proposed approach seeks to address, are as follows:

- Event identification relies on blockchain explorers and project documentation, which may lead to missed events if contract information is incomplete. The framework requires updates when protocols change their event models, though such changes are infrequent.
- No in-depth security analysis of the bridges was provided, such as cross-chain MEV extraction or potential price oracle manipulations.
- _Native Bridges_ (such as Ronin, Polygon, Arbitrum, Base) are tailored to specific blockchain pairs and differ from general cross-chain protocols in security, performance, and cost. Native bridges may require long waiting periods (up to 7 days for #gls("L2") $arrow$ #gls("L1")), while AMP-based protocols typically process transactions in around 1500 seconds, illustrating a trade-off between speed and security.
- An analysis of user patterns (with the eventual use of flow graphs) could provide further insights into user behavior and intent behind #glspl("cctx"). Initial observations suggest that users frequently specify different recipient addresses from the depositor on the source chain, indicating that cross-chain transfers may serve purposes beyond simple fund movement, such as deliberate token mixing.
- The requirement to develop multiple components (decoders and generators) for each bridge is necessary due to the underlying protocols' unstandardized architecture.

== XChainWatcher <sec:xchainwatcher>
_XChainWatcher_ @Andre:xchainwatcher provides two main contributions: (i) a pluggable monitoring and detection mechanism powered by a cross-chain model built from analyzing two exploited cross-chain bridges (Nomad and Ronin), and (ii) the first empirical analysis of cross-chain bridge vulnerabilities, user practices, and protocol performance. The authors released the first open-source dataset of #glspl("cctx"), consisting of over #num[81000] #glspl("cctx") transferring more than 4.2B USD in assets.

The framework employs a Datalog-based engine to formalize expected bridge behavior through cross-chain rules that validate transaction integrity across chains. The architecture comprises two phases: (1) Facts Extraction from transaction receipts and bridge events, and (2) Cross-Chain Model Execution that evaluates these facts against predefined security rules. The system defines eight core rules validating both deposit and withdrawal flows, checking for consistency in parameters, event ordering, and cross-chain finality compliance.
\ Deployment on Nomad and Ronin bridges revealed several critical insights:
- *Security Violations*: Identified 37 cross-chain finality violations where transactions were accepted before source chain finality, transferring 668.3K USD total
- *Attack Patterns*: Detected all known exploit transactions, including 380 attack events in Nomad involving 49 unique externally owned accounts that stole 159.6M USD.
- *User Behavior Issues*: Discovered 206K USD in user funds sent directly to bridge addresses without proper protocol interaction, and 4.8M USD in not withdrawn funds due to user errors
- *Protocol Inconsistencies*: Found implementation discrepancies where bridges emitted events without corresponding token transfers or handled unexpected inputs inconsistently

The framework demonstrated efficient performance, processing 1.57M data tuples for Ronin in 4.89 seconds and 200K tuples for Nomad in 0.51 seconds, supporting both forensic and real-time analysis modes. However, several limitations persist:

- *Protocol-Specific Modeling*: Rule modeling requires manual exploration of bridge semantics, data models, and token contracts, limiting automation and scalability across diverse implementations
- *Analysis Scope*: Focus on confirmed attack periods may introduce bias and limit discovery of novel or emerging attack vectors
- *Dataset Scale*: The 81K transaction dataset, while valuable, may not capture long-term bridge behavior or exhaustive attack patterns
- *Validation Scope*: Framework validation on only two bridge architectures (trusted validators vs. fraud proofs) leaves generalizability to other security models unproven
- *Event Dependency*: Event-based analysis assumes correct contract event emission; bugs or missing events could lead to incomplete detection
- *Real-time Constraints*: While supporting real-time monitoring, performance depends on stable RPC connections, with native transfer analysis sometimes requiring 10+ seconds per transaction

== CrossAAD <sec:crossaad>
_CrossAAD_ @Lin:2025 is a cross-chain abnormal account detection approach to protect #glspl("cctx"). It is built on top of a cross-chain bridge dataset. The dataset is integrated with feature extraction, processing and use of XGBoost. Four models are compared. The dataset has *#num[425889]* transactions.

The approach detects suspicious cross-chain accounts and reminds users when they attempt to transfer assets to these accounts. The precision and recall of the model on normal labels are 0.95 and 0.87 respectively, and on abnormal labels are 0.71 and 0.87 respectively.

The dataset was crawled from Multichain, which is now defunct. The initial crawl spanned from 17/08/2020 to 28/04/2023 and contained over *5.5* million #glspl("cctx"). However, the dataset used for model training (_CCDataset_) was filtered to span October 2021 to January 2022 and contained a total of *#num[425889]* #glspl("cctx") with the following attributes:

#align(center)[#grid(
  columns: 2,
  align: left,
  gutter: 4em,
  [
    - Source chain hash
    - Target chain hash
    - Source chain
    - Target chain
    - From
    - To
  ],
  [
    - Date
    - CoinType
    - Send the number
    - Number of receiving
    - Status
  ],
)]

CrossAAD addresses several unique challenges in cross-chain abnormal account detection. The decentralized nature of #glspl("cctx"), heterogeneous address formats, and non-uniform asset values complicate the identification of suspicious behavior. The authors employ manual feature engineering to mitigate data imbalance and improve predictive accuracy. Nineteen statistical features are extracted for each account, including transaction frequency, asset flow, and timing metrics, with all asset values normalized to Ether for consistency. The final XGBoost model demonstrates robust performance, achieving moderate precision and recall on both normal and abnormal labels. The framework is extensible and can be adapted to other cross-chain bridges and transaction types.
\ The core constraints limiting the scope and impact of this study include:
- The dataset is limited to Multichain, a bridge that is no longer operational as of October 2025. Other #gls("api")s can be used now, such as https://scan.layerzero-api.com, which provides similar capabilities. Each bridge #gls("api") has its own characteristics, so a future Data Collection component needs to adapt to them.
- Classic ML models such as SVM, Logistic Regression, Random Forest, and XGBoost are utilized in the paper, but deep learning approaches could potentially improve performance.

== BlockMap <sec:blockmap>
The paper _MAP the Blockchain World_ @Cao:2025 proposes a new trustless interoperability protocol that relays #glspl("cctx") across heterogeneous chains with high scalability called _MAP_.

By 2025, the deployed _MAP_ supports over 6 public chains, 50 cross-chain applications, and 200K+ #glspl("cctx"), with a total value of 640M+ USD. Based on the deployment records, the first real world cross-chain dataset was constructed, named _BlockMAP_. The dataset includes several essential attributes, such as transaction direction, start and end timestamps, token types, and amounts.

The BlockMAP dataset is of particular relevance, as it provides a foundational, real-world corpus for empirical analysis. Its structure, which captures transaction direction (source and destination chain), start and end timestamps, token types, and amounts; provides the necessary fields to analyze temporal trends, quantify the volume and direction of asset flows, and categorize the types of assets being moved cross-chain. This data is crucial for identifying patterns such as high-frequency, circular transfers that may indicate artificial transaction volume, as well as complex asset movements that could be associated with cross-chain mixing.

However, to ensure a comprehensive and comparative study, the research must extend beyond a single protocol, this is the single biggest limitation of the paper. The analysis of only 6 public chains may not capture the full diversity of cross-chain activity.

== CCTX Dataset and CrossAlert <sec:crossalert>
The article _Piecing Together the Jigsaw Puzzle of Transactions on Heterogeneous Blockchain Networks_ @Hu:2024 presents the first comprehensive analysis of #glspl("cctx"). The authors focus on reconstructing #gls("cctx") flows from heterogeneous blockchains, where related events such as token lock, mint, and burn occur on different ledgers.

They design algorithms to identify and correlate these events across chains, overcoming challenges due to inconsistent timestamps, varying logging formats, and incomplete cross-chain records. The obtained dataset covers over 80 million #glspl("cctx") collected from 13 bridges across seven blockchains between March 2021 and January 2024, involving 3.4 million distinct accounts and #num[8701] token contracts.

The authors used blockchain explorers, such as Chainbase or Etherscan, as their primary data source due to their comprehensive coverage and standardized access to on-chain events across multiple blockchains. Explorers aggregate transaction records, event logs, and token movements, enabling researchers to reconstruct cross-chain flows with high fidelity. This approach was optimal because explorers provide reliable, up-to-date, and publicly accessible data, overcoming the challenges posed by heterogeneous ledger formats and inconsistent timestamping. In contrast, using Go-Ethereum nodes requires multiple requests to the node, which can lead to network congestion and significant data delays, regardless of whether using self-hosted or third-party nodes. Maintaining Go-Ethereum nodes across several blockchains also incurs high storage costs.

Furthermore, both explorers and Geth nodes can suffer from data integrity issues: network request failures, #gls("api") rate limits, and excessive query frequency may result in missing or erroneous data. To mitigate these issues, when a `Tx_in` cannot be matched, the authors calculate the corresponding block range on the source chain and initiate repetitive collection with Geth nodes. During this process, they discovered significant data inaccuracies in Chainbase, which were reported and confirmed by the Chainbase team. Overall, explorers offer the best trade-off for large-scale cross-chain data collection, but careful validation and fallback mechanisms are necessary to ensure data completeness and accuracy.

The study provides detailed insights into token usage. They identify that stablecoins dominate the ecosystem: USD Coin (USDC) accounts for 18.7 million #glspl("cctx"), Tether (USDT) for 8.6 million, and Binance USD (BUSD) for 677K. Other major tokens include Stargate Ether Vault (SGETH, 7.6M), Wrapped Ether (WETH, 7M), and Dai (DAI, 608K). Overall, USDC, USDT, and WETH are the most frequently bridged assets across blockchains. In terms of value, USDC transfers reached daily peaks of 36.67M USD, while WETH and USDT recorded 40.82M USD and 24.69M USD respectively. A single BUSD-USDC channel alone processed 248 million transfers worth over 195B USD in five months of 2023, of which 2.9B USD (1.5%) were cross-chain.

Their analysis of temporal patterns highlights active periods for different tokens. Trading volumes spiked in July 2022 and again from May to July 2023, when token diversity sharply increased. By late 2023, the ecosystem stabilized, with USDC emerging as the consistently dominant cross-chain token.

A major contribution is the development of _CrossAlert_, an automated system for detecting misbehavior in cross-chain transfers. CrossAlert integrates four components: a token inspector, a transaction replayer, a fund flow builder, and an anomaly scanner. It successfully detected all transactions linked to previously reported bridge exploits and flagged new, undisclosed misbehavior. Specifically, CrossAlert detected 82 fake token issues in Multichain, which is now defunct, present across 1616 transactions and leading to losses exceeding 12.8M ETH. Of these, 63 were newly detected by CrossAlert and 19 were previously reported. The framework also found 94 abnormal matching cases, with the initial detection of 47 unmatched transactions alone leading to losses exceeding 605M USD, 2005 arbitrage transactions (with 18.2% yielding profits of up to 3x deposits), and 119 "extra release" incidents causing an additional 10.1M USD loss.

These values do not account for an unprecedented spike that occurred between September 20th and 26th, 2025, visible in DeFiLlama data, where both total bridge deposits and withdrawals reached approximately 76.5B USD in each direction, far exceeding the normal range and representing an all-time high. Further investigation is needed to determine whether this represents a one-off event or a new trend in cross-chain activity.

Overall, this work makes several key contributions to the understanding of interoperability protocols. By reconstructing heterogeneous transaction flows, it provides the first large-scale measurement study of cross-chain activity across multiple blockchains. Their empirical findings reveal usage trends of major interoperability protocols, patterns of asset and token flows, and critical security issues, thereby laying a solid foundation for future research in the cross-chain ecosystem.
\ Despite its comprehensive scale, the analysis presented in this work faces several critical limitations:
- The analysis is challenged by non-uniform function interfaces of different bridge contracts, complicating cross-chain data analysis and regulatory efforts; standard compliance is needed.
- The ecosystem's lack of unified standards complicates data collection, despite methods supporting efficient transaction retrieval and comprehensive datasets.
- The study relies on heuristics and manual validation due to limited ground-truth data; collecting attacker and scammer addresses depends on explorer labels and media reports, so some malicious accounts may be missed.
- The research scope is limited to transactions on seven chains, as data for only these chains was available at the start; future work can expand to more chains.
- The root causes of detected unmatched `Tx_ins` cannot be systematically traced despite extensive efforts.
- The code for collecting and matching #glspl("cctx") will be public, but the detector code is confidential due to commercial partnerships.
- Simulating transactions for the Replayer and Fund Flow Builder requires either maintaining a full blockchain node (high storage cost) or using third-party simulators (network delays and overheads).

== Summary
To compare the related work presented, the following Table @related_work summarizes the main characteristics and limitations of each paper. This table highlights the need for the proposed future solution in the next sections, as each paper has its own strengths and weaknesses. A comprehensive solution that combines the best aspects of these works while addressing their limitations would significantly advance the field of #gls("cctx") analysis and security.

Also, none of the related works focus on analyzing cross-chain mixing, artificial #gls("TVL") or #glspl("cctx") communities and other attack/fraudulent patterns, which will be covered extensively in @sec:data-analysis.

#figure(
  caption: [Comparison of Related Work: Key Characteristics and Trade-offs],
  placement: none,
)[
  #set par(leading: 0.5em, justify: false)
  #set text(size: 8.5pt, hyphenate: false)
  #set table(fill: (x, y) => if y == 0 { gray })
  #table(
    columns: 6,
    table.header(
      [*Research*], [*Dataset Size*], [*Bridges/Chains*], [*Analysis Type*], [*Key Strength*], [*Main Limitation*]
    ),
    [XChainDataGen (@sec:xchaindatagen)],
    [11M+ #glspl("cctx")],
    [5/11],
    [Performance],
    [Modular & Extensible],
    [#gls("EVM")-only, no security analysis],

    [XChainWatcher (@sec:xchainwatcher)],
    [81K #glspl("cctx")],
    [2/3],
    [Security],
    [Rule-based Detection],
    [Protocol-specific modeling],

    [CrossAAD (@sec:crossaad)],
    [425K #glspl("cctx")],
    [1/93],
    [Abnormal Account Detection],
    [ML-based classification],
    [Deprecated Dataset],

    [BlockMap (@sec:blockmap)],
    [200K+ #glspl("cctx")],
    [1/6],
    [Pattern Analysis],
    [Real-world dataset],
    [Single protocol scope],

    [CCTX Dataset & CrossAlert (@sec:crossalert)],
    [80M+ #glspl("cctx")],
    [13/7],
    [Comprehensive],
    [Largest dataset, broad coverage],
    [Limited ground-truth, simulation costs],
  )
]<related_work>
