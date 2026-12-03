# Vault Password

*Ansible › Ansible Vault*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-vault-password

Saanvi was a platform engineer at an insurance tech startup in Chennai. Ansible managed 64 servers across dev, staging and production, and 38 vaulted files held every secret the company had: database passwords, payment gateway keys, the SMS provider token. All 38 were locked with one vault password, `Insure@2023`, first shared in a team chat with 23 members and then saved as `~/.vault_pass` on nine laptops and three CI runners.

In March a contractor who had worked on the dev environment left the company. The contractor had never touched production, but the password opened production files too, so it had to change. Saanvi spent a Saturday decrypting and re-encrypting 38 files by hand, then logging in to each CI runner to replace the password file. One runner was missed, and Monday's production deploy failed at 10:15 AM with a decryption error while a release for 2 lakh policy holders waited.

The encryption was never the weak point. The password was guessable, shared everywhere and impossible to rotate quickly. This lesson fixes all three.

![Map of this topic. A black header node reads Vault Password and points to six parts. What it is: one key for many files. Vault IDs: one password per environment. Ways to supply it: prompt, file and config. CI and rotation: secrets, scripts and rekey. Password scripts: fetch from a secret manager. Interview questions: what they really ask.](../images/ansible-vault-password/1796032799339-961723411.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Vault Password Is

> 💡 **In one line**
> 
> The vault password is the single shared secret from which Ansible Vault derives the AES256 encryption key, so anyone who has it can read every file and value encrypted with it, and anyone without it sees only ciphertext.

Vault uses symmetric encryption: the same password encrypts and decrypts. Ansible stretches the password into a key with PBKDF2 and a random salt, which slows down guessing, but a short or common password like `Insure@2023` can still fall to a dictionary attack against a leaked file. A long random value cannot.

```bash
openssl rand -base64 32
```

*Generates a 32 byte random password. Use something like this instead of a human made password.*

```plaintext
q7Vt2bXl0n8YfJ3mKc6sR1wPzA9eHdG4uLqT5oNiBxE=
```

Because one password unlocks everything encrypted with it, the real questions are where it lives, who can get it and how fast you can change it. The rest of this lesson answers those.

---

## 2. Ways to Give Ansible the Password

Every Ansible command that reads vaulted content accepts the password the same ways. These work on ansible-core 2.21, the version used for every output in this lesson.

| Method | Example | Best for |
|---|---|---|
| Prompt | `--ask-vault-pass` or `-J` | A person running a playbook by hand |
| Password file | `--vault-password-file ~/.vault/prod` | A laptop with one environment |
| Environment variable | `ANSIBLE_VAULT_PASSWORD_FILE=~/.vault/prod` | Tools like Git textconv that cannot prompt |
| ansible.cfg | `vault_password_file` under `[defaults]` | A project where everyone uses the same path |
| Vault ID | `--vault-id prod@prompt` or `prod@script` | Several environments, CI, secret managers |

#### Password files done properly

```bash
mkdir -p ~/.vault && chmod 700 ~/.vault
(umask 077 && openssl rand -base64 32 > ~/.vault/prod)
ls -l ~/.vault/prod
ansible-playbook -i inventories/production site.yml --vault-password-file ~/.vault/prod
```

*umask 077 in a subshell makes the file owner only from the moment it is created.*

```plaintext
-rw------- 1 saanvi saanvi 45 Nov 30 10:02 /home/saanvi/.vault/prod
```

Keep password files **outside** the repository. If the project does keep one inside for local use, add it to `.gitignore` before anything else. Ansible strips the trailing newline, so a file written with `echo` works.

> **Note**
> 
> If a password file has the executable bit set, Ansible runs it as a script instead of reading it. A plain text file with `chmod +x` fails with *Exec format error ... If this is not a script, remove the executable bit from the file*.

---

## 3. Password Scripts: Fetch, Never Store

Any executable passed as a password file is run, and whatever it prints to stdout becomes the password. That means the password can live in a proper secret manager and never sit on disk at all.

The simplest script reads an environment variable, which CI systems fill from their masked secrets:

```bash
#!/usr/bin/env bash
set -eu
printf '%s\n' "${ANSIBLE_VAULT_PASSWORD:?ANSIBLE_VAULT_PASSWORD is not set}"
```

*scripts/vault-pass.sh. Passes shellcheck. If the variable is missing, the script exits non zero and Ansible stops.*

If a script's name ends in `-client` (with or without an extension), Ansible also passes `--vault-id LABEL` to it. One client script can then serve every environment. Saanvi's version reads the password from AWS Secrets Manager using the AWS CLI and the server's IAM role:

```python
#!/usr/bin/env python3
import argparse
import subprocess
import sys


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--vault-id", default="default")
    label = parser.parse_args().vault_id
    result = subprocess.run(
        [
            "aws", "secretsmanager", "get-secret-value",
            "--secret-id", f"ansible/vault/{label}",
            "--query", "SecretString",
            "--output", "text",
        ],
        capture_output=True,
        text=True,
    )
    if result.returncode != 0:
        sys.stderr.write(f"could not read vault password for {label}\n")
        return 1
    print(result.stdout.strip())
    return 0


if __name__ == "__main__":
    sys.exit(main())
```

*scripts/vault-client.py. Compiles cleanly with python3 -m py_compile. Make it executable with chmod +x.*

![Password script flow in two rows. Top row: you run a playbook with vault ID prod and the client script. Ansible runs the script with --vault-id prod. The script asks AWS for the ansible/vault/prod secret, highlighted in yellow. Bottom row: the script prints the password to stdout only, highlighted in yellow. Ansible decrypts the prod files in memory, shown in black.](../images/ansible-vault-password/1796032800266-906527280.png)

*The password travels from the secret manager to Ansible's memory without ever becoming a file.*

If the script fails, Ansible stops before running any task and shows the script's exit code:

```plaintext
[ERROR]: Vault password script /opt/ansible/scripts/vault-pass.sh returned non-zero (1): None
```

---

## 4. Vault IDs: One Password per Environment

A vault ID is a label attached to a password, written as `label@source`. The source can be `prompt`, a file or a script. When you encrypt with a label, the label is written into the header, so anyone can see which password a file needs.

```bash
ansible-vault encrypt --vault-id dev@prompt inventories/dev/group_vars/dev/vault.yml
ansible-vault encrypt --vault-id prod@scripts/vault-client.py inventories/production/group_vars/production/vault.yml
head -1 inventories/*/group_vars/*/vault.yml
```

```plaintext
New vault password (dev):
Confirm new vault password (dev):
Encryption successful
Encryption successful
==> inventories/dev/group_vars/dev/vault.yml <==
$ANSIBLE_VAULT;1.2;AES256;dev

==> inventories/production/group_vars/production/vault.yml <==
$ANSIBLE_VAULT;1.2;AES256;prod
```

*Format 1.2 means the header carries a label.*

You can pass several vault IDs to one run. Ansible tries the password whose label matches first, then the others. To make it use only the matching label, set `vault_id_match = True`. When encrypting with several IDs loaded, tell Ansible which one to use, or it refuses:

```plaintext
[ERROR]: The vault-ids dev,prod are available to encrypt. Specify the vault-id to encrypt with --encrypt-vault-id
```

Saanvi put the IDs in the project's `ansible.cfg` so nobody has to type them:

```plaintext
[defaults]
vault_identity_list = dev@scripts/vault-client.py, prod@scripts/vault-client.py
vault_encrypt_identity = dev
vault_id_match = True
```

*ansible.cfg. New files are encrypted with dev unless someone passes --encrypt-vault-id prod on purpose.*

---

## 5. The Vault Password in CI

In GitHub Actions the password is a secret on the `production` environment, exposed only as an environment variable to the one step that needs it. The `vault-pass.sh` script turns it into a password without writing a file.

```yaml
name: Deploy production

on:
  push:
    branches: [main]

permissions:
  contents: read

jobs:
  deploy:
    runs-on: ubuntu-24.04
    environment: production
    steps:
      - uses: actions/checkout@v4

      - name: Install Ansible
        run: pipx install ansible-core

      - name: Run the playbook
        env:
          ANSIBLE_VAULT_PASSWORD: ${{ secrets.ANSIBLE_VAULT_PASSWORD_PROD }}
        run: >-
          ansible-playbook -i inventories/production site.yml
          --vault-id prod@scripts/vault-pass.sh
```

*.github/workflows/deploy.yml. Passes actionlint. SSH key setup is left out to keep the focus on the vault password.*

- **environment: production:** the secret is only released to jobs for that environment, which can require an approval.
- **env on one step:** the password is not visible to checkout or install steps.
- **no echo to a file:** GitHub masks the value in logs, and nothing is left on the runner.

---

## 6. Rotating the Password with rekey

`ansible-vault rekey` changes the password on encrypted files without ever writing plain text. It takes the old password, the new one and any number of files.

```bash
ansible-vault rekey --vault-id prod@old.txt --new-vault-id prod@new.txt inventories/production/group_vars/production/vault.yml files/tls/portal.key
```

```plaintext
Rekey successful
```

Two limits to know. rekey works on whole encrypted files only; a YAML file with `encrypt_string` values fails with *Input is not vault encrypted data*, so those values must be encrypted again with the new password. And rotation is only finished when every place that holds the old password has the new one.

![Rotation flow in two rows. Top row: fetch the old password into a private temp directory. Generate a new one with openssl rand -base64 32. Rekey every prod file with no plain text written, highlighted in yellow. Bottom row: store the new password in Secrets Manager. Commit and update CI, shown in black, after which the old password is dead.](../images/ansible-vault-password/1796032801121-89869622.png)

*Rotation as one script: the files and the secret manager change together.*

```bash
#!/usr/bin/env bash
set -euo pipefail
umask 077

label="${1:?usage: rotate-vault.sh LABEL}"
workdir="$(mktemp -d)"
trap 'rm -rf "$workdir"' EXIT

aws secretsmanager get-secret-value --secret-id "ansible/vault/$label" \
  --query SecretString --output text > "$workdir/old"
openssl rand -base64 32 > "$workdir/new"

grep -rl --null "^\$ANSIBLE_VAULT;1.2;AES256;$label\$" inventories files \
  | xargs -0 ansible-vault rekey --vault-id "$label@$workdir/old" --new-vault-id "$label@$workdir/new"

aws secretsmanager put-secret-value --secret-id "ansible/vault/$label" \
  --secret-string "file://$workdir/new"
echo "Rekeyed every $label file. Commit, then update the CI secret."
```

*scripts/rotate-vault.sh. Passes shellcheck. It finds files by the label in their header, so dev files are never touched when rotating prod.*

---

## 7. Saanvi's Fix, Step by Step

1. **Split by environment:** new random passwords for dev, staging and prod, each stored in AWS Secrets Manager as `ansible/vault/LABEL`.
2. **Re-encrypt with labels:** rekeyed the 38 files into their own vault IDs, so production files now start with `;prod`.
3. **Remove copies:** deleted every `~/.vault_pass` and the old chat message, and pointed `ansible.cfg` at the client script.
4. **Limit access:** an IAM policy lets only the platform team and the production runner role read `ansible/vault/prod`.
5. **Fix CI:** moved the password into a GitHub environment secret used through `vault-pass.sh`.
6. **Make rotation boring:** committed `rotate-vault.sh` and wrote it into the offboarding checklist.

In August another engineer moved to a different company. Saanvi ran `./scripts/rotate-vault.sh dev`, opened a pull request with the rekeyed files, updated one CI secret, and was done in 12 minutes. Production was never touched, because the dev password could not open it.

> 💡 **Design for the day it leaks**
> 
> Assume the password will leak one day. With one password per environment, a leak is limited to that environment, and with a rotation script, fixing it takes minutes instead of a weekend.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| A short human password | A leaked file can be brute forced | Use openssl rand -base64 32 |
| One password for every environment | A dev leak exposes production | Use a vault ID per environment |
| Password file inside the repo | One git add -A leaks everything | Keep it in ~/.vault or fetch it with a script |
| chmod +x on a plain password file | Ansible tries to run it and fails | Executable only for real scripts |
| Rotating by decrypt and encrypt | Plain files on disk and missed copies | Use rekey and one rotation script |

---

## 9. Common Myths

**✅ Pros**

- Reality: a password script lets the password stay in a secret manager and never touch disk.
- Reality: rekey changes the password on many files in one command with no plain text step.
- Reality: vault IDs give each environment its own password in the same repository.
- Reality: CI secrets plus a script that reads an environment variable work without any prompt.

**❌ Cons**

- Myth: the vault password must be saved in a file somewhere.
- Myth: changing the vault password means decrypting every file first.
- Myth: one repository can only have one vault password.
- Myth: Vault cannot be used in CI because it asks for a password.

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you pass the vault password in CI? | CI secret as an env var, read by an executable password script |
| What is a vault ID? | A label@source pair; the label is stored in the 1.2 header |
| What is a client script? | A script ending in -client that receives --vault-id LABEL |
| How do you rotate the vault password? | ansible-vault rekey with old and new IDs, then update every source |
| Why separate passwords per environment? | Limits the blast radius and who can read production |

#### A weak answer and a strong one

> We keep the vault password in a .vault_pass file and pass it with --vault-password-file.

> Each environment has its own random vault password in AWS Secrets Manager, and files carry the label in their header. Laptops and CI use a -client script that fetches the password for the label Ansible passes, so it never sits on disk. In GitHub Actions the prod password is an environment secret read by a small script. Rotation is one script that runs rekey on every file with that label and updates Secrets Manager. We built this after rotating one shared password took a whole weekend.

---

## 11. Try This Today

About 20 minutes with ansible-core on any machine. No cloud account needed.

- **Two passwords:** create `~/.vault/dev` and `~/.vault/prod` with `openssl rand -base64 32` under `umask 077`.
- **Two files:** encrypt a dev and a prod file with `--vault-id dev@~/.vault/dev` and `--vault-id prod@~/.vault/prod`, then check the headers with `head -1`.
- **A script:** write `vault-pass.sh`, export `ANSIBLE_VAULT_PASSWORD` and view the dev file through the script.
- **A config:** add `vault_identity_list` to an `ansible.cfg` and view both files with no flags.
- **Rotate:** make a new prod password and run `ansible-vault rekey`; confirm the old password no longer works.

---

## 12. Key Takeaways

- The vault password unlocks everything encrypted with it, so make it long, random and stored in one controlled place.
- Supply it by prompt, password file, environment variable, ansible.cfg or vault ID; never commit it.
- Executable password files are run, and a -client script also receives the vault ID label.
- Vault IDs give each environment its own password and are written into the 1.2 header.
- ansible-vault rekey rotates passwords without plain text; a rotation script makes it a 10 minute job.
- Next up is **Secrets Management**, which steps back to the whole lifecycle of secrets and where Vault fits next to external secret managers.
