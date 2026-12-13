# Files bundled in `inst/extdata`

Every file below is derived from a public source. The scripts that build them
are in the source repository (`dev/` and `data-raw/`, not shipped in the
installed package).

| File | Source | Built by |
|------|--------|----------|
| `demo_airway_counts.csv`, `demo_airway_metadata.csv` | Bioconductor package `airway` (Himes *et al.* 2014, PLoS ONE; GEO GSE52778). Ensembl IDs mapped to gene symbols, duplicate symbols collapsed, low-count genes removed. | `dev/make_demo_airway.R` |
| `demo_tcga_counts.csv.gz`, `demo_tcga_metadata.csv` | TCGA pan-cancer RNA-seq, GSE62944 (Rahman *et al.* 2015, Bioinformatics), obtained from ExperimentHub (`EH1043`). Raw counts of 120 tumours: 8 cancer types x 15 tumours. | `dev/make_demo_tcga.R` |
| `demo_airway_de.csv.gz`, `demo_contrasts.rds`, `demo_wgcna.rds` | Precomputed with RNAmel's own functions (`run_deseq2()`, `run_deseq2_all_pairs()`, `run_wgcna()`) on the two datasets above, so that examples run in seconds. | `dev/make_demo_results.R` |
| `collectri_human.rds` | CollecTRI transcription-factor regulons (Müller-Dott *et al.* 2023, Nucleic Acids Research), human snapshot downloaded from the OmniPath web service on 2026-11-07. Used only when the live download fails. Licence: OmniPath lists CollecTRI as a composite resource whose constituent databases carry their own licences (for example CC BY 4.0 and CC BY-SA 4.0). | `data-raw/make_networks.R` |
| `progeny_human.rds` | PROGENy pathway footprints (Schubert *et al.* 2018, Nature Communications), human snapshot from the OmniPath web service, 2026-11-07. Licence: Apache 2.0 as listed by OmniPath. Used only when the live download fails. | `data-raw/make_networks.R` |
