# Tasks

*Ansible › Playbooks*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-tasks

Aarav joined a grocery delivery startup in Pune as its second DevOps engineer. The app ran on 18 Ubuntu servers, and every server was set up by one Ansible playbook, `setup.yml`, written by someone who had since left. It had 34 tasks. Twenty nine of them were unnamed `shell:` lines. Every run reported `changed=31` on every host, even when nothing had changed, so nobody trusted the output any more.

One Tuesday evening a release run failed on 4 servers with a single line: `TASK [shell]` followed by `fatal`. Eleven tasks in the file were called `shell`, so the name told Aarav nothing. It took 50 minutes of scrolling to find the broken one. While digging, Aarav also noticed that `/etc/hosts` on the older servers had 63 copies of the same `redis.internal` line, because a task appended it on every run. The playbook did not need more tasks. It needed better ones.

![Map of this topic. A black header node says Tasks and points to six parts. What a task is, one module call. Modules over shell, safe to run twice. Anatomy of a task, name, module and keywords. Reading results, ok, changed and failed. How tasks run, one task across all hosts. And interview questions, what they really ask.](../images/ansible-tasks/1796032188070-400995318.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Task Is

> 💡 **In one line**
> 
> A task is a single step in a play that calls exactly one Ansible module with its arguments, plus optional keywords such as become, when, register and notify that control how and when that step runs.

A playbook is a list of plays, and each play holds an ordered list of tasks. Plays decide *which hosts*. Tasks decide *what happens* on them.

The important word is **module**. A task does not describe how to do something. It names a module such as `ansible.builtin.apt` and describes the result you want, for example `state: present`. The module then works out whether anything needs to change.

---

## 2. Anatomy of a Task

Here is one task from Aarav's rewritten playbook, with every common part filled in.

```yaml
- name: Install nginx from the Ubuntu archive
  ansible.builtin.apt:
    name: nginx
    state: present
    update_cache: true
    cache_valid_time: 3600
  become: true
  when: ansible_facts['os_family'] == "Debian"
  register: nginx_install
  notify: Restart nginx
  tags: [web, packages]
```

*One task: a name, one module with its arguments, and task keywords at the same level as the module.*

- **name:** the label printed in the output as `TASK [Install nginx from the Ubuntu archive]`. It is what you search for when a run fails.
- **Module and arguments:** `ansible.builtin.apt` is the fully qualified collection name (FQCN). The indented lines under it are the module's own arguments.
- **Task keywords:** `become`, `when`, `register`, `notify` and `tags` sit at the same indent as the module. They belong to Ansible, not to the module.

| Keyword | What it does | Example |
|---|---|---|
| become | Run this task with sudo | become: true |
| when | Run only if a condition is true | when: ansible_facts['os_family'] == "Debian" |
| register | Save the module result in a variable | register: nginx_install |
| notify | Trigger a handler if the task changed something | notify: Restart nginx |
| tags | Let you run or skip a subset of tasks | tags: [web, packages] |
| loop | Repeat the task for each item in a list | loop: "{{ users }}" |
| changed_when | Decide yourself when to report changed | changed_when: false |
| ignore_errors | Keep going on this host if the task fails | ignore_errors: true |
| no_log | Hide the task result from the output | no_log: true |

> **Note**
> 
> A task holds exactly one module. If you put two modules under one dash, Ansible stops with a conflicting action statements error. Two things to do means two tasks.

---

## 3. How Ansible Runs Tasks

Many beginners picture Ansible finishing every task on server 1 and then moving to server 2. With the default **linear** strategy, it works the other way round. Ansible takes task 1 and runs it on all targeted hosts, 5 at a time by default (the `forks` setting). Only when every host has finished task 1 does it start task 2.

![How the linear strategy runs tasks, in two rows. Top row: task 1 starts, install nginx. It runs on 18 hosts, 5 at a time because of forks, highlighted in yellow. Ansible waits for all 18 before the next task. Bottom row: app-07 failed, so it is dropped from the play, highlighted in yellow. Task 2 runs on the other 17 hosts. The black PLAY RECAP node shows counts per host.](../images/ansible-tasks/1796032189096-760537912.png)

*Tasks run in order, but each task runs across many hosts in parallel.*

If a task fails on one host, that host is removed from the rest of the play. The other hosts carry on. At the end, the **PLAY RECAP** shows what happened on each host. You can raise the parallelism with `-f 20` on the command line or `forks = 20` under `[defaults]` in `ansible.cfg`.

Inside one host, a task goes through the same steps every time: Ansible renders the arguments, ships the module to the host over SSH, runs it with Python, and reads back a JSON result.

![What one task does on one host, top to bottom. The task in the playbook has a module plus arguments. The module is sent over SSH and runs with Python. The yellow decision node asks whether the host is already right, as the module compares the state. If yes, the result is ok and nothing is touched. If no, the result is changed and the module makes the change, shown in black. On an error the result is failed and the host leaves the play, shown in grey.](../images/ansible-tasks/1796032189777-769755408.png)

*The module, not you, decides whether a change is needed.*

---

## 4. Modules Over Shell Commands

This is the heart of Aarav's problem. Three tasks from the old playbook looked like this:

```yaml
- shell: apt-get install -y nginx
- shell: echo "10.0.2.15 redis.internal" >> /etc/hosts
- shell: systemctl restart nginx
```

*Old setup.yml: no names, no modules, and every line reports changed on every run.*

Ansible cannot look inside a shell command, so it reports *changed* every time. The `echo >>` line is worse: it adds a new line on every run, which is how the servers collected 63 copies. Here is the same work written as proper tasks:

```yaml
- name: Install nginx
  ansible.builtin.apt:
    name: nginx
    state: present

- name: Point redis.internal at the cache server
  ansible.builtin.lineinfile:
    path: /etc/hosts
    regexp: '\sredis\.internal$'
    line: "10.0.2.15 redis.internal"

- name: Make sure nginx is running and enabled
  ansible.builtin.systemd_service:
    name: nginx
    state: started
    enabled: true
```

*Each task describes a final state. Run it twice and the second run changes nothing.*

Sometimes no module exists for what you need, such as a one time database migration script. Then use `ansible.builtin.command`, and tell Ansible how to stay idempotent:

```yaml
- name: Initialise the app database once
  ansible.builtin.command:
    cmd: /opt/fresh/bin/migrate --init
    creates: /opt/fresh/.db_initialised
  become: true
  become_user: fresh

- name: Read the current app version
  ansible.builtin.command: /opt/fresh/bin/fresh --version
  register: app_version
  changed_when: false
```

*creates skips the command if the file already exists. changed_when: false marks a read only command as ok.*

|  | Proper module | command | shell |
|---|---|---|---|
| Idempotent by default | Yes, checks state first | No, use creates or changed_when | No, use creates or changed_when |
| Pipes, redirects, && | Not needed | Not supported | Supported, runs through /bin/sh |
| Works with --check | Usually yes | Skipped unless creates or removes is set | Skipped unless creates or removes is set |
| Risk of shell injection | None | Low, no shell involved | Higher if variables hold user input |
| When to use | Always, when one exists | A program with no module | Only when you truly need shell features |

---

## 5. Reading Task Results

Every task prints one line per host with a status. Here is part of a run of the rewritten playbook on the 18 servers, trimmed to four hosts. The format comes from ansible-core 2.x; your host names will differ.

```plaintext
TASK [Install nginx] ***********************************************************
ok: [app-01]
ok: [app-02]
changed: [app-03]
fatal: [app-07]: FAILED! => {"changed": false, "msg": "Failed to lock apt for exclusive operation: Failed to lock directory /var/lib/apt/lists/: E:Could not get lock /var/lib/apt/lists/lock"}

PLAY RECAP *********************************************************************
app-01                     : ok=12   changed=0    unreachable=0    failed=0    skipped=1    rescued=0    ignored=0
app-02                     : ok=12   changed=0    unreachable=0    failed=0    skipped=1    rescued=0    ignored=0
app-03                     : ok=12   changed=3    unreachable=0    failed=0    skipped=1    rescued=0    ignored=0
app-07                     : ok=2    changed=0    unreachable=0    failed=1    skipped=0    rescued=0    ignored=0
```

| Status | Meaning | What to do |
|---|---|---|
| ok | Host was already right, nothing changed | Nothing. This is the goal on a repeat run |
| changed | The module changed something | Expected on the first run, suspicious on every run |
| skipped | A when condition was false | Check the condition if you expected it to run |
| failed | The module returned an error | Read msg; the host stops here |
| unreachable | SSH could not connect at all | Check network, key and user, not the task |
| rescued / ignored | Error handled by rescue or ignore_errors | Make sure that was intended |

Here the message is clear: unattended upgrades held the apt lock on `app-07`. Because the task had a real name, Aarav knew exactly which step and which host in under a minute.

---

## 6. Controlling Which Tasks Run

Good task names also unlock handy flags of `ansible-playbook`.

```bash
ansible-playbook -i inventory.ini setup.yml --list-tasks
ansible-playbook -i inventory.ini setup.yml --start-at-task "Point redis.internal at the cache server"
ansible-playbook -i inventory.ini setup.yml --step
ansible-playbook -i inventory.ini setup.yml --tags packages
ansible-playbook -i inventory.ini setup.yml --check --diff --limit app-07
```

*List tasks, start from a named task, confirm each task, run only tagged tasks, and dry run on one host.*

The first command does not touch any server. On the rewritten playbook it prints this:

```plaintext
playbook: setup.yml

  play #1 (app): Configure app servers	TAGS: []
    tasks:
      Install nginx	TAGS: [packages, web]
      Point redis.internal at the cache server	TAGS: [network]
      Make sure nginx is running and enabled	TAGS: [web]
      Initialise the app database once	TAGS: [app]
      Read the current app version	TAGS: [app]
```

- **--start-at-task:** skips every task before the named one. It matches by name, so unnamed tasks are hard to target.
- **--step:** asks `Perform task: TASK: Install nginx (N)o/(y)es/(c)ontinue:` before each task.
- **--tags and --skip-tags:** run or skip tasks by tag.
- **--check --diff:** a dry run that shows what would change, with file diffs, without changing anything.

---

## 7. Aarav's Playbook, Fixed

Aarav spent two days rewriting `setup.yml`. The steps work for any inherited playbook.

1. **Read before touching:** run `--list-tasks` and `--step` on one staging server to see what each line really does.
2. **Name every task:** a short sentence that says the result, such as *Make sure nginx is running and enabled*.
3. **Swap shell for modules:** `apt`, `lineinfile`, `systemd_service`, `file` and `copy` replaced 24 of the 29 shell lines.
4. **Guard the rest:** the 5 commands that stayed got `creates` or `changed_when`.
5. **Use FQCN everywhere:** `ansible.builtin.copy`, not `copy`, so there is no doubt which module runs.
6. **Prove idempotence:** run the playbook twice on staging. The second run must show `changed=0` on every host.

The `lineinfile` task with a `regexp` also cleaned up the hosts file: it replaces the last matching line, and Aarav removed the 62 extra copies once with a one off task. The next release went out on all 18 servers in 6 minutes, and the recap showed `changed=0` everywhere except the new app version.

> 💡 **What changed**
> 
> Aarav did not add any clever tooling. The tasks simply started describing results instead of commands, and each one got a name a tired engineer can read at 9 PM. The output became trustworthy again, because changed finally meant something changed.

---

## 8. Common Myths

**✅ Pros**

- Reality: a task calls a module, and the module checks the current state before acting.
- Reality: tasks run in order, but each task runs on many hosts in parallel, 5 by default.
- Reality: changed on every single run is a sign the task is not idempotent.
- Reality: task names cost seconds to write and save many minutes in every failed run.

**❌ Cons**

- Myth: a task is just a shell command wrapped in YAML.
- Myth: Ansible finishes all tasks on one server before moving to the next.
- Myth: a high changed count means the run did a lot of useful work.
- Myth: names are optional, so they do not really matter.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Leaving tasks unnamed | Output shows TASK [shell] and you cannot find the failing step | Give every task a name that states the result |
| Using shell for everything | Always changed, no check mode, duplicates on rerun | Use the module that exists for the job |
| Appending with echo >> | A new copy of the line on every run | Use lineinfile or blockinfile |
| Chaining steps with && in one task | A failure in the middle is hard to locate | Split it into separate tasks |
| ignore_errors on every task | Real failures pass silently | Use it rarely, or use block and rescue |
| Short module names like copy | Ambiguous if a collection has the same name | Write the FQCN, ansible.builtin.copy |

---

## 10. Interview Questions on This Topic

Tasks come up early in any Ansible round.

| Question | What a strong answer includes |
|---|---|
| What is a task? | One module call with arguments, plus keywords like when, register, notify |
| In what order do tasks run on many hosts? | Linear strategy: each task on all hosts, forks at a time, then the next task |
| What happens when a task fails on one host? | That host leaves the play, others continue, recap shows failed=1 |
| command vs shell? | shell runs through /bin/sh for pipes and redirects; command does not and is safer |
| How do you make a command task idempotent? | creates or removes, changed_when, or replace it with a module |

#### A weak answer and a strong one

> A task is a command that Ansible runs on the server. I usually use shell because it can do anything.

> A task is one step in a play that calls a single module, like apt or lineinfile, with the state I want. The module checks the host and only changes what is different, so a second run should show changed=0. I use command or shell only when no module exists, and then I add creates or changed_when. I once replaced 24 shell tasks with modules and the release run became clean and readable.

The strong answer explains idempotence, shows judgement about shell and ends with a real result.

---

## 11. Try This Today

You need one Linux machine. A free Multipass VM on a Mac, WSL on Windows, or a free tier Ubuntu instance all work. On Ubuntu, install Ansible with `sudo apt install -y ansible` and target the machine itself.

- **Write:** a play with `hosts: localhost`, `connection: local` and `become: true`, and three named tasks: install `tree` with `ansible.builtin.apt`, add a line to `/tmp/hosts-test` with `lineinfile` and `create: true`, and run `uptime` with `changed_when: false`.
- **Run it twice:** and compare the PLAY RECAP. The second run should show `changed=0`.
- **Break it on purpose:** swap the lineinfile task for `shell: echo test >> /tmp/hosts-test`, run three times, and count the lines with `wc -l /tmp/hosts-test`.
- **Explore:** run with `--list-tasks`, then with `--step`, and answer the prompts.

---

## 12. Key Takeaways

- A task is one module call with arguments, plus keywords like become, when, register, notify and tags.
- With the default linear strategy, each task runs on all hosts, 5 at a time, before the next task starts.
- A failed task removes that host from the rest of the play; the recap shows the result per host.
- Prefer real modules over command and shell, and guard any command with creates or changed_when.
- Name every task and use FQCNs; it makes output, --start-at-task and debugging far easier.
- Next up is **Hosts**, which shows how the hosts line of a play picks exactly the servers your tasks will touch.
