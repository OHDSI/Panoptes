# Copyright 2026 Observational Health Data Sciences and Informatics
#
# This file is part of Panoptes.
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     https://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

getDatabaseWorkflowMatrix <- function(config) {
  platforms <- getConfiguredDatabasePlatforms(config = config, enabled = TRUE)
  platforms <- Filter(
    f = function(x) !identical(x = x$connectionMode, y = "local"),
    x = platforms
  )
  if (!length(platforms)) {
    return(data.frame(
      dbms = character(),
      runner = character(),
      environment = character(),
      stringsAsFactors = FALSE
    ))
  }
  data.frame(
    dbms = vapply(X = platforms, FUN = `[[`, FUN.VALUE = character(1), "dbms"),
    runner = vapply(X = platforms, FUN = `[[`, FUN.VALUE = character(1), "runner"),
    environment = vapply(X = platforms, FUN = `[[`, FUN.VALUE = character(1), "githubEnvironment"),
    stringsAsFactors = FALSE,
    check.names = FALSE
  )
}

extractWorkflowMatrix <- function(workflow) {
  if (!is.list(workflow$jobs)) {
    stop("Workflow must contain a `jobs` mapping.", call. = FALSE)
  }
  includes <- list()
  for (job in workflow$jobs) {
    include <- job$strategy$matrix$include
    if (is.list(include)) {
      includes <- c(includes, include)
    }
  }
  Filter(f = function(x) is.list(x) && !is.null(x$dbms), x = includes)
}

#' Validate a static CI matrix against a declaration
#'
#' @param config A database test configuration.
#' @param workflow Path to a GitHub Actions YAML workflow or an already parsed
#'   workflow mapping.
#'
#' @return `TRUE`, invisibly, or a `panoptes_workflow_drift` error.
#' @export
validateDatabaseTestWorkflow <- function(config, workflow) {
  config <- asDatabaseTestConfig(config)
  if (is.character(workflow) && length(workflow) == 1L) {
    if (!file.exists(workflow)) {
      stop(sprintf(fmt = "Workflow not found at '%s'.", workflow), call. = FALSE)
    }
    workflow <- yaml::read_yaml(workflow)
  }
  if (!is.list(workflow)) {
    stop("`workflow` must be a path or parsed YAML mapping.", call. = FALSE)
  }
  expected <- getDatabaseWorkflowMatrix(config)
  include <- extractWorkflowMatrix(workflow)
  observed <- if (length(include)) {
    data.frame(
      dbms = vapply(X = include, FUN = function(x) canonicalizeDbms(x$dbms), FUN.VALUE = character(1)),
      runner = vapply(X = include, FUN = function(x) {
        if (is.null(x$runner)) {
          ""
        } else {
          as.character(x$runner)
        }
      }, FUN.VALUE = character(1)),
      environment = vapply(X = include, FUN = function(x) {
        if (is.null(x$environment)) {
          ""
        } else {
          as.character(x$environment)
        }
      }, FUN.VALUE = character(1)),
      stringsAsFactors = FALSE
    )
  } else {
    data.frame(dbms = character(), runner = character(), environment = character())
  }
  expected <- expected[order(expected$dbms), c("dbms", "runner", "environment"), drop = FALSE]
  observed <- observed[order(observed$dbms), , drop = FALSE]
  rownames(expected) <- NULL
  rownames(observed) <- NULL
  if (!identical(x = expected, y = observed)) {
    missing <- setdiff(x = expected$dbms, y = observed$dbms)
    extra <- setdiff(x = observed$dbms, y = expected$dbms)
    mismatched <- intersect(x = expected$dbms, y = observed$dbms)
    mismatched <- mismatched[vapply(X = mismatched, FUN = function(dbms) {
      !identical(
        x = expected[expected$dbms == dbms, c("runner", "environment"), drop = FALSE],
        y = observed[observed$dbms == dbms, c("runner", "environment"), drop = FALSE]
      )
    }, FUN.VALUE = logical(1))]
    details <- c(
      if (length(missing)) {
        paste0("missing: ", paste(missing, collapse = ", "))
      },
      if (length(extra)) {
        paste0("extra: ", paste(extra, collapse = ", "))
      },
      if (length(mismatched)) {
        paste0("runner/environment mismatch: ", paste(mismatched, collapse = ", "))
      }
    )
    panoptesError(
      message = paste0(
        "Database workflow matrix does not match the declaration (",
        paste(details, collapse = "; "),
        ")."
      ),
      class = "panoptes_workflow_drift",
      missing = missing,
      extra = extra,
      mismatched = mismatched
    )
  }
  invisible(TRUE)
}
