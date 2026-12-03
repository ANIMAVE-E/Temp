# Secrets Management

*Ansible › Ansible Vault*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-secrets-management

Advik was the SRE lead at a payroll software company in Gurugram. The platform paid salaries for 1.4 lakh employees across 300 client companies, ran on 90 servers on AWS in ap-south-1, and every server was configured by Ansible. Secrets were in Ansible Vault, the vault files were encrypted, and the team felt safe.

Then a private bank wanted to sign a contract worth ₹1.8 crore a year, on one condition: pass a security audit first. The auditor found 14 problems in two days. The production database password had not changed in 26 months. It appeared in plain text in a Jenkins console log from a failed run with `-vvv`. It sat in `/etc/payroll/app.env` with mode 0644 on 12 API servers. It was visible in `ps` output because a task passed it to the database migration tool as a command line argument. And two engineers who had left the company still knew the vault password.

Vault had done its one job, encrypting files in Git. Everything before and after that was nobody's job. This lesson is about that whole picture, and it closes the Vault module.

![Map of this topic. A black header node reads Secrets Management and points to six parts. What it means: a secret's whole life. Fetch at run time: lookups, IAM and templates. Where secrets leak: Git, logs, ps and files. Rotate and audit: schedules, CloudTrail and scans. Choosing a store: Vault or a secret manager. Interview questions: what they really ask.](../images/ansible-secrets-management/1796032993748-19586110.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Secrets Management Means

> 💡 **In one line**
> 
> Secrets management is the practice of controlling every stage of a secret's life, how it is created, stored, delivered, used, rotated, revoked and audited, so that only the right people and systems can read it, for the shortest time possible, with a record of every access.

A **secret** is anything that grants access: database passwords, API keys, TLS private keys, SSH keys, cloud access keys, kubeconfigs, webhook signing secrets and the vault password itself. Encryption at rest, which is what Ansible Vault gives you, covers only the *store* stage, and only inside the repository.

![The secret lifecycle in two rows. Top row: create, random and made by a tool. Store, in one place and encrypted. Use, fetched and never logged, highlighted in yellow. Bottom row: rotate, on a schedule and by script, highlighted in yellow. Revoke and audit, at offboarding and through access logs, shown in black.](../images/ansible-secrets-management/1796033000094-140435838.png)

*Ansible Vault covers the store step. A real practice covers all five.*

The audit Advik faced checked all five stages. Most teams are strong on store and weak on the other four.

---

## 2. Where Secrets Leak in Ansible Projects

Every one of Advik's 14 findings fits in this table. None of them needed an attacker; they were all ordinary features doing what they were told.

| Leak path | How it happens | The fix |
|---|---|---|
| Git history | A plain file committed once stays in every clone | Vault or an external store, plus a secret scanner |
| Task output and CI logs | `-v` or a failed task prints module arguments | `no_log: true` on tasks that touch secrets |
| `--diff` output | A changed template is printed line by line | `diff: false` on secret templates |
| Process list | A password in a command line shows in `ps` | Pass it through `environment` or `stdin` |
| Files on the target | Config written with mode 0644 | Owner set to the app user, mode 0600 or 0400 |
| People | Ex employees still know shared passwords | Rotate on offboarding, use per person access |

---

## 3. Choosing Where Secrets Live

Ansible Vault is a good fit for a small team with secrets that change rarely. As teams, environments and audits grow, a dedicated secret manager adds things Vault cannot: per person access control, access logs, automatic rotation and an API that applications can call themselves.

| Store | Strong points | How Ansible reads it |
|---|---|---|
| Ansible Vault | No extra service; works offline; lives in Git | Built in, with the vault password |
| AWS Secrets Manager | IAM access, CloudTrail logs, managed rotation for RDS | `amazon.aws.secretsmanager_secret` lookup |
| AWS SSM Parameter Store | SecureString parameters, cheap for many small values | `amazon.aws.ssm_parameter` lookup |
| HashiCorp Vault | Dynamic short lived database credentials, any cloud | `community.hashi_vault.vault_kv2_get` lookup |
| Azure Key Vault | Entra ID access, managed identities | `azure.azcollection.azure_keyvault_secret` lookup |

Most mature teams end up with a **hybrid**: Ansible Vault for the few secrets Ansible itself needs to start, such as a bootstrap SSH key, and a secret manager for everything the applications use. The secret manager becomes the single source of truth, and Ansible only fetches from it.

---

## 4. Fetching Secrets at Run Time

After the audit, Advik moved application secrets into AWS Secrets Manager and SSM Parameter Store. Lookups run on the control node, so it needs the AWS collection, boto3 and an IAM role allowed to read exactly these secrets.

```bash
ansible-galaxy collection install amazon.aws
python3 -m pip install boto3 botocore
```

*Run once on the control node or bake it into the CI image.*

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "ReadPayrollSecrets",
      "Effect": "Allow",
      "Action": ["secretsmanager:GetSecretValue"],
      "Resource": "arn:aws:secretsmanager:ap-south-1:111122223333:secret:prod/payroll/*"
    },
    {
      "Sid": "ReadPayrollParameters",
      "Effect": "Allow",
      "Action": ["ssm:GetParameter"],
      "Resource": "arn:aws:ssm:ap-south-1:111122223333:parameter/prod/payroll/*"
    }
  ]
}
```

*IAM policy for the deploy role. The account ID is a placeholder. A customer managed KMS key would also need kms:Decrypt.*

```yaml
- name: Deploy payroll API configuration
  hosts: payroll_api
  become: true
  vars:
    payroll_db: "{{ lookup('amazon.aws.secretsmanager_secret', 'prod/payroll/db', region='ap-south-1') | from_json }}"
    razorpayx_key: "{{ lookup('amazon.aws.ssm_parameter', '/prod/payroll/razorpayx_key', region='ap-south-1') }}"
  tasks:
    - name: Write the API environment file
      ansible.builtin.template:
        src: app.env.j2
        dest: /etc/payroll/app.env
        owner: payroll
        group: payroll
        mode: "0600"
      no_log: true
      diff: false
      notify: Restart payroll API

    - name: Check the API can reach the database
      ansible.builtin.command:
        cmd: psql -h {{ payroll_db.host }} -U {{ payroll_db.username }} -d payroll -c 'SELECT 1'
      environment:
        PGPASSWORD: "{{ payroll_db.password }}"
      no_log: true
      changed_when: false

  handlers:
    - name: Restart payroll API
      ansible.builtin.service:
        name: payroll-api
        state: restarted
