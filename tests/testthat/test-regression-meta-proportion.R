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

test_that("proportion meta-analysis details label outcome counts without changing total-N metadata", {
  functions <- .esciCaptionFunctions()
  for (details in c(FALSE, TRUE)) for (ready in c(FALSE, TRUE)) {
    options <- list(switch = "from_counts", conf_level = 0.95, show_details = details,
                    moderator = "", random_effects = "fixed_effects")
    before <- options
    result <- new.env(parent = emptyenv())
    functions$jasp_meta_raw_data_prep(result, options, ready, effect_size = "proportion")
    table <- result$meta_raw_dataTable
    if (details) {
      expect_identical(table$columns$cases$title, "LOC_Cases with the outcome")
      expect_identical(table$columns$cases$type, "integer")
      expect_identical(table$columns$N$type, "integer")
    } else expect_null(table$columns$cases)
    expect_identical(options, before)
  }
})

