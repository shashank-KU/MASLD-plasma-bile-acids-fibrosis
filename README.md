# Plasma conjugated bile acids mark liver fibrosis in MASLD

Analysis code for:

> Gupta S, Barbosa JMG, Chaker J, Duberg D, Romero-Gómez M, Schattenberg JM, Ratziu V, Bugianesi E, Anstee QM, Hyötyläinen T, Orešič M. **Plasma conjugated bile acids mark liver fibrosis independently of steatosis and activity and change with liver stiffness in MASLD.** *Manuscript submitted.*

The citation, journal and DOI will be added here on publication.

## What the analysis does

Plasma lipidomics and untargeted metabolomics (1,391 samples from 1,052 participants, European NAFLD Registry) are related to liver histology, FibroScan, FIB-4 and ELF:

- **Histology set** (n = 525): one plasma sample per participant within 180 days of a scored biopsy. Steatosis, activity and fibrosis are modelled jointly to find features linked to each lesion independently of the others.
- **No-histology set** (n = 489): replication against FibroScan, CAP, FIB-4 and ELF, using every sample with a participant random effect.
- **Repeat samples** (n = 292): stability (ICC), within-person change and liver-stiffness progression.
- **External liver transcriptomes** (GEO GSE130970 and GSE162694): bile-acid transport and synthesis genes against fibrosis stage.

All association models are adjusted for age, sex and BMI, with Benjamini–Hochberg FDR < 0.10.

## Repository structure

```
analysis/
  MASLD_bile_acid_fibrosis_analysis.Rmd   complete analysis: all figures, tables and numbers in the paper
scripts/
  install_packages.R                      installs the R packages used
  sanity_within_person_change.R           extra checks of the within-person analyses (run after the Rmd)
data/                                     input data (not included, see data/README.md)
results/                                  output written here (not tracked)
```

## Data availability

The individual-level clinical and omics data come from the European NAFLD Registry (NCT04442334). They cannot be shared publicly under the registry's data-access and ethics agreements. Access can be requested from the registry steering committee. The external transcriptome data are public and are downloaded automatically from GEO.

`data/README.md` lists the input files the code expects and their format.

## How to run

1. Install R (≥ 4.3) and RStudio or pandoc.
2. Install the packages:
   ```r
   source("scripts/install_packages.R")
   ```
3. Put the input files in `data/`, as described in `data/README.md`, or point `data_dir` to where they are.
4. Render the analysis from the repository root:
   ```r
   rmarkdown::render(
     "analysis/MASLD_bile_acid_fibrosis_analysis.Rmd",
     params = list(data_dir = "../data", output_dir = "../results", cores = 8)
   )
   ```
   Relative paths are resolved from the `analysis/` folder. The full run uses cross-validation, permutations and bootstraps and can take several hours. For a quick test, set `cv_repeats = 2, n_perm = 99, n_boot = 100`. These settings change the confidence intervals and P values slightly but not the main results.

Random seeds are fixed (`seed = 20260710`, L'Ecuyer-CMRG), so a full run reproduces the reported numbers.

## Output

Everything is written to `results/`:

| Folder / file | Content |
|---|---|
| `figures_main_journal/` | Fig. 1–7 (PDF, PNG and TIFF, 600 dpi) |
| `figures_supplementary_journal/` | Supplementary figures S1–S13 |
| `tables/Manuscript_Tables.xlsx`, `.docx` | Table 1 |
| `tables/Supplementary_Tables_final.xlsx`, `.docx` | Supplementary tables S1–S16 |
| `tables/Key_numbers_for_manuscript.csv` | every number quoted in the text |
| `external_validation/` | GEO transcriptome results |
| `pathway_analysis/`, `novel_analyses/`, `addon_analyses/` | intermediate analyses and text drafts |

`results/tables/KEEP_LOCAL_selection_paper1.csv` contains sample identifiers. It is excluded from version control by `.gitignore` and must not be shared.

## Software

Main packages: limma, nlme, glmnet, pROC, vegan, metafor, survival, logistf, coxphf, tidyverse, data.table, readxl, openxlsx, patchwork, ggrepel. Run `sessionInfo()` after rendering, or use `renv`, to record exact versions.

## License

Code is released under the MIT License (see `LICENSE`). The license covers the code only, not the data.

## Contact

Shashank Gupta, School of Medical Sciences, Örebro University, Sweden.
Corresponding author: Matej Orešič (matej.oresic@oru.se).
