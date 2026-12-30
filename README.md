## Ansible Playbook Repository

Complete demo and benchmark-ready examples for standing up VAST test clients, then building foundational benchmark platforms and larger testing solutions on top. Day-0 via Terraform cloud-init **or** the `bootstrap` role (OOB / CI VMs); platform polish with `vast_client` / `vast_nfs` (Debian/Ubuntu and RHEL-family). Optional `lab_users` overlay for multi-user lab/training.

### Description

| Piece | Role |
|-------|------|
| **Cloud client (cloud-init)** | Initial installation and configuration to create turn-key lab clients (one operator) |
| **bootstrap (ansible)** | Same day-0 path for OOB / CI VMs (idempotent with cloud-init) |
| **vast_client** | Baseline training / benchmarking / testing platform (NFS+S3, `/mount/vast`, `/lab`) |
| **lab_users** | Optional overlay for multi-user lab/training |
| **fio (`sys-perf-tools/fio-jobs`)** | Short demo / baseline jobfiles |
| **elbencho (playbook + scripts)** | Multi-client benchmark **examples** |

```text
cloud-init  or  bootstrap  →  turn-key one-operator client
vast_client                →  storage client platform (NFS+S3, path stubs)
lab_users (optional)       →  multi-user lab/training
vast_nfs / ssh_mesh        →  driver / mesh as needed
```

### Workflows

| Layer | Owns | Does **not** |
|-------|------|----------------|
| **Terraform + cloud-init** | Initial install/config for turn-key lab clients; fio/elbencho binaries; `~/tools` | Run I/O; VAST NFS kernel driver |
| **bootstrap** | Same day-0 via Ansible (OOB / CI) | Install VAST NFS kernel driver |
| **vast_client** | NFS+S3 utils, `/mount/vast` + `/lab` stubs, base-user env, S3/AWS skeletons, samples | Multi-user classrooms |
| **lab_users** | Optional multi-user lab/training overlay | Day-0 bootstrap |
| **vast_nfs** / **ssh_mesh** | Kernel driver / node SSH mesh | Replace day-0 |

### Use cases

- Day-0 bootstrap for OOB / CI VMs (`bootstrap`)
- Baseline storage client platform (`vast_client`)
- Optional multi-user lab/training (`lab_users`)
- Shared SSH mesh (`ssh_mesh`)
- VAST NFS driver install (`vast_nfs`)
- Multi-client benchmark examples (`playbooks/elbencho.yml`)

Day-0: **Terraform cloud-init** when you control user-data, or **`roles/bootstrap`** for bare CI / OOB images. Overlap is intentional and idempotent.

### Provision clients first (Terraform)

Day-0 Linux clients live in [kvietmeier/Terraform](https://github.com/kvietmeier/Terraform) — one stack per cloud:

| Cloud | Identical pool | Unique map |
|-------|----------------|------------|
| AWS | [`aws/ec2/multi_vm`](https://github.com/kvietmeier/Terraform/tree/main/aws/ec2/multi_vm) | [`multi_vm_map`](https://github.com/kvietmeier/Terraform/tree/main/aws/ec2/multi_vm_map) |
| GCP | [`gcp/VMs/multi_vm`](https://github.com/kvietmeier/Terraform/tree/main/gcp/VMs/multi_vm) | [`multi_vm_map`](https://github.com/kvietmeier/Terraform/tree/main/gcp/VMs/multi_vm_map) |
| Azure | [`azure/VMs/multi_vm`](https://github.com/kvietmeier/Terraform/tree/main/azure/VMs/multi_vm) | [`multi_vm_map`](https://github.com/kvietmeier/Terraform/tree/main/azure/VMs/multi_vm_map) |

Shared bootstrap: [`scripts/cloud-init`](https://github.com/kvietmeier/Terraform/tree/main/scripts/cloud-init) (packages + user **`strata`**).

**Terraform/Ansible handoff**

1. `terraform apply` in the chosen `multi_vm` (or `multi_vm_map`) stack
2. Copy `vm_private_ips` into `[clients]` in `inventory.ini`
3. Set `ansible_ssh_user=strata`
4. Run:

```bash
# OOB / CI VM (no cloud-init lab bootstrap yet):
ansible-playbook -i inventory.ini site.yml --tags bootstrap

# Platform polish + driver:
ansible-playbook -i inventory.ini site.yml --tags client,install_driver

# Optional multi-user lab/training (lab_users_lab_key required):
ansible-playbook -i inventory.ini site.yml --tags lab_users \
  -e "lab_users_lab_key='ssh-ed25519 AAAA... instructor@lab'"

# Optional node-to-node SSH mesh:
ansible-playbook -i inventory.ini site.yml --tags ssh_mesh
```

### Repository structure

```text
├── files/
│   ├── elbencho_scripts/     # Canonical elbencho example scripts
│   └── lab_samples/          # Tiny fio/elbencho samples → ~/samples
├── group_vars/
├── playbooks/
├── roles/
│   ├── bootstrap/            # Day-0 — turn-key parity for OOB/CI
│   ├── vast_client/          # Baseline storage client platform
│   ├── lab_users/            # Optional multi-user lab/training overlay
│   ├── ssh_mesh/
│   ├── vast_nfs/
│   └── …
├── inventory.ini
├── site.yml
└── one_liners.txt
```

### Conventions

| Path | Role |
|------|------|
| `/mount/vast` | NFS/SMB data mount root |
| `/mount/vast/fio` | Default FIO work directory |
| `/lab/class` | Pasteable class mount stub |
| `/lab/tools` | Instructor scripts/docs share root |
| `~/output` | Empty results directory |
| `~/samples` | Sample fio / elbencho jobfiles |

### Key roles

| Name | Status | Purpose |
|------|--------|---------|
| `bootstrap` | Mature | Day-0 packages/user/tools/bench |
| `vast_client` | Mature | Baseline training/benchmark/testing platform |
| `lab_users` | Mature | Optional overlay for multi-user lab/training |
| `ssh_mesh` | Mature | Shared SSH identity across clients |
| `vast_nfs` | Mature | Build/install VAST NFS driver |

```bash
ansible-playbook -i inventory.ini site.yml --tags bootstrap
ansible-playbook -i inventory.ini site.yml --tags client,install_driver
ansible-playbook -i inventory.ini site.yml --tags client
ansible-playbook -i inventory.ini site.yml --tags lab_users \
  -e "lab_users_lab_key='ssh-ed25519 AAAA...'"
ansible-playbook -i inventory.ini site.yml --tags ssh_mesh
ansible-playbook -i inventory.ini site.yml --tags install_driver
```

On the host (manual fio demo):

```bash
cd ~/tools/sys-perf-tools/fio-jobs
./quick-smoke.sh /mount/vast/fio
# or: fio ~/samples/fio/seq-write.ini
```

### Author

Karl Vietmeier — Apache 2.0
