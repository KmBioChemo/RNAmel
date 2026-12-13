# Full R CMD check (examples incl. \donttest, vignette, tests) on the
# Bioconductor *devel* container, as the Bioconductor build system would run it.
#
#   docker run --rm -v "$PWD":/pkg -w /pkg bioconductor/bioconductor_docker:devel \
#     Rscript dev/rcmdcheck.R
#
# Writes rcmdcheck-report.txt (summary + the check log) and keeps RNAmel.Rcheck/.
# Not part of the built package (dev/ is in .Rbuildignore).
options(repos = BiocManager::repositories(), Ncpus = max(1L, parallel::detectCores()))
cat("R", as.character(getRversion()), "| Bioconductor", as.character(BiocManager::version()), "\n")
system2("git", c("config", "--global", "--add", "safe.directory", normalizePath(".")))

message("== installing every dependency, Suggests included ==")
if (!requireNamespace("remotes", quietly = TRUE)) install.packages("remotes")
inst <- tryCatch(remotes::install_deps(".", dependencies = TRUE, upgrade = "never"),
                 error = function(e) { message("install_deps: ", conditionMessage(e)); NULL })
BiocManager::install(c("knitr", "rmarkdown", "testthat"), ask = FALSE, update = FALSE)
desc <- read.dcf("DESCRIPTION", c("Depends", "Imports", "Suggests"))
want <- unique(trimws(sub("\\(.*$", "", unlist(strsplit(gsub("\n", " ", desc), ",")))))
want <- setdiff(want[nzchar(want)], c("R", "NA"))
missing_pkgs <- want[!vapply(want, requireNamespace, NA, quietly = TRUE)]
cat("Missing dependencies:", if (length(missing_pkgs)) paste(missing_pkgs, collapse = ", ") else "none", "\n")

# For every dependency that is still missing, say why (not in the repositories
# at all, or present but failing to install) and retry once, keeping the error.
diag <- character()
if (length(missing_pkgs)) {
  ap <- rownames(available.packages())
  for (p in missing_pkgs) {
    msgs <- character()
    withCallingHandlers(
      tryCatch(BiocManager::install(p, ask = FALSE, update = FALSE, force = TRUE),
               error = function(e) msgs <<- c(msgs, paste("ERROR:", conditionMessage(e)))),
      warning = function(w) { msgs <<- c(msgs, paste("WARNING:", conditionMessage(w))); invokeRestart("muffleWarning") })
    ok <- requireNamespace(p, quietly = TRUE)
    diag <- c(diag, sprintf("%s: in repositories = %s, installed after retry = %s", p, p %in% ap, ok),
              paste("   ", utils::head(msgs, 6)))
  }
  cat(diag, sep = "\n")
  missing_pkgs <- missing_pkgs[!vapply(missing_pkgs, requireNamespace, NA, quietly = TRUE)]
}

# Run every example on its own first, so that one failure does not hide the
# next ones (R CMD check stops at the first failing example).
BiocManager::install("pkgload", ask = FALSE, update = FALSE)
message("== every example, one by one ==")
ex_out <- system2("Rscript", c("dev/run_rd_examples.R", "--donttest"), stdout = TRUE, stderr = TRUE)
cat(ex_out, sep = "\n")

message("== building (with the vignette) ==")
status <- system2("R", c("CMD", "build", "."))
tarball <- list.files(".", pattern = "^RNAmel_.*\\.tar\\.gz$")
stopifnot(status == 0L, length(tarball) == 1L)
cat(sprintf("tarball: %s (%.2f MB)\n", tarball, file.size(tarball) / 1e6))

message("== R CMD check ==")
# As on the Bioconductor build machines: a Suggests that is momentarily
# unavailable on devel must not stop the check (the package has to cope).
Sys.setenv("_R_CHECK_FORCE_SUGGESTS_" = "false", "_R_CHECK_TESTS_NLINES_" = "60")
t0 <- Sys.time()
st <- system2("R", c("CMD", "check", "--no-manual", "--timings", "--run-donttest", tarball))
cat(sprintf("R CMD check exit status %s after %.1f min\n", st,
            as.numeric(difftime(Sys.time(), t0, units = "mins"))))

chk <- "RNAmel.Rcheck"
log <- if (file.exists(file.path(chk, "00check.log"))) readLines(file.path(chk, "00check.log")) else "(no 00check.log)"
out <- c(sprintf("R %s | Bioconductor %s | missing dependencies: %s", getRversion(),
                 BiocManager::version(), if (length(missing_pkgs)) paste(missing_pkgs, collapse = ", ") else "none"),
         if (length(diag)) c("", "---- dependencies that could not be installed ----", diag),
         "", "---- every example run one by one (failures and slow ones) ----",
         utils::tail(ex_out[nzchar(ex_out)], 40), "", log)
for (f in c("tests/testthat.Rout.fail", "tests/testthat.Rout")) {
  p <- file.path(chk, f)
  if (file.exists(p)) { out <- c(out, "", paste("----", f, "(tail) ----"), tail(readLines(p), 60)); break }
}
tm <- file.path(chk, "RNAmel-Ex.timings")
if (file.exists(tm)) {
  x <- tryCatch(read.table(tm, header = TRUE, sep = "\t", stringsAsFactors = FALSE), error = function(e) NULL)
  if (!is.null(x)) { x <- x[order(-x$elapsed), ]; out <- c(out, "", "---- slowest examples ----",
                                                           capture.output(print(utils::head(x, 8), row.names = FALSE))) }
}
writeLines(out, "rcmdcheck-report.txt")
cat(tail(log, 12), sep = "\n")
