# Modules

*Ansible › Ansible Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-modules

Samar was a DevOps engineer at an edtech company in Jaipur that ran online mock tests for about 40,000 students preparing for JEE. The exam portal sat on 24 Ubuntu servers, and a playbook written by a previous engineer set them up. It looked like Ansible, but almost every task was `shell:` with an `apt-get` or an `echo >>` inside. Every run reported `changed=11` on every server, so nobody could tell real drift from noise.

One Sunday at 2 AM the database disk hit 100% I/O and the morning test opened 25 minutes late. Samar traced it to one line: `shell: echo "0 2 * * * root /opt/scripts/backup.sh" >> /etc/crontab`. The playbook had run 30 times that month, so `/etc/crontab` now held 30 copies of the backup job, all starting at the same minute. The fix was not more shell. It was learning what Ansible modules are and why they exist.

![Map of this topic. A black header node says Modules and points to six parts. What a module is, JSON in and JSON out. Running modules, ad hoc and with ansible-doc. Everyday modules such as apt, template and service. Return values, covering changed, register and rc. Shell versus modules, Samar's 30 cron jobs. And interview questions, what they really ask.](../images/ansible-modules/1796031472414-633111349.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Module Is

> 💡 **In one line**
> 
> A module is a small, self contained program, usually Python, that Ansible copies to a managed node and runs with your task's arguments; it checks the current state, changes only what differs and returns a JSON result saying whether anything changed.

Every task in a playbook calls exactly one module. In `ansible.builtin.apt: name=nginx state=present`, the module is `apt` and the rest are its arguments. The full name `ansible.builtin.apt` is the **FQCN** (fully qualified collection name): collection namespace, collection name, module name. Using the FQCN avoids picking up a module with the same short name from another collection.

ansible-core ships about 70 modules in `ansible.builtin`. Thousands more come in collections such as `community.general`, `amazon.aws` and `kubernetes.core`, installed with `ansible-galaxy collection install` or bundled in the larger `ansible` package. Windows modules in `ansible.windows` are written in PowerShell, but the contract is the same.

---

## 2. How a Module Decides What to Do

You already know how a module travels over SSH. What makes it useful is what happens once it starts on the node.

![How a module decides, top to bottom. Task arguments such as name=nginx state=present go in. The module reads the current state, asking whether nginx is installed, then asks whether it already matches, both highlighted in yellow. If yes, it does nothing and reports changed false. If no, it makes the change, apt installs nginx. Both paths end in a JSON result sent back, ok or changed, shown in black.](../images/ansible-modules/1796031474447-844671372.png)

*Check first, change only if needed, then report. This is what idempotency means in practice.*

- **Desired state, not steps:** you say `state: present`, not "run apt-get install". The module works out the steps.
- **Idempotent:** running the same task twice leaves the server the same, and the second run reports `ok` instead of `changed`.
- **Honest reporting:** `changed: true` only when something really changed, which is what lets handlers and reviews trust the output.

A `shell` task cannot know whether its command already took effect, so it reports `changed` every time. That is exactly why Samar's runs were full of noise.

---

## 3. Finding and Running Modules

Module documentation is installed with Ansible, so you never need to guess an argument name.

```bash
ansible-doc -l ansible.builtin | grep -E 'apt|cron|lineinfile'
ansible-doc ansible.builtin.cron
ansible-doc -s ansible.builtin.lineinfile
```

*`-l` lists modules, a name shows full docs with examples, and `-s` prints a ready to paste task snippet.*

```plaintext
ansible.builtin.apt                    Manages apt-packages
ansible.builtin.apt_key                Add or remove an apt key
ansible.builtin.apt_repository         Add and remove APT repositories
ansible.builtin.cron                   Manage cron.d and crontab entries
ansible.builtin.lineinfile             Manage lines in text files
```

Any module can also run ad hoc, without a playbook, using `-m` for the module and `-a` for its arguments. `-b` means become root through sudo.

```bash
ansible app -b -m ansible.builtin.apt -a "name=nginx state=present"
```

On an Ubuntu 24.04 node the first run installs nginx and the second run finds nothing to do. Trimmed output; your timestamps will differ:

```plaintext
app01 | CHANGED => {
    "cache_update_time": 1764482410,
    "cache_updated": false,
    "changed": true,
    "stdout": "Reading package lists...\nBuilding dependency tree...\nThe following NEW packages will be installed:\n  nginx nginx-common\n..."
}

app01 | SUCCESS => {
    "cache_update_time": 1764482410,
    "cache_updated": false,
    "changed": false
}
```

---

## 4. Modules You Will Use Every Week

| Module | What it manages | Typical arguments |
|---|---|---|
| ansible.builtin.package / apt / dnf | OS packages | name, state: present, latest or absent |
| ansible.builtin.copy | Static files pushed from the control node | src, dest, owner, mode |
| ansible.builtin.template | Jinja2 templates rendered per host | src, dest, mode, validate |
| ansible.builtin.lineinfile | One line in an existing file | path, regexp, line |
| ansible.builtin.file | Directories, symlinks, permissions | path, state: directory or link, mode |
| ansible.builtin.service / systemd_service | Services | name, state: started or reloaded, enabled |
| ansible.builtin.user | Linux users | name, groups, shell |
| ansible.builtin.cron | Cron entries by name | name, minute, hour, job |
| ansible.builtin.uri | HTTP calls and health checks | url, status_code |
| ansible.builtin.command / shell | Anything with no module | cmd, creates, changed_when |

> **Note**
> 
> The `cron` module tags each entry with a comment like `#Ansible: nightly backup` and finds it by that name next time. That is how it avoids the duplicates that hurt Samar.

---

## 5. Return Values and register

Every module returns JSON. Some keys are common to all modules; others are specific, such as `rc` and `stdout` from `command`, or `backup_file` from `lineinfile`. Save a result with `register` and use it in later tasks.

```yaml
- name: Check disk usage on the portal servers
  hosts: app
  tasks:
    - name: Read root disk usage
      ansible.builtin.command: df -h /
      register: disk
      changed_when: false

    - name: Show it
      ansible.builtin.debug:
        var: disk.stdout_lines

    - name: Fail early if the portal is down
      ansible.builtin.uri:
        url: http://localhost/healthz
        status_code: 200
```

*disk.yml. `changed_when: false` tells Ansible a read only command never changes anything.*

```plaintext
TASK [Show it] *****************************************************************
ok: [app01] => {
    "disk.stdout_lines": [
        "Filesystem      Size  Used Avail Use% Mounted on",
        "/dev/root        29G  8.4G   21G  29% /"
    ]
}
```

| Key | Meaning |
|---|---|
| changed | Whether the module changed anything on the host |
| failed | Whether the task failed; the play stops for that host |
| msg | Human readable message, usually set on failure |
| rc, stdout, stderr | Exit code and output from command, shell and similar modules |
| diff | Before and after content when you run with --diff |

---

## 6. command, shell or a Real Module

Sometimes no module exists, for example a one time database migration script. Ansible gives you two raw tools, and the difference matters.

- **command:** runs a program directly, with no shell. Pipes, `>`, `&&` and `$HOME` do not work. Safer, because a variable cannot inject extra shell commands.
- **shell:** runs through `/bin/sh`, so pipes and redirects work. Use it only when you need them.

![Decision flow for picking a module. Start with something to automate, such as install, edit or restart. First question, highlighted in yellow: does a dedicated module exist, checked with ansible-doc -l. If yes, use the module, which is idempotent and supports check mode, shown in black. If no, second question in yellow: do you need pipes or redirects? If no, use command plus creates or changed_when. If yes, use shell plus changed_when.](../images/ansible-modules/1796031475313-910731145.png)

*Reach for command or shell last, and always tell Ansible when they really changed something.*

```yaml
- name: Run one time setup on the exam portal
  hosts: app
  become: true
  tasks:
    - name: Initialise the question bank once
      ansible.builtin.command:
        cmd: /opt/portal/bin/init-db --seed
        creates: /opt/portal/.db_initialised

    - name: Count active sessions
      ansible.builtin.shell: set -o pipefail && ss -tn state established '( sport = :443 )' | wc -l
      args:
        executable: /bin/bash
      register: sessions
      changed_when: false
```

*`creates` skips the command if that file already exists, which makes it idempotent.*

---

## 7. Check Mode and Diff

Because real modules read the current state first, most of them can tell you what they *would* change without changing it. Run a playbook with `--check --diff` before touching production.

```bash
ansible-playbook -i inventory.yml portal.yml --check --diff --limit app01
```

```plaintext
TASK [Raise open file limit for nginx] *****************************************
--- before: /etc/security/limits.conf (content)
+++ after: /etc/security/limits.conf (content)
@@ -55,3 +55,4 @@
 #@student        -       maxlogins       4
 
 # End of file
+www-data soft nofile 65535

changed: [app01]
```

A `command` or `shell` task without `creates` or `removes` is skipped in check mode, because Ansible cannot predict what it would do. One more reason to prefer real modules.

---

## 8. Samar's Playbook, Rewritten

Samar rewrote the 11 shell tasks as modules over two evenings. The heart of it:

```yaml
- name: Configure exam portal app servers
  hosts: app
  become: true
  tasks:
    - name: Install nginx and rsync
      ansible.builtin.apt:
        name:
          - nginx
          - rsync
        state: present
        update_cache: true
        cache_valid_time: 3600

    - name: Nightly backup at 2 AM
      ansible.builtin.cron:
        name: nightly backup
        minute: "0"
        hour: "2"
        user: root
        job: /opt/scripts/backup.sh

    - name: Raise open file limit for nginx
      ansible.builtin.lineinfile:
        path: /etc/security/limits.conf
        regexp: '^www-data\s+soft\s+nofile'
        line: www-data soft nofile 65535

    - name: Deploy nginx site config
      ansible.builtin.template:
        src: templates/portal.conf.j2
        dest: /etc/nginx/sites-available/portal.conf
        owner: root
        group: root
        mode: "0644"
      notify: Reload nginx

    - name: Ensure nginx is enabled and running
      ansible.builtin.service:
        name: nginx
        state: started
        enabled: true

  handlers:
    - name: Reload nginx
      ansible.builtin.service:
        name: nginx
        state: reloaded
```

*portal.yml. Each task states the end result; the module works out how to get there.*

1. **Clean up first:** removed the 30 duplicate lines from `/etc/crontab` on every server with one careful ad hoc `lineinfile` call using `state=absent`.
2. **Swap shell for modules:** `apt`, `cron`, `lineinfile`, `template` and `service`, all with FQCNs.
3. **Dry run:** `--check --diff` on one server, read every diff.
4. **Roll out:** ran on all 24 servers.
5. **Prove idempotency:** ran it again straight away and expected zero changes.

```plaintext
PLAY RECAP *********************************************************************
app01      : ok=6    changed=0    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
app02      : ok=6    changed=0    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
...
app24      : ok=6    changed=0    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
```

> 💡 **What changed**
> 
> The second run printed changed=0 on all 24 servers. From then on, any changed in the recap meant real drift worth a look. Exactly one backup job ran at 2 AM, and the Sunday mock test opened on time for every student.

---

## 9. Common Myths and Beginner Mistakes

**✅ Pros**

- Reality: Ansible is idempotent only when its modules are; shell tasks are not.
- Reality: ansible-doc on your own machine has the exact arguments and examples.
- Reality: FQCNs like ansible.builtin.copy avoid clashes with collection modules.
- Reality: command and shell are fine for rare jobs when guarded with creates or changed_when.

**❌ Cons**

- Myth: anything written in a playbook is automatically idempotent.
- Myth: you need to search blogs to find module arguments.
- Myth: short names like copy are always the same module.
- Myth: shell and command must never be used at all.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| echo >> to edit a config file | Duplicate lines pile up on every run | Use lineinfile, blockinfile or template |
| shell for apt-get install | Always reports changed, no check mode | Use apt, dnf or package |
| Read only command without changed_when | Recap shows fake changes | Add changed_when: false |
| Short module names everywhere | A collection module can shadow the builtin | Write the FQCN |
| shell with untrusted variables | Shell injection through a crafted value | Use command, or quote with the quote filter |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is an Ansible module? | Small program run on the node, args in, JSON out, checks state first |
| What makes a module idempotent? | Reads current state, changes only on difference, honest changed flag |
| command vs shell? | command has no shell features and is safer; shell allows pipes and redirects |
| How do you make a command task idempotent? | creates or removes, changed_when, or replace with a real module |
| What is an FQCN and why use it? | namespace.collection.module, avoids name clashes, checked by the ansible-lint fqcn rule |

#### A weak answer and a strong one

> Modules are the commands Ansible runs, like apt or copy. You can also use shell for anything.

> A module is a small program, usually Python, that Ansible ships to the node with the task's arguments. It reads the current state, changes only what differs and returns JSON with changed and other keys I can register. I prefer real modules over shell because they are idempotent and support check mode. I once replaced an echo into crontab with the cron module after it had created 30 duplicate backup jobs.

The strong answer explains how a module behaves, why that matters, and backs it with a real fix.

---

## 11. Try This Today

All you need is one Linux VM, WSL or a free tier Ubuntu instance.

- **Break it first:** write a task with `shell: echo 'hello' >> /tmp/demo.txt`, run it three times and count the lines.
- **Fix it:** replace it with `ansible.builtin.lineinfile` on the same path and run it three times again.
- **Read docs:** run `ansible-doc -s ansible.builtin.cron` and add a named cron entry.
- **Dry run:** change the line text and run with `--check --diff` to see the diff without applying it.
- **Check the recap:** the last run should show `changed=0`.

---

## 12. Key Takeaways

- Every task calls one module, a small program that takes arguments and returns JSON.
- Good modules read the current state first, so they are idempotent and support check mode.
- Use FQCNs such as ansible.builtin.apt and read arguments with ansible-doc.
- register saves a module's JSON result; changed, failed, msg, rc and stdout are the keys you will use most.
- command and shell are a last resort; guard them with creates, removes or changed_when.
- Next up is **Plugins**, which covers the code that runs on the control node, such as connection, inventory, lookup, filter and callback plugins, and how it differs from modules.
