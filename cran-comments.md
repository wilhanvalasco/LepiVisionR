## New submission

This is the first submission of lepiVisionR to CRAN. On 2027-01-02 the name was not used by any current or archived CRAN package, nor by any Bioconductor package (release and devel), irrespective of case.

## Test environments

GitHub Actions, `R CMD check --as-cran` with the CRAN incoming checks on, https://github.com/wilhanvalasco/LepiVisionR/actions/runs/53318743734

* Ubuntu 26.04.1, R-devel (2026-12-30 r91200)
* Ubuntu 26.04.1, R 4.6.2, PDF manual included
* Ubuntu 26.04.1, R 4.5.3
* macOS 26.7.3 (arm64), R 4.6.2
* Windows Server 2022, R-devel (2027-01-01 r91210)
* Windows Server 2022, R 4.6.2

Local: Ubuntu 24.04.5, R 4.6.2

## R CMD check results

0 errors | 0 warnings | 1 note in all environments

* New submission.

Two messages depend on the machine and not on the package:

* Ubuntu, R 4.5.3: https://orcid.org/0000-0002-6533-2407 answered 403 to the automated request. The address is valid and opens in a browser.
* Ubuntu, R 4.6.2: HTML validation of the manual was skipped because 'tidy' was not installed.

## Notes for the reviewer

* The network weights (1.85 million parameters, 8-bit) are in `R/sysdata.rda`, about 2 MB. They are evaluated in base R, with no external runtime, download or compiled code. The encoder was started from weights of the Python library 'timm' (Ross Wightman, Apache License 2.0), credited in `Authors@R` and `inst/COPYRIGHTS`.
* The example photographs are by the maintainer.
* `calibrate_phone()` has its example in `\dontrun{}` because it needs original files from the camera of the user.
* Files are written only where the user asks (`export_results()`) or in `tempdir()`.
* One core is used by default (`cores = 1`).
