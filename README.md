<h1 align="center">Plasma conjugated bile acids mark liver fibrosis in MASLD</h1>

<p align="center">
  <em>A plasma lipidome and metabolome study across liver histology, FibroScan, FIB-4 and ELF<br>in the European NAFLD Registry</em>
</p>

<p align="center">
  <img alt="R" src="https://img.shields.io/badge/R-%E2%89%A5%204.3-276DC3?logo=r&logoColor=white">
  <img alt="Bioconductor limma" src="https://img.shields.io/badge/Bioconductor-limma-1f8a70">
  <img alt="License: MIT" src="https://img.shields.io/badge/License-MIT-yellow.svg">
  <img alt="Status" src="https://img.shields.io/badge/manuscript-in%20preparation-orange">
  <img alt="Registry" src="https://img.shields.io/badge/ClinicalTrials.gov-NCT04442334-005EB8">
</p>

<p align="center">
  <a href="#-key-findings">Key findings</a> •
  <a href="#-study-design">Study design</a> •
  <a href="#-quick-start">Quick start</a> •
  <a href="#-outputs">Outputs</a> •
  <a href="#-data-availability">Data</a> •
  <a href="#-citation">Citation</a>
</p>

---

## 📄 About

This repository contains the complete R analysis behind:

> **Gupta S**, Barbosa JMG, Chaker J, Duberg D, Romero-Gómez M, Schattenberg JM, Ratziu V, Bugianesi E, Anstee QM, Hyötyläinen T, **Orešič M**.
> *Plasma conjugated bile acids mark liver fibrosis independently of steatosis and activity and change with liver stiffness in MASLD.*
> Manuscript in preparation.

One R Markdown file reproduces every figure, table and number in the paper and its supplement.

## 🔑 Key findings

| | |
|---|---|
| 🧪 **What** | Plasma lipidomics and untargeted metabolomics in **1,391 samples** from **1,052 participants** (26 European centres) |
| 🎯 **Fibrosis-specific signal** | Modelling steatosis, activity and fibrosis together, the metabolites linked to fibrosis independently of the other lesions are **conjugated bile acids** |
| 🔁 **Replication** | The same bile acids track FibroScan, FIB-4 and ELF in **489 participants without histology** |
| ✅ **Agreement** | They lead the differences when biopsy, FibroScan and ELF all agree |
| 📈 **Within person** | The bile-acid score rises with liver stiffness and ELF over time in **292 participants** with repeat samples |
| 🧬 **Independent livers** | Bile-acid efflux genes (OSTα/β, MRP4) rise with fibrosis in two public liver transcriptome cohorts |

## 🗺️ Study design

```mermaid
flowchart LR
    A["European NAFLD Registry<br/>1,391 plasma samples<br/>1,052 participants"] --> B["Lipidomics<br/>1,396 lipids"]
    A --> C["Metabolomics<br/>1,045 metabolites"]
    B --> D{{"Analysis sets"}}
    C --> D
    D --> E["Histology set<br/>n = 525<br/>steatosis + activity + fibrosis"]
    D --> F["No-histology set<br/>n = 489<br/>FibroScan, CAP, FIB-4, ELF"]
    D --> G["Repeat samples<br/>n = 292<br/>stability and change"]
    E --> H(["Fibrosis signature:<br/>conjugated bile acids"])
    F --> H
    G --> H
    H --> J(["Public liver RNA-seq<br/>GSE130970, GSE162694:<br/>bile-acid efflux genes<br/>rise with fibrosis"])

    classDef data fill:#e8f1fb,stroke:#276DC3,color:#0b2545;
    classDef set fill:#eef8f1,stroke:#1f8a70,color:#0b3d2e;
    classDef result fill:#fff4e5,stroke:#e08a00,color:#4a2c00;
    class A,B,C data;
    class E,F,G set;
    class H,J result;
```

