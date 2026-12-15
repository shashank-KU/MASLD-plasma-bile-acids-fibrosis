# Input data (not included)

The individual-level data from the European NAFLD Registry (NCT04442334) are not shared here because of the registry's data-access and ethics agreements. Nothing in this folder is tracked except this file.

The analysis expects the files below. Paths are relative to `data_dir`, and each can be changed in the `params` of the Rmd.

| Parameter | Default path | Format |
|---|---|---|
| `metadata_file` | `Metadata.xlsx` | Clinical, histology and test data. Sheet `Metadata`, one row per registry visit, with sample ID column `Samples`. Rows without a sample ID are kept, because they carry biopsy records of participants whose plasma sample is on another row. |
| `samples_file` | `Samples_to_keep.xlsx` | List of profiled samples to analyse (column `Samples`, `sample_id` or `SampleID`). |
| `lipidomics_file` | `Lipidomics/Lipidomics_raw.txt` | Tab-delimited lipidomics matrix: first column = feature name, one column per sample. |
| `exposomics_file` | `Exposomics/exposomics_revised.xlsx` | Metabolomics matrix from the polar/semi-polar platform, same layout as the lipidomics file. |
| `exposomics_annot` | `Exposomics/exposomics_revised_annotation.xlsx` | Feature annotation: `Metabolites` (feature ID), `Actual_metabolite`, `Class`, `Subclass`. |
| `exposomics_pooled` | `Exposomics/exposomics_revised_pooled.xlsx` | Laboratory pathway pools (summed signal per biochemical subclass). |
| `elf_file` | `elf_score/ELF_Score.csv` | ELF scores, joined to the metadata by `owl_sample_id`. |

The "exposomics" file names come from the laboratory platform. In this paper, only endogenous metabolites are analysed; exposure features are excluded.

The external transcriptome data (GEO GSE130970 and GSE162694) are downloaded automatically into `results/external_validation/geo_cache/` on the first run. This needs an internet connection.
