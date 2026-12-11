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

#' Detect explicit live-database test mode
#'
#' @param value Value to interpret, normally `HADES_DATABASE_TEST`.
#'
#' @return A logical scalar.
#' @export
isLiveDatabaseTest <- function(
    value = Sys.getenv(x = "HADES_DATABASE_TEST", unset = "false")) {
  isTruthy(value)
}

#' Skip unless a live database is selected
#'
#' @param config A database test configuration.
#'
#' @return `TRUE`, invisibly, or a testthat skip.
#' @export
skipIfNoLiveDatabase <- function(config) {
  if (is.null(getSelectedTestDbms(config))) {
    testthat::skip("Set HADES_TEST_DBMS to run live database platform tests.")
  }
  invisible(TRUE)
}

#' Skip ordinary tests during focused live-database execution
#'
#' @return `TRUE`, invisibly, or a testthat skip.
#' @export
skipIfLiveDatabaseTest <- function() {
  if (isLiveDatabaseTest()) {
    testthat::skip("Skipping non-database tests in live database mode.")
  }
  invisible(TRUE)
}
