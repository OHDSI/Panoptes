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

test_that("unique database object names are portable", {
  first <- createUniqueDatabaseObjectName(prefix = "Cohort Test!", maxLength = 30)
  second <- createUniqueDatabaseObjectName(prefix = "Cohort Test!", maxLength = 30)

  expect_match(first, "^[a-z][a-z0-9_]+$")
  expect_lte(nchar(first), 30)
  expect_false(identical(x = first, y = second))
})
