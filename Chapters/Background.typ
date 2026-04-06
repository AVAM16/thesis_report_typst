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


=== Types of Blockchains
Blockchains are commonly classified by how nodes participate and how the network is managed. The three main types are @Wu:2025:
- *Public Blockchains* are fully decentralized networks open to anyone. In contrast, we have permissioned networks @Ghosh:2021 that cover the next two types. All transaction records are transparent, and security is maintained through consensus mechanisms like Proof of Work (PoW) or Proof of Stake (PoS). Public blockchains offer maximum accessibility, where anyone can join or leave freely. Examples include Bitcoin and Ethereum.

- *Private Blockchains* are operated by a single organization or institution. Only authorized nodes can participate, and transaction data is visible exclusively to those users. With fewer nodes, private blockchains provide faster transaction processing and lower energy consumption, making them ideal for internal enterprise systems or bank settlements.

- *Consortium Blockchains* are governed by a group of organizations. Participation requires permission, and consensus is achieved using efficient algorithms such as Byzantine Fault Tolerance (PBFT) or Delegated Proof of Stake (DPoS). Consortium blockchains balance privacy and transparency: members share transaction records, but some information remains hidden from outsiders. These blockchains are well-suited for supply chain management, collaborative finance, and healthcare data sharing.

=== Layer-two Solutions
#gls("L2") blockchain protocols are off-chain scaling solutions that operate atop #gls("L1") blockchains, aiming to improve scalability, reduce transaction costs, and enhance privacy while retaining the security guarantees of the underlying chain @Gudgeon:2020. #gls("L2") solutions can be classified into three main categories: payment channels, state channels, and rollups.

Payment channels enable two or more parties to transact off-chain by locking funds in a smart contract on the #gls("L1"). Participants exchange signed messages representing payments, with only the channel's opening and closing settled on-chain. This approach minimizes on-chain interactions and supports high transaction throughput. Notable examples include the Lightning Network for Bitcoin and the Raiden Network for Ethereum.

State channels generalize payment channels to arbitrary state transitions, allowing parties to collaboratively update the state of a smart contract off-chain. Disputes or final settlement are resolved by submitting the latest agreed-upon state to the #gls("L1"). State channels are suitable for applications such as gaming, auctions, and decentralized exchanges, where frequent interactions occur between a limited set of participants.

Rollups aggregate multiple transactions into a single batch, which is then posted to the #gls("L1") blockchain. Rollups come in two main forms: optimistic rollups, which assume transactions are valid unless challenged, and zero-knowledge @Nguyen:2020 rollups, which use cryptographic proofs to verify correctness. Rollups inherit #gls("L1") security and enable significant scalability improvements, supporting thousands of transactions per second. Examples include Optimism and zkSync.

#gls("L2") protocols face challenges such as liquidity fragmentation, interoperability between different #gls("L2")s, and user experience complexity. Despite these issues, #gls("L2") solutions are a critical component in the evolution of scalable and efficient blockchain systems @Gudgeon:2020.

Commit chains are a novel off-chain scaling solution in which an untrusted and non-custodial operator commits the state of user account balances via constant-sized, periodic checkpoints @Khalil:2018. Users lock funds into blockchain smart contracts as collateral and transact outside the blockchain via accountable peer-to-peer messages, with disputes resolved through appropriate collateral redistribution on-chain. A key advantage of the commit-chain paradigm is that off-chain users can receive payments while being offline, and locked funds can be managed at constant communication costs, alleviating collateral fragmentation.

=== Total Value Locked (TVL)
#gls("TVL") is the primary metric for assessing the economic scale and performance of Decentralized Finance (DeFi) protocols and the broader DeFi ecosystem. TVL measures the aggregate value of crypto assets deposited in the smart contracts that constitute a protocol. For clarity, DeFi protocols are smart-contract-based applications that provide financial services on-chain (examples include decentralized exchanges and lending platforms). Liquidity provision is a common DeFi activity where users deposit assets into a protocol-managed pool (a _"liquidity pool"_) so that other users can trade or borrow against those assets; in return, liquidity providers earn fees or rewards proportional to their share of the pool. The peer-to-pool model used by many DeFi systems contrasts with traditional peer-to-peer exchanges. Instead of matching two users directly, the protocol mediates interactions using pooled funds and algorithmic pricing.

