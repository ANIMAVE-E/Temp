# Fix SSH Key Permissions

**Topic:** Permissions · **Level 2** (Medium) · **Problem #110** · Full Access

Source: https://algorithmxlr8.io/solve-devops/fix-ssh-key-permissions

## Task

SSH refuses to use your key: `Permissions 0644 for '~/.ssh/id_ed25519' are too open`. Set the standard safe permissions:

- `~/.ssh` directory: `700`
- private key `id_ed25519`: `600`
- public key `id_ed25519.pub`: `644`
- `authorized_keys`: `600`
- `config`: `600`

## Checks

Your answer passes when all of these are true:

- [ ] `.ssh` is `700`
- [ ] `id_ed25519` is `600`
- [ ] `id_ed25519.pub` is `644`
- [ ] `authorized_keys` and `config` are `600`

## Hints

<details><summary>Hint 1</summary>

SSH ignores private keys and `authorized_keys` that other users can read or write.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `.ssh` · mode `755`
📄 `.ssh/id_ed25519.pub` · mode `644` · 2 bytes
📄 `.ssh/id_ed25519` · mode `644` · 2 bytes
📄 `.ssh/authorized_keys` · mode `666` · 2 bytes
📄 `.ssh/config` · mode `664` · 2 bytes

## Try it

```bash
./lab.sh start fix-ssh-key-permissions
```
