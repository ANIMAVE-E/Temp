# Static Inventory

*Ansible › Inventory*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-static-inventory

Saanvi was the only DevOps engineer at a health records startup in Pune. The company ran 14 Linux servers on AWS: 6 in production and 8 in staging. Two developers also ran Ansible, and each of the three people kept a private text file of server IPs on their laptop. Nobody thought of it as a problem, because the playbooks worked every time someone ran them.

Then a critical OpenSSH advisory came out. Saanvi ran the patch playbook against the file on their laptop, saw a clean recap with zero failures, and closed the ticket. Nine days later a security audit flagged two production servers, `api2` and `db1`, still on the old package. Both had been built after Saanvi copied that file in March. Ansible had not skipped them. It had simply never heard of them. The fix was not a better playbook. It was one shared, reviewed inventory, and that is what this lesson builds.

![Map of this topic. At the top is a black header node, Static Inventory, pointing to a dashed box with six parts. Hosts and groups, one file, hand written. Checking the file with ansible-inventory --graph. Where Ansible looks: -i, ansible.cfg and defaults. Targeting hosts with patterns and --limit. Variables in group_vars and host_vars. And Saanvi's missed patch, fixed with one inventory.](../images/ansible-static-inventory/1796031299354-855189819.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Static Inventory Is

> 💡 **In one line**
> 
> A static inventory is a plain text file, in INI or YAML, that lists the hosts Ansible manages, groups them, and can attach variables to them, and it changes only when a person edits it.

Every Ansible command needs an answer to one question: which machines? The **inventory** is that answer. A *static* inventory is written by hand and stored in Git next to your playbooks. A *dynamic* inventory asks a cloud API or a CMDB for the list at run time, and it is the next topic.

Static does not mean old fashioned. For a fleet that changes a few times a month, a reviewed file in Git is the simplest thing that works, and it is easy to read during an incident. The two formats, INI and YAML, each get their own topic in this module. This lesson is about how a static inventory behaves, whichever format you pick.

---

## 2. Where Ansible Looks for the Inventory

Ansible picks the inventory in this order. The first one it finds wins.

| Source | Example | When to use it |
|---|---|---|
| The -i flag | `ansible-playbook -i inventories/prod/hosts.ini site.yml` | Explicit and safest, good in CI pipelines |
| ANSIBLE_INVENTORY variable | `export ANSIBLE_INVENTORY=inventories/staging/hosts.ini` | Switching environments in one shell session |
| inventory in ansible.cfg | `inventory = inventories/prod/hosts.ini` | A project default so nobody forgets -i |
| Built in default | `/etc/ansible/hosts` | Rarely used on a team; avoid relying on it |

The `ansible.cfg` that applies is found by its own search order: the `ANSIBLE_CONFIG` variable, then `ansible.cfg` in the current directory, then `~/.ansible.cfg`, then `/etc/ansible/ansible.cfg`. Keeping one in the project root is the usual habit.

```ini
[defaults]
inventory = inventories/prod/hosts.ini
```

*A project level ansible.cfg. Running ansible from this folder now uses the production inventory by default.*

You can pass `-i` more than once, or point it at a whole directory, and Ansible merges everything it finds. If no inventory is found at all, Ansible warns that the provided hosts list is empty and only the implicit `localhost` is available.

---

## 3. Hosts, Groups and the Two Built In Groups

Here is the production file Saanvi ended up with. It uses INI, the format most teams start with. Each `[name]` header starts a group, and `ansible_host` tells Ansible which IP to connect to while the short name stays readable.

```ini
[web]
web1 ansible_host=10.10.1.11
web2 ansible_host=10.10.1.12
web3 ansible_host=10.10.1.13

[api]
api1 ansible_host=10.10.2.21
api2 ansible_host=10.10.2.22

[db]
db1 ansible_host=10.10.3.31

[app:children]
web
api

[prod:children]
app
db
```

*inventories/prod/hosts.ini. The :children sections build groups out of other groups.*

Two groups always exist even though nobody wrote them. `all` contains every host. `ungrouped` contains hosts that belong to no group other than `all`. A host can sit in many groups at once, so `web1` is in `web`, `app`, `prod` and `all` at the same time.

![Group tree of the production inventory. At the top is the black node all, every host in the file. Below it is prod, highlighted in yellow, whose children are app and db. The app group has two children: web, holding web1, web2 and web3, and api, holding api1 and api2. The db group holds db1 on port 2222.](../images/ansible-static-inventory/1796031300406-527059816.png)

*Groups nest. Targeting prod reaches all six servers through app and db.*

---

## 4. Variables Without Cluttering the File

You can write variables on the host line, but anything beyond connection details belongs in YAML files beside the inventory. Ansible loads `group_vars/<group>.yml` and `host_vars/<host>.yml` automatically from the inventory's folder.

```plaintext
inventories/
  prod/
    hosts.ini
    group_vars/
      all.yml
      web.yml
    host_vars/
      db1.yml
  staging/
    hosts.ini
    group_vars/
      all.yml
```

*One folder per environment. Staging and production can never be mixed by accident.*

```yaml
---
ansible_user: deploy
ntp_server: time.google.com
```

*inventories/prod/group_vars/all.yml applies to every production host.*

```yaml
---
ansible_port: 2222
```

*inventories/prod/host_vars/db1.yml applies to db1 only, because its SSH daemon listens on 2222.*

- **Host beats group:** a value in `host_vars/db1.yml` wins over the same key in any group file.
- **Child beats parent:** a value in `group_vars/web.yml` wins over `group_vars/all.yml`.
- **Keep one home per value:** variables written on a host line in `hosts.ini` beat group files, while `host_vars` files beat both. Mixing places makes the winner hard to guess, so pick one.

---

## 5. Checking What Ansible Actually Sees

Before any task runs, Ansible turns your files into an inventory in memory. Knowing these steps tells you where to look when a host or a value is missing.

![How Ansible builds its host list, in two rows. First row: hosts.ini with hosts and groups, then the ini plugin that parses the file, then group_vars and host_vars merged per host, highlighted in yellow. Second row: the inventory in memory with hosts, groups and vars, highlighted in yellow, then the pattern and --limit that pick the targets, then the black final step, SSH to each host where tasks run.](../images/ansible-static-inventory/1796031301653-114672810.png)

*A missing host is a file problem. A wrong value is a merge problem. A wrong target is a pattern problem.*

Never trust an inventory you have only read. `ansible-inventory` parses it exactly as a playbook would and prints the result, without connecting to any server. These outputs come from running it on the files above with ansible-core 2.21.

```bash
ansible-inventory -i inventories/prod/hosts.ini --graph
```

*Shows the group tree.*

```plaintext
@all:
  |--@ungrouped:
  |--@prod:
  |  |--@app:
  |  |  |--@web:
  |  |  |  |--web1
  |  |  |  |--web2
  |  |  |  |--web3
  |  |  |--@api:
  |  |  |  |--api1
  |  |  |  |--api2
  |  |--@db:
  |  |  |--db1
```

```bash
ansible-inventory -i inventories/prod/hosts.ini --host db1
```

*Shows the final merged variables for one host.*

```plaintext
{
    "ansible_host": "10.10.3.31",
    "ansible_port": 2222,
    "ansible_user": "deploy",
    "ntp_server": "time.google.com"
}
```

Notice that `db1` picked up `ansible_user` from `all.yml` and `ansible_port` from its own host file. `--list` prints the whole inventory as JSON, and `--list -y` prints it as YAML, which is handy for a pull request comment.

> **Note**
> 
> ansible-inventory never opens an SSH connection. It is safe to run in CI on every pull request that touches the inventory, and it fails loudly on a broken file.

---

## 6. Targeting Hosts with Patterns and --limit

A play's `hosts:` line and the `--limit` flag both take patterns. Add `--list-hosts` to see the targets without running anything.

| Pattern | Meaning | Hosts in Saanvi's file |
|---|---|---|
| `prod` | Everything in the group and its children | All 6 |
| `web:api` | Union of two groups | web1, web2, web3, api1, api2 |
| `app:!web3` | app except web3 | web1, web2, api1, api2 |
| `web:&prod` | Hosts in both web and prod | web1, web2, web3 |
| `web*` | Wildcard on host or group names | web1, web2, web3 |

```bash
ansible 'app:!web3' -i inventories/prod/hosts.ini --list-hosts
ansible-playbook -i inventories/prod/hosts.ini patch-openssh.yml --limit 'web1,db1' --list-hosts
```

*Quote patterns so the shell does not treat the exclamation mark or ampersand as special characters.*

```plaintext
  hosts (4):
    web1
    web2
    api1
    api2

playbook: patch-openssh.yml

  play #1 (prod): Patch OpenSSH on every production server	TAGS: []
    pattern: ['prod']
    hosts (2):
      web1
      db1
```

---

## 7. Saanvi's Patch, Run Properly

With one inventory in Git, the next OpenSSH advisory went very differently. This is the playbook Saanvi used. `serial: 2` patches two servers at a time so the service never loses all its web nodes at once.

```yaml
---
- name: Patch OpenSSH on every production server
  hosts: prod
  become: true
  serial: 2
  tasks:
    - name: Upgrade openssh-server to the latest package
      ansible.builtin.apt:
        name: openssh-server
        state: latest
        update_cache: true

    - name: Restart ssh so the new binary is used
      ansible.builtin.service:
        name: ssh
        state: restarted
```

*patch-openssh.yml for Ubuntu servers, where the SSH service is named ssh.*

1. **Move the inventory into Git:** one `inventories/prod` and one `inventories/staging` folder, and delete the private laptop files.
2. **Set a default:** an `ansible.cfg` in the repo root with `inventory = inventories/prod/hosts.ini`.
3. **Gate changes:** a CI job runs `ansible-inventory --graph` on every pull request, and a teammate reviews new hosts.
4. **Make adding a host part of building it:** the server checklist now ends with "add it to hosts.ini and open a PR".
5. **Count before you run:** `--list-hosts` showed 6 hosts for `prod`, matching the 6 instances in the AWS console.
6. **Run and read the recap:** all 6 servers reported `ok` or `changed`, including `api2` and `db1`.

> 💡 **What changed**
> 
> The playbook was almost identical to the first one. What changed was that there was one source of truth for which servers exist, every change to it was reviewed, and Saanvi compared the host count with the real fleet before pressing enter.

---

## 8. Static or Dynamic: When Each Fits

|  | Static inventory | Dynamic inventory |
|---|---|---|
| Source of hosts | A file you edit | A cloud API, CMDB or script queried at run time |
| Setup | None beyond the file | A plugin, a collection and read credentials |
| Best for | Fleets that change rarely, on premises, labs | Auto Scaling, short lived VMs, hundreds of hosts |
| Review | Every change is a readable diff | Changes come from tags and API filters |
| Typical failure | A new server never gets added | A wrong tag or filter hides servers |

Many teams mix the two. `-i` can point at a folder holding a static file for fixed hosts like a bastion and a dynamic config for cloud instances.

#### Common myths

**✅ Pros**

- Reality: static inventory is the right tool for small or stable fleets, and plenty of production setups use it.
- Reality: a clean playbook recap only covers the hosts in the inventory, so a missing host fails silently.
- Reality: separate folders per environment are safer than one giant file with prod and staging mixed.
- Reality: ansible-inventory parses the file locally and needs no SSH access.

**❌ Cons**

- Myth: static inventory is only for tutorials and labs.
- Myth: if the play recap shows no failures, every server was patched.
- Myth: one big inventory file is easier to manage than several.
- Myth: you need live servers to test whether an inventory is valid.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Each engineer keeps a private host list | Runs target different servers and some are missed | One inventory in Git, reviewed like code |
| Relying on /etc/ansible/hosts | Works on one laptop, fails in CI | Set inventory in the project ansible.cfg or pass -i |
| Mixing prod and staging in one file | A loose pattern touches production | One folder per environment |
| Putting every variable on host lines | Long lines that are hard to review in a diff | Use group_vars and host_vars YAML files |
| Running without --list-hosts first | A typo in a pattern targets the wrong servers | Check the host list and count before a risky run |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is an Ansible inventory? | The list of managed hosts, their groups and variables, static or dynamic |
| How does Ansible find the inventory? | -i, ANSIBLE_INVENTORY, inventory in ansible.cfg, then /etc/ansible/hosts |
| What are all and ungrouped? | Built in groups: every host, and hosts with no other group |
| Where do group variables go? | group_vars and host_vars folders next to the inventory, host beats group |
| How do you check an inventory safely? | ansible-inventory --graph, --host and --list, plus --list-hosts on a play |

#### A weak answer and a strong one

> A static inventory is a hosts file where you write the IP addresses of the servers.

> A static inventory is a hand written INI or YAML file, kept in Git, that lists hosts, groups them with children groups, and gets variables from group_vars and host_vars. I keep one folder per environment, set the default in ansible.cfg, and CI runs ansible-inventory --graph on every change. We once missed two servers in a patch because people kept private host lists, and a single reviewed inventory fixed that.

The strong answer covers groups, variables, layout and checking, then backs it with a real failure and its fix.

---

## 11. Try This Today

You need no servers for this. Install Ansible locally and practise on the parser, which costs nothing.

- **Install:** `python3 -m venv ~/ansible-lab && ~/ansible-lab/bin/pip install ansible-core`, then add `~/ansible-lab/bin` to your PATH.
- **Build:** create `inventories/prod/hosts.ini` with the file from section 3, plus the `group_vars` and `host_vars` files from section 4.
- **Inspect:** run `ansible-inventory --graph` and `ansible-inventory --host db1`, and confirm the port is 2222.
- **Break it:** delete `db1` from `[db]` and run `ansible prod --list-hosts`. Watch the count drop to 5 with no error, exactly how Saanvi's servers went missing.

---

## 12. Key Takeaways

- A static inventory is a hand edited INI or YAML file listing hosts, groups and variables.
- Ansible reads -i first, then ANSIBLE_INVENTORY, then ansible.cfg, then /etc/ansible/hosts.
- all and ungrouped always exist, and :children builds groups out of groups.
- Keep variables in group_vars and host_vars; host values beat group values.
- ansible-inventory and --list-hosts show exactly which servers a run will touch, before it touches them.
- Next up is **Dynamic Inventory (Concept)**, which shows how Ansible can ask AWS, Azure or GCP for the host list at run time so new servers are never forgotten.
