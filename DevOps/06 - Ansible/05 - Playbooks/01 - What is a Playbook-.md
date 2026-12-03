# What is a Playbook?

*Ansible › Playbooks*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-what-is-a-playbook

Vanya was the only DevOps engineer at a logistics startup in Pune that tracked about 60,000 parcels a day for small online sellers. The tracking app ran on 12 Ubuntu servers, and every one of them had been set up by hand from a Confluence page called *New server steps*. The page had 19 steps. Some were commands, some were screenshots, and two said things like "ask Rohit about this". Setting up one server took Vanya about two and a half hours.

In October, the week before the Diwali sale, the business asked for four more servers. Vanya worked till midnight and brought them up. Two days later delivery partners in Nagpur started complaining that the one time codes in the app kept failing. About 1,800 deliveries were stuck for the evening. The cause was step 11: install and start `chrony` for time sync. Vanya had skipped it on one server, its clock had drifted by four minutes, and time based codes from that server were rejected. Vanya already knew Ansible ad hoc commands. What was missing was a way to write all 19 steps down once and have a machine run them the same way every time. That is a playbook.

![Map of this topic. A black header node says What is a Playbook and points to six parts. The idea, a runbook Ansible can run. Running it, the ansible-playbook command and its flags. Ad hoc versus playbook, one command versus a file. Idempotent reruns, changed equals zero the second time. Anatomy, covering plays, tasks and modules. And interview questions, what they really ask.](../images/ansible-what-is-a-playbook/1796031544732-267469613.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Playbook Is

> 💡 **In one line**
> 
> A playbook is a YAML file that lists, in order, which hosts to target and which tasks to run on them, so Ansible can bring every server to the same desired state every time you run it.

Think of a playbook as a runbook written for a machine instead of a person. A runbook says "install nginx, create a user, copy the config, start the service". A playbook says the same thing in YAML, and the `ansible-playbook` command reads it and carries it out over SSH on as many servers as you list.

A playbook holds one or more **plays**. Each play picks a group of hosts and a list of **tasks**. Each task calls one **module**, such as `ansible.builtin.apt` or `ansible.builtin.service`. You will study plays and tasks in their own topics later in this module. For now, hold on to the shape: playbook, then plays, then tasks, then modules.

---

## 2. Ad Hoc Commands vs Playbooks

In the previous module you ran single modules with the `ansible` command, like `ansible tracking -m ansible.builtin.ping`. Those are ad hoc commands. They are great for a quick question. They are a poor fit for a 19 step procedure.

|  | Ad hoc command | Playbook |
|---|---|---|
| Command | ansible | ansible-playbook |
| How many steps | One module per command | Any number of tasks, in order |
| Where it lives | Your shell history | A YAML file in Git |
| Reviewable | No, it is gone after you press Enter | Yes, through pull requests |
| Good for | Uptime check, restart one service, quick fact | Server setup, deployments, patching |
| Variables, handlers, loops | Very limited | Fully supported |
| Dry run | --check on one module | --check and --diff on the whole procedure |

A simple rule: ad hoc for questions, playbooks for changes you may repeat.

---

## 3. Anatomy of a Playbook

Here is the first playbook Vanya wrote. It covers four of the 19 steps, including the one that caused the Diwali outage. Save it as `site.yml`.

```yaml
---
- name: Prepare tracking app servers
  hosts: tracking
  become: true

  tasks:
    - name: Install base packages
      ansible.builtin.apt:
        name:
          - nginx
          - chrony
          - unzip
        state: present
        update_cache: true
        cache_valid_time: 3600

    - name: Create the app user
      ansible.builtin.user:
        name: tracker
        shell: /usr/sbin/nologin
        system: true

    - name: Copy the nginx site config
      ansible.builtin.copy:
        src: files/tracking.conf
        dest: /etc/nginx/conf.d/tracking.conf
        owner: root
        group: root
        mode: "0644"

    - name: Make sure nginx is running and starts on boot
      ansible.builtin.service:
        name: nginx
        state: started
        enabled: true
```

*site.yml: one play with four tasks. Every task names a module by its full name.*

- **`---`:** marks the start of a YAML document. Optional, but almost every team writes it.
- **`- name: Prepare tracking app servers`:** the dash starts the first play in the list. The name appears in the output, so make it readable.
- **`hosts: tracking`:** which inventory group or host pattern this play targets.
- **`become: true`:** run tasks with sudo, because installing packages needs root.
- **`tasks:`:** the ordered list of steps. Each one has a `name` and exactly one module.
- **`cache_valid_time: 3600`:** skip `apt update` if the cache is younger than an hour, which keeps reruns fast.
- **`mode: "0644"`:** file permissions, quoted so YAML keeps the leading zero as part of a string.

And the inventory it runs against:

```plaintext
[tracking]
track-app-01 ansible_host=10.20.1.11
track-app-02 ansible_host=10.20.1.12
track-app-03 ansible_host=10.20.1.13

[tracking:vars]
ansible_user=ubuntu
```

*inventory.ini: three servers in one group, all logging in as ubuntu.*

![Structure of a playbook from top to bottom. A black node, the playbook file site.yml, which is a YAML list, points to a yellow play node with hosts tracking and become true. The play points to three white task nodes: task 1 install base packages, task 2 create the app user, task 3 start nginx. Each task points to a yellow module node: ansible.builtin.apt, ansible.builtin.user and ansible.builtin.service.](../images/ansible-what-is-a-playbook/1796031551256-944458666.png)

*A playbook holds plays, a play holds tasks, and every task calls exactly one module.*

---

## 4. Running a Playbook

Before touching servers, check the file and see what Ansible plans to do. These three commands change nothing.

```bash
ansible-playbook -i inventory.ini site.yml --syntax-check
ansible-playbook -i inventory.ini site.yml --list-hosts
ansible-playbook -i inventory.ini site.yml --list-tasks
```

With ansible-core 2.21 and the files above, `--list-tasks` prints this:

```plaintext
playbook: site.yml

  play #1 (tracking): Prepare tracking app servers	TAGS: []
    tasks:
      Install base packages	TAGS: []
      Create the app user	TAGS: []
      Copy the nginx site config	TAGS: []
      Make sure nginx is running and starts on boot	TAGS: []
```

Now a dry run, then the real run on one server first, then on all of them.

```bash
ansible-playbook -i inventory.ini site.yml --check --diff
ansible-playbook -i inventory.ini site.yml --limit track-app-01
ansible-playbook -i inventory.ini site.yml
```

| Flag | What it does | When to use it |
|---|---|---|
| -i inventory.ini | Picks the inventory file | Every run, unless ansible.cfg sets it |
| --syntax-check | Parses the playbook without connecting | Before every commit, and in CI |
| --check | Dry run: reports what would change | Before running on production |
| --diff | Shows line by line file changes | With --check, to review config edits |
| --limit track-app-01 | Runs only on matching hosts | Testing on one server, canary runs |
| --list-tasks / --list-hosts | Shows the plan without running it | Reviewing someone else's playbook |
| -v, -vv, -vvv | More detail in the output | Debugging a failing task |
| -f 20 | Runs on 20 hosts at once (default 5) | Large fleets |

Here is the first full run on Vanya's three servers. The output format comes from ansible-playbook on a fresh Ubuntu 24.04 group; your host names and counts will differ.

```plaintext
PLAY [Prepare tracking app servers] ********************************************

TASK [Gathering Facts] *********************************************************
ok: [track-app-02]
ok: [track-app-01]
ok: [track-app-03]

TASK [Install base packages] ***************************************************
changed: [track-app-01]
changed: [track-app-03]
changed: [track-app-02]

TASK [Create the app user] *****************************************************
changed: [track-app-02]
changed: [track-app-01]
changed: [track-app-03]

TASK [Copy the nginx site config] **********************************************
changed: [track-app-01]
changed: [track-app-02]
changed: [track-app-03]

TASK [Make sure nginx is running and starts on boot] ***************************
ok: [track-app-01]
ok: [track-app-02]
ok: [track-app-03]

PLAY RECAP *********************************************************************
track-app-01               : ok=5    changed=3    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
track-app-02               : ok=5    changed=3    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
track-app-03               : ok=5    changed=3    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
```

The last task says `ok`, not `changed`, because the Ubuntu nginx package starts and enables the service on install, so it was already in the desired state. `ok=5` counts every task that succeeded, including the changed ones and the automatic *Gathering Facts* step. One honest gap: nginx does not reload the new config file on its own yet. Handlers, later in this module, fix exactly that.

---

## 5. What Happens When You Run It

Knowing the order of events helps you read output and debug failures.

![Execution flow in two rows. Top row: parse the YAML and stop on syntax errors, then match hosts from the inventory, then gather facts such as OS, IPs and memory, highlighted in yellow. Bottom row: run task 1 on all hosts, five at a time by default, highlighted in yellow, then task 2 and task 3 where failed hosts drop out, and finally the PLAY RECAP with ok, changed and failed counts, shown in black.](../images/ansible-what-is-a-playbook/1796031552276-727860338.png)

*Ansible finishes one task on every host before it starts the next task.*

1. **Parse:** ansible-playbook reads the YAML. A bad indent stops everything here, before any SSH connection.
2. **Match hosts:** the `hosts:` pattern is matched against the inventory.
3. **Gather facts:** the `setup` module collects details like OS version and IP addresses from each host.
4. **Run tasks in order:** with the default *linear* strategy, task 1 runs on every host, then task 2, and so on. Ansible works on 5 hosts at a time unless you raise `forks`.
5. **Drop failed hosts:** if a task fails on one host, that host is skipped for the rest of the play. The others carry on.
6. **Recap:** the PLAY RECAP shows the totals per host, and the command exits non zero if any host failed or was unreachable.

> **Note**
> 
> Because a failed host drops out but the others continue, always read the PLAY RECAP. A green screen for 11 servers can hide `failed=1` on the twelfth.

---

## 6. Run It Again: Idempotency

The real test of a good playbook is the second run. Modules check the current state before acting, so if nothing has drifted, nothing changes.

```bash
ansible-playbook -i inventory.ini site.yml
```

```plaintext
PLAY RECAP *********************************************************************
track-app-01               : ok=5    changed=0    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
track-app-02               : ok=5    changed=0    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
track-app-03               : ok=5    changed=0    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
```

`changed=0` everywhere means the servers already match the playbook. If someone stops chrony on one server by hand, the next run shows `changed=1` on just that host and fixes it. That is how a playbook turns into a drift detector, not just an installer.

> 💡 **Why this matters**
> 
> A shell script that runs `apt install` and `echo >> file` keeps doing work on every run. A playbook built from proper modules describes the end state, so running it 50 times is as safe as running it once.

---

## 7. Vanya's Runbook, Rebuilt as a Playbook

After the Diwali incident Vanya spent two days turning the Confluence page into code. The steps were simple.

1. **List every step** from the old page, and find the two "ask Rohit" steps by actually asking Rohit.
2. **Map each step to a module:** apt for packages, user for accounts, copy and template for configs, service for daemons.
3. **Write one play** for the `tracking` group and give every task a clear name.
4. **Check it:** `--syntax-check`, then `--check --diff` against an existing server to see what it would change.
5. **Run on one new server** with `--limit`, then on the rest.
6. **Commit it to Git** and delete the Confluence page, so there is one source of truth.

When the business asked for three more servers in December, Vanya added them to the inventory and ran one command. All three were ready in about 7 minutes instead of 7 and a half hours, and chrony was running on every one of them because the playbook cannot forget step 11.

---

## 8. Common Myths

**✅ Pros**

- Reality: a playbook is plain YAML, and you can read one on your first day.
- Reality: one playbook can manage 3 servers or 3,000 with the same file.
- Reality: built from modules, a playbook is safe to rerun and reports only real changes.
- Reality: playbooks also deploy apps, patch servers, rotate certificates and call cloud APIs.

**❌ Cons**

- Myth: playbooks are a programming language you must learn first.
- Myth: playbooks only pay off when you have hundreds of servers.
- Myth: a playbook is just a shell script with extra steps.
- Myth: playbooks are only for the first setup of a server.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Wrapping everything in shell: | Every run says changed, and reruns can duplicate work | Use a real module such as apt, user or copy |
| Running straight on all production hosts | One bad task breaks every server at once | Use --check --diff, then --limit on one host |
| Tasks without a name | Output shows only module names, hard to follow | Give every task a short, clear name |
| Short module names like apt: | Can clash with a module of the same name in another collection | Use the full name, ansible.builtin.apt |
| Ignoring the PLAY RECAP | A failed or unreachable host goes unnoticed | Read the recap and check the exit code |
| Keeping the playbook only on a laptop | No review, no history, lost with the laptop | Commit it to Git and review changes |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is an Ansible playbook? | A YAML file of plays, each mapping hosts to ordered tasks that call modules |
| Ad hoc command vs playbook? | ansible for one off checks, ansible-playbook for repeatable, reviewed changes |
| How do you test a playbook safely? | --syntax-check, --check --diff, then --limit on one host |
| What does PLAY RECAP tell you? | Per host ok, changed, unreachable, failed, skipped, rescued, ignored |
| What happens if a task fails on one host? | That host stops for the rest of the play; others continue with the linear strategy |
| What is idempotency here? | A rerun with no drift shows changed=0 because modules check state first |

#### A weak answer and a strong one

> A playbook is a file where you write Ansible commands and run them on servers.

> A playbook is a YAML file with one or more plays. Each play targets an inventory group and runs ordered tasks, and each task calls a module like ansible.builtin.apt. Because modules check state first, reruns are idempotent. I test with --syntax-check and --check --diff, roll out with --limit on one host, and read the PLAY RECAP. At my last job we replaced a 19 step setup document with one playbook, and new servers went from hours to minutes.

The strong answer explains the structure, says why reruns are safe, shows a real testing habit and ends with a result the interviewer can ask about.

---

## 11. Try This Today

You need nothing but a laptop. This takes about 20 minutes and is completely free.

- **Set up:** install Ansible with `pipx install --include-deps ansible` on macOS or Linux, or inside WSL on Windows.
- **Get a target:** start an Ubuntu VM with `multipass launch --name lab`, or use a free tier Ubuntu instance on AWS. Put it in an inventory group called `tracking`.
- **Write site.yml:** copy the playbook from section 3 and create `files/tracking.conf` with a simple nginx server block.
- **Plan:** run `--syntax-check`, `--list-tasks` and `--check --diff`.
- **Apply twice:** run it for real, note the changed count, then run it again and confirm `changed=0`.
- **Break it:** SSH in, run `sudo systemctl stop nginx`, rerun the playbook and watch it fix only that.

---

## 12. Key Takeaways

- A playbook is a YAML file of plays; each play maps hosts to ordered tasks, and each task calls one module.
- Use ad hoc commands for quick questions and playbooks for any change you may repeat.
- Test with --syntax-check, --list-tasks and --check --diff, then roll out with --limit on one host.
- Ansible runs each task on all hosts before the next task, 5 hosts at a time by default.
- A second run with changed=0 proves the playbook is idempotent; always read the PLAY RECAP.
- Next up is **YAML Syntax**, which covers the indentation, lists, mappings and quoting rules that make or break every playbook.
