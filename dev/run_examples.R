# Run every example under dev/examples/_tmp (or the names given) with the package loaded.
#   Rscript dev/run_examples.R [--donttest] [name ...]
# \dontrun{} blocks are skipped; \donttest{} blocks run only with --donttest.
args <- commandArgs(TRUE)
run_donttest <- "--donttest" %in% args
names_req <- setdiff(args, "--donttest")
suppressMessages(pkgload::load_all(".", quiet = TRUE))
files <- list.files("dev/examples/_tmp", pattern = "\\.R$", full.names = TRUE)
if (length(names_req)) files <- files[sub("\\.R$", "", basename(files)) %in% names_req]
strip <- function(txt) {
  txt <- gsub("\\\\dontrun\\{", "if (FALSE) {", txt)
  txt <- gsub("\\\\donttest\\{", if (run_donttest) "if (TRUE) {" else "if (FALSE) {", txt)
  txt
}
res <- data.frame(name = character(), secs = numeric(), status = character(), stringsAsFactors = FALSE)
for (f in files) {
  nm <- sub("\\.R$", "", basename(f))
  code <- strip(paste(readLines(f, warn = FALSE), collapse = "\n"))
  env <- new.env(parent = globalenv())
  t0 <- Sys.time()
  st <- tryCatch({
    pdf(NULL)
    exprs <- parse(text = code)
    invisible(utils::capture.output(suppressWarnings(suppressMessages(
      for (e in exprs) { v <- withVisible(eval(e, env)); if (v$visible) print(v$value) }))))
    "ok"
  }, error = function(e) paste("ERROR:", substr(gsub("\n", " ", conditionMessage(e)), 1, 200)),
     finally = try(dev.off(), silent = TRUE))
  res[nrow(res) + 1, ] <- list(nm, as.numeric(difftime(Sys.time(), t0, units = "secs")), st)
}
res$secs <- round(res$secs, 1)
print(res, right = FALSE, row.names = FALSE)
cat(sprintf("\n%d ok, %d failed, total %.0f s\n", sum(res$status == "ok"), sum(res$status != "ok"), sum(res$secs)))
