# changed_when

*Ansible › Conditionals & Loops*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-changed-when

Harsh ran infrastructure for a logistics startup in Pune that powered delivery tracking for about 3,000 drivers. Ansible managed 140 Ubuntu servers, and an AWX schedule ran `site.yml` every 30 minutes to keep them in shape. On paper, a healthy playbook run on a stable fleet should report almost nothing changed. Harsh's recap said `changed=6` on every host, on every run, day and night. That is 840 changes every half hour on servers nobody had touched.

The noise had two costs. First, real drift was hidden. A teammate had hand edited a kernel setting on three servers, and Ansible did fix it, but the fix looked exactly like the 837 fake changes around it, so nobody noticed the hand edits. Second, one of those fake changes notified a handler that restarted nginx. Every 30 minutes, 140 nginx processes restarted, in flight requests were cut, and the driver app logged around 200 failed scan uploads a day. The cause was a few `command` and `shell` tasks that always claimed they had changed something. The fix was one keyword: `changed_when`.

![Map of this topic. A black header node reads changed_when and points to six parts in a dashed box. Top row from left to right: what it does, you define changed, in yellow; why command lies, it always reports changed; how Ansible decides, result then override. Bottom row: real patterns, stdout, rc and false, in yellow; handlers and recap, Harsh's restart storm; interview questions, what they really ask, in grey.](../images/ansible-changed-when/1796031897596-943191011.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What changed_when Actually Is

> 💡 **In one line**
> 
> `changed_when` is a task keyword that replaces the module's own idea of whether it changed something with a condition you write, so the task reports *ok* or *changed* based on what really happened on the server.

Every Ansible task ends with a status. **ok** means the server was already in the desired state. **changed** means Ansible modified something. That status is not just cosmetic. It decides whether handlers run, it feeds the `PLAY RECAP` line, and teams use it to spot drift.

Modules like `ansible.builtin.copy`, `ansible.builtin.apt` and `ansible.builtin.template` work out the status themselves by comparing current and desired state. Modules that run arbitrary programs cannot do that, so you tell them. `changed_when` takes a Jinja2 condition, a plain `true` or `false`, or a list of conditions.

> A playbook run should tell the truth. If nothing changed, the recap should say changed=0.

---

## 2. Why command and shell Always Say Changed

The `ansible.builtin.command`, `ansible.builtin.shell`, `ansible.builtin.raw` and `ansible.builtin.script` modules simply run something. Ansible has no idea whether `systemctl is-active nginx` only read a value or whether `/opt/shipit/bin/migrate up` altered a database. So it plays safe and reports **changed** every time the program runs.

Here is a tiny playbook with one read only check and nothing else. The output below is from running it against a test Ubuntu 24.04 host with ansible-core 2.21.

```yaml
- name: Health checks
  hosts: web
  gather_facts: false
  tasks:
    - name: Check nginx state
      ansible.builtin.command: systemctl is-active nginx
```

*A pure read, with no changed_when yet.*

```plaintext
TASK [Check nginx state] *******************************************************
changed: [web01]

PLAY RECAP *********************************************************************
web01                      : ok=1    changed=1    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
```

Nothing on `web01` was modified, yet the recap counts a change. Multiply that by a few checks and 140 hosts and you get Harsh's 840 fake changes. ansible-lint flags exactly this with its `no-changed-when` rule, which warns about command and shell tasks that have no `changed_when` and no `creates` or `removes` argument.

---

## 3. The Syntax, Four Ways

#### Never changed: read only commands

```yaml
- name: Check nginx state
  ansible.builtin.command: systemctl is-active nginx
  register: nginx_state
  changed_when: false
  failed_when: nginx_state.rc not in [0, 3]
```

*`systemctl is-active` exits 3 for an inactive unit, so failed_when allows 0 and 3, and changed_when: false keeps the task ok.*

#### Changed when the output says so

```yaml
- name: Run database migrations
  ansible.builtin.command: /opt/shipit/bin/migrate up
  register: migrate
  changed_when: "'No migrations to run' not in migrate.stdout"
```

*`register` stores the result so the condition can read `stdout`. Quote the whole expression because it starts with a quote character.*

#### Changed based on the exit code

```yaml
- name: Sync shipping zones
  ansible.builtin.command: /opt/shipit/bin/sync-zones
  register: zones
  changed_when: zones.rc == 2
  failed_when: zones.rc not in [0, 2]
```

*A common contract: exit 0 means nothing to do, exit 2 means something was updated, anything else is an error.*

#### Several conditions together

```yaml
- name: Rotate API key file
  ansible.builtin.command: /opt/shipit/bin/rotate-key
  register: rotate
  changed_when:
    - rotate.rc == 0
    - "'rotated' in rotate.stdout"
```

*A list works like AND. Every condition must be true for the task to count as changed.*

Notice that the conditions are written *without* `{{ }}` braces. `changed_when`, `failed_when` and `when` are already evaluated as Jinja2 expressions, so you write the bare expression.

---

## 4. How Ansible Decides the Final Status

![Decision flow from top to bottom. The module runs, for example command, shell or script. The module returns a result with rc, stdout and changed set to true. A yellow decision node asks whether changed_when is on the task. If no, Ansible keeps the module value, so command says changed. If yes, a yellow node evaluates the expression using the registered result. Both paths end in a black node, the final status, ok or changed in the output.](../images/ansible-changed-when/1796031900267-565502106.png)

*changed_when runs after the module, so it can read everything the module returned.*

1. Ansible runs the module on the target and gets back a result dictionary with keys like `rc`, `stdout`, `stderr` and `changed`.
2. If the task has `register`, that result is available under the name you gave it.
3. If `changed_when` is present, Ansible evaluates it and overwrites the `changed` key with the answer.
4. The new value decides the line printed, whether handlers are notified and what the recap counts. The registered variable also shows the overridden value.
5. In a loop, the condition is evaluated for each item, and the registered name refers to the current item's result while it is evaluated.

The loop behaviour is easy to see on a control node. The output below is from a local test with `echo`; your paths will differ.

```yaml
- name: Echo two items
  ansible.builtin.command: "echo {{ item }}"
  loop: [a, b]
  register: lp
  changed_when: "'b' in lp.stdout"
```

```plaintext
TASK [Echo two items] **********************************************************
ok: [localhost] => (item=a)
changed: [localhost] => (item=b)
```

---

## 5. Patterns You Will Use at Work

| Situation | changed_when to use | Why |
|---|---|---|
| Read only check: status, version, ls, curl health | `false` | It never modifies anything |
| Script prints a marker when it acts | `"'UPDATED' in result.stdout"` | The script knows best |
| Tool uses exit codes for change | `result.rc == 2` | Clean contract, no text parsing |
| Tool prints "nothing to do" when idle | `"'nothing to do' not in result.stdout"` | Negative match on the idle message |
| Something must always trigger a handler | `true` | Rare; usually a design smell |

Before reaching for `changed_when`, check whether a real module exists. `ansible.builtin.service`, `ansible.posix.sysctl` and `ansible.builtin.lineinfile` report change correctly without any help. For commands that create a file, the `creates` argument skips the command when the file exists, which also keeps the status honest.

```yaml
- name: Initialise data directory once
  ansible.builtin.command: /opt/shipit/bin/init-data --dir /var/lib/shipit
  args:
    creates: /var/lib/shipit/.initialised
```

*If the marker file exists, the task is skipped and reports ok.*

> **Note**
> 
> A read only command is skipped in `--check` mode, so later tasks that read its registered variable can break. Add `check_mode: false` to such a task. It then runs even in check mode, which is safe because it only reads.

---

## 6. Harsh's Fix: Handlers and an Honest Recap

The restart storm came from this task. It downloaded a GeoIP database for nginx and notified a restart handler.

```yaml
- name: Refresh GeoIP database
  ansible.builtin.command: /usr/local/bin/update-geoip.sh
  notify: Restart nginx
```

*Before: always changed, so nginx restarted on every run.*

Harsh edited the script so it printed `UPDATED` only when a newer file was actually downloaded, and taught the task to read that line.

```yaml
- name: Refresh GeoIP database
  ansible.builtin.command: /usr/local/bin/update-geoip.sh
  register: geoip
  changed_when: "'UPDATED' in geoip.stdout"
  notify: Restart nginx

- name: Check nginx config syntax
  ansible.builtin.command: nginx -t
  changed_when: false
  check_mode: false
```

*After: the handler fires only when the database really changed.*

![Flow in two rows. Top row from left to right: the task runs the script update-geoip.sh, then stdout is checked for the word UPDATED, then the status is decided, changed only on a new file. Bottom row: the handler is notified only when changed, leading to a black outcome node, quiet run recap with changed=0 on 140 hosts.](../images/ansible-changed-when/1796031901561-527732002.png)

*changed_when sits between the command and the handler, so only real changes cause restarts.*

Harsh added `changed_when: false` to the five other read only checks too. The next quiet run looked like this in AWX; hostnames shortened.

```plaintext
PLAY RECAP *********************************************************************
ship-web-001               : ok=42   changed=0    unreachable=0    failed=0    skipped=3    rescued=0    ignored=0
ship-web-002               : ok=42   changed=0    unreachable=0    failed=0    skipped=3    rescued=0    ignored=0
ship-web-003               : ok=42   changed=0    unreachable=0    failed=0    skipped=3    rescued=0    ignored=0
```

nginx now restarted only on the days a newer GeoIP file was published, a couple of times a week. Failed scan uploads dropped to almost zero. A week later a run showed `changed=1` on two servers, and because it stood out, Harsh found a manual edit to `/etc/sysctl.conf` within ten minutes.

> 💡 **What changed**
> 
> The commands stayed the same. What changed was that each task now reported the truth, so handlers fired for real reasons and a single changed line meant something worth looking at.

---

## 7. changed_when Compared With Its Neighbours

| Keyword | Question it answers | When it is evaluated | Typical value |
|---|---|---|---|
| `when` | Should this task run at all? | Before the task | `ansible_facts['os_family'] == 'Debian'` |
| `changed_when` | Did this task change anything? | After the module returns | `false` or an output check |
| `failed_when` | Did this task fail? | After the module returns | `result.rc not in [0, 3]` |
| `ignore_errors` | Should the play continue after failure? | After failure | `true`, used sparingly |
| `creates` / `removes` | Is there anything to do? | Before running the command | A file path |

---

## 8. Common Myths

**✅ Pros**

- Reality: changed_when only changes how a result is reported; it never stops the command from running.
- Reality: a changed count of zero on a quiet run is the goal, and it makes real drift visible.
- Reality: a proper module usually beats command plus changed_when.
- Reality: changed_when: false on a write command hides real changes and silently skips handlers.

**❌ Cons**

- Myth: changed_when: false makes a command safe to run anywhere.
- Myth: a few always changed tasks are harmless noise.
- Myth: every command task should get changed_when instead of a module.
- Myth: changed_when: false is a quick way to silence ansible-lint on any task.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Wrapping the condition in {{ }} | ansible-core 2.21 prints a deprecation warning, and support is due to be removed | Write the bare expression: `result.rc == 2` |
| Using a variable without register | Undefined variable error on the condition | Add `register` with the same name |
| changed_when: false on a task that writes | Handlers never fire and drift is hidden | Match on output or exit code instead |
| Matching on fragile text | A tool upgrade changes wording and status breaks | Prefer exit codes or a marker you control |
| Read only check without check_mode: false | Skipped in --check, later tasks fail on missing data | Add `check_mode: false` to read only tasks |

---

## 10. Interview Questions on This Topic

Interviewers use this topic to test whether you understand idempotency, not just syntax.

| Question | What a strong answer includes |
|---|---|
| Why does a command task always show changed? | Ansible cannot know what an arbitrary program did, so it assumes a change |
| When would you use changed_when: false? | Read only checks such as status, version or health calls |
| How do changed_when and handlers relate? | Handlers are notified only when the final status is changed |
| Difference between changed_when and failed_when? | One controls the changed status, the other controls failure; both run after the module |
| A playbook reports changes on every run. How do you debug it? | Run with --diff and -v, find always changed tasks, fix with modules, creates or changed_when |

#### A weak answer and a strong one

> changed_when is used to make a task not show changed. You set it to false.

> changed_when overrides the module's changed status after the task runs. Command and shell always report changed, so I use false for read only checks and an rc or stdout condition for scripts that sometimes act. It matters because handlers only fire on changed. On a 140 server fleet we had nginx restarting every 30 minutes because a GeoIP script always reported changed; matching on an UPDATED marker fixed it and our recap went to changed=0 on quiet runs.

The strong answer explains the mechanism, links it to handlers and ends with a real fix and a measurable result.

---

## 11. Try This Today

You only need a Linux or macOS machine with Python. Everything runs on localhost, takes about 15 minutes and costs nothing.

- **Install:** `python3 -m pip install --user ansible-core` or use pipx.
- **Write:** a playbook with `hosts: localhost`, `connection: local` and two tasks: `ansible.builtin.command: date` and `ansible.builtin.command: echo UPDATED`.
- **Run it:** with `ansible-playbook play.yml` and note that both tasks say changed.
- **Fix it:** add `changed_when: false` to the date task, and `register: out` plus `changed_when: "'UPDATED' in out.stdout"` to the second.
- **Break it:** change `echo UPDATED` to `echo idle` and watch the second task turn ok. Then run with `--check` and see both tasks skipped.

---

## 12. Key Takeaways

- changed_when replaces a module's changed status with a condition you write, evaluated after the task runs.
- command, shell, raw and script always report changed, so they need changed_when, creates or removes.
- Use false for read only checks, and rc or stdout conditions for scripts that sometimes act.
- The final status decides handlers and the recap, so an honest status prevents restart storms and exposes drift.
- Write bare expressions without {{ }}, register the result first, and add check_mode: false to read only tasks.
- Next up is **Jinja2 Basics**, which explains the template language behind these conditions and every `{{ }}` in your playbooks and templates.
