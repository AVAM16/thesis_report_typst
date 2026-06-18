#import "@preview/thesist:1.1.0": flex-caption, subfigure-grid
#import "@preview/glossarium:0.5.10": gls, glspl
#import "@preview/zero:0.6.1": num

= Conclusion <sec:conclusion>
This thesis has explored the complex landscape of #gls("cctx") patterns, with a particular focus on identifying and analyzing potential security/fraudulent activities. Through a systematic approach, heuristic-based detection methods were developed and applied to a comprehensive dataset of #glspl("cctx"). The findings revealed several patterns indicative of potential attack vectors.

== Major Contributions
The key contributions of this thesis include:
- Translation of a relational database schema into a graph-based representation, enabling more effective analysis of #gls("cctx") patterns.
- The development of novel graph-based algorithms for analyzing #gls("cctx") patterns, which proved to be very effective.
- Visualization of the results using graph visualization techniques, which provided insights into the structure and dynamics of #glspl("cctx").
- Discovery of several patterns indicative of potential attack vectors.

== Limitations and Future Work
More queries and analyses could be developed to uncover other patterns of interest, such as those related to specific attack vectors or economic behaviors, as proposed in @sec:summary.

The detection approach in this study was totally unsupervised and heuristic-based, which may lead to false positives. Future work could involve the development of supervised machine learning models trained on labeled datasets of known attack patterns to improve detection accuracy, something that was not possible in this thesis due to the lack of labeled data.

Mapping the address-chain pair to a user/wallet, as done here, ignores the fact that a single user may control multiple addresses. Many attacks involve the use of multiple addresses to obfuscate the attacker's identity.

The usage of #gls("XCDG") incurred the benefits and limitations of Direct Node Access approaches. Dependence on emitted event from smart contracts may lead to missing out on certain #gls("cctx") when there are issues with event emission. Also, rate limiting while using the JSON-RPC interface leads to a very slow collection process.

Additionally, further research could explore the integration of real-time monitoring systems for #glspl("cctx"), enabling proactive detection and mitigation of potential threats as they occur.
