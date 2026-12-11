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

checkPlatformCompatibility <- function(platform) {
  if (platform$os == "any" || platform$os == currentOperatingSystem()) {
    return(invisible(TRUE))
  }
  message <- sprintf(
    fmt = "Database platform '%s' requires %s but this process is running on %s.",
    platform$dbms,
    platform$os,
    currentOperatingSystem()
  )
  if (isLiveDatabaseTest() && platform$required) {
    panoptesError(message = message, class = "panoptes_incompatible_platform", dbms = platform$dbms)
  }
  testthat::skip(message)
}

#' Create a database test context
#'
#' The returned context is constructed only after configuration, platform,
#' compatibility, and environment validation succeeds. It does not connect to
#' the database eagerly. Key-file credentials must refer to an existing file
#' owned by the caller. Use [withDatabaseTestContext()] to supply raw key contents
#' and have Panoptes manage their lifetime.
#'
#' @param config A database test configuration.
#' @param dbms Optional DBMS selection. Defaults to `HADES_TEST_DBMS`.
#' @param legacyAliases Explicit normalized-to-legacy environment aliases.
#'
#' @return A `panoptes_database_test_context` object.
#' @export
createDatabaseTestContext <- function(
    config,
    dbms = NULL,
    legacyAliases = NULL) {
  buildDatabaseTestContext(config = config, dbms = dbms, legacyAliases = legacyAliases)
}

buildDatabaseTestContext <- function(config, dbms, legacyAliases, credentialScope = NULL) {
  config <- asDatabaseTestConfig(config)
  if (is.null(dbms)) {
    dbms <- getSelectedTestDbms(config)
  }
  if (is.null(dbms)) {
    panoptesError(
      message = "No database is selected. Set HADES_TEST_DBMS or supply `dbms`.",
      class = "panoptes_no_database_selected"
    )
  }
  platform <- getDatabasePlatformConfig(config = config, dbms = dbms)
  if (!platform$enabled) {
    panoptesError(
      message = sprintf(fmt = "Database platform '%s' is disabled: %s", platform$dbms, platform$reason),
      class = "panoptes_platform_disabled"
    )
  }
  checkPlatformCompatibility(platform)
  environment <- resolveDatabaseTestEnvironment(platform = platform, aliases = legacyAliases)
  validateDatabaseTestEnvironment(platform = platform, environment = environment)
  connectionDetails <- createPlatformConnectionDetails(
    platform = platform,
    environment = environment,
    credentialScope = credentialScope
  )
  state <- new.env(parent = emptyenv())
  state$connectionAttempted <- FALSE
  result <- list(
    dbms = platform$dbms,
    connectionDetails = connectionDetails,
    cdmDatabaseSchema = environment$values$HADES_CDM_SCHEMA,
    vocabularyDatabaseSchema = environment$values$HADES_VOCABULARY_SCHEMA,
    workDatabaseSchema = environment$values$HADES_WORK_SCHEMA,
    cdmVersion = environment$values$HADES_CDM_VERSION,
    tempEmulationSchema = if (platform$tempEmulationSchema) {
      environment$values$HADES_WORK_SCHEMA
    } else {
      NULL
    },
    objectPrefix = createUniqueDatabaseObjectName(
      prefix = "panoptes",
      maxLength = .panoptesDbmsMaxIdentifierLength[[platform$dbms]]
    ),
    platform = platform,
    .state = state
  )
  class(result) <- c("panoptes_database_test_context", "list")
  result
}

#' @export
print.panoptes_database_test_context <- function(x, ...) {
  cat("<panoptes_database_test_context>", "\n", sep = "")
  cat("  DBMS: ", x$dbms, "\n", sep = "")
  cat("  CDM schema: ", x$cdmDatabaseSchema, "\n", sep = "")
  cat("  vocabulary schema: ", x$vocabularyDatabaseSchema, "\n", sep = "")
  cat("  work schema: ", x$workDatabaseSchema, "\n", sep = "")
  cat("  CDM version: ", x$cdmVersion, "\n", sep = "")
  cat("  connection attempted: ", databaseTestConnectionAttempted(x), "\n", sep = "")
  cat("  connection details: <redacted>\n")
  invisible(x)
}

