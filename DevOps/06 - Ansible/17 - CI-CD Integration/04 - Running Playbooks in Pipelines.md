# Running Playbooks in Pipelines

*Ansible › CI/CD Integration*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-running-playbooks-in-pipelines

Aarav worked as an SRE at a logistics startup in Gurugram that tracks about 1,800 delivery trucks for its customers. The tracking API ran on 40 Ubuntu servers, and every merge to `main` triggered a Jenkins job that ran `ansible-playbook` to roll out the new release. A normal deploy took about 9 minutes, and the build went green at the end.

One week, during an inventory cleanup, someone renamed the group `app_servers` to `appservers`. The playbook still said `hosts: app_servers`. Over the next 3 days, 6 releases went out, and every single build was green. Each one finished in about 40 seconds. Nobody found that odd until the support team forwarded more than 300 complaints about wrong arrival times, a bug that had been "fixed" two days earlier.

Aarav opened the build log and found one quiet line: `skipping: no hosts matched`. Ansible had done nothing, reported success, and the pipeline believed it. That was the day Aarav learned that running a playbook in a pipeline is not the same as running it from a terminal.

![Map of this topic. At the top is Running Playbooks in Pipelines. Below it are six parts: no human in the loop, where prompts become inputs. The standard stages, from lint to apply. Exit codes, how CI reads results. One wrapper script that works on any CI. Pipeline ansible.cfg, with unattended settings. And interview questions, what they really ask.](../images/ansible-running-playbooks-in-pipelines/1796032650133-109232574.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Running Playbooks in Pipelines Means

> 💡 **In one line**
> 
> Running a playbook in a pipeline means `ansible-playbook` runs unattended on a CI machine, with every input passed in up front, pinned tool versions, and an exit code that honestly tells the pipeline whether the change really happened.

The Jenkins, GitHub Actions and GitLab CI topics showed the syntax for each tool. This topic is about the rules underneath, which are the same everywhere. A pipeline has no human watching the screen, so anything that waits for a human, hides a failure or depends on a laptop setting will eventually bite you.

| Platform | Where the command goes | Where secrets come from |
|---|---|---|
| Jenkins | An `sh` step in a Jenkinsfile stage | Credentials, bound with `withCredentials` |
| GitHub Actions | A `run` step in a workflow job | Repository or environment secrets |
| GitLab CI | The `script` of a .gitlab-ci.yml job | CI/CD variables, File type for keys |
| Azure Pipelines | A `script` step in azure-pipelines.yml | Variable groups and secure files |

---

## 2. No Human in the Loop: Removing Prompts

On a laptop, prompts feel friendly. In a pipeline, nobody can answer them. Here is what each interactive habit turns into.

| Interactive habit | What happens in a pipeline | Pipeline replacement |
|---|---|---|
| `vars_prompt` for the version | Ansible skips the prompt and the variable stays empty | `-e release_version=v2.14.0` plus an assert |
| `--ask-vault-pass` | Nobody can type it, so the run cannot decrypt | `--vault-password-file` from a CI secret |
| `--ask-become-pass` | Nobody can type the sudo password | Passwordless sudo for the deploy user, limited by sudoers |
| SSH host key yes/no question | Nobody confirms the new host key | Ship a known_hosts file and keep checking on |
| `pause` with no timeout | The run stalls until the job times out | Use the CI tool's manual approval instead |

The `vars_prompt` case is the sneaky one, because it does not hang. On ansible-core 2.21, running a play with a prompt and no terminal prints this and carries on:

```plaintext
[WARNING]: Not prompting as we are not in interactive mode

TASK [Show] ********************************************************************
ok: [app-01] => {
    "release_version": "None"
}
```

*Output from a play with vars_prompt, run with stdin not attached to a terminal.*

So pass inputs on the command line and refuse to start without them. An `assert` at the top of the play makes a missing or badly formatted version fail in seconds.

```yaml
- name: Deploy tracking API
  hosts: appservers
  become: true
  pre_tasks:
    - name: Fail fast if release_version is missing or malformed
      ansible.builtin.assert:
        that:
          - release_version is defined
          - release_version is match('^v[0-9]+\.[0-9]+\.[0-9]+$')
        fail_msg: "release_version must look like v1.2.3, got {{ release_version | default('nothing') }}"
        quiet: true
  tasks:
    - name: Show the release being deployed
      ansible.builtin.debug:
        msg: "Deploying {{ release_version }} to {{ inventory_hostname }}"
```

*A trimmed play. The real one runs the tracking_api role after the assert.*

```plaintext
TASK [Fail fast if release_version is missing or malformed] ********************
[ERROR]: Task failed: Action failed: release_version must look like v1.2.3, got nothing
fatal: [app-01]: FAILED! =>
    assertion: release_version is defined
    changed: false
    evaluated_to: false
    msg: release_version must look like v1.2.3, got nothing
```

*Running the play without `-e release_version=...` on ansible-core 2.21 with the YAML result format.*

---

## 3. Exit Codes: How the Pipeline Knows

Every CI tool decides pass or fail from one number: the exit code of the last command in the step. These are the codes you will meet most often from `ansible-playbook` on ansible-core 2.21.

| Exit code | Meaning | Example |
|---|---|---|
| 0 | Run completed with no failed or unreachable hosts | A normal deploy, and also a play whose pattern matched no hosts |
| 1 | General error before or during the run | `--limit web-09` leaves no hosts to target |
| 2 | One or more hosts had a failed task | The assert above, or a failed package install |
| 4 | A host was unreachable, or the playbook could not be parsed | SSH timeout, or broken YAML indentation |

![Decision on the exit code. ansible-playbook finishes and returns an exit code, which is the only thing CI reads, highlighted in yellow. Three branches follow. 0 means success, even with zero hosts, and leads to a preflight guard that turns zero hosts into a fail. 1 or 2 means an error or a failed task. 4 means an unreachable host or a parse error. Both 1 or 2 and 4 lead to job fails, where later stages are skipped.](../images/ansible-running-playbooks-in-pipelines/1796032651856-67098527.png)

*Non zero stops the pipeline. Zero needs one extra guard.*

Look at the first row again. When a play's `hosts:` pattern matches nothing, Ansible prints a warning, skips the play and exits with 0. That is exactly what hit Aarav.

```plaintext
[WARNING]: Could not match supplied host pattern, ignoring: app_servers

PLAY [Deploy tracking API] *****************************************************
skipping: no hosts matched

PLAY RECAP *********************************************************************

$ echo $?
0
```

> **Note**
> 
> Piping hides exit codes. `ansible-playbook site.yml | tee deploy.log` returns the exit code of `tee`, which is 0, unless the shell has `set -o pipefail`. Many "green but broken" pipelines come from this one line.

---

## 4. A Pipeline Friendly ansible.cfg

Keep an `ansible.cfg` in the repository so CI and laptops behave the same. Then point to it with `ANSIBLE_CONFIG`, because Ansible ignores an `ansible.cfg` in a world writable directory, and some CI checkouts are world writable.

```plaintext
[defaults]
host_key_checking = True
forks = 20
timeout = 30
retry_files_enabled = False
callback_result_format = yaml
interpreter_python = auto_silent

[ssh_connection]
pipelining = True
ssh_args = -o ControlMaster=auto -o ControlPersist=60s
```

*ansible.cfg at the repository root. It is INI format.*

- **host_key_checking = True:** stays on. Ship a known_hosts file instead of turning it off.
- **forks = 20:** runs 20 hosts in parallel instead of the default 5, so 40 servers take two waves, not eight.
- **timeout = 30:** SSH connection timeout in seconds, so a dead host fails quickly.
- **retry_files_enabled = False:** no stray `.retry` files in the CI workspace.
- **callback_result_format = yaml:** task results print as readable YAML in the job log.
- **pipelining = True:** fewer SSH operations per task, which speeds up big runs. It needs `requiretty` to be off in sudoers, which is the default on modern distributions.

You can confirm which settings CI actually picked up with `ansible-config dump --only-changed`. It prints the config file in use and every value that differs from the default.

---

## 5. The Standard Stages

Whatever the platform, a healthy Ansible pipeline has the same shape.

![Pipeline stages in two rows. First row: prepare, with a pinned image. Then lint, doing lint and a syntax check. Then preflight, highlighted, which checks hosts and inputs. Second row: check mode with --check --diff, then apply, the real run, then verify, with a health check and a report.](../images/ansible-running-playbooks-in-pipelines/1796032650919-216157275.png)

*Cheap checks first. The real run only happens after everything else passed.*

1. **Prepare:** run in an image with pinned ansible-core and collections, so Monday's run matches Friday's.
2. **Lint:** `ansible-lint` and `ansible-playbook --syntax-check` catch mistakes in seconds without touching any server.
3. **Preflight:** fail if any play matches zero hosts or a required input is missing.
4. **Check mode:** `--check --diff` on merge requests shows what would change.
5. **Apply:** the real run, scoped with `--limit` when you deploy to one environment or group.
6. **Verify:** hit a health endpoint and publish a JUnit report so failed tasks show up in the CI test view.

---

## 6. One Wrapper Script for Every Platform

Aarav moved all the logic into one script in the repository. Jenkins now calls `./ci-ansible.sh apply`, and the same script would work unchanged in GitHub Actions or GitLab CI. Only the way secrets are injected differs.

```bash
#!/usr/bin/env bash
set -euo pipefail

INVENTORY="${INVENTORY:?INVENTORY is required}"
PLAYBOOK="${PLAYBOOK:-site.yml}"
TARGET="${TARGET:-all}"
RELEASE="${RELEASE_VERSION:?RELEASE_VERSION is required}"
MODE="${1:-check}"

export ANSIBLE_CONFIG="$PWD/ansible.cfg"
export ANSIBLE_CALLBACKS_ENABLED="ansible.builtin.junit"
export JUNIT_OUTPUT_DIR="$PWD/reports"

ansible --version | head -1
ansible-playbook -i "$INVENTORY" "$PLAYBOOK" --syntax-check

empty_plays=$(ansible-playbook -i "$INVENTORY" "$PLAYBOOK" --limit "$TARGET" --list-hosts \
  | awk -F'[()]' '/hosts \(/ && $2 == 0 {n++} END {print n+0}')
if [ "$empty_plays" -gt 0 ]; then
  echo "ERROR: $empty_plays play(s) match no hosts in $INVENTORY. Refusing a fake green." >&2
  exit 1
fi

args=(-i "$INVENTORY" "$PLAYBOOK" --limit "$TARGET" -e "release_version=$RELEASE")
if [ "$MODE" = "check" ]; then
  args+=(--check --diff)
fi
if [ -n "${VAULT_PASSWORD_FILE:-}" ]; then
  args+=(--vault-password-file "$VAULT_PASSWORD_FILE")
fi

ansible-playbook "${args[@]}"
```

*ci-ansible.sh. Inputs come from environment variables, and the script refuses to run without them.*

- **set -euo pipefail:** stop on the first error, treat unset variables as errors, and keep exit codes through pipes.
- **${RELEASE_VERSION:?...}:** the script exits right away with a clear message if the version was not passed.
- **--list-hosts preflight:** counts plays that match zero hosts and fails the job, turning a silent 0 into a loud 1.
- **ANSIBLE_CALLBACKS_ENABLED:** turns on the built in `ansible.builtin.junit` callback, which writes one XML test case per task into `reports/` for the CI tool to display.
- **Bash array for arguments:** keeps paths with spaces safe and adds `--check --diff` only in check mode.

This is what the wrapper prints when a play targets a group that no longer exists. The output is from ansible-core 2.21; the version line will match whatever your image pins.

```plaintext
ansible [core 2.21.6]
[WARNING]: Could not match supplied host pattern, ignoring: app_servers

playbook: site.yml
[WARNING]: Could not match supplied host pattern, ignoring: app_servers
ERROR: 1 play(s) match no hosts in inventories/production/hosts.ini. Refusing a fake green.
$ echo $?
1
```

---

## 7. Aarav's Fake Green, Fixed

With the wrapper in place, Aarav replayed the broken week on a test branch. The renamed group now failed the build in 8 seconds, at the preflight step, with a message that named the problem. A missing version failed at the assert before any server was touched. While fixing it, Aarav also found that the old Jenkins step piped output through `tee` without pipefail, so even a real failed task would have shown green. With the wrapper, a failed task on any of the 40 servers now turns the build red.

The ETA fix finally shipped the same afternoon, in a normal 9 minute deploy, and the support complaints stopped within a day. The team also added the build duration to their dashboard, because a 40 second "deploy" should never again look normal.

> 💡 **What changed**
> 
> The playbook barely changed. What changed was the contract with the pipeline: inputs passed in, never prompted; a guard for the one case where Ansible says 0 but did nothing; and exit codes that survive every pipe.

---

## 8. Common Myths

**✅ Pros**

- Reality: exit code 0 can also mean a play matched no hosts, so add a preflight guard.
- Reality: vars_prompt without a terminal skips the prompt and leaves the variable empty.
- Reality: the same script runs on Jenkins, GitHub Actions and GitLab CI; only secret injection differs.
- Reality: check mode is a preview; modules that cannot predict changes may still differ on the real run.

**❌ Cons**

- Myth: a green build means Ansible changed the servers.
- Myth: a playbook with vars_prompt just hangs in CI, so you will notice.
- Myth: every CI tool needs a completely different way to run Ansible.
- Myth: if --check passes, the real run is guaranteed to pass.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Piping output into tee or grep | The pipeline reads the exit code of the pipe, not Ansible | Use `set -o pipefail`, or let CI capture the log |
| Trusting exit code 0 alone | Plays that matched no hosts look like success | Fail when `--list-hosts` shows zero hosts |
| Leaving vars_prompt in automated playbooks | The variable silently becomes empty | Pass `-e` and assert it at the top |
| Installing the latest Ansible each run | A new release changes behaviour overnight | Pin ansible-core and collections in an image |
| Disabling host key checking | Any machine can pose as your server | Ship known_hosts as a CI secret file |
| Relying on ansible.cfg in a world writable checkout | Ansible ignores it and uses defaults | Set `ANSIBLE_CONFIG` explicitly |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How does a pipeline know a playbook failed? | Exit codes: 0, 1, 2 and 4, plus pipefail when output is piped |
| Can a green build hide a failed deploy? | Yes: no hosts matched exits 0; guard with --list-hosts |
| How do you pass inputs without prompts? | -e or a vars file, secrets as files, assert inputs early |
| What stages would you build? | Prepare, lint, preflight, check, apply, verify |
| How do you keep runs repeatable? | Pinned image, collections file, repo ansible.cfg via ANSIBLE_CONFIG |

#### A weak answer and a strong one

> I just call ansible-playbook in the pipeline and if it fails the build goes red.

> I run it non interactively with every input passed through -e or secret files, and assert required inputs at the start. The pipeline reads the exit code, so I use pipefail and add a preflight that fails when any play matches zero hosts, because that case exits 0. Stages go lint, preflight, check with diff, apply, then a health check, with a JUnit report from the built in callback.

The strong answer shows the candidate knows where pipelines lie, not just how to start one. The zero hosts detail is the kind of thing only someone who has been burned by it mentions.

---

## 11. Try This Today

Everything here runs locally with Ansible in a Python virtual environment or WSL, and needs no servers.

- **Set up:** make an inventory with `app-01 ansible_connection=local` in group `appservers`, and a play that uses `hosts: app_servers` and a debug task.
- **See the fake green:** run it and then `echo $?`. You will see the warning, `skipping: no hosts matched` and exit code 0.
- **Break it loudly:** copy the wrapper, set `INVENTORY` and `RELEASE_VERSION`, and watch the preflight return 1.
- **Test the pipe trap:** add a failing task, run it piped into `tee` with and without `set -o pipefail`, and compare `$?`.

---

## 12. Key Takeaways

- A pipeline has no human, so every prompt must become an input passed in up front.
- CI reads only the exit code; ansible-playbook uses 0, 1, 2 and 4 most often.
- A play that matches no hosts exits 0, so add a preflight guard with --list-hosts.
- Use set -o pipefail whenever ansible-playbook output goes through a pipe.
- Pin versions, keep ansible.cfg in the repo and point ANSIBLE_CONFIG at it.
- Next up is **Deployment Automation**, which puts all of this together into a full rolling deploy with health checks and automatic rollback.
