test_that("parse_numeric converts plain numbers and gives NA for the rest, silently", {
  txt <- c("1", " 2.5 ", "-3e-2", ".5", "Inf", "abc", "", NA, "NA", "1,5")
  expect_silent(out <- parse_numeric(txt))
  expect_equal(out, c(1, 2.5, -0.03, 0.5, Inf, NA, NA, NA, NA, NA))
})

test_that("parse_numeric leaves numeric input untouched and reads factor labels", {
  x <- c(0.1 + 0.2, 1e-300, 123456789.123456789)
  expect_identical(parse_numeric(x), x)
  expect_identical(parse_numeric(factor(c("1", "x"))), c(1, NA))
})

test_that("collapse_counts_by_gene turns text cells into NA without a warning", {
  df <- data.frame(gene = c("A", "A", "B"), s1 = c("1", "2", "x"),
                   s2 = c(3, 4, 5), stringsAsFactors = FALSE)
  expect_no_warning(out <- collapse_counts_by_gene(df, "sum"))
  expect_equal(out$s2[out$gene == "A"], 7)
})
