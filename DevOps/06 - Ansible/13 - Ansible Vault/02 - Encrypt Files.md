# Encrypt Files

*Ansible › Ansible Vault*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-encrypt-files

Kartik was a platform engineer for a hospital chain in Hyderabad with 14 hospitals and one patient portal. The portal ran on 18 servers, all configured by Ansible. The team had already learnt about Vault, and `group_vars/production/vault.yml` was encrypted. Six secrets lived in it: the PostgreSQL password, the SMS gateway key, the SMTP password and three API tokens for lab partners.

One Tuesday a teammate needed to change the SMTP password. The quickest path seemed to be `ansible-vault decrypt`, edit the file, run the playbook, and commit. The re-encrypt step was forgotten. The plain file was pushed to the shared repository at 6:40 PM and sat there for three days until Kartik spotted readable passwords in a pull request diff. Worse, while checking, Kartik found the portal's TLS private key in `files/tls/portal.key`, never encrypted at all. Rotating six secrets and reissuing the certificate took two working days and a lot of calls with partner labs.

Nobody did anything unusual. The team simply had no safe habit for working with encrypted files. This lesson builds that habit.

![Map of this topic. A black header node reads Encrypt Files and points to six parts. What it means: whole file, one lock. Using them: group_vars and copy. Which files: secrets, keys and kubeconfigs. Reviewing in Git: textconv and a hook. Create, view, edit: the daily commands. Interview questions: what they really ask.](../images/ansible-encrypt-files/1796032331477-356202173.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Encrypting a File Means

> 💡 **In one line**
> 
> Encrypting a file with Ansible Vault replaces its entire content with AES256 ciphertext under a $ANSIBLE_VAULT header, so the file can be committed safely and Ansible decrypts it automatically whenever a playbook loads it with the right vault password.

With whole file encryption, nothing inside the file is readable: not the keys, not the values, not even how many variables there are. That is perfect for a file that holds only secrets, and it works for any file, including binary ones such as TLS keys or a Java keystore.

The trade off is review. A teammate looking at a pull request cannot tell which value changed. You will fix that later in this lesson with Git textconv.

One password unlocks the whole file, so group secrets by who needs them. If the staging team should never see production values, keep staging and production in separate vault files with separate passwords. The Vault Password topic later in this module shows how vault IDs make that comfortable on the command line.

---

## 2. Which Files to Encrypt

| File | Encrypt it? | Why |
|---|---|---|
| `group_vars/production/vault.yml` | Yes | Holds only secrets for that group |
| `host_vars/db1/vault.yml` | Yes | Secrets that belong to one host |
| `files/tls/portal.key` | Yes | A private key is a secret, even if it is not YAML |
| `files/kubeconfig-prod` | Yes | Gives full cluster access |
| `group_vars/production/vars.yml` | No | Normal settings should stay reviewable |
| Playbooks, tasks, templates | No | Logic must be readable; keep secrets in variables instead |

The common layout is a folder per group with two files: `vars.yml` in plain text and `vault.yml` encrypted. Ansible loads every file in `group_vars/production/` for hosts in the `production` group, so both are picked up with no extra configuration.

```plaintext
inventories/production/
  hosts.ini
  group_vars/
    production/
      vars.yml
      vault.yml
files/
  tls/
    portal.crt
    portal.key
```

*vault.yml and portal.key are encrypted. Everything else is plain text.*

---

## 3. Encrypting Existing and New Files

#### Encrypt a file that already exists

```bash
ansible-vault encrypt inventories/production/group_vars/production/vault.yml files/tls/portal.key
```

*encrypt works in place and accepts several files at once. All of them get the same password.*

```plaintext
New Vault password:
Confirm New Vault password:
Encryption successful
```

Run it on a file that is already encrypted and it stops instead of double encrypting. On ansible-core 2.21 the message is:

```plaintext
[ERROR]: input is already encrypted
```

If you want to keep the plain file and write the encrypted copy elsewhere, use `--output`. Be careful with this: the plain file is still on disk, so delete it afterwards.

```bash
ansible-vault encrypt secrets.plain.yml --output inventories/production/group_vars/production/vault.yml
shred -u secrets.plain.yml
```

#### Create a new encrypted file

When the file does not exist yet, `create` is safer because the plain text never touches your project folder. It asks for a new password and opens the editor named in `$EDITOR` (vi if nothing is set). When you save and quit, the file is written encrypted. It refuses to overwrite an existing file and tells you to use `edit`.

```bash
EDITOR=nano ansible-vault create inventories/staging/group_vars/staging/vault.yml
```

---

## 4. Viewing and Editing Safely

Most of your time with encrypted files goes into reading and changing them. Two commands cover both, and neither leaves a plain file in your repository.

```bash
ansible-vault view inventories/production/group_vars/production/vault.yml
```

*Prints the decrypted content to your terminal. The file is untouched.*

```plaintext
Vault password:
vault_db_password: Pg-Portal-2026
vault_sms_api_key: sms_live_xxxxxxxx
vault_smtp_password: Smtp-Portal-2026
```

```bash
ansible-vault edit inventories/production/group_vars/production/vault.yml
```

*The right way to change a secret. This is the step Kartik's teammate skipped.*

![How ansible-vault edit works, in two rows. Top row: you run ansible-vault edit. It decrypts to a temporary file. Your EDITOR opens it and you change values, highlighted in yellow. Bottom row: you save and quit, and it re-encrypts with a new salt, highlighted in yellow. Then the temporary file is removed and the repository file stays encrypted, shown in black.](../images/ansible-encrypt-files/1796032332229-872958252.png)

*edit does decrypt, change and re-encrypt as one step, so you cannot forget the last part.*

Because a new random salt is used every time, the whole ciphertext changes even if you edit one character. That is expected. If you open a file with edit and quit without changing anything, Ansible leaves the file as it was, so a quick look does not create a noisy commit. For a quick look, view is still the better habit.

> **Note**
> 
> If you use vim, a swap or backup file can hold the decrypted text while you edit. Many teams set `EDITOR` to vim with swap, backup and undo files turned off for vault work, or simply use nano.

---

## 5. Using Encrypted Files in Playbooks

You load encrypted files exactly like plain ones. Ansible notices the header and decrypts in memory. Here is Kartik's playbook for the portal TLS files.

```yaml
- name: Install the portal TLS certificate and key
  hosts: web
  become: true
  tasks:
    - name: Copy the certificate
      ansible.builtin.copy:
        src: files/tls/portal.crt
        dest: /etc/nginx/tls/portal.crt
        owner: root
        group: root
        mode: "0644"

    - name: Copy the private key, decrypted on the way
      ansible.builtin.copy:
        src: files/tls/portal.key
        dest: /etc/nginx/tls/portal.key
        owner: root
        group: root
        mode: "0600"
      no_log: true
      notify: Reload nginx

    - name: Load extra secrets for this environment
      ansible.builtin.include_vars:
        file: "secrets/{{ env_name }}.yml"

  handlers:
    - name: Reload nginx
      ansible.builtin.service:
        name: nginx
        state: reloaded
```

*tls.yml. Passes ansible-playbook --syntax-check.*

- **group_vars and host_vars:** encrypted files there load automatically for matching hosts.
- **copy:** the `decrypt` option is true by default, so a vaulted `src` lands on the server as the real key. The 0600 mode keeps it readable by root only.
- **include_vars and vars_files:** point them at an encrypted file and they decrypt it like any other.

```bash
ansible-playbook -i inventories/production tls.yml --ask-vault-pass
```

```plaintext
Vault password:

PLAY [Install the portal TLS certificate and key] ******************************

TASK [Copy the certificate] ****************************************************
ok: [web1]
ok: [web2]

TASK [Copy the private key, decrypted on the way] ******************************
changed: [web1]
changed: [web2]
```

*Shortened output from a two server staging run; the rest of the tasks and the recap follow.*

---

## 6. Reviewing Encrypted Files in Git

Out of the box, `git diff` on a vaulted file shows every hex line removed and added. Git can show the decrypted difference instead with a textconv driver. This only changes what you see locally; the committed file stays encrypted.

```bash
echo 'inventories/*/group_vars/*/vault.yml diff=ansible-vault' >> .gitattributes
git config diff.ansible-vault.textconv 'ansible-vault view'
export ANSIBLE_VAULT_PASSWORD_FILE=~/.ansible/portal_vault_pass.txt
git diff inventories/production/group_vars/production/vault.yml
```

*textconv needs the password without a prompt, so it reads it from the password file named in the environment variable.*

```plaintext
diff --git a/inventories/production/group_vars/production/vault.yml b/inventories/production/group_vars/production/vault.yml
index 3f2a9c1..8b7d4e0 100644
--- a/inventories/production/group_vars/production/vault.yml
+++ b/inventories/production/group_vars/production/vault.yml
@@ -1,3 +1,3 @@
 vault_db_password: Pg-Portal-2026
 vault_sms_api_key: sms_live_xxxxxxxx
-vault_smtp_password: Smtp-Portal-2026
+vault_smtp_password: Smtp-Portal-2026-Nov
```

Now block the mistake Kartik's team made. This pre-commit hook reads the *staged* copy of every vault file and TLS key and refuses the commit if it does not start with the vault header.

![Pre-commit check in two rows. Top row: git commit with vault.yml staged. The pre-commit hook reads the staged copy. A yellow decision node asks: is the first line $ANSIBLE_VAULT? Bottom row, two outcomes: No, in grey, the commit is blocked. Yes, in black, the commit goes through.](../images/ansible-encrypt-files/1796032333017-30994715.png)

*A ten line hook turns a forgotten re-encrypt into a blocked commit instead of a leak.*

```bash
#!/usr/bin/env bash
set -eu

status=0
while IFS= read -r file; do
  first_line=""
  IFS= read -r first_line < <(git show ":$file") || true
  case "$first_line" in
    "\$ANSIBLE_VAULT;"*) ;;
    *)
      echo "BLOCKED: $file is not vault encrypted. Run: ansible-vault encrypt $file"
      status=1
      ;;
  esac
done < <(git diff --cached --name-only --diff-filter=ACM | grep -E '(^|/)vault\.yml$|^files/tls/.*\.key$' || true)

exit "$status"
```

*Save as .git/hooks/pre-commit and run chmod +x on it. Passes shellcheck.*

```plaintext
BLOCKED: inventories/production/group_vars/production/vault.yml is not vault encrypted. Run: ansible-vault encrypt inventories/production/group_vars/production/vault.yml
```

> 💡 **Make the safe path the easy path**
> 
> People skip steps when they are in a hurry. edit removes the forgotten re-encrypt, textconv removes the need to decrypt for reviews, and the hook catches whatever still slips through.

---

## 7. Kartik's Fix, Step by Step

1. **Rotate first:** new PostgreSQL, SMS, SMTP and partner tokens, and a reissued TLS certificate, because the old values were in Git history.
2. **Encrypt the key:** `ansible-vault encrypt files/tls/portal.key`, and checked with `head -1`.
3. **Put new secrets in place:** `ansible-vault edit` on vault.yml, never decrypt.
4. **Add textconv:** committed `.gitattributes` and shared the one line `git config` command in the README.
5. **Install the hook:** every engineer copied the pre-commit script, and the CI pipeline ran the same check on pull requests.
6. **Ship it:** ran tls.yml and site.yml on all 18 servers in about 9 minutes.

A month later the SMTP password changed again. The teammate ran `ansible-vault edit`, the pull request showed a clean one line diff to reviewers who had the password, and nothing readable ever reached the repository.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| decrypt, edit, then forget to encrypt | Plain secrets get committed | Use ansible-vault edit for every change |
| Encrypting only YAML files | TLS keys and kubeconfigs stay readable | Encrypt any file that grants access |
| Using --output and leaving the plain file | The secret still sits in the working folder | Delete it, or use create from the start |
| Encrypting the whole vars file with every setting | Reviews become blind for normal changes | Split into vars.yml and vault.yml |
| Panicking when one edit changes every line | Thinking the file is corrupted | Expect it: a new salt each time; use textconv |

---

## 9. Common Myths

**✅ Pros**

- Reality: any file can be encrypted, including binary keys and keystores.
- Reality: edit re-encrypts for you, so you never need a manual decrypt to change a value.
- Reality: copy decrypts a vaulted src by default and writes the real file on the server.
- Reality: with textconv, reviewers who have the password see a normal readable diff.

**❌ Cons**

- Myth: Vault can only encrypt YAML variable files.
- Myth: you have to decrypt a file, change it and encrypt it again.
- Myth: copying a vaulted file sends ciphertext to the server.
- Myth: encrypted files make code review impossible.

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| encrypt versus create? | encrypt locks an existing file; create starts a new one in the editor |
| How do you change a vaulted value? | ansible-vault edit, which decrypts to a temp file and re-encrypts |
| Can you vault a TLS key? | Yes, then copy it with decrypt on by default and mode 0600 |
| Why does one edit change the whole file? | A random salt is used on every encryption |
| How do you stop plain secrets being committed? | A pre-commit or CI check for the $ANSIBLE_VAULT header |

#### A weak answer and a strong one

> I encrypt the file with ansible-vault and decrypt it when I need to change something.

> I keep secrets in a vault.yml next to a plain vars.yml in each group_vars folder, and encrypt keys and kubeconfigs too. I change values only with ansible-vault edit so nothing plain is ever written to the repository. For reviews we use a Git textconv driver with ansible-vault view, and a pre-commit hook plus a CI job reject any vault file that does not start with $ANSIBLE_VAULT. That hook was added after a teammate once committed a decrypted file.

---

## 11. Try This Today

About 20 minutes on any machine with ansible-core, Git and a free GitHub account if you want to push.

- **Lay out a project:** create `group_vars/lab/vars.yml` and `group_vars/lab/vault.yml` with fake values.
- **Encrypt:** run `ansible-vault encrypt group_vars/lab/vault.yml` and also encrypt a dummy `files/test.key`.
- **Change a value:** use `ansible-vault edit`, then `ansible-vault view` to confirm.
- **Copy the key:** write a play for `localhost` that copies `files/test.key` to `/tmp/test.key` and check the result is plain text.
- **Guard it:** add the textconv driver and the pre-commit hook, decrypt the file on purpose, and watch the commit get blocked.

---

## 12. Key Takeaways

- Whole file encryption hides everything in a file, which suits files that hold only secrets and binary keys.
- Use encrypt for existing files, create for new ones, and edit for every change.
- group_vars, include_vars, vars_files and copy all decrypt vaulted files automatically.
- A new salt on each save rewrites the whole file, so add a textconv driver for readable diffs.
- A pre-commit hook that checks for the $ANSIBLE_VAULT header stops plain secrets reaching the repository.
- Next up is **Encrypt Variables**, which shows how to encrypt a single value with encrypt_string and keep the rest of a file readable.
