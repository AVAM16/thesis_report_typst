#import "@preview/thesist:1.1.0": flex-caption, subfigure-grid
#import "@preview/glossarium:0.5.10": gls, glspl
#import "@preview/codly:1.3.0": *
#import "@preview/codly-languages:0.1.10": *

= Cypher Queries
== Loading Database Dumps into PostgreSQL
#codly-enable()
#show: codly-init.with()
#codly(languages: codly-languages)
#let events = read("../Code/load_dumps.py")
#figure(
  caption: [Python script for loading database dumps into PostgreSQL],
)[
  #text(raw(events, lang: "py", block: true), size: 1em)
] <dump-import>
#codly-disable()

== Importing Data Into Neo4j
#codly-enable()
#show: codly-init.with()
#codly(languages: codly-languages)
#let events = read("../Code/to_neo4j.py")
#figure(
  caption: [Python script for importing data into Neo4j],
)[
  #text(raw(events, lang: "py", block: true), size: 1em)
] <python-import>
#codly-disable()

== Obfuscating Transaction Query
#codly-enable()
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

== Strongly Connected Components Query
#codly-enable()
#codly(languages: codly-languages)
#let events = read("../Code/gds.py")
#figure(
  caption: [Python program to find strongly connected components],
)[
  #text(raw(events, lang: "py", block: true), size: 0.9em)
] <gds-queries>
#codly-disable()

== Fee Analysis Query
#codly-enable()
#codly(languages: (
  Cypher: (
    name: "Cypher",
    color: navy,
    icon: box(baseline: 20%, image("../Images/neo4j.svg", height: 0.9em)),
  ),
))
#let events = read("../Code/fee.cypher")
#figure(
  caption: [Cypher query for fee analysis],
)[
  #text(raw(events, lang: "Cypher", block: true))
] <cypher-fee-analysis>
#codly-disable()

== Usage Analysis Query
#codly-enable()
#codly(languages: (
  Cypher: (
    name: "Cypher",
    color: navy,
    icon: box(baseline: 20%, image("../Images/neo4j.svg", height: 0.9em)),
  ),
))
#let events = read("../Code/usage.cypher")
#figure(
  caption: [Cypher query for usage analysis],
)[
  #text(raw(events, lang: "Cypher", block: true))
] <cypher-usage-analysis>
#codly-disable()

== Sybil Detection Query
#codly-enable()
#codly(languages: (
  Cypher: (
    name: "Cypher",
    color: navy,
    icon: box(baseline: 20%, image("../Images/neo4j.svg", height: 0.9em)),
  ),
))
#let events = read("../Code/sybil.cypher")
#figure(
  caption: [Cypher query for sybil detection],
)[
  #text(raw(events, lang: "Cypher", block: true))
] <cypher-sybil-detection>
#codly-disable()

== Wash Trading Detection Query
#codly-enable()
#codly(languages: (
  Cypher: (
    name: "Cypher",
    color: navy,
    icon: box(baseline: 20%, image("../Images/neo4j.svg", height: 0.9em)),
  ),
))
#let events = read("../Code/cycles.cypher")
#figure(
  caption: [Cypher query for wash trading detection],
)[
  #text(raw(events, lang: "Cypher", block: true))
] <cypher-wash-trading-detection>
#codly-disable()

== Smurfing Detection Query
#codly-enable()
#codly(languages: (
  Cypher: (
    name: "Cypher",
    color: navy,
    icon: box(baseline: 20%, image("../Images/neo4j.svg", height: 0.9em)),
  ),
))
#let events = read("../Code/smurfing.cypher")
#figure(
  caption: [Cypher query for smurfing detection],
)[
  #text(raw(events, lang: "Cypher", block: true))
] <cypher-smurfing-detection>
#codly-disable()

== Fast Drainage Detection Query
#codly-enable()
#codly(languages: (
  Cypher: (
    name: "Cypher",
    color: navy,
    icon: box(baseline: 20%, image("../Images/neo4j.svg", height: 0.9em)),
  ),
))
#let events = read("../Code/fast_drainage.cypher")
#figure(
  caption: [Cypher query for fast drainage detection],
)[
  #text(raw(events, lang: "Cypher", block: true))
] <cypher-fast-drainage-detection>
#codly-disable()
