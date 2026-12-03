# Host Variables

*Ansible › Inventory*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-host-variables

Vanya was a platform engineer at a logistics startup in Hyderabad. Its delivery tracking service ran on 12 Java servers in an Ansible group called `app`. Ten of them were older machines with 8 GB of RAM. Two new ones, `app11` and `app12`, had 32 GB and were bought to handle the evening rush, when about 3,000 delivery partners send location updates every few seconds.

A teammate wanted the new servers to use a bigger Java heap, so they changed `jvm_heap` in `group_vars/app.yml` from `4g` to `24g` and ran the playbook at 6:30 PM. On the ten small servers, the JVM tried to grab far more memory than the machine had. The Linux OOM killer stopped the service again and again. For 40 minutes, partners could not mark parcels as delivered, and the support team took more than 600 calls.

The value was right for two servers and badly wrong for ten. That is exactly what **host variables** are for. This lesson shows where they live, how they beat group values, and how one host can read another host's values.

![Map of this topic. A black header node reads Host Variables and points to six parts. What they are: values for one server. Host beats group: where it sits in precedence. Three places to define: INI, YAML and host_vars. Reading other hosts: the hostvars variable. The host_vars folder: names, folders and vault. Interview questions: what they really ask.](../images/ansible-host-variables/1796031516263-282766352.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Host Variables Are

> 💡 **In one line**
> 
> A host variable is a value attached to exactly one host in the inventory, and it overrides any value with the same name coming from that host's groups.

Group variables, from the last topic, are the default for many servers. Host variables are the exceptions: the one server with more RAM, the old box that still listens for SSH on port 2222, or the database replica that needs its own `server_id`. The playbook stays the same. Only the data for that one host changes.

| Good fit for a host variable | Better as a group variable |
|---|---|
| ansible_host, the real IP of this server | The NTP server used by the whole company |
| jvm_heap for the only 32 GB machine | jvm_heap for the ten identical 8 GB machines |
| mysql_server_id, unique per replica | MySQL version for every database server |
| keepalived_priority, 150 on one node and 100 on another | The virtual IP address both nodes share |
| ansible_port: 2222 on one legacy server | ansible_user: deploy for every Linux server |

A simple test: if two servers would ever hold the same value, it probably belongs to a group.

---

## 2. Three Places to Define Them

#### 1. On the host line in an INI inventory

```plaintext
[app]
app01 ansible_host=10.40.1.11
app02 ansible_host=10.40.1.12
app11 ansible_host=10.40.1.21
app12 ansible_host=10.40.1.22
legacy-app ansible_host=10.40.1.30 ansible_port=2222

[db]
db1 ansible_host=10.40.3.10
```

*inventory.ini. Everything after the host name, written as key=value, is a host variable for that host only.*

#### 2. Under the host in a YAML inventory

```yaml
all:
  children:
    app:
      hosts:
        app11:
          ansible_host: 10.40.1.21
          jvm_heap: 24g
        legacy-app:
          ansible_host: 10.40.1.30
          ansible_port: 2222
```

*inventory.yml. Each host is a key, and its variables are a dictionary under it.*

#### 3. In a host_vars folder

```plaintext
inventories/production/
  inventory.ini
  group_vars/
    app.yml
  host_vars/
    app11/
      main.yml
      vault.yml
    app12.yml
    legacy-app.yml
```

*host_vars sits next to the inventory, beside group_vars. One file or folder per host.*

| Where | Good for | Weak spot |
|---|---|---|
| Host line in INI | ansible_host and one or two short values | Long lines; values are hard to review |
| hosts: block in YAML | Small inventories in one file | The file grows quickly with every exception |
| host_vars/ folder | Anything beyond a couple of values, and secrets | File names must match inventory names exactly |

---

## 3. How the host_vars Folder Works

The same built in plugin that loads group_vars, `host_group_vars`, loads host_vars. No include is needed. The rules match group_vars, with one trap that catches almost everyone:

- **Name by inventory name:** the file must match the name used in the inventory, called `inventory_hostname`, not the IP in `ansible_host`. For `app01 ansible_host=10.40.1.11`, the file is `host_vars/app01.yml`. A file named `host_vars/10.40.1.11.yml` loads for nobody.
- **Locations:** Ansible reads host_vars next to the inventory and next to the playbook. The playbook side wins if both set the same variable.
- **Extensions:** `.yml`, `.yaml`, `.json` or none.
- **Folders:** `host_vars/app11/` can hold `main.yml` and an encrypted `vault.yml`, loaded in lexical order.

Vanya tested the trap on purpose by creating `host_vars/10.40.1.11.yml` with `jvm_heap: 6g`, then asked every app server for its heap:

```bash
ansible app -i inventory.ini -m ansible.builtin.debug -a var=jvm_heap
```

*debug runs on the control node, so no server is contacted.*

```plaintext
app01 | SUCCESS => {
    "jvm_heap": "4g"
}
app02 | SUCCESS => {
    "jvm_heap": "4g"
}
app11 | SUCCESS => {
    "jvm_heap": "24g"
}
app12 | SUCCESS => {
    "jvm_heap": "24g"
}
legacy-app | SUCCESS => {
    "jvm_heap": "4g"
}
```

*Output from ansible-core 2.21. app01 ignored the IP named file and kept the group value.*

> **Note**
> 
> Host secrets follow the same pattern as group secrets. A replica's replication password goes in host_vars/db2/vault.yml, encrypted with ansible-vault create, and main.yml refers to it by a vault_ name.

---

## 4. Host Beats Group

Ansible ranks variable sources in a fixed order. For inventory data, the order from weakest to strongest is: group vars from the inventory file, group_vars/all, other group_vars, host vars from the inventory file, inventory host_vars, then playbook host_vars. Every host variable source sits above every group variable source.

![Precedence for host app11, read left to right and then down. group_vars/all holds company defaults. group_vars/app.yml sets jvm_heap to 4g. host_vars/app11 sets jvm_heap to 24g and is highlighted in yellow. A black result node says app11 gets 24g while app01 still gets 4g.](../images/ansible-host-variables/1796031517805-707611963.png)

*A host value overrides every group value of the same name, but only for that host.*

Host variables are not the top of the pile, though. Facts, play vars, role vars, task vars and extra vars passed with `-e` all rank higher. If a host value seems to be ignored, look for the same name in a role's `vars/main.yml` or an `-e` in the pipeline before you blame the inventory.

---

## 5. Checking What a Host Gets

```bash
ansible-inventory -i inventory.ini --host app11
ansible-inventory -i inventory.ini --host legacy-app
```

*Shows the merged inventory variables for one host at a time.*

```plaintext
{
    "ansible_host": "10.40.1.21",
    "app_port": 8080,
    "jvm_heap": "24g"
}
{
    "ansible_host": "10.40.1.30",
    "ansible_port": 2222,
    "app_port": 8080,
    "jvm_heap": "4g"
}
```

*Output from ansible-core 2.21. app_port comes from the group, the rest from each host.*

`ansible-inventory --host` shows inventory data only. It does not include role vars, play vars or extra vars. For the value a task really sees, run a `debug` task inside the play itself.

---

## 6. Reading Another Host's Values with hostvars

Every play has a special dictionary called `hostvars`. It holds the variables of every host in the inventory, keyed by inventory name. This is how one server's config can point at another server without hardcoding an IP.

```bash
ansible app01 -i inventory.ini -m ansible.builtin.debug -a "msg={{ hostvars[groups['db'][0]].ansible_host }}:5432"
```

*groups['db'][0] is the first host in the db group, and hostvars gives its ansible_host.*

```plaintext
app01 | SUCCESS => {
    "msg": "10.40.3.10:5432"
}
```

![Flow of a hostvars lookup. First row: a task runs on app01 and renders jvm.options. It looks up hostvars, where groups 'db'  0  is db1, highlighted in yellow. It reads db1's variables, where ansible_host is 10.40.3.10. Below, a black result node says app01's config points at 10.40.3.10:5432.](../images/ansible-host-variables/1796031518704-659166733.png)

*A task on one host reads another host's inventory values through hostvars.*

Inventory values such as `ansible_host` are always there. Facts are different: `hostvars['db1']['ansible_facts']` is only filled once facts were gathered for db1 earlier in the run, or come from a fact cache. If a template reads another host's facts, make sure an earlier play gathered them.

---

## 7. Vanya's Fix, Done Properly

1. **Put the group value back:** `jvm_heap: 4g` in `group_vars/app.yml`, right for the ten small servers.
2. **Add the exceptions:** `jvm_heap: 24g` in `host_vars/app11/main.yml` and `host_vars/app12.yml`.
3. **Check before running:** `ansible app -m ansible.builtin.debug -a var=jvm_heap` shows 4g on ten hosts and 24g on two.
4. **Add a safety net:** an assert task refuses a heap bigger than 80% of the server's RAM.
5. **Roll out:** `ansible-playbook site.yml --check --diff --limit app11`, then the full group with `serial: 2` so only two servers restart at a time.

```yaml
---
- name: Configure the tracking service
  hosts: app
  become: true
  serial: 2
  tasks:
    - name: Refuse a heap that does not fit this server
      ansible.builtin.assert:
        that:
          - (jvm_heap | regex_replace('g$', '') | int) * 1024 < (ansible_facts['memtotal_mb'] * 0.8)
        fail_msg: "jvm_heap {{ jvm_heap }} is too big for {{ inventory_hostname }}"

    - name: Write JVM options
      ansible.builtin.template:
        src: templates/jvm.options.j2
        dest: /etc/tracking/jvm.options
        owner: tracking
        group: tracking
        mode: "0644"
      notify: Restart tracking

  handlers:
    - name: Restart tracking
      ansible.builtin.systemd_service:
        name: tracking
        state: restarted
```

*site.yml. The same playbook serves every server; only the data differs.*

```plaintext
-Xms{{ jvm_heap }}
-Xmx{{ jvm_heap }}
-Ddb.url=jdbc:postgresql://{{ hostvars[groups['db'][0]].ansible_host }}:5432/tracking
```

*templates/jvm.options.j2 uses a host variable for the heap and hostvars for the database address.*

```plaintext
TASK [Refuse a heap that does not fit this server] *****************************
ok: [app11] => {
    "changed": false,
    "msg": "All assertions passed"
}
```

*What the assert prints on app11, which has 32 GB of RAM. On an 8 GB server with 24g, it fails with the fail_msg instead.*

> 💡 **What changed**
> 
> The next hardware upgrade added two more 32 GB servers. Vanya added two small host_vars files in a pull request, and a reviewer could see exactly which servers were different and why. When someone later typed 24g into the group file by mistake, the assert stopped the run on the first small server before anything restarted.

---

## 8. Common Myths

**✅ Pros**

- Reality: host_vars files are matched by inventory name, not by IP or DNS name.
- Reality: play vars, role vars and -e extra vars can still override a host variable.
- Reality: hostvars lets any task read another host's inventory values.
- Reality: most hosts need almost nothing beyond ansible_host in their host_vars.

**❌ Cons**

- Myth: naming the file after the server's IP works just as well.
- Myth: a host variable is the final word and nothing can beat it.
- Myth: a host can only see its own variables during a play.
- Myth: every host should have its own full host_vars file.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Changing a group value to fit one server | Every other server in the group gets the wrong value | Put the exception in host_vars for that server |
| Naming host_vars files by IP | The file is silently ignored | Use the exact inventory hostname |
| Copying the same value into many host files | Back to editing dozens of files by hand | Move shared values up to a group |
| Reading another host's facts without gathering them | The template fails with an undefined variable | Gather facts for that host earlier or use a fact cache |
| Same name in role vars and host_vars | The host value never takes effect | Keep tunable values in role defaults, not role vars |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Where can you set host variables? | Host line in INI, hosts block in YAML, host_vars folder |
| How does Ansible match a host_vars file? | By inventory_hostname, not ansible_host or the IP |
| Host and group set the same variable. Which wins? | The host, since all host sources rank above group sources |
| How does one host read another's values? | hostvars['name'], often with groups['db'][0]; facts need gathering first |
| A host_vars value is ignored. Where do you look? | File name, role vars, play vars, -e extra vars, then debug inside the play |

#### A weak answer and a strong one

> Host variables are variables for a host. They go in host_vars and they override group variables.

> Host variables hold what is truly unique to one server, like ansible_host, a replica's server_id or a bigger heap on a larger machine. I keep them in host_vars named by inventory hostname, with secrets in a vault file. They beat every group source but lose to role vars, play vars and extra vars. For cross server config I use hostvars with groups, so app servers find the database without a hardcoded IP. We once pushed a heap meant for two servers to twelve; moving it to host_vars and adding an assert fixed that.

The strong answer shows judgement about what belongs where, knows the precedence limits and ends with a real incident and fix.

---

## 11. Try This Today

This works on a laptop with ansible-core installed and no servers at all, in about 15 minutes.

- **Build:** the inventory.ini from section 2 with made up IPs, plus `group_vars/app.yml` setting `jvm_heap: 4g`.
- **Override:** add `host_vars/app11.yml` with `jvm_heap: 24g` and run the debug command from section 3.
- **Fall into the trap:** add `host_vars/10.40.1.11.yml` and confirm that app01 does not change.
- **Cross host:** run the hostvars debug command from section 6, then change db1's IP and run it again.

---

## 12. Key Takeaways

- Host variables hold values that belong to exactly one server.
- Keep them in host_vars, named by the inventory hostname, never by IP.
- Any host variable beats any group variable of the same name, for that host only.
- Role vars, play vars and extra vars can still override host values.
- hostvars lets one host read another host's inventory values.
- Next up is **Inventory Variables**, which covers the special connection variables like ansible_host, ansible_user and ansible_port that tell Ansible how to reach each server.