\ *TVL Aggregators and Computation Challenges* #h(1em)
TVL estimates are published by aggregators such as DeFiLlama, DappRadar, and DefiPulse. These platforms typically adopt a community-driven approach where contributors can integrate new protocols through plugins. While these aggregators claim to rely primarily on on-chain data, empirical studies reveal significant challenges to verifiability and standardization. Research shows that approximately 10.5% of protocols rely partially or entirely on external servers for TVL computation, compromising reproducibility @Saggese:2025. Additionally, while most protocols (78.6%) use standard balance queries (`balanceOf` for ERC-20 tokens and `eth_getBalance` for Ether), a subset of protocols employs non-standard, self-defined balance functions (68 alternative functions identified), making it difficult to independently verify published figures.

\ *Double Counting Problem* #h(1em)
A major limitation of #gls("TVL") is the double counting problem, which occurs when the value of an asset is counted multiple times across protocols, leading to inflated representations. This is particularly relevant for derivative tokens: crypto assets that represent claims on underlying assets, such as liquidity pool tokens, interest-bearing tokens, liquid staking tokens, and crypto-backed stablecoins. Research has identified 240 balance queries executed on the same smart contracts and tokens but associated with different protocols, contributing to potential double counting @Saggese:2025. At the end of 2021, the value held in these duplicated queries reached almost 16 billion USD, indicating the economic significance of this issue.

\ *Verifiable TVL (vTVL)* #h(1em)
To address these challenges, the concept of verifiable Total Value Locked (vTVL) has been proposed. It is a metric that measures #gls("TVL") using solely on-chain data and standard balance queries. A case study on 400 protocols found that vTVL estimations align closely with published figures for 46.5% of protocols (discrepancy within $plus.minus$0.5), with 23.5% showing near-perfect alignment (discrepancy within $plus.minus$0.05) @Saggese:2025. The remaining discrepancies exist due to the use of alternative computation methods, reliance on external data sources, missing price data, or technical errors during data collection. The vTVL approach enhances transparency, reproducibility, and verifiability by eliminating off-chain dependencies and standardizing computation methods.

== Smart Contracts
Smart contracts, in the context of blockchain technology, can be defined as a computerized transaction protocol that executes the contractual terms of an agreement. Contractual clauses that are embedded in smart contracts will be enforced automatically when a certain condition is satisfied @Zheng:2020. Smart contracts are essentially implemented on top of blockchains. The cycle of a smart contract typically involves these four following steps:
+ *Creation*: A smart contract is created by a user and deployed to the blockchain. Different blockchains have different programming languages and environments for smart contract development. For example, #gls("EVM")-compatible blockchains (like Ethereum) use _Solidity_, while Solana uses _Rust_.
+ *Deployment*: The validated smart contracts can then be deployed to platforms on top of blockchains. Contracts stored on the blockchains cannot be modified due to the immutability of blockchains. Any emendation requires the creation of a new contract. Once smart contracts are deployed on blockchains, all the parties can access the contracts through the blockchains.
+ *Execution*: After the deployment of smart contracts, the contractual clauses have been monitored and evaluated. Once the contractual conditions reach, the contractual procedures will be automatically executed.
+ *Completion*: After a smart contract has been executed, new states of all involved parties are updated. Accordingly, the transactions during the execution of the smart contracts as well as the updated states are stored in blockchains. Consequently, digital assets of involved parties have been unlocked.

When we finish the Solidity coding and compiling successfully, the next step is to let #gls("EVM") execute the bytecode generated. From EVM point of view, transaction calldata is just a byte array and we need to understand how EVM interprets the byte array. If all the programming language based on EVM use the same standard to interpret input data, then it will be easier for them to interact with each other. This is why we need #gls("abi"). Just as Google Protocol Buffer, #gls("abi") is a general-purposed data exchange format specified by Ethereum. #gls("abi") is applied to the interaction between external call and contract.

Understanding smart contracts (mainly the events invoked in functions), their corresponding #gls("abi")s is crucial for obtaining cross-chain transactions, as it allows us to decode transaction data. This decoding is essential for obtaining fields such as amounts, nonces and addresses, which are necessary for identifying cross-chain transactions and later on for analyzing patterns of cross-chain transactions.

