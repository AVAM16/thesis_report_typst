/*
  Glossarium is the default glossary package of this template (you can use another if you want). If you have any doubts related to Glossarium after reading the quick guide, you can check its documentation at:
  https://github.com/typst-community/glossarium
*/

#import "@preview/glossarium:0.5.10": make-glossary, print-glossary, register-glossary

#show: make-glossary

#let main-glossary = (
  (
    key: "XCDG",
    short: "XChainDataGen",
    description: "A tool to extract cross-chain data from blockchains and generate datasets of cross-chain transactions ",
  ),
  (
    key: "MyPC",
    short: "my Personal Computer",
    description: "AMD Ryzen 7 7840HS, 16GB RAM, 8GB SWAP, 1TB NVMe SSD, running Arch Linux with Kernel Linux 7.0.10-arch1-1",
  ),
)

#let abbreviations-glossary = (
  (
    key: "IST",
    short: "IST",
    long: "Instituto Superior Técnico",
    description: "An engineering school",
  ),
  (
    key: "L1",
    short: "L1",
    long: "Layer 1",
    description: "The foundational blockchain layer, such as Ethereum or Bitcoin",
  ),
  (
    key: "L2",
    short: "L2",
    long: "Layer 2",
    description: "A secondary framework or protocol built on top of an existing blockchain (Layer 1) to improve its scalability and efficiency",
  ),
  (
    key: "TVL",
    short: "TVL",
    long: "Total Value Locked",
    description: "A metric that represents the total value of assets locked in a DeFi protocol or across multiple protocols, often used to gauge the overall health and popularity of the DeFi ecosystem",
  ),
  (
    key: "EVM",
    short: "EVM",
    long: "Ethereum Virtual Machine",
    description: "A runtime environment for smart contracts in Ethereum, which executes bytecode and manages the state of the blockchain",
  ),
  (
    key: "cctx",
    short: "cctx",
    plural: "cctxs",
    long: "Cross-Chain Transaction",
    longplural: "Cross-Chain Transactions",
    description: "A transaction that involves assets or data moving between different blockchain networks",
  ),
  (
    key: "abi",
    short: "ABI",
    long: "Application Binary Interface",
    description: "It is a set of rules and protocols that defines how software components should interact with each other.",
  ),
  (
    key: "api",
    short: "API",
    long: "Application Programming Interface",
    description: "A set of rules and protocols for building and interacting with software applications, allowing different software systems to communicate with each other.",
  ),
  (
    key: "defi",
    short: "DeFi",
    long: "Decentralized Finance",
    description: "A financial ecosystem built on blockchain technology that operates without traditional intermediaries, offering services such as lending, borrowing, trading, and asset management in a decentralized manner.",
  ),
)

#let symbols-glossary = (
  (
    key: "mu_0",
    short: $mu_0$,
    description: "Vacuum magnetic permeability",
  ),
)

= Glossary
#register-glossary(main-glossary)
#print-glossary(main-glossary)

== Abbreviations
#register-glossary(abbreviations-glossary)
#print-glossary(abbreviations-glossary)

// == Symbols
// #register-glossary(symbols-glossary)
// #print-glossary(symbols-glossary)
