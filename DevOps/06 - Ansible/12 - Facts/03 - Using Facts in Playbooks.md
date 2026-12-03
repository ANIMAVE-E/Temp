# Using Facts in Playbooks

*Ansible › Facts*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-using-facts-in-playbooks

Samar worked on the platform team of a video streaming startup in Chennai. In September the company bought a smaller rival, and the fleet changed overnight: 64 Ubuntu 24.04 servers of its own and 36 Rocky Linux 9 servers that came with the deal. Three weeks later the startup was streaming a cricket final, with about 2.1 lakh viewers expected at peak. Samar had to get the stream API onto all 100 servers before 6 PM.

The existing playbook was written for one kind of server. It installed Java with `apt`, set the JVM heap to a fixed 4 GB and used a hand typed HAProxy backend list. At 2 PM the first run failed on all 36 Rocky servers, because `apt` does not exist there. The 12 smallest Ubuntu servers had only 4 GB of RAM, so a 4 GB heap made the kernel kill Java within minutes. And the HAProxy list was missing 8 new servers. Every one of these problems came from the same place: the playbook ignored what each server actually was.

![Map of this topic. A black header node, Using Facts in Playbooks, points to a dashed box with six parts in two rows. Top row: referencing facts with ansible_facts first, in yellow; conditions and groups with when, assert and group_by, in white; and OS specific variables using first_found vars files, in white. Bottom row: templates and sizing, heap from real RAM, in yellow; facts from other hosts, hostvars for HAProxy, in white; and Samar's final night, 100 servers on two distros, in grey.](../images/ansible-using-facts-in-playbooks/1796032924657-186142428.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Using Facts Really Means

> 💡 **In one line**
> 
> Using facts in playbooks means letting the details Ansible gathered about each host, such as OS family, version, CPU count, memory and IP addresses, decide which tasks run, which variables load and what goes into config files, so one playbook fits every server correctly.

Without facts, a playbook makes assumptions: this is Ubuntu, this has 8 GB of RAM, this listens on 10.0.1.5. Those assumptions are true for the first servers you write it against and quietly false for the rest. Facts replace assumptions with measurements taken a few seconds before the tasks run.

There are five patterns you will use again and again: conditions, OS specific variables, values computed from facts, facts inside templates and facts read from other hosts. This topic covers each with the exact syntax.

> A good playbook asks the server before it tells the server.

---

## 2. How to Reference a Fact

Every gathered fact sits in the `ansible_facts` dictionary for that host, without the `ansible_` prefix. Ansible also copies each fact into a top level variable with the prefix, such as `ansible_distribution`.

| You want | Recommended form | Older injected form |
|---|---|---|
| OS family | ansible_facts['os_family'] | ansible_os_family |
| Major version | ansible_facts['distribution_major_version'] | ansible_distribution_major_version |
| Main IPv4 address | ansible_facts['default_ipv4']['address'] | ansible_default_ipv4.address |
| Total RAM in MB | ansible_facts['memtotal_mb'] | ansible_memtotal_mb |
| Custom fact | ansible_facts['ansible_local']['app']['release']['version'] | ansible_local.app.release.version |
| Another host's IP | hostvars['web1']['ansible_facts']['default_ipv4']['address'] | hostvars['web1']['ansible_default_ipv4']['address'] |

Use the `ansible_facts` form in new code. Recent ansible-core releases print a deprecation warning when you read the injected names, because `inject_facts_as_vars` is planned to default to false from ansible-core 2.24. Note that custom facts keep their full `ansible_local` name inside `ansible_facts`.

---

## 3. Facts in Conditions, Checks and Groups

The most common use is a `when` condition. Samar first fixed the Java install so each OS family used its own package manager, and added a guard against servers too small for the app.

```yaml
---
- name: Prepare stream API servers
  hosts: stream_api
  become: true
  gather_facts: true
  tasks:
    - name: Refuse servers with too little memory
      ansible.builtin.assert:
        that:
          - ansible_facts['memtotal_mb'] >= 3500
        fail_msg: "{{ inventory_hostname }} has only {{ ansible_facts['memtotal_mb'] }} MB of RAM"

    - name: Install Java on Debian family hosts
      ansible.builtin.apt:
        name: openjdk-21-jre-headless
        state: present
        update_cache: true
      when: ansible_facts['os_family'] == 'Debian'

    - name: Install Java on Red Hat family hosts
      ansible.builtin.dnf:
        name: java-21-openjdk-headless
        state: present
      when: ansible_facts['os_family'] == 'RedHat'

    - name: Group hosts by OS family for later plays
      ansible.builtin.group_by:
        key: "os_{{ ansible_facts['os_family'] | lower }}"
```

*prepare.yml: Rocky Linux, AlmaLinux and RHEL all report os_family RedHat.*

On a two host test run, one Ubuntu and one Rocky server, the output looks like this; host names will differ.

```plaintext
TASK [Install Java on Debian family hosts] *************************************
skipping: [rk-api-03]
changed: [ub-api-11]

TASK [Install Java on Red Hat family hosts] ************************************
skipping: [ub-api-11]
changed: [rk-api-03]

TASK [Group hosts by OS family for later plays] ********************************
changed: [ub-api-11]
changed: [rk-api-03]
```

The `group_by` task creates groups named `os_debian` and `os_redhat` in memory, so a later play can simply say `hosts: os_redhat`. When you compare versions, remember that `distribution_major_version` is a string; write `ansible_facts['distribution_major_version'] | int >= 9` for a numeric check.

---

## 4. Loading OS Specific Variables

A `when` on every task gets messy once you support three or four distributions. A cleaner pattern keeps the differences in small variable files and lets facts choose the file.

![Flow of choosing a variables file. A black node shows the facts on the host: Rocky, 9, RedHat. Ansible first tries Rocky-9.yml, built from distribution and major version. If missing, it tries RedHat.yml, built from os_family, highlighted in yellow. If that is missing too, it uses default.yml as a safe fallback. Whichever file is found first, the variables such as java_package and app_user are loaded, shown in a black node.](../images/ansible-using-facts-in-playbooks/1796032926494-787391443.png)

*The most specific file wins, and a default always catches the rest.*

```yaml
---
- name: Install the stream API runtime
  hosts: stream_api
  become: true
  tasks:
    - name: Load variables for this OS
      ansible.builtin.include_vars: "{{ lookup('ansible.builtin.first_found', params) }}"
      vars:
        params:
          files:
            - "{{ ansible_facts['distribution'] }}-{{ ansible_facts['distribution_major_version'] }}.yml"
            - "{{ ansible_facts['os_family'] }}.yml"
            - default.yml
          paths:
            - vars

    - name: Install Java with the right package name
      ansible.builtin.package:
        name: "{{ java_package }}"
        state: present
```

*runtime.yml: the generic package module picks apt or dnf from the pkg_mgr fact.*

```yaml
java_package: java-21-openjdk-headless
app_user: streamapi
app_config_dir: /etc/sysconfig
```

*vars/RedHat.yml*

```yaml
java_package: openjdk-21-jre-headless
app_user: streamapi
app_config_dir: /etc/default
```

*vars/default.yml, used by the Ubuntu servers here*

---

## 5. Facts in Templates and Computed Values

The 4 GB heap problem needed a value worked out from each server's real memory. Samar computed it once with `set_fact`, keeping half the RAM for the JVM with a floor of 512 MB, and wrote it into the service's environment file.

```yaml
---
- name: Configure the stream API service
  hosts: stream_api
  become: true
  tasks:
    - name: Work out the JVM heap from real memory
      ansible.builtin.set_fact:
        jvm_heap_mb: "{{ [(ansible_facts['memtotal_mb'] * 0.5) | int, 512] | max }}"

    - name: Write the service environment file
      ansible.builtin.template:
        src: stream-api.env.j2
        dest: "{{ app_config_dir }}/stream-api"
        owner: root
        group: root
        mode: "0644"
```

*configure.yml: app_config_dir comes from the OS variable files, so in the real playbook the include_vars task from section 4 runs first in this play.*

```plaintext
JAVA_OPTS="-Xms{{ jvm_heap_mb }}m -Xmx{{ jvm_heap_mb }}m"
BIND_ADDRESS={{ ansible_facts['default_ipv4']['address'] }}
WORKER_THREADS={{ (ansible_facts['processor_vcpus'] | int) * 4 }}
HOST_LABEL={{ ansible_facts['hostname'] }}-{{ ansible_facts['distribution'] | lower }}
```

*templates/stream-api.env.j2, a Jinja2 template.*

On a 4 GB Ubuntu server with 2 vCPUs, where `memtotal_mb` is 3906, the rendered file looks like this; values will match your own hardware.

```plaintext
JAVA_OPTS="-Xms1953m -Xmx1953m"
BIND_ADDRESS=10.40.2.18
WORKER_THREADS=8
HOST_LABEL=ub-api-31-ubuntu
```

> **Note**
> 
> Not every value needs a fact. nginx, for example, already supports `worker_processes auto;` and sizes itself to the CPU count. Use facts where the software cannot measure the host itself.

---

## 6. Facts From Other Hosts With hostvars

The HAProxy servers needed the IP of every web server, which are facts about *other* hosts. Every host's facts are visible through `hostvars`, but only if they were gathered in this run or loaded from a fact cache.

![Two rows showing cross host facts. First row: play 1 runs on the web group and gathers network facts, shown in black, which fills hostvars with one entry per host, highlighted in yellow. Second row: play 2 runs on the lb group, and its template loops over groups web, which produces haproxy.cfg with every live web server IP, shown in black.](../images/ansible-using-facts-in-playbooks/1796032927817-483970000.png)

*Gather on the hosts you will read about before the play that reads them.*

```yaml
---
- name: Gather network facts from the web servers
  hosts: web
  gather_facts: true
  gather_subset:
    - "!all"
    - network
  tasks: []

- name: Build the HAProxy backend list
  hosts: lb
  become: true
  tasks:
    - name: Render haproxy.cfg from web server facts
      ansible.builtin.template:
        src: haproxy.cfg.j2
        dest: /etc/haproxy/haproxy.cfg
        owner: root
        group: root
        mode: "0644"
        validate: haproxy -c -f %s
      notify: Reload haproxy

  handlers:
    - name: Reload haproxy
      ansible.builtin.service:
        name: haproxy
        state: reloaded
```

*lb.yml: the validate line makes HAProxy check the file before it replaces the live one.*

```plaintext
backend stream_api
    balance roundrobin
{% for host in groups['web'] if hostvars[host]['ansible_facts']['default_ipv4'] is defined %}
    server {{ host }} {{ hostvars[host]['ansible_facts']['default_ipv4']['address'] }}:8080 check
{% endfor %}
```

*The backend part of templates/haproxy.cfg.j2. The if skips hosts whose facts are missing.*

Without that `if`, a web server that was unreachable in play 1 has an empty `ansible_facts`, and the template fails with `object of type 'dict' has no attribute 'default_ipv4'`. We reproduced exactly this message on ansible-core 2.21.

---

## 7. Samar's Final Night, Replayed Properly

Samar rebuilt the rollout around facts by 4:30 PM and ran it in this order.

1. **Check first:** the `assert` on `memtotal_mb` flagged 2 old servers with 2 GB of RAM, which were pulled from the pool instead of crashing later.
2. **Install per OS:** `first_found` loaded `RedHat.yml` on the 36 Rocky servers and `default.yml` on Ubuntu, so one package task worked everywhere.
3. **Size per server:** the heap came out at 1953 MB on 4 GB machines and 7905 MB on 16 GB machines, so nothing was killed for lack of memory.
4. **Build the load balancer list:** HAProxy got all 98 healthy web servers from `hostvars`, including the 8 the hand typed list had missed.
5. **Verify:** a final `debug` printed each host's OS, heap and IP, and the run finished with zero failures at 5:12 PM.

> 💡 **What changed**
> 
> The playbook stopped carrying assumptions about Ubuntu, 8 GB machines and fixed IPs. Each decision now read a fact measured seconds earlier on the real server, so a mixed fleet behaved like one fleet.

---

## 8. Common Myths

**✅ Pros**

- Reality: ansible_facts['x'] is the recommended form; injected names are being phased out as a default.
- Reality: hostvars only holds facts that were gathered in this run or loaded from a cache.
- Reality: distribution_major_version is a string and needs the int filter for numeric checks.
- Reality: Rocky, AlmaLinux and RHEL all share os_family RedHat, so one condition covers them.

**❌ Cons**

- Myth: ansible_distribution and ansible_facts['distribution'] will always both work.
- Myth: hostvars can read facts of any host in the inventory at any time.
- Myth: version facts are numbers you can compare directly.
- Myth: you need a separate when for every Red Hat style distribution.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Hardcoding apt or a fixed heap size | Fails or crashes on servers that differ | Branch on os_family and size from memtotal_mb |
| Reading hostvars for hosts not in the play | Empty ansible_facts and a template error | Gather on those hosts in an earlier play or use a fact cache |
| Comparing distribution_major_version >= 9 | String comparison gives odd results | Use \| int before comparing |
| Setting gather_facts false but using facts | Undefined variable errors at the first task | Add a setup task with the subsets you need |
| A when on every task for each distro | Long, repetitive playbooks that are hard to extend | Load per OS vars files with first_found |

---

## 10. Interview Questions on This Topic

Interviewers use this topic to see whether you can write one playbook for a mixed fleet.

| Question | What a strong answer includes |
|---|---|
| How do you handle Ubuntu and RHEL in one playbook? | when on os_family, or first_found vars files with the package module |
| How does a load balancer template get web server IPs? | hostvars[host]['ansible_facts']['default_ipv4']['address'] over groups['web'] |
| Why might hostvars facts be empty? | Host not gathered in this run, unreachable, or no fact cache |
| ansible_facts versus ansible_ variables? | Same data; injected names are planned to be off by default from 2.24 |
| What does group_by do? | Creates in memory groups from facts for later plays |

#### A weak answer and a strong one

> I use when conditions with facts like ansible_os_family to run different tasks.

> I read facts through ansible_facts. For a mixed Ubuntu and Rocky fleet I load per OS variable files with first_found, so one package task works everywhere, and I assert minimum memory before installing. Heap size is computed from memtotal_mb with set_fact. For HAProxy I gather network facts on the web group first, then loop hostvars in the template and skip hosts without facts, so an unreachable server never breaks the config.

The strong answer shows several patterns working together and explains how failure cases are handled, which is what on call work really needs.

---

## 11. Try This Today

Two free tier VMs, one Ubuntu and one Rocky or AlmaLinux, or even localhost alone, are enough. Allow about 30 minutes.

- **Print the basics:** write a play that prints `os_family`, `distribution_major_version`, `memtotal_mb` and `default_ipv4.address` for each host.
- **Branch:** add two debug tasks with `when` on `os_family` and confirm one is skipped per host.
- **Vars files:** create `vars/RedHat.yml` and `vars/default.yml` and load them with `first_found`.
- **Compute:** use `set_fact` to compute half the RAM and render it into a template under `/tmp`.
- **Cross host:** render a file on one host that lists the IP of every host in a group through `hostvars`, then stop one VM and watch the guard skip it.

---

## 12. Key Takeaways

- Read facts through ansible_facts; injected ansible_ names are planned to stop being the default.
- Use when on os_family for small differences and first_found vars files for larger ones.
- Compute sizes from memtotal_mb and processor_vcpus instead of hardcoding them.
- hostvars exposes other hosts' facts only when they were gathered in this run or cached, so guard templates.
- Remember that version facts are strings and need the int filter for numeric checks.
- Next up is **What is Vault?**, which explains how Ansible Vault encrypts passwords and keys so your fact driven playbooks can use secrets safely.
