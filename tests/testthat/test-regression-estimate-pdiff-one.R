.esciCaptionFunctions <- function() {
  ns <- asNamespace("jaspEsci")
  scope <- new.env(parent = ns)
  scope$gettext <- function(message, ...) {
    if (identical(message, "Cases with the outcome")) paste0("LOC_", message) else gettext(message, ...)
  }
  scope$createJaspTable <- function(title) {
    out <- new.env(parent = emptyenv())
    out$title <- title
    out$columns <- list()
    out$dependOn <- function(...) NULL
    out$addColumnInfo <- function(name, title, ...) out$columns[[name]] <- list(title = title, ...)
    out$setExpectedSize <- function(size) out$expectedSize <- size
    out
  }
  functions <- c("jasp_poverview_prep", "jasp_meta_raw_data_prep")
  result <- stats::setNames(lapply(functions, function(name) {
    fun <- get(name, envir = ns)
    environment(fun) <- scope
    fun
  }), functions)
  list2env(result, envir = scope)
  result
}

test_that("proportion overviews distinguish outcome counts while preserving schema and expected sizes", {
  functions <- .esciCaptionFunctions()
  for (groups in c(1, 2)) for (raw in c(FALSE, TRUE)) {
    for (details in c(FALSE, TRUE)) for (ready in c(FALSE, TRUE)) {
      options <- list(switch = if (raw) "from_raw" else "from_counts", conf_level = 0.95,
                      show_details = details, outcome_variable = c("utfallA", "utfallB"),
                      grouping_variable = "grupp")
      before <- options
      result <- new.env(parent = emptyenv())
      functions$jasp_poverview_prep(result, options, ready, levels = groups)
      table <- result$overviewTable
      expect_identical(table$columns$cases$title, "LOC_Cases with the outcome")
      expect_identical(table$columns$cases$type, "integer")
      expect_identical(table$expectedSize, if (!ready) NULL else if (raw) 4 else 2)
      expect_identical(options, before)
    }
  }
})

