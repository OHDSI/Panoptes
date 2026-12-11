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

test_that("context creation validates then calls the adapter", {
  config <- makeTestConfig()
  captured <- NULL
  factory <- function(...) {
    captured <<- list(...)
    structure(.Data = captured, class = "mock_connection_details")
  }
  withr::with_options(list(Panoptes.connectionDetailsFactory = factory), {
    withr::with_envvar(databaseEnvironment, {
      context <- createDatabaseTestContext(config)
      expect_s3_class(context, "panoptes_database_test_context")
      expect_equal(context$dbms, "postgresql")
      expect_equal(context$cdmDatabaseSchema, "cdm")
      expect_equal(context$vocabularyDatabaseSchema, "vocabulary")
      expect_equal(context$workDatabaseSchema, "work")
      expect_null(context$tempEmulationSchema)
      expect_equal(captured$user, "user")
      expect_equal(captured$password, "password")
      expect_equal(captured$server, "server/database")
    })
  })
})

test_that("passwords are URL decoded for DatabaseConnector", {
  values <- databaseEnvironment
  values[["HADES_DB_PASSWORD"]] <- "p%40ss%2Fword"
  withr::with_options(list(Panoptes.connectionDetailsFactory = mockConnectionDetails), {
    withr::with_envvar(values, {
      context <- createDatabaseTestContext(makeTestConfig())
      expect_equal(context$connectionDetails$password, "p@ss/word")
    })
  })
})

test_that("DuckDB uses the local file adapter without credentials", {
  platform <- makeTestPlatform(
    dbms = "duckdb",
    connectionMode = "local",
    credentialMode = "none"
  )
  values <- databaseEnvironment
  values[["HADES_TEST_DBMS"]] <- "duckdb"
  values[["HADES_DB_SERVER"]] <- "test.duckdb"

  withr::with_options(list(Panoptes.connectionDetailsFactory = mockConnectionDetails), {
    withr::with_envvar(values, {
      context <- createDatabaseTestContext(makeTestConfig(list(platform)))
      expect_equal(context$dbms, "duckdb")
      expect_equal(context$connectionDetails$dbms, "duckdb")
      expect_equal(context$connectionDetails$server, "test.duckdb")
      expect_false("user" %in% names(context$connectionDetails))
      expect_false("password" %in% names(context$connectionDetails))
    })
  })
})

test_that("Spark connection strings are passed through unchanged", {
  spark <- makeTestPlatform(dbms = "spark", connectionMode = "connectionString")
  values <- databaseEnvironment
  values[["HADES_TEST_DBMS"]] <- "spark"
  values[["HADES_DB_CONNECTION_STRING"]] <- paste0(
    values[["HADES_DB_CONNECTION_STRING"]],
    ";EnableQueryResultDownload=0"
  )
  withr::with_options(list(Panoptes.connectionDetailsFactory = mockConnectionDetails), {
    withr::with_envvar(values, {
      sparkContext <- createDatabaseTestContext(makeTestConfig(list(spark)))
      expect_identical(
        sparkContext$connectionDetails$connectionString,
        values[["HADES_DB_CONNECTION_STRING"]]
      )
    })
  })
})

test_that("Snowflake workaround is isolated in its adapter", {
  snowflake <- makeTestPlatform(dbms = "snowflake", connectionMode = "connectionString")
  values <- databaseEnvironment
  values[["HADES_TEST_DBMS"]] <- "snowflake"
  withr::with_options(list(Panoptes.connectionDetailsFactory = mockConnectionDetails), {
    withr::with_envvar(values, {
      snowflakeContext <- createDatabaseTestContext(makeTestConfig(list(snowflake)))
      expect_match(
        snowflakeContext$connectionDetails$connectionString,
        "JDBC_QUERY_RESULT_FORMAT=JSON",
        fixed = TRUE
      )
    })
  })
})

