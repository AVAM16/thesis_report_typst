#import "@preview/thesist:1.1.0": flex-caption, subfigure-grid
#import "@preview/glossarium:0.5.10": gls, glspl

= Introduction

// Start writing here...
While the blockchain architecture pioneered by Nakamoto revolutionized decentralized trust, its design was inherently monolithic, creating isolated systems incapable of communication @Satoshi:2008. As the technology proliferated, a diverse ecosystem of blockchains emerged, each with distinct features, leading to the critical challenge of blockchain interoperability, which is the ability for these independent ledgers to exchange data @Li:2023 @belchior2021survey. This introduction explores the evolution of solutions to this challenge, focusing on the mechanisms that enable #glspl("cctx") and their vital role in the blockchain ecosystem, and the motivation behind this work.

The conceptual foundations for interoperability were laid early. The earliest significant implementation was Ripple's Interledger Protocol (ILP) in 2012 @vanGlabbeek2023, which adapted a traditional notary mechanism @Haugum:2022 to facilitate transfers across different ledger systems @Wei:2022. The term _cross-chain_ was formally introduced by the Tendermint team in 2014. The field gained mainstream traction and academic attention in 2016, catalyzed by Buterin's seminal article, _Chain Interoperability_, which provided a crucial framework for understanding the problem and its potential solutions @Wei:2022.

The issue with most of the current cross-chain solutions and why new, trust-minimized solutions are being developed is a trade-off often called the _Interoperability Trilemma_ @Rafael:2024. It states that a cross-chain solution can have at most two of the following three properties:

+ *Trustlessness*: The solution does not require trust in any third party.
+ *Extensibility*: The solution can be extended to support new blockchains without significant changes.
+ *Generalizability*: The solution can support a wide range of use cases and applications.

The previously mentioned #glspl("cctx") have become essential to the blockchain ecosystem, enabling asset transfers, data exchange, and communication between disparate networks. They enable #gls("defi"), cross-chain smart contracts (contracts that execute across multiple chains), and multi-chain decentralized applications (dApps). According to _DeFiLlama_, the total combined bridge inflows have exceeded USD 750 billion in 2025. #footnote[DeFiLlama bridge ranking: https://defillama.com/bridges]. _DeFiLlama_ is a popular blockchain analytics platform and is the largest #gls("TVL") aggregator for DeFi, according to its own reporting. The data is fully open-source and 473 chains are currently tracked. This platform is going to be used extensively in this document to obtain current statistics about cross-chain activity.

Security remains a critical challenge for cross-chain solutions. As of 2024, approximately USD 3 billion have been lost to security breaches in cross-chain mechanisms @Rafael:2024. A major contributing factor is the reliance on external trusted parties which introduce single points of failure.
Additionally, most cross-chain solutions suffer from a lack of standardization and monitoring. There are no widely accepted benchmarks to assess the security and performance of different approaches, and the decentralized nature of blockchains complicates real-time monitoring of their health and security @Rafael:2024.

To address these challenges, the industry is shifting from traditional cross-chain models, where heterogeneous blockchains are linked through external bridges to multi-chain architectures. In multi-chain models, blockchains are interconnected through native, shared security layers, enabling more seamless and secure interoperability @Rafael:2024. In particular, stablecoins (tokens pegged to currencies such as the US dollar) are increasingly being transferred between blockchains through these cross-chain mechanisms, with their cross-chain transfer volumes growing significantly over time.

The blockchain ecosystem has evolved to include both #gls("L1") and #gls("L2") networks, each optimizing different aspects of the blockchain trilemma: scalability, decentralization, and security. #gls("L1") blockchains, such as Ethereum and Bitcoin, serve as foundational settlement layers but are often limited by low throughput and high transaction costs @oz:2025. To address these limitations, #gls("L2") solutions (such as rollups and sidechains @Singh:2020) have been developed to process transactions off-chain or in batches, inheriting the security of their underlying #gls("L1")s while offering lower fees and faster processing times. Interoperability between #gls("L1")s and #gls("L2")s is crucial for reducing split liquidity (assets and trading activity being spread across many separate networks, which makes it harder and costlier to move value) and enabling seamless asset and data transfers across the increasingly diverse blockchain landscape. Bridges and cross-chain protocols facilitate this communication, but their design introduces trade-offs in terms of security, cost, and performance, as highlighted by recent empirical studies @Andre:2025.

== Research Motivation

The primary motivation for this thesis is the absence of a comprehensive, data-driven study of interoperability protocols and #gls("cctx") patterns. There is no agreed-upon standard methodology or unified infrastructure for collecting, normalizing, and analyzing #gls("cctx") data across multiple interoperability solutions. Existing studies, some of which shown in @sec:related-work, are typically narrow in scope, focusing on specific protocols or use cases and lacking datasets that capture the full complexity of cross-chain interactions. A wide variety of chains and interoperability mechanisms exist, each with distinct data structures, transaction formats, and communication models. This heterogeneity complicates data collection and analysis and hinders the ability to draw generalizable conclusions about cross-chain behavior and security.

== Research Objectives
The objectives of this thesis are as follows:

- Define a framework to extract and analyze transaction flows, protocol events, token transfers, and verification logic.
- Identify cross-chain mixing (moving funds through multiple chains and bridges to obscure their path) and artificial #gls("TVL") or #glspl("cctx") (back-and-forth asset moves with no real economic purpose, used to inflate TVL or fake activity).
- Conduct in-depth data analysis of usage patterns and operational costs in existing interoperability protocols.
- Explore additional attacks and fraudulent patterns in #glspl("cctx"), such as those related to specific attack vectors or economic behaviors.
- Develop visualizations and metrics to summarize empirical findings, and discuss their implications for protocol design and security.
- Contribute to the academic community through paper publication and by informing best practices for secure and efficient interoperability.

== Thesis Structure
The thesis is structured as follows:
- @sec:background provides an overview of the current state of blockchain and interoperability, including key concepts, technologies, and challenges. This allows readers to understand the context for the research.
- @sec:related-work describes the related work in the field, including existing studies on cross-chain interoperability, security analyses, and methodologies for data collection and analysis.
- @sec:data-collection details the data collection and normalization methodology, including the design of the data pipeline, the sources of data, and the techniques used to extract and process #gls("cctx") data.
- @sec:data-analysis presents the analysis of #gls("cctx") patterns, including the identification of trends, the characterization of protocol usage, and the examination of security implications.
- @sec:conclusion concludes the thesis with a summary of the findings, a discussion of their implications for the design of interoperability protocols, and suggestions for future research directions in the field of blockchain interoperability.
