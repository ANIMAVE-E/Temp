# Variable Precedence

*Ansible › Variables*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-variable-precedence

Harsh was a DevOps engineer at an insurance tech company in Chennai. The claims API ran on 12 Java servers, and every morning between 10 and 11 AM, when hospitals uploaded discharge papers, the servers ran out of memory. The JVM was started with `-Xmx1g`, which was simply too small for the new PDF parsing feature. The fix looked like a one line change.

Harsh opened `inventory/group_vars/prod.yml`, set `java_heap: 4g`, ran the playbook and went for lunch. The next morning the OOM kills came back, 11 of them before noon, and about 40,000 policyholders saw the claims portal time out. Harsh checked the inventory with `ansible-inventory --host claims01`, and it clearly said 4g. The systemd unit on the server still said 1g. It took three hours to find a forgotten line in the role's `vars/main.yml` that set `java_heap: 1g`, and role vars beat inventory group vars every time.

Nothing was broken in Ansible. It followed its precedence rules exactly. Harsh just did not know them yet.

![Map of this topic. A black header node reads Variable Precedence and points to six parts. Which value wins: one name, many sources. Roles done right: defaults versus vars. The full order: 22 levels, low to high. Dictionaries: replaced, not merged. Proving it: one variable, four values. Interview questions: what they really ask.](../images/ansible-variable-precedence/1796032104941-562533696.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Variable Precedence Is

> 💡 **In one line**
> 
> Variable precedence is the fixed order Ansible uses to decide which value a variable gets when the same name is defined in more than one place, with the highest level that defines it winning.

By now you have seen variables in many places: inventory files, `group_vars` and `host_vars` folders, play `vars`, role folders, `set_fact`, `register` and the `-e` flag. Ansible does not merge these or pick the newest one. It walks a ladder of 22 levels and the highest level that defines the name wins for that host.

The general idea is simple: **the more specific and the later a value is set, the higher it sits**. A host beats its group, a task beats its play, and something you type on the command line beats everything.

---

## 2. The Full Order, Lowest to Highest

This is the order from the official Ansible documentation. Level 1 is the weakest and level 22 is the strongest. You do not need to memorise every line, but you should know where the common ones sit.

| Level | Source | Typical example |
|---|---|---|
| 1 | Command line values that are not variables | -u deploy, -k |
| 2 | Role defaults | roles/app/defaults/main.yml |
| 3 | Inventory file or script group vars | [web:vars] in hosts.ini |
| 4 | Inventory group_vars/all | inventory/group_vars/all.yml |
| 5 | Playbook group_vars/all | group_vars/all.yml next to site.yml |
| 6 | Inventory group_vars/* | inventory/group_vars/prod.yml |
| 7 | Playbook group_vars/* | group_vars/prod.yml next to site.yml |
| 8 | Inventory file or script host vars | web01 java_heap=2g in hosts.ini |
| 9 | Inventory host_vars/* | inventory/host_vars/web01.yml |
| 10 | Playbook host_vars/* | host_vars/web01.yml next to site.yml |
| 11 | Host facts and cached set_fact | ansible_facts gathered by setup |
| 12 | Play vars | vars: in the play |
| 13 | Play vars_prompt | vars_prompt: in the play |
| 14 | Play vars_files | vars_files: in the play |
| 15 | Role vars | roles/app/vars/main.yml |
| 16 | Block vars | vars: on a block |
| 17 | Task vars | vars: on a single task |
| 18 | include_vars | ansible.builtin.include_vars task |
| 19 | set_fact and registered vars | set_fact, register |
| 20 | Role params | role: app with parameters in roles: or include_role |
| 21 | Include params | vars passed to include_tasks |
| 22 | Extra vars | -e java_heap=6g or -e @prod.yml |

> **Note**
> 
> Within inventory, one more rule applies: a child group beats its parent group, and groups at the same depth load in alphabetical order unless you set `ansible_group_priority`. That was covered in the Group Variables topic.

---

## 3. Five Rules That Cover Most Real Cases

![The precedence ladder in three rows. Top row: role defaults at level 2, the weakest, then group vars from inventory and playbook folders at levels 3 to 7, then host vars at levels 8 to 10. Second row: play vars, vars_prompt and vars_files at levels 12 to 14, then role vars at level 15, highlighted yellow, then set_fact and register at level 19, also yellow. At the bottom, a black node: extra vars with -e at level 22, which always wins.](../images/ansible-variable-precedence/1796032105599-450857145.png)

*Read the ladder left to right, top to bottom. Each step beats everything before it.*

1. **Role defaults lose to everything.** That is their job: a safe fallback anyone can override.
2. **Host beats group, child group beats parent.** host_vars/web01.yml wins over group_vars/web.yml, which wins over group_vars/all.yml.
3. **Playbook folder beats inventory folder.** A group_vars folder next to the playbook wins over the one next to the inventory, at the same group.
4. **Role vars beat inventory.** Anything in roles/x/vars/main.yml overrides every group_vars and host_vars value. This is the trap Harsh fell into.
5. **Extra vars always win.** Not even set_fact can change a value passed with -e during that run.

---

## 4. Proving It With One Variable

The best way to trust the ladder is to watch it. Harsh rebuilt the problem in a small lab with one variable defined in three places.

```plaintext
lab/
  site.yml
  inventory/
    hosts.ini
    group_vars/
      prod.yml           java_heap: 4g
  roles/
    claims_api/
      defaults/main.yml  java_heap: 512m
      vars/main.yml      java_heap: 1g
      tasks/main.yml
```

*The lab layout. Each file sets java_heap to a different value.*

```yaml
---
- name: Show the heap size
  ansible.builtin.debug:
    msg: "java_heap is {{ java_heap }}"
```

*roles/claims_api/tasks/main.yml*

```yaml
---
- name: Configure claims servers
  hosts: prod
  gather_facts: false
  roles:
    - claims_api
```

*site.yml*

```bash
ansible-playbook -i inventory/hosts.ini site.yml
ansible-playbook -i inventory/hosts.ini site.yml -e java_heap=6g
```

*Run once normally, then once with an extra var.*

Output from ansible-core 2.21, trimmed to the task lines. Your host name will differ.

```plaintext
TASK [claims_api : Show the heap size] *****************************************
ok: [claims01] => {
    "msg": "java_heap is 1g"
}

TASK [claims_api : Show the heap size] *****************************************
ok: [claims01] => {
    "msg": "java_heap is 6g"
}
```

The first run prints 1g: role vars at level 15 beat the group var at level 6, which beats the default at level 2. The second run prints 6g because extra vars sit at the top. Delete `vars/main.yml` and run again, and you get 4g, the value Harsh actually wanted.

---

## 5. Why ansible-inventory Misled Harsh

During the incident, Harsh trusted this command:

```bash
ansible-inventory -i inventory/hosts.ini --host claims01
```

```plaintext
{
    "ansible_host": "10.20.1.11",
    "java_heap": "4g"
}
```

The output was correct, but only for the inventory levels. `ansible-inventory` reads hosts, groups, group_vars and host_vars. It knows nothing about plays, roles, set_fact or `-e`, because none of those exist until a playbook runs. The same is true for an ad hoc `ansible claims01 -m debug -a var=java_heap`.

> 💡 **The only honest answer**
> 
> To see the value a task really uses, ask from inside the play, at the point where it is used. A debug task placed right before the template, with `var: java_heap`, shows the final resolved value for each host. Everything else shows only part of the ladder.

```yaml
- name: Show the value the template will use
  ansible.builtin.debug:
    var: java_heap
  tags: [debug]
```

*Add this as the first task of the role. Run it alone with `--tags debug` and `--check`.*

---

## 6. Dictionaries Are Replaced, Not Merged

Precedence works on the whole variable, not on keys inside it. If a dictionary is defined at two levels, the higher one replaces the lower one completely.

```yaml
app_settings:
  port: 8080
  tls: true
  pool_size: 20
```

*roles/claims_api/defaults/main.yml*

```yaml
app_settings:
  pool_size: 50
```

*inventory/group_vars/prod.yml*

In production, `app_settings` now has only `pool_size: 50`. The port and the TLS flag are gone, and a template that reads `app_settings.port` fails with an undefined variable error. This is the default `hash_behaviour = replace`, and changing it globally to merge is discouraged by the Ansible docs.

Two clean ways out: use flat names like `app_port` and `app_pool_size`, or keep a defaults dictionary and an overrides dictionary and join them where you use them.

```yaml
- name: Build the final settings
  ansible.builtin.set_fact:
    app_config: "{{ app_settings_defaults | combine(app_settings_overrides | default({})) }}"
```

*combine merges two dictionaries, and keys from the right side win.*

---

## 7. Harsh's Fix and the Team Rule

![Harsh's incident and fix. Top row: group_vars/prod.yml sets java_heap to 4g at level 6, then role vars/main.yml sets java_heap to 1g at level 15, highlighted yellow, so the template renders -Xmx1g and OOM kills happen hourly, shown in grey. Bottom row: move the 1g value to role defaults, now level 2, so group_vars wins and -Xmx4g is set on all 12 servers, shown as the black final outcome.](../images/ansible-variable-precedence/1796032106414-40368784.png)

*One file move changed which level the value came from.*

The fix was a single move: the line went from `roles/claims_api/vars/main.yml` to `roles/claims_api/defaults/main.yml`. Harsh then added a check so the heap can never silently fall back to a small value in production.

```yaml
- name: Refuse a tiny heap in production
  ansible.builtin.assert:
    that:
      - java_heap in ['2g', '4g', '6g', '8g']
    fail_msg: "java_heap is {{ java_heap }}, check defaults, group_vars and -e"
  when: "'prod' in group_names"
```

The playbook ran on all 12 servers in about four minutes. The systemd units showed `-Xmx4g`, the next morning's upload rush passed with zero OOM kills, and the team wrote down one rule for every role: **anything a user might change goes in defaults; only true constants, like a package name, go in vars**.

| Put the value in | When | Example |
|---|---|---|
| Role defaults | Users of the role may need a different value | java_heap, app_port, log_level |
| Role vars | The value must not change across environments | Package name, service unit name |
| group_vars | One value for a whole environment or tier | Heap for all prod claims servers |
| host_vars | One server is genuinely different | A bigger heap on a reporting node |
| -e | A one off run or a CI pipeline parameter | release_version=2026.11.3 |

---

## 8. Common Myths

**✅ Pros**

- Reality: the order is fixed and documented, so the same inputs always give the same value.
- Reality: ansible-inventory only shows inventory levels; play and role values come later.
- Reality: role vars at level 15 beat every group_vars and host_vars file.
- Reality: dictionaries are replaced as a whole unless you merge them with combine.

**❌ Cons**

- Myth: Ansible picks whichever value it happens to read last.
- Myth: ansible-inventory --host shows the final value a task will use.
- Myth: group_vars always overrides anything inside a role.
- Myth: setting one key in group_vars updates only that key of a dictionary.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Tunable values in role vars | group_vars changes are silently ignored | Put tunables in defaults/main.yml |
| Trusting ansible-inventory for final values | You debug the wrong layer for hours | Print the value with debug inside the play |
| Overriding one key of a dictionary | Other keys vanish and templates break | Use flat names or combine |
| Same name at many levels | Nobody knows where a value comes from | Define each variable in one or two places only |
| Using -e for permanent settings | Values live in shell history and CI scripts | Keep permanent values in group_vars |
| Expecting -u to beat ansible_user | Inventory ansible_user overrides the flag | Set the user in one place, usually inventory |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is variable precedence? | A fixed 22 level order; highest level defining the name wins |
| Role defaults versus role vars? | Defaults at level 2 for tunables, vars at level 15 for constants |
| What always wins? | Extra vars from -e, even over set_fact |
| How do you find where a value comes from? | debug inside the play, check vars, defaults, group_vars, -e |
| What happens to dictionaries at two levels? | Replaced whole by default; merge with combine |

#### A weak answer and a strong one

> Extra vars have the highest priority and role defaults have the lowest. Everything else is somewhere in between.

> Ansible has a fixed 22 level order. Role defaults sit at the bottom so anyone can override them; inventory group_vars and host_vars come next, with host beating group; then play vars, then role vars at level 15, then set_fact and register, and extra vars always win. I once lost three hours because a heap size sat in role vars and beat our group_vars. Now tunables go in defaults, and I check final values with a debug task inside the play, not ansible-inventory.

The strong answer places role vars correctly, which is where most people go wrong, and shows a real debugging habit.

---

## 11. Try This Today

This lab needs only Ansible on your laptop and about 20 minutes. Use `ansible_connection=local` in the inventory so nothing remote is touched.

- **Step 1:** build the lab layout from section 4 with one host, `claims01 ansible_connection=local`.
- **Step 2:** run the playbook and confirm it prints 1g. Then add `-e java_heap=6g` and confirm 6g.
- **Step 3:** delete vars/main.yml and confirm 4g. Then add `inventory/host_vars/claims01.yml` with 3g and see host beat group.
- **Step 4:** compare each run with `ansible-inventory --host claims01` and note when the two disagree.
- **Step 5:** define a dictionary in defaults and one key of it in group_vars, print it, and watch the other keys disappear.

---

## 12. Key Takeaways

- Ansible resolves every variable through a fixed 22 level order, and the highest level that defines it wins.
- Role defaults are the weakest level; role vars at level 15 beat all inventory values.
- Extra vars with -e always win, even over set_fact and register.
- ansible-inventory shows only inventory levels; check final values with debug inside the play.
- Dictionaries are replaced as a whole; use flat names or combine to merge.
- Next up is **Prompt Variables**, which shows how vars_prompt asks the person running a playbook for a value at run time, and where that value sits on this ladder.
