# SSH Problems

*Ansible › Troubleshooting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-ssh-problems

Esha was the only DevOps engineer on the night shift at a logistics company in Hyderabad. Every Saturday from 1 AM to 3 AM, an Ansible playbook patched 48 Linux servers on AWS that ran route planning and driver tracking. For months the run took 25 minutes and ended with a clean recap. That week the platform team had rebuilt 12 of those servers on Amazon Linux 2023 and put four of them behind a locked down security group. Nobody told the patching playbook.

At 1:07 AM the recap showed 36 hosts green and 12 marked `unreachable=1`. Esha tried rerunning, then switched off host key checking, then tried a password, then searched forums. Each fix seemed to change the error without making it go away. At 3 AM the window closed with 12 servers still unpatched, including the ones holding an urgent OpenSSL update. They stayed exposed for another week, and the Monday review was not a comfortable meeting.

The painful part is that the 12 failures had only three causes, and each one was printed clearly in the error text. This lesson shows how to read those errors, reproduce them outside Ansible and fix them so they stay fixed.

![Map of this topic. A black header node reads SSH Problems and points to six parts. UNREACHABLE vs FAILED: which layer broke. Read the error text: timeout, denied, host key. How Ansible uses SSH: the ssh client underneath. Esha's 12 silent servers: one Saturday window. Fixes that last: users, keys, bastions. Interview questions: what they really ask.](../images/ansible-ssh-problems/1796032401477-30001671.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an SSH Problem Looks Like in Ansible

> 💡 **In one line**
> 
> An Ansible SSH problem is any failure where the control node cannot open or authenticate an SSH session to a managed node, so no task runs at all and the host is reported as `UNREACHABLE` instead of `FAILED`.

That difference matters more than anything else in this lesson. **FAILED** means Ansible connected, ran a module and the module reported an error, like a package that does not exist. **UNREACHABLE** means Ansible never got that far. The playbook, the roles and the variables you spent hours on were never even read by that host.

This is what the recap from Esha's run looked like on the control node. Twelve lines like the first one, 36 like the second.

```plaintext
fatal: [10.20.4.17]: UNREACHABLE! => {"changed": false, "msg": "Failed to connect to the host via ssh: ssh: connect to host 10.20.4.17 port 22: Connection timed out", "unreachable": true}

PLAY RECAP *********************************************************************
10.20.4.17                 : ok=0    changed=0    unreachable=1    failed=0    skipped=0    rescued=0    ignored=0
app07.hyd.internal         : ok=9    changed=3    unreachable=0    failed=0    skipped=1    rescued=0    ignored=0
```

Once a host is unreachable, Ansible drops it from the rest of the play. That is why `ok=0`: not a single task ran on it.

---

## 2. How Ansible Connects Over SSH

Ansible does not have its own SSH engine for Linux hosts. The default `ssh` connection plugin builds a command line and runs the same OpenSSH client you use by hand. So almost every SSH problem in Ansible is really an OpenSSH problem with extra steps.

![Connection path in two rows. First row from left to right: ansible-playbook reads the inventory and ansible.cfg, then the OpenSSH client is called with user, key, port and extra arguments, highlighted in yellow, then an optional bastion host reached through ProxyJump. Second row: sshd on the target checks the host key and then the login, highlighted in yellow, and finally the module runs in Python and a JSON result comes back, shown in black.](../images/ansible-ssh-problems/1796032402496-446986022.png)

*Every hop in this path is a place where an SSH problem can start.*

Ansible decides what to pass to ssh from these connection variables. They can live in the inventory, in `group_vars`, in `host_vars` or on the command line.

| Variable | What it controls | Default if unset |
|---|---|---|
| ansible_host | The real address to connect to | The inventory name itself |
| ansible_port | The SSH port | 22 |
| ansible_user | The login user | Your local user, or the User in ~/.ssh/config |
| ansible_ssh_private_key_file | The private key to offer | Keys from ssh-agent and ~/.ssh |
| ansible_ssh_common_args | Extra ssh options such as ProxyJump | None |

> **Note**
> 
> Your `~/.ssh/config` still applies, because Ansible runs the normal ssh client. A `Host` block there can quietly change the user, port or key, so check it whenever Ansible and your own ssh disagree.

---

## 3. Read the Error Before Touching Anything

Esha's biggest mistake was changing settings before reading the message. The `msg` field of an unreachable host almost always tells you which of three families you are in.

![Decision flow. A black node says host is UNREACHABLE, read the msg text first. It branches into three white nodes. Timed out or refused points to network, port or sshd, and leads to the yellow step nc -zv host 22, then firewall or ProxyJump. Permission denied points to user, key or agent, and leads to the yellow step ssh -v as that user, then fix user or key. Host key failed points to the known_hosts entry, and leads to the yellow step ssh-keygen -R host, verify, then rescan.](../images/ansible-ssh-problems/1796032403305-986954395.png)

*Three families of errors, three different first commands.*

| Text in msg | What it really means | First thing to check |
|---|---|---|
| Connection timed out | Packets are dropped; nothing answered on the port | Security group, firewall, routing, wrong IP |
| Connection refused | The host answered but nothing listens on that port | sshd stopped, or SSH on a different port |
| Could not resolve hostname | DNS lookup failed for the inventory name | Typo, or set ansible_host to an IP |
| Permission denied (publickey) | sshd rejected the user and key you offered | ansible_user, key file, authorized_keys |
| Host key verification failed | The server's host key is unknown or has changed | known_hosts entry for that address |
| Too many authentication failures | Your agent offered too many keys before the right one | IdentitiesOnly=yes with one key |

---

## 4. Reproduce It With Verbose Output and Plain SSH

Two commands narrow almost every case down in under five minutes. First, ask Ansible to show the exact ssh command it ran. Three `v` flags print the command; four also pass `-vvv` to ssh itself.

```bash
ansible 10.20.4.15 -m ansible.builtin.ping -vvv
```

*Target one bad host with the ping module, which needs only a working login and Python.*

From Esha's control node, an Ubuntu 24.04 EC2 instance, the important lines looked like this. The exact options vary a little between Ansible versions.

```plaintext
<10.20.4.15> ESTABLISH SSH CONNECTION FOR USER: ubuntu
<10.20.4.15> SSH: EXEC ssh -C -o ControlMaster=auto -o ControlPersist=60s -o KbdInteractiveAuthentication=no -o PreferredAuthentications=gssapi-with-mic,gssapi-keyex,hostbased,publickey -o PasswordAuthentication=no -o 'User="ubuntu"' -o ConnectTimeout=10 -o 'ControlPath="/home/esha/.ansible/cp/6c1d0e9a4f"' 10.20.4.15 '/bin/sh -c '"'"'echo ~ubuntu && sleep 0'"'"''
<10.20.4.15> (255, b'', b'ubuntu@10.20.4.15: Permission denied (publickey,gssapi-keyex,gssapi-with-mic).\r\n')
10.20.4.15 | UNREACHABLE! => {
    "changed": false,
    "msg": "Failed to connect to the host via ssh: ubuntu@10.20.4.15: Permission denied (publickey,gssapi-keyex,gssapi-with-mic).",
    "unreachable": true
}
```

The first line already gives it away: Ansible logged in as `ubuntu`, but the rebuilt server runs Amazon Linux 2023, where the default user is `ec2-user`. To confirm without Ansible in the way, run the same login by hand with the same user, key and port.

```bash
ssh -v -i ~/.ssh/patching.pem -o IdentitiesOnly=yes -p 22 ubuntu@10.20.4.15
```

*Use exactly what Ansible uses. A manual test with a different user or key proves nothing.*

```plaintext
debug1: Connecting to 10.20.4.15 [10.20.4.15] port 22.
debug1: Connection established.
debug1: Authenticating to 10.20.4.15:22 as 'ubuntu'
debug1: Authentications that can continue: publickey,gssapi-keyex,gssapi-with-mic
debug1: Offering public key: /home/esha/.ssh/patching.pem RSA SHA256:q8Zt3kWm9xV2pLr7cN4bJd1hYf6sTe0aUoGi5RwKvXc explicit
debug1: Authentications that can continue: publickey,gssapi-keyex,gssapi-with-mic
debug1: No more authentication methods to try.
ubuntu@10.20.4.15: Permission denied (publickey,gssapi-keyex,gssapi-with-mic).
```

The connection was established, so the network is fine. The key was offered and refused for that user. Rerunning the same command as `ec2-user` logged straight in. Plain ssh failing the same way tells you the problem sits below Ansible; plain ssh working while Ansible fails points at your inventory, `ansible.cfg` or `~/.ssh/config`.

---

## 5. Fixing Network, Login and Host Key Failures

#### Timeouts and refused connections

A timeout means nothing answered at all. Before blaming keys, check the port with netcat from the control node. This small loop checks all 12 rebuilt servers at once.

```bash
#!/usr/bin/env bash
set -euo pipefail

for ip in 10.20.4.{11..22}; do
  if nc -z -w 3 "$ip" 22 2>/dev/null; then
    echo "$ip port 22 open"
  else
    echo "$ip port 22 closed or filtered"
  fi
done
```

*check-ssh-port.sh. It only opens a TCP connection, so it is safe on production.*

```plaintext
10.20.4.11 port 22 open
10.20.4.12 port 22 open
10.20.4.13 port 22 open
10.20.4.14 port 22 open
10.20.4.15 port 22 open
10.20.4.16 port 22 open
10.20.4.17 port 22 closed or filtered
10.20.4.18 port 22 closed or filtered
10.20.4.19 port 22 closed or filtered
10.20.4.20 port 22 closed or filtered
10.20.4.21 port 22 open
10.20.4.22 port 22 open
```

The four filtered hosts were the ones behind the locked down security group, which only allowed SSH from the bastion. No key change could ever fix that. For a refused connection instead, log in through your cloud console or Systems Manager and check `systemctl status ssh` on Ubuntu or `systemctl status sshd` on Amazon Linux and RHEL.

#### Wrong user or wrong key

Default users differ by image: `ubuntu` on Ubuntu, `ec2-user` on Amazon Linux and RHEL on AWS, `admin` on Debian. Set `ansible_user` per group, never once globally for a mixed fleet. Also check the key file: OpenSSH refuses a private key that others can read and prints *UNPROTECTED PRIVATE KEY FILE*. Fix it with `chmod 600 ~/.ssh/patching.pem`.

#### Changed host keys

Three rebuilt servers kept their old private IPs, so their new host keys did not match the old lines in `known_hosts`. OpenSSH stopped with *REMOTE HOST IDENTIFICATION HAS CHANGED*, exactly as it should. The right fix removes the stale entry and adds the new key after checking its fingerprint against the one from your image build or cloud console.

```bash
ssh-keygen -R 10.20.4.12
ssh-keyscan -t ed25519 10.20.4.12 2>/dev/null | ssh-keygen -lf -
ssh-keyscan -t ed25519 10.20.4.12 >> ~/.ssh/known_hosts
```

*Remove the old line, print the new fingerprint to compare, then trust it.*

```plaintext
# Host 10.20.4.12 found: line 23
/home/esha/.ssh/known_hosts updated.
Original contents retained as /home/esha/.ssh/known_hosts.old
256 SHA256:Xw4nD2fQ7kLb1vRz9mHs3TcY8pJ0eGuA6iKoNq5WtBE 10.20.4.12 (ED25519)
```

---

## 6. Bastions, Timeouts and ansible.cfg

The four locked down hosts had to be reached through the bastion, as the security team intended. Esha moved the rebuilt servers into their own inventory group with the right user, key and jump host.

```yaml
all:
  children:
    ubuntu_servers:
      hosts:
        app[01:36].hyd.internal:
      vars:
        ansible_user: ubuntu
    al2023_servers:
      hosts:
        10.20.4.[11:22]:
      vars:
        ansible_user: ec2-user
        ansible_ssh_private_key_file: ~/.ssh/patching.pem
        ansible_ssh_common_args: "-o ProxyJump=esha@bastion.hyd.example.in -o IdentitiesOnly=yes"
```

*inventory.yml. ProxyJump sends the SSH session through the bastion; IdentitiesOnly stops the agent offering every key it holds.*

A few settings in `ansible.cfg` make SSH behaviour predictable for the whole team.

```plaintext
[defaults]
inventory = inventory.yml
timeout = 15
host_key_checking = True

[ssh_connection]
ssh_args = -C -o ControlMaster=auto -o ControlPersist=60s -o ServerAliveInterval=30
pipelining = True
retries = 2
```

*ansible.cfg in the project folder. timeout is the SSH connect timeout in seconds, and retries gives flaky links a second chance.*

- **timeout:** the default of 10 seconds is short for hops through a bastion over a VPN. 15 to 30 is common.
- **host_key_checking:** keep it on. Turn it off only for throwaway lab machines.
- **ssh_args:** if you override it, keep the ControlMaster and ControlPersist options, or every task opens a fresh connection.
- **retries:** retries a connection that fails at the SSH level. It does not fix a wrong user or key.

Before every patch window, a short preflight playbook now proves each host is reachable, so problems show up at 12:45 AM instead of 1:07 AM.

```yaml
- name: Preflight SSH check before patching
  hosts: all
  gather_facts: false
  tasks:
    - name: Wait until each host answers over SSH
      ansible.builtin.wait_for_connection:
        timeout: 30

    - name: Prove a module can run on the host
      ansible.builtin.ping:
```

*preflight.yml. `wait_for_connection` retries until the timeout, which helps right after servers are rebuilt.*

---

## 7. Esha's Night, Replayed Properly

The next Saturday Esha followed a fixed order. The 12 servers were patched by 1:21 AM.

1. **Group the failures:** copy the 12 `msg` lines and sort them. Four timeouts, three host key failures, five permission denied.
2. **Network first:** run check-ssh-port.sh. Four hosts are filtered, so they need the bastion, not a new key.
3. **Host keys next:** remove the three stale `known_hosts` lines, compare fingerprints with the image build log and add the new keys.
4. **Then the login:** plain `ssh -v` as `ec2-user` works, so set `ansible_user` in the new `al2023_servers` group.
5. **Prove it:** `ansible-playbook preflight.yml` shows all 48 hosts ok.
6. **Patch:** run the real playbook. The recap shows `unreachable=0` everywhere.

> 💡 **What changed**
> 
> Esha did not learn a single new Ansible feature. The change was reading the error text, testing the same login with plain ssh and fixing causes in order: network, then host keys, then user and key. Fixing one layer often reveals the next error, and that is progress, not failure.

---

## 8. Common Myths

**✅ Pros**

- Reality: UNREACHABLE means no task ran, so the playbook code is rarely the cause.
- Reality: a host key warning exists to catch a rebuilt or spoofed server; fix the entry instead.
- Reality: plain ssh with the same user, key and port reproduces almost every Ansible SSH failure.
- Reality: a timeout is a network problem, and no key or password change will fix it.

**❌ Cons**

- Myth: an unreachable host means the playbook has a bug.
- Myth: setting host_key_checking to False is the standard fix.
- Myth: Ansible SSH errors need special Ansible tools to debug.
- Myth: if a login times out, the key must be wrong.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Changing settings before reading msg | You fix the wrong layer and the error just changes | Group failures by their msg text first |
| Disabling host key checking in production | A swapped or spoofed server is trusted silently | Remove stale entries and verify new fingerprints |
| One global ansible_user for every image | Amazon Linux or Debian hosts reject the login | Set ansible_user per inventory group |
| Testing by hand with a different key | Your test passes while Ansible still fails | Copy the user, key and port from the -vvv output |
| Opening port 22 to the internet to fix a timeout | Bots start guessing logins within minutes | Use a bastion with ProxyJump or a private route |

---

## 10. Interview Questions on This Topic

Interviewers like this topic because it shows whether you debug calmly or guess.

| Question | What a strong answer includes |
|---|---|
| UNREACHABLE vs FAILED? | Unreachable is a connection failure before any task; failed means a task ran and returned an error |
| How do you debug an unreachable host? | Read msg, run with -vvv to see the ssh command, reproduce with plain ssh -v using the same user, key and port |
| Timed out vs connection refused? | Timed out means packets are dropped by a firewall or route; refused means nothing listens on the port |
| How do you reach hosts in a private subnet? | ProxyJump through a bastion in ansible_ssh_common_args or ~/.ssh/config |
| Is host_key_checking = False acceptable? | Only in throwaway labs; in production remove stale keys and verify fingerprints |

#### A weak answer and a strong one

> If Ansible cannot connect, I disable host key checking and try again with a password.

> First I read the msg. A timeout means network, so I check the port with nc and the security group. Permission denied means user or key, so I take the ssh command from -vvv and run it by hand with ssh -v. A host key failure means the server changed, so I remove the stale known_hosts entry and verify the new fingerprint. On a patch night I fixed 12 unreachable hosts this way, then added a preflight playbook with wait_for_connection.

The strong answer separates the three error families, names the exact commands and keeps security checks on instead of switching them off.

---

## 11. Try This Today

You can break and fix SSH safely on your own laptop in about 30 minutes, for free.

- **Set up:** install Multipass and run `multipass launch --name lab`, or launch a free tier Ubuntu instance on AWS. Add your public key to `~/.ssh/authorized_keys` on it.
- **Baseline:** put its IP in an inventory with `ansible_user=ubuntu` and run `ansible all -m ansible.builtin.ping` until you see pong.
- **Break the user:** change `ansible_user` to `ec2-user`, run with `-vvv` and read the Permission denied line.
- **Break the host key:** on the VM run `sudo rm /etc/ssh/ssh_host_*`, `sudo ssh-keygen -A` and restart SSH, then read the host key error and fix it with ssh-keygen -R.
- **Break the port:** on the VM run `sudo systemctl stop ssh.socket ssh.service` and compare the refused message with a timeout.

---

## 12. Key Takeaways

- UNREACHABLE means SSH failed before any task ran; FAILED means a task ran and broke.
- Ansible uses the normal OpenSSH client, so plain ssh with the same user, key and port reproduces most failures.
- Timeouts are network, Permission denied is user or key, and host key failures mean the server changed.
- Set ansible_user per group, use ProxyJump for private subnets and keep host key checking on.
- A preflight playbook with wait_for_connection catches SSH problems before the real run starts.
- Next up is **Permission Errors**, which covers what happens after the login works but tasks fail on sudo, file ownership and become settings.
