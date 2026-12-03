# failed_when

*Ansible › Conditionals & Loops*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-failed-when

Esha was an SRE at a payroll software company in Noida. Ansible ran a nightly backup job on 25 PostgreSQL servers through AWX. Each server ran a script, `/opt/backup/pg-backup.sh`, that dumped the database with `pg_dump` and uploaded the file to S3 with the AWS CLI. Every morning the AWX job was green. Everyone assumed backups were fine.

During the monthly restore drill, Esha opened the S3 bucket and froze. The newest backup for every database was 11 days old. An IAM policy change had removed upload permission. The `aws s3 cp` command had failed every night, but the script ended with `echo "backup finished"`, so it exited 0, and Ansible saw a perfect run. For 11 days, 25 production databases holding salary data for around 1,800 client companies had no fresh offsite copy. On the same playbook, a harmless `grep` check failed every night on healthy hosts, and someone had silenced it with `ignore_errors`. Ansible's idea of failure was wrong in both directions. The keyword that fixes this is `failed_when`.

![Map of this topic. A black header node reads failed_when and points to six parts in a dashed box. Top row from left to right: what it does, you define failure, in yellow; default failure rules, rc and module status; how it is evaluated, after the module returns. Bottom row: real patterns, rc, stdout and thresholds, in yellow; silent backups, Esha's 25 databases; interview questions, what they really ask, in grey.](../images/ansible-failed-when/1796032741391-892989328.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What failed_when Actually Is

> 💡 **In one line**
> 
> `failed_when` is a task keyword that replaces the module's own verdict on failure with a condition you write, so a task fails exactly when your condition is true and never otherwise.

Every task result has a `failed` flag. When it is true, Ansible prints `fatal`, stops running tasks on that host and counts it in the recap. Usually the module sets that flag. With `failed_when`, you set it.

You need it in two opposite situations:

- **False failures:** a command exits non zero for a normal reason. `grep` exits 1 when there is no match, and `systemctl is-active` exits 3 for an inactive unit.
- **Silent failures:** a command exits 0 even though it did not do its job. Scripts that end with an `echo`, tools that print errors but return 0, and APIs that return 200 with an error in the body.

> A green run should mean the work was done, not just that the last command in a script did not complain.

---

## 2. How Ansible Decides Failure by Default

For `command` and `shell`, the rule is simple: exit code 0 is success, anything else is failure. Other modules decide for themselves. `ansible.builtin.copy` fails when the destination directory does not exist, and `ansible.builtin.uri` fails when the status code is not in its `status_code` list, which defaults to 200.

The exit code only tells you how the *last* command in a script ended. Here is the core of Esha's old script.

```bash
#!/usr/bin/env bash
DB=payroll
OUT="/var/backups/${DB}-$(date +%F).dump"
pg_dump -Fc -f "$OUT" "$DB"
aws s3 cp "$OUT" "s3://payroll-db-backups/$(hostname)/"
echo "backup finished"
```

*Without `set -e`, a failed upload is ignored, and the final echo makes the script exit 0.*

Run by Ansible on one of the servers, the task looked perfect. The output below is from the AWX job log, trimmed.

```yaml
- name: Run nightly backup
  ansible.builtin.command: /opt/backup/pg-backup.sh
  become: true
  become_user: postgres
```

```plaintext
TASK [Run nightly backup] ******************************************************
changed: [pg-prod-07]

PLAY RECAP *********************************************************************
pg-prod-07                 : ok=2    changed=1    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
```

---

## 3. The Syntax: One Condition, AND, and OR

#### A single condition

```yaml
- name: Check that the backup cron entry exists
  ansible.builtin.command: grep -c pg-backup /etc/cron.d/backups
  register: cron_check
  changed_when: false
  failed_when: cron_check.rc not in [0, 1]
```

*grep exits 0 for a match, 1 for no match and 2 for a real error such as a missing file. Only 2 should fail.*

#### A list: every condition must be true

```yaml
- name: Create the reporting database
  ansible.builtin.command: createdb reporting
  become: true
  become_user: postgres
  register: createdb
  changed_when: createdb.rc == 0
  failed_when:
    - createdb.rc != 0
    - "'already exists' not in createdb.stderr"
```

*A list works like AND. A non zero exit fails the task unless the database already exists, so the task is safe to run again. The community.postgresql collection has a proper module for this; the pattern is what matters here.*

#### Explicit or: any condition is enough

```yaml
- name: Run nightly backup
  ansible.builtin.command: /opt/backup/pg-backup.sh
  become: true
  become_user: postgres
  register: backup
  failed_when: backup.rc != 0 or 'UPLOAD OK' not in backup.stdout
```

*Fails on a bad exit code or when the success marker is missing.*

Like `when` and `changed_when`, the condition is a bare Jinja2 expression. No `{{ }}` braces. In ansible-core 2.21, braces in a conditional print a deprecation warning, and support is due to be removed in 2.23.

> **Note**
> 
> `failed_when` replaces the default rule completely. If you write only `failed_when: "'FATAL' in out.stderr"`, a command that exits 1 without printing FATAL now counts as success. Keep `out.rc != 0 or ...` in the condition unless you really mean to accept every exit code.

That last point surprises people. On a control node with ansible-core 2.21, `ls /nope` with only a stderr check produced this result; your paths will differ.

```plaintext
TASK [Only stderr check] *******************************************************
ok: [localhost]

TASK [Show l] ******************************************************************
ok: [localhost] => {
    "msg": "rc=1 failed=False"
}
```

---

## 4. How Ansible Evaluates failed_when

![Flow from top to bottom. The module runs and returns rc, stdout and a failed flag. changed_when is applied if the task has it. A yellow decision asks whether failed_when is on the task. If no, Ansible keeps the module verdict, so a non zero rc fails. If yes, a yellow node says your expression decides and replaces the verdict. Both paths lead to until and retries, which see the final verdict, and then to a black node, the task status, ok, changed or failed.](../images/ansible-failed-when/1796032742840-611916327.png)

*failed_when runs after the module and after changed_when, and its answer is what until and retries see.*

1. The module runs and returns a result with keys such as `rc`, `stdout`, `stderr`, `msg` and `failed`.
2. If the task has `register`, the result is available under that name, so the condition can read it.
3. `changed_when` is applied first, if present.
4. `failed_when` is evaluated, and its answer overwrites `failed`. The result also gets a `failed_when_result` key.
5. If the task has `until` or `retries`, they see this final verdict. Without `until`, retries continue only while your condition says failed.
6. In a loop, the condition runs once per item, and the registered name points at the current item's result.

Two things are outside its reach. An unreachable host is not a task result at all, so `failed_when` never sees it. And errors that happen before the module runs, such as an undefined variable in the task arguments, fail the task even with `failed_when: false`. A local test with ansible-core 2.21 shows this:

```plaintext
TASK [Undefined in args] *******************************************************
fatal: [localhost]: FAILED! => {"changed": false, "msg": "Task failed: Finalization of task args for 'ansible.builtin.command' failed: Error while resolving value for '_raw_params': 'nope' is undefined"}
```

---

## 5. Patterns You Will Use at Work

| Situation | failed_when to use | Why |
|---|---|---|
| grep, diff and similar tools | `r.rc not in [0, 1]` | 1 means no match or a difference, not an error |
| Script exits 0 even on errors | `r.rc != 0 or 'DONE' not in r.stdout` | Require proof of success |
| Tool prints a known error text | `r.rc != 0 or 'ERROR' in r.stderr` | Catch errors the exit code hides |
| Threshold check | `(r.stdout \| int) > 300` | Turn a metric into a gate |
| Purely informational task | `false` | Never fails; the result is still registered |

A threshold gate is a good habit before risky work. This one stops a deploy when a PostgreSQL replica is more than 5 minutes behind.

```yaml
- name: Check replica lag in seconds
  ansible.builtin.command: >-
    psql -tAc "SELECT COALESCE(EXTRACT(EPOCH FROM now() - pg_last_xact_replay_timestamp()), 0)::int"
  become: true
  become_user: postgres
  register: lag
  changed_when: false
  failed_when: lag.rc != 0 or (lag.stdout | int) > 300
```

*`pg_last_xact_replay_timestamp()` returns NULL on a primary, so COALESCE turns that into 0.*

Prefer a positive marker over hunting for error words. Searching for `ERROR` misses errors spelt differently, and a future tool version may change the text. A line that your own script prints only after the last step succeeds is much harder to fake.

---

## 6. Esha's Backups, Fixed Properly

Esha fixed both layers. First, the script stopped hiding failures and printed a marker only at the very end.

```bash
#!/usr/bin/env bash
set -euo pipefail
DB=payroll
OUT="/var/backups/${DB}-$(date +%F).dump"
pg_dump -Fc -f "$OUT" "$DB"
aws s3 cp "$OUT" "s3://payroll-db-backups/$(hostname)/"
echo "UPLOAD OK $(du -h "$OUT" | cut -f1)"
```

*`set -euo pipefail` stops at the first failing command, so UPLOAD OK is printed only after a successful upload.*

Second, the playbook stopped trusting the exit code alone. The task from section 3 now requires `rc == 0` and the marker. Then the grep check got `rc not in [0, 1]`, and the `ignore_errors` line was deleted.

![Backup flow in two rows. Top row from left to right: the backup script runs, pg_dump then upload; the exit code is checked, rc must be 0, in yellow; the marker is checked, UPLOAD OK in stdout, in yellow. Bottom row: a missing marker makes the task fail loudly; an alert goes to on call the same night, not on day 11; ending in a black outcome node, every backup proven, 25 of 25 in S3.](../images/ansible-failed-when/1796032744110-763831702.png)

*Two checks, exit code and marker, turn a silent failure into a loud one the same night.*

To test it, Esha ran the job against a staging server whose IAM role still lacked upload permission. The AWX output, trimmed, now told the truth:

```plaintext
TASK [Run nightly backup] ******************************************************
fatal: [pg-stage-01]: FAILED! => {"changed": true, "cmd": ["/opt/backup/pg-backup.sh"], "failed_when_result": true, "msg": "Task failed: Action failed: A 'failed_when' expression evaluated to 'True'.", "rc": 1, "stderr": "upload failed: ... to s3://payroll-db-backups/pg-stage-01/payroll-2026-11-28.dump An error occurred (AccessDenied) when calling the CreateMultipartUpload operation: Access Denied", "stdout": ""}
```

AWX already sent failed jobs to the on call channel, so from then on a broken upload paged someone within the hour. The IAM policy was fixed the same day, fresh backups for all 25 databases appeared in S3, and the next restore drill passed in 40 minutes. Two months later a full disk broke one backup. The job went red that night, and it was fixed before breakfast.

> 💡 **What changed**
> 
> The commands still ran the same way. What changed was the definition of success: exit code 0 *and* proof that the upload finished. A green job finally meant a real backup.

---

## 7. failed_when Compared With Its Neighbours

| Tool | What it does | Recap shows | Use it when |
|---|---|---|---|
| `failed_when` | Redefines failure for one task | ok, changed or failed | You know exactly what failure means |
| `failed_when: false` | The task can never fail | ok | Informational checks you inspect later |
| `ignore_errors: true` | Task fails, the play continues | fatal, then ignored=1 | Rare; you handle the failure yourself |
| `ansible.builtin.assert` | Fails when listed conditions are false | A separate task | Checking several facts with clear messages |
| `block` with `rescue` | Runs recovery tasks after a failure | rescued=1 | Cleanup or rollback after failure |

A failure caused by `failed_when` is a normal failure. It triggers `rescue`, counts against `max_fail_percentage` and stops that host like any other.

---

## 8. Common Myths

**✅ Pros**

- Reality: an exit code of 0 only says the last command did not report an error.
- Reality: failed_when replaces the default rule, so you must keep the rc check yourself.
- Reality: failed_when: false gives an honest ok; ignore_errors still records a failure.
- Reality: unreachable hosts and errors before the module runs are outside failed_when.

**❌ Cons**

- Myth: if Ansible shows green, the work was definitely done.
- Myth: failed_when adds extra failure checks on top of the normal rc rule.
- Myth: failed_when: false and ignore_errors: true are the same thing.
- Myth: failed_when: false makes a task impossible to fail in every situation.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Checking only stderr text | Non zero exits without that text pass silently | Write `r.rc != 0 or ...` |
| Using ignore_errors for grep | Real errors like a missing file are hidden too | `failed_when: r.rc not in [0, 1]` |
| Forgetting register | Undefined variable error in the condition | Register under the name the condition uses |
| Matching fragile error words | A tool upgrade changes the text | Check for a success marker you control |
| Trusting script exit codes blindly | Middle commands fail, the last echo exits 0 | Use `set -euo pipefail` and a final marker |
| Wrapping the condition in {{ }} | Deprecation warning in ansible-core 2.21 | Write the bare expression |

---

## 10. Interview Questions on This Topic

Interviewers use this topic to see whether you trust green builds blindly or check what really happened.

| Question | What a strong answer includes |
|---|---|
| What does failed_when do? | Replaces the module's failure verdict with your condition, evaluated after the module runs |
| How do you handle grep exiting 1? | failed_when: r.rc not in [0, 1], not ignore_errors |
| failed_when: false vs ignore_errors? | One reports ok; the other records a failure and continues |
| A script exits 0 even when it fails. What do you do? | Fix the script with set -e and check rc plus a success marker |
| What can failed_when not catch? | Unreachable hosts and errors before the module runs |

#### A weak answer and a strong one

> failed_when is used when you want a task to fail on some condition, like if the output contains error.

> failed_when replaces the module's own failure verdict with my condition, after the module returns and after changed_when. Because it replaces the rule, I keep rc in it, for example rc != 0 or 'UPLOAD OK' not in stdout. I use rc not in [0, 1] for grep instead of ignore_errors. We once had 25 database backups failing silently for 11 days because a script exited 0 after a failed S3 upload; a success marker plus failed_when turned that into an alert the same night.

The strong answer explains the replace behaviour, shows a real expression and ends with an incident that matters to any business.

---

## 11. Try This Today

This runs on localhost with ansible-core. It takes about 15 minutes and costs nothing.

- **Write a lying script:** `lie.sh` that runs `ls /does-not-exist` and then `echo done`. Check it with `shellcheck`, then run it from a task and see it pass.
- **Catch it:** add `set -euo pipefail`, print `DONE` only at the end, and add `failed_when: r.rc != 0 or 'DONE' not in r.stdout`.
- **Handle grep:** run `grep -c root /etc/passwd` and `grep -c nosuchuser /etc/passwd` with `failed_when: g.rc not in [0, 1]`, then grep a missing file and watch it fail.
- **Compare:** run `ansible.builtin.command: "false"` once with `failed_when: false` and once with `ignore_errors: true`, and compare the recap lines.

---

## 12. Key Takeaways

- failed_when replaces a module's failure verdict with your condition, evaluated after the module and after changed_when.
- It fixes false failures, like grep exiting 1, and silent failures, like scripts that exit 0 after an error.
- Because it replaces the rule, keep `rc != 0` in the condition unless you truly accept every exit code.
- Prefer a success marker you control over searching for error words.
- failed_when: false reports ok, ignore_errors records a failure and continues, and neither helps with unreachable hosts.
- Next up is **changed_when**, which does the same job for the changed status, so your recap and handlers reflect what really happened.
