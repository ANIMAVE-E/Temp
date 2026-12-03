# Verbose Mode (-v, -vv, -vvv)

*Ansible › Troubleshooting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-verbose-mode-v-vv-vvv

Advik looked after 24 Ubuntu servers for a logistics startup in Pune that tracks delivery trucks across Maharashtra. Every second Saturday at 11 PM a patch playbook updated packages and restarted services. One Saturday the run ended with 21 green servers and 3 red ones, each saying the same thing: `UNREACHABLE`, `Permission denied (publickey)`. Those three were the newest servers, added on Thursday for the payments API.

Advik checked the AWS security groups, logged in through the EC2 console, restarted sshd and ran the playbook again. Same three failures. Four reruns and 50 minutes later, the payments servers were still unpatched and the team lead was asking on Slack whether to push the maintenance window to Sunday. The answer had been sitting one flag away the whole time. Ansible was quietly telling Advik exactly which SSH command it ran for those servers. Advik just had not asked it to speak up.

![Map of this topic. A black header node, Verbose Mode with -v, -vv and -vvv, points to six parts in a dashed box. Top row: what verbose mode is, more v means more detail, in yellow; the ladder of levels, what each v adds; and reading -v output, full module results. Bottom row: -vvv and -vvvv, the real SSH command, in yellow; Advik's patch night, 3 of 24 servers unreachable; and interview questions, what they really ask, in grey.](../images/ansible-verbose-mode-v-vv-vvv/1796032799760-204474710.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Verbose Mode Is

> 💡 **In one line**
> 
> Verbose mode is the -v flag on ansible and ansible-playbook, and every extra v (up to -vvvv for daily work) makes Ansible print more of what it is doing: full task results, the config file it loaded, the exact SSH command and finally the raw SSH debug log.

By default Ansible prints a short line per host per task: `ok`, `changed`, `skipping`, `failed` or `unreachable`. That is perfect when everything works and frustrating when it does not. Verbose mode keeps the same run but turns up the detail, so you can see the inputs and outputs Ansible was hiding to keep the screen clean.

It works on `ansible`, `ansible-playbook`, `ansible-inventory`, `ansible-pull` and the other CLI tools. You write it as `-v`, `-vv`, `-vvv` or `-vvvv`. The built in plugins read up to six, but past four the extra lines rarely help. The `ansible-playbook --help` text itself says a reasonable level to start is `-vvv`, and that connection debugging might need `-vvvv`.

> Verbose mode does not change what Ansible does. It only changes how much Ansible tells you.

---

## 2. The Ladder: What Each Level Adds

Each level includes everything from the levels below it. Think of it as a ladder you climb only as far as the problem needs.

![A top to bottom ladder of five verbosity levels. No flag shows status lines only. -v adds the full result of every task. -vv adds the task path and version banner. -vvv, in yellow, adds the SSH command and remote user. -vvvv, in black, adds the OpenSSH debug1 lines.](../images/ansible-verbose-mode-v-vv-vvv/1796032800740-482491965.png)

*Climb one step at a time. Most problems are solved at -v or -vvv.*

| Level | What you see | Use it when |
|---|---|---|
| No flag | One status line per host per task, full result only on failure | Normal runs and CI logs |
| -v | Full JSON result for every task, plus the config file in use | A task says ok but the server is wrong |
| -vv | Version banner, task file and line number, skipped callbacks | You need to know which role file a task came from |
| -vvv | Connection details: user, SSH command, temp dirs, module file | UNREACHABLE, wrong user, wrong key, become problems |
| -vvvv | OpenSSH runs with its own -vvv, so you see debug1 lines | Key exchange, host key or jump host problems |

---

## 3. Reading -v Output: The Full Result

Without `-v`, a successful task tells you only that it was `ok` or `changed`. With `-v`, you see the whole dictionary the module returned: return code, stdout, stderr, timings and any facts it set.

```bash
ansible-playbook -i inventory/prod.ini patch.yml --limit web07 -v
```

*`--limit web07` keeps the run to one server so the extra output stays readable.*

On ansible-core 2.19 or later, from a control node talking to an Ubuntu 24.04 server, the output looks like this; your times will differ.

```plaintext
Using /home/advik/ops/ansible.cfg as config file

PLAY [Patch web servers] *******************************************************

TASK [Check nginx config] ******************************************************
changed: [web07] => {"changed": true, "cmd": ["nginx", "-t"], "delta": "0:00:00.021774", "end": "2026-11-28 23:14:05.118402", "msg": "", "rc": 0, "start": "2026-11-28 23:14:05.096628", "stderr": "nginx: the configuration file /etc/nginx/nginx.conf syntax is ok\nnginx: configuration file /etc/nginx/nginx.conf test is successful", "stderr_lines": ["nginx: the configuration file /etc/nginx/nginx.conf syntax is ok", "nginx: configuration file /etc/nginx/nginx.conf test is successful"], "stdout": "", "stdout_lines": []}
```

- **Using ... as config file:** the first line tells you which `ansible.cfg` won. If it names `/etc/ansible/ansible.cfg` when you expected your project file, you are running from the wrong directory.
- **rc:** the exit code of the command. Zero means success.
- **stderr:** nginx writes its test result to stderr, which is why stdout is empty. Without `-v` you would never see this.
- **delta:** how long the module took on the server. Handy when one host is mysteriously slow.

> **Note**
> 
> Sensitive values stay hidden. A task with `no_log: true` prints `"censored": "the output has been hidden due to the fact that 'no_log: true' was specified for this result"` even at `-vvvv`. That is by design, so remove no_log only on a test box and never commit the change.

---

## 4. Reading -vv and -vvv: Where and How Ansible Connects

At `-vv` Ansible prints its version banner and, for every task, a `task path` line with the file and line number. In a project with ten roles, that line alone can save you five minutes of grep.

```plaintext
TASK [nginx : Template site config] ********************************************
task path: /home/advik/ops/roles/nginx/tasks/main.yml:14
```

At `-vvv` you also see every connection step. This is the level that answers "who did Ansible log in as, with which key, to which address?"

```bash
ansible-playbook -i inventory/prod.ini patch.yml --limit pay03 -vvv
```

For a server that rejects the key, the important lines look like this. The ControlPath hash and IP are from Advik's setup; yours will differ.

```plaintext
<10.20.4.33> ESTABLISH SSH CONNECTION FOR USER: ubuntu
<10.20.4.33> SSH: EXEC ssh -C -o ControlMaster=auto -o ControlPersist=60s -o KbdInteractiveAuthentication=no -o PreferredAuthentications=gssapi-with-mic,gssapi-keyex,hostbased,publickey -o PasswordAuthentication=no -o 'User="ubuntu"' -o ConnectTimeout=10 -o 'ControlPath="/home/advik/.ansible/cp/5c1e9a07d4"' 10.20.4.33 '/bin/sh -c '"'"'echo ~ubuntu && sleep 0'"'"''
<10.20.4.33> (255, b'', b'ubuntu@10.20.4.33: Permission denied (publickey).\r\n')
fatal: [pay03]: UNREACHABLE! => {"changed": false, "msg": "Failed to connect to the host via ssh: ubuntu@10.20.4.33: Permission denied (publickey).", "unreachable": true}
```

- **ESTABLISH SSH CONNECTION FOR USER:** the remote user Ansible chose after reading inventory, ansible.cfg and the play.
- **SSH: EXEC:** the exact `ssh` command. You can copy it and run it by hand to reproduce the failure outside Ansible.
- **IdentityFile:** when a key is configured with `ansible_ssh_private_key_file` or `private_key_file`, it appears here as `-o 'IdentityFile="..."'`. In the output above it is missing.
- **(255, ...):** the ssh exit code and stderr. 255 means ssh itself failed, before any command ran on the server.

For a healthy host, `-vvv` continues with `PUT` lines that copy an `AnsiballZ_*.py` file into `~/.ansible/tmp` on the server, an `EXEC` that runs it with Python, and a cleanup that deletes the temp folder. Seeing those lines tells you the connection is fine and the problem is in the module or the data.

---

## 5. -vvvv, Saving Logs and Keeping Output Sane

At `-vvvv`, Ansible passes `-vvv` to OpenSSH itself, so the stderr part of each connection is full of `debug1:` lines. Use it for host key mismatches, jump host problems and key exchange errors. These are the lines worth searching for:

```plaintext
debug1: Connecting to 10.20.4.33 [10.20.4.33] port 22.
debug1: Connection established.
debug1: Authenticating to 10.20.4.33:22 as 'ubuntu'
debug1: Will attempt key: /home/advik/.ssh/id_ed25519 ED25519 SHA256:q7Lw3kT2bQ8f... agent
debug1: Authentications that can continue: publickey
debug1: No more authentication methods to try.
ubuntu@10.20.4.33: Permission denied (publickey).
```

*Trimmed `-vvvv` output. The Will attempt key lines show every key ssh tried.*

#### Ways to turn it on

| Method | Example | Good for |
|---|---|---|
| Command line flag | ansible-playbook site.yml -vvv | One off debugging |
| Environment variable | ANSIBLE_VERBOSITY=2 ansible-playbook site.yml | CI jobs where flags are fixed in a script |
| ansible.cfg | verbosity = 1 under [defaults] | A lab project that always needs detail |
| Log file | log_path = ./ansible.log under [defaults] | Keeping a copy of every run on the control node |

```plaintext
[defaults]
inventory = inventory/prod.ini
log_path = ./logs/ansible.log
verbosity = 0
```

*Part of an ansible.cfg. log_path writes a log on the controller; keep verbosity at 0 here and add -v only when needed. Ansible does not create the logs folder, so run mkdir -p logs first.*

```bash
mkdir -p logs
ansible-playbook -i inventory/prod.ini patch.yml --limit pay03 -vvv 2>&1 | tee logs/pay03-vvv.txt
grep -n 'SSH: EXEC' logs/pay03-vvv.txt
```

*Verbose runs are long. Save them with tee, then grep for the line you need.*

> 💡 **Narrow first, then go loud**
> 
> A -vvv run across 24 servers can print tens of thousands of lines, and lines from different hosts get mixed together. Always pair high verbosity with --limit to one failing host and, if you can, a --tags or --start-at-task filter. One host at -vvv beats 24 hosts at -vvvv.

![Decision flow for choosing a level. Something went wrong, read the plain output first. Then a yellow question: which status? If UNREACHABLE, run with -vvv and check user, key and host; if still unclear, add one more v and read the debug1 lines. If the task was ok but the result is wrong, run with -v and read the full result. Both paths end at a black node: fix the cause and rerun with --limit.](../images/ansible-verbose-mode-v-vv-vvv/1796032801549-353638301.png)

*Pick the level from the symptom, not from habit.*

---

## 6. Advik's Patch Night, Replayed Properly

Here is the same Saturday with verbose mode used well. The fix takes about eight minutes.

1. **Read the plain output:** three hosts, all `UNREACHABLE` with `Permission denied (publickey)`. That rules out the network; the server answered and refused the login.
2. **Narrow and go loud:** `ansible-playbook -i inventory/prod.ini patch.yml --limit pay03 -vvv`.
3. **Compare with a good host:** run the same against `web07`. Its `SSH: EXEC` line has `IdentityFile="/home/advik/.ssh/ops-prod.pem"`. The pay03 line has no IdentityFile at all.
4. **Ask why:** `ansible-inventory -i inventory/prod.ini --host pay03` shows no `ansible_ssh_private_key_file`. The new servers sit in a group called `payments_api`, while the key is set in `group_vars/web.yml`.
5. **Fix it properly:** move the key setting to `group_vars/all.yml`, since every production server uses the same deploy key.
6. **Verify and finish:** `ansible payments_api -m ansible.builtin.ping` returns `pong` from all three, and the patch run completes on 24 of 24.

```yaml
---
ansible_user: ubuntu
ansible_ssh_private_key_file: /home/advik/.ssh/ops-prod.pem
```

*group_vars/all.yml after the fix. Every host in the inventory now gets the deploy key.*

No security group change, no sshd restart and no Sunday window. One `-vvv` run showed the missing key in under a minute.

---

## 7. Common Myths

**✅ Pros**

- Reality: verbose mode only changes what is printed; tasks run exactly the same way.
- Reality: -v or -vvv solves most problems; -vvvv is for SSH level trouble.
- Reality: no_log results stay censored at every level, by design.
- Reality: ansible.cfg and ANSIBLE_VERBOSITY can set it without touching the command.

**❌ Cons**

- Myth: running with -vvv changes how the playbook behaves on servers.
- Myth: always use the maximum number of v flags to be safe.
- Myth: -vvvv will reveal passwords hidden with no_log.
- Myth: verbosity can only be set on the command line.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running -vvvv on every host | Thousands of mixed lines, the clue gets lost | Use --limit on one failing host first |
| Rerunning without any -v | Same vague error, more wasted time | Add -vvv on the second attempt, not the fifth |
| Leaving verbosity = 4 in a shared ansible.cfg | CI logs become huge and slow to read | Keep 0 in config, add -v per run |
| Removing no_log to see a value in production | Secrets end up in CI logs and log_path files | Debug on a test box, then put no_log back |
| Ignoring the Using ... as config file line | Wrong ansible.cfg, wrong user or inventory | Check it first in every -v run |

---

## 9. Interview Questions on This Topic

Troubleshooting questions are common in Ansible rounds, and verbose mode is usually the first follow up.

| Question | What a strong answer includes |
|---|---|
| What does -v do in Ansible? | More output per extra v; full results at -v, connection details at -vvv, SSH debug at -vvvv |
| A host is UNREACHABLE. What do you run? | -vvv with --limit, read SSH: EXEC, user and IdentityFile, then run the ssh command by hand |
| How do you set verbosity without the flag? | ANSIBLE_VERBOSITY or verbosity under [defaults] in ansible.cfg |
| Why might a value not show even at -vvvv? | no_log: true censors the result at every level |
| How would you keep a record of runs? | log_path in ansible.cfg, or tee the output to a file in CI |

#### A weak answer and a strong one

> I add -vvvv to see more logs when something fails.

> I start from the plain status. For UNREACHABLE I rerun with -vvv and --limit on one host, read the SSH: EXEC line for the user and IdentityFile, and copy that command to test by hand. If it is a key exchange or host key problem I go to -vvvv. For tasks that say ok but leave the server wrong, -v is enough because it shows the full module result. Last month that found a key set only in one group_vars file.

The strong answer matches the level to the symptom, names the exact line to read, and ends with a real case.

---

## 10. Try This Today

You need only a Linux shell (WSL, Multipass or a free tier Ubuntu instance) and about 20 minutes.

- **Install:** `python3 -m venv ~/ansible-lab && ~/ansible-lab/bin/pip install ansible-core`.
- **Run locally:** `~/ansible-lab/bin/ansible localhost -m ansible.builtin.command -a 'uptime'`, then the same with `-v`, `-vv` and `-vvv`.
- **Compare:** note which line first shows the config file, the task path and the module file path.
- **Break it:** if you have an SSH target, point `ansible_ssh_private_key_file` at a wrong key, run `ansible all -m ansible.builtin.ping -vvv` and find the IdentityFile in the SSH: EXEC line.
- **Save it:** rerun with `2>&1 | tee run.txt` and `grep -n 'EXEC' run.txt`.

---

## 11. Key Takeaways

- Each extra v adds detail; verbose mode never changes what the tasks do.
- -v shows full task results and the ansible.cfg in use.
- -vv adds the task path; -vvv shows the user, SSH command and temp files.
- -vvvv hands -vvv to OpenSSH for key, host key and jump host problems.
- Always pair high verbosity with --limit, and save long runs with tee or log_path.
- Next up is **Debug Module**, which shows how to print the exact variable values Ansible sees, right inside a playbook run.
