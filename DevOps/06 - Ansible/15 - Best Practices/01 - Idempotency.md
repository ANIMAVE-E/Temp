# Idempotency

*Ansible › Best Practices*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-idempotency

Vanya was a DevOps engineer at a digital lending company in Mumbai. A baseline playbook ran every 30 minutes from the scheduler against 40 Ubuntu servers that served the loan application API, so any manual change on a server would be corrected quickly. The idea was sound. The playbook was not.

One task tuned the kernel with `echo "net.core.somaxconn = 4096" >> /etc/sysctl.conf`. Another restarted nginx "to be safe". After three weeks, each server's `sysctl.conf` had about 1,000 copies of the same line, and nginx had restarted 48 times a day on every server. Each restart dropped in flight requests, and the API logged around 120 extra 502 errors a day across the fleet, some of them in the middle of loan applications. Worse, every run reported `changed=6` on all 40 hosts. When someone hand edited the nginx config on three servers, nobody noticed, because changed was never zero anyway.

![Map of this topic. A black header node reads Idempotency and points to six parts in a dashed box. Top row from left to right: what it means, the second run changes nothing, in yellow; the same change two ways, shell versus lineinfile; how modules do it, compare then act. Bottom row: command and shell, creates and changed_when, in yellow; proving it with check, diff and a second run; interview questions, what they really ask, in grey.](../images/ansible-idempotency/1796033206394-734457096.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Idempotency Actually Is

> 💡 **In one line**
> 
> An idempotent playbook brings a host to the desired state on the first run and changes nothing on every run after that, so running it once or fifty times gives the same result.

The word comes from maths, where applying an operation twice gives the same result as applying it once. In Ansible it means you describe the **end state**, such as "this line exists in this file", not the **action**, such as "append this line". The module checks the host and only acts when the host differs from what you described.

This is what makes the rest of Ansible safe. Retries from the last topic, reruns with `--limit`, scheduled drift correction and CI pipelines all assume that running a task again does no harm. And it is what makes the `changed` count meaningful: on a healthy fleet it should be zero, so anything above zero is real news.

> A good playbook is boring the second time. If it is not boring, it is not finished.

---

## 2. The Same Change Two Ways

Here is one change written twice: once as a shell command and once with the `lineinfile` module.

```yaml
- name: The same change two ways
  hosts: localhost
  connection: local
  gather_facts: false
  tasks:
    - name: Append with shell
      ansible.builtin.shell: echo "net.core.somaxconn = 4096" >> /tmp/lab/a.conf

    - name: Ensure the line with lineinfile
      ansible.builtin.lineinfile:
        path: /tmp/lab/b.conf
        regexp: '^net\.core\.somaxconn'
        line: net.core.somaxconn = 4096
        create: true
        mode: "0644"
```

*`two-ways.yml`. The regexp tells lineinfile which existing line to replace if the value ever changes.*

Run it twice. On ansible-core 2.21 the second run prints this:

```plaintext
TASK [Append with shell] *******************************************************
changed: [localhost]

TASK [Ensure the line with lineinfile] *****************************************
ok: [localhost]

PLAY RECAP *********************************************************************
localhost                  : ok=2    changed=1    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
```

```bash
cat /tmp/lab/a.conf
cat /tmp/lab/b.conf
```

```plaintext
net.core.somaxconn = 4096
net.core.somaxconn = 4096
net.core.somaxconn = 4096
```

The first two lines come from `a.conf` and the last one from `b.conf`. The shell task added a duplicate and said `changed` again. lineinfile saw the line was already there, did nothing and said `ok`. Multiply the shell version by 48 runs a day and you get Vanya's 1,000 lines.

---

## 3. How Ansible Modules Do It

![Flow from top to bottom. Read the current state of a file, package or service. A yellow decision asks whether it is the same as desired. If yes, do nothing and report ok. If no, make the change and report changed, in yellow, then notify handlers, only on a real change. Both paths end in a black node: the host matches the playbook.](../images/ansible-idempotency/1796033208182-754106601.png)

*Every idempotent module follows the same compare, then act pattern.*

Most modules are idempotent by design, because they take a desired state like `state: present`. A few cannot know what a command does, so you must help them.

| Module or keyword | Idempotent on its own? | What it compares |
|---|---|---|
| apt, dnf, package | Yes | Installed packages and versions |
| copy, template | Yes | File checksum, owner, group, mode |
| lineinfile, blockinfile | Yes, with a good regexp or marker | Whether the line or block already exists |
| file, user, group | Yes | Path type, ownership, user attributes |
| systemd_service with started or stopped | Yes | Current service state |
| systemd_service with restarted | No, it restarts every time | Nothing; use a handler instead |
| command, shell, raw | No, always reports changed | Nothing unless you add creates, removes or changed_when |

---

## 4. Making command and shell Idempotent

Sometimes there is no module, and you must run a binary. Three tools turn a command into an idempotent task.

- **creates:** skip the command if this path already exists. Perfect for one time setup that leaves a marker file.
- **removes:** the opposite: run only if this path exists.
- **changed_when:** decide changed from the output. Use `changed_when: false` for read only commands, and a real condition for commands that report whether they did work.

```yaml
- name: Making command idempotent
  hosts: lending_api
  become: true
  tasks:
    - name: Initialise the app data folder once
      ansible.builtin.command:
        cmd: /opt/lending/bin/lending-api init --data-dir /var/lib/lending
        creates: /var/lib/lending/.initialised

    - name: Run migrations and report changed only when work was done
      ansible.builtin.command: /opt/lending/bin/lending-api migrate
      register: migrate
      changed_when: "'No pending migrations' not in migrate.stdout"

    - name: Read the app version
      ansible.builtin.command: /opt/lending/bin/lending-api --version
      register: app_version
      changed_when: false
```

*The init command must create the marker file itself, or creates has nothing to find.*

On the second run the init task prints `ok` without running the command, the migration task prints `ok` because the tool said there was nothing to do, and the version check is never counted as a change.

> **Note**
> 
> In check mode (`--check`), Ansible skips command and shell tasks that have no `creates` or `removes`, because it cannot predict what they would do. With one of those set, it checks the path and reports ok or changed without running anything. This is one more reason to prefer real modules, or at least give commands a marker.

---

## 5. Restarts Belong in Handlers

A task with `state: restarted` restarts every run. A handler restarts only when a task that notifies it reports changed. That one difference removed Vanya's 48 daily restarts.

```yaml
- name: Restart nginx to be safe
  ansible.builtin.service:
    name: nginx
    state: restarted
```

*Not idempotent. This was in Vanya's old playbook.*

```yaml
- name: Deploy the nginx site
  ansible.builtin.template:
    src: lending-api.conf.j2
    dest: /etc/nginx/sites-available/lending-api.conf
    owner: root
    group: root
    mode: "0644"
  notify: Reload nginx
```

*Idempotent. The Reload nginx handler runs only when the rendered file actually differs.*

Prefer `reloaded` over `restarted` for nginx when only the configuration changed. A reload starts new workers with the new config and lets old ones finish their requests, so nothing is dropped.

---

## 6. Proving a Playbook Is Idempotent

1. **Run it twice:** the second run must show `changed=0` on every host.
2. **Use check and diff:** `ansible-playbook site.yml --check --diff` shows what would change without changing it.
3. **Automate it in CI:** a script runs the playbook twice against a throwaway VM or container and fails if the second run changes anything.
4. **Use Molecule for roles:** its `idempotence` step does the same second run check as part of `molecule test`.

```bash
ansible-playbook -i inventory/staging.ini baseline.yml --check --diff
```

*Dry run with a diff of every file that would change.*

```plaintext
TASK [Use the AWS time server] *************************************************
--- before: /etc/chrony/chrony.conf (content)
+++ after: /etc/chrony/chrony.conf (content)
@@ -20 +20 @@
-server 169.254.169.123 prefer iburst
+server 169.254.169.123 prefer iburst minpoll 4 maxpoll 4

changed: [api03]
```

*Trimmed output from one staging host; line numbers depend on the file.*

```bash
#!/usr/bin/env bash
set -euo pipefail

playbook="${1:?usage: idempotence-check.sh playbook.yml inventory}"
inventory="${2:?usage: idempotence-check.sh playbook.yml inventory}"

ansible-playbook -i "$inventory" "$playbook"

second_run=$(ansible-playbook -i "$inventory" "$playbook")
echo "$second_run"

if grep -Eq 'changed=[1-9]' <<<"$second_run"; then
  echo "Not idempotent: the second run changed something" >&2
  exit 1
fi
echo "Idempotent: the second run changed nothing"
```

*`idempotence-check.sh`, run in the pipeline against a fresh test VM.*

---

## 7. Vanya's Baseline, Rewritten

![Flow in two rows. Top row from left to right: the old playbook appends a line and restarts nginx; running every 30 minutes, duplicate lines pile up, in yellow; nginx restarts cause 502s and a noisy recap. Second row: use modules and handlers, in yellow; a CI second run must be changed=0; final black node, a quiet fleet where changed means real drift.](../images/ansible-idempotency/1796033216469-886028245.png)

*From a noisy playbook to one where every changed is worth reading.*

```yaml
- name: Baseline for lending API servers
  hosts: lending_api
  become: true
  handlers:
    - name: Apply sysctl settings
      ansible.builtin.command: sysctl --system
      changed_when: true

    - name: Reload nginx
      ansible.builtin.systemd_service:
        name: nginx
        state: reloaded

    - name: Restart chrony
      ansible.builtin.systemd_service:
        name: chrony
        state: restarted

  tasks:
    - name: Install baseline packages
      ansible.builtin.apt:
        name:
          - nginx
          - chrony
          - auditd
        state: present
        update_cache: true
        cache_valid_time: 3600

    - name: Remove old duplicate lines from sysctl.conf
      ansible.builtin.lineinfile:
        path: /etc/sysctl.conf
        regexp: '^net\.core\.somaxconn'
        state: absent

    - name: Set kernel network limits
      ansible.builtin.copy:
        dest: /etc/sysctl.d/90-lending.conf
        content: |
          net.core.somaxconn = 4096
          net.ipv4.tcp_tw_reuse = 1
        owner: root
        group: root
        mode: "0644"
      notify: Apply sysctl settings

    - name: Deploy the nginx site
      ansible.builtin.template:
        src: lending-api.conf.j2
        dest: /etc/nginx/sites-available/lending-api.conf
        owner: root
        group: root
        mode: "0644"
      notify: Reload nginx

    - name: Enable the nginx site
      ansible.builtin.file:
        src: /etc/nginx/sites-available/lending-api.conf
        dest: /etc/nginx/sites-enabled/lending-api.conf
        state: link
      notify: Reload nginx

    - name: Use the AWS time server
      ansible.builtin.lineinfile:
        path: /etc/chrony/chrony.conf
        regexp: '^server 169\.254\.169\.123'
        line: server 169.254.169.123 prefer iburst minpoll 4 maxpoll 4
      notify: Restart chrony

    - name: Keep nginx and chrony running
      ansible.builtin.systemd_service:
        name: "{{ item }}"
        state: started
        enabled: true
      loop:
        - nginx
        - chrony

    - name: Read the app version
      ansible.builtin.command: /opt/lending/bin/lending-api --version
      register: app_version
      changed_when: false
```

*`baseline.yml`. lineinfile with state: absent removes every matching line, which cleans up the old duplicates in one run.*

- **Own whole files:** the sysctl settings live in their own file under `/etc/sysctl.d/`, written with copy, so there is nothing to append to and nothing to duplicate.
- **Handlers for side effects:** sysctl reload, nginx reload and chrony restart happen only when their files change.
- **Read only commands are honest:** the version check uses `changed_when: false`.

The first run cleaned up the duplicate lines and reloaded nginx once. From the second run on, the scheduler logs looked like this:

```plaintext
PLAY RECAP *********************************************************************
lending-api-01             : ok=9    changed=0    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
lending-api-02             : ok=9    changed=0    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
lending-api-03             : ok=9    changed=0    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
```

*Trimmed to three of 40 hosts. ok counts fact gathering and every task.*

The restart 502s disappeared. Ten days later, a scheduler run showed `changed=1` on one server: an engineer had edited the nginx site by hand during an incident. Vanya saw it within 30 minutes, the playbook had already put the reviewed config back, and the fix went into Git properly. For the first time, changed meant something.

> 💡 **What changed**
> 
> Vanya did not add new features to the playbook. Each task was rewritten to describe an end state instead of an action, restarts moved into handlers, and CI started failing any change whose second run was not quiet.

---

## 8. Common Myths

**✅ Pros**

- Reality: Ansible modules are idempotent; command and shell are not unless you help them.
- Reality: changed=0 on a second run is the goal, not a sign that nothing works.
- Reality: a restart task restarts every time; handlers restart only on change.
- Reality: an ok result still means the module checked the host.

**❌ Cons**

- Myth: everything written in Ansible is automatically idempotent.
- Myth: a run that changes nothing did nothing useful.
- Myth: restarting services every run is a harmless safety net.
- Myth: ok means the task was skipped.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Appending with echo >> in shell | Duplicate lines pile up on every run | Use lineinfile, blockinfile or copy |
| state: restarted as a normal task | Service restarts on every run and drops requests | Notify a handler from the task that changes config |
| Read only commands without changed_when | Recap always shows changed, hiding real drift | Add changed_when: false |
| lineinfile without regexp | A changed value adds a second line instead of replacing | Add a regexp that matches the old line |
| Never running the playbook twice in testing | Non idempotent tasks reach production | Make a second run with changed=0 a CI gate |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is idempotency in Ansible? | Same end state however many times it runs; second run reports changed=0 |
| Are command and shell idempotent? | No; use creates, removes or changed_when, or a real module |
| How do you restart a service only when needed? | notify a handler from the config task; reload over restart when possible |
| How do you test idempotency? | Run twice, --check --diff, CI gate on changed, Molecule idempotence step |
| Why does it matter? | Safe reruns and retries, drift correction, meaningful changed counts |

#### A weak answer and a strong one

> Idempotency means Ansible does not repeat things that are already done.

> Idempotency means the playbook describes an end state, so the first run converges the host and every later run reports changed=0. Most modules compare the current state first. command and shell cannot, so I add creates, removes or changed_when, or use a module. Restarts go in handlers. I prove it with a second run in CI that fails on any change, and on a scheduled drift run that makes a non zero changed count real news.

The strong answer covers the idea, the exceptions, the fix for each and how it is tested. Linking it to drift detection shows the candidate understands why it matters in production.

---

## 11. Try This Today

About 20 minutes on your laptop or a free Ubuntu VM from Multipass or WSL, with `pipx install ansible-core` and `hosts: localhost`, `connection: local`.

- **Compare:** run the two ways playbook from section 2 three times and count the lines in each file.
- **Change a value:** edit the lineinfile line to 8192 and run with `--check --diff` to see the planned change, then run for real.
- **Fix a command:** add a command task that touches `/tmp/lab/init.done` with `creates` set to that path, and confirm the second run says ok.
- **Gate it:** save the idempotence check script, run `shellcheck` on it, then run it against your lab playbook.

---

## 12. Key Takeaways

- An idempotent playbook converges the host once and reports changed=0 on every later run.
- Describe end states with modules; command and shell need creates, removes or changed_when.
- Restarts belong in handlers, and reload beats restart when only config changed.
- Prove it with a second run, check and diff, and a CI gate that fails on any change.
- When the fleet is quiet, every changed in the recap is a real event worth reading.
- Next up is **Project Structure**, which shows how to lay out inventories, roles, variables and playbooks so a growing Ansible codebase stays easy to work in.
