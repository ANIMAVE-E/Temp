# Execute Shell Commands

*Ansible › Ad-Hoc Commands*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-execute-shell-commands

Aarav was an SRE at a food delivery company in Gurugram. Forty Ubuntu servers ran the order service, and between 12:30 and 2 PM they handled close to a lakh orders. One Tuesday at 12:50 PM, the p95 response time jumped from 400 ms to 4 seconds. Restaurants were calling support because new orders were showing up late on their tablets.

Aarav suspected a disk or memory problem on a few servers, but which ones? There was no time to build a dashboard. Aarav opened a terminal and started doing `ssh`, `df -h`, `exit` on each server in turn. After 35 minutes and 40 logins, the answer turned up: three servers had their root disk at 97% because a debug log level had been left on after a release. By then the lunch rush was nearly over. A senior engineer later showed Aarav how a single Ansible command would have found those three servers in about 15 seconds.

![Map of this topic. At the top is a black header node, Execute Shell Commands, pointing to a dashed box with six parts in two rows. The command module, the default, with no shell. The shell module, with pipes, redirects and variables. Which one to pick, module first and shell last. Reading the output, CHANGED, FAILED and rc. Safe habits, quotes, --limit and -f 1. And Aarav's lunch rush, 40 servers in seconds.](../images/ansible-execute-shell-commands/1796032120433-97282537.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Executing Commands with Ansible Means

> 💡 **In one line**
> 
> Ansible ad hoc commands run any Linux command on many servers at once: the `ansible.builtin.command` module runs a program directly without a shell, and the `ansible.builtin.shell` module runs the whole string through `/bin/sh` so pipes, redirects and variables work.

In the last topic you used `-m ping`. Running commands follows the same pattern, but now the `-a` option carries the command you want to run. Ansible logs in to every matching host in parallel, runs it, and prints each host's output with its return code.

```bash
ansible orders -i inventory.ini -a "uptime"
```

*No -m at all. When you leave it out, Ansible uses the command module.*

On Ubuntu 24.04 servers the output looks like this; your numbers will differ.

```plaintext
ord01 | CHANGED | rc=0 >>
 12:52:07 up 41 days,  3:12,  0 users,  load average: 0.42, 0.51, 0.48
ord02 | CHANGED | rc=0 >>
 12:52:07 up 41 days,  3:12,  0 users,  load average: 0.39, 0.47, 0.45
ord07 | CHANGED | rc=0 >>
 12:52:08 up 12 days,  6:40,  0 users,  load average: 3.91, 3.66, 3.20
```

---

## 2. command vs shell: The Real Difference

Both modules take a command string. The difference is who reads that string.

![How the same string, echo hi pipe wc -l, is handled by two modules. The black start node is the command string. On the left, the command module, in yellow, splits it into words and runs echo directly with no shell in between, so the output in grey literally prints hi pipe wc -l. On the right, the shell module hands the string to /bin/sh -c, the shell parses it and the pipe joins two programs, so the final black node prints the count, 1.](../images/ansible-execute-shell-commands/1796032121280-735414424.png)

*Pipes, redirects and variables are shell features. Without a shell they are just text.*

The **command** module splits your string into words and starts the first word as a program. There is no shell, so `|`, `>`, `&&`, `*` and `$HOME` are passed as plain text. The **shell** module runs `/bin/sh -c "your string"` on the host, so everything you type in a terminal works.

```bash
ansible ord01 -i inventory.ini -a "echo hi | wc -l"
ansible ord01 -i inventory.ini -m shell -a "echo hi | wc -l"
```

```plaintext
ord01 | CHANGED | rc=0 >>
hi | wc -l
ord01 | CHANGED | rc=0 >>
1
```

|  | command | shell | raw |
|---|---|---|---|
| Runs through a shell | No | Yes, /bin/sh by default | Yes, whatever the login shell is |
| Pipes, redirects, $VARS, globs | Do not work | Work | Work |
| Needs Python on the host | Yes | Yes | No |
| Shell injection risk | Low | Higher, be careful with input | Higher |
| Special options | chdir, creates, removes | chdir, creates, removes, executable | Very few |
| Best for | Simple programs like uptime, whoami | Pipelines like df \| tail | Bootstrapping Python |

---

## 3. Commands Aarav Should Have Run

Here is the disk check that would have saved 35 minutes. It needs a pipe, so it needs the shell module. `-f 20` lets Ansible talk to 20 servers at a time instead of the default 5.

```bash
ansible orders -i inventory.ini -m shell -a "df -h / | tail -1" -f 20
```

*One line, 40 servers, about 15 seconds.*

```plaintext
ord01 | CHANGED | rc=0 >>
/dev/root        30G   11G   19G  37% /
ord02 | CHANGED | rc=0 >>
/dev/root        30G   12G   18G  39% /
ord07 | CHANGED | rc=0 >>
/dev/root        30G   29G  1.1G  97% /
...
```

With 40 hosts the output is long. Filter it on your own machine to see only the problem servers. The `-B1` flag of grep also prints the host line just above each match.

```bash
ansible orders -i inventory.ini -m shell -a "df -h / | tail -1" -f 20 | grep -B1 -E ' (9[0-9]|100)% '
```

```plaintext
ord07 | CHANGED | rc=0 >>
/dev/root        30G   29G  1.1G  97% /
--
ord19 | CHANGED | rc=0 >>
/dev/root        30G   29G  1.3G  96% /
--
ord33 | CHANGED | rc=0 >>
/dev/root        30G   30G  820M  98% /
```

Now look inside one server. Reading `/var/log` needs root, so add `-b`.

```bash
ansible ord07 -i inventory.ini -m shell -a "du -sh /var/log/* 2>/dev/null | sort -h | tail -3" -b
```

```plaintext
ord07 | CHANGED | rc=0 >>
212M	/var/log/journal
1.4G	/var/log/syslog
17G	/var/log/orders
```

---

## 4. Reading the Output

Ad hoc command output has a fixed shape: `host | STATUS | rc=N >>` followed by whatever the command printed.

- **CHANGED:** the command ran. The command and shell modules cannot know if a command changed anything, so they always say CHANGED.
- **rc:** the return code. 0 means success, anything else means the command reported an error.
- **FAILED:** the return code was not 0. Ansible prints the command's error and adds its own message.
- **SUCCESS or SKIPPED:** appears when Ansible decided not to run the command, for example because of `creates` or check mode.

A failed command on a recent ansible-core looks like this. Ansible appends its own message straight after the command's error text, and also prints an `[ERROR]` line above the block.

```bash
ansible ord07 -i inventory.ini -a "ls /opt/orders/releases/v2"
```

```plaintext
ord07 | FAILED | rc=2 >>
ls: cannot access '/opt/orders/releases/v2': No such file or directoryThe command exited with a non-zero return code.
```

---

## 5. Options That Make Commands Safer

Both modules accept a few `key=value` options inside `-a`, before the command itself.

| Option or flag | Example | What it does |
|---|---|---|
| chdir= | -a "chdir=/opt/orders ls releases" | Runs the command from that directory |
| creates= | -a "creates=/opt/orders/.setup-done /opt/orders/setup.sh" | Skips the command if that file already exists |
| removes= | -a "removes=/tmp/orders.lock rm /tmp/orders.lock" | Runs only if that file exists |
| -b | -a "systemctl restart orders" -b | Runs the command with sudo |
| --become-user | -b --become-user postgres -a "psql -c 'select 1'" | Runs as another user, here postgres |
| --limit | --limit ord07 | Narrows the pattern to one host |
| -f 1 | -f 1 | One host at a time, useful for restarts |
| -B and -P | -B 1800 -P 0 | Runs long jobs in the background |

`creates` and `removes` are how you make a raw command safe to run twice. The second run shows SUCCESS with a message instead of running again.

```plaintext
ord01 | SUCCESS | rc=0 >>
skipped, since /opt/orders/.setup-done existsDid not run command since '/opt/orders/.setup-done' exists
```

#### Long running commands

An SSH session should not sit open for 30 minutes. `-B 1800` allows the job up to 1800 seconds, and `-P 0` means fire and forget. Ansible prints a job ID that you can check later with the `async_status` module.

```bash
ansible ord07 -i inventory.ini -b -B 1800 -P 0 -m shell -a "gzip /var/log/orders/*.log.1"
ansible ord07 -i inventory.ini -b -m async_status -a "jid=j418230571964.30122"
```

#### Quoting: the trap that runs on your laptop

Your local shell reads the `ansible` command line before Ansible ever sees it. Inside double quotes, your laptop expands `$VARIABLES` and `$(commands)` first.

```bash
ansible ord01 -i inventory.ini -m shell -a "echo $(hostname)"
ansible ord01 -i inventory.ini -m shell -a 'echo $(hostname)'
```

```plaintext
ord01 | CHANGED | rc=0 >>
aarav-macbook
ord01 | CHANGED | rc=0 >>
ord01
```

The first line printed the laptop's name, because the Mac ran `hostname` before sending the string. Single quotes keep the text untouched so the remote shell expands it. Use single quotes whenever your command contains `$`.

> 💡 **Commands are a fallback, not a habit**
> 
> command and shell are perfect for looking around: disk, memory, processes, logs. For changing a server, Ansible has proper modules such as apt, service, copy and file that know the current state and report CHANGED only when something really changed. A good rule: read with shell, change with modules.

---

## 6. Which Module to Pick

![Decision tree for choosing a module. The first yellow question asks: is there a module for it, such as apt, service, copy or file? If yes, the black node says use that module. If no, the second yellow question asks: do you need pipes, redirects or $VARS? If yes, use the shell module. If no, use the command module. A third grey branch from the first question covers hosts with no Python, which need the raw module.](../images/ansible-execute-shell-commands/1796032122367-405832858.png)

*Ask these questions in order every time.*

When a check is worth keeping, move it into a playbook. The task below reads disk usage with `pipefail` so a failure in the middle of the pipe is not hidden, and `changed_when: false` stops it reporting a change it never made.

```yaml
- name: Disk report for order servers
  hosts: orders
  gather_facts: false
  tasks:
    - name: Read root disk usage
      ansible.builtin.shell: set -o pipefail && df --output=pcent / | tail -1
      args:
        executable: /bin/bash
      register: disk
      changed_when: false

    - name: Show usage
      ansible.builtin.debug:
        msg: "{{ inventory_hostname }} root disk at {{ disk.stdout | trim }}"
```

*disk-report.yml: the ad hoc check turned into a repeatable playbook.*

---

## 7. Aarav's Lunch Rush, Replayed Properly

A month later the same alert fired at 1:05 PM. This time Aarav followed a short routine.

1. **Confirm the targets:** `ansible orders -i inventory.ini --list-hosts` shows 40 hosts.
2. **Look wide:** the shell module runs `df -h / | tail -1` with `-f 20` and grep shows only servers above 90%.
3. **Look deep:** `du` with `-b` on one of them finds 17 GB in `/var/log/orders`.
4. **Test the fix on one host:** compress old logs on ord07 only with `--limit ord07`.
5. **Roll it out gently:** run the same fix on the other two with `-f 1`, one at a time.
6. **Fix the cause:** set the log level back and add a logrotate rule through a playbook, not by hand.

From alert to healthy disks took 9 minutes, and the p95 response time was back under 500 ms before the lunch peak ended.

---

## 8. Myth vs Reality

**✅ Pros**

- Reality: command is the default module and does not use a shell at all.
- Reality: ad hoc commands are ideal for looking around, while modules are better for changes.
- Reality: CHANGED from command or shell only means the command ran.
- Reality: Ansible runs commands on many hosts in parallel, 5 by default and more with -f.

**❌ Cons**

- Myth: every ad hoc command runs in bash, so pipes always work.
- Myth: since shell can do anything, you never need other modules.
- Myth: CHANGED means the command modified the server.
- Myth: Ansible just loops over servers one by one like a for loop.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Pipes with the command module | The pipe is passed as text and the output makes no sense | Use -m shell for pipes and redirects |
| Double quotes around $ commands | Your laptop expands them before Ansible runs | Wrap the -a value in single quotes |
| Running a restart on all at once | Every server is down at the same moment | Use --limit first, then -f 1 |
| Using shell to install packages | No idempotency, always CHANGED | Use apt, dnf or another real module |
| Forgetting -b for root commands | Permission denied on logs and services | Add -b, or --become-user for other users |
| Long jobs over a live SSH session | Timeouts and half finished work | Use -B and -P, then async_status |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| command vs shell? | command runs the program directly with no shell; shell uses /bin/sh so pipes and variables work |
| Which module runs if you skip -m? | The command module |
| Why does command report CHANGED every time? | Ansible cannot know what an arbitrary command did; use creates, removes or changed_when |
| How do you restart a service safely on 50 servers? | Test with --limit, then -f 1 or a rolling playbook, ideally the service module |
| When is shell a bad idea? | When a real module exists, or when user input could inject extra commands |

#### A weak answer and a strong one

> Shell and command both run commands. I use shell because it always works.

> The command module, which is the default, starts the program directly without a shell, so pipes and $VARS are just text but there is less injection risk. The shell module runs the string through /bin/sh, so pipelines work. I use them to inspect servers, like a df across 40 hosts with -f 20, and switch to real modules such as apt or service for changes because those are idempotent.

The strong answer explains the mechanism, names the default and shows judgment about when not to use either module.

---

## 11. Try This Today

Use the two lab VMs from the ping topic, or two free tier Ubuntu instances, in about 20 minutes.

- **Default module:** run `ansible lab -i inventory.ini -a "uptime"` and read the rc on each host.
- **See the difference:** run `echo hi | wc -l` with and without `-m shell`.
- **Quoting trap:** run `echo $(hostname)` with double quotes, then single quotes, and compare.
- **Make it safe to repeat:** run `-a "creates=/tmp/done touch /tmp/done"` twice and watch CHANGED turn into SUCCESS.
- **Turn it into a playbook:** copy disk-report.yml and run it with `ansible-playbook -i inventory.ini disk-report.yml`.

---

## 12. Key Takeaways

- Ad hoc commands run one task on many hosts in parallel with `ansible pattern -a "..."`.
- The command module is the default and has no shell; the shell module runs the string through /bin/sh.
- Use single quotes when the command has $ so your laptop does not expand it first.
- Both modules always say CHANGED; use creates, removes or changed_when to make runs honest.
- Read with shell, change with real modules, and test on one host before all of them.
- Next up is **Copy Files**, which shows how to push config files and scripts to many servers with the copy module.
