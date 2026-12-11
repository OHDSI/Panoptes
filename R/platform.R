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

#' Resolve the selected database platform
#'
#' @param config A database test configuration.
#' @param value Selection value, normally `HADES_TEST_DBMS`.
#'
#' @return A canonical DBMS name, or `NULL` when no DBMS is selected.
#' @export
getSelectedTestDbms <- function(
    config,
    value = Sys.getenv(x = "HADES_TEST_DBMS", unset = "")) {
  config <- asDatabaseTestConfig(config)
  if (!isScalarCharacter(x = value, allowEmpty = TRUE)) {
    stop("The DBMS selection must be one character value.", call. = FALSE)
  }
  if (!nzchar(trimws(value))) {
    return(NULL)
  }
  dbms <- canonicalizeDbms(value)
  platform <- getDatabasePlatformConfig(config = config, dbms = dbms)
  if (!platform$enabled) {
    panoptesError(
      message = sprintf(fmt = "Database platform '%s' is disabled: %s", dbms, platform$reason),
      class = "panoptes_platform_disabled",
      dbms = dbms
    )
  }
  dbms
}

#' Get one database platform declaration
#'
#' @param config A database test configuration.
#' @param dbms DBMS name or alias. Defaults to the selected DBMS.
#'
#' @return A platform mapping, or `NULL` when no DBMS is selected.
#' @export
getDatabasePlatformConfig <- function(
    config,
    dbms = Sys.getenv(x = "HADES_TEST_DBMS", unset = "")) {
  config <- asDatabaseTestConfig(config)
  if (is.null(dbms) || (is.character(dbms) && length(dbms) == 1L && !nzchar(trimws(dbms)))) {
    return(NULL)
  }
  canonical <- canonicalizeDbms(dbms)
  matches <- vapply(
    X = config$platforms,
    FUN = function(x) identical(x = x$dbms, y = canonical),
    FUN.VALUE = logical(1)
  )
  if (!any(matches)) {
    panoptesError(
      message = sprintf(fmt = "Database platform '%s' is not declared by %s.", canonical, config$package),
      class = "panoptes_platform_not_declared",
      dbms = canonical
    )
  }
  config$platforms[[which(matches)[1L]]]
}
