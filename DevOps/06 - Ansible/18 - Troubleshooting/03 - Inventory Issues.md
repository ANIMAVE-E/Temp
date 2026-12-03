# Inventory Issues

*Ansible › Troubleshooting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-inventory-issues

Yuvan managed 60 Linux servers for an insurance company in Chennai, and every month a GitLab pipeline ran an Ansible playbook that patched them in three waves: web, app and database. In October a teammate cleaned up the inventory. The old INI file became a tidy YAML file, and the group `dbservers` became `db_servers` to match the naming standard. Review approved, merge done.

The November patch pipeline went green. So did December's. Five weeks later an internal security scan listed 12 database servers with packages more than a month old, and the audit team wanted to know why the "successful" pipeline had skipped them. Yuvan opened the job log and found one yellow line that nobody had read: `Could not match supplied host pattern, ignoring: dbservers`. The database play had matched zero hosts, done nothing and exited with code 0. Inventory problems rarely crash. They quietly make Ansible do less than you think.

![Map of this topic. A black header node, Inventory Issues, points to six parts in a dashed box. Top row: what goes wrong, hosts, groups and variables, in yellow; how inventory is built, sources, plugins and merge; and warnings to never ignore, no hosts matched. Bottom row: see what was parsed with ansible-inventory, in yellow; Yuvan's green pipeline, 12 servers unpatched; and interview questions, what they really ask, in grey.](../images/ansible-inventory-issues/1796033121806-224387004.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Inventory Issue Is

> 💡 **In one line**
> 
> An inventory issue is any gap between the hosts, groups and variables you think Ansible has and the ones it actually parsed, such as a file that failed to load, a group name that does not match the play, or a vars file that never attached to its host.

Ansible only knows what the inventory tells it. If the inventory says nothing about a host, that host does not exist for Ansible, and no error is raised by default. That is why inventory bugs are dangerous: a broken playbook shouts, but a broken inventory just runs on fewer servers, or with the wrong variables, and still reports success.

The good news is that these problems fall into a small number of patterns, and one tool, `ansible-inventory`, shows you exactly what Ansible parsed. This lesson walks through the patterns and the checks that catch them.

---

## 2. How Ansible Builds Its Inventory

Every run builds the inventory the same way, before the first task. A problem at any step changes what the later steps see.

![Five steps from top to bottom. Inventory source, from -i, ansible.cfg or /etc/ansible/hosts. Plugins try to parse it: yaml, ini, auto and script. Hosts and groups, with names exactly as written, in yellow. Variables merge, with group_vars and host_vars files matched by name. Finally, in black, pattern match: the hosts line of the play picks the hosts.](../images/ansible-inventory-issues/1796033122627-448145134.png)

*If a name is different at any step, the later steps silently miss it.*

- **Source:** the `-i` flag wins. Without it, Ansible uses `inventory` from the ansible.cfg it loaded, and without that, `/etc/ansible/hosts`. You can pass a file, a directory or a comma separated host list.
- **Plugins:** enabled inventory plugins try the source in order. A plain YAML file is read by the `yaml` plugin, an INI file by `ini`, and cloud files like `prod.aws_ec2.yml` by `auto`, which loads the plugin named inside.
- **Names:** a host is known by its inventory name, such as `db01.prod.internal`. `ansible_host` is only the address used to connect.
- **Variables:** `group_vars/<group>.yml` and `host_vars/<host>.yml` attach only when the file name matches the group or host name exactly, and the folders sit beside the inventory or the playbook.
- **Patterns:** the `hosts:` line of the play and `--limit` select from the groups and hosts that exist. Unknown names are dropped with a warning.

---

## 3. Warnings You Must Never Ignore

These are the messages that point straight at an inventory problem. All are warnings by default, so the run continues.

| Message | What it means | Usual cause |
|---|---|---|
| Unable to parse ... as an inventory source | No plugin could read that file or path | Wrong -i path, YAML syntax error, wrong file extension |
| No inventory was parsed, only implicit localhost is available | Every source failed | Typo in -i or in ansible.cfg inventory |
| Could not match supplied host pattern, ignoring: X | No group or host called X exists | Renamed group, typo in hosts: or --limit |
| skipping: no hosts matched | The play selected zero hosts | Follows the warning above |
| Invalid characters were found in group names | A group name has dashes or other characters | Names like web-servers; use web_servers |
| Ansible is being run in a world writable directory | The local ansible.cfg is ignored for safety | Shared folders, /tmp, some WSL mounts |

Here is Yuvan's database play against the new inventory. On ansible-core 2.21 the output is just this, and the exit code is 0.

```bash
ansible-playbook -i inventory/ patch-db.yml
echo "exit=$?"
```

```plaintext
[WARNING]: Could not match supplied host pattern, ignoring: dbservers

PLAY [Patch database servers] **************************************************
skipping: no hosts matched

PLAY RECAP *********************************************************************

exit=0
```

An empty PLAY RECAP is the giveaway. A real run lists every host with its ok and changed counts.

---

## 4. See What Ansible Really Parsed

`ansible-inventory` reads the inventory exactly like a playbook would, then prints it. It never connects to any host, so it is safe to run anywhere.

```bash
ansible-inventory -i inventory/ --graph
ansible-inventory -i inventory/ --graph --vars db_servers
ansible-inventory -i inventory/ --host db01.prod.internal
ansible-playbook -i inventory/ patch-db.yml --list-hosts
```

*--graph shows the tree, --vars adds variables, --host shows one host's final variables, and --list-hosts shows what a play would target.*

Against Yuvan's inventory folder the first command prints this; your groups will differ.

```plaintext
@all:
  |--@ungrouped:
  |--@web_servers:
  |  |--web01.prod.internal
  |  |--web02.prod.internal
  |--@app_servers:
  |  |--app01.prod.internal
  |  |--app02.prod.internal
  |--@db_servers:
  |  |--db01.prod.internal
  |  |--db02.prod.internal
```

And `--list-hosts` on the playbook makes the mismatch obvious before anything runs:

```plaintext
[WARNING]: Could not match supplied host pattern, ignoring: dbservers

playbook: patch-db.yml

  play #1 (dbservers): Patch database servers	TAGS: []
    pattern: ['dbservers']
    hosts (0):
```

- **--graph:** fastest way to see group names and membership. Compare them letter by letter with the play's hosts line.
- **--list:** full JSON, including `_meta.hostvars`. Add `--yaml` for easier reading.
- **--host:** the merged variables for one host from inventory, group_vars and host_vars. Facts and play vars are not included.
- **--list-hosts:** the hosts each play would run on. Zero means the play will do nothing.

---

## 5. Variables That Never Load

The second class of problem is quieter still: the host matches, but its variables are wrong. The most common cause is a vars file whose name does not match the inventory name.

```plaintext
inventory/
  hosts.yml
  group_vars/
    db_servers.yml
  host_vars/
    db01.yml
```

*Yuvan's inventory folder. The host is called db01.prod.internal, but its vars file is db01.yml.*

```yaml
all:
  children:
    db_servers:
      hosts:
        db01.prod.internal:
          ansible_host: 10.30.2.21
        db02.prod.internal:
          ansible_host: 10.30.2.22
```

*Part of inventory/hosts.yml. In YAML inventory, hosts is a dictionary of names, not a list.*

```bash
ansible-inventory -i inventory/ --host db01.prod.internal
```

```plaintext
{
    "ansible_host": "10.30.2.21",
    "patch_window": "sunday_0200"
}
```

*patch_window came from group_vars/db_servers.yml. pg_max_connections from host_vars/db01.yml is missing.*

The fix is to rename `host_vars/db01.yml` to `host_vars/db01.prod.internal.yml`. Two more traps live in the same area:

- **Hosts as a list:** writing `hosts:` followed by `- db01` in YAML inventory fails with `Invalid "hosts" entry for "db_servers" group, requires a dictionary`, and the whole file is then skipped as unparsable.
- **Folders in the wrong place:** group_vars and host_vars only load from beside the inventory source or beside the playbook. A `group_vars` folder anywhere else is ignored without a warning.

> **Note**
> 
> Duplicated hosts are fine. A host can sit in several groups, and Ansible merges the group variables. If two groups at the same level set the same variable, the result depends on group names and ansible_group_priority, so check the final value with --host instead of guessing.

---

## 6. Make Inventory Problems Fail Loudly

Warnings scroll past in CI. Turn the two most dangerous ones into errors so the pipeline goes red instead of green.

```plaintext
[defaults]
inventory = inventory/

[inventory]
host_pattern_mismatch = error
unparsed_is_failed = True
```

*Part of ansible.cfg. A pattern that matches nothing now stops the play, and an inventory that fails to parse stops the run.*

With that setting, the same command on ansible-core 2.21 prints an error and exits with code 1:

```plaintext
[ERROR]: Could not match supplied host pattern, ignoring: dbservers
exit=1
```

For extra safety, add a cheap pre check to the pipeline that asserts the expected host count before patching starts.

```bash
#!/usr/bin/env bash
set -euo pipefail
export ANSIBLE_HOST_PATTERN_MISMATCH=error
export ANSIBLE_INVENTORY_UNPARSED_FAILED=true
count=$(ansible db_servers -i inventory/ --list-hosts | tail -n +2 | wc -l | tr -d ' ')
if [ "$count" -lt 12 ]; then
  echo "Expected 12 database hosts, found $count"
  exit 1
fi
echo "Inventory OK: $count database hosts"
```

*check-inventory.sh. It fails the job if the group is missing or has fewer hosts than expected.*

> 💡 **Zero hosts is not success**
> 
> A play that matched nothing did not succeed. It did not run. Treat "skipping: no hosts matched" and an empty PLAY RECAP as failures in your head, and make your configuration treat them the same way.

![Triage flow for inventory problems. A play did too little, or nothing at all, leads to a yellow question: did the host match? If no, run ansible-inventory --graph and check group names and the -i path. If yes but with wrong values, run ansible-inventory --host and check vars file names. Both lead to a black final node: fix it and make it loud, so a pattern mismatch becomes an error.](../images/ansible-inventory-issues/1796033123396-261854891.png)

*Two questions and two commands cover most inventory bugs.*

---

## 7. Yuvan's Audit, Replayed Properly

Here is how Yuvan closed the audit finding in one afternoon, and made sure it could not repeat.

1. **Confirm the gap:** `ansible-playbook -i inventory/ patch-db.yml --list-hosts` shows `hosts (0)` for the database play.
2. **Find the real name:** `ansible-inventory -i inventory/ --graph` shows the group is now `db_servers`.
3. **Fix the play:** change `hosts: dbservers` to `hosts: db_servers` and run `--list-hosts` again: 12 hosts.
4. **Check the variables:** `--host db01.prod.internal` reveals the missing `pg_max_connections`; rename the host_vars files to the full names.
5. **Make it loud:** add `host_pattern_mismatch = error` and `unparsed_is_failed = True` to ansible.cfg, plus the host count check in the pipeline.
6. **Patch:** run the database wave in the Sunday window and confirm 12 hosts in the PLAY RECAP.

The January run listed all 60 servers in the recap. A month later another teammate renamed a group again, and this time the pipeline went red within 20 seconds, before any server was touched.

---

## 8. Common Myths

**✅ Pros**

- Reality: a play that matches no hosts exits 0 by default.
- Reality: ansible-inventory shows the parsed result without connecting to any host.
- Reality: vars files attach by exact inventory name, not by IP or short name.
- Reality: two ansible.cfg settings turn the silent cases into errors.

**❌ Cons**

- Myth: if the pipeline is green, every host was configured.
- Myth: the only way to test inventory is to run a playbook.
- Myth: host_vars/db01.yml applies to db01.prod.internal automatically.
- Myth: inventory warnings cannot be made fatal.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Renaming a group without searching playbooks | Plays match zero hosts and still pass | grep the repo for the old name and run --list-hosts |
| Short names in host_vars with full names in inventory | Host variables silently missing | Name files exactly like inventory hosts |
| Writing hosts as a YAML list | File fails to parse and is skipped | Make hosts a dictionary of names |
| Dashes in group names | Warnings, and the name is not a valid variable | Use underscores, such as db_servers |
| Running from a world writable folder | Project ansible.cfg ignored, wrong inventory used | Move the project or set ANSIBLE_CONFIG explicitly |

---

## 10. Interview Questions on This Topic

Inventory troubleshooting comes up often for roles that own fleets of servers.

| Question | What a strong answer includes |
|---|---|
| How do you see what Ansible parsed? | ansible-inventory --graph, --list and --host; --list-hosts on the playbook |
| A play skipped some servers but passed. Why? | Pattern mismatch, renamed group, wrong -i or ansible.cfg, exit code 0 by default |
| Why might host_vars not apply? | File name must match the inventory name exactly, folder must sit beside inventory or playbook |
| How do you make CI catch this? | host_pattern_mismatch = error, unparsed_is_failed = True, host count check |
| inventory_hostname vs ansible_host? | Name used for groups and vars files versus the address used to connect |

#### A weak answer and a strong one

> I would check the inventory file and run the playbook again with -vvv.

> First I run --list-hosts on the playbook to see what it targets, then ansible-inventory --graph to compare group names, and --host on one server to see its merged variables. If a pattern matched nothing, that is a renamed group or the wrong inventory path, and the run still exits 0. To stop it happening again I set host_pattern_mismatch to error and add a host count check in CI. That exact setup caught a renamed group in our pipeline before it touched a server.

The strong answer uses read only checks first, knows that the silent case exits 0, and ends with a permanent guard.

---

## 11. Try This Today

This runs on your laptop or a free tier VM in about 15 minutes and needs no remote servers.

- **Install:** `python3 -m venv ~/ansible-lab && ~/ansible-lab/bin/pip install ansible-core`.
- **Build:** an `inventory/hosts.yml` with groups `web_servers` and `db_servers`, two hosts each, plus `group_vars/db_servers.yml` and a `host_vars` file with a short host name.
- **Inspect:** run `ansible-inventory -i inventory/ --graph --vars` and `--host` on each host. Spot the variable that did not attach.
- **Break:** write a play with `hosts: dbservers`, run it with `--list-hosts`, then run it for real and print `echo $?`.
- **Make it loud:** run again with `ANSIBLE_HOST_PATTERN_MISMATCH=error` and watch the exit code change to 1.

---

## 12. Key Takeaways

- Inventory problems rarely crash; they make Ansible run on fewer hosts or with wrong variables.
- A play that matches no hosts prints a warning and exits 0 by default.
- ansible-inventory --graph, --list and --host show exactly what was parsed, without connecting.
- group_vars and host_vars attach only by exact group or host name.
- host_pattern_mismatch = error and unparsed_is_failed = True turn silent gaps into red pipelines.
- Next up is **SSH Problems**, which covers unreachable hosts, refused keys and host key errors once the inventory is right.
