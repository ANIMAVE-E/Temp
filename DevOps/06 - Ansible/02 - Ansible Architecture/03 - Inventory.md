# Inventory

*Ansible › Ansible Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-inventory

Esha was a DevOps engineer at a food delivery startup in Hyderabad. The team kept every server in one file called `hosts.ini`: 38 machines across staging and production, grouped by role. The `[payments]` group had four entries, two staging servers and two production servers, because someone had added the new production boxes there months earlier and nobody noticed.

At 1:05 PM on a Tuesday, Esha ran a playbook to restart the payment workers on staging after a config test. The playbook said `hosts: payments`. Ansible did exactly what the inventory said and restarted all four servers, including both production payment servers in the middle of the lunch rush. For 11 minutes UPI payments failed, about 2,300 orders were stuck at checkout, and support got a flood of angry calls.

The playbook was correct. The list of servers was wrong. In Ansible that list is the **inventory**, and every run starts by reading it.

![Map of this topic. At the top is Inventory. Below it, inside a dashed box, are six parts. First row: what it is, hosts, groups and variables. INI and YAML, two ways to write it. See what Ansible sees, ansible-inventory --graph. Second row: patterns and limits, pick the right hosts. Static vs dynamic, files or cloud plugins. And interview questions, what they ask.](../images/ansible-inventory/1796032058870-991244718.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Inventory Is

> 💡 **In one line**
> 
> The inventory is Ansible's list of managed nodes, organised into named groups, with the variables that say how to reach each host and how it should be configured; every play picks its targets from it.

A play never names servers directly. It says `hosts: payments`, and Ansible looks up which hosts belong to `payments` in the inventory you gave it. Change the inventory and the same playbook hits different servers. That is powerful, and as Esha found out, it is also where mistakes hide.

An inventory holds three things:

- **Hosts:** names or IP addresses of managed nodes, such as `web01.prod.internal`.
- **Groups:** named sets of hosts, such as `web` or `payments`. A host can be in many groups.
- **Variables:** per host or per group values, such as the SSH user, the real IP address or an app port.

Inventory can come from files you write (static) or from plugins that ask a cloud API what exists right now (dynamic). Both end up as the same thing inside Ansible.

![How Ansible builds its inventory, in two rows. First row: inventory sources such as hosts.yml and aws_ec2.yml, plus variable files in group_vars and host_vars, go into inventory plugins that parse and merge them, highlighted in yellow. Second row: the result is one inventory in memory with hosts, groups and vars, highlighted in yellow. A pattern and --limit select the target hosts, and the play runs only on those hosts, shown in black.](../images/ansible-inventory/1796032060266-836301305.png)

*Every source is merged into one in memory inventory before a single task runs.*

---

## 2. Writing It: INI and YAML

Static inventories come in two common formats. Here is the same production inventory written both ways.

```plaintext
[web]
web[01:04].prod.internal

[payments]
pay01.prod.internal ansible_host=10.40.2.11
pay02.prod.internal ansible_host=10.40.2.12

[db]
db01.prod.internal

[all:vars]
ansible_user=ansible
```

*hosts.ini. Group names go in square brackets. `web[01:04]` is a range that expands to four hosts.*

```yaml
---
all:
  children:
    web:
      hosts:
        web[01:04].prod.internal:
    payments:
      hosts:
        pay01.prod.internal:
          ansible_host: 10.40.2.11
        pay02.prod.internal:
          ansible_host: 10.40.2.12
    db:
      hosts:
        db01.prod.internal:
```

*inventories/prod/hosts.yml. Groups sit under `children`, hosts under `hosts`.*

INI is quicker to type. YAML is easier to read once groups nest and variables grow, and it matches the rest of your Ansible code. Pick one per project and stick to it.

#### The two built in groups

- **all:** every host in the inventory. It always exists, even if you never write it.
- **ungrouped:** hosts that belong to no group other than `all`.

Groups can also contain other groups. A `prod` group with `web`, `payments` and `db` as children lets you target the whole environment by one name.

---

## 3. Variables Without Cluttering the File

You can put variables next to hosts, but large inventories stay readable when variables live in folders next to the inventory file.

```plaintext
inventories/
  prod/
    hosts.yml
    group_vars/
      all.yml
      payments.yml
    host_vars/
      pay02.prod.internal.yml
  staging/
    hosts.yml
    group_vars/
      all.yml
```

*Ansible loads `group_vars/<group>.yml` and `host_vars/<host>.yml` automatically when they sit beside the inventory.*

```yaml
---
app_port: 8443
worker_count: 12
```

*group_vars/payments.yml applies to every payments host. host_vars/pay02.prod.internal.yml sets `worker_count: 6`, and the host value wins.*

Some variables change how Ansible connects rather than what it configures. These are called **behavioural inventory variables**.

| Variable | What it controls | Example |
|---|---|---|
| ansible_host | The real address to connect to | 10.40.2.11 |
| ansible_port | SSH port if not 22 | 2222 |
| ansible_user | Login user on the node | ansible |
| ansible_connection | Connection plugin | ssh, winrm, local |
| ansible_python_interpreter | Python path on the node | /usr/bin/python3.12 |
| ansible_become | Whether to use privilege escalation | true |

---

## 4. Seeing What Ansible Sees

Never guess what a group contains. The `ansible-inventory` command shows the inventory exactly as Ansible parsed it. These outputs come from ansible-core 2.21 on the folder above.

```bash
ansible-inventory -i inventories/prod --graph
```

```plaintext
@all:
  |--@ungrouped:
  |--@web:
  |  |--web01.prod.internal
  |  |--web02.prod.internal
  |  |--web03.prod.internal
  |  |--web04.prod.internal
  |--@payments:
  |  |--pay01.prod.internal
  |  |--pay02.prod.internal
  |--@db:
  |  |--db01.prod.internal
```

![Group tree of the production inventory. At the top, in black, is all, every host in prod. Below it are three groups: web with 4 hosts, payments with 2 hosts highlighted in yellow, and db with 1 host. Under web are web01 to web04 .prod.internal. Under payments are pay01 and pay02 at 10.40.2.11 and .12, highlighted in yellow. Under db is db01 .prod.internal.](../images/ansible-inventory/1796032061424-849717253.png)

*The same tree that --graph prints, drawn out.*

```bash
ansible-inventory -i inventories/prod --host pay02.prod.internal
```

*Shows the final merged variables for one host, after group_vars and host_vars are applied.*

```plaintext
{
    "ansible_host": "10.40.2.12",
    "ansible_user": "ansible",
    "app_port": 8443,
    "env_name": "prod",
    "worker_count": 6
}
```

Notice `worker_count` is 6, not 12. The host_vars file beat the group_vars file, which is the normal rule: more specific wins.

---

## 5. Patterns and --limit

The `hosts:` line of a play and the first argument of an ad hoc command are **patterns**. They can combine groups.

| Pattern | Meaning |
|---|---|
| all or * | Every host in the inventory |
| payments | Every host in the payments group |
| web:payments | Hosts in web or payments (union) |
| web:&prod | Hosts in both web and prod (intersection) |
| web:!web04.prod.internal | Hosts in web except web04 |
| web[0:1] | The first two hosts of web, by position |

`--limit` narrows a run further without editing the playbook, and `--list-hosts` shows the final list without running anything.

```bash
ansible -i inventories/prod 'web:payments:!pay02.prod.internal' --list-hosts
```

```plaintext
  hosts (5):
    web01.prod.internal
    web02.prod.internal
    web03.prod.internal
    web04.prod.internal
    pay01.prod.internal
```

> 💡 **Preview before you touch anything**
> 
> Run `ansible-playbook site.yml --list-hosts` before any risky play. It costs two seconds, makes no connections and prints exactly which servers the play would touch. Esha's incident would have shown four payment hosts instead of two.

---

## 6. Static vs Dynamic Inventory

A static file is perfect for servers that live for months. It breaks down when autoscaling adds and removes instances every hour. For that, Ansible has **inventory plugins** that ask the cloud provider what exists right now.

```yaml
---
plugin: amazon.aws.aws_ec2
regions:
  - ap-south-1
filters:
  instance-state-name: running
  tag:Env: prod
keyed_groups:
  - key: tags.Role
    prefix: role
hostnames:
  - private-ip-address
compose:
  ansible_host: private_ip_address
```

*inventories/prod/aws_ec2.yml. The file name must end in `aws_ec2.yml` or `aws_ec2.yaml`. It needs the `amazon.aws` collection plus boto3 and botocore on the control node.*

`keyed_groups` builds groups from tags, so an instance tagged `Role=web` lands in a group called `role_web`. Playbooks then target `role_web` and always get the instances that are running at that moment.

|  | Static inventory | Dynamic inventory |
|---|---|---|
| Source | Files you write and commit | Plugin queries a cloud or CMDB API |
| Best for | Long lived servers, on premises, small fleets | Autoscaling groups, short lived instances |
| Changes | Edit the file and review the pull request | Change tags in the cloud |
| Needs credentials | No | Yes, read only cloud access |
| Common plugins | ini, yaml | amazon.aws.aws_ec2, azure.azcollection.azure_rm, google.cloud.gcp_compute |

You can point `-i` at a folder that holds both a static file and a plugin file. Ansible merges them into one inventory, and group_vars in that folder apply to groups from either source.

---

## 7. Esha's Restart, Replayed Properly

Esha rebuilt the inventory the same week. The changes were small, but each one closes a gap that caused the outage.

1. **Split by environment:** `inventories/staging` and `inventories/prod`, each with its own hosts.yml and group_vars. The same group name now means different servers in each folder.
2. **Safe default:** the project `ansible.cfg` sets `inventory = inventories/staging`, so forgetting `-i` can only ever hit staging.
3. **Label each environment:** `env_name` in group_vars/all.yml, printed at the start of every play.
4. **Preview first:** every run starts with `--list-hosts`.
5. **One at a time for risky changes:** the restart play uses `serial: 1`.

```yaml
---
- name: Restart payment workers
  hosts: payments
  become: true
  serial: 1
  tasks:
    - name: Restart the worker service
      ansible.builtin.systemd_service:
        name: pay-worker
        state: restarted
```

*restart-workers.yml. The play is unchanged in spirit; only the inventory around it is safer.*

```bash
ansible-playbook -i inventories/staging restart-workers.yml --list-hosts
```

```plaintext
playbook: restart-workers.yml

  play #1 (payments): Restart payment workers	TAGS: []
    pattern: ['payments']
    hosts (1):
      pay01.staging.internal
```

One host, clearly staging. The next week Esha restarted staging workers four times during testing, and production payments never noticed. When production needed the same change, it ran with `-i inventories/prod` during a quiet window, one server at a time.

---

## 8. Myths and Beginner Mistakes

**✅ Pros**

- Reality: an inventory can be a file, a folder, a plugin config or several of these merged.
- Reality: the same group name can safely mean different hosts in different inventories.
- Reality: all always exists, so hosts: all hits every host in whatever inventory you pass.
- Reality: ansible-inventory --graph and --list-hosts show the targets without touching servers.

**❌ Cons**

- Myth: the inventory is always one hosts file in /etc/ansible.
- Myth: staging and production need different group names to stay separate.
- Myth: hosts: all only means the hosts you have worked with before.
- Myth: the only way to know what a play hits is to run it and watch.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Mixing staging and prod in one file | A staging run hits production | One inventory folder per environment |
| Prod as the default inventory | Forgetting -i changes production | Make staging the default in ansible.cfg |
| Hard coding IPs in many places | Changes are missed and hosts drift | Use ansible_host once, in the inventory |
| Static files for autoscaled fleets | New instances are missed, dead ones fail | Use a dynamic inventory plugin |
| Never checking the parsed result | Typos silently drop hosts from groups | Run ansible-inventory --graph after every edit |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is an Ansible inventory? | Hosts, groups and variables; static files or dynamic plugins |
| What are all and ungrouped? | Built in groups; all is every host, ungrouped has no other group |
| group_vars vs host_vars? | Per group and per host files; host values win over group values |
| When do you use dynamic inventory? | Autoscaling or cloud fleets; aws_ec2 plugin with filters and keyed_groups |
| How do you avoid running on the wrong servers? | Separate inventories per environment, safe default, --list-hosts, --limit |

#### A weak answer and a strong one

> The inventory is the hosts file where we write the IP addresses of servers.

> The inventory is how Ansible knows which hosts exist, how they are grouped and how to reach them. We keep static YAML inventories per environment with group_vars and host_vars, and use the aws_ec2 plugin for autoscaled instances, grouped by tags. Before any risky run we check ansible-inventory --graph and --list-hosts. That habit came from an incident where a mixed staging and production group restarted live payment servers.

The strong answer covers both inventory types, how variables are organised and a safety habit backed by a real story.

---

## 10. Try This Today

This needs only Ansible on your machine. No servers are contacted, so it is free and safe.

- **Build it:** create the `inventories/prod` and `inventories/staging` folders from section 3 with the hosts.yml from section 2.
- **Inspect it:** run `ansible-inventory -i inventories/prod --graph` and `--host pay02.prod.internal`, then change host_vars and watch the result change.
- **Play with patterns:** try `web:payments`, `web:!web04.prod.internal` and `web[0:1]` with `ansible -i inventories/prod PATTERN --list-hosts`.
- **Break it:** misspell a group under `children` and see how --graph exposes it.

---

## 11. Key Takeaways

- The inventory lists hosts, groups and variables, and every play picks its targets from it.
- INI and YAML both work; YAML reads better as groups and variables grow.
- group_vars and host_vars keep variables out of the host list, and host values win.
- ansible-inventory --graph and --list-hosts show exactly what a run will touch.
- Use dynamic inventory plugins for cloud fleets that change often.
- Next up is **SSH Communication**, which explains how Ansible actually connects to each inventory host over SSH and how to make those connections fast and secure.
