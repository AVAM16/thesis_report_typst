#import "@preview/thesist:1.1.0": flex-caption, subfigure-grid
#import "@preview/glossarium:0.5.10": gls, glspl
#import "@preview/codly:1.3.0": *
#import "@preview/codly-languages:0.1.10": *

= Rust Prototype
#show: codly-init.with()
#codly(languages: codly-languages)
#let events = read("../Code/events.rs")
#figure(
  caption: [_CCTP V2_ event retrieval and parsing logic],
)[
  #text(size: 6.9pt, raw(events, lang: "rust", block: true))
] <rust-cctp-events>

#codly-disable()