```

*payroll-config.yml. Passes ansible-playbook --syntax-check and yamllint.*

```plaintext
DB_HOST={{ payroll_db.host }}
DB_USER={{ payroll_db.username }}
DB_PASSWORD={{ payroll_db.password }}
RAZORPAYX_KEY={{ razorpayx_key }}
```

*templates/app.env.j2*

- **Lookups in vars:** are lazy; AWS is called only when a task uses the variable, and the value is never written to a file on the control node.
- **from_json:** the database secret is stored as JSON with host, username and password, so one secret feeds three variables.
- **environment, not arguments:** `PGPASSWORD` keeps the password out of `ps` output, which any user on the server can read.

![Run time fetch in two rows. Top row: the control node uses an IAM role with no static keys. The lookup calls AWS Secrets Manager and SSM. The secret is held in memory with no_log on every task, highlighted in yellow. Bottom row: the template task writes app.env with owner payroll and mode 0600, highlighted in yellow. The API reads it at start, and CloudTrail logs the fetch, shown in black.](../images/ansible-secrets-management/1796032999379-84440557.png)

*The secret lives in one place, travels in memory, and lands only where it is used.*

---

## 5. Keeping Secrets Out of Output

This is the exact kind of line the auditor found. A migration task passed the password as an argument, it failed, and the job ran with `-v`, so the whole command line went straight into a Jenkins console log that half the company could open. The output below is from ansible-core 2.21.

```plaintext
fatal: [api3]: FAILED! => {"changed": false, "cmd": "payroll-migrate --db-host db.internal --db-password Pg-Payroll-2024", "msg": "Error executing command.", "rc": 2, "stderr": "", "stdout": ""}
```

With `no_log: true` the same failure hides everything:

```plaintext
fatal: [api3]: FAILED! => {"censored": "the output has been hidden due to the fact that 'no_log: true' was specified for this result", "changed": false}
```

Debugging is harder, so some teams set `no_log: "{{ hide_secrets | default(true) }}"` and turn it off only on a lab server. To catch tasks that forget it, enable the opt in ansible-lint rule:

```yaml
enable_list:
  - no-log-password
