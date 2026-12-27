# Changelog

## LepiVisionR 0.2.0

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

## LepiVisionR 0.1.0

First development version: detection, midline length, calibration with
uncertainty, size classes and a bilingual application.