== Blockchain Interoperability
Interoperability manifests in three primary modes: asset exchanges, data transfers and asset transfers. Each mode demands distinct protocol architectures and entails different security and privacy trade-offs @Andre:2024.

Table @bridge_table categorizes various blockchain bridges and interoperability protocols. The classification helps in understanding the security and trust assumptions associated with each protocol @Jakob:2024. The bridges are arranged by communication protocol (columns) and bridge type (rows).
\ The represented bridge types are the following:
- *Liquidity networks*: Tokens are held in liquidity pools and users can swap assets directly from these pools.
- *Token bridges*: Tokens are locked or burned on the source chain and minted or released on the destination chain.
- *Coordination protocols*: Functionalities across different chains can be combined to create complex functionalities.

The represented communication protocols are the following:
- *State validating*: Trust assumptions from underlying chains guarantee security.
- *Consensus verifying*: The receiving chain verifies on the source chain that the transaction was finalized.
- *Third-party attestation*: A trusted entity validates transactions.
- *Optimistic*: A validator can detect fraudulent transactions.
#figure(
  caption: [Categorization of bridges/protocols by verification model (columns) and class (rows). Color coding: #text(fill: red)[Red = exploited], #text(fill: aqua)[Cyan = known vulnerabilities fixed], #text(fill: fuchsia)[Magenta = out of scope].],
  placement: auto,
)[
  #set par(leading: 0.5em)
  #set text(size: 6.3pt)
  #set table(fill: (x, y) => if x == 0 or y == 0 { gray })
  #table(
    columns: 5,
    table.header([], [*Consensus verifying*], [*State Validating*], [*Third-party Attestation*], [*Optimistic*]),
    [*Liquidity network*],
    [],
    [Electron Labs (1:1)],
    [Chainflip \
      Cross-Chain bridge \
      Maya \
      Serai \
      Stargate Finance (1:1) \
      #text(fill: fuchsia)[LendHub (1:1)] \
      #text(fill: fuchsia)[Orion (1:1)] \
      #text(fill: red)[Chainswap Liquidity bridge (1:1)] \
      #text(fill: red)[Multichain Router (1:1)] \
      #text(fill: red)[Poly Network (1:1)] \
      #text(fill: red)[QAN (1:1)] \
      #text(fill: red)[Thor]],
    [Connext (1:1) \
      #text(fill: fuchsia)[Nerve (1:1)] \
      #text(fill: fuchsia)[Synapse Liquidity Bridge (1:1)]],

    [*Token bridge*],
    [],
    [Rainbow bridge Ethereum$arrow$Near \
      Telepathy \
      UC zkBridge \
      #text(fill: fuchsia)[Acala DOT bridge]],
    [Avalanche bridge \
      Axelar \
      ChainBridge \
      Hashport \
      Paid network \
      Polygon PoS \
      Vee finance \
      #text(fill: fuchsia)[Celer] \
      #text(fill: aqua)[Polygon Plasma] \
      #text(fill: aqua)[Zapper] \
      #text(fill: red)[Ankr] \
      #text(fill: red)[Badger bridge] \
      #text(fill: red)[Binance bridge] \
      #text(fill: red)[Bitfrost (bifi)] \
      #text(fill: red)[Bondly] \
      #text(fill: red)[Chainswap Mint and burn] \
      #text(fill: red)[Gnosis Omni bridge] \
      #text(fill: red)[Harmony] \
      #text(fill: red)[Heco bridge] \
      #text(fill: red)[Levyathan] \
      #text(fill: red)[Marvin INU] \
      #text(fill: red)[Meter.io] \
      #text(fill: red)[Multichain Bridge] \
      #text(fill: red)[pNetwork] \
      #text(fill: red)[Qubit] \
      #text(fill: red)[Ronin] \
      #text(fill: red)[TeraBlock] \
      #text(fill: red)[Wormhole (Bridge)] \
      #text(fill: red)[Zenon Network}]
    ],
    [Synapse token bridge \
      #text(fill: aqua)[Rainbow Bridge (NEAR$arrow$Ethereum)] \
      #text(fill: red)[Nomad] \
      #text(fill: red)[Rainbow Bridge (Aurora$arrow$Ethereum)]],

    [*Coordination \ protocols*],
    [Polygon zkEVM],
    [Cosmos IBC \ Polkadot],
    [SATP \
      Squid \
      Wormhole (Governance) \
      #text(fill: aqua)[deBridge] \
      #text(fill: red)[Multichain Anycall]],
    [Nomad Governance router],
  )
]<bridge_table>

In summary, the Table @bridge_table shows distinct design clusters and trade-offs: third-party attestation is common for token and liquidity bridges and includes many exploited entries, indicating higher centralization risk; consensus-verifying and state-validating approaches are fewer, suggesting stronger on-chain guarantees but narrower adoption; coordination protocols (notably SATP @ietf-satp-core-12 and established protocols like Polkadot @burdgesPolkadot:2020 and Cosmos @hartCosmos:2023) enable composability across chains but add trust and complexity; optimistic designs appear in governance-oriented or scalable deployments, trading immediate throughput for delayed finality and fraud proofs. Overall, the landscape highlights a balance between security, performance and composability and underscores the need for standardized, empirical evaluation to guide protocol design choices.

According to DeFiLlama #footnote[DeFiLlama bridge ranking: https://defillama.com/bridges], as of March 2026, the one of the leading bridges by transaction volume is _LayerZero_ @zarick2025layerzero, a general message passing (GMP) protocol. This protocol was selected for further analysis because it serves as the messaging backbone for several of the most widely used bridges, including _USDT0_, _Hyperliquid Bridge_), and _Stargate_, among others. Notably, as of March 2026, _USDT0_ ranked as the most popular bridge by volume, reflecting recent trends in stablecoin usage.

_LayerZero_ enables direct cross-chain communication through a novel architecture based on immutable, permissionless endpoint contracts deployed on each supported blockchain. The protocol defines unique messaging channels between sender and receiver smart contracts, maintaining message ordering through nonce tracking to ensure a delivery occurs exactly once. Each channel is defined by four components: (1) the sender contract (source OApp) initiating communication, (2) the source Endpoint ID, (3) the destination Endpoint ID, and (4) the receiver contract (destination OApp) processing the message.

The LayerZero protocol operates through four distinct steps. First, a smart contract on the source blockchain initiates a cross-chain message by calling the Endpoint's entry function (`endpoint.send()`), providing an arbitrary message payload, destination Endpoint details, and the receiver's contract address. The Endpoint uses a configurable Message Library to generate a standardized Message Packet based on the sender's configuration. Second, the generated Message Packet is emitted as an event by the source Endpoint, containing critical information including source and destination Endpoint IDs, sender and receiver addresses, and the message payload, which collectively define the unique messaging channel. Third, on the destination chain, the configured Security Stack, composed of Decentralized Verifier Networks delivers the corresponding payload hash to the receiver contract's Message Library. Once the verification threshold satisfies the configured X-of-Y-of-N requirement, the Message Packet is marked as verified and committed to the destination channel. Fourth and finally, an authorized caller invokes the Endpoint's exit function (`lzReceive()`) to trigger execution of the verified message, delivering the payload to the receiver contract for processing.

LayerZero's design emphasizes security and flexibility through immutable and permissionless Endpoint contracts, ensuring protocol integrity across diverse blockchain environments. The protocol is VM-agnostic, supporting various execution environments including Solidity on Ethereum, Rust on Solana, Move on Aptos and Hyperliquid. Each channel maintains an independent message sequence, enabling multiple applications to communicate across the same chain pairs without interference, providing both scalability and flexibility in cross-chain solution design.

The second most used bridge that does not rely on _LayerZero_ is _Circle CCTP_ @CCTP:2025, also a messaging protocol, more specifically, the second version (V2). It facilitates the native burning and minting of USDC and consists of the following three steps:
+ An component on the chain of the source domain that emits a message.
+ An off-chain service signs the message.
+ The component on the chain of the destination domain receives the message and forwards the message to the recipient.
_Circle CCTP_'s benefits are maximum flexibility for integrators, with support for #gls("EVM") and non-#gls("EVM") chains, compliance by maintaining a boundary between CCTP's message passing and application logic, and security by keeping the hook execution outside the core protocol.

=== Privacy and Security of Interoperability
The secure interoperation of different blockchains involves establishing a new security boundary that depends on the security of at least two existing networks and involves multiple design trade-offs.
White-hat hackers have been compensated over 20M USD through bug bounty programs, preventing potential losses of a staggering 1B USD @Andre:2024.

The importance of comprehensive security in cross-chain operations cannot be understated. Despite extensive research conducted on cross-chain security, ensuring protection across the entire stack remains imperative. Given the vast attack surface, relying solely on preventive measures, such as continuous monitoring and proactive security, is not sufficient.

Theoretical vulnerabilities and 14 cross-chain bridge hacks were correlated, collectively responsible for 94% of the total hacked value up to date. The data shows that security is a more pressing concern than privacy and that permissioned intermediary networks are the most vulnerable security approach. Regarding privacy, a survey reveals a prevalent reliance on zero-knowledge technology @Nguyen:2020}. Although this method is promising, it requires extensive additional research before being widely adopted @Andre:2024}.

This section serves as a motivation for the misbehavior detection proposed in the solution \ref{sec:misbehavior}. It highlights the critical need for robust security measures in cross-chain interoperability protocols, including detection and response capabilities that complement preventive measures; a focus on bridging vulnerabilities; recognition of the value of monitoring and bug-bounty programs; and the imperative to harden permissioned intermediary designs while exploring privacy-preserving approaches such as zero-knowledge proofs @Nguyen:2020.

=== Interoperability Performance Metrics
Evaluating the performance of cross-chain interoperability protocols requires a comprehensive set of metrics that capture various aspects of system behavior, resource utilization, and user experience. The following metrics, derived from the Hephaestus framework @Hephaestus:2024, are commonly used to assess cross-chain transaction systems:

\ *Transaction Throughput* #h(1em)
Transaction throughput measures the number of cross-chain transactions successfully processed per unit of time. In the context of cross-chain systems, throughput is influenced by the performance of both the source and destination blockchains, as well as the intermediary relay or bridge infrastructure. The overall throughput is often bounded by the slowest component in the cross-chain pipeline, making it a critical metric for assessing system scalability.

\ *Transaction Latency* #h(1em)
Transaction latency represents the end-to-end time required for a cross-chain transaction to complete, measured from the moment a transaction is submitted on the source chain until it is finalized on the destination chain. This metric encompasses multiple phases: (1) transaction confirmation on the source blockchain, (2) detection and processing by relay nodes or bridge infrastructure, (3) proof generation and verification, and (4) transaction execution and confirmation on the destination blockchain. Latency is a key determinant of user experience and varies significantly based on blockchain finality models, bridge architecture, and network conditions.

\ *Transaction Success Rate* #h(1em)
The success rate quantifies the proportion of cross-chain transactions that complete successfully without requiring manual intervention or experiencing permanent failure. This metric accounts for various failure modes, including insufficient liquidity, timeout conditions, consensus failures, smart contract errors, and network partitions. A high success rate indicates robust error handling, adequate resource provisioning, and reliable coordination between participating blockchains.

\ *Transaction Cost* #h(1em)
Transaction cost encompasses all fees incurred during a cross-chain operation, including: (1) gas fees on the source blockchain for initiating the transaction, (2) relay or bridge service fees for processing and forwarding the transaction, and (3) gas fees on the destination blockchain for executing the transaction. This metric is critical for evaluating the economic viability of cross-chain protocols, as high costs can deter user adoption and limit the range of feasible use cases.

\ *Resource Utilization* #h(1em)
Resource utilization measures the computational, storage, and network resources consumed by cross-chain operations. This includes the processing overhead of relay nodes, the storage requirements for maintaining cross-chain state, and the network bandwidth consumed by cross-chain message passing. Understanding resource utilization is essential for capacity planning and identifying potential bottlenecks in cross-chain infrastructure.

These metrics collectively provide a multidimensional view of cross-chain protocol performance, enabling comparative analysis and identification of design trade-offs between security, cost, speed, and reliability. The Hephaestus framework demonstrates how formal modeling can be used to predict and optimize these metrics across different interoperability architectures.