#' Verify that a database can be reached
#'
#' Opens and immediately closes a connection. The context records the attempt
#' before connecting, so CI can distinguish an exercised job from an early
#' return even when connection creation fails.
#'
#' @param context A Panoptes database test context.
#'
#' @return `TRUE`, invisibly, when connection and disconnection succeed.
#' @export
verifyDatabaseTestConnection <- function(context) {
  if (!inherits(x = context, what = "panoptes_database_test_context")) {
    stop("`context` must be a Panoptes database test context.", call. = FALSE)
  }
  connector <- getOption(x = "Panoptes.connect", default = DatabaseConnector::connect)
  disconnector <- getOption(x = "Panoptes.disconnect", default = DatabaseConnector::disconnect)
  context$.state$connectionAttempted <- TRUE
  connection <- tryCatch(
    expr = connector(context$connectionDetails),
    error = function(error) {
      panoptesError(
        message = sprintf(fmt = "Live connection attempt failed for %s.", context$dbms),
        class = "panoptes_connection_error",
        dbms = context$dbms
      )
    }
  )
  on.exit(
    expr = tryCatch(
      expr = disconnector(connection),
      error = function(error) {
        panoptesError(
          message = sprintf(fmt = "Failed to close the test connection for %s.", context$dbms),
          class = "panoptes_disconnection_error",
          dbms = context$dbms
        )
      }
    ),
    add = TRUE
  )
  invisible(TRUE)
}

#' Report whether live connection verification was attempted
#'
#' @param context A Panoptes database test context.
#'
#' @return A logical scalar.
#' @export
databaseTestConnectionAttempted <- function(context) {
  inherits(x = context, what = "panoptes_database_test_context") &&
    isTRUE(context$.state$connectionAttempted)
}

#' Require proof of a live connection attempt
#'
#' @param context A Panoptes database test context.
#'
#' @return `TRUE`, invisibly, or an error in required live CI.
#' @export
requireDatabaseTestConnectionAttempted <- function(context) {
  if (databaseTestConnectionAttempted(context)) {
    return(invisible(TRUE))
  }
  message <- sprintf(fmt = "No live connection was attempted for %s.", context$dbms)
  if (isLiveDatabaseTest() && isTRUE(context$platform$required)) {
    panoptesError(message = message, class = "panoptes_connection_not_attempted", dbms = context$dbms)
  }
  testthat::skip(message)
}

#' Evaluate code with a scoped database test context
#'
#' The expression can refer to `context`. Package-owned temporary credential
#' files are removed when the call exits, including after an error.
#' Caller-owned files are left in place. Use temporary credentials only within
#' the call. Pass `context$tempEmulationSchema` to the consuming API as needed.
#' Panoptes does not change R options. If the expression evaluates to a
#' function, that function is called with the context as its only argument.
#'
#' @param config A database test configuration.
#' @param code Code to evaluate, or a function accepting one context argument.
#' @param dbms Optional DBMS selection.
#' @param legacyAliases Explicit legacy environment aliases.
#' @param verify Whether to verify a live connection before evaluating `code`.
#'
#' @return The value produced by `code`.
#' @export
withDatabaseTestContext <- function(
    config,
    code,
    dbms = NULL,
    legacyAliases = NULL,
    verify = FALSE) {
  expression <- substitute(code)
  evaluationEnvironment <- new.env(parent = parent.frame())
  context <- buildDatabaseTestContext(
    config = config,
    dbms = dbms,
    legacyAliases = legacyAliases,
    credentialScope = environment()
  )
  evaluationEnvironment$context <- context
  if (isTRUE(verify)) {
    verifyDatabaseTestConnection(context)
  }
  result <- eval(expr = expression, envir = evaluationEnvironment)
  if (is.function(result)) {
    result(context)
  } else {
    result
  }
}
