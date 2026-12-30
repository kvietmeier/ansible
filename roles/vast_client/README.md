# vast_client

Baseline training / benchmarking / testing platform for a lab client.
After this role, one operator has a configured host for NFS and S3 access
(VAST or any compatible storage).

Everyone starts from the same environment and tools (system-tools bashrc /
dircolors, PATH, samples). That keeps lab instructions pasteable. Personal
shell tweaks are unsupported — change them and you are on your own.

**Does not** compile fio/elbencho (cloud-init / `bootstrap` does that).
**Does not** install the VAST NFS kernel driver (`vast_nfs`).
**Does not** create multi-user classrooms — use optional `lab_users`.

## Boundary

| Layer | Owns |
|-------|------|
| cloud-init / `bootstrap` | Initial installation and configuration to create turn-key lab clients |
| **vast_client** (this role) | NFS+S3 client utils, `/mount/vast` + `/lab` stubs, base-user env from **system-tools**, S3/AWS skeletons, `~/samples`, refresh `~/tools` |
| `lab_users` | Optional overlay for multi-user lab/training (+ cloud CLIs / Terraform) |
| `vast_nfs` | VAST NFS kernel driver |

Shell env is not stored in this role. After `~/tools/system-tools` is
cloned, bashrc/dircolors come from that repo:
`bash_env/server_bashrc_files/bashrc_lab_server.sh` and
`bash_env/common/dircolors`.

## Paths

| Path | Role |
|------|------|
| `/mount/vast` | NFS/SMB data mount root (+ shared stubs) |
| `/lab/class` | Pasteable class mount stub |
| `/lab/tools` | Instructor scripts/docs share root |
| `~/output` | Empty results dir for base user |
| `~/samples` | Sample fio / elbencho jobfiles |

## Toggles (standard build = both on)

| Variable | Default | Meaning |
|----------|---------|---------|
| `include_nfs` | `true` | Install NFS client packages + `/mount/vast` stubs |
| `include_s3` | `true` | Install awscli/s3cmd + config skeletons |
| `s3_endpoint` | `s3.example.com` | Placeholder endpoint (path-style) |

## Usage

```bash
ansible-playbook -i inventory.ini site.yml --tags client

# Optional multi-user overlay
ansible-playbook -i inventory.ini site.yml --tags lab_users \
  -e "lab_users_lab_key='ssh-ed25519 AAAA...'"
```

## Author

Karl Vietmeier — Apache 2.0
