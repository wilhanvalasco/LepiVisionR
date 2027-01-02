# lepiVisionR: caterpillar detection and size measurement from photographs

Locates caterpillars on photographs of plants, outlines each one,
measures the body along its curved midline and assigns a size class with
limits taken from published scouting guides or set by the user.
Detection and segmentation use a compact convolutional network, trained
by transfer learning and evaluated in base R, so no external runtime is
needed. Lengths are given in pixels and, when the image is calibrated,
in millimetres with an uncertainty interval. Folders are processed in
batch, with tolerance to unreadable files, selective reprocessing and
reports. A bilingual 'shiny' application allows inspection and manual
correction. The package does not identify species, estimate instars or
recommend control measures.

## See also

Useful links:

- <https://wilhanvalasco.github.io/LepiVisionR/>

- <https://github.com/wilhanvalasco/lepiVisionR>

- Report bugs at <https://github.com/wilhanvalasco/lepiVisionR/issues>

## Author

**Maintainer**: Wilhan Valasco dos Santos <wilhanvalasco@hotmail.com>
([ORCID](https://orcid.org/0000-0002-6533-2407)) \[copyright holder\]

Authors:

- Wilhan Valasco dos Santos <wilhanvalasco@hotmail.com>
  ([ORCID](https://orcid.org/0000-0002-6533-2407)) \[copyright holder\]
