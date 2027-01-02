# SPDX-License-Identifier: BSD-2-Clause
# SPDX-FileCopyrightText: 2026 Aryan Ameri <github@aryan.ameri.coffee>

module "organization" {
  source = "./modules/organization"

  billing_email = "github@aryan.ameri.coffee"
  description   = "Pisati, a federated blogging platform, and the Go libraries made for it"
  allowed_action_patterns = [
    for line in split("\n", trimspace(file("${path.module}/actions-allowlist.txt"))) :
    line if line != "" && !startswith(line, "#")
  ]
  maintainers = ["aryonoco"]
}

locals {
  # The pisati-platform-renovate App's App ID, which is what a ruleset bypass
  # names: not its client ID, nor an installation ID.
  renovate_app_id = 6490561

  # The check each repository's pr-title.yml reports: the calling job's name
  # and the called one's.
  title_check = "pr-title / title"

  # Keyed by a stable slug, with the name separate, so renaming a repo is
  # an in-place update rather than a new resource.
  repositories = {
    infra = {
      name            = "infra"
      description     = "The pisati-platform organisation as OpenTofu"
      required_checks = ["required", "plan", local.title_check]
      renovate        = { automerge_variable = "INFRA_AUTOMERGE" }
      # Their secrets are set by hand: OpenTofu would need its own key as
      # an input to manage the credentials it runs with.
      environments = {
        plan  = { main_only = false }
        apply = { main_only = true }
      }
      # Its releases are tagged by the Renovate App, from the renovate environment.
      tag_creator_app_ids = [local.renovate_app_id]
      immutable_releases  = true
    }
    github = {
      name            = ".github"
      description     = "pisati-platform's profile and community health defaults"
      required_checks = ["required", local.title_check]
      # GitHub reserves variable names starting with GITHUB_.
      renovate = { automerge_variable = "DOTGITHUB_AUTOMERGE" }
      # Its releases are tagged by the Renovate App, from the renovate environment.
      tag_creator_app_ids = [local.renovate_app_id]
      immutable_releases  = true
    }
    ci = {
      name            = "ci"
      description     = "Shared CI of the pisati-platform organisation"
      required_checks = ["required", local.title_check]
      renovate        = { automerge_variable = "CI_AUTOMERGE" }
      # main is released as vX.Y.Z at most once a day by the Renovate App,
      # from the main-only renovate environment, and callers pin those.
      tag_creator_app_ids = [local.renovate_app_id]
      immutable_releases  = true
    }
    pisati = {
      name                = "pisati"
      description         = "Pisati: a secure, minimalist, federated blogging platform"
      required_checks     = ["required", local.title_check]
      renovate            = { automerge_variable = "PISATI_AUTOMERGE" }
      dhi                 = true
      tag_creator_app_ids = [local.renovate_app_id]
      immutable_releases  = true
    }
  }

  # Repos whose published releases can never change. Provider 6.13.0 has
  # no attribute for it: infra-settings sets it after each apply, and
  # modules/checks reads it back.
  immutable_release_repositories = module.entries.immutable_release_repositories
}

# Fails the plan on a key in local.repositories that nothing reads, and on
# ci's entry no longer setting immutable_releases = true.
module "entries" {
  source       = "./modules/entries"
  repositories = local.repositories
}

module "repository" {
  source = "./modules/repository"
  # Through module.entries, so that no entry reaches this module unchecked.
  for_each = module.entries.repositories

  name = each.value.name
  # Conversion to the module's object type drops the attributes it does
  # not declare: name, and immutable_releases, which the root handles.
  # module.entries has already refused any other key it would drop.
  settings                 = each.value
  maintainers_team_id      = module.organization.maintainers_team_id
  renovate_app_client_id   = var.renovate_app_client_id
  renovate_app_private_key = var.renovate_app_private_key
  dhi_username             = var.dhi_username
  dhi_token                = var.dhi_token
}

# Reads back what a plan cannot compare. A failed check is only a warning
# in a plan; the drift run fails on any.
module "checks" {
  source                         = "./modules/checks"
  repositories                   = module.entries.repositories
  immutable_release_repositories = local.immutable_release_repositories
}
