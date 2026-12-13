# ggplot2 >= 4 objects are S7; check them with the package's own predicate
# rather than with an S3 class test.
expect_ggplot <- function(object) {
  is_gg <- if (exists("is_ggplot", envir = asNamespace("ggplot2"))) {
    ggplot2::is_ggplot
  } else {
    ggplot2::is.ggplot
  }
  testthat::expect_true(is_gg(object))
}
