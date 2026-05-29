#import "@preview/thesist:1.1.0": flex-caption, subfigure-grid
#import "@preview/glossarium:0.5.10": gls, glspl
#import "@preview/zero:0.6.1": num

= Conclusion
This thesis has explored the complex landscape of cross-chain transaction patterns, with a particular focus on identifying and analyzing potential security/fraudulent activities. Through a systematic approach, heuristic-based detection methods were developed and applied to a comprehensive dataset of cross-chain transactions. The findings revealed several patterns indicative of potential attack vectors.

== Future Work
More queries and analyses could be developed to uncover other patterns of interest, such as those related to specific attack vectors or economic behaviors, as proposed in @summary.

The detection approach in this study was totally unsupervised and heuristic-based, which may lead to false positives. Future work could involve the development of supervised machine learning models trained on labeled datasets of known attack patterns to improve detection accuracy, something that was not possible in this thesis due to the lack of labeled data.

Additionally, further research could explore the integration of real-time monitoring systems for cross-chain transactions, enabling proactive detection and mitigation of potential threats as they occur.
