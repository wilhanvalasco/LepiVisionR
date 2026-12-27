# LepiVisionR 0.3.0

* New detector: a compact convolutional network (MobileNetV2 encoder with a pyramid decoder, 1.85 million parameters) trained by transfer learning. It runs in base R, without Python or any external runtime. On photographs out of training it found 84% of the caterpillars on potted soybean, against 56% for the random forest of version 0.2.0, and 85% in a public field set, against 16%.
* New outline: the network region is combined with the colour threshold. 54 of 54 outlines are now accepted, against 49 before, with a mean absolute error of 1.8% in length.
* `score` is now the estimated probability that a mark is a caterpillar, calibrated on photographs kept out of training.
* `reprocess_larvae()` runs chosen photographs of a batch again. Photographs that cannot be read are listed in `images$status` and no longer stop the batch.
* `export_results()` also writes a PDF report.
* The application opens with three real photographs of different difficulty, reads whole folders and processes ticked photographs again.
* The example photographs are now real. The synthetic ones are used only in the tests.
* New argument `cores` in `analyze_larvae()`. `model = "forest"` keeps the previous detector.
* New illustrated manual on the website, where the same network runs in the browser.

# LepiVisionR 0.2.0

* New website in Portuguese and English. The detector also runs in the browser, in JavaScript, with the same results as the R package (13 images compared, lengths within 0.15%).
* New application: original and processed photograph under a sliding bar, outlines in red, batch processing with an example set, report and export areas.
* `plot(type = "sizes")` shows the distribution of lengths against the size classes.
* `export_results()` writes an Excel workbook, masks and one image per caterpillar, and a new report in English or Portuguese. Choose the parts with `what`.
* Image operations rewritten in base R. The `imager` package, which needed XQuartz on macOS, is no longer used. The detector was trained and validated again.

# LepiVisionR 0.1.0

First development version: detection, midline length, calibration with uncertainty, size classes and a bilingual application.
