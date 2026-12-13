#' Bundled demo data
#'
#' Small real datasets shipped with RNAmel, used by the examples, the vignette
#' and the demo buttons of the app.
#'
#' * `demo_data()` returns a counts matrix and its sample metadata:
#'   `"airway"` (8 airway smooth-muscle samples, dexamethasone vs control; Himes
#'   et al. 2014) or `"tcga"` (120 tumours, 8 cancer types, 15 per type; TCGA
#'   via GSE62944).
#' * `demo_de()` returns the differential-expression table of the airway demo
#'   (dexamethasone vs control, adjusted for cell line), as produced by
#'   [run_deseq2()], restricted to about 3,000 genes.
#' * `demo_contrasts()` returns the three pairwise contrasts between BRCA, LUAD
#'   and KIRC tumours from the TCGA demo, as produced by
#'   [run_deseq2_all_pairs()], on a shared set of 2,500 genes.
#'
#' * `demo_wgcna()` returns a precomputed WGCNA analysis of the TCGA demo (400
#'   most variable genes, 120 tumours): a list with `wg` (the object returned by
#'   [run_wgcna()]), `sft` (the soft-threshold fit from [wgcna_pick_power()])
#'   and `metadata` (the sample annotations).
#'
#' The precomputed tables keep the help-page examples fast. They are rebuilt
#' with `dev/make_demo_results.R`.
#'
#' @param dataset `"airway"` or `"tcga"`.
#' @return `demo_data()`: a list with `counts` (integer matrix, genes x samples)
#'   and `metadata` (data.frame, first column = sample ID).
#'   `demo_de()`: a data.frame with columns `gene`, `baseMean`,
#'   `log2FoldChange`, `lfcSE`, `stat`, `pvalue` and `padj`.
#'   `demo_contrasts()`: a named list of such data.frames, one per contrast.
#'   `demo_wgcna()`: a list with `wg`, `sft` and `metadata`.
#' @examples
#' d <- demo_data("airway")
#' dim(d$counts)
#' d$metadata
#'
#' de <- demo_de()
#' head(de[order(de$padj), ], 3)
#'
#' names(demo_contrasts())
#'
#' w <- demo_wgcna()
#' table(w$wg$modules)
#' @export
demo_data <- function(dataset = c("airway", "tcga")) {
  dataset <- match.arg(dataset)
  base <- paste0("demo_", dataset)
  cf <- system.file("extdata", paste0(base, "_counts.csv"), package = "RNAmel")
  if (!nzchar(cf)) {
    cf <- system.file("extdata", paste0(base, "_counts.csv.gz"), package = "RNAmel")
  }
  mf <- system.file("extdata", paste0(base, "_metadata.csv"), package = "RNAmel")
  if (!nzchar(cf) || !nzchar(mf)) {
    stop("Demo files for '", dataset, "' were not found in the installed package.",
         call. = FALSE)
  }
  counts <- read_counts(cf, ext = "csv")
  list(counts = counts,
       metadata = read_metadata(mf, ext = "csv", counts_samples = colnames(counts)))
}

#' @rdname demo_data
#' @export
demo_de <- function() {
  f <- system.file("extdata", "demo_airway_de.csv.gz", package = "RNAmel")
  if (!nzchar(f)) stop("Demo DE table not found in the installed package.", call. = FALSE)
  utils::read.csv(f, stringsAsFactors = FALSE)
}

#' @rdname demo_data
#' @export
demo_contrasts <- function() {
  f <- system.file("extdata", "demo_contrasts.rds", package = "RNAmel")
  if (!nzchar(f)) stop("Demo contrasts not found in the installed package.", call. = FALSE)
  readRDS(f)
}

#' @rdname demo_data
#' @export
demo_wgcna <- function() {
  f <- system.file("extdata", "demo_wgcna.rds", package = "RNAmel")
  if (!nzchar(f)) stop("Demo WGCNA object not found in the installed package.", call. = FALSE)
  readRDS(f)
}
