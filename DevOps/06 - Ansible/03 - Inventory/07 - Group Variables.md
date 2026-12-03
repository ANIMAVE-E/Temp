# Group Variables

*Ansible › Inventory*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-group-variables

Samar was the only SRE at an edtech company in Pune that ran online mock tests for engineering entrance exams. The platform sat on 36 nginx web servers, and every one of them was listed in a single Ansible inventory file. Each host line carried its own settings, so `nginx_worker_connections=1024` appeared 36 times, along with the time zone, the NTP server and the log retention days.

Two weeks before exam season, traffic tests showed that 1024 connections per worker was too low. Samar opened the inventory, changed the value to 4096 on each line, and ran the playbook. At 7 PM the next evening, 1.2 lakh students logged in for a full length mock test. Four servers started logging `worker_connections are not enough` and returning 502 errors. For 22 minutes, about 9,000 students saw a broken page. The cause was simple and painful: Samar had missed four lines while editing by hand.

The real fix was not more careful editing. It was moving shared settings out of host lines and into **group variables**, so one value lives in one file and every web server gets it. This lesson shows exactly how.

![Map of this topic. A black header node reads Group Variables and points to six parts. What they are: one value, many hosts. Which value wins: all, parent, child. Three places to define: INI, YAML and group_vars. Checking a host: ansible-inventory --host. The group_vars folder: files, folders and vault. Interview questions: what they really ask.](../images/ansible-group-variables/1796031693061-896970097.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Group Variables Are

> 💡 **In one line**
> 
> A group variable is a value you attach to an inventory group, and Ansible gives that value to every host in the group, including hosts added later, without you repeating it per host.

In the last few topics you built inventories with groups like `web`, `db` and `app`. Groups decide *which* hosts a play runs on. Group variables decide *what settings* those hosts get. When a task uses `{{ nginx_worker_connections }}`, Ansible looks up the value for the current host, and if that host belongs to `web`, it finds the value you set for `web`.

This is the most common way real teams keep playbooks generic. The playbook says "render nginx.conf with this many worker connections". The inventory says "web servers in production need 8192". Change the number in one place and every web server follows on the next run.

---

## 2. Three Places to Define Them

Ansible accepts group variables in three places. All three end up in the same place in memory, but they do not behave the same in a growing project.

#### 1. Inside an INI inventory, under a :vars section

```plaintext
[web]
web1 ansible_host=10.20.1.11
web2 ansible_host=10.20.1.12

[web:vars]
nginx_worker_connections=2048
timezone=Asia/Kolkata
```

*inventory.ini. The [web:vars] section applies to every host in [web]. INI has no real types, so Ansible guesses them.*

#### 2. Inside a YAML inventory, under vars

```yaml
all:
  children:
    web:
      hosts:
        web1:
          ansible_host: 10.20.1.11
        web2:
          ansible_host: 10.20.1.12
      vars:
        nginx_worker_connections: 2048
        timezone: Asia/Kolkata
```

*inventory.yml. Same result, but YAML keeps numbers as numbers and supports lists and dictionaries.*

#### 3. In a group_vars folder (the one teams use)

```plaintext
inventories/production/
  inventory.ini
  group_vars/
    all/
      main.yml
    app.yml
    web/
      main.yml
    db/
      main.yml
      vault.yml
```

*A group_vars folder sits next to the inventory file. Each file or folder is named after a group.*

| Where | Good for | Weak spot |
|---|---|---|
| [group:vars] in INI | Two or three quick values in a small lab | Values are strings; becomes messy with many groups |
| vars: in a YAML inventory | Small inventories kept in one file | Data and host list mixed together; hard to review |
| group_vars/ folder | Real projects, code review, vault secrets | One more folder to learn; names must match groups exactly |

---

## 3. How the group_vars Folder Works

Ansible loads the folder automatically through a built in vars plugin called `host_group_vars`. You never write an include. The rules are short:

- **Location:** Ansible looks for `group_vars/` next to the inventory file and also next to the playbook. If both exist, the playbook side wins for the same group.
- **Naming:** the file or folder name must match the group name exactly. `group_vars/web.yml` works for `[web]`; `group_vars/webservers.yml` silently does nothing.
- **Extensions:** `.yml`, `.yaml`, `.json` or no extension at all. A file called `web.yml.bak` is ignored.
- **Folders:** `group_vars/web/` can hold several files. Ansible reads them all in lexical order, which lets you split plain settings from encrypted ones.
- **The all group:** `group_vars/all` applies to every host in the inventory. Use it for company wide defaults such as time zone and NTP.

The folder style is what makes secrets manageable. A common pattern keeps readable names in one file and the real secret in a vault file:

```yaml
---
postgres_version: 16
postgres_max_connections: 300
postgres_admin_password: "{{ vault_postgres_admin_password }}"
```

*group_vars/db/main.yml. Anyone reading this file can see which variables exist.*

```bash
ansible-vault create group_vars/db/vault.yml
```

*Creates an encrypted file. Inside it you put vault_postgres_admin_password: and the real value.*

When the playbook runs with `--ask-vault-pass` or a vault password file, Ansible decrypts `vault.yml` in memory and both files load for every host in `db`.

---

## 4. Which Value Wins: all, Parent and Child

Groups can contain other groups. In Samar's inventory, `app` is a parent group with `web` and `api` as children. If the same variable is set at several levels, Ansible merges groups from the least specific to the most specific, so the deepest group wins.

```plaintext
[web]
web1 ansible_host=10.20.1.11
web2 ansible_host=10.20.1.12

[api]
api1 ansible_host=10.20.2.21

[db]
db1 ansible_host=10.20.3.31

[app:children]
web
api
```

*inventory.ini with a parent group app that contains web and api.*

```yaml
---
timezone: Asia/Kolkata
ntp_server: time.google.com
nginx_worker_connections: 1024
app_env: production
```

*group_vars/all/main.yml*

```yaml
---
nginx_worker_connections: 4096
log_retention_days: 14
```

*group_vars/app.yml*

```yaml
---
nginx_listen_port: 80
nginx_worker_connections: 8192
```

*group_vars/web/main.yml*

![Layering for host web1, read left to right and then down. group_vars/all sets worker_connections to 1024. Then group_vars/app.yml, the parent group, sets 4096. Then group_vars/web, the child group, sets 8192 and is highlighted in yellow. At the bottom, a black node says web1 gets 8192 because the deepest group wins.](../images/ansible-group-variables/1796031698514-540855591.png)

*Values from all, then the parent, then the child. The most specific group has the last word.*

So `web1` gets 8192, `api1` gets 4096 from `app`, and `db1` falls back to 1024 from `all`. One more rule surprised Samar: if `[web:vars]` in the INI file also sets a value, the `group_vars/web` file still wins, because group_vars files sit above inline inventory group vars in Ansible's precedence order. Host variables, play vars and `-e` extra vars sit higher still, and the next topics cover them.

---

## 5. When a Host Sits in Two Sibling Groups

Depth does not help when a host belongs to two groups at the same level. Say `web3` is in both `mumbai` and `payments`, and each group sets `log_level`.

```yaml
---
log_level: info
```

*group_vars/mumbai.yml*

```yaml
---
log_level: debug
```

*group_vars/payments.yml*

```bash
ansible web3 -i inventory.ini -m ansible.builtin.debug -a var=log_level
```

*debug runs on the control node, so this works even if web3 is not reachable.*

```plaintext
web3 | SUCCESS => {
    "log_level": "debug"
}
```

*Output from ansible-core 2.21 on a laptop.*

Groups at the same depth merge in alphabetical order of their names, and the last one loaded wins. `payments` comes after `mumbai`, so `debug` wins. That is rarely what anyone intended. You can make it explicit with `ansible_group_priority`, which must be set in the inventory itself, not in group_vars:

```plaintext
[mumbai:vars]
ansible_group_priority=10
```

*The default priority is 1. A higher number merges later and wins.*

```plaintext
web3 | SUCCESS => {
    "log_level": "info"
}
```

*Same command after adding the priority.*

![Decision flow for a host in two sibling groups. First row: web3 is in two groups, mumbai and payments. Are they at the same depth? Yes, both sit under all, highlighted yellow. Is a priority set? The higher ansible_group_priority wins, highlighted yellow. Second row: if no priority is set, group names merge from A to Z. Final black node: payments loads last, so log_level becomes debug.](../images/ansible-group-variables/1796031700150-793304639.png)

*Sibling groups are settled by priority first, then by name.*

> **Note**
> 
> The better fix is design, not priority numbers. Keep each variable owned by one kind of group. Location groups like mumbai set location things such as NTP servers. Role groups like payments set application things such as log level.

---

## 6. Checking What a Host Actually Gets

Never guess the final value. Two commands answer it without touching any server. The outputs below come from the inventory in section 4 with ansible-core 2.21.

```bash
ansible-inventory -i inventory.ini --host web1
```

*Prints the merged variables for one host as JSON.*

```plaintext
{
    "ansible_host": "10.20.1.11",
    "app_env": "production",
    "log_retention_days": 14,
    "nginx_listen_port": 80,
    "nginx_worker_connections": 8192,
    "ntp_server": "time.google.com",
    "timezone": "Asia/Kolkata"
}
```

```bash
ansible-inventory -i inventory.ini --graph --vars
```

*Shows the group tree with the variables each group and host ends up with.*

```plaintext
@all:
  |--@ungrouped:
  |--@db:
  |  |--db1
  |  |  |--{ansible_host = 10.20.3.31}
  |  |  |--{nginx_worker_connections = 1024}
  |  |  |--{postgres_version = 16}
  |--@app:
  |  |--@web:
  |  |  |--web1
  |  |  |  |--{nginx_worker_connections = 8192}
  |  |--@api:
  |  |  |--api1
  |  |  |  |--{nginx_worker_connections = 4096}
  |--{timezone = Asia/Kolkata}
```

*Trimmed for space. The real output lists every variable on every host.*

`--host` is the one to reach for in a review or an incident. If a value looks wrong there, it will be wrong in the playbook too.

---

## 7. Samar's Fix, Done Properly

After the mock test incident, Samar rebuilt the inventory in one afternoon. The 36 host lines kept only the hostname and `ansible_host`. Everything shared moved to group_vars.

1. **Group the hosts by role:** `[web]` with 36 servers, `[api]` and `[db]`, plus a parent `[app:children]`.
2. **Move company defaults:** time zone, NTP and `app_env` went into `group_vars/all/main.yml`.
3. **Move role settings:** `nginx_worker_connections: 8192` went into `group_vars/web/main.yml`, written once.
4. **Move secrets:** database passwords went into `group_vars/db/vault.yml`, encrypted with ansible-vault.
5. **Verify before running:** `ansible-inventory --host` on three random web servers showed 8192 everywhere.
6. **Roll out:** run the playbook with `--check --diff` first, then for real.

```yaml
---
- name: Configure nginx on web servers
  hosts: web
  become: true
  tasks:
    - name: Render nginx.conf from group variables
      ansible.builtin.template:
        src: templates/nginx.conf.j2
        dest: /etc/nginx/nginx.conf
        owner: root
        group: root
        mode: "0644"
        validate: nginx -t -c %s
      notify: Reload nginx

  handlers:
    - name: Reload nginx
      ansible.builtin.service:
        name: nginx
        state: reloaded
```

*site.yml. The playbook never mentions a number. It only uses the variable.*

```plaintext
events {
    worker_connections {{ nginx_worker_connections }};
}
```

*Part of templates/nginx.conf.j2. validate runs nginx -t on the rendered file before it replaces the old one.*

```plaintext
PLAY RECAP *********************************************************************
web1                       : ok=3    changed=2    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
web2                       : ok=3    changed=2    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
...
web36                      : ok=3    changed=2    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
```

*End of the real run across all 36 web servers: the template changed and the handler reloaded nginx.*

> 💡 **What changed**
> 
> The next exam season needed 16384 connections. Samar changed one line in group_vars/web/main.yml, opened a pull request, and a teammate reviewed a one line diff. All 36 servers, plus four new ones added that week, got the value on the next run. No host was missed, because no host had its own copy.

---

## 8. Common Myths

**✅ Pros**

- Reality: group_vars loads automatically when the folder sits next to the inventory or the playbook.
- Reality: a host can be in many groups and receives variables from all of them, merged in a fixed order.
- Reality: group_vars files beat [group:vars] in the INI file for the same group.
- Reality: group_vars/all is just a group like any other, so more specific groups override it.

**❌ Cons**

- Myth: you must include group_vars files with vars_files in every play.
- Myth: a host can only take variables from one group.
- Myth: values in the inventory file always win because the inventory loads first.
- Myth: anything in group_vars/all is fixed and cannot be changed per group.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| File name does not match the group | group_vars/webservers.yml loads for nobody, with no error | Name it exactly like the group, then check with --host |
| Same variable set in two sibling groups | The result depends on alphabetical order | Give each variable one owner group |
| Putting host specific values in a group file | Every host in the group gets one server's IP or ID | Keep unique values in host_vars |
| Secrets in plain group_vars files | Passwords land in Git history forever | Use a vault.yml file inside a group folder |
| Mixing [group:vars] and group_vars files | Nobody knows which value is live | Pick the group_vars folder and remove inline values |

---

## 10. Interview Questions on This Topic

Interviewers ask about group variables to check whether you have managed more than a handful of servers.

| Question | What a strong answer includes |
|---|---|
| Where can you define group variables? | [group:vars] in INI, vars in YAML inventory, and the group_vars folder |
| How does Ansible find group_vars? | host_group_vars plugin loads files next to the inventory and the playbook, matched by group name |
| Parent and child set the same variable. Which wins? | The child, because deeper groups merge later; all is the weakest |
| Two sibling groups set the same variable? | Alphabetical merge by default; ansible_group_priority in the inventory changes it |
| How do you keep secrets in group_vars? | A group folder with main.yml and an ansible-vault encrypted vault.yml |

#### A weak answer and a strong one

> Group variables are variables for a group. You put them in group_vars and they work for all hosts.

> A group variable applies to every host in a group. I keep them in a group_vars folder next to the inventory, one file or folder per group, with secrets in an encrypted vault.yml. Values merge from all to parent to child, so the most specific group wins, and siblings merge alphabetically unless ansible_group_priority is set. Before any change I run ansible-inventory --host to see the final value. We once had four servers miss a setting because it was copied per host; moving it to group_vars fixed that for good.

The strong answer covers location, precedence, secrets and verification, and it ends with a real problem the candidate solved.

---

## 11. Try This Today

You do not need any servers for this. It takes about 15 minutes on a Mac, a Linux machine or WSL.

- **Install:** `python3 -m pip install --user ansible-core`, or use `pipx install ansible-core`.
- **Build:** create the inventory.ini from section 4 with web, api, db and the app parent group, using made up IPs.
- **Add:** group_vars/all/main.yml, group_vars/app.yml and group_vars/web/main.yml with different values for nginx_worker_connections.
- **Check:** run `ansible-inventory -i inventory.ini --host api1` and predict the value before you look.
- **Break it:** put a host in two sibling groups with conflicting values, run the debug command from section 5, then add ansible_group_priority and run it again.

---

## 12. Key Takeaways

- Group variables give one value to every host in a group, including hosts added later.
- Use a group_vars folder next to the inventory, named exactly after each group.
- Values merge from all, to parent, to child, so the most specific group wins.
- Sibling groups merge alphabetically unless ansible_group_priority is set in the inventory.
- Check the final value with ansible-inventory --host before every risky change.
- Next up is **Host Variables**, which covers the values that truly belong to one server and how they override everything you set here.
