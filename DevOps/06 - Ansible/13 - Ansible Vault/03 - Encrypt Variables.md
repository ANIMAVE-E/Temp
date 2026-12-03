# Encrypt Variables

*Ansible › Ansible Vault*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-encrypt-variables

Charvi was an SRE at an insurance company in Chennai whose claims portal is used by about 6,000 agents across South India. The API ran on 24 servers. A year earlier the team had encrypted the whole of `group_vars/production/all.yml`: 140 lines of settings, of which only four were real secrets.

On a Monday, an engineer opened a pull request titled "Rotate DB password". While editing the vaulted file, a slip also changed `app_port: 8080` to `app_port: 8008`. The reviewers saw 60 lines of changed hex, trusted the title and approved. At 9:20 AM the playbook rolled out, the load balancer health checks on port 8080 failed one server after another, and the claims portal was down for 35 minutes during the busiest hour of the week.

Nobody had been careless. The design was the problem: four secrets had made 136 harmless settings unreviewable. The fix was to encrypt only the four values and leave everything else in plain sight.

![Map of this topic. A black header node reads Encrypt Variables and points to six parts. What it means: one value encrypted, the rest readable. Pasting into YAML: the !vault tag. File or variable: when to use which. Reading it back: debug and no_log. encrypt_string: the flags that matter. Interview questions: what they really ask.](../images/ansible-encrypt-variables/1796032490334-772949541.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Encrypting a Variable Means

> 💡 **In one line**
> 
> Encrypting a variable means using ansible-vault encrypt_string to turn one secret value into a !vault tagged block that sits inside a normal YAML file, so only that value is ciphertext and every other line stays readable.

The encryption is the same AES256 you met in the last two topics, with the same `$ANSIBLE_VAULT` header. The difference is scope. Instead of the whole file, only the value after one key is encrypted. The key name itself, the file structure and every other setting stay plain text.

Ansible treats the encrypted value like any other variable. Templates, conditions and module arguments use `{{ db_password }}` as usual, and Ansible decrypts the value in memory when a task actually needs it.

---

## 2. Whole File or Single Variable

|  | Encrypt the whole file | Encrypt single variables |
|---|---|---|
| Command | ansible-vault encrypt or create | ansible-vault encrypt_string |
| What reviewers see | Every line changed as hex | Normal diffs; only the secret line is hex |
| Variable names visible? | No | Yes, the keys stay plain |
| Works for binary files? | Yes, keys and keystores | No, values in YAML only |
| Changing a value later | ansible-vault edit | Run encrypt_string again and paste |
| Viewing with ansible-vault view | Works | Does not work on the file |
| Best for | Files that are only secrets | Mostly plain files with a few secrets |

Neither is better everywhere. Charvi's file was the classic case for single variables: 136 normal settings and four secrets. A TLS key or a kubeconfig is still a whole file job.

---

## 3. encrypt_string Step by Step

The commands below were run on Ubuntu 24.04 with ansible-core 2.21. Your hex will differ, because every encryption uses a random salt.

```bash
ansible-vault encrypt_string --ask-vault-pass 'Pg-Claims-2026' --name vault_db_password
```

*The value comes first, and --name sets the YAML key printed in front of the block.*

```plaintext
New Vault password:
Confirm New Vault password:
vault_db_password: !vault |
          $ANSIBLE_VAULT;1.1;AES256
          36303463643435666365353436303565313638613535363637616664356237373032316438363934
          6661653039303135633866623535383162353364653262380a386162643163393265666362646166
          37323735303162613464643665376639363964343264646362343335333535323633366232666565
          3439646139356630310a366332323366616437316463313331633237373764666561663364376166
          3665
Encryption successful
```

Typing the secret on the command line leaves it in your shell history. Two safer ways do the same job:

```bash
ansible-vault encrypt_string --ask-vault-pass --prompt --name vault_db_password
printf '%s' "$NEW_DB_PASSWORD" | ansible-vault encrypt_string --ask-vault-pass --stdin-name vault_db_password
```

*--prompt asks for the value with hidden input. --stdin-name reads it from a pipe, which suits scripts.*

| Flag | What it does |
|---|---|
| `-n, --name` | Sets the variable name; repeat it to encrypt several strings in one run |
| `-p, --prompt` | Asks for the value with hidden input |
| `--stdin-name` | Reads the value from standard input and names it |
| `--output` | Writes the block to a file instead of the terminal |
| `--vault-id` | Picks a labelled password, giving a 1.2 header with the label |

To encrypt several values in one go, repeat the flag and pass the values in the same order, for example `-n vault_redis_password -n vault_jwt_secret` followed by two strings. Ansible prints one block per name, each with a comment line saying which argument it came from. Delete those comment lines or keep them, as your team prefers; Ansible ignores them.

> **Note**
> 
> Use printf '%s', not echo. Piping with echo adds a newline, and the newline becomes part of the secret. A 14 character password silently turns into 15 characters and the database login fails.

---

## 4. Pasting the Value Into YAML

![Lifecycle of an encrypted variable in two rows. Top row: the secret value is typed once at a prompt. ansible-vault encrypt_string runs with --name. A yellow node: the !vault block is printed to the terminal. Bottom row: the block is pasted into vars.yml where the other lines stay plain. A black node: it is decrypted at run time, only when a task uses it.](../images/ansible-encrypt-variables/1796032492211-565569861.png)

*The secret travels from a hidden prompt into one line of an otherwise readable file.*

Here is Charvi's new `group_vars/production/vars.yml`, shortened. Every normal setting is plain, and the secret sits under the `!vault` tag.

```yaml
app_port: 8080
nginx_worker_processes: auto
db_host: 10.40.2.15
db_user: claims_app
db_password: "{{ vault_db_password }}"
vault_db_password: !vault |
          $ANSIBLE_VAULT;1.1;AES256
          36303463643435666365353436303565313638613535363637616664356237373032316438363934
          6661653039303135633866623535383162353364653262380a386162643163393265666362646166
          37323735303162613464643665376639363964343264646362343335333535323633366232666565
          3439646139356630310a366332323366616437316463313331633237373764666561663364376166
          3665
```

*Passes yamllint. The block must stay indented under its key, exactly as encrypt_string printed it.*

- **!vault:** a YAML tag that tells Ansible the value is vault data. Without it the hex is just a strange string.
- **The pipe |:** a YAML literal block, so the line breaks inside the ciphertext are kept.
- **Indentation:** every hex line must be indented deeper than the key. Lose that and the YAML no longer parses.
- **YAML only:** the tag is YAML syntax, so this works in YAML inventories, group_vars, host_vars and vars files, not in an INI inventory.

---

## 5. Reading It Back and Keeping It Out of Logs

Because the file itself is not encrypted, `ansible-vault view` refuses it. On ansible-core 2.21:

```plaintext
[ERROR]: Failed to view 'group_vars/production/vars.yml': Input is not vault encrypted data.
```

Ask Ansible for the variable instead. This ad hoc command runs only on the control node and prints the decrypted value, so use it on your own machine, never in a CI log.

```bash
ansible localhost -m ansible.builtin.debug -a var=vault_db_password -e @group_vars/production/vars.yml --ask-vault-pass
```

```plaintext
Vault password:
[WARNING]: No inventory was parsed, only implicit localhost is available
localhost | SUCCESS => {
    "vault_db_password": "Pg-Claims-2026"
}
```

In playbooks, use the value without ever printing it. Charvi's play writes it into an environment file and checks it is long enough, with no output that shows it.

```yaml
- name: Configure the claims API
  hosts: production
  become: true
  tasks:
    - name: Write the environment file
      ansible.builtin.template:
        src: templates/claims.env.j2
        dest: /etc/claims/claims.env
        owner: claims
        group: claims
        mode: "0600"
      no_log: true
      notify: Restart claims

    - name: Check the secret is set without printing it
      ansible.builtin.assert:
        that:
          - db_password | length >= 14
        quiet: true

  handlers:
    - name: Restart claims
      ansible.builtin.systemd_service:
        name: claims-api
        state: restarted
```

*claims.yml. Passes ansible-playbook --syntax-check.*

If you forget the password, plays that never touch the secret still run, and the first task that uses it fails. On ansible-core 2.21 the error says `Attempt to use undecryptable variable: Attempting to decrypt but no vault secrets found.`

---

## 6. The vars and vault Naming Pattern

You may have noticed that Charvi's file has two names for one secret. Templates use `db_password`, which points at `vault_db_password`, which holds the ciphertext. This indirection is a widely used convention.

![Variable lookup from top to bottom. A white node: the template uses db_password. A white node: vars.yml says db_password equals vault_db_password. A yellow node: vault_db_password is a !vault block, encrypted. A black node: the real value, in memory at run time.](../images/ansible-encrypt-variables/1796032493655-233425311.png)

*The vault_ prefix makes every secret easy to spot, grep and rotate.*

- **Easy to find:** `grep -rn vault_ group_vars/` lists every secret in the project.
- **Easy to move:** if you later move the secrets into an encrypted vault.yml or a secrets manager, templates do not change.
- **Easy to review:** anyone reading vars.yml sees that db_password is a secret without decrypting anything.

For a tiny lab project with one secret, the alias can feel like extra typing, and writing `db_password: !vault |` directly is fine. Once a project has more than a handful of secrets or more than one environment, the prefix pays for itself the first time someone has to rotate everything in a hurry.

> 💡 **Two names, one secret**
> 
> Templates should never know where a secret lives. They ask for db_password. vars.yml decides that today it comes from vault_db_password, and tomorrow it could come from somewhere else.

---

## 7. Charvi's Fix, Step by Step

1. **Decrypt once, carefully:** moved the 140 line file out of Vault on a locked down laptop.
2. **Rotate:** generated new values for the four secrets, since the old ones had been shared widely.
3. **Encrypt each value:** ran `ansible-vault encrypt_string --prompt` four times with `vault_` names and pasted the blocks.
4. **Point the real names at them:** added lines like `db_password: "{{ vault_db_password }}"`.
5. **Lint:** ran yamllint and `ansible-playbook --syntax-check` in CI on every pull request.
6. **Roll out:** deployed to 2 servers first, then the remaining 22.

Three weeks later, a pull request changed `app_port` again, this time on purpose. The diff showed one plain line, a reviewer asked whether the load balancer had been updated, and the change waited a day until it was. The outage that had cost 35 minutes never got a second chance.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Piping the secret with echo | A trailing newline becomes part of the password | Use printf '%s' or --prompt |
| Typing the secret as an argument | It stays in shell history | Use --prompt or --stdin-name |
| Breaking the indentation when pasting | YAML fails to parse or the value is wrong | Paste the block exactly and run yamllint |
| Putting !vault in an INI inventory | The tag means nothing there | Use YAML inventories or group_vars files |
| Debugging with debug: var= in a playbook | The secret lands in CI logs | Use assert with quiet: true and no_log |

---

## 9. Common Myths

**✅ Pros**

- Reality: inline values use the same AES256 encryption as whole files.
- Reality: keys stay readable, which is usually a benefit for review.
- Reality: Ansible decrypts the value only when a task uses it.
- Reality: ansible-vault view works on vaulted files, not on plain files with !vault values.

**❌ Cons**

- Myth: encrypting a single value is weaker than encrypting a file.
- Myth: showing the variable name leaks the secret.
- Myth: every play needs the vault password, even when it never uses the secret.
- Myth: you can read inline values with ansible-vault view.

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you encrypt one variable? | encrypt_string with --name, paste the !vault block |
| Inline or whole file? | Inline for mostly plain files; whole file for secret only or binary files |
| How do you read an inline value? | An ad hoc debug with -e @file, not ansible-vault view |
| Why the vault_ prefix? | Easy to find, rotate and move without changing templates |
| How do you avoid shell history leaks? | --prompt or --stdin-name with printf |

#### A weak answer and a strong one

> I use encrypt_string to encrypt passwords in variables.

> For files that are mostly settings, I encrypt only the secrets with ansible-vault encrypt_string --prompt and a vault_ name, paste the !vault block and point the real variable at it. Reviews stay readable, which matters: at a previous job a port change hidden inside a fully encrypted file caused a 35 minute outage. I never print the values; I use assert with quiet and no_log, and for a one off check an ad hoc debug on my own machine.

---

## 11. Try This Today

About 15 minutes with ansible-core on Linux, WSL or a free tier instance.

- **Encrypt a value:** run `ansible-vault encrypt_string --ask-vault-pass --prompt --name vault_api_key`.
- **Build a file:** create `vars.yml` with two plain settings, the pasted block and `api_key: "{{ vault_api_key }}"`, then run `yamllint`.
- **Read it back:** use the ad hoc debug command with `-e @vars.yml`, then try `ansible-vault view vars.yml` and read the error.
- **Catch the newline:** encrypt `abc` once with `echo` and once with `printf '%s'`, then print `{{ x | length }}` for each.

---

## 12. Key Takeaways

- encrypt_string encrypts one value into a !vault block and leaves the rest of the file readable.
- Use --prompt or --stdin-name with printf so secrets stay out of shell history and gain no newline.
- Paste the block with its indentation; the tag works only in YAML files.
- Read inline values with an ad hoc debug, and keep them out of logs with no_log and quiet asserts.
- A vault_ prefix with a plain alias keeps secrets easy to find, rotate and move.
- Next up is **Decrypt Files**, which covers turning vaulted content back into plain text safely and when you should do it at all.
