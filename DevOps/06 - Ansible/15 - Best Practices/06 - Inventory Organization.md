# Inventory Organization

*Ansible › Best Practices*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-inventory-organization

Advik was a platform engineer at an insurance tech company in Gurugram. The whole fleet, 140 servers across staging and production, lived in one file called `hosts.ini`. The `[db]` group had four lines: two production database servers and two staging ones, told apart only by a comment above them. Everyone on the team knew the comment was there. Everyone had been careful for two years.

On the last day of the month, at 11:40 AM, a teammate needed to restart PostgreSQL on staging after a config change. The command was `ansible-playbook -i hosts.ini restart-db.yml`. The playbook said `hosts: db`. All four servers restarted, including the production primary, in the middle of the busiest renewal window of the month. For 18 minutes about 3,100 customers saw a payment error while renewing their policies.

Nobody had typed anything wrong. The inventory itself made the wrong target the default. Advik spent the next week fixing the structure so that this kind of mistake would need real effort to repeat.

![Map of this topic. A black header node reads Inventory Organization and points to six parts. One folder per env: production never mixes. Function and location: web, db, mumbai. Targeting safely: patterns and --limit. Guard rails: safe default and assert check. Dynamic sources: aws_ec2 beside hosts.yml. Interview questions: what they really ask.](../images/ansible-inventory-organization/1796032930809-731483744.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Inventory Organization Means

> 💡 **In one line**
> 
> Inventory organization is the way you split hosts into environment folders and clearly named groups, so the command you type makes the target obvious and the dangerous target hard to reach by accident.

An inventory answers one question for every run: *which machines will this touch?* A small project can survive with one file. A team of five people running playbooks against a hundred servers cannot, because every shortcut in the inventory becomes a shortcut to the wrong server.

Good organization comes down to three decisions. Separate environments physically. Group hosts by what they do and where they are. Add a guard rail that catches the mistakes the first two miss.

---

## 2. Three Ways to Group the Same Hosts

Every host has an environment, a function and a location. A clean inventory gives each of these its own mechanism instead of mixing them into long group names like `prod_mumbai_web`.

| Dimension | Examples | How to express it | Why |
|---|---|---|---|
| Environment | production, staging, dev | A separate inventory folder | One wrong flag cannot cross environments |
| Function | web, api, db, cache | Top level groups used in hosts: | Playbooks stay the same in every environment |
| Location | mumbai, hyderabad | Extra groups listing the same hosts | Lets you roll out one region at a time |
| Exceptions | a host on older hardware | host_vars for that one host | Keeps groups simple |

The key point is that group names stay identical across environments. Both production and staging have a `db` group. The playbook says `hosts: db`, and the `-i` path alone decides which servers that means.

---

## 3. One Folder per Environment

This is the layout Advik moved the team to. Each environment has its own hosts file and its own variables, and nothing is shared between the folders.

```plaintext
ansible/
  ansible.cfg
  restart-db.yml
  site.yml
  inventories/
    production/
      hosts.yml
      aws_ec2.yml
      group_vars/
        all/main.yml
        web/main.yml
      host_vars/
    staging/
      hosts.yml
      group_vars/
        all/main.yml
```

*Two inventories, same group names, completely separate hosts and variables.*

```yaml
all:
  children:
    web:
      hosts:
        prod-web-01:
          ansible_host: 10.20.1.11
        prod-web-02:
          ansible_host: 10.20.1.12
        prod-web-03:
          ansible_host: 10.30.1.11
    db:
      hosts:
        prod-db-01:
          ansible_host: 10.20.2.21
        prod-db-02:
          ansible_host: 10.30.2.21
    mumbai:
      hosts:
        prod-web-01:
        prod-web-02:
        prod-db-01:
    hyderabad:
      hosts:
        prod-web-03:
        prod-db-02:
```

*inventories/production/hosts.yml: host names start with the environment, and ansible_host holds the private IP.*

A host is defined once with its `ansible_host`, then simply listed again under its location group. Ansible treats it as one host that belongs to two groups. Putting `prod-` and `stg-` in host names also means every line of output tells you which environment you are touching.

```yaml
env_name: production
```

*inventories/production/group_vars/all/main.yml. Staging has the same file with env_name: staging.*

---

## 4. Seeing the Shape Before You Run Anything

Always look at an inventory before trusting it. The outputs below come from the production folder above, using ansible-core 2.21 on a laptop.

```bash
ansible-inventory -i inventories/production --graph
```

*`--graph` draws every group and the hosts inside it.*

```plaintext
@all:
  |--@ungrouped:
  |--@web:
  |  |--prod-web-01
  |  |--prod-web-02
  |  |--prod-web-03
  |--@db:
  |  |--prod-db-01
  |  |--prod-db-02
  |--@mumbai:
  |  |--prod-web-01
  |  |--prod-web-02
  |  |--prod-db-01
  |--@hyderabad:
  |  |--prod-web-03
  |  |--prod-db-02
```

Group names should be valid Python style identifiers: letters, numbers and underscores. A name like `web-servers` still loads, but Ansible warns about it, and it breaks some patterns and Jinja lookups.

```plaintext
[WARNING]: Invalid characters were found in group names but not replaced, use -vvvv to see details
```

---

## 5. Targeting Safely With Patterns and --limit

Function and location groups pay off when you combine them. Ansible host patterns support union with `:`, intersection with `:&` and exclusion with `:!`. Use `--list-hosts` to preview, which never connects to anything.

```bash
ansible -i inventories/production 'web:&mumbai' --list-hosts
ansible -i inventories/production 'web:!prod-web-03' --list-hosts
```

*Quote patterns so the shell does not treat & or ! specially.*

```plaintext
  hosts (2):
    prod-web-01
    prod-web-02
  hosts (2):
    prod-web-01
    prod-web-02
```

![How the pattern web:&mumbai resolves. In the top row are two white nodes side by side: group web with prod-web-01, prod-web-02 and prod-web-03, and group mumbai with prod-web-01, prod-web-02 and prod-db-01. Both feed a yellow node, pattern web:&mumbai, which keeps hosts that are in both groups. The black result node shows 2 hosts: prod-web-01 and prod-web-02.](../images/ansible-inventory-organization/1796032932239-429018856.png)

*Intersection keeps only hosts present in both groups.*

Notice that `prod-db-01` sits in mumbai but not in web, and `prod-web-03` sits in web but not in mumbai, so both drop out. Reading a pattern this way, group by group, is a habit worth building before you ever touch production.

The same pattern works with `ansible-playbook --limit`, so a regional rollout becomes `--limit 'web:&mumbai'` first, then `--limit 'web:&hyderabad'`.

#### The flag that quietly merges environments

Ansible accepts `-i` more than once and merges every source. That is handy for combining static and dynamic sources inside one environment, and dangerous across environments.

```bash
ansible -i inventories/production -i inventories/staging db --list-hosts
```

```plaintext
  hosts (3):
    prod-db-01
    prod-db-02
    stg-db-01
```

> **Note**
> 
> Never pass two environment folders in one command. If a script builds the -i argument from variables, print the final command and run --list-hosts first.

---

## 6. Guard Rails: A Safe Default and an Assert

Folders make mistakes harder. Two small additions make them very hard.

#### Make staging the default

```plaintext
[defaults]
inventory = inventories/staging
```

*ansible.cfg in the project root. Forgetting -i now targets staging, never production.*

```bash
ansible db --list-hosts
```

```plaintext
  hosts (1):
    stg-db-01
```

#### Make risky playbooks confirm the environment

```yaml
- name: Restart PostgreSQL
  hosts: db
  gather_facts: false
  serial: 1
  pre_tasks:
    - name: Refuse to run against the wrong environment
      ansible.builtin.assert:
        that:
          - target_env is defined
          - target_env == env_name
        fail_msg: "Inventory is {{ env_name }} but target_env is {{ target_env | default('unset') }}"
        success_msg: "Environment check passed for {{ env_name }}"
  tasks:
    - name: Restart the postgresql service
      ansible.builtin.service:
        name: postgresql
        state: restarted
      become: true
```

*restart-db.yml: the operator must say which environment they mean, and it must match the inventory.*

Here is what happens when someone points at production while believing it is staging. The output is from ansible-core 2.21, shortened slightly.

```bash
ansible-playbook -i inventories/production restart-db.yml -e target_env=staging
```

```plaintext
PLAY [Restart PostgreSQL] ******************************************************

TASK [Refuse to run against the wrong environment] *****************************
[ERROR]: Task failed: Action failed: Inventory is production but target_env is staging
fatal: [prod-db-01]: FAILED! => {
    "assertion": "target_env == env_name",
    "changed": false,
    "evaluated_to": false,
    "msg": "Inventory is production but target_env is staging"
}

PLAY RECAP *********************************************************************
prod-db-01                 : ok=0    changed=0    unreachable=0    failed=1    skipped=0    rescued=0    ignored=0
```

With `serial: 1`, the first batch fails and Ansible stops the play. Nothing was restarted, and `prod-db-02` was never even tried.

![Flow of a guarded run from top to bottom. ansible-playbook runs with -i inventories/production and -e target_env=staging. Then group_vars/all loads env_name: production. Then a yellow pre_tasks assert checks whether target_env equals env_name. If no, a black node says the play stops and no service is touched. If yes, tasks run with serial 1, one host at a time.](../images/ansible-inventory-organization/1796032933934-624434624.png)

*The environment check runs before any real task.*

#### Advik's cleanup, in order

1. **Export the truth:** `ansible-inventory -i hosts.ini --list` to capture every host and variable before changing anything.
2. **Split by environment:** create `inventories/production` and `inventories/staging`, and move each host into exactly one.
3. **Rename:** give hosts a `prod-` or `stg-` prefix and fix any group name with dashes.
4. **Add location groups:** `mumbai` and `hyderabad`, listing existing hosts.
5. **Set the safe default:** point `ansible.cfg` at staging.
6. **Guard risky playbooks:** add the `target_env` assert to restarts, migrations and deletes.
7. **Compare:** run `--graph` on both folders and check every old host appears exactly once.

> 💡 **What changed**
> 
> Three months later a new joiner ran the restart playbook with the production inventory and target_env=staging, copied from an old chat message. The assert failed on the first host and the play stopped. The production database never noticed, and the only cost was a two line message in the team channel.

---

## 7. Static and Dynamic Sources Together

In the cloud, servers come and go, so a static list goes stale. An inventory folder can hold several sources, and Ansible merges them. Advik kept fixed hosts in `hosts.yml` and added an AWS source beside it.

```yaml
plugin: amazon.aws.aws_ec2
regions:
  - ap-south-1
filters:
  tag:Environment: production
  instance-state-name: running
keyed_groups:
  - key: tags.Role
    prefix: role
hostnames:
  - private-ip-address
```

*inventories/production/aws_ec2.yml: the file name must end in aws_ec2.yml or aws_ec2.yaml. It needs the amazon.aws collection and AWS credentials.*

- **filters:** only running instances tagged Environment=production, so the staging folder can never discover production machines.
- **keyed_groups:** an instance tagged Role=web joins a group called `role_web`.
- **hostnames:** uses private IPs, which suits servers reached through a bastion or VPN.

---

## 8. Common Myths

**✅ Pros**

- Reality: environment folders remove a whole class of mistakes that care alone cannot.
- Reality: group names should be identical across environments; the folder decides the hosts.
- Reality: multiple -i flags merge sources, so one command can span environments.
- Reality: --list-hosts previews a target without connecting to any machine.

**❌ Cons**

- Myth: one inventory with comments is fine if everyone is careful.
- Myth: groups should carry the environment in their name, like prod_db.
- Myth: passing -i twice just uses the last one.
- Myth: you only know the real target once the playbook starts.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Staging and production in one file | A plain hosts: db hits both | One inventory folder per environment |
| Production as the default inventory | Forgetting -i touches live servers | Point ansible.cfg at staging |
| Environment inside group names | Playbooks differ per environment | Same group names, different folders |
| Dashes in group names | Warnings and broken patterns | Use letters, numbers and underscores |
| Copying a host into every group with new vars | Values conflict and drift | Define the host once, list it elsewhere |
| Running risky plays without a preview | Surprise targets | Run --list-hosts or --check first |

---

## 10. Interview Questions on This Topic

This topic usually comes up as a story question: tell me about a time something ran against the wrong servers.

| Question | What a strong answer includes |
|---|---|
| How do you separate environments in Ansible? | One inventory folder each, same group names, own group_vars |
| How do you target only web servers in Mumbai? | Pattern web:&mumbai with --limit, previewed with --list-hosts |
| What happens if you pass -i twice? | Sources merge, useful within one environment, risky across them |
| How do you stop a play hitting production by mistake? | Safe default inventory plus an assert on target_env |
| How do you mix cloud hosts with fixed ones? | aws_ec2.yml beside hosts.yml in the same folder, filtered by tag |

#### A weak answer and a strong one

> I keep all servers in the hosts file and I use groups for production and staging. I am careful to check before running.

> Each environment gets its own inventory folder with the same group names, so playbooks never change and the -i path decides the hosts. Hosts are grouped by function and by region for staged rollouts. ansible.cfg defaults to staging, and risky playbooks assert that target_env matches env_name from group_vars. After a restart once hit a production database from a shared file, that assert has stopped at least one repeat.

The strong answer explains structure, safety and a real incident, which is exactly what an interviewer is listening for.

---

## 11. Try This Today

Everything here runs locally with free tools and never connects to a server.

- **Install:** `python3 -m pip install ansible-core` in a virtual environment.
- **Build:** create the production and staging folders from section 3 with the same group names.
- **Explore:** run `--graph`, then try `'web:&mumbai'`, `'web:!prod-web-03'` and two `-i` flags with `--list-hosts`.
- **Guard:** add the ansible.cfg default and the assert playbook, then run it with the wrong target_env and watch it stop.

---

## 12. Key Takeaways

- Give every environment its own inventory folder with its own group_vars and host_vars.
- Keep group names identical across environments and group by function and location.
- Preview targets with --list-hosts and combine groups with :& and :! patterns.
- Multiple -i flags merge sources, so never mix environment folders in one command.
- Default to staging in ansible.cfg and assert target_env in risky playbooks.
- Next up is **Code Readability**, which shows how to write tasks, names and playbooks that the next engineer can understand at a glance.
