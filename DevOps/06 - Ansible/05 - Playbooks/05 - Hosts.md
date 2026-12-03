# Hosts

*Ansible › Playbooks*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-hosts

Saanvi was a DevOps engineer at an edtech company in Hyderabad that ran live coding classes every evening. Production was 12 Ubuntu servers: 4 web, 4 API, 2 PostgreSQL and 2 HAProxy load balancers. Three more servers formed staging. All 15 lived in one `inventory.ini`, and the team had a small patch playbook that upgraded packages and rebooted. Its play started with `hosts: all`, and everyone "just remembered" to add `--limit staging`.

One Thursday at 7:40 PM Saanvi wanted to test a kernel update on staging before the weekend. The command went out without the `--limit`. Ansible did exactly what the play said. Within two minutes all 12 production servers were upgrading and rebooting, five at a time. About 2,400 students were thrown out of live classes for 9 minutes, and the support team got 300 tickets before dinner. Nothing was wrong with Ansible. The problem was one line: `hosts`.

![Map of this topic. A black header node says Hosts and points to six parts. The hosts line, which servers a play hits. Preview first, with --list-hosts and --limit. Host patterns, with union, and, not and index. Saanvi's patch night, where 12 servers rebooted. How the list is built, from pattern to inventory to limit. And interview questions, what they really ask.](../images/ansible-hosts/1796032363235-433260403.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the hosts Line Does

> 💡 **In one line**
> 
> The hosts keyword is the required line in every play that holds a host pattern, such as a group name or a combination of groups, which Ansible matches against the inventory to decide exactly which servers that play's tasks will run on.

Tasks say *what* to do. The `hosts` line says *where*. It does not list IP addresses. It holds a **pattern** that Ansible resolves against the inventory every time the playbook runs. Add a server to the `web` group, and every play with `hosts: web` picks it up on the next run with no playbook change.

That is powerful and dangerous in equal measure. A pattern that is too wide, like `all`, reaches every machine the inventory knows about. The safest playbooks make the target narrow, obvious and easy to check before anything runs.

Two small details are worth knowing early. First, the same patterns work for ad hoc commands, so `ansible 'web:&canary' -m ansible.builtin.ping` targets exactly what `hosts: web:&canary` would. Second, `hosts: localhost` works even when localhost is not in the inventory. Ansible creates an implicit localhost that runs tasks on the control node itself, which is handy for API calls and local file work, but it is not part of `all`.

---

## 2. The Inventory Behind the Pattern

A pattern only means something next to an inventory. Here is the one Saanvi's team used, trimmed slightly. The IP addresses are private ones from their VPC.

```plaintext
[web]
web-01 ansible_host=10.20.1.11
web-02 ansible_host=10.20.1.12
web-03 ansible_host=10.20.1.13
web-04 ansible_host=10.20.1.14

[api]
api-01 ansible_host=10.20.2.21
api-02 ansible_host=10.20.2.22
api-03 ansible_host=10.20.2.23
api-04 ansible_host=10.20.2.24

[db]
db-01 ansible_host=10.20.3.31
db-02 ansible_host=10.20.3.32

[lb]
lb-01 ansible_host=10.20.0.5
lb-02 ansible_host=10.20.0.6

[canary]
web-01
api-01

[staging]
stg-web-01 ansible_host=10.30.1.11
stg-api-01 ansible_host=10.30.2.21
stg-db-01 ansible_host=10.30.3.31

[production:children]
web
api
db
lb
```

*inventory.ini in INI format. production is a parent group made of four child groups.*

To see the group tree, run `ansible-inventory -i inventory.ini --graph`. This output is from ansible-core 2.x, trimmed to the top of the tree:

```plaintext
@all:
  |--@ungrouped:
  |--@canary:
  |  |--web-01
  |  |--api-01
  |--@staging:
  |  |--stg-web-01
  |  |--stg-api-01
  |  |--stg-db-01
  |--@production:
  |  |--@web:
  |  |  |--web-01
  |  |  |--web-02
  |  |  |--web-03
  |  |  |--web-04
```

Notice that `all` contains staging *and* production. That single fact caused Saanvi's outage.

---

## 3. Host Patterns You Will Actually Use

Every result below was checked with `ansible -i inventory.ini '<pattern>' --list-hosts` against the inventory above.

| Pattern | Meaning | Result with this inventory |
|---|---|---|
| all or * | Every host in the inventory | All 15 hosts, staging included |
| web | One group | web-01 to web-04 |
| web:api or web,api | Union, either group | 8 hosts |
| production:!db | Exclude a group | 10 hosts, no databases |
| web:&canary | Intersection, in both groups | web-01 only |
| web[0] | First host of a group | web-01 |
| web[-1] | Last host of a group | web-04 |
| web[0:2] | Slice, end index included | web-01, web-02, web-03 |
| web-0* | Wildcard on host names | web-01 to web-04 |
| ~(web\|api)-0[12] | Regular expression, starts with ~ | web-01, web-02, api-01, api-02 |

Patterns can also be a YAML list, which reads well in longer plays:

```yaml
---
- name: Rotate logs on web and api servers
  hosts:
    - web
    - api
  gather_facts: false

  tasks:
    - name: Show which host is running
      ansible.builtin.debug:
        msg: "{{ inventory_hostname }}"
```

*A list under hosts works like web,api.*

> **Note**
> 
> When you mix operators, Ansible does not read left to right. It applies unions (: and ,) first, then intersections (&), then exclusions (!). So web:!canary:api still excludes web-01 and api-01, even though api comes after the exclusion. Quote patterns with ! or & in the shell, or bash will try to interpret them.

---

## 4. How Ansible Builds the Host List

When a play starts, Ansible works through a fixed chain before any task runs.

![How Ansible builds the host list, top to bottom. The play pattern, hosts: production:!db. The inventory lookup, where groups become host names. The --limit flag is applied and only the overlap stays, highlighted in yellow. The final host list, which is what --list-hosts prints. Then tasks run, in forks or serial batches, shown in black.](../images/ansible-hosts/1796032363877-710519236.png)

*--limit can only narrow the play's hosts, never widen them.*

- **Pattern:** the value of `hosts`, after any variables in it are filled in.
- **Inventory:** groups and patterns turn into a list of host names, in inventory order unless the play sets `order`.
- **Limit:** `--limit` (or `-l`) keeps only hosts that match both the play and the limit.
- **Run:** tasks then run on that final list, `forks` hosts at a time, or in `serial` batches.

The `order` play keyword accepts `inventory` (the default), `reverse_inventory`, `sorted`, `reverse_sorted` and `shuffle`. It changes the order hosts are processed in, which matters when `serial: 1` reboots them one at a time.

---

## 5. Preview Before You Run

`--list-hosts` resolves everything and prints the final list without connecting to a single server. It takes under a second, and it would have saved Saanvi's Thursday.

```bash
ansible-playbook -i inventory.ini patch.yml -e target=production --limit 'web[0]:api[0]' --list-hosts
```

*Production as the target, narrowed to the first web and first API server.*

```plaintext
playbook: patch.yml

  play #1 (production): Patch and reboot servers	TAGS: []
    pattern: ['production']
    hosts (2):
      web-01
      api-01
```

If a pattern matches nothing, Ansible warns and moves on instead of failing. With ansible-core 2.x, running the playbook with the typo `-e target=wbe` prints this:

```plaintext
[WARNING]: Could not match supplied host pattern, ignoring: wbe

PLAY [Patch and reboot servers] ************************************************
skipping: no hosts matched

PLAY RECAP *********************************************************************
```

A play that quietly does nothing can be as bad as one that does too much, so read the count, not just the absence of errors.

---

## 6. Make the Target a Choice, Not a Default

The real fix is to stop playbooks from having a dangerous default. Saanvi's team changed the patch play to take its target from a variable:

```yaml
---
- name: Patch and reboot servers
  hosts: "{{ target }}"
  become: true
  serial: 1
  order: inventory

  tasks:
    - name: Upgrade all packages
      ansible.builtin.apt:
        upgrade: dist
        update_cache: true

    - name: Reboot and wait for the host to come back
      ansible.builtin.reboot:
        reboot_timeout: 600
```

*patch.yml: no target means no run. serial: 1 reboots one server at a time.*

Run it without `-e target=...` and nothing happens. ansible-core 2.19 and later print an error like this:

```plaintext
[ERROR]: Error processing keyword 'hosts': 'target' is undefined
Origin: /home/saanvi/ops/patch.yml:3:10

1 ---
2 - name: Patch and reboot servers
3   hosts: "{{ target }}"
           ^ column 10
```

The second change was to split the inventory by environment, so staging and production can never meet in one `all`:

```plaintext
inventories/
  staging/
    hosts.ini
    group_vars/
  production/
    hosts.ini
    group_vars/
```

![A safe targeting flow in two rows. Top row: pick the inventory with -i inventories/production. Set the target with -e target=web, highlighted in yellow. Preview with --list-hosts. Bottom row: does the count look right, 4 web servers expected, highlighted in yellow. Canary first with --limit web 0 . Then the full run with serial: 1, shown in black.](../images/ansible-hosts/1796032364555-343050903.png)

*Every risky run follows the same habit: choose, preview, canary, then the rest.*

---

## 7. Saanvi's Patch Night, Done Properly

Two weeks later the same kernel update went to production, this time at 2 AM, with no classes running.

1. **Staging first:** `-i inventories/staging -e target=all`, which in that inventory means only the 3 staging servers.
2. **Preview production:** `-i inventories/production -e target=web --list-hosts` showed exactly 4 hosts.
3. **Canary:** the same command with `--limit 'web[0]'` patched only web-01. Saanvi checked the site and the logs.
4. **Roll the tier:** the full web run, one server at a time thanks to `serial: 1`, while HAProxy sent traffic to the other three.
5. **Repeat per tier:** api, then lb, then db last with a short planned window.
6. **Write it down:** the runbook now starts with the `--list-hosts` step in bold.

The whole production patch took 47 minutes. No student session dropped, and the support inbox stayed empty.

> 💡 **What changed**
> 
> Saanvi did not get faster at typing. The playbook stopped assuming a target, the inventory stopped mixing environments, and every run began with a one second preview. The blast radius of a forgotten flag went from 12 servers to zero.

---

## 8. Common Myths

**✅ Pros**

- Reality: hosts holds a pattern resolved against the inventory on every run.
- Reality: --limit can only narrow the play's hosts; it never adds new ones.
- Reality: a pattern that matches nothing only warns, so a typo can silently skip work.
- Reality: all means every host in that inventory, so separate inventories keep it safe.

**❌ Cons**

- Myth: hosts is a fixed list of servers written into the playbook.
- Myth: --limit can point a play at hosts outside its hosts line.
- Myth: a wrong group name always stops the run with an error.
- Myth: hosts: all is fine as long as everyone remembers --limit.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| hosts: all in a risky playbook | One missing flag hits every server | Use a group or a required target variable |
| Staging and production in one inventory | all and wide patterns cross environments | One inventory folder per environment |
| Skipping --list-hosts | You learn the real target after the damage | Preview every unfamiliar or risky run |
| Unquoted ! or & in bash | The shell mangles the pattern | Wrap patterns in single quotes |
| Assuming web[0:2] is two hosts | Three servers change instead of two | Remember the end index is included |
| Ignoring No hosts matched | A typo skips the whole play silently | Treat a zero count as a failure |

---

## 10. Interview Questions on This Topic

Interviewers like this topic because it tests safety habits, not just syntax.

| Question | What a strong answer includes |
|---|---|
| What does hosts in a play do? | Holds a pattern matched against the inventory at run time |
| How do you target web servers except one? | web:!web-03, quoted in the shell |
| What is the difference between hosts and --limit? | --limit intersects with hosts and can only narrow it |
| How do you check targets before running? | --list-hosts, plus --check on a canary |
| How do you stop a playbook hitting production by mistake? | Required target variable, separate inventories, preview, serial |

#### A weak answer and a strong one

> The hosts line has the list of servers. I usually use all and pass --limit when I need to.

> hosts takes a pattern, such as a group, web:&canary or production:!db, and Ansible resolves it against the inventory on every run; --limit can only narrow that list. For risky playbooks I make the target a required variable, keep one inventory per environment, preview with --list-hosts and start with a canary. We moved to that after a missing --limit rebooted 12 production servers during live classes.

The strong answer shows pattern knowledge, explains how --limit really works, and proves the habits came from real experience.

---

## 11. Try This Today

This exercise never connects to a server, so it is completely free. You only need Ansible on a Linux machine, WSL or a Mac.

- **Create:** the `inventory.ini` from section 2. The IP addresses do not need to exist.
- **Test patterns:** run `ansible -i inventory.ini 'production:!db' --list-hosts` and every other pattern from the table in section 3. Predict the result before you press Enter.
- **Try the traps:** run `web[0:2]`, a misspelt group, and `web:!canary:api`. Explain each result.
- **Make it safe:** write `patch.yml` with `hosts: "{{ target }}"`, then run `ansible-playbook -i inventory.ini patch.yml --list-hosts` with and without `-e target=staging`.

---

## 12. Key Takeaways

- The hosts line holds a pattern, resolved against the inventory every time the play runs.
- Unions apply first, then intersections with &, then exclusions with !, whatever their position.
- --limit only narrows the play's hosts, and web[0:2] includes the end index.
- --list-hosts shows the exact target in a second without touching any server.
- Required target variables and one inventory per environment stop most targeting accidents.
- Next up is **Variables**, which shows how to keep values like versions, ports and targets out of your tasks and in one place.
