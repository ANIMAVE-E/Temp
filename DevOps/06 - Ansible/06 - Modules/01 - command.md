# command

*Ansible › Modules*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-command

Harsh looked after infrastructure at a logistics company in Gurugram that tracked trucks for about 900 warehouse clients. Sixty Ubuntu servers ran the tracking API, and an AWX schedule ran the baseline playbook every 30 minutes to keep them in shape. One task in that playbook installed the monitoring agent: `ansible.builtin.command: /opt/monitor/install.sh --site ggn-prod`. It had worked fine in testing, so nobody looked at it again.

Three weeks later the on call engineers were exhausted. The installer stopped the agent, reinstalled it and started it again on every run. That was 48 runs a day on 60 servers, and each restart left about 40 seconds without metrics, which tripped the "host not reporting" alert. The team got over 300 false alerts a week. Worse, every run ended with **changed=60**, so when someone hand edited an nginx config on 4 servers, the drift was invisible in the recap. Harsh realised the problem was not the agent. It was not understanding how the `command` module decides what to do and what to report.

![Map of this topic. At the top is a black header node, command, pointing to a dashed box with six parts. No shell in between, where pipes and the greater than sign do nothing, highlighted in yellow. Ad hoc runs, such as ansible app -a uptime. cmd, argv and chdir, the options that matter. creates and changed_when, for an honest ok or changed, highlighted in yellow. register the result, with rc, stdout and delta. And Harsh's 30 minute runs, 60 servers and false alerts, in grey.](../images/ansible-command/1796032188287-42259741.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the command Module Actually Is

> 💡 **In one line**
> 
> `ansible.builtin.command` runs one program with its arguments on each managed host, directly and without a shell, and returns the exit code, standard output and standard error so you can use them in later tasks.

Most Ansible modules describe an end state: this package installed, this service running, this file with this content. `command` is different. It describes an *action*. Ansible has no idea what your program does, so it cannot know whether running it changed anything. That single fact explains almost every surprise people hit with this module.

It ships with ansible-core, so it is available on every control node. It is also the default module for ad hoc commands, which is why `ansible all -a "uptime"` works without naming any module. For Windows hosts the equivalent is `ansible.windows.win_command`.

---

## 2. How command Runs on the Host

When the task reaches a host, Ansible copies the module over SSH and runs it with the host's Python. The module splits your string into words the way a shell would split quoted text, then starts the program directly. No `/bin/sh` is involved at any point.

![How the command module runs, top to bottom. A black node: the task on the control node, cmd df -h /. Next, the module runs on the host with the host's Python. Then a yellow node: the string is split into words, df, -h and /. Then another yellow node: the program is started directly with no /bin/sh in between. Then a decision: exit code 0? If yes, the task reports changed with rc, stdout and stderr. If no, a black node: the task fails with a non-zero return code.](../images/ansible-command/1796032189238-346843917.png)

*No shell means no shell features. It also means no shell injection.*

Because there is no shell, anything that only a shell understands is passed to your program as a plain word. This table is worth memorising.

| You write | A shell would | command actually does |
|---|---|---|
| `cat app.log \| grep ERROR` | Pipe output into grep | Runs cat with arguments `\|`, `grep` and `ERROR`, which fails |
| `echo x >> /etc/sysctl.conf` | Append x to the file | Prints `x >> /etc/sysctl.conf` and touches no file |
| `ls /var/log/*.gz` | Expand the glob into file names | Looks for a file literally named `*.gz` |
| `systemctl stop a; systemctl start a` | Run two commands | Passes `a;` as a unit name and fails |
| `ls $HOME` | Expand the variable | Also expands it, through Python, since ansible-core 2.16 |

That last row trips up people who learned from older blog posts. The `expand_argument_vars` option, added in 2.16 and on by default, expands variables like `$HOME`. If a variable does not exist, it stays as literal text instead of disappearing the way it would in bash. Set it to `false` when you need a literal dollar sign.

---

## 3. Ad Hoc Runs: The Quickest Way to Ask Every Server

Before writing a playbook, Harsh used ad hoc commands to see what was going on across the fleet. Since `command` is the default module, `-a` is all you need.

```bash
ansible app -a "uptime"
ansible app -m ansible.builtin.command -a "df -h /" --limit app-01
ansible app -a "systemctl is-active monitor-agent" -f 20
```

*The first two lines do the same kind of thing. `-f 20` runs 20 hosts in parallel instead of the default 5.*

Here is part of the first command's output against Harsh's inventory; your hosts and numbers will differ.

```plaintext
app-01 | CHANGED | rc=0 >>
 10:42:17 up 12 days,  3:05,  0 users,  load average: 0.21, 0.18, 0.12
app-02 | CHANGED | rc=0 >>
 10:42:17 up 12 days,  3:04,  0 users,  load average: 0.35, 0.29, 0.20
app-03 | CHANGED | rc=0 >>
 10:42:18 up 3 days,  22:41,  0 users,  load average: 1.84, 1.62, 1.40
```

Notice **CHANGED** on a read only command like `uptime`. The module ran a program, so it assumes something changed. In ad hoc use that is harmless. In a playbook that runs every 30 minutes, it is exactly what buried Harsh's real drift.

Here is the redirect trap from the table, run for real:

```bash
ansible app -a 'echo "vm.max_map_count=262144" >> /etc/sysctl.conf' --limit app-01
```

```plaintext
app-01 | CHANGED | rc=0 >>
vm.max_map_count=262144 >> /etc/sysctl.conf
```

It says CHANGED and exits with 0, yet `/etc/sysctl.conf` is untouched. echo simply printed its four arguments. For kernel settings use `ansible.posix.sysctl`, and for lines in files use `lineinfile`.

---

## 4. command in a Playbook: cmd, argv, chdir and stdin

In playbooks, prefer the structured form with `cmd` or `argv` over the old one line style with `key=value` pairs at the end. It is easier to read and easier to review.

```yaml
---
- name: Check and migrate the app servers
  hosts: app
  become: true
  tasks:
    - name: Read the agent version
      ansible.builtin.command:
        argv:
          - /opt/monitor/bin/agent
          - --version
      register: agent_version
      changed_when: false

    - name: Show the version
      ansible.builtin.debug:
        var: agent_version

    - name: Run database migrations from the release folder
      ansible.builtin.command:
        cmd: ./bin/migrate --env production
        chdir: /opt/app/current
```

*check-and-migrate.yml*

- **cmd:** the program and its arguments as one string. Quotes work the way they do in a shell, so `"two words"` stays one argument.
- **argv:** the same thing as a YAML list. Each item is exactly one argument, so spaces and quotes inside a value never need escaping. Use it when values come from variables.
- **chdir:** change into this directory before running. Here `./bin/migrate` is found relative to `/opt/app/current`.
- **stdin:** text sent to the program's standard input, for tools like `psql` that read input.
- **creates and removes:** paths or globs that decide whether to run at all. The next section covers them.

You cannot use `cmd` and `argv` in the same task; pick one. The registered result looks like this on an Ubuntu 24.04 host; your timings will differ.

```plaintext
TASK [Show the version] ********************************************************
ok: [app-01] => {
    "agent_version": {
        "changed": false,
        "cmd": [
            "/opt/monitor/bin/agent",
            "--version"
        ],
        "delta": "0:00:00.004812",
        "end": "2026-11-30 10:42:19.118204",
        "failed": false,
        "msg": "",
        "rc": 0,
        "start": "2026-11-30 10:42:19.113392",
        "stderr": "",
        "stderr_lines": [],
        "stdout": "agent 3.4.2",
        "stdout_lines": [
            "agent 3.4.2"
        ]
    }
}
```

`rc` is the exit code, `stdout_lines` is the output split into a list, and `delta` is how long the program took. Later tasks can use any of them, for example `when: agent_version.stdout.split()[-1] is version('3.4.0', '<')`.

---

## 5. Making command Honest: creates, removes and changed_when

A task that reports changed on every run is lying, and a playbook full of lies hides real problems. You have three tools to fix that.

![How command decides whether to run and what to report, top to bottom. A black node: the command task starts with creates /opt/monitor/bin/agent. A yellow decision: does the creates path exist? If yes, the program is not run and the task reports ok. If no, the program runs and its rc and output are captured. Then a yellow decision: is changed_when set? If yes, your expression decides ok or changed. If no, a black node: the task reports changed every single time.](../images/ansible-command/1796032189946-122450268.png)

*creates decides whether to run. changed_when decides what to report after running.*

```yaml
---
- name: Install the monitoring agent once
  hosts: app
  become: true
  tasks:
    - name: Run the vendor installer only if the agent is missing
      ansible.builtin.command:
        cmd: /opt/monitor/install.sh --site ggn-prod
        creates: /opt/monitor/bin/agent

    - name: Remove the old collector only while its binary exists
      ansible.builtin.command:
        cmd: /opt/oldcollector/uninstall.sh
        removes: /opt/oldcollector/bin/collector

    - name: Count errors in the app log
      ansible.builtin.command:
        argv:
          - grep
          - -c
          - ERROR
          - /var/log/app/app.log
      register: error_count
      changed_when: false
      failed_when: error_count.rc > 1
```

*agent-once.yml*

- **creates:** if this path (or glob) exists, skip the program and report ok. Point it at something the program produces, like the binary it installs.
- **removes:** the opposite: run only if this path exists. Ideal for uninstallers and cleanup scripts.
- **changed_when:** an expression that decides changed or ok after the program runs. `false` is right for any read only command.
- **failed_when:** an expression that decides failure. grep exits with 1 when it finds nothing, which is not an error here, so only rc 2 or more fails the task.

On the second run, against hosts that already have the agent, the output looks like this:

```plaintext
TASK [Run the vendor installer only if the agent is missing] *******************
ok: [app-01]
ok: [app-02]

TASK [Remove the old collector only while its binary exists] *******************
ok: [app-01]
ok: [app-02]

TASK [Count errors in the app log] *********************************************
ok: [app-01]
ok: [app-02]

PLAY RECAP *********************************************************************
app-01                     : ok=4    changed=0    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
app-02                     : ok=4    changed=0    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
```

> 💡 **Check mode and command**
> 
> With `--check`, a command task that has no `creates` or `removes` is simply skipped, because Ansible cannot predict what an arbitrary program would do. With `creates` or `removes`, it checks the path and tells you honestly whether the task would run. That is one more reason to add them.

---

## 6. command Compared With Its Neighbours

| Module | Uses a shell? | Needs Python on the host? | Use it for |
|---|---|---|---|
| `command` | No | Yes | Running one program safely when no module fits |
| `shell` | Yes, /bin/sh by default | Yes | Pipes, redirects, globs, chained commands |
| `raw` | Yes, over plain SSH | No | Bootstrapping Python on a bare host, network gear |
| `script` | Yes, runs it through the remote shell | No | Shipping a script from the control node and running it |
| A real module | No | Yes | Packages, services, files, users: always the first choice |

A simple rule order works well: real module first, then `command`, then `shell` only when you truly need a shell feature. Linters agree: ansible-lint flags `command` calls like `systemctl restart` or `apt-get install` and suggests the matching module.

---

## 7. Harsh's Playbook, Fixed Properly

Harsh spent one afternoon on the baseline playbook. The fix was small, and the effect was immediate.

1. **Find the liars:** `grep -rn "ansible.builtin.command" roles/` listed 14 command tasks across the roles.
2. **Replace what has a module:** 6 of them were `systemctl` or `apt-get` calls and became `service` and `apt` tasks.
3. **Add creates:** the agent installer got `creates: /opt/monitor/bin/agent`, so it runs only on new servers.
4. **Mark read only checks:** 5 status and version checks got `changed_when: false`.
5. **Prove it:** ran the playbook twice in a row and confirmed the second run showed **changed=0** on all 60 hosts.
6. **Keep it that way:** added ansible-lint to the pipeline so new command tasks without a guard fail review.

```yaml
---
- name: Agent baseline, fixed
  hosts: app
  become: true
  tasks:
    - name: Install the agent only on hosts that do not have it
      ansible.builtin.command:
        cmd: /opt/monitor/install.sh --site ggn-prod
        creates: /opt/monitor/bin/agent

    - name: Check that the agent is registered
      ansible.builtin.command:
        argv:
          - /opt/monitor/bin/agent
          - status
      register: agent_status
      changed_when: false
      failed_when: "'registered' not in agent_status.stdout"
```

*The agent part of the fixed baseline.*

The false alerts dropped from over 300 a week to zero, because the agent was no longer restarted 48 times a day. A week later the scheduled run reported **changed=1** on app-17. That one change was a real config drift, and this time the team saw it within 30 minutes instead of never.

---

## 8. Common Myths

**✅ Pros**

- Reality: command expands variables like $HOME since 2.16, but never pipes, redirects or globs.
- Reality: changed only means the program ran; add creates or changed_when to make it meaningful.
- Reality: command is safer than shell because nothing is interpreted by a shell.
- Reality: with creates or removes, command gives a real answer in check mode.

**❌ Cons**

- Myth: command cannot use any environment variable at all.
- Myth: a changed result means the command changed something on the server.
- Myth: command and shell are the same, so always use shell to be safe.
- Myth: command tasks are useless in check mode.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using `\|`, `>` or `&&` in command | Symbols become plain arguments, often with rc 0 | Use shell, or better, a real module |
| Installers with no creates | They rerun and restart things on every play | Add `creates` pointing at what the installer makes |
| Read only checks without changed_when | Recap shows changed on every host, hiding real drift | Add `changed_when: false` |
| Building cmd strings from variables | Spaces and quotes in values split arguments wrongly | Use `argv` so each item is one argument |
| Calling systemctl or apt-get through command | No idempotence and no check mode | Use the `service` and `apt` modules |
| Treating grep rc 1 as failure | Task fails when there is simply nothing to find | Use `failed_when: result.rc > 1` |

---

## 10. Interview Questions on This Topic

Interviewers like this module because it shows whether you understand idempotence or just copy shell scripts into YAML.

| Question | What a strong answer includes |
|---|---|
| command vs shell? | command runs the program directly with no shell, so no pipes or redirects, and no injection risk |
| Why does a command task always show changed? | Ansible cannot know what the program did; fix it with creates, removes or changed_when |
| When would you use argv? | When arguments come from variables or contain spaces, so each item stays one argument |
| How does command behave in check mode? | Skipped unless creates or removes is set, then it reports whether it would run |
| What is the default ad hoc module? | command, so `ansible all -a uptime` runs through it |

#### A weak answer and a strong one

> command runs a command on the server. It is like shell but with fewer features.

> command starts the program directly without a shell, so pipes, redirects and globs do not work, but nothing can be injected through a shell either. Since Ansible cannot know what the program did, it reports changed on every run, so I add creates for installers and changed_when: false for read only checks. In my last team that change took a 60 server playbook from changed=60 on every run to changed=0, and real drift finally became visible.

The strong answer explains the mechanism, names the exact options and ends with a measurable result. An interviewer will usually follow up on check mode or argv, and the candidate is ready for both.

---

## 11. Try This Today

You need only a laptop and about 20 minutes. Everything runs against your own machine, so it is free.

- **Install:** `python3 -m pip install --user ansible-core`, or `pipx install ansible-core`.
- **Ad hoc:** run `ansible localhost -c local -a "uptime"` and note the CHANGED label.
- **The trap:** run `ansible localhost -c local -a 'echo hello > /tmp/hi.txt'`, then `ls /tmp/hi.txt`. The file is not there.
- **Make it honest:** write a playbook with `hosts: localhost` and `connection: local` that runs `touch /tmp/marker` with `creates: /tmp/marker`. Run it twice and compare the recaps.
- **Read only:** add a task running `date` with `register` and `changed_when: false`, then print `stdout` with debug.

---

## 12. Key Takeaways

- `ansible.builtin.command` runs one program directly on each host, with no shell in between.
- Pipes, redirects, globs and `;` become plain arguments, often with a misleading rc 0.
- It reports changed on every run unless you add `creates`, `removes` or `changed_when`.
- Use `argv` for arguments from variables, and `register` to use rc and stdout later.
- A real module beats command, and command beats shell, whenever the job allows it.
- Next up is **shell**, which runs your command through /bin/sh so pipes and redirects work, and shows how to use that power without opening an injection hole.
