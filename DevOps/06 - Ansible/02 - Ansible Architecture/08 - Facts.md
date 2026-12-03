# Facts

*Ansible › Ansible Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-facts

Charvi was a platform engineer at an edtech company in Hyderabad. The course API ran on 180 virtual machines. 120 of them ran Ubuntu 24.04, and the other 60 ran Rocky Linux 9, inherited when the company bought a smaller test prep startup. One Ansible playbook configured all of them, and it had been written when every server was Ubuntu with 8 GB of RAM.

The first full run on the merged fleet went badly. Every Rocky server failed on the `apt` task. Worse, the 40 small Rocky machines had only 4 GB of RAM, but the JVM options file still said `-Xmx6g`. When Charvi skipped the failing task by hand and pushed the config, the Linux OOM killer stopped the course API on those servers during a live mock test with 9,000 students. On top of that, the playbook took 11 minutes, and almost 4 of those were spent on a step called *Gathering Facts* that nobody on the team had thought about. All three problems came down to one idea the playbook ignored: Ansible already knew what each server was.

![Map of this topic. A black header node says Facts and points to six parts. What facts are, discovered host details. Using facts, in when conditions and templates. How gathering works, the setup module. Speed and caching, with subsets, smart gathering and jsonfile. Custom facts, Charvi's mixed fleet. And interview questions, what they ask.](../images/ansible-facts/1796032307655-863689722.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Facts Are

> 💡 **In one line**
> 
> Facts are details that Ansible discovers about each managed node, such as its OS family, distribution, IP addresses, CPU count, memory and disks, collected by the `setup` module and stored per host in the `ansible_facts` variable for tasks to use.

Inventory variables are things *you* tell Ansible about a host. Facts are things Ansible *finds out* by asking the host. That difference matters. Charvi's inventory said nothing about RAM or distribution, but the facts for every server already had both.

You have seen the *Gathering Facts* line at the top of every play you ran in earlier topics. That line is the `setup` module running on every host before your first task. By default it runs for every play, unless you turn it off.

---

## 2. How Fact Gathering Works

Fact gathering is just a module run, the same mechanism you studied in the modules topic. The only difference is that Ansible adds it for you.

![How fact gathering works, in two rows. Top row: the play starts with gather_facts true. The setup module, highlighted in yellow, is sent over SSH. It runs on the node and reads /proc and /etc. Bottom row: JSON comes back to the control node. It is stored as ansible_facts per host, highlighted in yellow. Tasks then use the facts in when conditions, templates and variables, shown in black.](../images/ansible-facts/1796032308495-853401422.png)

*Facts are collected on the node but stored and used on the control node.*

- **Collected on the node:** the setup module reads files like `/etc/os-release` and `/proc/meminfo` and runs a few commands.
- **Stored on the control node:** the JSON result lives in memory under `ansible_facts` for that host, for the rest of the run.
- **Visible to other hosts:** through `hostvars`, so a web server's template can read a database server's IP, as long as that host's facts were gathered or cached.

---

## 3. Exploring Facts With the setup Module

The quickest way to learn facts is to call the setup module yourself with an ad hoc command.

```bash
ansible api-01 -m ansible.builtin.setup | less
ansible api -m ansible.builtin.setup -a 'filter=ansible_os_family,ansible_memtotal_mb,ansible_processor_vcpus'
```

*The first prints several hundred lines for one host. The second uses `filter` to show only three facts for the whole api group.*

This is the output for one Ubuntu 24.04 VM and one small Rocky Linux 9 VM in Charvi's fleet. Your numbers will differ.

```plaintext
api-01 | SUCCESS => {
    "ansible_facts": {
        "ansible_memtotal_mb": 7937,
        "ansible_os_family": "Debian",
        "ansible_processor_vcpus": 4,
        "discovered_interpreter_python": "/usr/bin/python3.12"
    },
    "changed": false
}
rocky-api-07 | SUCCESS => {
    "ansible_facts": {
        "ansible_memtotal_mb": 3911,
        "ansible_os_family": "RedHat",
        "ansible_processor_vcpus": 2,
        "discovered_interpreter_python": "/usr/bin/python3.9"
    },
    "changed": false
}
```

Notice that Rocky Linux reports `RedHat` as its OS family, the same as RHEL, AlmaLinux and Oracle Linux. Ubuntu reports `Debian`. That one fact decides which package manager to use.

| Fact (inside ansible_facts) | Example value | Typical use |
|---|---|---|
| os_family | Debian, RedHat | Pick apt or dnf tasks |
| distribution, distribution_major_version | Ubuntu 24, Rocky 9 | Version specific repos and packages |
| default_ipv4.address | 10.20.4.17 | Bind addresses, config for peers |
| memtotal_mb | 3911 | Size JVM heaps, database buffers |
| processor_vcpus | 2 | Worker and thread counts |
| mounts | List of disks with size_available | Disk space checks before deploys |
| hostname, fqdn | rocky-api-07 | Monitoring labels and file names |

> **Note**
> 
> Inside `ansible_facts` the `ansible_` prefix is dropped, so the setup output's `ansible_os_family` is read as `ansible_facts['os_family']`. Ansible also copies facts into top level variables like `ansible_os_family` by default, but the `ansible_facts` form is clearer and does not depend on the `inject_facts_as_vars` setting.

---

## 4. Using Facts in Playbooks

Here is Charvi's rewritten playbook. One file now handles both Linux families and sizes the JVM from the real memory of each server.

```yaml
---
- name: Configure the course API servers
  hosts: api
  become: true
  gather_facts: true
  gather_subset:
    - "!all"
    - hardware
  tasks:
    - name: Install Java 21 on the Debian family
      ansible.builtin.apt:
        name: openjdk-21-jre-headless
        state: present
        update_cache: true
      when: ansible_facts['os_family'] == "Debian"

    - name: Install Java 21 on the Red Hat family
      ansible.builtin.dnf:
        name: java-21-openjdk-headless
        state: present
      when: ansible_facts['os_family'] == "RedHat"

    - name: Write JVM options sized to this server
      ansible.builtin.template:
        src: jvm.options.j2
        dest: /etc/course-api/jvm.options
        mode: "0644"
      notify: Restart course-api

  handlers:
    - name: Restart course-api
      ansible.builtin.service:
        name: course-api
        state: restarted
```

*site.yml. The when conditions read os_family, and the template reads memory and CPU facts.*

```plaintext
-Xms{{ (ansible_facts['memtotal_mb'] * 0.5) | int }}m
-Xmx{{ (ansible_facts['memtotal_mb'] * 0.5) | int }}m
-XX:ActiveProcessorCount={{ ansible_facts['processor_vcpus'] }}
```

*templates/jvm.options.j2. Half of the real RAM goes to the heap on every server.*

For `rocky-api-07` with 3911 MB of RAM, the template renders like this. On the 8 GB Ubuntu servers the same template gives a heap of 3968 MB.

```plaintext
-Xms1955m
-Xmx1955m
-XX:ActiveProcessorCount=2
```

Notice the `gather_subset` lines. `!all` drops everything except the small *min* set, which still includes the OS family and distribution, and `hardware` adds memory and CPU details back. Skipping the network and virtualisation collectors makes gathering noticeably faster on a large fleet.

---

## 5. Controlling Gathering: Off, Subsets and Caching

You have three levers, from simplest to strongest.

- **Turn it off:** `gather_facts: false` on a play that never reads facts, such as a play that only restarts a service.
- **Gather less:** `gather_subset` as shown above, or `min` when you only need the OS details.
- **Gather once, reuse:** a fact cache plus `gathering = smart`, so hosts with fresh cached facts are not asked again.

```plaintext
[defaults]
gathering = smart
fact_caching = jsonfile
fact_caching_connection = /var/cache/ansible/facts
fact_caching_timeout = 7200
```

*ansible.cfg on Charvi's CI runner. jsonfile writes one JSON file per host into that folder, and cached facts count as fresh for 7200 seconds.*

![Smart gathering with a fact cache, from top to bottom. A play needs facts with gathering set to smart. A yellow decision asks: fresh facts in the cache? If yes, Ansible uses the cached facts and does not run setup, shown in black. If no, it runs setup on that host and then saves the result to the cache for fact_caching_timeout seconds.](../images/ansible-facts/1796032309367-523212255.png)

*With a warm cache, most runs skip fact gathering entirely.*

The default cache timeout is 86400 seconds, one day. Pick a value that matches how often your servers really change. A cached fact can be stale: if someone resizes a VM from 4 GB to 8 GB, the cache still says 4 GB until it expires or you run `ansible-playbook --flush-cache`.

---

## 6. Custom Facts and set_fact

#### Custom facts in facts.d

Sometimes you want a server to report something Ansible cannot discover, like which app release it runs. Drop an INI or JSON file ending in `.fact` into `/etc/ansible/facts.d/` on the node, and setup returns it under `ansible_local`.

```yaml
---
- name: Record the release on each server
  hosts: api
  become: true
  tasks:
    - name: Create the custom facts folder
      ansible.builtin.file:
        path: /etc/ansible/facts.d
        state: directory
        mode: "0755"

    - name: Drop the release fact
      ansible.builtin.copy:
        dest: /etc/ansible/facts.d/release.fact
        content: |
          [app]
          version=3.8.2
          build=4812
        mode: "0644"

    - name: Re-read local facts
      ansible.builtin.setup:
        filter: ansible_local

    - name: Work out the heap in GB
      ansible.builtin.set_fact:
        heap_gb: "{{ (ansible_facts['memtotal_mb'] / 2048) | round(1) }}"

    - name: Show what this server runs
      ansible.builtin.debug:
        msg: "{{ inventory_hostname }} runs {{ ansible_facts['ansible_local']['release']['app']['version'] }} with {{ heap_gb }} GB heap"
```

*release.yml. The file is not executable, so Ansible reads it as INI. An executable .fact file is run instead and must print JSON.*

```plaintext
TASK [Show what this server runs] **********************************************
ok: [api-01] => {
    "msg": "api-01 runs 3.8.2 with 3.9 GB heap"
}
ok: [rocky-api-07] => {
    "msg": "rocky-api-07 runs 3.8.2 with 1.9 GB heap"
}
```

The setup task in the middle matters. Facts were gathered when the play began, before the file existed, so the play reads local facts again once the file is in place.

#### set_fact

`ansible.builtin.set_fact` creates a variable for the current host during the run, often calculated from other facts, like `heap_gb` above. It lives until the run ends unless you add `cacheable: true`, which also writes it to the fact cache.

---

## 7. Charvi's Fleet, Fixed Properly

Here is how Charvi turned the broken run into a routine one, in the order the changes went in.

1. **Look first:** ran the setup ad hoc command with a filter across all 180 hosts and saved the output, which showed the two OS families and three memory sizes.
2. **Branch on facts:** replaced the single apt task with apt and dnf tasks guarded by `ansible_facts['os_family']`.
3. **Size from facts:** moved the JVM heap into a template based on `memtotal_mb`, so no server gets more heap than it has RAM.
4. **Gather less:** added `gather_subset` with `!all` and `hardware`.
5. **Gather once:** enabled `gathering = smart` with the jsonfile cache on the CI runner.
6. **Report the release:** added the `release.fact` file so a single setup call shows which version each server runs.

The next run finished in 6 minutes instead of 11, with fact gathering under a minute. Later runs within the cache window spent almost nothing on it. No Rocky server failed, and the small machines ran with a 1955 MB heap instead of an impossible 6 GB one.

> 💡 **What changed**
> 
> Charvi stopped writing a playbook for an imagined server and started writing one that asks each real server what it is. The facts were there in every run from day one; the old playbook simply never read them.

---

## 8. Common Myths

**✅ Pros**

- Reality: facts are gathered fresh in each play unless you turn gathering off or use smart gathering with a cache.
- Reality: gathering costs real time on large fleets, so subsets and caching are worth setting up.
- Reality: a cached fact can be out of date until the cache expires or is flushed.
- Reality: you can add your own facts with .fact files in /etc/ansible/facts.d.

**❌ Cons**

- Myth: Ansible remembers facts between runs on its own.
- Myth: fact gathering is free, so there is no reason to tune it.
- Myth: cached facts always show the server as it is right now.
- Myth: facts are limited to what the setup module discovers.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Hardcoding apt or yum | Tasks fail on the other Linux family | Branch on ansible_facts['os_family'] |
| gather_facts: false, then using facts | Undefined variable error mid run | Keep gathering on, or run setup when needed |
| Fixed memory sizes in configs | Small servers get killed by the OOM killer | Calculate from memtotal_mb in a template |
| Reading another host's facts without gathering them | hostvars lookup is undefined | Gather or cache facts for that host first |
| Very long cache timeouts | Plays act on old RAM or IP values | Match the timeout to how often servers change |
| Not re-running setup after adding a .fact file | ansible_local is empty in the same play | Call setup with filter ansible_local again |

---

## 10. Interview Questions on This Topic

Facts questions test whether you can write one playbook for many kinds of servers.

| Question | What a strong answer includes |
|---|---|
| What are Ansible facts? | Host details collected by setup, stored per host in ansible_facts |
| How do you speed up fact gathering? | gather_facts false where unused, gather_subset, smart gathering with a cache |
| How do you handle Ubuntu and RHEL in one playbook? | when on os_family, or the generic package module with per family names |
| What are custom facts? | .fact files in /etc/ansible/facts.d, read into ansible_local |
| set_fact vs facts? | set_fact creates per host variables during the run; cacheable writes them to the cache |

#### A weak answer and a strong one

> Facts are information about the server that Ansible collects at the start. You can see them with the setup module.

> Facts are details the setup module discovers on each host, like os_family, memtotal_mb and default_ipv4, stored per host in ansible_facts. I use them to branch between apt and dnf and to size configs from real memory. On a 180 host fleet I cut gathering time with gather_subset and smart gathering with a jsonfile cache, and I add .fact files in facts.d when servers need to report something like the app release.

The strong answer names real facts, shows two practical uses, and covers the performance side, which is where senior interviewers usually go next.

---

## 11. Try This Today

This works on any Linux machine, WSL or a free tier VM, with Ansible installed. It takes about 20 minutes.

- **Look:** run `ansible localhost -m ansible.builtin.setup | less` and find os_family, memtotal_mb and default_ipv4.
- **Filter:** run it again with `-a 'filter=ansible_distribution*'` and compare the output size.
- **Use:** write a play that prints a different debug message for Debian and RedHat families using `when`.
- **Customise:** create `/etc/ansible/facts.d/team.fact` with an `[owner]` section, then filter for `ansible_local`.
- **Time it:** run a playbook with and without `gather_facts: false` and note the difference.

---

## 12. Key Takeaways

- Facts are host details collected by the setup module and stored per host in ansible_facts.
- Use facts like os_family, memtotal_mb and processor_vcpus instead of hardcoding assumptions.
- Turn gathering off where unused, use gather_subset, and add smart gathering with a cache on big fleets.
- Cached facts can be stale, so choose the timeout with care.
- Custom .fact files in /etc/ansible/facts.d appear under ansible_local.
- Next up is **Configuration File (ansible.cfg)**, which explains where Ansible reads its settings from, in what order, and which settings like gathering and fact caching belong there.
