# SSH Communication

*Ansible › Ansible Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-ssh-communication

Harsh was the only DevOps engineer at a logistics startup in Pune that tracked about 9,000 trucks across Maharashtra and Gujarat. The tracking platform ran on 180 Ubuntu servers on AWS, all in private subnets behind one bastion host. Every Thursday night Harsh ran a patching playbook with 14 tasks: update packages, restart a few services, check the health endpoint. It took 52 minutes. Harsh sat through every minute of it, because the run often stopped halfway.

The failures were never in the playbook itself. Nine new servers from an Auto Scaling launch hung on a *yes/no* host key prompt. Four more came back `UNREACHABLE` because the bastion closed idle connections. One Thursday a team lead asked a simple question: why does a playbook that changes almost nothing take nearly an hour? Harsh did not know. The answer was not in Ansible's modules or YAML. It was in how Ansible talks SSH, and that is what this topic is about.

![Map of this topic. A black header node says SSH Communication and points to six parts. How a task travels, through SSH, a temp file and Python. Making runs fast, with three speed settings. Connection settings, in the inventory and ansible.cfg. Debugging failures, Harsh's 52 minute run. Keys and bastions, covering the agent, host keys and jump hosts. And interview questions, what they really ask.](../images/ansible-ssh-communication/1796031279851-896088724.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What SSH Communication Means in Ansible

> 💡 **In one line**
> 
> Ansible has no agent on the servers it manages, so for every Linux host it uses the normal OpenSSH client on the control node to log in, copy a small Python program, run it and read back a JSON result.

The machine where you run `ansible` or `ansible-playbook` is the **control node**. The servers it configures are **managed nodes**. Between them sits a **connection plugin**. For Linux the default is `ansible.builtin.ssh`, which calls the same `ssh`, `sftp` and `scp` binaries you use by hand. That is why your `~/.ssh/config`, your `ssh-agent` and your `known_hosts` file all affect Ansible.

Other connection plugins exist: `local` for the control node itself, `paramiko_ssh` for a pure Python client, and `winrm` or `psrp` for Windows. For almost every Linux fleet, it is plain OpenSSH on port 22.

---

## 2. What Happens When One Task Runs

A task is not one SSH command. Without any tuning, a single task on a single host goes through several steps, and each step is its own SSH or SFTP call.

![How one task travels, in two rows. Top row: the control node packs an AnsiballZ file, then an SSH session runs over a reused socket, highlighted in yellow, then a temp directory is created under ~/.ansible/tmp on the managed node. Bottom row: Python runs the module on the node, highlighted in yellow, checking state and making the change, and a JSON result comes back to the control node as ok, changed or failed, shown in black.](../images/ansible-ssh-communication/1796031280963-534553765.png)

*Pipelining removes the temp directory step by sending the module straight into Python over the open session.*

1. **Pack:** Ansible bundles the module and its helper code into one self contained file named `AnsiballZ_<module>.py`.
2. **Prepare:** it runs a small shell command over SSH to find the home directory and create a temp folder such as `~/.ansible/tmp/ansible-tmp-1764480121.53-4121-225107`.
3. **Copy:** it transfers the file with SFTP, falling back to SCP if needed (the `smart` transfer method).
4. **Run:** it executes the file with the node's Python, adding `sudo` if the task uses `become`.
5. **Clean up:** it deletes the temp folder and parses the JSON printed by the module.

You can watch every step with `-vvv`. The trimmed output below is from an Ubuntu 24.04 node; your paths and hashes will differ.

```bash
ansible app01 -m ansible.builtin.ping -vvv
```

*Three `v`s show connection details. Four show even more SSH debug lines.*

```plaintext
<10.20.3.11> ESTABLISH SSH CONNECTION FOR USER: deploy
<10.20.3.11> SSH: EXEC ssh -C -o ControlMaster=auto -o ControlPersist=60s -o 'IdentityFile="/home/harsh/.ssh/ansible_ed25519"' -o User="deploy" -o ConnectTimeout=10 -o 'ControlPath="/home/harsh/.ansible/cp/3f9a1c2b7d"' 10.20.3.11 '/bin/sh -c '"'"'echo ~deploy && sleep 0'"'"''
<10.20.3.11> (0, b'/home/deploy\n', b'')
<10.20.3.11> PUT /home/harsh/.ansible/tmp/ansible-local-4108u2/tmpq1x2 TO /home/deploy/.ansible/tmp/ansible-tmp-1764480121.53-4121-225107/AnsiballZ_ping.py
<10.20.3.11> SSH: EXEC sftp -b - -C -o ControlMaster=auto -o ControlPersist=60s ... '[10.20.3.11]'
<10.20.3.11> SSH: EXEC ssh ... '/bin/sh -c '"'"'/usr/bin/python3.12 /home/deploy/.ansible/tmp/ansible-tmp-1764480121.53-4121-225107/AnsiballZ_ping.py && sleep 0'"'"''
app01 | SUCCESS => {
    "ansible_facts": {
        "discovered_interpreter_python": "/usr/bin/python3.12"
    },
    "changed": false,
    "ping": "pong"
}
```

Count the calls: one to find the home folder, one to make the temp folder, one SFTP transfer, one to run and clean up. Multiply by 14 tasks and 180 hosts and you can see where Harsh's 52 minutes went.

---

## 3. Telling Ansible How to Connect

Connection details live in three places: inventory variables per host or group, `ansible.cfg` for project wide defaults, and command line flags for one off runs. Inventory variables win over `ansible.cfg`.

```yaml
all:
  children:
    app:
      hosts:
        app01:
          ansible_host: 10.20.3.11
        app02:
          ansible_host: 10.20.3.12
    worker:
      hosts:
        worker01:
          ansible_host: 10.20.4.21
          ansible_port: 2222
  vars:
    ansible_user: deploy
    ansible_ssh_private_key_file: ~/.ssh/ansible_ed25519
    ansible_ssh_common_args: -o ProxyJump=deploy@bastion.example.com
```

*inventory.yml. The name in the inventory can differ from the address Ansible dials, which comes from `ansible_host`.*

| Setting | Inventory variable | ansible.cfg key | CLI flag |
|---|---|---|---|
| Address to dial | ansible_host | none | none |
| Remote user | ansible_user | remote_user in [defaults] | -u deploy |
| Port | ansible_port | remote_port in [defaults] | none |
| Private key | ansible_ssh_private_key_file | private_key_file in [defaults] | --private-key |
| Extra SSH options | ansible_ssh_common_args | ssh_common_args in [ssh_connection] | --ssh-common-args |
| Connect timeout (default 10s) | ansible_ssh_timeout | timeout in [defaults] | -T 15 |
| Hosts at once (default 5) | none | forks in [defaults] | -f 30 |

Check that the inventory resolves the way you expect before you run anything against it.

```bash
ansible-inventory -i inventory.yml --host worker01
```

```plaintext
{
    "ansible_host": "10.20.4.21",
    "ansible_port": 2222,
    "ansible_ssh_common_args": "-o ProxyJump=deploy@bastion.example.com",
    "ansible_ssh_private_key_file": "~/.ssh/ansible_ed25519",
    "ansible_user": "deploy"
}
```

---

## 4. Keys, the Agent and Host Keys

Automation should use its own Ed25519 key pair, never an engineer's personal key, so it can be rotated or revoked without locking anyone out.

```bash
ssh-keygen -t ed25519 -C "ansible@control" -f ~/.ssh/ansible_ed25519
eval "$(ssh-agent -s)"
ssh-add ~/.ssh/ansible_ed25519
ssh-add -l
```

*Create a dedicated key, start an agent and load the key so you type the passphrase once per session.*

```plaintext
Agent pid 48213
Identity added: /home/harsh/.ssh/ansible_ed25519 (ansible@control)
256 SHA256:Xq3v9kTzL0wR7cJmP2aYbH5uN8eF1dG4sQ6iV0oK3lM ansible@control (ED25519)
```

On cloud servers the launch template or cloud-init places the public key. For a lab VM, `ssh-copy-id -i ~/.ssh/ansible_ed25519.pub deploy@10.20.3.11` appends it to `~/.ssh/authorized_keys`.

#### Host key checking

The first time OpenSSH meets a server, it asks you to trust that server's host key and saves it in `~/.ssh/known_hosts`. Ansible keeps `host_key_checking` on by default, so a brand new server makes the run wait at the same *yes/no* prompt. That is exactly what froze Harsh's Thursday run.

Many blog posts say to set `host_key_checking = False`. That turns off a real protection against a machine in the middle pretending to be your server. A better middle ground is OpenSSH's `accept-new` mode: it saves keys for hosts it has never seen, but still refuses a host whose key has *changed*.

---

## 5. Reaching Private Servers Through a Bastion

Most production servers have no public IP. You reach them through a bastion (jump) host. Because Ansible uses OpenSSH, the cleanest setup is often in `~/.ssh/config` on the control node, where both you and Ansible pick it up.

```plaintext
Host bastion
  HostName bastion.example.com
  User deploy
  IdentityFile ~/.ssh/ansible_ed25519

Host 10.20.*
  User deploy
  IdentityFile ~/.ssh/ansible_ed25519
  ProxyJump bastion
  StrictHostKeyChecking accept-new
  ServerAliveInterval 30
```

*~/.ssh/config. `ProxyJump` tunnels through the bastion, and `ServerAliveInterval` stops idle connections being dropped.*

![Path of an Ansible run through a bastion, top to bottom. The control node, a CI runner with forks set to 30, opens a ControlMaster socket under ~/.ansible/cp that is kept for 300 seconds, highlighted in yellow. Connections go to the bastion host in the public subnet on port 22. From the bastion they reach app01 to app120 and the worker and db nodes, both in a private subnet. Both lead to the outcome in black: one SSH login per host, reused by every task.](../images/ansible-ssh-communication/1796031282261-713532311.png)

*The bastion only forwards traffic. Ansible still logs in to every private host with its own key.*

On a shared CI runner where you cannot edit `~/.ssh/config`, use `ansible_ssh_common_args` in the inventory as shown in section 3.

---

## 6. Making Runs Fast

Three settings decide most of the speed of a run, and you usually want all three.

| Setting | What it removes | Default | Typical production value |
|---|---|---|---|
| ControlPersist | A full SSH handshake for every call | 60s via ssh_args | 300s, longer for slow tasks |
| Pipelining | Temp folder, SFTP copy and cleanup calls | False | True |
| Forks | Waiting on hosts one small batch at a time | 5 | 20 to 50, based on control node CPU |

```plaintext
[defaults]
inventory = inventory.yml
forks = 30
timeout = 15

[ssh_connection]
ssh_args = -C -o ControlMaster=auto -o ControlPersist=300s -o ServerAliveInterval=30
pipelining = True
```

*ansible.cfg in the project folder. Setting `ssh_args` replaces the default, so keep the ControlMaster options in it.*

- **ControlMaster and ControlPersist:** the first call to a host opens a master connection and leaves a socket in `~/.ansible/cp`. Later calls ride on that socket with no new key exchange, which saves hundreds of milliseconds each, more through a bastion.
- **Pipelining:** Ansible pipes the module straight into `python3` on the node over the open session, so one task needs one SSH call. Modules like `copy` and `template` still transfer their files.
- **Forks:** how many hosts are worked on in parallel. Each fork is a process on the control node, so a 2 vCPU runner will struggle with 200 forks.

> **Note**
> 
> Pipelining with `become` fails if the node's sudoers file has `Defaults requiretty`. Modern Ubuntu, Debian, RHEL 9 and Amazon Linux 2023 do not set it, but some old hardened images do. Check with `sudo grep requiretty /etc/sudoers /etc/sudoers.d/*`.

Confirm what Ansible actually picked up with `ansible-config dump --only-changed`. Running it in Harsh's project folder prints this:

```plaintext
CONFIG_FILE() = /home/harsh/patching/ansible.cfg
DEFAULT_FORKS(/home/harsh/patching/ansible.cfg) = 30
DEFAULT_HOST_LIST(/home/harsh/patching/ansible.cfg) = ['/home/harsh/patching/inventory.yml']
DEFAULT_TIMEOUT(/home/harsh/patching/ansible.cfg) = 15
```

---

## 7. Debugging Connection Failures

When a host fails before any task runs, the problem is almost always network, user, key or host key. Ansible prints the SSH error it got. These are the real messages you will see.

```plaintext
worker07 | UNREACHABLE! => {
    "changed": false,
    "msg": "Failed to connect to the host via ssh: ssh: connect to host 10.20.4.27 port 22: Connection timed out",
    "unreachable": true
}
app44 | UNREACHABLE! => {
    "changed": false,
    "msg": "Failed to connect to the host via ssh: deploy@10.20.3.54: Permission denied (publickey).",
    "unreachable": true
}
```

| Error text | Usual cause | First check |
|---|---|---|
| Connection timed out | Security group, NACL or firewall blocks port 22, or wrong IP | nc -zv 10.20.4.27 22 from the bastion |
| Permission denied (publickey) | Wrong user, wrong key, or key not in authorized_keys | ssh -i the same key as the same user by hand |
| Host key verification failed | Server was rebuilt and its host key changed | ssh-keygen -R the host, then verify the new key |
| Shared connection to x closed | Connection dropped mid task, often an idle bastion | ServerAliveInterval and a longer ControlPersist |

If plain `ssh` with the same user and key fails, Ansible will fail too, so reproduce outside Ansible first.

```bash
ssh -vvv -i ~/.ssh/ansible_ed25519 -J deploy@bastion.example.com deploy@10.20.3.54 true
```

*`-J` is the command line form of ProxyJump. The command `true` just tests the login.*

```plaintext
debug1: Offering public key: /home/harsh/.ssh/ansible_ed25519 ED25519 SHA256:Xq3v9kTzL0wR7cJmP2aYbH5uN8eF1dG4sQ6iV0oK3lM explicit
debug1: Authentications that can continue: publickey
debug1: No more authentication methods to try.
deploy@10.20.3.54: Permission denied (publickey).
```

The key was offered and refused, so it is missing from that node's `authorized_keys`. app44 came from an older launch template.

---

## 8. Harsh's Thursday Run, Fixed Properly

Harsh spent one afternoon on the connection layer and did not change a single task in the playbook.

1. **Dedicated key:** created `ansible_ed25519` and added it to the launch template so every new server trusts it from boot.
2. **One SSH config:** added the bastion block with `ProxyJump`, `accept-new` and `ServerAliveInterval 30`.
3. **Reuse connections:** raised ControlPersist to 300 seconds in `ansible.cfg`.
4. **Pipelining on:** checked that no image had `requiretty`, then set `pipelining = True`.
5. **More forks:** moved from 5 to 30 forks on a 4 vCPU runner and watched CPU stay under 60%.
6. **Prove it:** ran `ansible all -m ansible.builtin.ping` before the real playbook so connection problems show up in seconds.

```bash
time ansible-playbook -i inventory.yml patch.yml
```

```plaintext
PLAY RECAP *********************************************************************
app01      : ok=14   changed=3    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
...
worker24   : ok=14   changed=3    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0

real	7m41s
user	9m12s
sys	2m03s
```

> 💡 **What changed**
> 
> The 14 tasks and 180 servers stayed the same. The number of SSH round trips dropped from several per task to roughly one, every host reused a single login, and 30 hosts moved together instead of 5. A 52 minute babysitting job became an 8 minute run with zero unreachable hosts.

---

## 9. Common Myths and Beginner Mistakes

**✅ Pros**

- Reality: Ansible uses your normal OpenSSH client, so ~/.ssh/config and ssh-agent apply to it.
- Reality: accept-new keeps host key protection and still lets new servers join without a prompt.
- Reality: most slow runs are connection overhead, fixed by ControlPersist, pipelining and forks.
- Reality: Python is still needed on the node for most modules; only raw and script work without it.

**❌ Cons**

- Myth: Ansible has its own secret protocol that ignores your SSH setup.
- Myth: you must set host_key_checking to False to automate new servers.
- Myth: a slow playbook means the modules themselves are slow.
- Myth: agentless means nothing at all is needed on the managed node.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using a personal key for automation | Leaving the team means breaking every pipeline | Use a dedicated automation key and rotate it |
| Setting ssh_args without ControlMaster | Connection reuse silently turns off | Copy the default options into your ssh_args |
| Disabling host key checking globally | A spoofed server would be trusted without a word | Use StrictHostKeyChecking accept-new |
| Debugging inside the playbook first | You chase YAML when the real issue is the network | Run plain ssh with the same user and key |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How does Ansible reach a Linux host? | ssh connection plugin, OpenSSH client, module copied and run with Python, JSON back |
| What is pipelining? | Module piped into Python over the session, fewer SSH calls, requiretty caveat |
| What does ControlPersist do? | Keeps a master connection socket open so later calls skip the handshake |
| How do you manage hosts behind a bastion? | ProxyJump in ~/.ssh/config or ansible_ssh_common_args |
| A host shows UNREACHABLE. What next? | Read the SSH error, reproduce with plain ssh -vvv, check port, user and key |

#### A weak answer and a strong one

> Ansible uses SSH to connect to servers, so you just need SSH access and it works.

> Ansible's default ssh plugin drives the OpenSSH client, so ssh config, agent and known_hosts all apply. Each task normally means a few SSH calls to make a temp folder, copy the AnsiballZ file and run it. I enable pipelining and a longer ControlPersist to cut that to about one call, and raise forks. On our 180 node fleet behind a bastion that took a patch run from 52 minutes to under 8.

The strong answer explains the mechanism, names the exact settings and ends with a measured result the interviewer can dig into.

---

## 11. Try This Today

You can do all of this for free in about 30 minutes.

- **Get two nodes:** launch two free tier Ubuntu instances on AWS, or two Multipass VMs on your laptop.
- **Set up a key:** create `ansible_ed25519`, load it into `ssh-agent` and add the public key to both nodes.
- **Measure the baseline:** write a playbook with 10 `ansible.builtin.command: uptime` tasks and time it with `time ansible-playbook`.
- **Tune it:** add the `ansible.cfg` from section 6, run again and compare the times.
- **Watch it:** run one task with `-vvv` before and after pipelining and count the `SSH: EXEC` lines.

---

## 12. Key Takeaways

- Ansible's default connection plugin uses the OpenSSH client, so normal SSH config, keys and known_hosts all apply.
- Without tuning, each task costs several SSH and SFTP calls: find home, make temp folder, copy AnsiballZ file, run, clean up.
- ControlPersist reuses one login per host, pipelining cuts each task to about one call, and forks sets parallelism.
- Use a dedicated Ed25519 key, ProxyJump for bastions and accept-new instead of turning host key checking off.
- When a host is UNREACHABLE, reproduce with plain ssh -vvv using the same user, key and jump host.
- Next up is **Modules**, which looks at the small Python programs that actually travel over this SSH channel and how they decide whether to change anything.
