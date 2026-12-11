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

test_that("workflow validation catches matrix drift", {
  config <- readDatabaseTestConfig(path = test_path("fixtures", "database-platforms.yml"))
  workflow <- test_path("fixtures", "pull-request-workflow.yml")

  expect_true(validateDatabaseTestWorkflow(config = config, workflow = workflow))

  parsed <- yaml::read_yaml(workflow)
  parsed$jobs$`database-test`$strategy$matrix$include[[1]]$runner <- "windows-latest"
  expect_error(
    validateDatabaseTestWorkflow(config = config, workflow = parsed),
    class = "panoptes_workflow_drift"
  )
})

test_that("bundled configuration and workflow templates stay aligned", {
  config <- readDatabaseTestConfig(path = system.file(
    "templates",
    "hades-database-platforms.yml",
    package = "Panoptes"
  ))
  workflow <- system.file(
    "templates",
    "database-platform-tests.yml",
    package = "Panoptes"
  )

  expect_true(validateDatabaseTestWorkflow(config = config, workflow = workflow))

  parsed <- yaml::read_yaml(workflow)
  job <- parsed$jobs$`database-test`
  include <- job$strategy$matrix$include
  observedDbms <- vapply(X = include, FUN = `[[`, FUN.VALUE = character(1), "dbms")
  externalPlatforms <- Filter(
    f = function(platform) {
      platform$enabled && platform$connectionMode != "local"
    },
    x = config$platforms
  )
  expectedDbms <- vapply(X = externalPlatforms, FUN = `[[`, FUN.VALUE = character(1), "dbms")
  localDbms <- vapply(
    X = Filter(f = function(platform) platform$connectionMode == "local", x = config$platforms),
    FUN = `[[`,
    FUN.VALUE = character(1),
    "dbms"
  )

  expect_setequal(observedDbms, expectedDbms)
  expect_setequal(localDbms, c("sqlite", "duckdb"))
  expect_false(any(localDbms %in% observedDbms))
  expect_match(job[["if"]], "github.repository", fixed = TRUE)
  expect_identical(
    job$env$DATABASECONNECTOR_JAR_FOLDER,
    "${{ runner.temp }}/jdbcDrivers"
  )

  actions <- vapply(X = job$steps, FUN = function(step) {
    if (is.null(step$uses)) {
      ""
    } else {
      step$uses
    }
  }, FUN.VALUE = character(1))
  expect_contains(actions, "actions/setup-java@v4")

  driverSteps <- Filter(
    f = function(step) identical(x = step$name, y = "Download JDBC driver"),
    x = job$steps
  )
  expect_length(driverSteps, 1)
  expect_match(driverSteps[[1]]$run, "downloadJdbcDrivers", fixed = TRUE)

  workflowText <- readLines(con = workflow, warn = FALSE)
  expect_false(any(grepl(pattern = "^[[:space:]]+schedule:", x = workflowText)))
})
