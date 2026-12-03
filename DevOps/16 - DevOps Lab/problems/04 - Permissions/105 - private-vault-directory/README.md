# Set Up a Private Vault

**Topic:** Permissions · **Level 2** (Medium) · **Problem #105** · Full Access

Source: https://algorithmxlr8.io/solve-devops/private-vault-directory

## Task

Create a directory `~/vault` that only you can access (mode `700`) with a file `~/vault/token.txt` containing `abc123` that only you can read and write (mode `600`).

## Checks

Your answer passes when all of these are true:

- [ ] `vault` is a directory with mode `700`
- [ ] `vault/token.txt` holds `abc123`
- [ ] `vault/token.txt` has mode `600`

## Hints

<details><summary>Hint 1</summary>

`umask 077` makes new files `600` and new directories `700` automatically.

</details>

<details><summary>Hint 2</summary>

Or create them first and fix the modes with `chmod`.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📄 `README.txt` · mode `644` · 23 bytes

## Try it

```bash
./lab.sh start private-vault-directory
```
