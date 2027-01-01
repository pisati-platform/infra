# SPDX-License-Identifier: BSD-2-Clause
# SPDX-FileCopyrightText: 2026 Aryan Ameri <github@aryan.ameri.coffee>

variable "name" {
  description = "The repository's name on GitHub."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^[A-Za-z0-9._-]+$", var.name))
    error_message = "A repository name is letters, digits, dots, hyphens and underscores."
  }
}

variable "settings" {
  description = "What differs between repos. Everything else is the pisati-platform baseline."
  type = object({
    description     = string
    homepage_url    = optional(string)
    topics          = optional(set(string), [])
    has_issues      = optional(bool, true)
    has_discussions = optional(bool, false)
    # Job names whose checks must pass before a PR merges. Empty for a repo
    # with no CI.
    required_checks = optional(list(string), ["required"])
    # How the merge queue merges a pull request: SQUASH makes its commits
    # one, MERGE keeps each and adds a merge commit.
    merge_method = optional(string, "SQUASH")
    # App IDs of the GitHub Apps that may create tags here. Moving or
    # deleting a tag stays with org admins whatever is listed.
    tag_creator_app_ids = optional(list(number), [])
    # The repo-variable name of Renovate's kill switch. Null: no Renovate.
    renovate = optional(object({
      automerge_variable = string
    }))
    # The repo builds on Docker Hardened Images (dhi.io): it gets the repo
    # secret DHI_TOKEN and the repo variable DHI_USERNAME for ci to log in.
    dhi = optional(bool, false)
    # Further environments, holding secrets set by hand. main_only limits
    # deployments to main.
    environments = optional(map(object({
      main_only = bool
    })), {})
  })
  nullable = false

  validation {
    condition     = contains(["SQUASH", "MERGE"], var.settings.merge_method)
    error_message = "merge_method is SQUASH or MERGE: GitHub cannot sign a rebase."
  }
}

variable "maintainers_team_id" {
  description = "ID of the team that maintains every repo."
  type        = string
  nullable    = false
}

variable "renovate_app_client_id" {
  description = "Client ID of the pisati-platform-renovate App."
  type        = string
  nullable    = false
}

variable "renovate_app_private_key" {
  description = "Private key of the pisati-platform-renovate App."
  type        = string
  sensitive   = true
  nullable    = false
}

variable "dhi_username" {
  description = "Docker Hardened Images username, for a repo with dhi = true."
  type        = string
  default     = ""
  nullable    = false
}

variable "dhi_token" {
  description = "Docker Hardened Images token, for a repo with dhi = true."
  type        = string
  sensitive   = true
  default     = ""
  nullable    = false
}
