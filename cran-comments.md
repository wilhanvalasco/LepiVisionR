## New submission

This is the first submission of lepiVisionR to CRAN.

## Test environments

* Linux (Ubuntu 24.04 based container), R 4.6.2, local, `R CMD check --as-cran`
* GitHub Actions: ubuntu-latest, macos-latest and windows-latest, R release

## R CMD check results

0 errors | 0 warnings | 1 note

* New submission. Words flagged as possibly misspelled in DESCRIPTION, if any, are proper names (Lin, Sandler, et al.) and technical terms (midline).

## Notes for the reviewer

* The network weights (1.85 million parameters, 8-bit) are stored in `R/sysdata.rda`, about 2 MB. They are evaluated in base R, so no external runtime, download or compiled code is used.
* Example photographs are by the author. The package contains no third-party image.
* `calibrate_phone()` has an example in `\dontrun{}` because it needs original files taken by the camera of the user.
* The package writes only where the user asks (`export_results()`) or in `tempdir()`.
* `cores` is 1 by default.
