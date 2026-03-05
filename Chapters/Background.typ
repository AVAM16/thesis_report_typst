#import "@preview/thesist:1.1.0": flex-caption, subfigure-grid
#import "@preview/glossarium:0.5.10": gls, glspl

= Background
In this section, we provide an overview of the fundamental concepts and technologies that underlie blockchain and blockchain interoperability. We begin with a brief introduction to blockchain technology, followed by a discussion of various interoperability mechanisms that have been proposed and implemented in the blockchain ecosystem.


== Blockchain
Blockchain is
#quote(
  attribution: link("https://csrc.nist.gov/glossary/term/blockchain")[NIST official definition],
  block: true,
)[
  A distributed digital ledger of cryptographically-signed transactions that are grouped into blocks. Each block is cryptographically linked to the previous one (making it tamper evident) after validation and undergoing a consensus decision. As new blocks are added, older blocks become more difficult to modify (creating tamper resistance). New blocks are replicated across copies of the ledger within the network, and any conflicts are resolved automatically using established rules.
]
This technology was first conceptualized in 2008 @Satoshi:2008 and implemented in 2009 as the foundational architecture for Bitcoin. Since then, blockchain has evolved significantly, giving rise to various platforms and applications beyond cryptocurrencies, including smart contracts, decentralized finance (DeFi), and non-fungible tokens (NFTs). The decentralized nature of blockchain technology offers several advantages, such as enhanced security, transparency, and immutability. The following subsections provide an overview of concepts relevant to the data collection and various analysis techniques proposed in this document.


== Types of Blockchains
Blockchains are commonly classified by how nodes participate and how the network is managed. The three main types are @Wu:2025:
- *Public Blockchains* are fully decentralized networks open to anyone. In contrast, we have permissioned networks @Ghosh:2021 that cover the next two types. All transaction records are transparent, and security is maintained through consensus mechanisms like Proof of Work (PoW) or Proof of Stake (PoS). Public blockchains offer maximum accessibility, where anyone can join or leave freely. Examples include Bitcoin and Ethereum.

- *Private Blockchains* are operated by a single organization or institution. Only authorized nodes can participate, and transaction data is visible exclusively to those users. With fewer nodes, private blockchains provide faster transaction processing and lower energy consumption, making them ideal for internal enterprise systems or bank settlements.

- *Consortium Blockchains* are governed by a group of organizations. Participation requires permission, and consensus is achieved using efficient algorithms such as Byzantine Fault Tolerance (PBFT) or Delegated Proof of Stake (DPoS). Consortium blockchains balance privacy and transparency: members share transaction records, but some information remains hidden from outsiders. These blockchains are well-suited for supply chain management, collaborative finance, and healthcare data sharing.

== Layer-two Solutions
#gls("L2") blockchain protocols are off-chain scaling solutions that operate atop #gls("L1") blockchains, aiming to improve scalability, reduce transaction costs, and enhance privacy while retaining the security guarantees of the underlying chain @Gudgeon:2020. #gls("L2") solutions can be classified into three main categories: payment channels, state channels, and rollups.

Payment channels enable two or more parties to transact off-chain by locking funds in a smart contract on the #gls("L1"). Participants exchange signed messages representing payments, with only the channel's opening and closing settled on-chain. This approach minimizes on-chain interactions and supports high transaction throughput. Notable examples include the Lightning Network for Bitcoin and the Raiden Network for Ethereum.

State channels generalize payment channels to arbitrary state transitions, allowing parties to collaboratively update the state of a smart contract off-chain. Disputes or final settlement are resolved by submitting the latest agreed-upon state to the #gls("L1"). State channels are suitable for applications such as gaming, auctions, and decentralized exchanges, where frequent interactions occur between a limited set of participants.

