# ssh_mesh

Shared SSH identity on a Linux client fleet so any node can log into any
other. Use after Terraform / cloud-init (or `bootstrap`) on cloud or lab
VMs that you will use for training, multi-node benches, or clustering
(k8s, MPI, Trino, and similar).

Ansible inventory is the group list. Ansible is the control plane. This
role only distributes SSH material; it does not install cluster software.

## What it does

1. Generate one passphrase-less RSA-4096 key on the **controller** (not as root)
2. Copy `id_rsa` / `id_rsa.pub` to the lab user on every host in `[clients]`
3. Append the public key to `authorized_keys` (does not wipe cloud keys)
4. Seed `known_hosts` from `ssh-keyscan` of inventory IPs (plus optional extras)
5. Enforce `0700` / `0600` ownership on the lab user
6. Optional BatchMode SSH from each node to every other node

## Preconditions

- Ansible can already SSH to the fleet (cloud-init key, `bootstrap` lab user,
  or `ansible_ssh_private_key_file` in inventory). Password-only first hop:
  set `ansible_ssh_pass` in a **private** inventory/vault, not in this repo.
- Lab user exists (`strata` by default). `bootstrap` / cloud-init creates it.
- Keygen tasks use `become: false` on localhost so the key is not root-owned.

## Usage

```bash
# After clients exist in inventory.ini
ansible-playbook -i inventory.ini site.yml --tags ssh_mesh

# Rotate the shared key (re-copy to every node)
ansible-playbook -i inventory.ini site.yml --tags ssh_mesh \
  -e ssh_mesh_force_new_key=true
```

Skip node-to-node checks: `-e ssh_mesh_verify=false`.

## Inventory

```ini
[clients]
lab-client01 ansible_host=192.168.1.11
lab-client02 ansible_host=192.168.1.12
```

Extra addresses for `known_hosts` (second NIC; not BMC/IPMI):

```yaml
# group_vars or -e
ssh_mesh_extra_hosts:
  - 192.168.10.11
  - 192.168.10.12
```

## Variables

See `defaults/main.yml`.

| Variable | Default | Meaning |
|----------|---------|---------|
| `ssh_mesh_user` | `base_user` / `strata` | Account that owns `~/.ssh` |
| `ssh_mesh_inventory_group` | `clients` | Mesh membership |
| `ssh_mesh_key_comment` | `lab-mesh@example.com` | ssh-keygen `-C` |
| `ssh_mesh_key_path` | `{{ inventory_dir }}/files/ssh_mesh/id_rsa` | Controller copy of the shared key |
| `ssh_mesh_force_new_key` | `false` | Rotate key |
| `ssh_mesh_extra_hosts` | `[]` | Extra known_hosts scan targets |
| `ssh_mesh_verify` | `true` | Node-to-node BatchMode SSH |

The private key under `files/ssh_mesh/` is gitignored. Do not commit it.

Each run **replaces** the lab user's `known_hosts` with the scanned mesh set.

## Author / License

Karl Vietmeier — Apache 2.0