```

*.ansible-lint. The rule flags tasks that set a password without no_log.*

> **Note**
> 
> no_log hides output, not the secret's existence. A registered variable still holds the value, and a later debug task can print it. Treat registered results from secret tasks as secrets too.

---

## 6. Rotate, Revoke and Audit

A secret that never changes is a secret that every past employee, laptop and log file still has. A simple schedule written down beats a perfect plan nobody follows.

| Secret | Rotate when | How |
|---|---|---|
| Vault password | Anyone with access leaves; at least yearly | rotate script with ansible-vault rekey |
| Database passwords | Every 90 days, or after any exposure | Secrets Manager managed rotation for RDS |
| Third party API keys | Per vendor policy; after any leak | New key in the vendor console, update the secret, revoke the old |
| TLS certificates | Before expiry; immediately if the key leaked | ACME clients such as certbot, or the cloud certificate service |
| SSH and cloud keys for people | Offboarding; prefer short lived access | SSO with temporary credentials instead of static keys |

Auditing has two halves. Every `GetSecretValue` call is recorded in AWS CloudTrail with the role and time, so you can answer who read the production password last week. And a scanner such as `gitleaks` or `trufflehog` runs in CI to catch plain secrets before they reach the default branch.

```bash
gitleaks git --redact -v .
```

*Scans the full Git history of the current repository and hides the matched values in the report.*

---

## 7. Advik's Fix, Step by Step

1. **Contain first:** rotated the database password, both payment keys and the vault password the same day, and purged the old Jenkins build logs.
2. **One source of truth:** moved 31 application secrets into Secrets Manager and SSM under `prod/payroll/`, leaving only a bootstrap SSH key in Ansible Vault.
3. **Least privilege:** the deploy role can read only `prod/payroll/*`, and engineers read production secrets through SSO roles that CloudTrail records.
4. **Quiet output:** `no_log` and `diff: false` on every secret task, enforced by the no-log-password lint rule in CI.
5. **Safe files:** every env file rewritten as owner payroll, mode 0600, and no passwords in command lines.
6. **Keep it true:** managed RDS rotation every 90 days, gitleaks on every pull request, and secret rotation added to the offboarding checklist.

Six weeks later the auditor came back. All 14 findings were closed, and when asked who had read the production database password that month, Advik answered from CloudTrail in two minutes: the deploy role, four times, all during approved releases. The bank signed.

> 💡 **Encrypted is not the same as managed**
> 
> Vault answered one question: can someone read the secret from Git? Secrets management also answers who can read it, where it ends up, how fast it can be changed and who read it last. An audit asks all of them.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Thinking Vault is the whole answer | Secrets leak through logs, ps and files | Cover every lifecycle stage |
| Passwords as command arguments | Anyone on the server sees them in ps | Use environment or stdin |
| Secret templates with --diff | The new password is printed in the run | Set diff: false on those tasks |
| Static AWS keys on the control node | A second secret to leak and rotate | Use an IAM role or OIDC from CI |
| No rotation after someone leaves | Ex employees keep working access | Rotate on offboarding, by script |

---

## 9. Common Myths

**✅ Pros**

- Reality: Vault protects files at rest in Git; logs, processes and target files need their own controls.
- Reality: an IAM role on the control node or OIDC in CI removes static cloud keys entirely.
- Reality: a rotation script and managed rotation make regular changes routine work.
- Reality: Ansible Vault and a secret manager work well together in one project.

**❌ Cons**

- Myth: once secrets are in Ansible Vault, the job is done.
- Myth: fetching from AWS needs access keys saved on the control node.
- Myth: rotating secrets is too risky to do often.
- Myth: you must choose either Ansible Vault or a secret manager.

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Is Ansible Vault enough for secrets? | It covers storage in Git; logs, rotation, access and audit need more |
| How do you use AWS Secrets Manager from Ansible? | amazon.aws lookup, IAM role, no_log, template with mode 0600 |
| How do you keep secrets out of logs? | no_log, diff: false, careful with registered vars, lint rule |
| Why not pass a password as a command argument? | It shows in ps and process accounting; use environment or stdin |
| What happens when an engineer leaves? | Rotate shared secrets and the vault password, remove access, check logs |

#### A weak answer and a strong one

> We store all our passwords in Ansible Vault, so our secrets are secure.

> Vault only covers storage in Git, so we treat it as one piece. Application secrets live in AWS Secrets Manager, Ansible reads them with amazon.aws lookups through an IAM role, and every task that touches them has no_log and diff off. Files on servers are 0600 and owned by the app user, and passwords never go on command lines. RDS passwords rotate every 90 days, we rekey the vault on offboarding, and gitleaks runs on every pull request. That came out of an audit with 14 findings, which we closed in six weeks.

---

## 11. Try This Today

About 30 minutes. Everything here runs locally and is free; the AWS part fits in the free tier if you want to try it.

- **Find leaks:** run `gitleaks git --redact -v .` on one of your own repositories and look at what it finds.
- **See a leak:** write a localhost play that runs `sh -c 'sleep 30' demo --password=test123` through command, and spot it with `ps aux | grep sleep` from another terminal.
- **Hide output:** make a task fail on purpose with a fake password, run with `-vvv`, then add `no_log: true` and compare.
- **Lint it:** add `no-log-password` to an `.ansible-lint` enable_list and run ansible-lint.
- **Optional cloud step:** store a test secret in SSM Parameter Store as a SecureString and read it with the `amazon.aws.ssm_parameter` lookup.

---

## 12. Key Takeaways

- Secrets management covers a secret's whole life: create, store, use, rotate, and finally revoke and audit.
- Ansible Vault encrypts secrets in Git; logs, diffs, process lists and target files need their own controls.
- Secret managers add per person access, access logs and rotation, and Ansible reads them through lookups.
- Use no_log, diff: false, environment instead of arguments, and mode 0600 files owned by the app user.
- Rotation on a schedule and on offboarding, CloudTrail logs and a secret scanner in CI turn good intentions into a habit.
- Next up is **ignore_errors**, which opens the error handling module and shows how to let a play continue past a failed task, and when that is a bad idea.
