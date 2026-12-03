# ignore_errors

*Ansible › Error Handling*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-ignore-errors

Aadhya looked after 60 Ubuntu servers at an edtech company in Hyderabad that ran live evening classes for about 9,000 students. On the second Saturday of every month an Ansible playbook patched the whole fleet. Its first task stopped an old video monitoring agent called `vidmon-agent`. The trouble was that 18 newer servers had never had that agent installed. On those 18 hosts the very first task failed, Ansible dropped them from the play, and they quietly skipped every security update for five weeks before anyone noticed.

A teammate found the problem and made a quick fix: `ignore_errors: true` on all 23 tasks in the playbook. The next patch night, `apt` failed on 7 servers because `/var` was full. The error was ignored, the next task restarted the class service on half upgraded libraries, and it would not come back. At 7:05 PM, 2,400 students dropped out of live classes for 35 minutes. The worst part was the recap. It said `failed=0` on every host. This lesson is about using `ignore_errors` the way Aadhya eventually did: rarely, narrowly and with your eyes open.

![Map of this topic. A black header node reads ignore_errors and points to six parts in a dashed box. Top row from left to right: what it does, a failure becomes ignored, in yellow; the default rule, a failed host stops; where it goes, task, block or play. Bottom row: reading the result, register and is failed, in yellow; what it cannot catch, unreachable hosts and syntax; interview questions, what they really ask, in grey.](../images/ansible-ignore-errors/1796032157220-718724713.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What ignore_errors Actually Is

> 💡 **In one line**
> 
> `ignore_errors` is a keyword that tells Ansible to keep running the remaining tasks on a host even after the current task fails on it, marking that failure as *ignored* instead of stopping the host.

It is not a module. It is a **keyword**, like `when`, `become` or `register`, and you can put it on a task, a block or a whole play. It takes a boolean, so `true` or `false`, and it can also be a Jinja2 expression such as `"{{ env != 'prod' }}"`.

The important word is *ignore*. Ansible does not fix the failure, retry it or hide it from the task output. The task still fails, the red `fatal` line still prints, and the result still says `failed: true`. The only thing that changes is what Ansible does next.

> ignore_errors does not make a task succeed. It only stops a failure from ending the run for that host.

---

## 2. What Happens When a Task Fails

To see why the keyword exists, you need the default rule. Ansible runs each task across all hosts in the play. If a task fails on one host, that host is taken out of the rest of the play. Other hosts carry on. At the end, the recap shows `failed=1` for the host that stopped.

![Flow from top to bottom. A task fails on a host, because of a non zero return code or a module error. A yellow decision asks whether ignore_errors is true. If no, the host stops here and gets no more tasks, and the recap shows failed=1 in a black node. If yes, the failure is printed as ...ignoring and counted as ignored, in yellow, then the next task runs on the same host, and the recap shows ignored=1 with failed staying 0 in a black node.](../images/ansible-ignore-errors/1796032158487-104509085.png)

*One keyword decides whether a failed host stops or keeps going.*

Here is the start of Aadhya's original patch playbook, with no error handling at all.

```yaml
- name: Monthly patching
  hosts: live_classes
  become: true
  tasks:
    - name: Stop old video monitor
      ansible.builtin.systemd_service:
        name: vidmon-agent
        state: stopped

    - name: Upgrade all packages
      ansible.builtin.apt:
        upgrade: dist
        update_cache: true
```

*`patch.yml` before the fix. The first task assumes every host has the agent.*

Running it against three hosts, where `live03` is one of the newer servers, gives output like this with ansible-core 2.21. The `Origin` lines that point at the file are trimmed.

```plaintext
TASK [Stop old video monitor] **************************************************
changed: [live01]
changed: [live02]
[ERROR]: Task failed: Module failed: Could not find the requested service vidmon-agent: host
fatal: [live03]: FAILED! => {"changed": false, "msg": "Could not find the requested service vidmon-agent: host"}

TASK [Upgrade all packages] ****************************************************
changed: [live01]
changed: [live02]

PLAY RECAP *********************************************************************
live01                     : ok=2    changed=2    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
live02                     : ok=2    changed=2    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
live03                     : ok=0    changed=0    unreachable=0    failed=1    skipped=0    rescued=0    ignored=0
```

`live03` never reached the upgrade task. That is exactly how 18 servers went unpatched for five weeks. The default rule is a safety feature, not a bug. It stops Ansible from piling more changes on a server that is already in an unexpected state.

---

## 3. The Syntax and Where It Goes

#### On a single task

```yaml
- name: Stop old video monitor
  ansible.builtin.systemd_service:
    name: vidmon-agent
    state: stopped
  ignore_errors: true
```

*The keyword sits at the same level as the module name, not inside the module arguments.*

```plaintext
TASK [Stop old video monitor] **************************************************
changed: [live01]
changed: [live02]
[ERROR]: Task failed: Module failed: Could not find the requested service vidmon-agent: host
fatal: [live03]: FAILED! => {"changed": false, "msg": "Could not find the requested service vidmon-agent: host"}
...ignoring

PLAY RECAP *********************************************************************
live03                     : ok=2    changed=1    unreachable=0    failed=0    skipped=0    rescued=0    ignored=1
```

Notice the `...ignoring` line under the fatal message. The recap now counts the failure under `ignored`, and the host went on to run the upgrade. An ignored task is also counted in `ok`, which surprises people the first time they read a recap.

#### On a block or a play

Put on a block, the keyword applies to every task inside it. Put on a play, it applies to every task in the play. Both are valid, and both are almost always a bad idea, because they ignore failures you have not thought about yet. That is precisely the mistake that caused the 7:05 PM outage.

#### Driven by a condition

```yaml
- name: Warm the search index
  ansible.builtin.command: /opt/classes/bin/warm-index --quick
  changed_when: false
  ignore_errors: "{{ deploy_env != 'prod' }}"
```

*In staging a failed warm up is tolerated. In production it stops the host.*

---

## 4. Reading the Result After You Ignore It

Ignoring a failure is only safe if you look at it afterwards. Use `register` to save the result, then test it with the `failed` or `succeeded` Jinja2 tests. The registered variable still holds `rc`, `stderr` and `msg`, so you can report exactly what went wrong.

![Flow in two rows. Top row from left to right: an optional task purges the CDN cache; register: purge saves the result, in yellow; check the result with purge is failed, in yellow. Second row: warn in the output and show the real error; then patching continues while real failures still stop, in a black node.](../images/ansible-ignore-errors/1796032160024-894324098.png)

*Ignore one optional step, then check it and say so loudly.*

```yaml
- name: Purge the CDN cache for the player assets
  ansible.builtin.uri:
    url: https://cdn-admin.internal.example.com/purge
    method: POST
    body_format: json
    body:
      path: /player/*
    status_code: 200
    timeout: 10
  register: purge
  ignore_errors: true

- name: Warn when the purge did not work
  ansible.builtin.debug:
    msg: "CDN purge failed: {{ purge.msg | default('no message') }}. Purge it by hand after the run."
  when: purge is failed
```

*A stale cache is annoying, not dangerous, so this one failure may be ignored. It is still reported.*

```plaintext
TASK [Purge the CDN cache for the player assets] *******************************
[ERROR]: Task failed: Module failed: Status code was -1 and not [200]: Request failed: <urlopen error timed out>
fatal: [live01]: FAILED! => {"changed": false, "msg": "Status code was -1 and not [200]: Request failed: <urlopen error timed out>", "status": -1, "url": "https://cdn-admin.internal.example.com/purge"}
...ignoring

TASK [Warn when the purge did not work] ****************************************
ok: [live01] => {
    "msg": "CDN purge failed: Status code was -1 and not [200]: Request failed: <urlopen error timed out>. Purge it by hand after the run."
}
```

*Output from one host, with the Origin lines and some result fields trimmed.*

The same idea works with return codes. After `register: result` on a command task, `result.rc` holds the exit code and `result is failed` is true when Ansible judged the task a failure. Prefer the test over `result.failed`, because the test also works cleanly when the task was skipped.

---

## 5. What ignore_errors Cannot Catch

The keyword covers a task that ran and came back failed. Several problems never reach that point.

| Problem | Does ignore_errors help? | What to use instead |
|---|---|---|
| Module returns failed, such as a missing service or apt error | Yes | Better: avoid the failure with a condition or failed_when |
| Host unreachable, SSH timeout or bad key | No, the host is marked UNREACHABLE | ignore_unreachable: true on the task or play |
| YAML syntax error or unknown keyword | No, the playbook never starts | ansible-playbook --syntax-check and ansible-lint in CI |
| Misspelled module name | No, the playbook fails before any task runs | Fix the name; ansible-lint catches it early |
| Handler that fails later in the run | Only if the handler itself has the keyword | Put error handling on the handler task |

Unreachable hosts are the one that catches people. With `ignore_errors: true`, a host that times out on SSH is still marked `unreachable=1` and dropped. The separate keyword `ignore_unreachable: true` exists for that case, and the recap then counts it under `ignored` instead.

> **Note**
> 
> Behaviour around undefined variables has changed across ansible-core versions. Do not rely on ignore_errors to cover a typo in a variable name. Catch those with ansible-lint and a run in check mode.

---

## 6. ignore_errors Compared With Its Neighbours

Module 14 covers several tools for failures. They solve different problems, and choosing the right one is the real skill.

| Tool | What it does | Good for |
|---|---|---|
| ignore_errors | Lets a host continue after a failed task | Truly optional steps whose failure you then report |
| failed_when | Redefines what counts as a failure | Commands with odd exit codes or error text in stdout |
| when | Skips the task unless a condition is true | Steps that only apply to some hosts |
| block with rescue | Runs recovery tasks when something fails | Rollback, cleanup and alerts |
| ignore_unreachable | Lets a host continue after a connection failure | Fleets with laptops or flaky edge devices |

A rule of thumb: if you can predict the failure, prevent it with `when` or describe it with `failed_when`. Use `ignore_errors` only when the failure is real, harmless and you will report it.

---

## 7. Aadhya's Playbook, Fixed Properly

Aadhya removed all 23 blanket keywords and went through the playbook task by task.

1. **Remove the blanket:** delete every `ignore_errors: true` and run in check mode to see what fails honestly.
2. **Prevent the predictable failure:** gather service facts and stop `vidmon-agent` only where it exists.
3. **Let dangerous failures stop the host:** the apt upgrade has no error handling, so a full disk now halts that server before the restart.
4. **Keep one ignore, with a check:** the CDN purge stays optional, with `register` and a warning task.
5. **Limit the blast radius:** patch in batches of 10 with `serial`, and stop everything if more than 20% of a batch fails.
6. **Add a guard:** check free space on `/var` before upgrading.

```yaml
- name: Monthly patching
  hosts: live_classes
  become: true
  serial: 10
  max_fail_percentage: 20
  tasks:
    - name: Gather service facts
      ansible.builtin.service_facts:

    - name: Stop old video monitor where it exists
      ansible.builtin.systemd_service:
        name: vidmon-agent
        state: stopped
      when: "'vidmon-agent.service' in ansible_facts.services"

    - name: Check free space on /var
      ansible.builtin.command: df --output=avail -BM /var
      register: var_space
      changed_when: false

    - name: Stop if less than 2 GB is free on /var
      ansible.builtin.assert:
        that: (var_space.stdout_lines[1] | trim | replace('M', '') | int) >= 2048
        fail_msg: "Only {{ var_space.stdout_lines[1] | trim }} free on /var, clean up before patching"

    - name: Upgrade all packages
      ansible.builtin.apt:
        upgrade: dist
        update_cache: true

    - name: Restart the class service
      ansible.builtin.systemd_service:
        name: live-classes
        state: restarted
```

*`patch.yml` after the fix. No ignore_errors anywhere in the dangerous path.*

On the next patch night, 2 servers stopped at the disk check with a clear message, Aadhya cleaned old logs on them and reran just those hosts with `--limit`. All 60 servers were patched, the class service never restarted on a broken upgrade, and the recap finally told the truth.

> 💡 **What changed**
> 
> The keyword did not get better. Aadhya started asking one question before every ignore_errors: if this fails, is it safe for the next task to run? For a CDN purge the answer is yes. For a package upgrade before a restart, the answer is a clear no.

---

## 8. Common Myths

**✅ Pros**

- Reality: the task still fails and prints a fatal line; only the next step changes.
- Reality: unreachable hosts need ignore_unreachable, a separate keyword.
- Reality: a recap with ignored above 0 deserves a look every time.
- Reality: most failures can be prevented with when or described with failed_when.

**❌ Cons**

- Myth: ignore_errors makes a failing task succeed.
- Myth: ignore_errors covers every kind of error, connections included.
- Myth: failed=0 in the recap means the run was clean.
- Myth: ignore_errors is the normal way to handle expected failures.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| ignore_errors on every task or the whole play | Real failures like a full disk are silently skipped | Use it on single optional tasks only |
| Ignoring without register | Nobody ever learns the task failed | Register the result and check it with is failed |
| Using it for a missing service or package | The output is full of red noise every run | Use service_facts or package_facts with when |
| Expecting it to cover SSH timeouts | The host is still dropped as unreachable | Use ignore_unreachable where it is truly fine |
| Putting it inside the module arguments | The module rejects an unsupported parameter | Indent it at task level, beside register and when |

---

## 10. Interview Questions on This Topic

Interviewers use this keyword to see whether you understand how Ansible treats failures, not just the syntax.

| Question | What a strong answer includes |
|---|---|
| What does ignore_errors do? | Host continues after a failed task; failure shows as ignored in the recap |
| Does it catch unreachable hosts? | No; ignore_unreachable is separate; syntax errors are not caught either |
| How do you know an ignored task failed? | register the result and test it with is failed, then warn or act |
| ignore_errors vs failed_when? | One tolerates a failure; the other redefines what failure means |
| When would you avoid it? | Before restarts or migrations, and never as a blanket on a play |

#### A weak answer and a strong one

> ignore_errors is used when a task fails so that the playbook does not stop. You can add it to any task that gives an error.

> By default a failed task removes that host from the rest of the play. ignore_errors lets the host continue and the recap counts it as ignored. It does not cover unreachable hosts, which need ignore_unreachable. I use it only on optional steps like a CDN purge, always with register and a follow up check. After a blanket ignore_errors hid a failed apt upgrade at my last job, we replaced it with service facts, an assert on disk space and serial batches.

The second answer explains the default rule, names the limits and shows judgement from a real incident. That is what separates someone who has run Ansible in production from someone who has only read about it.

---

## 11. Try This Today

You can do all of this in about 20 minutes on a free Ubuntu VM from Multipass, WSL or an AWS free tier instance, running Ansible against `localhost`.

- **Set up:** install Ansible with `pipx install ansible-core` and create `lab.yml` with `hosts: localhost` and `connection: local`.
- **See the default:** add a task `ansible.builtin.command: /usr/bin/false` followed by a debug task. Run it and confirm the debug task never runs and the recap shows `failed=1`.
- **Ignore it:** add `ignore_errors: true` and `register: r`. Run again and find the `...ignoring` line and `ignored=1`.
- **Report it:** add a debug task with `when: r is failed` that prints `r.rc`.
- **Do it properly:** replace the whole thing with a `systemd_service` task for a made up service, guarded by `service_facts` and `when`, so the run is clean with no ignores.

---

## 12. Key Takeaways

- By default, a failed task removes that host from the rest of the play while other hosts continue.
- ignore_errors lets the host continue; the task still fails, prints ...ignoring and counts as ignored.
- It works on tasks, blocks and plays, but use it on single optional tasks only.
- Always register the result and check it with `is failed` so ignored failures are reported.
- It does not cover unreachable hosts or syntax errors; ignore_unreachable and linting handle those.
- Next up is **block**, which groups tasks so you can apply keywords and error handling to all of them at once.
