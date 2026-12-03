# Managed Nodes

*Ansible › Ansible Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-managed-nodes

Yuvan was an SRE at a logistics company in Gurugram that had just bought a smaller delivery startup. Overnight the fleet grew to 96 servers: 62 Ubuntu 24.04 machines, 24 older RHEL 8 machines from the startup, 6 Windows Server 2022 boxes running a billing tool, and 4 new Ubuntu servers launched that morning. The security team wanted the company's SSH and firewall baseline on every one of them by Friday.

Yuvan had a good baseline playbook and a fast control node. The first run against all 96 servers took 4 minutes and ended with 34 hosts in red. The 24 RHEL 8 machines failed with a Python version error. The 6 Windows boxes were unreachable over SSH. The 4 new servers rejected the SSH key, and when Yuvan fixed that by hand, they stopped again with `Missing sudo password`. Fixing it host by host took 3 and a half hours.

The playbook was fine. The servers were not ready to be managed. This lesson is about the other side of every Ansible run: the **managed node**.

![Map of this topic. At the top is Managed Nodes. Below it, inside a dashed box, are six parts. First row: what it is, the servers being changed. What it needs, SSH, Python and a user. Python on targets, discovery and old systems. Second row: users, keys and sudo, login and become. New nodes, ready from first boot. And interview questions, what they ask.](../images/ansible-managed-nodes/1796031905057-59334580.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Managed Node Is

> 💡 **In one line**
> 
> A managed node is any server, VM, container or network device that Ansible connects to and configures from the control node; Ansible itself is never installed on it, and it is also called a host or a target.

Every machine in your inventory is a managed node. During a run it does no planning at all. The control node logs in, sends a small piece of module code, the node runs it and replies with JSON saying ok, changed or failed. When the run ends, nothing from Ansible stays running on the node.

That is why onboarding a server can be as simple as adding one line to the inventory. But it only works if the node already meets a few requirements, and most real failures happen when one of them is missing.

---

## 2. What a Managed Node Needs

| Requirement | Linux node | Why it matters |
|---|---|---|
| Network path | TCP port 22 open from the control node | No connection, no run; you get UNREACHABLE |
| SSH server | sshd running and accepting key login | This is how every task arrives |
| A login user | A dedicated account such as `ansible` with the control node's public key | Keeps automation separate from human logins |
| Privilege | sudo rights for that user | Installing packages and editing /etc needs root |
| Python | Python 3.9 or newer for current ansible-core releases | Most modules are Python programs that run on the node |
| Temp space | A writable home folder for `~/.ansible/tmp` | Module files are copied here before they run |

Notice what is missing from the list: no Ansible package, no agent, no extra open port. That is the agentless design you met earlier, seen from the server's side.

---

## 3. What Happens on the Node During a Task

![What one task needs on a Linux managed node, top to bottom. The control node sends the task, shown in black. sshd on port 22 accepts the key. Ansible logs in as the ansible user, a normal user. sudo is used for become, so root is used only when asked, highlighted in yellow. Finally python3 runs the module and the JSON result goes back, highlighted in yellow.](../images/ansible-managed-nodes/1796031906354-43485582.png)

*Every link in this chain must work, or the task fails at that step.*

Each step fails in its own way, and the error tells you which link broke.

| Broken link | What you see |
|---|---|
| Port 22 blocked or host down | `UNREACHABLE!` with `Connection timed out` |
| Key not in authorized_keys | `UNREACHABLE!` with `Permission denied (publickey)` |
| User has no passwordless sudo | `FAILED!` with `Missing sudo password` |
| Python missing or too old | `FAILED!` with a Python or interpreter message |

Here is what Yuvan saw on one of the new servers. The output is from ansible-core 2.21 against an Ubuntu 24.04 host; your addresses will differ.

```plaintext
web-new-02 | UNREACHABLE! => {
    "changed": false,
    "msg": "Failed to connect to the host via ssh: ansible@10.20.4.17: Permission denied (publickey).",
    "unreachable": true
}
```

> **Note**
> 
> UNREACHABLE means Ansible never got a working session, so look at the network, sshd and keys. FAILED means it logged in and something on the node went wrong, so look at sudo, Python or the task itself.

---

## 4. Python on the Target: Discovery and Old Systems

You rarely tell Ansible where Python is. By default it runs **interpreter discovery**: it checks the node for a list of known names such as `python3.12`, `python3.11` and `/usr/bin/python3`, and uses the first good one. You can see the result in the `setup` module's facts.

```bash
ansible web01 -m ansible.builtin.setup -a 'filter=ansible_distribution*'
```

*Facts are details Ansible gathers from the node: OS, IPs, memory, disks. The filter keeps the output short.*

```plaintext
web01 | SUCCESS => {
    "ansible_facts": {
        "ansible_distribution": "Ubuntu",
        "ansible_distribution_file_parsed": true,
        "ansible_distribution_file_path": "/etc/os-release",
        "ansible_distribution_file_variety": "Debian",
        "ansible_distribution_major_version": "24",
        "ansible_distribution_release": "noble",
        "ansible_distribution_version": "24.04"
    },
    "changed": false
}
```

*Trimmed output from an Ubuntu 24.04 node.*

The RHEL 8 machines were the problem. Their built in Python is 3.6, and current ansible-core needs at least 3.9 on the target. The tasks failed with a message like this:

```plaintext
rhel8-app03 | FAILED! => {
    "changed": false,
    "msg": "Ansible requires Python 3.9 or newer on the target. Current version: 3.6.8 (default, Jan  5 2024, 09:14:44) [GCC 8.5.0 20210514 (Red Hat 8.5.0-20)]"
}
```

The fix has two parts. First, install a newer Python with the `raw` module, which sends a plain shell command over SSH and needs no Python at all. RHEL 8.10 ships `python3.12` in its AppStream repository. Second, point Ansible at it with `ansible_python_interpreter` for that group.

```yaml
---
- name: Bootstrap Python on RHEL 8 nodes
  hosts: rhel8
  gather_facts: false
  become: true
  tasks:
    - name: Install Python 3.12 without needing Python
      ansible.builtin.raw: dnf install -y python3.12
      register: py_install
      changed_when: "'Nothing to do' not in py_install.stdout"
```

*bootstrap-python.yml. `gather_facts: false` matters, because fact gathering itself needs Python.*

```yaml
---
ansible_python_interpreter: /usr/bin/python3.12
```

*group_vars/rhel8.yml. Every host in the rhel8 group now uses this interpreter.*

---

## 5. Users, Keys and sudo

A clean managed node has one account just for automation. People log in with their own accounts, and Ansible logs in as `ansible`. That way logs show clearly what a person did and what automation did, and you can revoke one without touching the other.

- **Key login:** the control node's public key goes in `/home/ansible/.ssh/authorized_keys`. Password login stays off.
- **become:** Ansible's word for running a task as another user, root by default, using sudo. You turn it on with `become: true` in a play or task.
- **Passwordless sudo:** a sudoers rule like `ansible ALL=(ALL) NOPASSWD:ALL` lets unattended runs use sudo. If your policy needs a password, run with `--ask-become-pass` or store it in Ansible Vault.

> 💡 **Least privilege still applies**
> 
> The ansible user can do whatever its sudo rule allows on every node that trusts the key. Use a separate key per environment, keep production keys only on the production control node, and restrict which source addresses can log in as ansible, for example with a security group that allows port 22 only from the control node.

---

## 6. Preparing New Nodes with cloud-init

The 4 new servers failed because nobody had created the ansible user on them. The fix is to make every new server manageable from its first boot. On AWS, Azure, GCP and most clouds, the user data you pass at launch is read by **cloud-init**.

```yaml
#cloud-config
users:
  - default
  - name: ansible
    shell: /bin/bash
    lock_passwd: true
    sudo: "ALL=(ALL) NOPASSWD:ALL"
    ssh_authorized_keys:
      - ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIK7f2Lq9vXr0yT3c8hJm4wQeZpN1sDuG5bVaKoR6tYxE ansible@ansible-ctl-01
packages:
  - python3
package_update: true
```

*User data for a new Ubuntu server. `default` keeps the normal cloud user; the second entry adds the automation account with key login and sudo.*

The first line, `#cloud-config`, is required; without it cloud-init does not treat the file as config. Once a server boots with this, the first Ansible run works without anyone logging in by hand.

---

## 7. Not Every Node Is a Linux Server

Managed nodes can be Windows servers and network devices too. Ansible changes how it talks to them through the `ansible_connection` variable.

![How Ansible handles three kinds of managed node. At the top, in black: what kind of node? Three branches below it. Linux or Unix uses the ssh connection, and the module runs on the node with Python 3. Windows uses winrm, psrp or ssh, and the module runs on the node with PowerShell. A switch or router uses network_cli, and the module runs on the control node and sends CLI commands. The three results are highlighted in yellow.](../images/ansible-managed-nodes/1796031908244-991171595.png)

*Where the module code runs depends on the kind of node.*

| Node type | Connection settings | What the node needs |
|---|---|---|
| Linux or Unix | `ansible_connection: ssh` (the default) | sshd, Python 3.9 or newer, a user with sudo |
| Windows Server | `winrm` on port 5985 or 5986, `psrp`, or `ssh` with `ansible_shell_type: powershell` | WinRM or OpenSSH enabled, PowerShell |
| Network device | `ansible.netcommon.network_cli` with `ansible_network_os` such as `cisco.ios.ios` | SSH access to the device CLI, no Python |

```yaml
---
ansible_connection: winrm
ansible_port: 5986
ansible_winrm_transport: ntlm
ansible_winrm_server_cert_validation: validate
```

*group_vars/windows.yml for Yuvan's 6 billing servers. Windows tasks use modules from the `ansible.windows` collection, not the Linux ones.*

---

## 8. Yuvan's Baseline, Replayed Properly

Yuvan turned the painful afternoon into a short checklist that every node now passes before the baseline runs.

1. **Launch ready:** new Linux servers boot with the cloud-init user data above.
2. **Fix old Python:** run `bootstrap-python.yml` once on the rhel8 group and set `ansible_python_interpreter` in its group_vars.
3. **Right connection:** the windows group gets WinRM settings and its own Windows baseline playbook.
4. **Prove reach:** `ansible linux -m ansible.builtin.ping` must show SUCCESS for every Linux node.
5. **Prove sudo:** `ansible linux -b -m ansible.builtin.command -a 'id -u'` must print 0 everywhere.
6. **Then run the baseline** with `--check --diff` first, and for real after review.

```bash
ansible-playbook bootstrap-python.yml
ansible linux -m ansible.builtin.ping -o
ansible linux -b -m ansible.builtin.command -a 'id -u' -o
ansible-playbook baseline.yml --limit linux --check --diff
```

*`-o` prints one line per host, which is easier to scan across 90 servers.*

```plaintext
web01 | SUCCESS => {"changed": false,"ping": "pong"}
web02 | SUCCESS => {"changed": false,"ping": "pong"}
rhel8-app03 | SUCCESS => {"changed": false,"ping": "pong"}
web-new-02 | CHANGED | rc=0 | (stdout) 0
```

*A few lines from each check, trimmed. The command module always reports CHANGED unless you tell it otherwise.*

The next Friday the baseline ran against all 90 Linux servers in 9 minutes with zero red hosts, and the 6 Windows boxes passed their own playbook right after. Nobody had to log in to a single server by hand.

---

## 9. Myths and Beginner Mistakes

**✅ Pros**

- Reality: managed nodes need SSH, Python and a user, but never Ansible itself.
- Reality: raw works without Python, which is how you bootstrap an old or minimal node.
- Reality: Windows and network devices are managed nodes too, with different connections.
- Reality: ping logs in and runs Python, so it tests far more than the network.

**❌ Cons**

- Myth: every managed node needs Ansible installed to receive tasks.
- Myth: a node without Python can never be managed by Ansible.
- Myth: only Linux servers can be managed nodes.
- Myth: the ping module just sends an ICMP ping like the ping command.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Assuming every distro has a new enough Python | Old targets fail with a Python version error | Check with raw, install a newer Python, set ansible_python_interpreter |
| Gathering facts on a node with no Python | The play fails before the first task | Use gather_facts: false in the bootstrap play |
| Using a shared human account for automation | No clear audit trail; revoking access breaks people | Create a dedicated ansible user |
| Treating UNREACHABLE like FAILED | Hours spent debugging the wrong layer | UNREACHABLE is network, sshd or keys; FAILED is on the node |
| Pointing SSH at Windows hosts by default | All Windows hosts are unreachable | Set ansible_connection per group |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does a managed node need? | SSH access, Python 3.9 or newer for most modules, a user with sudo, temp space |
| How do you manage a node with no Python? | raw module to install Python, gather_facts off, then normal modules |
| UNREACHABLE vs FAILED? | Connection problem versus a problem after login, such as sudo or the module |
| How are Windows nodes managed? | WinRM, PSRP or SSH with PowerShell, ansible.windows modules |
| How do you onboard new servers safely? | cloud-init user, key login only, scoped sudo, port 22 open only from the control node |

#### A weak answer and a strong one

> Managed nodes are the servers Ansible controls. They just need SSH.

> A managed node is any host in the inventory that Ansible configures without an agent. A Linux node needs sshd reachable from the control node, a dedicated user with key login and sudo, and Python 3.9 or newer for most modules. Windows uses WinRM or SSH with PowerShell, and network devices run modules on the control node. When we inherited RHEL 8 servers with Python 3.6, I used raw to install python3.12 and set ansible_python_interpreter for that group.

The strong answer lists real requirements, shows that different node types work differently and ends with a fix the candidate actually made.

---

## 11. Try This Today

Turn a fresh VM into a managed node in about 20 minutes. Everything here is free.

- **Create a node:** launch an Ubuntu VM with Multipass, VirtualBox or a free tier cloud instance, passing the cloud-init file from section 6 with your own public key.
- **Add it to an inventory:** a one line `hosts.ini` with its IP address and `ansible_user=ansible`.
- **Test each link:** run `ansible all -i hosts.ini -m ansible.builtin.ping`, then the same with `-b -m ansible.builtin.command -a 'id -u'`.
- **Break it on purpose:** remove the key from authorized_keys and read the UNREACHABLE error, then remove the sudo rule and read the FAILED error.

---

## 12. Key Takeaways

- A managed node is any host Ansible configures; Ansible itself is never installed on it.
- Linux nodes need SSH, a dedicated user with sudo and Python 3.9 or newer for most modules.
- UNREACHABLE points to network, sshd or keys; FAILED points to something after login.
- raw plus gather_facts: false bootstraps nodes with missing or old Python.
- cloud-init can make every new server manageable from its first boot.
- Next up is **Inventory**, which shows how Ansible knows which managed nodes exist, how they are grouped and how to reach each one.
