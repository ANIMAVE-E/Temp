# What is Vault?

*Ansible › Ansible Vault*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-what-is-vault

Vanya was the only DevOps engineer at a direct to consumer skincare brand in Jaipur. The store ran on 22 EC2 servers, and every server was set up by one Ansible repository on GitHub. Inside it sat `group_vars/production.yml`, and in that file, in plain text, were the MySQL root password, the Razorpay key secret, the SMTP password and an AWS access key used for nightly S3 backups. The repository was private, so nobody worried.

Then a freelancer hired for two weeks cloned the repository and pushed a copy to a personal public GitHub account to show in a portfolio. Eleven hours later, the AWS key was used to start 30 GPU instances in a region the company had never used. By the time the billing alert fired, the bill had crossed ₹2.6 lakh. Vanya then spent two full days rotating nine secrets across 22 servers, the payment gateway and the mail provider.

The leak was not really the freelancer's fault. The secrets were readable by anyone who could read the repository. Ansible already ships a tool that fixes exactly this, and it is called **Ansible Vault**.

![Map of this topic. A black header node reads What is Vault? and points to six parts. What Vault is: built into Ansible. Running playbooks: passing the password. Why secrets leak: plain text in Git. What it misses: logs and output. How it encrypts: AES256 with one password. Interview questions: what they really ask.](../images/ansible-what-is-vault/1796032165937-940578018.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Ansible Vault Actually Is

> 💡 **In one line**
> 
> Ansible Vault is the encryption feature built into Ansible that turns files or single variable values into AES256 ciphertext, so secrets can live in your repository and Ansible decrypts them in memory at run time when you give it the vault password.

Vault is not a separate server and not something you install. It comes with `ansible-core` as the `ansible-vault` command, and every Ansible command such as `ansible-playbook` already knows how to read vaulted data. You encrypt a file once, commit it, and from then on Git, GitHub, laptops and backups only ever see unreadable hex.

You can encrypt two kinds of things. A **whole file**, such as `group_vars/production/vault.yml` or a TLS private key, and a **single value** inside an otherwise normal YAML file. The next two topics cover each one in depth. This topic is about the idea and how it works.

> **Note**
> 
> Ansible Vault and HashiCorp Vault are two different products that happen to share a name. Ansible Vault encrypts files in your repository. HashiCorp Vault is a separate secrets server. Interviewers love to check whether you know the difference.

|  | Ansible Vault | HashiCorp Vault | AWS Secrets Manager |
|---|---|---|---|
| Where secrets live | Encrypted files in your Ansible repository | A Vault server you run, or HCP Vault | A managed AWS service in your account |
| Extra setup | None, ships with ansible-core | Run and operate a cluster | Create secrets, pay per secret per month |
| Access control | Anyone with the password reads that vault | Fine grained policies per path | IAM policies per secret |
| Rotation | Manual: change the value and re-encrypt | Dynamic, short lived secrets | Scheduled rotation, often with Lambda |
| Used from Ansible | Built in | community.hashi_vault collection | amazon.aws collection lookups |

---

## 2. Why Plain Text Secrets Hurt

A secret in a Git repository is not in one place. It is in every clone, every fork, every CI runner cache, every laptop backup and every old commit. Deleting the line later does not help, because Git history still has it.

| Where a plain secret leaks from | How it happens |
|---|---|
| Forks and copies | Someone pushes the repository to a public account, as with Vanya's freelancer |
| Git history | The password was removed from the file, but `git log -p` still shows it |
| Laptops | A stolen or shared laptop has a full clone of the repository |
| CI systems | Pipeline caches and artifacts keep copies of the checked out code |

With Vault, all of these copies contain ciphertext. Without the vault password, a leaked repository is a pile of hex. That is the whole point: you protect one password instead of every copy of the repository.

---

## 3. How Vault Encrypts Data

Vault uses symmetric encryption, which means the same password encrypts and decrypts. Here is what happens inside when you run `ansible-vault encrypt`.

![Encryption flow from top to bottom. A white node: the vault password, typed or read from a file. A white node: PBKDF2 plus a random salt, where the password becomes keys. A yellow node: AES256 encrypts the content and HMAC SHA256 seals it against tampering. A black node at the bottom: a text file of hex with the header $ANSIBLE_VAULT;1.1;AES256.](../images/ansible-what-is-vault/1796032166877-597070567.png)

*One password becomes encryption keys, and the output is still a normal text file that Git can store.*

- **Key derivation:** Ansible runs the password through PBKDF2 with SHA256 and a fresh random salt to produce the encryption key and an HMAC key.
- **Encryption:** the content is encrypted with AES256 (in CTR mode), so it is unreadable without the key.
- **Integrity:** an HMAC SHA256 is stored with the data. If anyone changes even one character of the ciphertext, decryption fails instead of returning garbage.
- **Encoding:** salt, HMAC and ciphertext are written as hex in 80 character lines under a one line header.

This is what Vanya's file looks like after encryption. The commands were run on Ubuntu 24.04 with ansible-core 2.21; the hex will be different every time because the salt is random.

```bash
ansible-vault encrypt group_vars/production/vault.yml
head -3 group_vars/production/vault.yml
```

*Encrypt the file in place, then look at the first three lines.*

```plaintext
New Vault password:
Confirm New Vault password:
Encryption successful
$ANSIBLE_VAULT;1.1;AES256
33633764613361396138653233333865623863636134613664643532323862333536323136343833
3237303337393365366136373931366437373130643130620a623436653765363564383032383066
```

The header has three parts separated by semicolons: the marker `$ANSIBLE_VAULT`, the format version `1.1` and the cipher `AES256`. When you use a vault ID label, the version becomes `1.2` and the label is added at the end, for example `$ANSIBLE_VAULT;1.2;AES256;prod`. Ansible looks for this header to decide whether something needs decrypting.

---

## 4. The ansible-vault Commands

Everything you do with Vault goes through seven subcommands. You will use the first five every week.

| Command | What it does | Typical use |
|---|---|---|
| `ansible-vault create file.yml` | Opens your editor and saves the new file encrypted | Starting a fresh secrets file |
| `ansible-vault encrypt file.yml` | Encrypts an existing plain file in place | Locking down a file that already exists |
| `ansible-vault view file.yml` | Prints the decrypted content, file stays encrypted | Checking a value |
| `ansible-vault edit file.yml` | Decrypts to a temporary file, opens the editor, re-encrypts on save | Changing a secret safely |
| `ansible-vault encrypt_string` | Encrypts one value and prints a `!vault` block | One secret inside a normal YAML file |
| `ansible-vault decrypt file.yml` | Writes the plain text back to disk | Rarely; moving away from Vault |
| `ansible-vault rekey file.yml` | Re-encrypts with a new password | Rotating the vault password |

```bash
ansible-vault view group_vars/production/vault.yml
```

*View asks for the password and prints the plain content to your terminal only.*

```plaintext
Vault password:
db_password: Pr0d-Mysql-2026
razorpay_key_secret: rzp_live_xxxxxxxxxxxx
```

---

## 5. Running a Playbook With Vaulted Data

You do not change your playbooks to use Vault. A task still says `{{ db_password }}`. The only change is that you hand Ansible the password when you run it.

![Run time flow in two rows. Top row: you run ansible-playbook. Ansible loads production/vault.yml. It sees the $ANSIBLE_VAULT header, highlighted in yellow. Bottom row: it decrypts the content in memory on the control node, highlighted in yellow. Then tasks get the values while the copy on disk stays encrypted, shown in black.](../images/ansible-what-is-vault/1796032167986-375530485.png)

*Decryption happens in memory on the control node. The file in your repository never changes.*

```bash
ansible-playbook -i inventories/production site.yml --ask-vault-pass
ansible-playbook -i inventories/production site.yml --vault-password-file ~/.vault_pass.txt
```

*Type the password when asked, or point Ansible at a file that holds it. The second form is what CI pipelines use.*

If you forget the password option, Ansible stops before running any task. On ansible-core 2.21 the error looks like this; older releases start the line with `ERROR!` instead.

```plaintext
PLAY [Configure web servers] ****************************************************
[ERROR]: Attempting to decrypt but no vault secrets found.
```

Password files and vault IDs get their own topic later in this module.

---

## 6. What Vault Does Not Protect

Vault protects secrets *at rest* in files. Once Ansible decrypts a value, it is an ordinary string, and it can leak in other ways.

- **Task output:** a `debug` task, a failed module or `-vvv` output can print the real value. Add `no_log: true` to tasks that handle secrets.
- **Managed nodes:** the value is sent to the server so the module can use it. If a template writes it into `/etc/app/.env`, it is plain text on that server, so set strict file permissions.
- **The password itself:** anyone with the vault password can read every secret in that vault. Keep it in a password manager or your CI secret store, never in the repository.
- **Old commits:** encrypting a file today does not clean the plain text copy in yesterday's commits. Rotate any secret that was ever committed in plain text.

```yaml
- name: Create the app database user
  community.mysql.mysql_user:
    name: shop_app
    password: "{{ db_password }}"
    priv: "shop.*:ALL"
    state: present
  no_log: true
```

*no_log stops Ansible from printing this task's arguments and results, including the password.*

> 💡 **Think of it like a locker**
> 
> Vault is a strong locker for secrets stored in your repository. It does nothing once you take the secret out and use it. Encrypted in Git and careless in logs is still a leak.

---

## 7. Vanya's Repository, Fixed Properly

After rotating every leaked secret, Vanya spent one afternoon moving the project to Vault. These are the exact steps.

1. **Split the file:** moved the four secrets out of `group_vars/production.yml` into a new `group_vars/production/vault.yml`, and the normal settings into `group_vars/production/vars.yml`.
2. **Encrypt:** ran `ansible-vault encrypt group_vars/production/vault.yml` with a 32 character random password.
3. **Store the password:** saved it in the team password manager and in the GitHub Actions secret used by the deploy pipeline.
4. **Protect output:** added `no_log: true` to the MySQL, SMTP and backup tasks.
5. **Verify:** ran `head -1 group_vars/production/vault.yml` and saw the `$ANSIBLE_VAULT;1.1;AES256` header before committing.
6. **Rotate again:** because the old values were in Git history, every secret was replaced with a new one, not just encrypted.

Two months later another contractor joined. Vanya gave read access to the repository but not the vault password. The contractor could see every task, template and setting, and the secrets file was just hex.

---

## 8. Common Myths

**✅ Pros**

- Reality: Vault ships with ansible-core; there is nothing to install or run.
- Reality: AES256 with a strong password is safe to commit, even to a repository many people can read.
- Reality: playbooks stay the same; only the run command gets a password option.
- Reality: Vault protects files at rest; no_log and file permissions protect values in use.

**❌ Cons**

- Myth: Ansible Vault is the same as HashiCorp Vault and needs a server.
- Myth: encrypted secrets must never go into Git, private repository or not.
- Myth: using Vault means rewriting tasks and templates.
- Myth: once a file is vaulted, the secret can never show up in logs.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Encrypting a secret that was already committed in plain text | Git history still has the real value | Rotate the secret, then commit only the encrypted version |
| Committing the vault password file | The lock and the key sit in the same repository | Add it to .gitignore and keep it in a password manager |
| Using a short or shared password like company@123 | The vault can be brute forced offline | Use a long random password from a generator |
| Printing secrets with debug while testing | The value ends up in CI logs | Use no_log: true and print only lengths or checks |
| Mixing up Ansible Vault and HashiCorp Vault | Wrong answers in interviews and wrong tool choices | Remember: files in the repo versus a separate secrets server |

---

## 10. Interview Questions on This Topic

Vault questions come up in almost every Ansible interview, usually right after inventories and variables.

| Question | What a strong answer includes |
|---|---|
| What is Ansible Vault? | Built in AES256 encryption for files and values, decrypted in memory at run time |
| How does a playbook get the password? | --ask-vault-pass, --vault-password-file or --vault-id |
| How does Ansible know a file is encrypted? | The $ANSIBLE_VAULT header with version and cipher |
| Is a vaulted value safe in logs? | No; use no_log and protect files written on managed nodes |
| Ansible Vault or HashiCorp Vault? | Repo encryption versus a central server with policies and dynamic secrets |

#### A weak answer and a strong one

> Ansible Vault is used to store passwords securely in Ansible.

> Ansible Vault is the encryption built into ansible-core. It encrypts whole files or single values with AES256, using keys derived from a vault password, and writes them with a $ANSIBLE_VAULT header. At run time I pass --vault-password-file from the CI secret store, and Ansible decrypts in memory. It does not hide values in output, so tasks that touch secrets get no_log. In my last project I moved four production secrets into an encrypted group_vars vault.yml and rotated them because the old ones were in Git history.

The strong answer covers how it works, what it misses and ends with real work, which invites follow ups the candidate can handle.

---

## 11. Try This Today

This takes about 15 minutes on any Linux machine, WSL or a free tier cloud instance with Ansible installed (`pipx install ansible-core` works well).

- **Create a fake secret:** write `db_password: practice123` into `vault.yml`.
- **Encrypt it:** run `ansible-vault encrypt vault.yml` and then `cat vault.yml`. Note the header line.
- **Read it back:** run `ansible-vault view vault.yml`, then try a wrong password and read the error.
- **Use it:** write a playbook for `localhost` with `vars_files: [vault.yml]` and a debug task that prints `{{ db_password | length }}`. Run it with and without `--ask-vault-pass`.
- **Encrypt twice:** encrypt the same content into two files and compare them. They differ because the salt is random.

---

## 12. Key Takeaways

- Ansible Vault is built into ansible-core and encrypts files or single values with AES256.
- A vault password goes through PBKDF2 with a random salt, and an HMAC detects tampering.
- Encrypted content starts with a $ANSIBLE_VAULT header, and Ansible decrypts it in memory at run time.
- Playbooks do not change; you add --ask-vault-pass or --vault-password-file when running them.
- Vault protects data at rest only, so use no_log and rotate anything that was ever committed in plain text.
- Next up is **Encrypt Files**, which shows how to create, encrypt, view and edit whole vaulted files and use them in real playbooks.
