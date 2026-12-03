# retries

*Ansible › Conditionals & Loops*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-retries

Yuvan was an SRE at an online grocery company in Gurugram. Every night at 1 AM, an Ansible playbook patched the 80 Ubuntu 24.04 servers behind the storefront. The playbook was correct, yet the morning report almost never was. Five to seven servers failed every night. Some had the dpkg lock held by Ubuntu's own `apt-daily` timer. Others hit a 30 second timeout on the package mirror. A rerun a few minutes later always worked.

So every morning at 9:30, somebody rebuilt a `--limit` list of failed hosts and reran the play. That took about 40 minutes a day, and the servers it missed stayed unpatched for another 24 hours. Yuvan's first fix made things worse: `retries: 30` and `delay: 10` on every task in the role. When a third party repository started returning 404, each affected host spent five pointless minutes per task retrying an error that could never go away, and the patch window overran into morning traffic. The real fix was using `retries` with a plan.

![Map of this topic. A black header node reads retries and points to six parts in a dashed box. Top row from left to right: what it does, a budget of reruns, in yellow; with and without until, two ways to stop; sizing the budget, retries times delay. Bottom row: safe to retry, transient versus permanent, in yellow; patch night, Yuvan's 80 servers; interview questions, what they really ask, in grey.](../images/ansible-retries/1796032573820-833118320.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What retries Actually Is

> 💡 **In one line**
> 
> `retries` is a task keyword that sets how many extra times Ansible may rerun a task, waiting `delay` seconds between runs, before it gives up and marks the task failed.

You met `retries` next to `until` in the previous topic. This topic looks at it on its own terms: what number to choose, how the runs are counted, which tasks deserve a retry at all and which settings people confuse it with.

- **retries:** an integer. The number of reruns after the first run. If until is set and retries is not, ansible-core uses 3.
- **delay:** seconds between runs. Default 5. It accepts decimals such as 0.5.
- **attempts:** a key ansible-core adds to the registered result, showing which run it came from.

All three are task level keywords. You cannot put `retries` on a block or a play. ansible-core 2.21 stops the play with `'retries' is not a valid attribute for a Block`.

> A retry is for a problem that time can fix. Everything else needs a fix, not a loop.

---

## 2. retries With until, and retries on Its Own

#### With until: you decide what success means

```yaml
- name: Wait for the storefront to report healthy
  ansible.builtin.uri:
    url: http://127.0.0.1:8080/healthz
  register: health
  until: health.status == 200
  retries: 24
  delay: 5
```

*Stops as soon as the health endpoint returns 200, or after 24 retries.*

#### On its own: retry until the task stops failing

In current ansible-core releases, including 2.21, `retries` without `until` still loops. The stop condition becomes simply "the task did not fail". This is the shortest way to make a flaky task try again.

```yaml
- name: Refresh the apt cache
  ansible.builtin.apt:
    update_cache: true
  retries: 4
  delay: 30
```

*If the mirror times out, Ansible waits 30 seconds and runs the task again, up to 4 more times.*

Older ansible-core releases ignored `retries` when `until` was missing, and the keyword documentation still describes it that way. If your playbooks must run on older control nodes too, say it explicitly. It reads better anyway.

```yaml
- name: Refresh the apt cache
  ansible.builtin.apt:
    update_cache: true
  register: cache
  until: cache is succeeded
  retries: 4
  delay: 30
```

*`is succeeded` is a built in test that is true when the task did not fail.*

---

## 3. How Ansible Counts the Runs

![Flow from top to bottom. The task runs and attempts records the run. A yellow decision asks whether until is set on the task. If yes, Ansible checks your condition, for example rc == 0. If no, it checks the built in condition that the task did not fail. Both lead to a yellow decision, stop condition true. If yes, a black node says the loop ends with the normal task status. If no, a yellow decision asks whether runs are left, counting the first run plus retries. If yes, Ansible sleeps delay seconds and runs again. If no, a grey node says the task fails with the last result attached.](../images/ansible-retries/1796032574549-70142432.png)

*With or without until, the loop is the same. Only the stop condition changes.*

1. The task runs once. This first run does not count as a retry.
2. The result is registered with an `attempts` key, and `changed_when` and `failed_when` are applied.
3. Ansible picks the stop condition: your `until` expression if there is one, otherwise "the task did not fail".
4. If the condition is true, the loop ends and the task keeps its normal status, which is not always success. More on that in section 5.
5. If it is false and runs remain, Ansible prints `FAILED - RETRYING`, sleeps for `delay` and runs the module again.
6. After the first run plus `retries` runs, the task is marked failed with the last result attached.

Here is a local test with ansible-core 2.21 where the command fails every time and `retries` is 2. The command runs three times in total.

```plaintext
TASK [Retries alone failing] ***************************************************
FAILED - RETRYING: [localhost]: Retries alone failing (1 retries left).
FAILED - RETRYING: [localhost]: Retries alone failing (0 retries left).
fatal: [localhost]: FAILED! => {"attempts": 2, "changed": true, "cmd": ["false"], "msg": "The command exited with a non-zero return code.", "rc": 1, "stderr": "", "stdout": ""}
```

> **Note**
> 
> The counter in the RETRYING message and the `attempts` value on the final failure both run one lower than the real number of runs in ansible-core 2.21. Plan with the rule that does not change: the task runs at most `retries + 1` times.

---

## 4. Sizing the Budget

A retry budget is a time budget. The longest a task can take is roughly:

```plaintext
worst case = retries x delay + (retries + 1) x time of one run
```

Pick the numbers from the failure you expect, not from a habit. A good rule is to cover the slowest normal recovery with some headroom, then stop.

| Task | Typical transient failure | retries | delay | Waiting budget |
|---|---|---|---|---|
| apt cache refresh | Mirror timeout | 4 | 30 | 2 minutes |
| Artifact download with get_url | A brief 502 from the artifact store | 3 | 10 | 30 seconds |
| Health check after restart | App still starting | 24 | 5 | 2 minutes |
| Cloud provider API call | 429 throttling | 5 | 20 | 100 seconds |
| async_status poll | Job still running | 120 | 15 | 30 minutes |

Multiply by your batch plan too. With `serial: "25%"` on 80 servers there are four batches. A task that can wait 5 minutes per host can, in a bad night, add 20 minutes to the run. That is fine inside a two hour window and a disaster inside a 30 minute one.

Very short delays are a trap. `delay: 1` with `retries: 100` hammers a struggling mirror or API exactly when it needs room to recover. Fewer retries with a longer delay usually recover faster.

---

## 5. What Is Safe to Retry

Two questions decide whether a task deserves `retries`.

- **Is the failure transient?:** timeouts, a held lock, 429 and 5xx responses and services still starting can fix themselves. A 404, a wrong password, a missing package or a syntax error cannot.
- **Is the task safe to run twice?:** apt, copy, template and an HTTP PUT converge to the same state. Sending an SMS, appending to a file with `shell` or a POST that creates a record do not.

When a task can fail in both ways, stop early on the permanent ones. The `until` condition ends the loop, and because the result itself is still failed, the task fails straight away instead of after the whole budget.

```yaml
- name: Update this host in the CMDB
  ansible.builtin.uri:
    url: "https://cmdb.internal.example/api/v1/hosts/{{ inventory_hostname }}"
    method: PUT
    body_format: json
    body:
      role: storefront
      patched_at: "{{ now(utc=true).isoformat() }}"
    status_code: [200, 204]
  register: cmdb
  until: cmdb is succeeded or (cmdb.status | default(0)) in [400, 401, 403, 404]
  retries: 5
  delay: 20
```

*PUT is safe to repeat. A 5xx or timeout is retried; a 4xx ends the loop at once and the task fails with that response.*

You can see this on any control node. A test command that exits 100 and prints a 404 message, with `retries: 5` and the same style of until condition, fails on its first run with no RETRYING lines at all.

---

## 6. Task retries, Connection Retries and Module Timeouts

Three different settings are all loosely called retries. Mixing them up is a common source of confusion.

| Setting | Where it lives | What it retries | Default |
|---|---|---|---|
| `retries` and `delay` | On a task | The whole module run | 3 retries, 5 s delay when until is set |
| SSH reconnection retries | `[ssh_connection] retries`, `ANSIBLE_SSH_RETRIES` | The SSH connection, only on exit code 255 | 0 |
| `lock_timeout` on apt | A module option | Waiting for the dpkg lock inside one run | 60 seconds |
| `timeout` on uri and get_url | A module option | Nothing; it limits one request | 30 s for uri, 10 s for get_url |

```plaintext
[ssh_connection]
retries = 3
```

*In ansible.cfg. This helps with dropped SSH sessions, not with failing tasks.*

Prefer the most specific tool. A held dpkg lock is best handled by `lock_timeout`, because apt waits inside a single run. Task level `retries` is the layer on top for everything else.

---

## 7. Yuvan's Patch Night, Fixed

Yuvan removed the blanket `retries: 30` and gave each task the treatment it needed.

```yaml
- name: Nightly patching
  hosts: storefront
  become: true
  serial: "25%"
  tasks:
    - name: Refresh the apt cache
      ansible.builtin.apt:
        update_cache: true
        lock_timeout: 300
      register: cache
      until: cache is succeeded
      retries: 4
      delay: 30

    - name: Apply pending upgrades
      ansible.builtin.apt:
        upgrade: dist
        lock_timeout: 300
      register: upgrade
      until: upgrade is succeeded
      retries: 2
      delay: 60

    - name: Check whether a reboot is needed
      ansible.builtin.stat:
        path: /var/run/reboot-required
      register: reboot_flag

    - name: Reboot when required
      ansible.builtin.reboot:
        reboot_timeout: 600
      when: reboot_flag.stat.exists

    - name: Wait for the storefront to report healthy
      ansible.builtin.uri:
        url: http://127.0.0.1:8080/healthz
      register: health
      until: health.status == 200
      retries: 24
      delay: 5
```

*Retries only where time can fix the failure. The reboot task waits on its own and is never retried.*

![Patch night in two rows. Top row from left to right: refresh apt cache with retries 4 and delay 30, in yellow; apply upgrades with lock_timeout 300; reboot if needed, no retries because the module waits itself. Bottom row: health check until 200 with 24 retries, in yellow; next 25% batch, serial keeps it safe; ending in a black outcome node, 80 of 80 patched, no morning reruns.](../images/ansible-retries/1796032575430-800336603.png)

*Each task gets its own budget, sized for the failure it can actually meet.*

The first night, the AWX job log on the control node showed the change working; host names shortened.

```plaintext
TASK [Refresh the apt cache] ***************************************************
FAILED - RETRYING: [shop-web-031]: Refresh the apt cache (3 retries left).
ok: [shop-web-029]
ok: [shop-web-030]
ok: [shop-web-032]
ok: [shop-web-031]
...
PLAY RECAP *********************************************************************
shop-web-029               : ok=5    changed=1    unreachable=0    failed=0    skipped=1    rescued=0    ignored=0
shop-web-030               : ok=6    changed=2    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
shop-web-031               : ok=5    changed=1    unreachable=0    failed=0    skipped=1    rescued=0    ignored=0
```

Over the next month, all 80 servers patched every night with no morning rerun. The worst night added 6 minutes to the run. When the third party repository broke again, the play failed in minutes with a clear 404 in the output instead of burning the window, and Yuvan removed the stale repository the same morning.

> 💡 **What changed**
> 
> The number of retries went down, not up. Each task now retries only the failures that time can fix, for a budget that fits the window, and permanent errors surface fast.

---

## 8. Common Myths

**✅ Pros**

- Reality: more retries only delay a permanent failure; they never fix it.
- Reality: retries reruns the whole module, so side effects repeat.
- Reality: task retries do nothing for an unreachable host; that is a connection setting.
- Reality: retries hide flakiness, so track attempts and fix the root cause too.

**❌ Cons**

- Myth: a high retries value makes any playbook reliable.
- Myth: retries only repeats the part of the task that failed.
- Myth: retries helps when SSH to a host drops.
- Myth: once retries make the run green, the problem is solved.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| retries: 30 on every task | Permanent errors burn the whole window | Retry only tasks with transient failures |
| Retrying a task with side effects | Messages, records or lines are duplicated | Make the task idempotent or run it once |
| delay: 1 with huge retries | Floods a struggling API or mirror | Fewer retries with a longer delay |
| retries on a block or play | Play stops: not a valid attribute for a Block | Put retries on each task that needs it |
| Relying on retries without until on old control nodes | Older releases ignore it, so nothing is retried | Add `until: result is succeeded` |
| Using task retries for dpkg locks | Many full runs and noisy logs | Set `lock_timeout` on the apt module |

---

## 10. Interview Questions on This Topic

This topic tests judgement more than syntax. Interviewers want to hear when you would not retry.

| Question | What a strong answer includes |
|---|---|
| How many times does a task with retries: 3 run? | Up to 4: the first run plus 3 retries |
| What does retries do without until? | In current ansible-core it retries until the task does not fail; older releases ignored it |
| Which tasks should not be retried? | Non idempotent actions and permanent errors like 404 or bad credentials |
| Task retries vs SSH retries? | Task retries rerun the module; SSH retries reconnect on exit code 255 |
| How do you size retries and delay? | From the worst normal recovery time, the batch plan and the maintenance window |

#### A weak answer and a strong one

> retries makes Ansible try the task again if it fails. I usually set it high so the playbook does not fail.

> retries is the number of reruns after the first run, with delay seconds between them. I use it for transient failures such as mirror timeouts or a 503, size it from the worst recovery time, and stop early on permanent errors with an until condition. I never retry non idempotent tasks. On an 80 server patch job we cut retries from a blanket 30 to a few targeted ones, added apt lock_timeout, and the daily 40 minute manual rerun disappeared.

The strong answer counts runs correctly, separates transient from permanent errors and shows a result that saved time every day.

---

## 11. Try This Today

This runs on localhost with ansible-core. It takes about 15 minutes and costs nothing.

- **Write a flaky script:** `flaky.sh` that exits 0 only when `$RANDOM % 3` is 0, and run `shellcheck` on it.
- **Retry it:** call it with `ansible.builtin.command`, `register: out`, `retries: 5` and `delay: 2`, then print `out.attempts` with debug.
- **Count the runs:** make the script append a line to a log file in `/tmp` on every run and compare the line count with the RETRYING messages.
- **Stop early:** make the script print `FATAL` and exit 2 on one branch, then add `until: out is succeeded or 'FATAL' in out.stdout` and watch it fail immediately.
- **Try a block:** move `retries` onto a block and read the error Ansible gives you.

---

## 12. Key Takeaways

- retries is the number of reruns after the first run, so a task runs at most retries + 1 times, with delay seconds between runs.
- With until you define success; without it, current ansible-core retries until the task does not fail.
- Size the budget from the real recovery time, the batch plan and the maintenance window.
- Retry only transient failures on idempotent tasks, and use an until condition to stop early on permanent errors.
- Task retries are not SSH retries or module timeouts; use lock_timeout for apt locks and connection settings for dropped SSH.
- Next up is **failed_when**, which lets you decide exactly what counts as a failure, so a task fails for the right reasons and only those.
