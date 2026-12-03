# setup

*Ansible › Modules*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-setup

Aadhya was a platform engineer at a logistics company in Chennai. Their warehouse and dispatch apps ran on about 600 Linux servers, and every night at 1 AM an Ansible playbook applied the security baseline: patches, SSH settings and a few kernel parameters. For a year it was boring, which is exactly what a baseline playbook should be.

Then the company bought a smaller courier firm and 60 Rocky Linux 9 servers joined the inventory. The next night the playbook failed on all 60 because a task called the `apt` module, and Rocky uses `dnf`. On the same night the run took 31 minutes instead of the usual 18. When Aadhya timed each task, the Gathering Facts step alone took about 9 minutes, because a few old servers had a stale NFS mount that made disk fact collection hang until it timed out.

Both problems came from the same place: the facts Ansible collects at the start of every play. One problem was not using them, and the other was collecting far more of them than needed. The module behind those facts is `setup`.

![Map of this topic. A black header node reads setup and points to six parts. What setup collects: OS, network and hardware. Collecting less: gather_subset, filter and cache. Reading facts: ad hoc and in playbooks. Custom local facts: files in facts.d. How gathering works: the Gathering Facts task. Interview questions: what they really ask.](../images/ansible-setup/1796032445010-385590632.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the setup Module Is

> 💡 **In one line**
> 
> The `ansible.builtin.setup` module runs on a managed node, collects facts about it such as the OS, IP addresses, memory, disks and Python version, and returns them as JSON that Ansible stores in `ansible_facts` for that host.

You have been using setup all along without writing it. Every time a play starts with `gather_facts: true`, which is the default, Ansible runs setup on each host and shows it as the `TASK [Gathering Facts]` line. Calling setup yourself lets you see what is collected, collect less, or refresh facts in the middle of a play.

Facts are read only information about the host. setup never changes the server, so it always reports `ok`. It does need a working connection and Python on the target, like most modules.

---

## 2. Reading Facts Ad Hoc

The quickest way to explore facts is an ad hoc command. Without options it prints several hundred lines per host, so use `filter` to pick the ones you need. Filter matches top level fact names, which start with `ansible_`, and accepts shell style wildcards.

```bash
ansible web01:rk01 -i inventory.ini -m ansible.builtin.setup \
  -a "filter=ansible_distribution,ansible_distribution_version,ansible_distribution_major_version,ansible_os_family,ansible_pkg_mgr"
```

*web01 is an Ubuntu 24.04 server and rk01 is one of the new Rocky Linux 9 servers.*

This is what ansible-core 2.21 returns for those two hosts; your versions and Python paths will differ.

```plaintext
web01 | SUCCESS => {
    "ansible_facts": {
        "ansible_distribution": "Ubuntu",
        "ansible_distribution_major_version": "24",
        "ansible_distribution_version": "24.04",
        "ansible_os_family": "Debian",
        "ansible_pkg_mgr": "apt",
        "discovered_interpreter_python": "/usr/bin/python3.12"
    },
    "changed": false
}
rk01 | SUCCESS => {
    "ansible_facts": {
        "ansible_distribution": "Rocky",
        "ansible_distribution_major_version": "9",
        "ansible_distribution_version": "9.6",
        "ansible_os_family": "RedHat",
        "ansible_pkg_mgr": "dnf",
        "discovered_interpreter_python": "/usr/bin/python3.9"
    },
    "changed": false
}
```

Two details matter here. Ubuntu reports its family as `Debian` and Rocky reports `RedHat`, so one condition covers whole families of distributions. And the major version is a string, `"24"`, not a number.

---

## 3. How Fact Gathering Works

![Fact gathering in two rows. First row: the play starts with gather_facts true. The yellow Gathering Facts node runs setup on each host. Collectors read os-release, /proc and ip output. Second row: a yellow node, JSON goes to the control node and is kept as ansible_facts. The black final node: tasks use facts in when conditions and templates.](../images/ansible-setup/1796032445859-403725490.png)

*Facts are collected once per host at the start of the play and kept for the rest of it.*

Inside setup, a set of collectors each handles one area: distribution, network, hardware, virtual, local facts and more. They read files like `/etc/os-release` and `/proc/meminfo`, run a few commands, and return one JSON document. The control node keeps it per host, so web01 and rk01 each have their own `ansible_facts`.

| Fact | Example value | Subset it comes from |
|---|---|---|
| ansible_facts['os_family'] | Debian or RedHat | min (always collected) |
| ansible_facts['distribution_major_version'] | "24" (a string) | min |
| ansible_facts['pkg_mgr'] | apt or dnf | min |
| ansible_facts['service_mgr'] | systemd | min |
| ansible_facts['default_ipv4']['address'] | 10.20.4.15 | network |
| ansible_facts['memtotal_mb'] | 7941 | hardware |
| ansible_facts['processor_vcpus'] | 2 | hardware |
| ansible_facts['mounts'] | List of mounted file systems | hardware |
| ansible_facts['virtualization_type'] | kvm, xen or docker | virtual |

---

## 4. Using Facts in Playbooks

Here is the baseline playbook Aadhya ended up with. One play now patches both families correctly.

```yaml
- name: Apply the security baseline
  hosts: all
  gather_facts: true
  gather_subset:
    - "!hardware"
  gather_timeout: 20
  tasks:
    - name: Patch Debian family servers
      ansible.builtin.apt:
        upgrade: safe
        update_cache: true
      when: ansible_facts['os_family'] == 'Debian'

    - name: Patch Red Hat family servers
      ansible.builtin.dnf:
        name: "*"
        state: latest
        security: true
      when: ansible_facts['os_family'] == 'RedHat'

    - name: Flag old Ubuntu releases
      ansible.builtin.debug:
        msg: "{{ inventory_hostname }} runs Ubuntu {{ ansible_facts['distribution_version'] }}, plan an upgrade"
      when:
        - ansible_facts['distribution'] == 'Ubuntu'
        - ansible_facts['distribution_major_version'] | int < 22
```

*baseline.yml. The play level gather_subset and gather_timeout control the automatic Gathering Facts step.*

- **ansible_facts['os_family']:** picks the right package module, so a new distribution family never meets the wrong one again.
- **| int:** turns the string "24" into a number before comparing. Without it you compare text, which gives wrong answers for versions like "9" and "10".
- **gather_subset: "!hardware":** collects everything except hardware facts, which is where the stale NFS mount was hanging.

> **Note**
> 
> Write `ansible_facts['os_family']`, not the older `ansible_os_family`. Ansible still injects facts as top level variables by default, but ansible-core 2.21 prints a deprecation warning for it, and the default is set to change in ansible-core 2.24.

---

## 5. Collecting Less: Subsets, Filters and Caching

Facts are useful, but gathering them costs a connection and a few seconds per host. On 600 servers that adds up on every run. You have four controls.

| Control | What it does | Best for |
|---|---|---|
| gather_facts: false | Skips setup completely for the play | Plays that never read a fact |
| gather_subset | Chooses which collectors run, for example "!hardware" or ["!all", "network"] | Skipping slow areas like disks and mounts |
| filter | Collects as usual but keeps only matching top level facts | Keeping output and memory small |
| Fact caching | Saves facts on the control node and reuses them across runs | Large fleets that run often |

You can also call setup as a normal task later in a play, for example after a reboot or when only one task needs hardware facts.

```yaml
- name: Gather only memory and CPU facts
  ansible.builtin.setup:
    gather_subset:
      - "!all"
      - "!min"
      - hardware
    filter:
      - ansible_memtotal_mb
      - ansible_processor_vcpus
```

*`!all` plus `!min` turns everything off, then `hardware` turns one collector back on.*

#### Fact caching in ansible.cfg

```plaintext
[defaults]
gathering = smart
fact_caching = jsonfile
fact_caching_connection = /var/tmp/ansible_facts
fact_caching_timeout = 86400
```

*ansible.cfg. Facts are saved as one JSON file per host and reused for 24 hours.*

With `gathering = smart`, Ansible gathers facts only for hosts that have no cached facts yet. Run `ansible-playbook site.yml --flush-cache` when you know a host changed, for example after a distribution upgrade.

---

## 6. Custom Local Facts

setup can also report facts you define yourself. Any file ending in `.fact` under `/etc/ansible/facts.d` on the managed node is read during gathering. It can hold INI or JSON, or be an executable script that prints JSON.

```yaml
- name: Publish app details as local facts
  hosts: dispatch_servers
  become: true
  tasks:
    - name: Create the local facts folder
      ansible.builtin.file:
        path: /etc/ansible/facts.d
        state: directory
        mode: "0755"

    - name: Record the app version as a local fact
      ansible.builtin.copy:
        dest: /etc/ansible/facts.d/dispatch.fact
        content: |
          [app]
          version=2026.11.2
          team=platform
        mode: "0644"

    - name: Reload only local facts
      ansible.builtin.setup:
        filter: ansible_local

    - name: Show the version from the fact
      ansible.builtin.debug:
        msg: "Dispatch {{ ansible_facts['ansible_local']['dispatch']['app']['version'] }}"
```

```plaintext
TASK [Show the version from the fact] ******************
ok: [dsp01] => {
    "msg": "Dispatch 2026.11.2"
}
```

*Output from a dispatch server; the host name and version are from this example.*

Notice the key: local facts sit under `ansible_facts['ansible_local']`, then the file name without `.fact`, then the INI section. Unlike most facts, it keeps its `ansible_` prefix inside `ansible_facts`.

---

## 7. Aadhya's Patch Night, Replayed Properly

Here is how the next release of the baseline went. The decision in the diagram is the one Aadhya now uses for every play.

![Decision flow for fact gathering. A yellow question asks whether the play uses facts in when conditions, templates or debug. If no, set gather_facts false so setup does not run at all. If yes, a second yellow question asks whether the play needs memory, disk or CPU facts from the hardware subset. If no, use gather_subset not hardware, which skips slow mounts. If yes, do a full gather plus gather_timeout. Both paths end at a black node: add smart gathering and a jsonfile cache.](../images/ansible-setup/1796032446563-714315497.png)

*Collect what the play needs, and reuse it when the hosts have not changed.*

1. **Explore first:** run setup ad hoc with a filter on one Ubuntu and one Rocky host and compare `os_family` and `pkg_mgr`.
2. **Branch on facts:** replace the hard coded `apt` task with two tasks guarded by `ansible_facts['os_family']`.
3. **Skip the slow part:** set `gather_subset: "!hardware"` and `gather_timeout: 20` on the play.
4. **Fix the root cause:** unmount the stale NFS share on the old servers and remove it from `/etc/fstab`.
5. **Cache:** enable `gathering = smart` with a jsonfile cache for the four daytime runs.
6. **Verify:** the next nightly run patches all 600 servers, including the 60 Rocky ones, in about 14 minutes.

> 💡 **What changed**
> 
> The servers and the patch list were the same. What changed was treating facts as a tool rather than a fixed cost. The playbook now asks each host what it is before acting on it, and it asks only the questions it needs answered.

---

## 8. Common Myths

**✅ Pros**

- Reality: setup only reads information and always reports ok.
- Reality: gather_subset and filter let you collect a small, fast set of facts.
- Reality: facts are per host, so one play can handle Ubuntu and Rocky side by side.
- Reality: local facts in facts.d let your own data appear alongside the built in facts.

**❌ Cons**

- Myth: setup changes the server, so it is risky to run ad hoc in production.
- Myth: fact gathering is all or nothing.
- Myth: you need a separate playbook for each distribution.
- Myth: facts can only describe what Ansible already knows about.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Comparing distribution_major_version as text | "10" < "9" is true for strings, so conditions misfire | Add \| int before comparing |
| Gathering full facts on every play | Slow runs on large fleets and hangs on bad mounts | Use gather_facts: false or gather_subset |
| Using ansible_os_family style variables | Deprecation warnings now, broken plays later | Use ansible_facts['os_family'] |
| Hard coding apt or dnf | Fails as soon as a new distribution joins | Branch on os_family or use ansible.builtin.package |
| Trusting an old fact cache | Plays act on facts from before an upgrade | Set a sensible timeout and use --flush-cache |
| Expecting filter to speed things up | filter trims output but collectors still run | Use gather_subset to skip collection |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does the setup module do? | Collects facts on the managed node and stores them in ansible_facts; it is what Gathering Facts runs |
| How do you speed up fact gathering? | gather_facts: false, gather_subset, gather_timeout, smart gathering with a fact cache |
| Difference between gather_subset and filter? | gather_subset decides which collectors run; filter only trims the returned facts |
| What are local facts? | Files ending in .fact in /etc/ansible/facts.d, read into ansible_facts['ansible_local'] |
| How do you handle Ubuntu and RHEL in one play? | Conditions on ansible_facts['os_family'], or the generic package module |

#### A weak answer and a strong one

> setup gathers facts about the server, like the OS and IP address.

> setup is the module behind Gathering Facts. It runs collectors on each host and returns JSON stored in ansible_facts. I read facts as ansible_facts['os_family'] and cast versions with int. On a 600 server fleet I cut fact gathering by skipping the hardware subset, which also avoided a stale NFS mount, and added smart gathering with a jsonfile cache. For app specific data I use local facts in /etc/ansible/facts.d.

The strong answer explains where facts come from, shows how to read them safely, and gives real ways to make gathering faster with a concrete result.

---

## 11. Try This Today

This takes about 20 minutes on a laptop with ansible-core, WSL or a free tier Ubuntu instance.

- **Explore:** run `ansible localhost -m ansible.builtin.setup | less` and find os_family, pkg_mgr and default_ipv4.
- **Filter:** repeat with `-a "filter=ansible_distribution*"` and see how much shorter the output is.
- **Subset:** run with `-a "gather_subset=!all,!min,network"` and note which facts remain.
- **Branch:** write a play with two debug tasks, one for Debian and one for RedHat, guarded by `ansible_facts['os_family']`.
- **Local fact:** on a test VM, create `/etc/ansible/facts.d/lab.fact` with an INI section and read it with debug.

---

## 12. Key Takeaways

- setup collects facts on each host and stores them in ansible_facts; Gathering Facts is setup running automatically.
- Read facts as ansible_facts['name'], and cast version facts with int before comparing.
- gather_subset chooses what is collected, filter only trims what is returned.
- Fact caching with gathering = smart avoids collecting the same facts again on every run.
- Local facts in /etc/ansible/facts.d appear under ansible_facts['ansible_local'].
- Next up is **Playbook Variables**, which shows where you define your own values in a play and how far each one reaches.
