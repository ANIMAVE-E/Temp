# Agentless Architecture

*Ansible › Ansible Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-agentless-architecture

Harsh managed 140 Red Hat Enterprise Linux 9 servers for an insurance company in Hyderabad. The servers sat in the company's own data centre, and every change went through a strict security team. One Tuesday a high severity OpenSSL advisory came out, and the audit policy said critical patches had to be on every server within 72 hours.

Harsh had asked for a configuration management tool months earlier. The vendor's product needed an agent on every server, a background daemon running as root with its own certificates. That request had been stuck in security review for six weeks. So Harsh fell back to a bash loop that SSHed into each server one by one. At server 63 a package prompt waited for input, the loop hung, and after 3 hours nobody was sure which servers were patched and which were not.

What Harsh needed was a tool that used the access the team already had, SSH keys and sudo, and installed nothing new. That is exactly what agentless architecture means.

![Map of this topic. At the top is Agentless Architecture. Below it, inside a dashed box, are six parts. First row: no agent, just SSH and Python. Agent vs agentless, Puppet, Chef and Ansible. One task step by step, copy, run and clean up. Second row: connection plugins, SSH, WinRM and network. Making it fast, forks and pipelining. And interview questions, what they ask.](../images/ansible-agentless-architecture/1796031479611-495930355.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Agentless Means

> 💡 **In one line**
> 
> Agentless architecture means Ansible manages servers without installing any permanent software or daemon on them; it connects over a protocol the server already has, usually SSH, runs a small piece of code and leaves nothing running behind.

Ansible runs from one machine called the **control node**. That could be a laptop, a jump server or a CI runner. The servers it manages are called **managed nodes**. Ansible is installed only on the control node. The managed nodes need just three things they almost always have already: an SSH server, Python 3 and a user account Ansible can log in with.

There is no Ansible process waiting on the managed node, no extra port open and no agent version to upgrade. When no playbook is running, Ansible simply does not exist on those servers.

> If you can SSH into it, Ansible can probably manage it.

---

## 2. Agent Based vs Agentless Tools

Configuration management tools fall into two families. Neither is wrong, but they feel very different to run.

|  | Agent based (Puppet, Chef) | Agentless (Ansible) |
|---|---|---|
| Software on each server | An agent daemon plus certificates | Nothing permanent; SSH and Python are enough |
| How a run starts | Agent checks in with a central server on a schedule | Control node connects when you run a playbook |
| Network direction | Servers connect out to the central server | Control node connects in to servers over SSH |
| Setup for a new server | Install agent, sign its certificate | Add it to the inventory |
| Ongoing upkeep | Agent upgrades, certificate renewals | Keep SSH keys and sudo rules in order |
| Continuous enforcement | Built in, every run interval | Needs a scheduler such as cron, CI or AWX |

SaltStack sits in between: it normally uses minion agents but also offers `salt-ssh` for agentless runs. Chef and Puppet are agent based by default. The next topic, push vs pull, looks at the timing side of this difference in detail.

---

## 3. What Happens When Ansible Runs One Task

Agentless does not mean magic. Ansible still has to run code on the server. It just brings that code with it every time and takes it away afterwards.

![Steps for one Ansible task in two rows. First row: the control node reads the task, opens an SSH session as the ansible user, and the module is copied as an AnsiballZ file to a temp folder, highlighted in yellow. Second row: python3 runs it on the server, highlighted in yellow, the JSON result comes back over SSH, and finally cleanup removes the temp files so nothing is left behind.](../images/ansible-agentless-architecture/1796031480545-540581156.png)

*Every task follows this copy, run and clean up cycle on every host.*

- **AnsiballZ:** the module plus its helper code, zipped into one self contained Python file.
- **Temp folder:** created under the remote user's home, by default `~/.ansible/tmp`, with tight permissions.
- **JSON result:** every module prints JSON such as `changed`, `failed` and `msg`, which the control node turns into ok, changed or failed.

You can watch this happen with three levels of verbosity. The output below is trimmed from a run against a RHEL 9 server; your paths and numbers will differ.

```bash
ansible app01.corp.internal -m ping -vvv
```

```plaintext
<app01.corp.internal> ESTABLISH SSH CONNECTION FOR USER: ansible
<app01.corp.internal> SSH: EXEC ssh -C -o ControlMaster=auto -o ControlPersist=60s ... '/bin/sh -c '"'"'echo ~ansible && sleep 0'"'"''
<app01.corp.internal> (0, b'/home/ansible\n', b'')
Using module file .../ansible/modules/ping.py
<app01.corp.internal> PUT /home/harsh/.ansible/tmp/ansible-local-48211x7q/tmpk2c9 TO /home/ansible/.ansible/tmp/ansible-tmp-1764483012.4-48219-1872/AnsiballZ_ping.py
<app01.corp.internal> SSH: EXEC ssh ... '/bin/sh -c '"'"'/usr/bin/python3 /home/ansible/.ansible/tmp/ansible-tmp-1764483012.4-48219-1872/AnsiballZ_ping.py && sleep 0'"'"''
<app01.corp.internal> SSH: EXEC ssh ... '/bin/sh -c '"'"'rm -f -r /home/ansible/.ansible/tmp/ansible-tmp-1764483012.4-48219-1872/ > /dev/null 2>&1 && sleep 0'"'"''
```

Read it top to bottom and you can see the whole cycle: connect, find the home folder, upload `AnsiballZ_ping.py`, run it with `/usr/bin/python3`, then delete the temp folder.

---

## 4. What a Managed Node Needs

Here is the inventory Harsh wrote for the data centre. Ranges like `app[01:90]` expand to ninety host names, so three lines cover all 140 servers.

```yaml
all:
  vars:
    ansible_user: ansible
  children:
    app:
      hosts:
        app[01:90].corp.internal:
    batch:
      hosts:
        batch[01:30].corp.internal:
    db:
      hosts:
        db[01:20].corp.internal:
```

*A YAML inventory with three groups. `ansible_user` is the account Ansible logs in as, with its SSH key already on every server.*

```bash
ansible app -m ping
```

*The ping module does not send ICMP packets. It logs in over SSH, runs Python and replies pong, so it proves the full chain works.*

```plaintext
app01.corp.internal | SUCCESS => {
    "ansible_facts": {
        "discovered_interpreter_python": "/usr/bin/python3"
    },
    "changed": false,
    "ping": "pong"
}
```

Notice `discovered_interpreter_python`. Ansible looked for a suitable Python on the server by itself. If a minimal image has no Python at all, normal modules fail like this:

```plaintext
app37.corp.internal | FAILED! => {
    "changed": false,
    "module_stderr": "Shared connection to app37.corp.internal closed.\r\n",
    "module_stdout": "/bin/sh: /usr/bin/python3: No such file or directory\r\n",
    "msg": "The module failed to execute correctly, you probably need to set the interpreter.\nSee stdout/stderr for the exact error",
    "rc": 127
}
```

The fix is the `raw` module, which sends a plain shell command over SSH and needs no Python. It is meant for exactly this bootstrap step.

```bash
ansible app37.corp.internal -m raw -a "dnf install -y python3" --become
```

> 💡 **SSH is the whole trust boundary**
> 
> With no agent, everything Ansible can do depends on SSH access and sudo rights. Use a dedicated `ansible` user with key based login, disable password login, limit what sudo allows where you can, and reach private networks through a bastion with `ProxyJump`. Protecting that one key protects the whole fleet.

---

## 5. Connection Plugins: SSH Is Only the Default

Ansible talks to hosts through **connection plugins**. SSH is the default for Linux, but the same agentless idea works for other targets.

| Target | Connection plugin | Where the module runs | What the target needs |
|---|---|---|---|
| Linux and Unix servers | ssh (OpenSSH) | On the server, with Python | SSH server and Python 3 |
| Windows servers | winrm, psrp or ssh | On the server, with PowerShell | WinRM or OpenSSH, PowerShell |
| Routers and switches | ansible.netcommon.network_cli | On the control node | SSH access to the device CLI |
| Docker containers | community.docker.docker | Inside the container | The container running, Python for most modules |
| The control node itself | local | On the control node | Nothing extra |

You pick the plugin per host or group with the `ansible_connection` variable. For network devices, modules run on the control node and send CLI commands over SSH, because most switches cannot run Python.

---

## 6. Making Agentless Fast

Opening an SSH connection and copying files for every task sounds slow, and with default settings on 140 servers it can be. Three settings make a big difference.

```plaintext
[defaults]
inventory = inventory.yml
forks = 20
host_key_checking = True

[ssh_connection]
pipelining = True
ssh_args = -o ControlMaster=auto -o ControlPersist=60s
```

*An `ansible.cfg` in the project folder. When you run Ansible from that folder it wins over `~/.ansible.cfg` and `/etc/ansible/ansible.cfg`; only the ANSIBLE_CONFIG variable beats it.*

- **forks:** how many hosts Ansible works on at the same time. The default is 5; 20 to 50 is common for a fleet of this size.
- **ControlPersist:** keeps one SSH master connection open for 60 seconds so later tasks skip the handshake. Ansible already uses this by default; setting `ssh_args` yourself replaces the defaults, so keep these options in it.
- **pipelining:** sends the module over the SSH session's standard input instead of copying a temp file first, which removes several round trips per task. It is off by default, and older sudo setups with `requiretty` must drop that option for it to work.

![How SSH reuse speeds up Ansible, top to bottom. The first task opens an SSH master connection. A control socket is kept alive by ControlPersist, highlighted in yellow. The next tasks reuse the same socket. With pipelining on, the module is sent over stdin, highlighted in yellow. The result is fewer SSH round trips and much faster runs.](../images/ansible-agentless-architecture/1796031481444-264416660.png)

*Connection reuse and pipelining cut most of the cost of agentless runs.*

---

## 7. Harsh's Patch, Replayed Properly

Here is the playbook Harsh used on the next advisory. It ran from a RHEL 9 jump server with the inventory and `ansible.cfg` above.

```yaml
- name: Patch OpenSSL on app and batch servers
  hosts: app:batch
  become: true
  serial: 20
  tasks:
    - name: Update OpenSSL packages
      ansible.builtin.dnf:
        name:
          - openssl
          - openssl-libs
        state: latest
        update_only: true

    - name: Check whether a reboot is needed
      ansible.builtin.command: needs-restarting -r
      register: restart_check
      changed_when: false
      failed_when: restart_check.rc not in [0, 1]

    - name: Reboot when the check says so
      ansible.builtin.reboot:
        reboot_timeout: 600
      when: restart_check.rc == 1
```

*`serial: 20` patches 20 servers at a time, so a bad package never hits the whole fleet at once. `needs-restarting -r` from dnf-utils exits with 1 when a reboot is needed.*

1. **Check reach:** `ansible all -m ping` confirms all 140 servers answer.
2. **Preview:** `ansible-playbook patch-openssl.yml --check` shows which hosts would change.
3. **Try one batch:** `--limit app01.corp.internal` runs on a single server first.
4. **Run for real:** the play goes through 120 app and batch servers in six batches of 20.
5. **Databases last:** the same playbook with `hosts: db` and `serial: 2` handles the 20 database servers gently.
6. **Read the recap:** every host shows failed=0, which becomes the audit evidence.

All 140 servers were patched in 26 minutes, and the security team approved the approach in one meeting because nothing new was installed or listening on any server.

---

## 8. Common Myths

**✅ Pros**

- Reality: Ansible still runs code on the server; it just copies it in and removes it each time.
- Reality: managed nodes still need SSH, Python 3 and a user with the right sudo rights.
- Reality: with forks, ControlPersist and pipelining, runs on hundreds of hosts are practical.
- Reality: continuous enforcement is possible by scheduling runs from cron, CI or AWX.

**❌ Cons**

- Myth: agentless means nothing ever runs on the managed server.
- Myth: agentless means a server needs no preparation at all.
- Myth: agentless tools are too slow for large fleets.
- Myth: without an agent, drift can never be corrected automatically.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Assuming every image has Python | Modules fail with rc 127 on minimal images | Bootstrap Python with the raw module or bake it into the image |
| Logging in as root with a password | One leaked password opens every server | Use a dedicated user, SSH keys and sudo |
| Turning off host key checking everywhere | Ansible can be tricked into a fake server | Keep it on and manage known_hosts properly |
| Leaving forks at 5 for a big fleet | Runs take far longer than needed | Raise forks and enable pipelining |
| Overriding ssh_args without ControlPersist | Every task does a full SSH handshake | Keep ControlMaster and ControlPersist in ssh_args |

---

## 10. Interview Questions on This Topic

Almost every Ansible interview starts here, because it is the design choice that sets Ansible apart.

| Question | What a strong answer includes |
|---|---|
| What does agentless mean in Ansible? | No daemon on managed nodes; SSH plus Python; code copied, run and removed |
| What do managed nodes need? | SSH server, Python 3, a user with key login and sudo |
| How does Ansible manage Windows or switches? | WinRM, PSRP or SSH for Windows; network_cli with modules on the control node |
| How do you speed up runs on many hosts? | forks, ControlPersist, pipelining, and serial for safe batches |
| What is the main security concern? | SSH keys and sudo are the trust boundary, so protect and rotate them |

#### A weak answer and a strong one

> Agentless means Ansible does not need anything installed on the servers, so it is easy to use.

> Agentless means there is no Ansible daemon on managed nodes. The control node connects over SSH, copies an AnsiballZ module into a temp folder, runs it with Python and deletes it. Targets still need SSH, Python 3 and a sudo user. On 140 RHEL servers I used forks of 20, pipelining and serial batches to patch OpenSSL in under half an hour.

The strong answer explains the actual mechanism, admits the real prerequisites and ends with a measured result from real work.

---

## 11. Try This Today

See the agentless cycle with your own eyes in about 20 minutes, for free.

- **Get a target:** run `multipass launch --name node1` or start a free tier Ubuntu instance on AWS.
- **Install Ansible:** on your machine run `pipx install --include-deps ansible`.
- **Before the run:** on the target run `ps aux | grep -i ansible` and see that nothing is there.
- **Run with detail:** `ansible all -i 'IP,' -u ubuntu -m ping -vvv` and find the PUT line and the rm line in the output.
- **After the run:** check `ls ~/.ansible/tmp` on the target and the process list again. Nothing is left running.

---

## 12. Key Takeaways

- Ansible is installed only on the control node; managed nodes run no agent and open no extra port.
- Each task is copied over SSH as an AnsiballZ file, run with Python, and then removed.
- Managed nodes still need SSH, Python 3 and a user with key login and sudo; the raw module bootstraps Python.
- Connection plugins extend the same idea to Windows, network devices and containers.
- forks, ControlPersist and pipelining make agentless runs fast on large fleets.
- Next up is **Push vs Pull Configuration Management**, which compares Ansible's push model with tools whose agents pull their configuration on a schedule.
