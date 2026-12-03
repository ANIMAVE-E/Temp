# Decrypt Files

*Ansible › Ansible Vault*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-decrypt-files

Aarav was a DevOps engineer at a logistics company in Pune that ran a delivery tracking platform for 1,200 trucks. Everything was deployed with Ansible from a shared bastion host, where 11 engineers logged in as one common `ansible` user. The secrets for production lived in `group_vars/production/vault.yml`: seven values, including the PostgreSQL password, a Razorpay webhook secret and the Google Maps API key.

One evening payment webhooks started failing, and Aarav needed to compare the Razorpay webhook secret with the one in the Razorpay dashboard. The fastest thing that came to mind was `ansible-vault decrypt`. It worked, the mismatch was found in four minutes, and the incident was closed. The file was never encrypted again. For three days it sat in plain text on the bastion, readable by every engineer using that shared login, and the nightly backup job copied the whole `/opt/ansible` folder, plain file included, to an S3 bucket that 40 people could read.

A security review found it on day four. Rotating seven secrets took most of a week, mostly waiting on Razorpay and the Maps console approvals. Aarav did not need a decrypted file at all. This lesson shows what decrypt really does and the safer ways to get at plain text.

![Map of this topic. A black header node reads Decrypt Files and points to six parts. What decrypt does: ciphertext back to text. Inside playbooks: copy, unvault and no_log. Ways to read: view, stdout and in memory. A safe real decrypt: umask, mktemp and cleanup. The decrypt command: in place, output and errors. Interview questions: what they really ask.](../images/ansible-decrypt-files/1796032606603-327889561.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Decrypting a File Actually Does

> 💡 **In one line**
> 
> ansible-vault decrypt takes a file that starts with the $ANSIBLE_VAULT header, uses the vault password to turn its AES256 ciphertext back into the original content, and by default writes that plain text over the encrypted file on disk.

That last part is the one people forget. **decrypt** is a lasting change to the file. The encrypted version is gone, and the plain version stays until someone runs `ansible-vault encrypt` on it again. Git will show the file as modified, backup jobs will copy it, and anyone who can read the folder can read the secrets.

Most of the time you do not need that. You need to *see* a value, or you need Ansible to *use* it. Both can happen without a plain file ever landing on disk. Decrypting is still a normal, useful command, but it should be a deliberate choice, not a reflex.

---

## 2. Every Way to Get Plain Text

There are five ways to turn a vaulted file back into something readable. Only two of them write plain text to disk.

| Method | Plain text written to disk? | Use it when |
|---|---|---|
| `ansible-vault view file` | No, printed to the terminal | You only need to read a value |
| `ansible-vault decrypt file --output -` | No, sent to stdout | You pipe secrets into another tool |
| Running a playbook with the vault password | No, decrypted in memory | Ansible needs the value for a task |
| `ansible-vault decrypt file --output new.yml` | Yes, to a new file | A one time export; delete it after |
| `ansible-vault decrypt file` | Yes, over the original | You are moving off Vault for that file |

![Decision map. A black header node reads You need plain text, what is it for? It points to four choices in two rows. Read one value: use ansible-vault view. Feed another tool: use decrypt with output dash. Use it in a play: Ansible decrypts in memory, highlighted in yellow. Leave Vault for good: decrypt to a temp file, shown in grey because it is rare.](../images/ansible-decrypt-files/1796032608345-444770875.png)

*Start from what you need the plain text for. The answer is rarely a decrypted file.*

---

## 3. The decrypt Command in Practice

The outputs below come from an Ubuntu 24.04 bastion host running ansible-core 2.21. Your file paths will differ.

#### Decrypt in place

```bash
ansible-vault decrypt inventories/production/group_vars/production/vault.yml --vault-id prod@prompt
head -2 inventories/production/group_vars/production/vault.yml
```

*The file is rewritten as plain text. head shows the first two lines.*

```plaintext
Vault password (prod):
Decryption successful
vault_db_password: Pg-Fleet-2026
vault_razorpay_webhook_secret: whsec_xxxxxxxxxxxx
```

The message *Decryption successful* only appears when the output goes to a terminal, so do not rely on it in scripts. Check the exit code instead. On ansible-core 2.21 the decrypted file is written with mode 0600, but that only protects it from other Linux users. Everyone who logs in as the same user, every backup job and every `git add -A` can still read it.

#### Decrypt to a different file or to stdout

```bash
ansible-vault decrypt vault.yml --output /tmp/vault.plain.yml --vault-id prod@prompt
ansible-vault decrypt vault.yml --output - --vault-id prod@prompt | grep webhook
```

*With --output the original stays encrypted. A dash means stdout, which never touches disk.*

```plaintext
Vault password (prod):
vault_razorpay_webhook_secret: whsec_xxxxxxxxxxxx
```

> **Note**
> 
> `--output` overwrites the target file without asking. Point it at the wrong path and you silently replace whatever was there.

#### The two errors you will meet

Decrypting a file that is already plain text fails, which is a quick way to find files someone forgot to re-encrypt:

```plaintext
[ERROR]: Failed to decrypt 'group_vars/staging/vault.yml': Input is not vault encrypted data.
```

A wrong password, or a password for a different vault ID, fails like this. Nothing is written in either case.

```plaintext
[ERROR]: Failed to decrypt 'vault.yml': Decryption failed (no vault secrets were found that could decrypt).
```

---

## 4. Reading Secrets Without a Plain File

This is what Aarav should have done during the webhook incident. One command, nothing left behind.

```bash
ansible-vault view inventories/production/group_vars/production/vault.yml --vault-id prod@prompt | grep webhook
```

Single values encrypted with `encrypt_string` are a special case. The file itself is plain YAML with `!vault` blocks inside, so `ansible-vault decrypt` on the whole file fails with *Input is not vault encrypted data*. Ask Ansible to load the file and print one variable instead:

```bash
ansible localhost -m ansible.builtin.debug -a var=vault_smtp_password -e @group_vars/production/mail.yml --vault-id prod@prompt
```

```plaintext
Vault password (prod):
localhost | SUCCESS => {
    "vault_smtp_password": "Smtp-Fleet-2026"
}
```

You can also paste just the encrypted block, without the leading spaces, into `ansible-vault decrypt` on stdin. With no file name it reads stdin and writes the plain value to stdout.

---

## 5. Decryption Inside Playbooks

During a normal run you never decrypt anything by hand. Ansible spots the `$ANSIBLE_VAULT` header whenever it loads a file and decrypts it in memory.

![Run time decryption in two rows. Top row: ansible-playbook runs with a vault ID. It loads vault.yml and sees the $ANSIBLE_VAULT header. It decrypts in memory and no file is written, highlighted in yellow. Bottom row: copy with decrypt writes the real key on the target with mode 0600, highlighted in yellow. Finally, in black, the repository stays encrypted and plain text exists only where it is used.](../images/ansible-decrypt-files/1796032609404-288928439.png)

*Plain text exists in memory on the control node and in the final file on the target, nowhere else.*

Here is Aarav's playbook for the tracking API servers. It shows the three ways decryption appears inside a play.

```yaml
- name: Configure the tracking API
  hosts: api
  become: true
  vars_files:
    - vars/production-vault.yml
  tasks:
    - name: Install the TLS key, decrypted on the way
      ansible.builtin.copy:
        src: files/tls/tracking.key
        dest: /etc/nginx/tls/tracking.key
        owner: root
        group: root
        mode: "0600"
      no_log: true

    - name: Ship an encrypted backup copy without decrypting it
      ansible.builtin.copy:
        src: files/tls/tracking.key
        dest: /var/backups/tracking.key.vault
        owner: root
        group: root
        mode: "0600"
        decrypt: false

    - name: Write the webhook secret from a whole vaulted file
      ansible.builtin.copy:
        content: "{{ lookup('ansible.builtin.unvault', 'files/razorpay_webhook.txt') }}"
        dest: /etc/tracking/webhook.secret
        owner: tracking
        group: tracking
        mode: "0400"
      no_log: true
```

*tracking.yml. Passes ansible-playbook --syntax-check and yamllint.*

- **vars_files:** an encrypted vars file loads like a plain one. The values are decrypted only when a task uses them.
- **copy with decrypt:** `decrypt` is true by default, so a vaulted `src` arrives on the server as the real file.
- **decrypt: false:** copies the ciphertext as it is. Useful for backups or for handing a file to a system that has its own vault password.
- **unvault lookup:** reads a whole vaulted file and returns its plain content as a string, handy for keys and certificates in templates or `content`.
- **no_log:** stops the decrypted value showing in output when a task fails or runs with `-v`.

---

## 6. When a Real Decrypt Is the Right Call

Sometimes you truly need plain text on disk: moving secrets into AWS Secrets Manager, handing a certificate to a vendor, or retiring Vault for a file. Do it so the plain copy lives for seconds, in a private place, and cleans itself up even if the script fails halfway.

```bash
#!/usr/bin/env bash
set -euo pipefail
umask 077

src="$1"
secret_name="$2"

tmp="$(mktemp)"
trap 'shred -u "$tmp" 2>/dev/null || rm -f "$tmp"' EXIT

ansible-vault decrypt "$src" --output - --vault-id prod@prompt | yq -o=json '.' > "$tmp"
aws secretsmanager create-secret --name "$secret_name" --secret-string "file://$tmp"
echo "Stored $src as $secret_name"
```

*move-to-secrets-manager.sh. Passes shellcheck. Run it as ./move-to-secrets-manager.sh vault.yml prod/fleet/app.*

- **umask 077:** every file the script creates is readable by the owner only.
- **mktemp:** a random name in /tmp, outside the repository, so Git and the backup job never see it.
- **trap on EXIT:** removes the file on success, on error and on Ctrl+C.
- **--output -:** the decrypted YAML goes straight into yq, which turns it into JSON for Secrets Manager.

After the migration, delete the vault file from the repository in a normal commit. The old ciphertext stays in Git history, which is fine as long as the vault password is retired too.

---

## 7. Aarav's Fix, Step by Step

1. **Rotate:** all seven secrets, because the plain file had been on the bastion and in an S3 backup for three days.
2. **Clean up:** deleted the plain file and the backup object, and confirmed with `grep -rL '^\$ANSIBLE_VAULT' --include=vault.yml .` that no vault.yml was left unencrypted.
3. **Change the habit:** a one page runbook saying view for reading, edit for changing, decrypt only through the migration script.
4. **Stop the shared login:** each engineer got a personal account on the bastion, so a 0600 file really is private.
5. **Exclude the working copy:** the backup job now skips `/opt/ansible`, since the real source is Git.
6. **Add a check:** a CI job runs `ansible-vault view` on every vault file with the CI password, so a plain or corrupted file fails the pipeline.

Two weeks later the Maps API key needed checking during another incident. Aarav ran `ansible-vault view` piped to grep, had the answer in under a minute, and nothing new existed on disk afterwards.

> 💡 **The question to ask first**
> 
> Before typing decrypt, ask who needs the plain text: you, another tool or Ansible. You need view, a tool needs stdout, and Ansible does it in memory by itself. A decrypted file is only for the rare job where none of these fit.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Decrypting just to read a value | A plain file stays on disk and gets copied | Use ansible-vault view, piped to grep if needed |
| Decrypting to change a value | Easy to forget the re-encrypt step | Use ansible-vault edit |
| Running decrypt on an encrypt_string file | Input is not vault encrypted data | Print the variable with the debug module |
| --output inside the repository | The plain copy gets committed or backed up | Use stdout or mktemp outside the repo |
| Trusting the success message in scripts | It only prints on a terminal | Check the exit code |

---

## 9. Common Myths

**✅ Pros**

- Reality: Ansible decrypts in memory during a run, so playbooks never need a decrypted file.
- Reality: view and decrypt to stdout give you plain text with nothing written to disk.
- Reality: mode 0600 does not help when many people share one login or a backup copies the folder.
- Reality: copy with decrypt false sends the ciphertext exactly as it is.

**❌ Cons**

- Myth: you must decrypt vault files before running a playbook.
- Myth: reading a secret means decrypting the file.
- Myth: a decrypted file is safe because Ansible makes it private.
- Myth: copy always decrypts vaulted files, whether you want it or not.

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| decrypt versus view? | decrypt rewrites the file as plain text; view only prints it |
| How do you read a secret in an encrypt_string file? | debug the variable with -e @file and the vault password |
| Does a playbook need decrypted files? | No, Ansible decrypts in memory when it loads them |
| How do you copy a vaulted file without decrypting it? | copy with decrypt: false |
| You must export secrets to another system. How? | decrypt to stdout or a mktemp file with umask 077 and a cleanup trap |

#### A weak answer and a strong one

> I use ansible-vault decrypt to open the file and then encrypt it again when I am done.

> I almost never run decrypt. To read a value I use ansible-vault view piped to grep, to change one I use edit, and during runs Ansible decrypts in memory. For a one time export, like moving secrets into AWS Secrets Manager, I decrypt to stdout through a small script with umask 077, a mktemp file and a trap that removes it. I learned this after a decrypted file on a shared bastion ended up in an S3 backup.

---

## 11. Try This Today

About 15 minutes on any machine with ansible-core, including WSL or a free tier cloud instance. No real secrets needed.

- **Encrypt a test file:** write two fake values to `vault.yml` and run `ansible-vault encrypt vault.yml`.
- **Read it safely:** run `ansible-vault view vault.yml` and `ansible-vault decrypt vault.yml --output -`, then check with `head -1 vault.yml` that it is still encrypted.
- **Decrypt for real:** run `ansible-vault decrypt vault.yml`, look at `git status` if it is in a repo, then encrypt it again.
- **Try encrypt_string:** create a variable with `ansible-vault encrypt_string`, see decrypt fail on the file, then print it with the debug module.
- **Copy both ways:** write a localhost play that copies the vaulted file with and without `decrypt: false` and compare the results.

---

## 12. Key Takeaways

- ansible-vault decrypt writes plain text over the file by default, and it stays that way until you encrypt again.
- To read a value use view; to feed another tool use decrypt with --output -; to change a value use edit.
- Playbooks never need decrypted files, because Ansible decrypts in memory and copy decrypts on the way to the target.
- Files built with encrypt_string cannot be decrypted as a whole; print the variable with the debug module.
- When a real decrypt is needed, use umask 077, a mktemp file outside the repo and a trap that removes it.
- Next up is **Vault Password**, which covers every way to give Ansible the password, from a prompt to a script that fetches it from a secret manager.
