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

getJdbcDriverFolder <- function() {
  configured <- Sys.getenv(x = "DATABASECONNECTOR_JAR_FOLDER", unset = "")
  if (nzchar(configured)) {
    return(configured)
  }
  file.path(path.expand("~"), ".jdbcDrivers")
}

normalizeSnowflakeConnectionString <- function(connectionString) {
  if (!nzchar(connectionString) ||
      grepl(pattern = "JDBC_QUERY_RESULT_FORMAT=JSON", x = connectionString, fixed = TRUE)) {
    return(connectionString)
  }
  separator <- if (grepl(pattern = "?", x = connectionString, fixed = TRUE)) {
    "&"
  } else {
    "?"
  }
  paste0(connectionString, separator, "JDBC_QUERY_RESULT_FORMAT=JSON")
}

prepareKeyFile <- function(value, credentialScope, writeKey = writeLines) {
  if (file.exists(value)) {
    return(normalizePath(path = value, winslash = "/"))
  }
  if (is.null(credentialScope)) {
    panoptesError(
      message = "Supply an existing key file or use withDatabaseTestContext() to scope key contents.",
      class = "panoptes_unscoped_key"
    )
  }
  path <- tempfile(pattern = "panoptes-key-", fileext = ".json")
  withr::defer(expr = unlink(x = path, force = TRUE), envir = credentialScope)
  if (!file.create(path, showWarnings = FALSE) ||
      (.Platform$OS.type != "windows" && !isTRUE(Sys.chmod(paths = path, mode = "0600")))) {
    panoptesError(
      message = "Failed to prepare a private temporary credential file.",
      class = "panoptes_key_file_error"
    )
  }
  writeKey(text = value, con = path, useBytes = TRUE)
  normalizePath(path = path, winslash = "/")
}

createPlatformConnectionDetails <- function(platform, environment, credentialScope) {
  values <- environment$values
  factory <- getOption(
    x = "Panoptes.connectionDetailsFactory",
    default = DatabaseConnector::createConnectionDetails
  )
  args <- list(
    dbms = platform$dbms,
    pathToDriver = getJdbcDriverFolder()
  )
  if (platform$connectionMode %in% c("local", "server")) {
    args$server <- values$HADES_DB_SERVER
  }
  if (platform$credentialMode == "password") {
    args$user <- values$HADES_DB_USER
    args$password <- utils::URLdecode(values$HADES_DB_PASSWORD)
  }
  if (platform$connectionMode == "connectionString") {
    connectionString <- values$HADES_DB_CONNECTION_STRING
    if (platform$dbms == "snowflake") {
      connectionString <- normalizeSnowflakeConnectionString(connectionString)
    }
    if (platform$credentialMode == "keyFile") {
      keyPath <- prepareKeyFile(value = values$HADES_DB_KEY_FILE, credentialScope = credentialScope)
      connectionString <- gsub(
        pattern = "<keyfile path>",
        replacement = keyPath,
        x = connectionString,
        fixed = TRUE
      )
      args$user <- ""
      args$password <- ""
    }
    args$connectionString <- connectionString
  }
  tryCatch(
    expr = do.call(what = factory, args = args),
    error = function(error) {
      panoptesError(
        message = sprintf(fmt = "Failed to construct connection details for %s.", platform$dbms),
        class = "panoptes_connection_details_error",
        dbms = platform$dbms
      )
    }
  )
}
