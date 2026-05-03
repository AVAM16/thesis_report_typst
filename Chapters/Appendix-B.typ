#import "@preview/thesist:1.1.0": flex-caption, subfigure-grid
#import "@preview/glossarium:0.5.10": gls, glspl
#import "@preview/codly:1.3.0": *
#import "@preview/codly-languages:0.1.10": *

= Obfuscating Transaction Query
#codly-enable()
#show: codly-init.with()
#codly(languages: (
  Cypher: (
    name: "Cypher",
    color: navy,
    icon: box(baseline: 20%, image("../Images/neo4j.svg", height: 0.9em)),
  ),
))
#let events = read("../Code/obfuscating.cypher")
#figure(
  caption: [Cypher query for obfuscating transaction patterns],
)[
  #text(raw(events, lang: "Cypher", block: true))
] <cypher-obfuscating>
#codly-disable()