**Statistics in brief:** linear models (limma) and mixed models with a participant random effect (nlme), all adjusted for **age, sex and BMI**, Benjamini–Hochberg **FDR < 0.10**. Diagnostic models use repeated nested cross-validation (glmnet, pROC).

## 📁 Repository structure

```
.
├── analysis/
│   └── MASLD_bile_acid_fibrosis_analysis.Rmd   ← the complete analysis
├── scripts/
│   ├── install_packages.R                      ← installs all R packages
│   └── sanity_within_person_change.R           ← extra checks of the within-person models
├── data/                                       ← input data (not included, see data/README.md)
├── results/                                    ← all output is written here
├── CITATION.cff
└── LICENSE
```

## 🚀 Quick start

```r
# 1. Install the packages (CRAN + Bioconductor)
source("scripts/install_packages.R")

# 2. Put the input files in data/ (see data/README.md)

# 3. Run the full analysis
rmarkdown::render(
  "analysis/MASLD_bile_acid_fibrosis_analysis.Rmd",
  params = list(data_dir = "../data", output_dir = "../results", cores = 8)
)
```

<details>
<summary><b>⏱️ Runtime and a quick test run</b></summary>

<br>

The full run includes repeated cross-validation, permutations and bootstraps and takes several hours. For a quick test:

```r
rmarkdown::render(
  "analysis/MASLD_bile_acid_fibrosis_analysis.Rmd",
  params = list(cv_repeats = 2, n_perm = 99, n_boot = 100, cores = 8)
)
```

These settings change confidence intervals and P values slightly, not the main results. Seeds are fixed (`seed = 20260710`, L'Ecuyer-CMRG), so a full run reproduces the reported numbers.
</details>

<details>
<summary><b>📦 R packages</b></summary>

<br>

`limma` · `nlme` · `glmnet` · `pROC` · `vegan` · `metafor` · `survival` · `logistf` · `coxphf` · `tidyverse` · `data.table` · `readxl` · `openxlsx` · `patchwork` · `ggrepel` · `broom` · `car` · `MASS`

Run `sessionInfo()` after rendering, or use [`renv`](https://rstudio.github.io/renv/), to record exact versions.
</details>

## 📊 Outputs

| Folder / file in `results/` | Content |
|---|---|
| `figures_main_journal/` | Fig. 1–7 (PDF, PNG, TIFF at 600 dpi) |
| `figures_supplementary_journal/` | Supplementary Fig. S1–S13 |
| `tables/Manuscript_Tables.xlsx` | Table 1 |
| `tables/Supplementary_Tables_final.xlsx` | Supplementary Tables S1–S16 |
| `tables/Key_numbers_for_manuscript.csv` | every number quoted in the text |
| `external_validation/` | GEO transcriptome analysis |

> ⚠️ `results/tables/KEEP_LOCAL_selection_paper1.csv` contains sample identifiers. It is excluded by `.gitignore` and must not be shared.

## 🔒 Data availability

Individual-level clinical and omics data from the **European NAFLD Registry** ([NCT04442334](https://clinicaltrials.gov/study/NCT04442334)) cannot be shared publicly under the registry's data-access and ethics agreements. Access can be requested from the registry steering committee.

The external transcriptome datasets are public ([GSE130970](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE130970), [GSE162694](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE162694)) and are downloaded automatically on the first run.

The expected input files and their formats are described in [`data/README.md`](data/README.md).

## 📝 Citation

If you use this code, please cite the article (details will be added on publication). GitHub's **"Cite this repository"** button (right-hand panel) uses [`CITATION.cff`](CITATION.cff).

## 📬 Contact

**Shashank Gupta** · School of Medical Sciences, Örebro University, Sweden
Corresponding author: **Matej Orešič** · matej.oresic@oru.se

Questions about the code are welcome as [GitHub issues](../../issues).

## ⚖️ License

The code is released under the [MIT License](LICENSE). The license covers the code only, not the data.
