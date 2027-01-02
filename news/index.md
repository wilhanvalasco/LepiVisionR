# Changelog

## lepiVisionR 0.6.0

- The package is now called lepiVisionR, with a lowercase first letter.
  Replace
  [`library(LepiVisionR)`](https://wilhanvalasco.github.io/LepiVisionR/)
  with
  [`library(lepiVisionR)`](https://wilhanvalasco.github.io/LepiVisionR/).
- [`run_app()`](https://wilhanvalasco.github.io/LepiVisionR/reference/run_app.md)
  no longer shows “a character vector argument expected” before a
  photograph is chosen (R 4.4 and earlier).
- Smaller package, prepared for CRAN: five example photographs instead
  of six.
- The network and its results are those of version 0.5.0. The file
  `COPYRIGHTS` states the origin of its initial weights.

## LepiVisionR 0.5.0

- The network was trained again with 194 open photographs of
  caterpillars on soil, pavement, cloth, containers, hands, wood and
  plants, and 62 without caterpillars (iNaturalist, CC0 and CC BY). Same
  size and same speed.
- In 219 open photographs by 164 other people, kept out of training, it
  found 182 of 219 caterpillars (83%, 95% CI 78 to 88%). The network of
  version 0.4.0 found 100 (46%), with the same number of false marks.
- It also matched or exceeded version 0.4.0 in the three earlier sets,
  without having seen any of them in training: 52 of 62 caterpillars on
  potted soybean, 34 of 42 in several crops (28 before) and 95 of 106 in
  the field (93 before).
- Mean absolute error of length is 1.7% (1.8% before), with 54 of 54
  outlines accepted.
- Known weakness: in photographs without caterpillars, 47 of 130 had a
  false mark (33 before), mostly adult moths, slugs, earthworms and
  millipedes.
- `score` was calibrated again. Scores are not comparable with those of
  earlier versions.

## lepiVisionR 0.4.0

- Scale without a reference in the photograph.
  [`photo_scale()`](https://wilhanvalasco.github.io/LepiVisionR/reference/photo_scale.md)
  reads the focus position that the camera writes in the file and turns
  it into pixels per millimetre. Use it with
  `analyze_larvae(calibration = "photo")`. The lens of the study (iPhone
  8, rear camera) is built in. In 52 caterpillars, with each series left
  out, length in millimetres differed by 6.3% on average from the one
  obtained with the pot.
- [`calibrate_phone()`](https://wilhanvalasco.github.io/LepiVisionR/reference/calibrate_phone.md)
  learns the scale of another phone from two or more photographs with a
  ruler.
- No scale is given, and the reason is reported, when the file lost its
  camera data, was cropped or was focused outside the calibrated range.
- `images` now records `scale_cv` and `scale_source`.
  [`reprocess_larvae()`](https://wilhanvalasco.github.io/LepiVisionR/reference/reprocess_larvae.md)
  keeps the uncertainty of the scale, which was lost before.
- The application and the website set the scale on their own when the
  file allows it.
- Corrected field performance in the documentation: 93 of 106
  caterpillars found (88%) and 86% of the marks correct. Three correct
  marks lay entirely inside loose reference boxes and had been counted
  as errors.

## lepiVisionR 0.3.0

- New detector: a compact convolutional network (MobileNetV2 encoder
  with a pyramid decoder, 1.85 million parameters) trained by transfer
  learning. It runs in base R, without Python or any external runtime.
  On photographs out of training it found 84% of the caterpillars on
  potted soybean, against 56% for the random forest of version 0.2.0,
  and 85% in a public field set, against 16%.
- New outline: the network region is combined with the colour threshold.
  54 of 54 outlines are now accepted, against 49 before, with a mean
  absolute error of 1.8% in length.
- `score` is now the estimated probability that a mark is a caterpillar,
  calibrated on photographs kept out of training.
- [`reprocess_larvae()`](https://wilhanvalasco.github.io/LepiVisionR/reference/reprocess_larvae.md)
  runs chosen photographs of a batch again. Photographs that cannot be
  read are listed in `images$status` and no longer stop the batch.
- [`export_results()`](https://wilhanvalasco.github.io/LepiVisionR/reference/export_results.md)
  also writes a PDF report.
- The application opens with three real photographs of different
  difficulty, reads whole folders and processes ticked photographs
  again.
- The example photographs are now real. The synthetic ones are used only
  in the tests.
- New argument `cores` in
  [`analyze_larvae()`](https://wilhanvalasco.github.io/LepiVisionR/reference/analyze_larvae.md).
  `model = "forest"` keeps the previous detector.
- New illustrated manual on the website, where the same network runs in
  the browser.

## lepiVisionR 0.2.0

- New website in Portuguese and English. The detector also runs in the
  browser, in JavaScript, with the same results as the R package (13
  images compared, lengths within 0.15%).
- New application: original and processed photograph under a sliding
  bar, outlines in red, batch processing with an example set, report and
  export areas.
- `plot(type = "sizes")` shows the distribution of lengths against the
  size classes.
- [`export_results()`](https://wilhanvalasco.github.io/LepiVisionR/reference/export_results.md)
  writes an Excel workbook, masks and one image per caterpillar, and a
  new report in English or Portuguese. Choose the parts with `what`.
- Image operations rewritten in base R. The `imager` package, which
  needed XQuartz on macOS, is no longer used. The detector was trained
  and validated again.

## lepiVisionR 0.1.0

First development version: detection, midline length, calibration with
uncertainty, size classes and a bilingual application.
