#import "@preview/thesist:1.1.0": set-figure-numbering, thesis
#import "@preview/zero:0.6.1": set-group, set-num, set-round

#set-group(
  size: 3,
  separator: sym.space.thin,
)

#set-num(math: false)

#set-round(mode: "places", precision: 3, pad: false)

#show figure: set figure.caption(position: bottom)
#show figure: set place(
  clearance: 2.5em,
)

#let date = datetime.today()

/* SCROLL TO THE BOTTOM TO ADD CHAPTERS */

/* INIT THESIS */
// Set language to en/pt
// Setup title page
// Pick heading styles
// Further customizations if needed

// if no-pagebreaks is set to true
// #show heading.where(level: 1): it => {
//   pagebreak()
//   it
// }

#show: thesis.with(
  lang: "en",

  cover-image: image("Images/default-alameda.jpg"),
  // cover-image: image("Images/default-taguspark.jpg"),
  // *

  title: "InteropPatterns: A Data-Driven Analysis of
  Interoperability Protocols and Cross-Chain
  Transaction Patterns",

  // subtitle: "This is the Thesis Subtitle if Necessary", // *

  author: "Artur Vasco de Almeida Martins",

  degree: "Master in Computer Science and Engineering",

  supervisor: "Prof. André Ferreira Ferrão Couto e Vasconcelos",

  co-supervisor: "Prof. Miguel Nuno Dias Alves Pupo Correia", // *

  chairperson: "Prof. Full Name of the Chairperson",

  committee-members: (
    "Prof. Full Name of First Committee Member",
    "Dr. Full Name of Second Committee Member", // *
    "Eng. Full Name of Third Committee Member", // *
  ),

  date: date.display("[month repr:long] 2026"),

  // *- Define as "none" (without quotation marks) if unneeded


  // Set the chapter heading style
  // Options:
  //  - "fancy": Full page - <chapter number> + <chapter title> + <chapter outline>
  //  - "simple": Multi line - Chapter <chapter number> + <chapter title>
  //  - "short": Single line - <chapter number> + <chapter title>
  chapter-style: "fancy",

  // Equivalent setting for appendices
  appendix-style: "simple",


  // PIC2 settings
  // Please erase or comment out these settings if you're writing a thesis!

  // Set to true for the cover to say this is a PIC2 report
  pic-mode: false,

  // Used to edit the text right before the name of the degree. Only change this from none if the PIC mode default for some reason isn't good.
  string-before-degree: none,

  // Set to true to hide the committee, declaration, acknowledgments or abstracts if either is unneeded
  hide-committee: false,
  hide-declaration: false,
  hide-acknowledgments: false,
  hide-abstract-en: false,
  hide-abstract-pt: false,

  // Set to true if you want to always hide these outlines in a PIC.
  // If set to false, they will automatically appear when there is content, and disappear when there isn't.
  hide-outline: false,
  hide-figure-list: false,
  hide-table-list: false,
  hide-algorithm-list: false,
  hide-code-list: false,

  // Setting to true removes the automatic pagebreaks between sections. If you have to do this, remember to use linebreaks before headings if needed, and to avoid the fancy heading style.
  no-pagebreaks: false,

  // End of PIC2 settings


  // Miscellaneous settings
  // Note: These are grey areas in the formatting requirements, and tend to vary by degree. Most of the times they will not be needed.

  // If another university is involved, you may be asked to add its logo
  second-logo: none,

  /*
  Extra initial page(s) or content. Some use cases:
    - Prefaces (only if required!)
    - Custom declarations (only if required!)
    - Custom document formatting, if it doesn't break the rules
    - Short dedications or quotes
  */
  // extra-page: include("Beginning/Extra.typ"),
  extra-page: none,

  // Uncomment if using a custom declaration
  // hide-declaration: true,

  // Add a spine at the end of the document if you want to print your thesis.
  // Just an aid. Typesetting the full cover will still be up to you.
  printable: false,


  // Don't edit this array. It's used for communication with the package.
  // Don't add chapters here!
  included-content: (
    include "Beginning/Acknowledgments.typ",
    include "Beginning/Abstract-en.typ",
    include "Beginning/Keywords-en.typ",
    include "Beginning/Abstract-pt.typ",
    include "Beginning/Keywords-pt.typ",
    include "Beginning/Glossary.typ",
  ),
)

// Add chapters here
#include "Chapters/Introduction.typ"
#include "Chapters/Background.typ"
#include "Chapters/RelatedWork.typ"
#include "Chapters/Collection.typ"
#include "Chapters/Analysis.typ"
#include "Chapters/Conclusion.typ"

// Bibliography (use either .bib or .yml; style is usually ieee)
#bibliography("refs.bib", style: "ieee")

// This code is needed if you include appendices
#set heading(numbering: "A.1")
#counter(heading).update(0)
#show: set-figure-numbering.with(new-format: "A.1")

// Add appendices here
#include "Appendices/Appendix-UseCase.typ"
#include "Appendices/Appendix-Rust.typ"
#include "Appendices/Appendix-Queries.typ"
