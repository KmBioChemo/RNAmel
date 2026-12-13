# Run the examples exactly as they appear in the generated man/*.Rd files.
#   Rscript dev/run_rd_examples.R [--donttest]
args <- commandArgs(TRUE)
donttest <- "--donttest" %in% args
suppressMessages(pkgload::load_all(".", quiet = TRUE))
ns <- readLines("NAMESPACE"); exports <- sub("^export\\((.*)\\)$", "\\1", grep("^export\\(", ns, value = TRUE))
exports <- gsub('"', "", exports)
out_dir <- tempfile("rdex"); dir.create(out_dir)
rd <- list.files("man", pattern = "\\.Rd$", full.names = TRUE)
res <- data.frame(page = character(), secs = numeric(), status = character())
for (f in rd) {
  nm <- sub("\\.Rd$", "", basename(f))
  o <- file.path(out_dir, paste0(nm, ".R"))
  suppressWarnings(tools::Rd2ex(f, o, commentDonttest = !donttest))
  if (!file.exists(o)) next
  env <- new.env(parent = globalenv()); t0 <- Sys.time()
  st <- tryCatch({
    pdf(NULL)
    invisible(utils::capture.output(suppressWarnings(suppressMessages({
      for (e in parse(o)) { v <- withVisible(eval(e, env)); if (v$visible) print(v$value) } }))))
    "ok"
  }, error = function(e) paste("ERROR:", substr(gsub("\n", " ", conditionMessage(e)), 1, 200)),
     finally = try(dev.off(), silent = TRUE))
  res[nrow(res) + 1, ] <- list(nm, round(as.numeric(difftime(Sys.time(), t0, units = "secs")), 1), st)
}
print(res[res$status != "ok" | res$secs > 5, ], right = FALSE, row.names = FALSE)
cat(sprintf("\n%d pages with examples: %d ok, %d failed, total %.0f s\n",
            nrow(res), sum(res$status == "ok"), sum(res$status != "ok"), sum(res$secs)))
