# setup Module

*Ansible › Facts*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-setup-module

Esha was the only SRE on night duty at a grocery delivery company in Pune. Every Tuesday at 1 AM a patch playbook ran against 380 Ubuntu servers that powered the warehouse apps, the rider app backend and the billing service. The maintenance window ended at 2 AM, because the first warehouse shift in Hadapsar started scanning crates at 2:15. For months the job finished by 1:40. Then the fleet grew, and the run started ending at 2:20, with pickers standing around holding handheld scanners that could not log in.

Esha opened the run log and found the surprise. The patching itself took about 35 minutes. The single line `TASK [Gathering Facts]` took more than 7 minutes, and three old servers sat on that line for over a minute each. Those three still had a stale NFS mount from a file share that had been shut down in March. The playbook did not even use most of the facts it was collecting. Esha needed to understand the module behind that line, the `setup` module, and make it collect only what the job actually used.

![Map of this topic. A black header node, setup Module, points to a dashed box with six parts in two rows. Top row: what setup returns, ansible_facts as JSON, in yellow; how it runs over SSH with Python collectors, in white; and ad hoc exploring with one command across many hosts, in white. Bottom row: the four options, filter, subset, timeout and path, in yellow; setup as a task to refresh facts mid play, in white; and Esha's patch night, 380 servers in one hour, in grey.](../images/ansible-setup-module/1796032560203-500634345.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the setup Module Is

> 💡 **In one line**
> 
> `ansible.builtin.setup` is the Ansible module that inspects a managed host and returns details about it, such as OS, kernel, CPUs, memory, disks and network, as a dictionary that Ansible stores in `ansible_facts` for that host.

You rarely call it by name, yet it runs more often than any other module. When a play has `gather_facts: true`, which is the default, the automatic **Gathering Facts** task is the setup module at work. You can also call it yourself, either from the command line or as a normal task inside a play.

setup is read only. It changes nothing on the host and always reports `changed: false`. That makes it safe to run against production at any hour, which is exactly why it is the first command many engineers run on a fleet they do not know yet.

> Every fact you have ever used in a playbook was put there by the setup module.

---

## 2. How setup Runs Under the Hood

setup is an ordinary Python module, so it travels the same path as any other task.

![Three rows showing how the setup module runs. First row: the play starts with gather_facts true, in black, and the gather_facts action picks setup for Linux hosts. Second row: the module is sent over SSH and runs with the host's Python, then collectors read the host from /proc, /etc/os-release and the ip command, highlighted in yellow. Third row: JSON is returned with the filter already applied on the host, and ansible_facts is set as one dictionary per host, in black.](../images/ansible-setup-module/1796032560840-887110560.png)

*Facts are collected on the managed host and stored on the control node.*

- **The gather_facts action:** the automatic task calls `ansible.builtin.gather_facts`, which looks at the `FACTS_MODULES` setting. Its default value, `smart`, means setup for normal Linux and Windows hosts and a network specific facts module for supported network devices.
- **Collectors:** setup is built from many small collectors. One reads `/etc/os-release` for the distribution, another reads `/proc/meminfo` and `/proc/cpuinfo`, another runs `ip` for interfaces, and so on.
- **The return:** a JSON object with an `ansible_facts` key. Ansible merges it into that host's facts, so later tasks can read it.

Because the work happens on each host, a slow host makes its own gathering slow. That is what Esha's three NFS servers were doing: the hardware collector tries to read size details for every mount, and a dead NFS server makes each attempt wait.

---

## 3. Running setup Ad Hoc

The quickest way to learn what setup returns is to run it from the command line against one host. Without options it prints every fact, often more than a thousand lines.

```bash
ansible wh-api-12 -i inventory.ini -m ansible.builtin.setup | less
```

*All facts for one host, piped into less so you can search with the / key.*

Most of the time you want a few values across many hosts. The `filter` option takes shell style patterns, and a comma separated string works as a list.

```bash
ansible wh_api -i inventory.ini -m ansible.builtin.setup \
  -a 'filter=ansible_memtotal_mb,ansible_processor_vcpus,ansible_default_ipv4'
```

*Memory, vCPU count and main IP address for every host in the wh_api group.*

On an Ubuntu 24.04 EC2 instance the output for one host looks like this; your addresses and sizes will differ.

```plaintext
wh-api-12 | SUCCESS => {
    "ansible_facts": {
        "ansible_default_ipv4": {
            "address": "10.20.4.37",
            "alias": "ens5",
            "broadcast": "10.20.15.255",
            "gateway": "10.20.0.1",
            "interface": "ens5",
            "macaddress": "0a:6f:3e:91:c2:4d",
            "mtu": 9001,
            "netmask": "255.255.240.0",
            "network": "10.20.0.0",
            "prefix": "20",
            "type": "ether"
        },
        "ansible_memtotal_mb": 7802,
        "ansible_processor_vcpus": 2,
        "discovered_interpreter_python": "/usr/bin/python3.12"
    },
    "changed": false
}
```

Two details matter here. The filter matches only **top level** keys, so `ansible_default_ipv4` comes back whole and you cannot ask for just its `address` field. And the filter only trims what is returned. Without a `gather_subset` change, the host still collects everything first.

```bash
ansible all -i inventory.ini -m ansible.builtin.setup \
  -a 'filter=ansible_distribution_version,ansible_kernel' --tree ./facts
```

*The `--tree` flag writes one JSON file per host into ./facts, which is handy for audits.*

---

## 4. The Four Options of setup

setup takes only four options. Knowing all four is enough to control fact gathering completely.

| Option | Default | What it does | When to change it |
|---|---|---|---|
| filter | empty list (no filter) | Returns only top level facts matching fnmatch patterns such as ansible_*_mb | Ad hoc reports and when you want clean output |
| gather_subset | all | Chooses which collectors run; a leading ! excludes a subset | Large fleets, slow hosts, short maintenance windows |
| gather_timeout | 10 seconds | Time limit for individual fact collection steps | Hosts with slow disks or mounts that need more or less patience |
| fact_path | /etc/ansible/facts.d | Folder of *.fact files that become custom facts under ansible_local | When your team keeps local facts somewhere else |

The last three also exist as **play keywords**: `gather_subset`, `gather_timeout` and `fact_path`. Set them on a play and the automatic Gathering Facts task passes them straight to setup.

---

## 5. gather_subset: Collect Less, Finish Sooner

Collectors are grouped into subsets. The `min` subset is small and cheap: distribution, kernel, Python, user, date and time, package manager, service manager and local facts. The heavy ones are `hardware`, `network` and `virtual`, plus `facter` and `ohai` if those tools are installed.

![Decision flow for gather_subset. A black node, gather_subset value, branches three ways. All, the default, collects min plus every extra subset. !all collects the min subset only. !all,!min,network, highlighted in yellow, collects only network facts. All three branches lead to a white node, filter trims the output to matching top level keys, and then to a black node, ansible_facts ready for your tasks.](../images/ansible-setup-module/1796032561723-422685034.png)

*gather_subset decides what is collected. filter decides what is returned.*

| Subset | Example facts it adds | Cost on a typical server |
|---|---|---|
| min | distribution, os_family, kernel, pkg_mgr, service_mgr, date_time, env | Very low |
| hardware | memtotal_mb, processor_vcpus, mounts, devices, lvm | Highest; touches every disk and mount |
| network | interfaces, default_ipv4, all_ipv4_addresses | Medium; grows with interface count |
| virtual | virtualization_type, virtualization_role | Low |
| facter, ohai | facter_* and ohai_* values | Only runs if the tool is installed |

The rules are short. A leading `!` excludes a subset. `!all` leaves only `min`. `!all,!min` collects nothing except the subsets you name after it. You can also name small subsets such as `distribution`, `kernel` or `pkg_mgr` directly.

```bash
ansible wh_api -i inventory.ini -m ansible.builtin.setup \
  -a 'gather_subset=!all,!min,distribution,pkg_mgr'
```

*Use single quotes. Inside double quotes an interactive bash shell may try to expand the ! characters.*

---

## 6. Calling setup as a Task Inside a Play

Facts are a snapshot taken when the play starts. If a task changes the host, the old facts stay in memory until you gather again. A kernel upgrade and reboot is the classic case: `ansible_facts['kernel']` still shows the old version unless you call setup again.

This is the playbook Esha ended up with. It turns off the automatic gathering, collects only the subsets the tasks use, and refreshes the kernel fact after a reboot.

```yaml
---
- name: Tuesday patching for warehouse API servers
  hosts: wh_api
  become: true
  gather_facts: false
  tasks:
    - name: Gather only the facts this play uses
      ansible.builtin.setup:
        gather_subset:
          - "!all"
          - "!min"
          - distribution
          - pkg_mgr
          - kernel
        gather_timeout: 15

    - name: Upgrade all packages on Debian family hosts
      ansible.builtin.apt:
        upgrade: dist
        update_cache: true
      when: ansible_facts['os_family'] == 'Debian'

    - name: Check whether a reboot is required
      ansible.builtin.stat:
        path: /var/run/reboot-required
      register: reboot_flag

    - name: Reboot when the new kernel needs it
      ansible.builtin.reboot:
        reboot_timeout: 600
      when: reboot_flag.stat.exists

    - name: Refresh kernel facts after the reboot
      ansible.builtin.setup:
        gather_subset:
          - "!all"
          - "!min"
          - kernel

    - name: Report the running kernel
      ansible.builtin.debug:
        msg: "{{ inventory_hostname }} now runs {{ ansible_facts['kernel'] }}"
```

*patch.yml: the distribution subset also brings os_family, so the when condition works.*

A trimmed run against one server prints this; host names and versions will differ for you.

```plaintext
PLAY [Tuesday patching for warehouse API servers] ******************************

TASK [Gather only the facts this play uses] ************************************
ok: [wh-api-12]

TASK [Upgrade all packages on Debian family hosts] *****************************
changed: [wh-api-12]

TASK [Check whether a reboot is required] **************************************
ok: [wh-api-12]

TASK [Reboot when the new kernel needs it] *************************************
changed: [wh-api-12]

TASK [Refresh kernel facts after the reboot] ***********************************
ok: [wh-api-12]

TASK [Report the running kernel] ***********************************************
ok: [wh-api-12] => {
    "msg": "wh-api-12 now runs 6.8.0-1044-aws"
}

PLAY RECAP *********************************************************************
wh-api-12                  : ok=6    changed=2    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
```

> **Note**
> 
> You can get the same subset on the automatic task instead: keep `gather_facts: true` and add `gather_subset` and `gather_timeout` as play keywords. Calling setup as a task is clearer when you want to gather more than once.

---

## 7. Esha's Patch Night, Replayed Properly

The following Tuesday, Esha changed the job in small steps and measured each one.

1. **Measure first:** enabled the `ansible.posix.profile_tasks` callback, which showed Gathering Facts at 7 minutes 12 seconds across 380 hosts.
2. **List what is used:** searched the playbook and its roles for `ansible_facts`. Only `os_family`, `pkg_mgr` and `kernel` appeared.
3. **Trim the subsets:** replaced the automatic gathering with the setup task shown above.
4. **Handle the slow hosts:** with the hardware subset gone, nobody read the stale NFS mounts during gathering anymore. A ticket went in to unmount the dead share for good.
5. **Refresh after reboot:** added the second setup call so the final report showed the real running kernel.
6. **Check the result:** Gathering dropped to about 1 minute 40 seconds, and the whole job finished at 1:43 AM.

> 💡 **What changed**
> 
> The servers and the patches were the same. Esha simply stopped asking 380 machines for hundreds of facts the job never read, and told setup exactly which collectors to run.

---

## 8. Common Myths

**✅ Pros**

- Reality: setup is read only and always reports changed false.
- Reality: filter trims the output, but only gather_subset reduces the work done on the host.
- Reality: facts are a snapshot, so you call setup again after changes you need to see.
- Reality: gather_facts false is fine when no task reads a fact.

**❌ Cons**

- Myth: running setup on production can change something.
- Myth: adding a filter makes Gathering Facts faster.
- Myth: facts update by themselves as tasks change the host.
- Myth: every play must gather facts or it will break.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Filtering on a nested key like ansible_default_ipv4.address | Nothing matches because filter only sees top level keys | Filter on ansible_default_ipv4 and read .address in the task |
| Using filter to speed up gathering | Every collector still runs on every host | Use gather_subset to skip heavy subsets |
| Writing !all inside double quotes on the shell | Interactive bash history expansion can mangle the command | Wrap the -a value in single quotes |
| Expecting new facts after a reboot or package install | Tasks read the old snapshot and make wrong decisions | Call setup again with the subset you need |
| Turning off gather_facts but still using facts | Tasks fail with an undefined variable error | Run a small setup task first |

---

## 10. Interview Questions on This Topic

Fact gathering is a favourite topic for performance and troubleshooting questions in Ansible interviews.

| Question | What a strong answer includes |
|---|---|
| What does the setup module do? | Collects host facts into ansible_facts, read only, runs behind Gathering Facts |
| filter versus gather_subset? | Subset controls what is collected; filter controls what is returned, top level keys only |
| How do you speed up fact gathering? | !all plus named subsets, gather_facts false where unused, fact caching |
| Facts look stale after a reboot. Why? | Facts are a snapshot; call setup again mid play |
| Gathering Facts hangs on a few hosts. What do you check? | Stale NFS or slow mounts, gather_timeout, skipping the hardware subset |

#### A weak answer and a strong one

> The setup module gathers facts. If it is slow you can turn off gather_facts.

> setup is the read only module behind Gathering Facts. It runs collectors on each host and returns ansible_facts. gather_subset picks which collectors run, with !all leaving the min subset, and filter only trims the returned top level keys. On a 380 server patch job I cut gathering from about 7 minutes to under 2 by collecting only distribution, pkg_mgr and kernel, and I call setup again after reboots so the kernel fact is current.

The strong answer separates collection from filtering, knows the subset syntax and backs it with a measured result. That invites follow up questions the candidate can comfortably answer.

---

## 11. Try This Today

Everything here runs free on your laptop or a free tier VM in about 20 minutes.

- **Get a target:** use a free tier Ubuntu instance, a Multipass VM, or WSL with `ansible localhost -c local`.
- **Dump everything once:** run `ansible localhost -c local -m ansible.builtin.setup | wc -l` and note the line count.
- **Compare subsets:** run the same with `-a 'gather_subset=!all'` and then `-a 'gather_subset=!all,!min,network'`, and compare line counts.
- **Try a filter:** fetch only `ansible_*_mb` and check which memory facts come back.
- **Refresh mid play:** write a two task playbook that prints `ansible_facts['date_time']['time']`, calls setup with the `date_time` subset after a `pause` of 5 seconds, and prints it again.

---

## 12. Key Takeaways

- ansible.builtin.setup collects host facts into ansible_facts, and Gathering Facts is setup running automatically.
- setup is read only, so it is safe for audits against production.
- gather_subset controls what is collected; filter only trims the returned top level keys.
- !all leaves the min subset, and !all,!min collects only the subsets you name.
- Facts are a snapshot, so call setup again after reboots or changes you need to see.
- Next up is **Custom Facts (Concept)**, which shows how to add your own facts through files in /etc/ansible/facts.d so setup reports app versions and roles alongside OS details.
