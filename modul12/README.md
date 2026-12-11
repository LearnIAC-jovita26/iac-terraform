# Lyngheia Bryggeri AS - Case 12

Infrastructure for moving the brewery's order files (CSV) to Azure. Built in dev with Terraform, state in the Azure backend from module 6.

## Arkitektur

Two independent stacks under `modul12/`:

- `nettverk/` creates a resource group, a VNet, two subnets and an NSG, using `modules/network` pinned to the tag `network-v1.2.0`. The subnet ID is a root output.
- `lagring/` creates its own resource group, a storage account (Standard LRS, HTTPS only, TLS 1.2, no public blobs) and a private container `bestillinger`.

`lagring/` reads the outputs of `nettverk/` with `terraform_remote_state`. The producer (nettverk) must be rolled out before the consumer (lagring).

| Stack | State key |
|---|---|
| nettverk | `modul12/dev/nettverk.tfstate` |
| lagring | `modul12/dev/lagring.tfstate` |

## Kjøring

Run in each stack folder, network first:

    terraform init "-backend-config=backend.hcl" "-backend-config=key=modul12/dev/<stack>.tfstate"
    terraform plan "-var-file=dev.tfvars"
    terraform apply "-var-file=dev.tfvars"

Remove in the opposite order: lagring first, then nettverk. Never run `terraform destroy` in `backend/`.

## Sikkerhet

- No secrets in the repo. The backend uses Entra ID (`use_azuread_auth = true`), not access keys.
- State files and `.terraform/` are not committed.
- The container is private and blobs cannot be public. The storage account still holds access keys in state, so access to the state blobs must be restricted.

## Begrensninger

- Only dev is rolled out. There is no pipeline and no `prod.tfvars` for lagring yet.
- The storage account is still reachable from the internet; limiting it to the subnet is an extension.
- No deletion protection or soft delete yet.

## Valg

- **Two independent stacks (`nettverk/` and `lagring/`) instead of one stack.** 
The network will be used by more than the storage (the customer plans an app next year) and changes at a different pace. With one stack, a change to the storage would run in the same plan and state as the network, so a mistake could hit the shared network. Two stacks give a smaller blast radius, at the cost of more folders and a rollout order (network first).
- **Module pinned to the tag `network-v1.2.0` instead of `main`.** 
A tag gives the same result on every run. With `main`, a change in the module could silently change the infrastructure. Upgrades are tested in dev first, then the `?ref` is moved.
- **`terraform_remote_state` instead of a `data` source for the subnet ID.** 
Both stacks live in the same repo and are owned by the same team, so reading the producer's output is simple and keeps the link explicit. The trade-off is tighter coupling and read access to the producer's state. If the network was owned by another team, I would use a `data` source.
- **Explicit state keys and `.tfvars` per environment instead of workspaces or a multi-environment stack.** 
`modul12/dev/<stack>.tfstate` with `dev.tfvars` makes the environment visible in every command. Workspaces hide the environment in a selected state, and a multi-environment stack shares one state, which is an anti-pattern. The same code can be rolled out to prod with `prod.tfvars` without duplication.
- **Entra ID authentication (`use_azuread_auth = true`) instead of storage account access keys.** 
Access keys are long-lived secrets that can leak. With Entra ID and RBAC there is nothing static to store or rotate.