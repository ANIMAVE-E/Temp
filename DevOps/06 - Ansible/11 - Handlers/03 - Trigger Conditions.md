# Trigger Conditions

*Ansible › Handlers*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-trigger-conditions

Advik worked on the platform team of an edtech company in Noida. Eight servers ran the video transcoding workers that turned recorded lectures into 720p, 1080p and audio only versions. A cron job on the Ansible control node ran a playbook every 30 minutes to keep the worker config in sync. The playbook had one task that ran a shell script to render the config, and that task notified a handler that restarted the workers.

Students started complaining that new lectures took hours to appear. Advik dug through the worker logs and found the pattern: the workers restarted every 30 minutes, 48 times a day on every server, and each restart killed whatever jobs were halfway done. About 350 transcoding jobs a day were starting over from zero, which burned roughly ₹18,000 a month in extra compute. Nobody had changed the config in three weeks. The handler was firing anyway, and the reason was hiding in one small idea: what exactly makes a handler trigger.

![Map of this topic. A black header node says Trigger Conditions and points to six parts. The changed rule, only changed notifies. changed_when for command and shell. Loops and check mode, edge cases that surprise. when on handlers, a second gate. Flush and failures, force_handlers. And interview questions, what they really ask.](../images/ansible-trigger-conditions/1796031993450-222722741.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Actually Triggers a Handler

> 💡 **In one line**
> 
> A handler is queued only when a task that notifies it finishes with the status *changed* on that host, and it then runs at the next flush point if the host is still healthy and the handler's own `when` condition, if any, is true.

That sentence has three separate gates. The first is the task result: only `changed` counts. The second is the flush point: a queued handler waits until the end of the current section or a `meta: flush_handlers`. The third is the handler itself, which can carry its own `when` condition like any other task.

Advik's problem lived entirely in the first gate. The playbook looked like this.

```yaml
- name: Keep transcoder workers in sync
  hosts: transcoders
  become: true
  tasks:
    - name: Render worker config
      ansible.builtin.command: /opt/transcoder/bin/render-config.sh
      notify: Restart transcoder workers

  handlers:
    - name: Restart transcoder workers
      ansible.builtin.systemd_service:
        name: transcoder-worker
        state: restarted
```

*transcoders.yml, the original version. The command module has no idea whether the script changed anything.*

On every run against the eight servers, the output looked like this (trimmed to two hosts).

```plaintext
TASK [Render worker config] ****************************************************
changed: [transcode-01]
changed: [transcode-02]

RUNNING HANDLER [Restart transcoder workers] ***********************************
changed: [transcode-01]
changed: [transcode-02]
```

---

## 2. The Changed Status Decides Everything

Every task ends with one status per host. Ansible looks at that status, and only one of them queues the handlers listed in `notify`.

![Decision flow for one task on one host, top to bottom. The task finishes and the module returns a result. A yellow decision asks whether the task failed, was skipped or the host was unreachable. If yes, nothing is queued, even with ignore_errors, shown in grey. If no, a second yellow decision asks whether the result is changed after changed_when is applied. If no, the result is ok, nothing is queued and the handler stays asleep. If yes, the handler is queued once per host, shown in black.](../images/ansible-trigger-conditions/1796031994310-701479884.png)

*Only a changed result queues a handler. Everything else is silent.*

| Task result on a host | Shows in output as | Queues the handler? |
|---|---|---|
| Changed something | changed | Yes |
| Nothing to change | ok | No |
| when was false | skipping | No |
| Failed | fatal / FAILED! | No, and the host stops |
| Failed with ignore_errors: true | fatal, then ...ignoring | No |
| Host could not be reached | UNREACHABLE! | No |
| Loop where any item changed | changed for that item | Yes, once |
| Would change in --check mode | changed | Yes, handler runs in check mode |

The status comes from the module. Modules like `template`, `copy`, `lineinfile` and `apt` compare the wanted state with the real state, so they report `changed` only when they actually did something. That is why they pair so well with handlers.

The `command` and `shell` modules cannot do that. They run whatever you give them and report `changed` every single time, because Ansible has no way to know what your script did. Advik's script really did change nothing on most runs, but the module said changed, so the handler fired 48 times a day.

---

## 3. changed_when: Telling Ansible the Truth

The fix is to make the script say whether it changed anything, and then tell Ansible how to read that answer with `changed_when`. Advik rewrote the script so it builds the config in a temporary file and only replaces the real file when the content differs.

```bash
#!/usr/bin/env bash
set -euo pipefail

target=/etc/transcoder/workers.conf
tmp=$(mktemp)
trap 'rm -f "$tmp"' EXIT

/opt/transcoder/bin/gen-config --env prod > "$tmp"

if cmp -s "$tmp" "$target"; then
  echo "UNCHANGED"
else
  install -m 0644 "$tmp" "$target"
  echo "UPDATED"
fi
```

*render-config.sh. cmp -s compares silently; install copies the file with the right mode only when it differs.*

Then the task registers the result and decides the status from the output.

```yaml
    - name: Render worker config
      ansible.builtin.command: /opt/transcoder/bin/render-config.sh
      register: render
      changed_when: "'UPDATED' in render.stdout"
      notify: Restart transcoder workers
```

*register saves the result; changed_when turns the script's own answer into the task status.*

- **register: render:** stores stdout, stderr and rc of the command in a variable for this host.
- **changed_when:** a condition evaluated after the task runs. If it is true the task is changed, if false it is ok, whatever the module said.
- **changed_when: false:** means this task never changes anything, so it never notifies. Use it for read only commands like `nginx -t` or `df -h`.

Another clean pattern is exit codes. The script exits 0 when nothing changed and 2 when it changed something, and the task reads `rc`.

```yaml
    - name: Render worker config
      ansible.builtin.command: /opt/transcoder/bin/render-config.sh
      register: render
      changed_when: render.rc == 2
      failed_when: render.rc not in [0, 2]
      notify: Restart transcoder workers
```

*failed_when stops exit code 2 being treated as a failure while still catching real errors.*

With this change, a run where the config is identical looks like this on the same servers.

```plaintext
TASK [Render worker config] ****************************************************
ok: [transcode-01]
ok: [transcode-02]

PLAY RECAP *********************************************************************
transcode-01               : ok=2    changed=0    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
transcode-02               : ok=2    changed=0    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
```

---

## 4. Loops and Check Mode

#### Loops notify once

When a task loops, Ansible looks at the whole task. If any single item changed, the task counts as changed and the handler is queued, still only once.

```yaml
    - name: Render encoding profiles
      ansible.builtin.template:
        src: "profiles/{{ item }}.yml.j2"
        dest: "/etc/transcoder/profiles/{{ item }}.yml"
        owner: root
        group: root
        mode: "0644"
      loop:
        - 720p
        - 1080p
        - audio-only
      notify: Restart transcoder workers
```

```plaintext
TASK [Render encoding profiles] ************************************************
ok: [transcode-01] => (item=720p)
changed: [transcode-01] => (item=1080p)
ok: [transcode-01] => (item=audio-only)

RUNNING HANDLER [Restart transcoder workers] ***********************************
changed: [transcode-01]
```

*Only the 1080p profile changed, and that was enough to queue one restart.*

#### Check mode counts would change

Running `ansible-playbook -i inventory.ini transcoders.yml --check --diff` is a dry run. A task that *would* change reports `changed`, so its handler is queued and then runs in check mode too. The `systemd_service` module supports check mode, so it reports that it would restart without touching the service. A `command` task is skipped in check mode, so it notifies nothing there. Keep that in mind before trusting a dry run of a script based playbook.

---

## 5. A Second Gate: when on the Handler

A handler is a task, so it can have its own `when`. Advik's team wanted one extra safety switch: during exam week, no worker restarts at all, even if the config changed.

```yaml
  handlers:
    - name: Restart transcoder workers
      ansible.builtin.systemd_service:
        name: transcoder-worker
        state: restarted
      when: restart_workers | default(true) | bool
```

*Run with -e restart_workers=false to change files but hold back the restart.*

```plaintext
RUNNING HANDLER [Restart transcoder workers] ***********************************
skipping: [transcode-01]
skipping: [transcode-02]
```

The condition is checked when the handler runs, not when it is notified. There is a trap here. A skipped handler has used up its notification. On the next normal run the config file is already correct, the task reports `ok`, and nothing notifies the handler again. If you hold back a restart this way, write down that the restart is pending and do it by hand, or with a separate play, once the freeze ends.

---

## 6. Flush Points and Failures

A queued handler is a promise, not a guarantee. Two more things decide whether it actually runs.

![What happens to a queued handler, top to bottom. The handler is queued on this host. Then the flush point arrives, the end of a section or a meta flush_handlers. A yellow decision asks whether a later task failed on this host. If yes and force_handlers is not set, the handler is dropped and the change sits on disk but is not live, shown in grey. If no, or if forced, a second yellow decision asks whether the handler's own when is true. If no, the output shows skipping and the notification is used up. If yes, the handler runs in definition order, shown in black.](../images/ansible-trigger-conditions/1796031995530-907966898.png)

*Queued is not the same as run. A later failure or a false when can stop it.*

The dangerous case is a failure. Two weeks after the fix, a real config change went out. The render task reported changed and queued the restart. Then a later task that checked free disk space failed on transcode-05. Ansible stops working on a failed host, so its queued handler never ran. The next run, the config was already in place, the task said `ok`, and transcode-05 ran the old config for two days.

```yaml
- name: Keep transcoder workers in sync
  hosts: transcoders
  become: true
  force_handlers: true
  tasks:
    - name: Render worker config
      ansible.builtin.command: /opt/transcoder/bin/render-config.sh
      register: render
      changed_when: "'UPDATED' in render.stdout"
      notify: Restart transcoder workers

    - name: Apply the new config before health checks
      ansible.builtin.meta: flush_handlers

    - name: Check free space on the scratch disk
      ansible.builtin.command: df --output=pcent /var/lib/transcoder
      register: scratch
      changed_when: false
      failed_when: scratch.stdout_lines[-1] | trim | replace('%', '') | int > 90

  handlers:
    - name: Restart transcoder workers
      ansible.builtin.systemd_service:
        name: transcoder-worker
        state: restarted
```

*force_handlers: true runs queued handlers even on a host where a later task failed. flush_handlers runs them right away.*

- **force_handlers: true:** on the play, or `--force-handlers` on the command line, or `force_handlers = True` under `[defaults]` in `ansible.cfg`. It does not help an unreachable host.
- **meta: flush_handlers:** runs every queued handler at that point. A handler can run again later in the same play if something notifies it after the flush.
- **Handlers notifying handlers:** a handler that reports changed can notify another handler. On current ansible-core the second one runs in the same flush. Older releases were stricter about order, so writing chains top to bottom is still the safe habit.

> 💡 **Why ok after a failure is the worst case**
> 
> A failed run is loud. The next run is quiet and green, because the file is already correct. That quiet green run is exactly where a missed handler hides, which is why force_handlers belongs on any play where a handler applies a config change.

---

## 7. Advik's Playbook, Fixed Properly

Here is how the team rolled out the fix across all eight servers.

1. **Make the script honest:** render to a temp file, compare with `cmp -s`, print UPDATED or UNCHANGED.
2. **Read the answer:** `register` plus `changed_when: "'UPDATED' in render.stdout"` on the task.
3. **Dry run:** `--check --diff` to confirm the template tasks report ok on all hosts.
4. **Protect against failures:** `force_handlers: true` on the play and a flush before the health checks.
5. **Add the freeze switch:** `when: restart_workers | default(true) | bool` on the handler.
6. **Watch a day of cron runs:** the recap shows `changed=0` and no RUNNING HANDLER lines.

The next day the workers restarted zero times. Killed jobs dropped from about 350 a day to none, and new lectures appeared within 20 minutes of upload. The extra ₹18,000 a month in compute disappeared from the next bill.

---

## 8. Common Myths

**✅ Pros**

- Reality: a handler fires only when its notifying task reports changed on that host.
- Reality: command and shell always report changed unless you set changed_when.
- Reality: a failed task notifies nothing, even with ignore_errors: true.
- Reality: a skipped handler uses up its notification and will not retry on its own.

**❌ Cons**

- Myth: notify means the handler runs whenever the task runs.
- Myth: Ansible knows when a script changed something.
- Myth: ignore_errors lets a failed task still trigger its handler.
- Myth: a handler skipped by when will fire on the next run.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| notify on a bare command or shell task | Handler fires on every run | Add register and changed_when |
| changed_when: false on a task that writes files | Real changes never trigger the handler | Only use false for read only commands |
| Relying on default flush with later risky tasks | A failure drops the handler, config not live | force_handlers: true or flush_handlers early |
| Trusting --check for script tasks | command tasks are skipped, handlers look quiet | Make scripts idempotent and test on staging |
| Holding a restart with when and forgetting it | Notification used up, service runs old config | Track pending restarts and apply them later |

---

## 10. Interview Questions on This Topic

Interviewers like this topic because it shows whether you have debugged a handler that fired too often or not at all.

| Question | What a strong answer includes |
|---|---|
| When exactly does a handler run? | Notifying task reports changed, then the next flush point, once per host |
| Why does my handler fire every run? | command or shell always reports changed; fix with changed_when |
| Does a failed task notify? | No, not even with ignore_errors; skipped tasks do not notify either |
| Handler did not run after a failure. Why? | Host failed later, queued handlers dropped; use force_handlers |
| Can a handler have when? | Yes, checked at run time; a skip uses up the notification |

#### A weak answer and a strong one

> A handler runs when you notify it from a task. If it runs too much you can remove the notify.

> A handler is queued only when the notifying task reports changed on that host, and it runs at the next flush point. Failed, skipped and ignored tasks never notify. command and shell always report changed, so I make the script print whether it changed anything and use changed_when on the registered output. We had a restart firing 48 times a day because of exactly that. I also set force_handlers on config plays so a later failure cannot leave a changed file sitting on disk unapplied.

The strong answer names the exact rule, the most common cause of a noisy handler, and the failure trap, then backs it with a real number.

---

## 11. Try This Today

You can prove every rule in this lesson on your laptop in 15 minutes, with no servers. Install Ansible with `pipx install ansible-core`, save this as `trigger-lab.yml` and run `ansible-playbook trigger-lab.yml`.

```yaml
- name: Trigger condition lab
  hosts: localhost
  connection: local
  gather_facts: false
  tasks:
    - name: Plain command
      ansible.builtin.command: echo hello
      notify: Command handler

    - name: Read only command
      ansible.builtin.command: echo hello
      changed_when: false
      notify: Never handler

    - name: Skipped task
      ansible.builtin.debug:
        msg: never runs
      when: false
      notify: Never handler

    - name: Loop with one change
      ansible.builtin.debug:
        msg: "{{ item }}"
      loop: [a, b, c]
      changed_when: item == 'b'
      notify: Loop handler

  handlers:
    - name: Command handler
      ansible.builtin.debug:
        msg: command always changes

    - name: Never handler
      ansible.builtin.debug:
        msg: you should not see this

    - name: Loop handler
      ansible.builtin.debug:
        msg: loop handler ran once
```

*debug and echo only print text, so the lab is safe on any machine.*

- **Check one:** Command handler and Loop handler run once each; Never handler does not appear.
- **Check two:** add `ansible.builtin.fail:` with `ignore_errors: true` and a notify, and confirm nothing is queued.
- **Check three:** add a failing task at the end, then compare a run with and without `--force-handlers`.

---

## 12. Key Takeaways

- Only a task that reports changed on a host queues its handlers; ok, skipped, failed and unreachable never do.
- command and shell always report changed, so pair them with register and changed_when before notifying.
- A loop queues the handler once if any item changed, and check mode queues handlers for would be changes.
- A handler's own when is checked at run time, and a skip uses up the notification.
- A later failure drops queued handlers on that host unless force_handlers is set.
- Next up is **Restart Services**, which shows how to restart or reload real services from handlers safely, one batch of servers at a time.
