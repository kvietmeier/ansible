# lab_users

Optional overlay for multi-user lab/training on a host that already has
day-0 (cloud-init or `bootstrap`) and the `vast_client` baseline.

Creates `num_students` accounts with a **shared** environment and tools so
labs are pasteable and instructors troubleshoot one stack. Same bashrc,
dircolors, PATH, samples, and cloud CLIs for everyone.

If a student dislikes bash, `set -o vi`, or wants another shell: they can
change it and own the fallout. There is always one in every class.

Also: shared `lab_key`, empty `~/output`, sample fio/elbencho under
`~/samples`, and per-student dirs under `/lab/tools` and `/lab/class`.

## Flag: `lab_users_lab_key` is required

Every student gets the same public key. Set it or the role fails:

```bash
ansible-playbook -i inventory.ini site.yml --tags lab_users \
  -e "lab_users_lab_key='ssh-ed25519 AAAA... instructor@lab'" \
  -e num_students=12 \
  -e student_prefix=lab
```

Or in `group_vars` / inventory. Do not commit private keys.

## Variables

| Variable | Default | Meaning |
|----------|---------|---------|
| `student_prefix` | `lab` | Accounts `lab01` … `lab0N` |
| `num_students` | `10` | How many accounts |
| `lab_users_sudo` | `true` | Passwordless sudo when true |
| `lab_users_lab_key` | *(required)* | Shared SSH public key |
| `lab_users_password` | `""` | Empty = key-only; if set, enables password SSH |
| `s3_endpoint` | `s3.example.com` | Placeholder for s3cmd / AWS CLI skeletons |
| `include_s3` | `true` | Drop `.s3cfg` + `~/.aws` skeletons |
| `lab_users_install_cloud_clis` | `true` | Run `system-tools/install_cloud_sdks_universal.sh` (az/aws/gcloud/terraform) |

Shell env (bashrc / dircolors) is copied from the host clone of
**system-tools** (`bash_env/server_bashrc_files/bashrc_lab_server.sh` and
`bash_env/common/dircolors`). Run `vast_client` first so that repo exists.

## Layout

```text
/lab/class/<prefix>0N/     # per-student dir on the class mount stub
/lab/tools/<prefix>0N/     # per-student dir under instructor tools tree
~/output/                  # empty — student results land here
~/samples/fio/             # tiny sample jobfiles
~/samples/elbencho/
```

## Usage

```bash
# After vast_client (or full client tag)
ansible-playbook -i inventory.ini site.yml --tags lab_users \
  -e "lab_users_lab_key='ssh-ed25519 AAAA...'"
```

## Author

Karl Vietmeier — Apache 2.0
