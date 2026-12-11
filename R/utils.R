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

.panoptesDbmsAliases <- c(
  "postgres" = "postgresql",
  "postgresql" = "postgresql",
  "sqlserver" = "sql server",
  "sql server" = "sql server",
  "sql_server" = "sql server",
  "mssql" = "sql server",
  "oracle" = "oracle",
  "redshift" = "redshift",
  "spark" = "spark",
  "bigquery" = "bigquery",
  "big query" = "bigquery",
  "big_query" = "bigquery",
  "snowflake" = "snowflake",
  "iris" = "iris",
  "sqlite" = "sqlite",
  "duckdb" = "duckdb",
  "duck db" = "duckdb",
  "duck_db" = "duckdb"
)

.panoptesSupportedDbms <- unique(unname(.panoptesDbmsAliases))

canonicalizeDbms <- function(dbms, allowUnknown = FALSE) {
  if (!is.character(dbms) || length(dbms) != 1L || is.na(dbms)) {
    stop("`dbms` must be one non-missing character value.", call. = FALSE)
  }
  value <- tolower(trimws(dbms))
  canonical <- unname(.panoptesDbmsAliases[value])
  if (length(canonical) == 0L || is.na(canonical)) {
    if (allowUnknown) {
      return(value)
    }
    stop(sprintf(fmt = "Unsupported DBMS '%s'.", value), call. = FALSE)
  }
  canonical
}

isScalarCharacter <- function(x, allowEmpty = FALSE) {
  is.character(x) && length(x) == 1L && !is.na(x) &&
    (allowEmpty || nzchar(trimws(x)))
}

isScalarLogical <- function(x) {
  is.logical(x) && length(x) == 1L && !is.na(x)
}

isTruthy <- function(value) {
  tolower(trimws(value)) %in% c("1", "true", "yes", "on")
}

panoptesError <- function(message, class = "panoptes_error", ...) {
  condition <- structure(
    .Data = c(list(message = message, call = NULL), list(...)),
    class = c(class, "error", "condition")
  )
  stop(condition)
}

findPackageRoot <- function(start, package = NULL) {
  start <- normalizePath(path = start, winslash = "/", mustWork = FALSE)
  repeat {
    description <- file.path(start, "DESCRIPTION")
    if (file.exists(description)) {
      fields <- tryCatch(expr = read.dcf(description), error = function(e) NULL)
      foundPackage <- if (is.null(fields)) {
        ""
      } else {
        unname(fields[1L, "Package"])
      }
      if (is.null(package) || identical(x = foundPackage, y = package)) {
        return(start)
      }
    }
    parent <- dirname(start)
    if (identical(x = parent, y = start)) {
      return(NULL)
    }
    start <- parent
  }
}

currentOperatingSystem <- function() {
  if (.Platform$OS.type == "windows") {
    "windows"
  } else if (identical(x = Sys.info()[["sysname"]], y = "Darwin")) {
    "macos"
  } else {
    "linux"
  }
}
