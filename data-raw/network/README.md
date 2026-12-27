# Training and validation of the network (version 0.3.0)

Scripts as they were run. Paths point to the working folder of the study, and the photographs are not in the repository.

| Order | Script | Purpose |
|---|---|---|
| 1 | `data.py`, `prep.py`, `net.py` | sets and splits, own photographs, network |
| 2 | `stage1.py` | training on external images only |
| 3 | `mine.py` | hard negatives from the field training photographs |
| 4 | `stage3.py` | tuning with each series left out, and the final model |
| 5 | `soup.py`, `choose_soup.py` | weight average, chosen without the test blocks |
| 6 | `infer2.py`, `stats.py`, `final_stats.py`, `hier.py` | predictions and statistics |
| 7 | `export.py`, `../08_store_network.R` | 8-bit weights for the package |
| 8 | `measure_length.R`, `length_stats.py` | length with the network of each left-out series |
| 9 | `figures.py` | figures of the article |

Public sets, to be requested from their authors: INSECT12C (Tetila et al., 2024, doi:10.1016/j.atech.2024.100405) and the fall armyworm set of Obasekore et al. (2023, doi:10.3390/s23063147).
