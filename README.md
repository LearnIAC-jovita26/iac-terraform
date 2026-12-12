# iac-terraform

Terraform on Azure with GitHub Actions: coursework and portfolio projects from the IaC course (TISIP).

## What is in this repository

| Folder | Content |
| --- | --- |
| `modul7` | Terraform basics: variables, locals, outputs and tags |
| `modul8` | Network stack with a GitHub Actions pipeline: plan on pull request, apply on merge, prod behind approval |
| `modul11` | A consumer stack that reads the subnet ID from another stack with `terraform_remote_state` |
| `modul12` | Case: two stacks (network and storage) with separate state in a shared remote backend. See [`modul12/README.md`](modul12/README.md) |
| `modules/network` | Versioned network module, consumed via Git tags (for example `network-v1.2.0`), with tests |
| `.github/workflows` | Workflows for tests and deployment (deployment workflows are disabled after the course) |

## What this shows

- Separate stacks and state per component, with remote state in Azure Storage
- A versioned module consumed through pinned Git tags
- CI/CD with OIDC login to Azure, environments and approval before production
- Tests with `terraform test`, plus `fmt`, `validate`, TFLint and Checkov
- Security choices: no secrets in code, Entra ID authentication, private storage

Author: Jovita Amurwon