Rollups aggregate multiple transactions into a single batch, which is then posted to the #gls("L1") blockchain. Rollups come in two main forms: optimistic rollups, which assume transactions are valid unless challenged, and zero-knowledge @Nguyen:2020 rollups, which use cryptographic proofs to verify correctness. Rollups inherit #gls("L1") security and enable significant scalability improvements, supporting thousands of transactions per second. Examples include Optimism and zkSync.

#gls("L2") protocols face challenges such as liquidity fragmentation, interoperability between different #gls("L2")s, and user experience complexity. Despite these issues, #gls("L2") solutions are a critical component in the evolution of scalable and efficient blockchain systems @Gudgeon:2020.

Commit chains are a novel off-chain scaling solution in which an untrusted and non-custodial operator commits the state of user account balances via constant-sized, periodic checkpoints @Khalil:2018. Users lock funds into blockchain smart contracts as collateral and transact outside the blockchain via accountable peer-to-peer messages, with disputes resolved through appropriate collateral redistribution on-chain. A key advantage of the commit-chain paradigm is that off-chain users can receive payments while being offline, and locked funds can be managed at constant communication costs, alleviating collateral fragmentation.

== Total Value Locked (TVL)
#gls("TVL") is the primary metric for assessing the economic scale and performance of Decentralized Finance (DeFi) protocols and the broader DeFi ecosystem. TVL measures the aggregate value of crypto assets deposited in the smart contracts that constitute a protocol. For clarity, DeFi protocols are smart-contract-based applications that provide financial services on-chain (examples include decentralized exchanges and lending platforms). Liquidity provision is a common DeFi activity where users deposit assets into a protocol-managed pool (a _"liquidity pool"_) so that other users can trade or borrow against those assets; in return, liquidity providers earn fees or rewards proportional to their share of the pool. The peer-to-pool model used by many DeFi systems contrasts with traditional peer-to-peer exchanges. Instead of matching two users directly, the protocol mediates interactions using pooled funds and algorithmic pricing.

\ *TVL Aggregators and Computation Challenges* #h(1em)
TVL estimates are published by aggregators such as DeFiLlama, DappRadar, and DefiPulse. These platforms typically adopt a community-driven approach where contributors can integrate new protocols through plugins. While these aggregators claim to rely primarily on on-chain data, empirical studies reveal significant challenges to verifiability and standardization. Research shows that approximately 10.5% of protocols rely partially or entirely on external servers for TVL computation, compromising reproducibility @Saggese:2025. Additionally, while most protocols (78.6%) use standard balance queries (`balanceOf` for ERC-20 tokens and `eth_getBalance` for Ether), a subset of protocols employs non-standard, self-defined balance functions (68 alternative functions identified), making it difficult to independently verify published figures.

\ *Double Counting Problem* #h(1em)
A major limitation of #gls("TVL") is the double counting problem, which occurs when the value of an asset is counted multiple times across protocols, leading to inflated representations. This is particularly relevant for derivative tokens: crypto assets that represent claims on underlying assets, such as liquidity pool tokens, interest-bearing tokens, liquid staking tokens, and crypto-backed stablecoins. Research has identified 240 balance queries executed on the same smart contracts and tokens but associated with different protocols, contributing to potential double counting @Saggese:2025. At the end of 2021, the value held in these duplicated queries reached almost 16 billion USD, indicating the economic significance of this issue.

\ *Verifiable TVL (vTVL)* #h(1em)
To address these challenges, the concept of verifiable Total Value Locked (vTVL) has been proposed. It is a metric that measures #gls("TVL") using solely on-chain data and standard balance queries. A case study on 400 protocols found that vTVL estimations align closely with published figures for 46.5% of protocols (discrepancy within $plus.minus$0.5), with 23.5% showing near-perfect alignment (discrepancy within $plus.minus$0.05) @Saggese:2025. The remaining discrepancies exist due to the use of alternative computation methods, reliance on external data sources, missing price data, or technical errors during data collection. The vTVL approach enhances transparency, reproducibility, and verifiability by eliminating off-chain dependencies and standardizing computation methods.
