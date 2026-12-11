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

test_that("selected DBMS names and aliases are canonicalized", {
  config <- makeTestConfig(list(makeTestPlatform(dbms = "sql server")))

  expect_equal(getSelectedTestDbms(config = config, value = " SQLServer "), "sql server")
  expect_equal(getDatabasePlatformConfig(config = config, dbms = "mssql")$dbms, "sql server")
  expect_null(getSelectedTestDbms(config = config, value = ""))
})

test_that("DuckDB names and aliases are canonicalized", {
  duckdb <- makeTestPlatform(
    dbms = "duckdb",
    connectionMode = "local",
    credentialMode = "none"
  )
  config <- makeTestConfig(list(duckdb))

  expect_equal(getSelectedTestDbms(config = config, value = " Duck DB "), "duckdb")
  expect_equal(getDatabasePlatformConfig(config = config, dbms = "duck_db")$dbms, "duckdb")
})

test_that("undeclared and disabled platforms fail clearly", {
  config <- makeTestConfig()
  expect_error(getSelectedTestDbms(config = config, value = "oracle"), class = "panoptes_platform_not_declared")

  disabled <- makeTestPlatform(enabled = FALSE, required = FALSE)
  disabled$reason <- "Deliberately disabled"
  config <- makeTestConfig(list(disabled))
  expect_error(getSelectedTestDbms(config = config, value = "postgresql"), class = "panoptes_platform_disabled")
})

test_that("live mode accepts common true values", {
  expect_true(isLiveDatabaseTest("true"))
  expect_true(isLiveDatabaseTest("YES"))
  expect_false(isLiveDatabaseTest("false"))
})
