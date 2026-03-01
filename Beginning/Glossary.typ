/*
  Glossarium is the default glossary package of this template (you can use another if you want). If you have any doubts related to Glossarium after reading the quick guide, you can check its documentation at:
  https://github.com/typst-community/glossarium
*/

#import "@preview/glossarium:0.5.10": make-glossary, print-glossary, register-glossary

#show: make-glossary

#let main-glossary = (
  (
    key: "potato",
    short: "potato",
    plural: "potatoes",
    description: "An edible tuber",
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
    key: "DM",
    short: "DM",
    long: "Diagonal Matrix",
    longplural: "Diagonal Matrices",
    description: "Matrix which non-zero elements are all in its diagonal",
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

== Symbols
#register-glossary(symbols-glossary)
#print-glossary(symbols-glossary)
