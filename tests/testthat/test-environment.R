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

test_that("normalized environment values take precedence over aliases", {
  platform <- makeTestPlatform()
  withr::with_envvar(
    c(databaseEnvironment, LEGACY_USER = "legacy-user"),
    {
      environment <- resolveDatabaseTestEnvironment(
        platform = platform,
        aliases = c(HADES_DB_USER = "LEGACY_USER")
      )
      expect_equal(environment$values$HADES_DB_USER, "user")
      expect_equal(environment$sources[["HADES_DB_USER"]], "HADES_DB_USER")
    }
  )
})

test_that("legacy aliases and schema fallbacks are explicit", {
  platform <- makeTestPlatform()
  values <- databaseEnvironment
  values[["HADES_DB_USER"]] <- NA_character_
  values[["HADES_VOCABULARY_SCHEMA"]] <- NA_character_
  values <- c(values, LEGACY_USER = "legacy-user")
  withr::with_envvar(values, {
    environment <- resolveDatabaseTestEnvironment(
      platform = platform,
      aliases = list(HADES_DB_USER = c("LEGACY_USER"))
    )
    expect_equal(environment$values$HADES_DB_USER, "legacy-user")
    expect_equal(environment$values$HADES_VOCABULARY_SCHEMA, "cdm")
  })
})

test_that("environment printing redacts values", {
  withr::with_envvar(databaseEnvironment, {
    environment <- resolveDatabaseTestEnvironment(makeTestPlatform())
    output <- capture.output(print(environment))
    expect_true(any(grepl(pattern = "HADES_DB_PASSWORD: <set>", x = output, fixed = TRUE)))
    expect_false(any(grepl(pattern = "password", x = output, fixed = TRUE)))
    expect_false(any(grepl(pattern = "server/database", x = output, fixed = TRUE)))
  })
})

test_that("missing variables skip locally and fail required CI", {
  platform <- makeTestPlatform(required = TRUE)
  empty <- setNames(object = rep(x = NA_character_, length(databaseEnvironment)), nm = names(databaseEnvironment))
  withr::with_envvar(empty, {
    environment <- resolveDatabaseTestEnvironment(platform)
    expect_condition(
      validateDatabaseTestEnvironment(platform = platform, environment = environment, strict = FALSE),
      class = "skip"
    )
    expect_error(
      validateDatabaseTestEnvironment(platform = platform, environment = environment, strict = TRUE),
      class = "panoptes_missing_environment"
    )
  })
})

test_that("optional platforms skip even in live CI", {
  platform <- makeTestPlatform(required = FALSE)
  empty <- setNames(object = rep(x = NA_character_, length(databaseEnvironment)), nm = names(databaseEnvironment))
  empty[["HADES_DATABASE_TEST"]] <- "true"
  withr::with_envvar(empty, {
    environment <- resolveDatabaseTestEnvironment(platform)
    expect_condition(
      validateDatabaseTestEnvironment(platform = platform, environment = environment),
      class = "skip"
    )
  })
})

test_that("DuckDB requires a file path and schemas but no credentials", {
  platform <- makeTestPlatform(
    dbms = "duckdb",
    connectionMode = "local",
    credentialMode = "none"
  )

  withr::with_envvar(databaseEnvironment, {
    environment <- resolveDatabaseTestEnvironment(platform)
    expect_setequal(
      environment$required,
      c("HADES_DB_SERVER", "HADES_CDM_SCHEMA", "HADES_WORK_SCHEMA")
    )
    expect_false("HADES_DB_USER" %in% environment$required)
    expect_false("HADES_DB_PASSWORD" %in% environment$required)
  })
})
