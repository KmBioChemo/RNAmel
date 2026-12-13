# Precomputed example results used by demo_de() and demo_contrasts().
# Run from the package root:  Rscript dev/make_demo_results.R
# Keeps the examples in the help pages fast (no DESeq2 fit per example).
suppressMessages(pkgload::load_all(".", quiet = TRUE))

## 1) airway: dexamethasone vs control (full DESeq2 fit, apeglm shrinkage) -----
d   <- demo_data("airway")
res <- run_deseq2(d$counts, d$metadata, design = ~ cell + condition,
                  contrast = c("condition", "Dex", "Control"))
keep <- which(!is.na(res$padj) & res$padj < 0.05 & abs(res$log2FoldChange) >= 1)
top  <- order(res$baseMean, decreasing = TRUE)[seq_len(2500)]
res  <- res[sort(unique(c(keep, top))), , drop = FALSE]
rownames(res) <- NULL
con <- gzfile("inst/extdata/demo_airway_de.csv.gz", "w", compression = 9)
write.csv(res, con, row.names = FALSE); close(con)
cat("demo_airway_de:", nrow(res), "genes,", sum(res$padj < 0.05, na.rm = TRUE), "significant\n")

## 2) TCGA: three cancer types, all pairwise contrasts, one shared gene set ----
tc  <- demo_data("tcga")
sel <- tc$metadata$cancer_type %in% c("BRCA", "LUAD", "KIRC")
cn  <- tc$counts[, tc$metadata$sample[sel], drop = FALSE]
mt  <- tc$metadata[sel, , drop = FALSE]
mt$cancer_type <- factor(mt$cancer_type, levels = c("BRCA", "LUAD", "KIRC"))
ct  <- run_deseq2_all_pairs(cn, mt, design = ~ cancer_type, shrink = TRUE,
                            shrink_type = "normal")
sig  <- unique(unlist(lapply(ct, function(x) x$gene[which(x$padj < 1e-10)])))
base <- Reduce(`+`, lapply(ct, function(x) x$baseMean[match(ct[[1]]$gene, x$gene)]))
pool <- unique(c(head(sig, 1000), ct[[1]]$gene[order(base, decreasing = TRUE)]))
genes <- head(pool, 2500)
ct <- lapply(ct, function(x) { y <- x[match(genes, x$gene), , drop = FALSE]
                               y <- y[!is.na(y$gene), , drop = FALSE]
                               rownames(y) <- NULL; y })
saveRDS(ct, "inst/extdata/demo_contrasts.rds", compress = "xz")
cat("demo_contrasts:", paste(names(ct), collapse = " | "), "\n")

## 3) WGCNA on the TCGA demo (400 most variable genes, 120 tumours) ------------
nc  <- normalize_counts(tc$counts, tc$metadata, method = "log2cpm")
datExpr <- wgcna_datexpr(nc, n_genes = 400)
sft <- wgcna_pick_power(datExpr, powers = 1:20)
wg  <- run_wgcna(datExpr, power = sft$suggested, min_module_size = 20)
saveRDS(list(wg = wg, sft = sft, metadata = tc$metadata),
        "inst/extdata/demo_wgcna.rds", compress = "xz")
cat("demo_wgcna: power", sft$suggested, "| modules:",
    paste(names(table(wg$modules)), table(wg$modules), collapse = ", "), "\n")
