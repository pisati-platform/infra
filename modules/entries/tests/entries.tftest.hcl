# SPDX-License-Identifier: BSD-2-Clause
# SPDX-FileCopyrightText: 2026 Aryan Ameri <github@aryan.ameri.coffee>

# ci's entry as main.tf writes it, with every key the root or the
# repository module reads set on one entry or another.
variables {
  repositories = {
    ci = {
      name                = "ci"
      description         = "Reusable workflows"
      homepage_url        = "https://example.com"
      topics              = ["ci"]
      has_issues          = true
      has_discussions     = false
      required_checks     = ["required"]
      tag_creator_app_ids = [6490561]
      renovate            = { automerge_variable = "CI_AUTOMERGE" }
      environments        = { plan = { main_only = false } }
      immutable_releases  = true
    }
    app = {
      name         = "app"
      description  = "An app"
      merge_method = "MERGE"
      dhi          = true
    }
  }
}

run "every_key_read_somewhere_is_allowed" {
  command = plan

  assert {
    condition     = output.immutable_release_repositories == tolist(["ci"])
    error_message = "Only ci's entry sets immutable_releases."
  }
  assert {
    condition     = output.repositories == var.repositories
    error_message = "The entries pass through unchanged."
  }
}

# Conversion to the repository module's object type drops a key it does
# not declare without a word: the merge method below would never reach
# GitHub.
run "a_misspelt_key_fails_the_plan" {
  command = plan

  variables {
    repositories = {
      ci = { name = "ci", description = "x", immutable_releases = true }
      app = {
        name        = "app"
        description = "An app"
        merge_metod = "MERGE"
      }
    }
  }

  expect_failures = [output.repositories]
}

# ci's releases are what every caller pins, and infra-settings makes them
# immutable only while ci's entry asks.
run "ci_without_immutable_releases_fails_the_plan" {
  command = plan

  variables {
    repositories = {
      ci  = { name = "ci", description = "x" }
      app = { name = "app", description = "x", immutable_releases = true }
    }
  }

  expect_failures = [output.immutable_release_repositories]
}
