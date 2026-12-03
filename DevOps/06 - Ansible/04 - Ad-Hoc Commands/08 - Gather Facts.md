# Gather Facts

*Ansible › Ad-Hoc Commands*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-gather-facts

Harsh worked on the platform team of an edtech company in Noida. The company ran 60 Linux servers across two AWS regions, and the only record of what ran where was a Google Sheet that someone had last updated eight months ago. At 3:45 PM on a Monday, the security team of a large school group, the company's biggest customer, sent an email. They wanted a list of every server with its operating system version and kernel by 6 PM, because Ubuntu 20.04 had reached the end of its standard support.

Logging into 60 servers one by one, running `cat /etc/os-release` and `uname -r`, and copying the answers would take close to three hours. Harsh had two. The sheet said only 2 servers were still on 20.04, but nobody trusted the sheet. Harsh already had Ansible set up for deployments, and Ansible had been collecting exactly this information on every playbook run for months. It was time to ask for it directly.

![Map of this topic. At the top is a black header node, Gather Facts, pointing to a dashed box with six parts. The setup module, which runs before every play. Custom local facts in /etc/ansible/facts.d. Filter and subsets, to collect only what you need. Fact caching with gathering smart and jsonfile. Using facts, with ansible_facts in when conditions. And Harsh's audit, 60 servers by 6 PM.](../images/ansible-gather-facts/1796032160697-11230211.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Facts Are

> 💡 **In one line**
> 
> Facts are details Ansible collects about each managed host, such as its OS, kernel, IP addresses, CPUs, memory and disks, using the `ansible.builtin.setup` module, and then stores in the `ansible_facts` variable for that host.

Every time you run a playbook, the first line you see is usually `TASK [Gathering Facts]`. That is Ansible running the `setup` module on every host before your own tasks start. The result is a large dictionary of a few hundred keys per host.

Facts let one playbook behave correctly on different machines. A task can install packages with apt on Ubuntu and dnf on RHEL, write the server's own IP address into a config file, or size a Java heap from the RAM the server really has. You can also run `setup` as an ad hoc command, which is what Harsh needed that afternoon.

> Facts are what Ansible knows about a server before it changes anything on it.

---

## 2. How Fact Gathering Works

The setup module is a normal Ansible module. It travels to each host over SSH, runs with the host's Python, reads system files and commands, and returns JSON.

![Three rows showing how fact gathering works. First row: the play starts with gather_facts true, in black, and the setup module is sent over SSH to each host. Second row: Python on the host reads files such as /etc/os-release and /proc, and JSON with hundreds of keys comes back. Third row: the facts are stored per host in ansible_facts, highlighted in yellow, and are then used by tasks in when conditions, templates and debug, in black.](../images/ansible-gather-facts/1796032161480-212129660.png)

*Facts are collected on the host, but stored and used on the control node.*

- **Where facts come from:** files such as `/etc/os-release`, `/proc/meminfo` and `/proc/cpuinfo`, plus commands such as `ip` for network details.
- **Where they live:** in memory on the control node, under `ansible_facts` for each host, for the length of the run unless you cache them.
- **How you read them:** `ansible_facts['distribution']` is the recommended form. Ansible also injects the same values as top level variables like `ansible_distribution` by default.

---

## 3. Running setup Ad Hoc

Running setup with no arguments dumps every fact, often more than a thousand lines per host. Try it once on one server so you know what is available.

```bash
ansible web01 -i inventory.ini -m ansible.builtin.setup | less
```

*All facts for one host, piped into less so you can scroll and search.*

For real work you add a `filter`. It takes shell style patterns and matches only top level fact names. This is the exact command Harsh ran.

```bash
ansible all -i inventory.ini -m ansible.builtin.setup -a "filter=ansible_distribution*"
```

*Every fact whose name starts with ansible_distribution, from all 60 hosts.*

On one of Harsh's Ubuntu 24.04 servers the result looks like this; versions and paths will differ on other systems.

```plaintext
lms-web07 | SUCCESS => {
    "ansible_facts": {
        "ansible_distribution": "Ubuntu",
        "ansible_distribution_file_parsed": true,
        "ansible_distribution_file_path": "/etc/os-release",
        "ansible_distribution_file_variety": "Debian",
        "ansible_distribution_major_version": "24",
        "ansible_distribution_release": "noble",
        "ansible_distribution_version": "24.04",
        "discovered_interpreter_python": "/usr/bin/python3"
    },
    "changed": false
}
```

You can pass several patterns separated by commas, and you can save each host's result to its own JSON file with `--tree`, which makes a report easy to build.

```bash
ansible all -i inventory.ini -m ansible.builtin.setup \
  -a "filter=ansible_distribution_version,ansible_kernel,ansible_memtotal_mb" \
  --tree ./facts-report
```

*One JSON file per host lands in ./facts-report, named after the host.*

```plaintext
lms-db02 | SUCCESS => {
    "ansible_facts": {
        "ansible_distribution_version": "20.04",
        "ansible_kernel": "5.15.0-1072-aws",
        "ansible_memtotal_mb": 15990,
        "discovered_interpreter_python": "/usr/bin/python3"
    },
    "changed": false
}
```

---

## 4. Facts You Will Use Most

| Fact in ansible_facts | Example value | Typical use |
|---|---|---|
| distribution, distribution_version | Ubuntu, 24.04 | Audits and OS specific tasks |
| os_family | Debian or RedHat | Choosing apt or dnf tasks |
| kernel | 6.8.0-1021-aws | Patch checks after reboots |
| default_ipv4.address | 10.0.2.15 | Writing the host IP into configs |
| hostname, fqdn | lms-web07 | Naming in templates and reports |
| memtotal_mb | 3814 | Sizing JVM heap or worker counts |
| processor_vcpus | 2 | Setting nginx or gunicorn workers |
| mounts | list of mount points with size | Disk space checks |
| virtualization_type | kvm or xen | Knowing if you are on a VM |

Inside `ansible_facts` the `ansible_` prefix is dropped, so the fact shown as `ansible_distribution` in ad hoc output becomes `ansible_facts['distribution']` in a playbook.

---

## 5. Using Facts in a Playbook

Harsh turned the one off command into a playbook the team could rerun before every audit. It prints a line per server and flags anything still on Ubuntu 20.04.

```yaml
---
- name: Build an OS report from facts
  hosts: all
  gather_facts: true
  tasks:
    - name: Show OS, kernel and memory for each host
      ansible.builtin.debug:
        msg: >-
          {{ ansible_facts['distribution'] }} {{ ansible_facts['distribution_version'] }},
          kernel {{ ansible_facts['kernel'] }},
          {{ ansible_facts['memtotal_mb'] }} MB RAM

    - name: Flag servers still on Ubuntu 20.04
      ansible.builtin.debug:
        msg: "{{ inventory_hostname }} needs an OS upgrade"
      when:
        - ansible_facts['distribution'] == "Ubuntu"
        - ansible_facts['distribution_version'] == "20.04"
```

*os-report.yml*

```plaintext
TASK [Flag servers still on Ubuntu 20.04] **************************************
skipping: [lms-web07]
ok: [lms-db02] => {
    "msg": "lms-db02 needs an OS upgrade"
}
```

The run found **7** servers on 20.04, not the 2 in the sheet. Harsh pasted the output into the reply and sent it at 4:20 PM, more than an hour and a half before the deadline.

> 💡 **Why facts beat spreadsheets**
> 
> A spreadsheet records what someone believed on the day they typed it. Facts are read from the server itself at the moment you ask, so they cannot drift out of date.

---

## 6. Making Fact Gathering Faster

Fact gathering takes a few seconds per host. Across 60 hosts with the default 5 forks, Harsh's deploy playbooks were spending close to a minute before the first real task. There are three ways to cut that.

#### Turn it off when you do not need it

Set `gather_facts: false` on plays that never read facts, such as a play that only copies a file or restarts a service.

#### Collect only a subset

`gather_subset` limits what setup collects. `!all` keeps only a minimal set, `!min` drops even that, and then you add back the parts you need.

```yaml
---
- name: Restart the LMS API quickly
  hosts: web
  become: true
  gather_facts: true
  gather_subset:
    - "!all"
    - "!min"
    - distribution
  tasks:
    - name: Restart only on Debian family hosts
      ansible.builtin.service:
        name: lms-api
        state: restarted
      when: ansible_facts['os_family'] == "Debian"
```

*Only the distribution facts are collected, which is all this play reads.*

#### Cache facts between runs

With a fact cache, Ansible stores facts on the control node and reuses them until they expire. Add this to `ansible.cfg`:

```plaintext
[defaults]
gathering = smart
fact_caching = jsonfile
fact_caching_connection = ~/.ansible/fact_cache
fact_caching_timeout = 86400
```

*ansible.cfg: smart gathering with a one day JSON file cache.*

![Decision flow for smart gathering with a cache. A black node, the play needs facts with gathering set to smart, leads to a yellow question: are there fresh facts in the cache, younger than the timeout. If yes, a white node uses the cached facts with no setup run. If no, a white node runs setup on the host, which takes a few seconds each, then a grey node saves the result to the jsonfile cache, one file per host. Both paths end in a black node: tasks run with ansible_facts ready.](../images/ansible-gather-facts/1796032162233-695380750.png)

*With smart gathering, a host is scanned only when the cache has nothing fresh for it.*

After these changes the deploy playbook's fact step dropped from about 55 seconds to about 6 on a warm cache. The trade off is freshness: a cached kernel version can be a day old, so audits should still gather fresh facts.

---

## 7. Custom Facts with facts.d

Sometimes you want facts that only your team knows, such as which app a server runs or which team owns it. Put a file ending in `.fact` in `/etc/ansible/facts.d` on the host. It can be JSON or INI, or an executable that prints JSON.

```plaintext
[app]
name=lms-api
team=platform
env=production
```

*/etc/ansible/facts.d/app.fact on each web server.*

```bash
ansible web -i inventory.ini -m ansible.builtin.setup -a "filter=ansible_local"
```

```plaintext
lms-web07 | SUCCESS => {
    "ansible_facts": {
        "ansible_local": {
            "app": {
                "app": {
                    "env": "production",
                    "name": "lms-api",
                    "team": "platform"
                }
            }
        },
        "discovered_interpreter_python": "/usr/bin/python3"
    },
    "changed": false
}
```

The first `app` comes from the file name and the second from the INI section, so the owner is `ansible_facts['ansible_local']['app']['app']['team']`. Note that inside `ansible_facts` this one keeps its name as `ansible_local`.

> **Note**
> 
> If a .fact file has the executable bit set, Ansible runs it instead of reading it. A plain INI file marked executable will fail, so keep data files at mode 0644.

---

## 8. Common Myths

**✅ Pros**

- Reality: facts are read live from each host at run time.
- Reality: you can switch gathering off, limit it with gather_subset or cache it.
- Reality: setup is a normal module you can run ad hoc against any group.
- Reality: facts.d lets you add your own facts with a plain INI or JSON file.

**❌ Cons**

- Myth: facts come from the inventory file.
- Myth: fact gathering is a fixed cost you have to live with.
- Myth: facts are only available inside playbooks.
- Myth: you can only use the facts Ansible ships with.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running setup with no filter on many hosts | Thousands of lines scroll past and nothing is readable | Use filter with a pattern |
| Setting gather_facts: false then using facts | Tasks fail with an undefined variable error | Keep gathering on or add a gather_subset |
| Using a dotted path in filter | filter=ansible_default_ipv4.address returns nothing | Filter the top level key and read the field later |
| Trusting a day old cache for an audit | Reports miss a kernel that changed this morning | Run setup fresh or lower the timeout |
| Writing ansible_ inside ansible_facts | ansible_facts['ansible_kernel'] is undefined | Use ansible_facts['kernel'] |
| Marking an INI .fact file executable | Ansible tries to run it and the fact fails | Use mode 0644 for data files |

---

## 10. Interview Questions on This Topic

Facts are a favourite early Ansible question because they show whether you have run real playbooks.

| Question | What a strong answer includes |
|---|---|
| What are Ansible facts? | Host details gathered by the setup module and stored in ansible_facts |
| How do you see one fact quickly? | Ad hoc setup with filter, for example ansible_distribution* |
| How do you speed up fact gathering? | gather_facts false, gather_subset, and caching with gathering smart |
| What are custom or local facts? | .fact files in /etc/ansible/facts.d, read into ansible_local |
| ansible_distribution or ansible_facts['distribution']? | Both work by default; ansible_facts is the recommended, clearer form |

#### A weak answer and a strong one

> Facts are variables about the server that Ansible gets automatically when you run a playbook.

> Facts are host details like OS, kernel, IPs and memory that the setup module collects at the start of a play and stores under ansible_facts. I use filter in ad hoc runs for quick audits, os_family in when conditions to pick apt or dnf, and on bigger fleets I cache facts with gathering smart and a jsonfile cache. That cut our fact step from about a minute to a few seconds.

The strong answer names the module, shows real uses and ends with a measured result.

---

## 11. Try This Today

This takes about 20 minutes on a free tier instance or a local Multipass VM.

1. Launch one Ubuntu VM with `multipass launch --name facts` or a free tier EC2 instance, and add it to an inventory file.
2. Run `ansible all -i inventory.ini -m ansible.builtin.setup | less` and search for `memtotal` and `default_ipv4`.
3. Run the same command with `-a "filter=ansible_distribution*"` and compare the size of the output.
4. Create `/etc/ansible/facts.d/app.fact` on the VM with an `[app]` section, then read it back with `filter=ansible_local`.
5. Save the os-report.yml playbook above, change the version in the second task to the one your VM runs, and watch it flag your server.

---

## 12. Key Takeaways

- Facts are host details collected by `ansible.builtin.setup` and stored per host in `ansible_facts`.
- Use `filter` in ad hoc runs to get just the facts you need, and `--tree` to save them per host.
- Read facts as `ansible_facts['name']` in playbooks, without the ansible_ prefix.
- Speed things up with `gather_facts: false`, `gather_subset` or a smart jsonfile cache.
- Custom facts in `/etc/ansible/facts.d` appear under `ansible_local`.
- Next up is **Common Ansible CLI Commands**, which walks through ansible, ansible-playbook, ansible-inventory, ansible-doc and the other tools you will use every day.
