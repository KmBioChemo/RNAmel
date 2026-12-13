EX = {
 "read_counts": {"return": None, "code": '''
f <- system.file("extdata", "demo_airway_counts.csv", package = "RNAmel")
counts <- read_counts(f)
dim(counts)
counts[1:3, 1:4]
'''},
 "read_metadata": {"return": None, "code": '''
cf <- system.file("extdata", "demo_airway_counts.csv", package = "RNAmel")
mf <- system.file("extdata", "demo_airway_metadata.csv", package = "RNAmel")
counts <- read_counts(cf)
read_metadata(mf, counts_samples = colnames(counts))
'''},
 "read_de_results": {"return": None, "code": '''
f <- tempfile(fileext = ".csv")
utils::write.csv(demo_de(), f, row.names = FALSE)
head(read_de_results(f), 3)
'''},
 "validate_counts": {"return": None, "code": '''
d <- demo_data("airway")
validate_counts(d$counts)
'''},
 "validate_metadata": {"return": None, "code": '''
d <- demo_data("airway")
validate_metadata(d$metadata, counts_samples = colnames(d$counts))
'''},
 "validate_de_results": {"return": None, "code": '''
validate_de_results(demo_de())
'''},
 "normalize_counts": {"return": None, "code": '''
d <- demo_data("airway")
nc <- normalize_counts(d$counts[1:2000, ], d$metadata, method = "log2cpm")
dim(nc)
'''},
 "run_deseq2_all_pairs": {"return": None, "code": '''
d <- demo_data("airway")
res <- run_deseq2_all_pairs(d$counts[1:1500, ], d$metadata,
                            design = ~ condition, shrink = FALSE)
names(res)
head(res[[1]], 3)
'''},
 "compute_pca": {"return": None, "code": '''
d <- demo_data("airway")
nc <- normalize_counts(d$counts, d$metadata, method = "log2cpm")
pc <- compute_pca(nc, n_top = 500)
names(pc)
'''},
 "compute_umap": {"return": None, "code": '''
d <- demo_data("airway")
nc <- normalize_counts(d$counts, d$metadata, method = "log2cpm")
um <- compute_umap(nc, n_top = 500, n_neighbors = 4)
um$scores
'''},
 "rank_genes": {"return": None, "code": '''
ranks <- rank_genes(demo_de(), by = "stat")
head(ranks)
'''},
 "run_gsea": {"return": None, "code": '''
de <- demo_de()
ranks <- rank_genes(de, by = "stat")
sets <- list(TOP_UP = names(ranks)[1:80],
             TOP_DOWN = names(ranks)[(length(ranks) - 79):length(ranks)],
             MIDDLE = names(ranks)[1400:1480])
run_gsea(de, sets, rank_by = "stat", min_size = 10, eps = 1e-3)
'''},
 "run_ora": {"return": None, "code": '''
\\donttest{
de <- demo_de()
up <- de$gene[which(de$padj < 0.05 & de$log2FoldChange > 1)]
ora <- run_ora(up, organism = "human", db = "GO", ont = "BP", universe = de$gene)
head(ora)
}
'''},
 "run_gsva": {"return": None, "code": '''
d <- demo_data("airway")
nc <- normalize_counts(d$counts, d$metadata, method = "log2cpm")
sets <- list(set_a = rownames(nc)[1:60], set_b = rownames(nc)[100:170])
scores <- run_gsva(nc, sets, method = "ssgsea", min_size = 10)
dim(scores)
'''},
 "run_activity": {"return": None, "code": '''
net <- get_tf_network("human")
de <- demo_de()
act <- run_activity(de[order(de$padj)[1:1000], ], net, method = "ulm")
head(act)
'''},
 "get_tf_network": {"return": None, "code": '''
net <- get_tf_network("human")
head(net)
'''},
 "get_pathway_network": {"return": None, "code": '''
net <- get_pathway_network("human", top = 100)
head(net)
'''},
 "get_gene_sets": {"return": None, "code": '''
\\donttest{
hallmark <- get_gene_sets("human", "H")
length(hallmark)
}
'''},
 "contrast_sig_genes": {"return": None, "code": '''
con <- demo_contrasts()
head(contrast_sig_genes(con[[1]], padj_thr = 0.05, lfc_thr = 1, direction = "up"))
'''},
 "contrast_sig_sets": {"return": None, "code": '''
sets <- contrast_sig_sets(demo_contrasts(), padj_thr = 0.05, lfc_thr = 1,
                          direction = "either")
lengths(sets)
'''},
 "contrast_lfc_matrix": {"return": None, "code": '''
con <- demo_contrasts()
contrast_lfc_matrix(con, genes = head(con[[1]]$gene, 6))
'''},
 "contrast_direction_table": {"return": None, "code": '''
contrast_direction_table(demo_contrasts(), padj_thr = 0.05, lfc_thr = 1)
'''},
 "contrast_store_upsert": {"return": None, "code": '''
store <- contrast_store_upsert(list(), "Dex vs Control", demo_de(),
                               params = list(padj = 0.05, lfc = 1))
names(store)
'''},
 "linked_volcano_df": {"return": None, "code": '''
head(linked_volcano_df(demo_de(), padj_thr = 0.05, lfc_thr = 1))
'''},
}
