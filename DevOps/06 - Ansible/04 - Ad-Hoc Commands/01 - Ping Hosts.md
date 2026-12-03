# Ping Hosts

*Ansible › Ad-Hoc Commands*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-ping-hosts

Charvi was a DevOps engineer at an edtech company in Pune that ran mock board exams for school students. Results for 4 lakh students were going live at 10 PM on a Sunday, so on Saturday the team launched 16 extra servers on AWS to handle the spike. Charvi added them to the Ansible inventory and, to be safe, ran a quick loop of ordinary `ping` commands against every new IP. All 16 replied in under 2 ms. Everything looked ready.

At 9:05 PM on Sunday the deploy playbook started, and 5 of the 16 servers failed. Two had a security group that allowed ICMP but not SSH from the Ansible control node. Two had been launched with an old key pair. One came from a stripped down image another team had built, with no Python at all. Charvi spent 70 minutes fixing them one by one while traffic piled onto the 11 healthy servers and page loads crept past 8 seconds. Afterwards the team lead asked a simple question: why didn't you run the Ansible ping first? This lesson is the answer Charvi learned.

![Map of this topic. At the top is a black header node, Ping Hosts, pointing to a dashed box with six parts in two rows. The ping module, an SSH plus Python check. Reading results, SUCCESS, UNREACHABLE and FAILED. Not ICMP ping, and why replies can lie. Everyday flags such as -u, -b, -f, -T and -vvv. Your first ping, an inventory plus one command. And Charvi's results night, where 5 broken servers were found.](../images/ansible-ping-hosts/1796031934658-180863623.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Ansible Ping Module Checks

> 💡 **In one line**
> 
> The `ansible.builtin.ping` module logs in to each host the way Ansible really will, over SSH with your user and key, runs a tiny Python module there and returns `pong`, which proves the host is ready for real Ansible work.

Ansible is agentless. It needs only two things on a Linux target: a working SSH login and a Python interpreter. The ping module tests exactly those two things and nothing else. It does not install anything, change any file or restart any service, so it is safe to run against production at any time.

This module opens Module 4, **ad hoc commands**: single tasks run straight from the terminal with the `ansible` command, without writing a playbook.

```bash
ansible <pattern> -i <inventory> -m <module> -a "<arguments>"
```

*The shape of every ad hoc command. For ping you usually need no arguments at all.*

---

## 2. Ansible Ping Is Not ICMP Ping

The name confuses almost everyone at first. The ordinary `ping` command sends ICMP echo packets and only proves the network can carry them. The Ansible ping module never sends an ICMP packet.

| Question | ping 10.20.1.15 (ICMP) | ansible host -m ping |
|---|---|---|
| What travels on the wire | ICMP echo request and reply | An SSH session on TCP port 22 |
| Needs a login | No | Yes, your user and SSH key or password |
| Needs Python on the target | No | Yes, it runs a small Python module |
| Can test sudo | No | Yes, add -b to run it as root |
| Blocked by a firewall that drops ICMP | Fails even if SSH works | Still works |
| Proves Ansible will work | No | Yes, it uses the same path as every task |

This is the trap Charvi fell into. ICMP replies said nothing about port 22, the key pair or Python.

---

## 3. How One Ping Travels to a Host

The ping module goes through the same steps as any module. That is why a green result is such a strong signal.

![Steps of one Ansible ping, in two rows. First row: read inventory, which gives the host, user and key. Open SSH on TCP port 22 with a key login, highlighted in yellow. Become, if -b is given, which uses sudo to become root. Second row: copy the ping module to a temp folder on the host. Run it with Python, the remote interpreter, highlighted in yellow. Finally pong comes back as JSON and the temp files are removed, shown as a black outcome node.](../images/ansible-ping-hosts/1796031935549-988219394.png)

*Every step here is a step your real playbooks depend on.*

- **Inventory lookup:** Ansible resolves the pattern and reads `ansible_host`, `ansible_user` and the key file.
- **SSH connection:** it uses your OpenSSH client, so `~/.ssh/config` and known_hosts apply.
- **Privilege escalation:** only with `-b`, which proves sudo works too.
- **Module run:** Ansible finds a Python interpreter, runs the module and reads its JSON reply.

---

## 4. Your First Ping

Start with a small inventory. Here is the one Charvi used for the results servers. The `[01:16]` range expands to 16 host names.

```ini
[results]
res[01:16].prod.internal

[results:vars]
ansible_user=ubuntu
ansible_ssh_private_key_file=~/.ssh/results-prod.pem
```

*inventory.ini: one group of 16 hosts with a shared user and key.*

Before pinging, check which hosts your pattern actually matches. This catches typos in group names.

```bash
ansible results -i inventory.ini --list-hosts
```

```plaintext
  hosts (16):
    res01.prod.internal
    res02.prod.internal
    res03.prod.internal
    ...
    res16.prod.internal
```

Now the ping itself.

```bash
ansible results -i inventory.ini -m ping
```

*-m ping picks the module. You can also write the full name, -m ansible.builtin.ping.*

For a healthy Ubuntu 24.04 host with a recent ansible-core, each result looks like this. The interpreter path depends on your Ansible version and the image.

```plaintext
res01.prod.internal | SUCCESS => {
    "ansible_facts": {
        "discovered_interpreter_python": "/usr/bin/python3.12"
    },
    "changed": false,
    "ping": "pong"
}
```

- **SUCCESS:** SSH worked and the module ran.
- **changed: false:** nothing was modified on the host. Ping never changes anything.
- **ping: pong:** the module's reply. You can change the word with `-a "data=hello"`, and `data=crash` makes the module fail on purpose, which is handy for testing alerts.
- **discovered_interpreter_python:** which Python Ansible found and will keep using for this host.

---

## 5. Flags You Will Use Every Day

| Flag | What it does | When you need it |
|---|---|---|
| -i inventory.ini | Picks the inventory file | Always, unless ansible.cfg sets one |
| -u ubuntu | SSH user for this run | Inventory has no ansible_user |
| --private-key ~/.ssh/key.pem | SSH key for this run | Testing a different key pair |
| -b | Become root with sudo | To prove sudo works before a real deploy |
| -K | Ask for the sudo password | Hosts where sudo needs a password |
| -f 20 | Run on 20 hosts at once (default is 5) | Large groups, faster checks |
| -T 5 | SSH connection timeout in seconds (default is 10) | Fail fast on dead hosts |
| --limit res07 | Narrow the pattern further | Recheck one host after a fix |
| -vvv | Very verbose, shows the SSH command | Debugging UNREACHABLE hosts |

```bash
ansible results -i inventory.ini -m ping -b -f 20 -T 5
```

*Check all 16 servers, 20 at a time, fail any SSH attempt after 5 seconds, and confirm sudo works.*

Windows hosts are different. They do not run the Python module, so you use `ansible.windows.win_ping` from the `ansible.windows` collection, usually over WinRM.

> **Note**
> 
> Ansible asks you to confirm the SSH host key the first time it meets a server, just like plain ssh. On 16 new servers that means a hung or failed run. Add the keys first with `ssh-keyscan` into known_hosts. Turning off `host_key_checking` is fine in a throwaway lab, not in production.

---

## 6. Reading Results and Fixing Failures

Every host comes back with one of three results. Each points you to a different half of the problem.

![Decision tree for one host result. A black node, result for one host, branches three ways. SUCCESS with ping pong leads to ready for work, run the playbook. UNREACHABLE, highlighted in yellow, means SSH never worked and leads to check the network side: port 22, user and key. FAILED, in grey, means SSH was fine but the module broke, and leads to check the host side: Python and the sudo password.](../images/ansible-ping-hosts/1796031936427-866469986.png)

*UNREACHABLE means Ansible never got in. FAILED means it got in but could not finish.*

#### UNREACHABLE: the network or login side

On Charvi's night, two servers had SSH blocked by the security group. With a recent ansible-core, an `[ERROR]` summary line is printed above each block; the block itself looks like this.

```plaintext
res07.prod.internal | UNREACHABLE! => {
    "changed": false,
    "msg": "Task failed: Failed to connect to the host via ssh: ssh: connect to host res07.prod.internal port 22: Connection timed out",
    "unreachable": true
}
```

Two more had the wrong key pair.

```plaintext
res11.prod.internal | UNREACHABLE! => {
    "changed": false,
    "msg": "Task failed: Failed to connect to the host via ssh: ubuntu@res11.prod.internal: Permission denied (publickey).",
    "unreachable": true
}
```

*Connection timed out* points at a firewall, security group or wrong address. *Permission denied (publickey)* points at the user or key. Run the same command with `-vvv` to see the exact ssh command Ansible built.

#### FAILED: the host side

The fifth server accepted the login, but no Python was found, so the module could not run.

```plaintext
res14.prod.internal | FAILED! => {
    "changed": false,
    "module_stderr": "/bin/sh: 1: /usr/bin/python3: not found\n",
    "module_stdout": "",
    "msg": "The module interpreter '/usr/bin/python3' was not found.",
    "rc": 127
}
```

The `raw` module sends a plain command over SSH and needs no Python, so it can install Python itself. After that, ping works.

```bash
ansible res14.prod.internal -i inventory.ini -m raw -a "apt-get update && apt-get install -y python3" -b
ansible res14.prod.internal -i inventory.ini -m ping
```

*Install Python through raw, then ping again.*

If `-b` fails with *Missing sudo password*, the user needs a password for sudo. Add `-K`, or fix the sudoers rule for the automation user.

> 💡 **Why this split matters**
> 
> UNREACHABLE and FAILED send you to different teams. A timeout is usually a network or security group fix. A FAILED module is usually an image or sudo fix on the host. Reading the word in capitals saves you from debugging the wrong layer.

---

## 7. Charvi's Night, Replayed Properly

The next time the team scaled up, for a mock JEE result with 6 lakh students, Charvi followed a fixed routine.

1. **Add the hosts:** put the new servers into the `results` group in inventory.ini.
2. **Check the pattern:** `ansible results -i inventory.ini --list-hosts` shows all 16 names.
3. **Trust the host keys:** run `ssh-keyscan` for each new host into known_hosts.
4. **Ping with sudo:** run the preflight script below, which pings with `-b` and lists only the broken hosts.
5. **Fix by type:** UNREACHABLE goes to the network side, FAILED to the host side.
6. **Ping again, then deploy:** the playbook runs only after every host answers pong.

```bash
#!/usr/bin/env bash
set -uo pipefail

group="${1:-results}"
log="$(mktemp)"

ansible "$group" -i inventory.ini -m ping -b -f 20 -T 5 > "$log" 2>&1
status=$?

if [ "$status" -eq 0 ]; then
  echo "All hosts in $group answered pong"
else
  echo "Preflight failed with exit code $status"
  grep -E 'UNREACHABLE!|FAILED!' "$log"
fi
rm -f "$log"
exit "$status"
```

*preflight.sh: ping the group, show only broken hosts, and pass on Ansible's exit code to CI.*

The `ansible` command exits with 0 when every host succeeds, 2 when a host failed and 4 when a host was unreachable, so a CI job can stop the deploy automatically. Here is a run with one problem left.

```plaintext
Preflight failed with exit code 4
res07.prod.internal | UNREACHABLE! => {
```

For servers that are still booting, a playbook can wait for them instead of failing straight away.

```yaml
- name: Preflight before results deploy
  hosts: results
  gather_facts: false
  tasks:
    - name: Wait until SSH and Python answer
      ansible.builtin.wait_for_connection:
        timeout: 300

    - name: Confirm sudo works
      ansible.builtin.ping:
      become: true
```

*wait_for_connection retries until each host answers, up to 300 seconds, then ping with become proves sudo.*

That night the preflight took about 40 seconds and flagged one host with a security group gap. It was fixed before anyone was online. The deploy ran on all 16 servers at 8:30 PM and pages loaded in under 2 seconds at the 10 PM peak.

---

## 8. Myth vs Reality

**✅ Pros**

- Reality: Ansible ping uses SSH and Python, not ICMP, so it works even where ICMP is blocked.
- Reality: a pong proves login, Python and, with -b, sudo all work.
- Reality: ping never changes anything, so it is safe on production at any time.
- Reality: Windows hosts use win_ping because they do not run the Python module.

**❌ Cons**

- Myth: if a normal ping replies, Ansible will work.
- Myth: a pong only means the machine is switched on.
- Myth: you should avoid running ping against production servers.
- Myth: the same ping module works on Linux and Windows.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Testing with ICMP ping only | Hosts look alive but SSH or Python is broken | Run ansible -m ping before any deploy |
| Pinging without -b | Sudo problems show up mid deploy | Add -b to prove privilege escalation |
| Treating FAILED like UNREACHABLE | Hours spent on firewalls when Python is missing | Read the status word, then the msg |
| Disabling host key checking in production | Man in the middle risk on SSH | Use ssh-keyscan to trust new hosts |
| Pinging 200 hosts with default forks | Only 5 at a time, the check crawls | Raise forks with -f or in ansible.cfg |
| Typo in the group name | Ansible warns that no hosts matched | Run --list-hosts first |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does the Ansible ping module test? | SSH login plus a working Python interpreter, returns pong, changes nothing |
| How is it different from ICMP ping? | Uses SSH on port 22, needs credentials and Python, can test sudo with -b |
| UNREACHABLE vs FAILED? | UNREACHABLE means SSH never worked; FAILED means connected but the module failed |
| A host has no Python. How do you manage it? | Use the raw module to install Python, then normal modules work |
| How do you use ping in CI? | Run before deploy, rely on exit codes 2 and 4, stop the pipeline on failure |

#### A weak answer and a strong one

> Ansible ping checks if the server is up, like the normal ping command.

> The ping module is a connectivity test for Ansible itself. It logs in over SSH with the inventory user and key, runs a small Python module and returns pong without changing anything. With -b it also proves sudo works. UNREACHABLE means the SSH side failed, FAILED means the host side, often missing Python, which I fix with the raw module. Before every scale up we run it in CI and stop the deploy on a non zero exit code.

The strong answer explains what is really tested, separates the two failure types and shows how the candidate uses it in a real pipeline.

---

## 11. Try This Today

You can do this free in about 20 minutes with two Multipass VMs on a laptop, or two free tier Ubuntu instances on AWS.

- **Install Ansible:** `python3 -m pip install --user ansible` on your control machine, then `ansible --version`.
- **Build an inventory:** put both VMs in a group called `lab` with `ansible_user` and your key file.
- **Ping them:** run `ansible lab -i inventory.ini -m ping`, then again with `-b`.
- **Break it on purpose:** change one host's key path and read the UNREACHABLE message, then set `ansible_python_interpreter=/usr/bin/nopython` on the other and read the FAILED one.
- **Check exit codes:** after each run, `echo $?` and match 0, 2 or 4 to what you saw.

---

## 12. Key Takeaways

- The ping module tests the real Ansible path: inventory, SSH login, optional sudo and remote Python.
- It is not ICMP ping, so ICMP replies prove nothing about Ansible readiness.
- UNREACHABLE points to the network or login side; FAILED points to the host side such as Python or sudo.
- Add -b to prove sudo works, and use --list-hosts, -f, -T and -vvv for fast, clear checks.
- Exit codes 0, 2 and 4 let a CI job stop a deploy before broken hosts cause an outage.
- Next up is **Execute Shell Commands**, which shows how to run real commands across many servers at once with the command and shell modules.
