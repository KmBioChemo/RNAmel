# Bioconductor new-package checks, run on the Bioconductor *devel* container.
#
#   docker run --rm -v "$PWD":/pkg -w /pkg bioconductor/bioconductor_docker:devel \
#     Rscript dev/bioccheck.R
#
# Writes bioccheck-report.txt (BiocCheckGitClone + BiocCheck, new-package mode).
# Not part of the built package (dev/ is in .Rbuildignore).
options(repos = BiocManager::repositories(), Ncpus = max(1L, parallel::detectCores()))
cat("R", as.character(getRversion()), "| Bioconductor", as.character(BiocManager::version()), "\n")

system2("git", c("config", "--global", "--add", "safe.directory", normalizePath(".")))

# Only what building the package and its vignette needs (Depends + Imports and the
# vignette toolchain). The optional Suggests (WGCNA, clusterProfiler, org.*.eg.db...)
# are skipped here: BiocCheck does not load them. A full R CMD check needs them.
message("== installing dependencies (Depends + Imports + vignette tools) ==")
if (!requireNamespace("remotes", quietly = TRUE)) install.packages("remotes")
remotes::install_deps(".", dependencies = c("Depends", "Imports"), upgrade = "never")
BiocManager::install(c("BiocCheck", "BiocStyle", "knitr", "rmarkdown", "testthat"),
                     ask = FALSE, update = FALSE)

message("== building the source tarball ==")
status <- system2("R", c("CMD", "build", "--no-manual", "."))
tarball <- list.files(".", pattern = "^RNAmel_.*\\.tar\\.gz$")
stopifnot(status == 0L, length(tarball) == 1L)
cat(sprintf("tarball: %s (%.2f MB)\n", tarball, file.size(tarball) / 1e6))

report <- "bioccheck-report.txt"
con <- file(report, open = "wt")
sink(con, type = "output", split = TRUE)
sink(con, type = "message")
res_git <- tryCatch(BiocCheck::BiocCheckGitClone("."), error = function(e) e)
res     <- tryCatch(do.call(BiocCheck::BiocCheck, list(tarball, "new-package" = TRUE)),
                    error = function(e) e)
sink(type = "message"); sink(); close(con)

count <- function(x, what) if (inherits(x, "error")) NA else length(x[[what]])
cat(sprintf("\nBiocCheckGitClone: %s errors, %s warnings, %s notes\n",
            count(res_git, "error"), count(res_git, "warning"), count(res_git, "note")))
cat(sprintf("BiocCheck (new-package): %s errors, %s warnings, %s notes\n",
            count(res, "error"), count(res, "warning"), count(res, "note")))
