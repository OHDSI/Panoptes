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

.panoptesDbmsMaxIdentifierLength <- c(
  "oracle" = 30L,
  "postgresql" = 63L,
  "redshift" = 127L,
  "sql server" = 128L,
  "spark" = 128L,
  "bigquery" = 300L,
  "snowflake" = 255L,
  "iris" = 200L,
  "sqlite" = 255L,
  "duckdb" = 255L
)

#' Create a collision-resistant database object name
#'
#' @param prefix Human-readable prefix. Invalid characters are converted to
#'   underscores and a leading letter is enforced.
#' @param maxLength Maximum identifier length. When omitted, a conservative
#'   63-character limit is used.
#'
#' @return A lower-case database identifier.
#' @export
createUniqueDatabaseObjectName <- function(prefix, maxLength = NULL) {
  if (!isScalarCharacter(prefix)) {
    stop("`prefix` must be one non-empty character value.", call. = FALSE)
  }
  if (is.null(maxLength)) {
    maxLength <- 63L
  }
  if (!is.numeric(maxLength) || length(maxLength) != 1L || is.na(maxLength) || maxLength < 16) {
    stop("`maxLength` must be one number of at least 16.", call. = FALSE)
  }
  prefix <- tolower(gsub(pattern = "[^A-Za-z0-9_]", replacement = "_", x = prefix))
  prefix <- gsub(pattern = "_+", replacement = "_", x = prefix)
  if (!grepl(pattern = "^[a-z]", x = prefix)) {
    prefix <- paste0("x_", prefix)
  }
  suffix <- paste0(
    format(x = Sys.time(), "%Y%m%d%H%M%S"),
    "_",
    Sys.getpid(),
    "_",
    sprintf(fmt = "%06d", sample.int(n = 999999L, size = 1L))
  )
  available <- as.integer(maxLength) - nchar(suffix) - 1L
  paste0(substr(x = prefix, start = 1L, stop = available), "_", suffix)
}
