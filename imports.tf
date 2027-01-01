# SPDX-License-Identifier: BSD-2-Clause
# SPDX-FileCopyrightText: 2026 Aryan Ameri <github@aryan.ameri.coffee>

# What was made by hand before the first apply, which takes it over. The
# next change after that apply deletes this file.

import {
  to = module.organization.github_organization_settings.this
  id = "376191721"
}

import {
  to = module.organization.github_actions_organization_permissions.this
  id = "pisati-platform"
}

import {
  to = module.organization.github_actions_organization_workflow_permissions.this
  id = "pisati-platform"
}

import {
  to = module.repository["infra"].github_repository.this
  id = "infra"
}

import {
  to = module.repository["github"].github_repository.this
  id = ".github"
}

import {
  to = module.repository["ci"].github_repository.this
  id = "ci"
}

import {
  to = module.repository["infra"].github_repository_environment.extra["plan"]
  id = "infra:plan"
}

import {
  to = module.repository["infra"].github_repository_environment.extra["apply"]
  id = "infra:apply"
}
