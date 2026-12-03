# Inventory Variables

*Ansible › Inventory*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-inventory-variables

Kartik was the DevOps engineer at a B2B invoicing company in Chennai. Over one weekend the team moved 25 servers from public subnets into private subnets of a new AWS VPC, with a single bastion host as the only door in. The migration itself went fine. The trouble started on Monday night, when the nightly Ansible patch run failed on every one of the 25 servers.

The old inventory used public IP addresses as host names, and those addresses no longer existed. Even after Kartik swapped in the new private IPs, the control node could not reach a private subnet directly. The web servers ran Ubuntu with the user `ubuntu`, the database servers ran Amazon Linux 2023 with `ec2-user`, and the inventory knew nothing about either. For three nights in a row the patch run failed, and an OpenSSL security update sat unapplied on servers that handle invoices worth crores of rupees every month.

Everything Kartik needed was already built into Ansible. It just had to be written down in the right place, as **inventory variables**.

![Map of this topic. A black header node reads Inventory Variables and points to six parts. What they are: data inside the inventory. Connection variables: host, user, port and key. INI syntax: host lines and :vars. How Ansible connects: bastion, Python and become. YAML syntax: hosts, vars and children. Interview questions: what they really ask.](../images/ansible-inventory-variables/1796031711936-218991622.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Inventory Variables Are

> 💡 **In one line**
> 
> Inventory variables are values written inside the inventory source itself, on host lines or in group vars sections, and the most important of them are the special connection variables such as ansible_host and ansible_user that tell Ansible how to reach each server.

You have now seen group variables and host variables. Both can live in folders, or directly inside the inventory file. This topic is about the second option and about a special family of names that Ansible itself reads. The official docs call them *behavioral inventory parameters*, and most engineers simply call them connection variables.

Ordinary variables such as `app_workers` are only data for your templates. Connection variables change what Ansible does: which address it dials, which user it logs in as, which port, which key, which Python. If one of them is wrong, nothing else in the playbook matters, because no task ever runs.

---

## 2. Writing Variables in an INI Inventory

This is the inventory Kartik ended up with. Host names are now friendly aliases, and the real addresses sit in `ansible_host`.

```plaintext
[bastion]
jump ansible_host=13.234.56.78 ansible_user=ubuntu

[web]
web1 ansible_host=10.30.1.11 app_workers=4
web2 ansible_host=10.30.1.12 app_workers=4

[db]
db1 ansible_host=10.30.3.21 ansible_user=ec2-user

[web:vars]
ansible_user=ubuntu
ansible_ssh_private_key_file=~/.ssh/chennai-prod.pem
ansible_ssh_common_args='-o ProxyJump=ubuntu@13.234.56.78'
ansible_python_interpreter=/usr/bin/python3
```

*inventory.ini. key=value after a host name is a host variable. Lines under [web:vars] are group variables for web.*

INI has no real data types, so Ansible guesses. Numbers and `True` usually come through as numbers and booleans, but words like `yes` and `no` stay as strings. That bites in conditions. With `web9 tls_enabled=no` in the inventory and `when: tls_enabled` in a task, ansible-core 2.21 stops the run:

```plaintext
[ERROR]: Task failed: A 'when' expression failed: Conditional result (True) was derived from value of type 'str' at '/home/kartik/infra/inventory.ini:2'. Conditionals must have a boolean result.
```

*The string "no" is not empty, so it would count as true. Recent ansible-core refuses to guess.*

Two fixes work: write `when: tls_enabled | bool`, or keep typed data in YAML, either a YAML inventory or group_vars files. The second is cleaner, and it is why many teams keep INI host lines for addresses only.

---

## 3. The Same Inventory in YAML

```yaml
all:
  children:
    bastion:
      hosts:
        jump:
          ansible_host: 13.234.56.78
          ansible_user: ubuntu
    web:
      hosts:
        web1:
          ansible_host: 10.30.1.11
        web2:
          ansible_host: 10.30.1.12
      vars:
        ansible_user: ubuntu
        ansible_ssh_private_key_file: ~/.ssh/chennai-prod.pem
        ansible_ssh_common_args: -o ProxyJump=ubuntu@13.234.56.78
        ansible_python_interpreter: /usr/bin/python3
        tls_enabled: false
    db:
      hosts:
        db1:
          ansible_host: 10.30.3.21
          ansible_user: ec2-user
```

*inventory.yml. Host variables sit under each host, group variables under vars, and nesting uses children.*

YAML keeps `false` as a real boolean and `4` as a real number. Check the result for any host, without connecting to it:

```bash
ansible-inventory -i inventory.yml --host web1
```

```plaintext
{
    "ansible_host": "10.30.1.11",
    "ansible_python_interpreter": "/usr/bin/python3",
    "ansible_ssh_common_args": "-o ProxyJump=ubuntu@13.234.56.78",
    "ansible_ssh_private_key_file": "~/.ssh/chennai-prod.pem",
    "ansible_user": "ubuntu",
    "tls_enabled": false
}
```

*Output from ansible-core 2.21 on a laptop.*

---

## 4. Connection Variables You Will Actually Use

| Variable | What it controls | If you do not set it |
|---|---|---|
| ansible_host | The IP or DNS name to connect to | The inventory name itself is used as the address |
| ansible_port | The SSH port | 22, or whatever your SSH config says |
| ansible_user | The remote login user | Your SSH config, or your local user name |
| ansible_connection | The connection plugin: ssh, local, winrm, psrp | ssh |
| ansible_ssh_private_key_file | The private key to log in with | Keys from ssh-agent or ~/.ssh defaults |
| ansible_ssh_common_args | Extra options added to ssh, scp and sftp | Nothing extra |
| ansible_python_interpreter | Python path on the target | Ansible discovers an interpreter itself |
| ansible_become / ansible_become_user | Run tasks with sudo, and as whom | No privilege escalation; root when enabled |
| ansible_password | Login password, for hosts without keys | Not used; keep it in ansible-vault if you must |

The names are exact. Ansible does not warn about a misspelled one such as `ansible_usr`; it simply treats it as an ordinary variable and falls back to the default user.

---

## 5. How Ansible Uses Them to Connect

![Connection flow for web1, read left to right and then down. First row: the inventory name web1. Then ansible_host 10.30.1.11, highlighted yellow. Then user, port and key: ubuntu, port 22 and a .pem key file. Second row: SSH through the bastion using ProxyJump 13.234.56.78, highlighted yellow. Then a black node: the module runs with /usr/bin/python3.](../images/ansible-inventory-variables/1796031713276-124277681.png)

*Every connection variable answers one question Ansible has before it can run a task.*

- **Address:** the inventory name `web1` is only a label. `ansible_host` supplies the private IP.
- **Login:** `ansible_user`, `ansible_port` and `ansible_ssh_private_key_file` build the SSH login.
- **Bastion:** `ansible_ssh_common_args='-o ProxyJump=ubuntu@13.234.56.78'` makes OpenSSH hop through the bastion. The same key works for both hops if it is loaded in ssh-agent or set in your SSH config for the bastion.
- **Python:** most modules are Python programs copied to the target. `ansible_python_interpreter` pins which Python runs them, which avoids discovery warnings and surprises on mixed fleets.
- **Privilege:** `ansible_become: true` runs tasks through sudo. Many teams set `become` in the play instead, so it is visible where it is used.

```bash
ansible web -i inventory.ini -m ansible.builtin.ping
```

*ping logs in and runs a tiny Python module. It is not an ICMP ping.*

```plaintext
web1 | SUCCESS => {
    "changed": false,
    "ping": "pong"
}
web2 | SUCCESS => {
    "changed": false,
    "ping": "pong"
}
```

*What a healthy run looks like once the variables are right.*

> **Note**
> 
> ansible_connection=local tells Ansible to run on the control node itself with no SSH at all. It is handy for a localhost entry that calls cloud APIs, and for practising on a laptop.

---

## 6. Where Each Variable Should Live

Each kind of inventory file variable loses to its folder twin. A value under `[web:vars]` loses to `group_vars/web.yml`, and a value on a host line loses to `host_vars/web1.yml`. A host line value still beats any group value. When the same name lives in two places, people stop trusting the inventory, so give every variable one home.

![Decision tree for placing a variable. First yellow question: is it the same for a whole group, such as user, key or interpreter? If yes, put it in group_vars/name.yml, one file per group. If no, a second yellow question: is it just the address or port, one short value? If yes, the black node says put it on the inventory host line, for example ansible_host=10.30.1.11. If no, put it in host_vars/name.yml for longer or secret values.](../images/ansible-inventory-variables/1796031714735-435025129.png)

*A simple rule of thumb keeps inventories readable as they grow.*

Kartik's final layout followed the tree: addresses on host lines, `ansible_user` and the ProxyJump option in `group_vars/web.yml` and `group_vars/db.yml`, and a vaulted `ansible_become_password` for one legacy box in its own host_vars folder.

---

## 7. Kartik's Fix, Done Properly

On Monday night the first error looked like this for every database server:

```plaintext
db1 | UNREACHABLE! => {
    "changed": false,
    "msg": "Failed to connect to the host via ssh: ubuntu@10.30.3.21: Permission denied (publickey,gssapi-keyex,gssapi-with-mic).",
    "unreachable": true
}
```

*Ansible logged in as ubuntu, but Amazon Linux 2023 expects ec2-user.*

1. **Use aliases:** rename hosts to web1, web2, db1 and move the private IPs into `ansible_host`.
2. **Set users per group:** `ansible_user: ubuntu` for web and `ansible_user: ec2-user` for db.
3. **Route through the bastion:** add the ProxyJump option in `ansible_ssh_common_args` for both groups.
4. **Pin Python:** `ansible_python_interpreter: /usr/bin/python3` on both groups.
5. **Check without connecting:** `ansible-inventory --host` on one host from each group.
6. **Prove the path:** `ansible all -m ansible.builtin.ping`, then the patch playbook with `--limit web1` before the full run.

> 💡 **What changed**
> 
> The patch run went green on all 25 servers in 11 minutes, and the OpenSSL update was finally applied. Three months later the bastion moved to a new IP. Kartik changed one line in each of two group files instead of 25 host lines, and the nightly run never noticed.

---

## 8. Common Myths

**✅ Pros**

- Reality: the inventory name can be any label; ansible_host decides where Ansible connects.
- Reality: a group_vars file beats [group:vars], and a host_vars file beats a host line value.
- Reality: Ansible's ping module logs in over SSH and runs Python; ICMP can be blocked and it still works.
- Reality: a misspelled connection variable is accepted silently and does nothing.

**❌ Cons**

- Myth: the host name in the inventory must be a real DNS name or IP.
- Myth: values written in the inventory file always win.
- Myth: ansible -m ping sends ICMP packets like the ping command.
- Myth: Ansible will warn you if a connection variable name is wrong.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using raw IPs as host names | Every playbook, limit and host_vars file breaks when IPs change | Use aliases and put IPs in ansible_host |
| One ansible_user for a mixed fleet | Permission denied on Amazon Linux or Ubuntu hosts | Set ansible_user per OS group |
| Passwords in plain inventory files | Secrets end up in Git history | Use SSH keys, or vault the password |
| Booleans like yes or no in INI | They arrive as strings and conditions fail | Use YAML or add the bool filter |
| Putting every variable in the inventory file | Long lines, and folder files quietly override them | Keep only addresses there, data in folders |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is ansible_host for? | Separates a friendly inventory name from the real address |
| How do you reach servers behind a bastion? | ansible_ssh_common_args with -o ProxyJump, or an SSH config entry |
| Why set ansible_python_interpreter? | Pins the Python that runs modules on the target; avoids discovery surprises |
| INI vs YAML inventory for variables? | INI guesses types, words like no stay strings; YAML keeps real types |
| A host is UNREACHABLE. What do you check? | ansible_host, ansible_user, port, key, bastion, then -vvv for the ssh command |

#### A weak answer and a strong one

> Inventory variables are variables in the inventory, like ansible_host and ansible_user.

> Inventory variables are values written inside the inventory, and the special ones are connection variables Ansible itself reads: ansible_host for the real address, ansible_user, port and key for the login, ansible_ssh_common_args for a ProxyJump through a bastion, and ansible_python_interpreter for the target Python. I keep only addresses on host lines and put the rest in group_vars, since folder files override inventory file values of the same kind. After moving 25 servers into private subnets, I fixed a failing patch run by adding per OS users and a ProxyJump at group level.

The strong answer names real variables, explains why the layout matters and backs it with a real migration.

---

## 11. Try This Today

No cloud account is needed. On a laptop with ansible-core installed this takes about 15 minutes.

- **Local host:** create an inventory with `lab ansible_connection=local ansible_python_interpreter=/usr/bin/python3` (use the path from `which python3`) and run `ansible lab -i inventory.ini -m ansible.builtin.ping`.
- **Type trap:** add `tls_enabled=no` to the host line, write a play with `when: tls_enabled`, and read the error. Then fix it with the bool filter.
- **Convert:** rewrite the INI inventory from section 2 as YAML and compare `ansible-inventory --host web1` for both.
- **Free tier option:** if you have an AWS free tier account, put one instance in a private subnet behind a small bastion and reach it with ProxyJump.

---

## 12. Key Takeaways

- Inventory variables are values written inside the inventory, on host lines or in :vars and vars sections.
- Connection variables such as ansible_host, ansible_user, ansible_port and ansible_ssh_private_key_file tell Ansible how to reach each server.
- Use friendly aliases as host names and keep real addresses in ansible_host.
- INI guesses types, so prefer YAML or the bool filter for true and false values.
- group_vars and host_vars files override inventory file values of the same kind, so keep the file thin and give each variable one home.
- Next up is **Ping Hosts**, which uses the ping module to prove that every host in your inventory is reachable and ready for Ansible.
