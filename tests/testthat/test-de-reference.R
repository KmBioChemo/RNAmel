# Ground truth for the differential-expression wrapper: the numbers returned by
# run_deseq2() must be exactly those of the equivalent hand-written DESeq2
# analysis, so that RNAmel adds no statistics of its own.

test_that("run_deseq2() reproduces a direct DESeq2 analysis of the airway data", {
  skip_if_not_installed("DESeq2")
  d <- demo_data("airway")
  counts <- d$counts[1:1500, ]
  ours <- run_deseq2(counts, d$metadata, design = ~ cell + condition,
                     contrast = c("condition", "Dex", "Control"),
                     shrink = FALSE, min_count = 10, alpha = 0.05)

  # The same analysis written out step by step with DESeq2 only.
  meta <- as.data.frame(d$metadata)
  rownames(meta) <- meta[[1]]
  meta <- meta[colnames(counts), -1, drop = FALSE]
  meta$cell <- factor(meta$cell)
  meta$condition <- factor(meta$condition)
  dds <- DESeq2::DESeqDataSetFromMatrix(counts, colData = meta,
                                        design = ~ cell + condition)
  dds <- dds[rowSums(DESeq2::counts(dds)) >= 10, ]
  dds <- DESeq2::DESeq(dds, quiet = TRUE)
  ref <- as.data.frame(DESeq2::results(
    dds, contrast = c("condition", "Dex", "Control"), alpha = 0.05))

  expect_identical(ours$gene, rownames(ref))
  for (col in c("baseMean", "log2FoldChange", "lfcSE", "stat", "pvalue", "padj")) {
    expect_equal(ours[[col]], ref[[col]], tolerance = 1e-10, info = col)
  }
})

test_that("run_deseq2() keeps the Wald test unshrunken when shrinkage is on", {
  skip_if_not_installed("DESeq2")
  d <- demo_data("airway")
  counts <- d$counts[1:800, ]
  raw <- run_deseq2(counts, d$metadata, design = ~ cell + condition,
                    contrast = c("condition", "Dex", "Control"), shrink = FALSE)
  shr <- run_deseq2(counts, d$metadata, design = ~ cell + condition,
                    contrast = c("condition", "Dex", "Control"),
                    shrink = TRUE, shrink_type = "normal")
  # Inference never changes; only the effect size is shrunken.
  expect_equal(shr$pvalue, raw$pvalue)
  expect_equal(shr$padj, raw$padj)
  expect_equal(shr$stat, raw$stat)
})