test_that("withDatabaseTestContext passes the schema and cleans up its key on return or error", {
  platform <- makeTestPlatform(
    dbms = "bigquery",
    required = FALSE,
    connectionMode = "connectionString",
    credentialMode = "keyFile",
    tempEmulationSchema = TRUE,
    runner = "windows-latest",
    os = "any"
  )
  config <- makeTestConfig(list(platform))
  values <- databaseEnvironment
  values[["HADES_TEST_DBMS"]] <- "bigquery"
  values[["HADES_DB_CONNECTION_STRING"]] <- "jdbc:bigquery://server;key=<keyfile path>"
  state <- new.env(parent = emptyenv())
  withr::with_options(list(
    Panoptes.connectionDetailsFactory = mockConnectionDetails,
    sqlRenderTempEmulationSchema = "existing_schema"
  ), {
    withr::with_envvar(values, {
      checkContext <- function(context) {
        state$keyPath <- sub(pattern = "^.*key=", replacement = "", x = context$connectionDetails$connectionString)
        expect_true(file.exists(state$keyPath))
        expect_identical(context$tempEmulationSchema, "work")
        expect_identical(getOption("sqlRenderTempEmulationSchema"), "existing_schema")
        context$dbms
      }
      result <- withDatabaseTestContext(config = config, code = checkContext)
      expect_equal(result, "bigquery")
      expect_false(file.exists(state$keyPath))
      expect_identical(getOption("sqlRenderTempEmulationSchema"), "existing_schema")

      expect_error(
        withDatabaseTestContext(config = config, code = function(context) {
          checkContext(context)
          stop("synthetic callback failure")
        }),
        "synthetic callback failure"
      )
      expect_false(file.exists(state$keyPath))
      expect_identical(getOption("sqlRenderTempEmulationSchema"), "existing_schema")

      expect_error(createDatabaseTestContext(config), class = "panoptes_unscoped_key")
      keyPath <- withr::local_tempfile()
      writeLines(text = values[["HADES_DB_KEY_FILE"]], con = keyPath)
      withr::with_envvar(c(HADES_DB_KEY_FILE = keyPath), {
        context <- createDatabaseTestContext(config)
        expect_true(file.exists(keyPath))
        expect_identical(context$connectionDetails$connectionString, paste0(
          "jdbc:bigquery://server;key=", normalizePath(path = keyPath, winslash = "/")
        ))
        withDatabaseTestContext(config = config, code = function(context) {
          expect_true(file.exists(keyPath))
        })
      })
      expect_true(file.exists(keyPath))
    })
  })
})

test_that("a partial key write is cleaned up when the credential scope exits", {
  state <- new.env(parent = emptyenv())
  writeKey <- function(text, con, ...) {
    state$keyPath <- con
    writeLines(text = text, con = con, ...)
    stop("synthetic write failure")
  }
  createKey <- function() {
    prepareKeyFile(value = "synthetic key contents", credentialScope = environment(), writeKey = writeKey)
  }
  expect_error(createKey(), "synthetic write failure")
  expect_false(file.exists(state$keyPath))
})

test_that("context printing never includes connection details", {
  withr::with_options(list(Panoptes.connectionDetailsFactory = mockConnectionDetails), {
    withr::with_envvar(databaseEnvironment, {
      context <- createDatabaseTestContext(makeTestConfig())
      output <- capture.output(print(context))
      expect_true(any(grepl(pattern = "<redacted>", x = output, fixed = TRUE)))
      expect_false(any(grepl(pattern = "password", x = output, fixed = TRUE)))
    })
  })
})

test_that("connection verification records an attempt and disconnects", {
  disconnected <- FALSE
  withr::with_options(
    list(
      Panoptes.connectionDetailsFactory = mockConnectionDetails,
      Panoptes.connect = function(details) list(details = details),
      Panoptes.disconnect = function(connection) disconnected <<- TRUE
    ),
    {
      withr::with_envvar(databaseEnvironment, {
        context <- createDatabaseTestContext(makeTestConfig())
        expect_false(databaseTestConnectionAttempted(context))
        expect_true(verifyDatabaseTestConnection(context))
        expect_true(databaseTestConnectionAttempted(context))
        expect_true(disconnected)
        expect_true(requireDatabaseTestConnectionAttempted(context))
      })
    }
  )
})

test_that("adapter and connection errors do not expose credentials", {
  secret <- "secret-password-and-connection-string"
  values <- databaseEnvironment
  values[["HADES_DB_PASSWORD"]] <- secret
  withr::with_envvar(values, {
    withr::with_options(
      list(Panoptes.connectionDetailsFactory = function(...) stop(secret)),
      {
        condition <- expect_error(
          createDatabaseTestContext(makeTestConfig()),
          class = "panoptes_connection_details_error"
        )
        expect_false(grepl(pattern = secret, x = condition$message, fixed = TRUE))
      }
    )

    withr::with_options(list(Panoptes.connectionDetailsFactory = mockConnectionDetails), {
      context <- createDatabaseTestContext(makeTestConfig())
      withr::with_options(list(Panoptes.connect = function(details) stop(secret)), {
        condition <- expect_error(
          verifyDatabaseTestConnection(context),
          class = "panoptes_connection_error"
        )
        expect_false(grepl(pattern = secret, x = condition$message, fixed = TRUE))
        expect_true(databaseTestConnectionAttempted(context))
      })
    })
  })
})

test_that("incompatible required CI runners fail", {
  incompatible <- makeTestPlatform(os = if (.Platform$OS.type == "windows") {
    "linux"
  } else {
    "windows"
  })
  values <- databaseEnvironment
  values[["HADES_DATABASE_TEST"]] <- "true"
  withr::with_envvar(values, {
    expect_error(
      createDatabaseTestContext(makeTestConfig(list(incompatible))),
      class = "panoptes_incompatible_platform"
    )
  })
})
