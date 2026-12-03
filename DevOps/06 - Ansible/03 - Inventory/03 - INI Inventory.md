# INI Inventory

*Ansible › Inventory*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-ini-inventory

Aadhya ran infrastructure for a chain of hospitals in Kochi. The patient portal, where families check lab reports and book appointments, ran on 9 Linux servers: 4 nginx web servers, 3 Django app servers and a PostgreSQL primary with one replica. Everything was managed with Ansible from a single INI inventory that had grown to about 120 lines over two years.

One Thursday a teammate added `enable_debug=false` under `[app:vars]` so the settings template could read it, and pushed the release at 6 PM. The template line was `DEBUG = {{ 'True' if enable_debug else 'False' }}`. The rendered file said `DEBUG = True`. For 3 hours and 10 minutes, every server error showed visitors a full Django debug page with stack traces, and the monitoring tool counted 412 of them before a doctor reported a strange screen. The value looked like a boolean. Ansible had stored it as the five letter string `"false"`, and any non empty string is true. That evening Aadhya learned how INI inventories really read values.

![Map of this topic. At the top is a black header node, INI Inventory, pointing to a dashed box with six parts. Hosts, groups and ranges, the basic shape. The :vars sections and the string trap, where false is not false. Host line variables, parsed as Python literals. The :children sections, groups of groups. Checking the file with ansible-inventory --host. And Aadhya's DEBUG mode, 3 hours in production.](../images/ansible-ini-inventory/1796031672676-130496032.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an INI Inventory Is

> 💡 **In one line**
> 
> An INI inventory is a static Ansible inventory written in INI style, with hosts listed under [group] headers, optional key=value variables on host lines, and special [group:vars] and [group:children] sections.

It is the oldest inventory format, the one most tutorials show first, and the one the built in `ansible.builtin.ini` plugin reads. You do not have to enable anything. Any file that is not valid YAML or a script, such as `hosts.ini` or a file called just `hosts`, is tried as INI. The extension is only a convention.

INI is short and easy to scan, which is why teams love it. Its weakness is types. YAML knows that `false` is a boolean. INI has no types at all, so Ansible has to guess, and this lesson shows exactly how it guesses.

---

## 2. Hosts, Groups and Ranges

Here is Aadhya's inventory, trimmed to the parts that matter. Lines starting with `#` or `;` are comments.

```ini
# Kochi hospital chain, production
[web]
web[01:04].kochi.example.in

[app]
app01 ansible_host=10.30.2.11 gunicorn_workers=4
app02 ansible_host=10.30.2.12 gunicorn_workers=4
app03 ansible_host=10.30.2.13

[db]
db-primary ansible_host=10.30.3.10 ansible_port=2222
db-replica ansible_host=10.30.3.11 ansible_port=2222 pg_role=replica

[backend:children]
app
db

[app:vars]
gunicorn_workers=4
enable_debug=false

[all:vars]
ansible_user=deploy
ansible_python_interpreter=/usr/bin/python3
```

*hosts.ini as it was on the day of the incident.*

![Anatomy of an INI inventory. At the top is the black node hosts.ini, read top to bottom. It has three kinds of sections. Group sections such as  web ,  app  and  db  hold hosts, ranges and inline variables, and their host line values like 4, True and lists get real types. The  backend:children  section puts groups inside a group. The  app:vars  section, highlighted in yellow, holds one variable per line, and unquoted words like false and yes stay strings, also highlighted in yellow.](../images/ansible-ini-inventory/1796031675762-884089867.png)

*Three kinds of sections. The yellow path is where most surprises come from.*

- **A [name] header:** starts a group. Every host below it belongs to that group until the next header.
- **Hosts before any header:** land in the built in `ungrouped` group.
- **Ranges:** `web[01:04].kochi.example.in` expands to web01 through web04, keeping the leading zero. Letters work too, as in `redis-[a:c]`, and a third number sets a step, so `worker[01:10:3]` gives worker01, 04, 07 and 10.
- **Aliases:** `app01 ansible_host=10.30.2.11` gives a readable name while Ansible connects to the IP.

---

## 3. Variables on Host Lines

A host line can carry any number of `key=value` pairs separated by spaces. Each value goes through Python's `ast.literal_eval`, so it gets a real type when it looks like a Python literal.

| Written on a host line | What Ansible stores | Why |
|---|---|---|
| `gunicorn_workers=4` | Integer 4 | Valid Python number |
| `use_tls=True` | Boolean true | Python's capital T True |
| `use_tls=true` | String "true" | Lowercase true is not a Python literal |
| `file_mode=0755` | String "0755" | A leading zero is not a valid Python 3 number |
| `build_id=42` or `build_id='42'` | Integer 42 both times | The line splitter removes plain quotes before parsing; write `"'42'"` to keep a string |
| `ports="[80, 443]"` | List of two integers | A valid Python list literal |

There must be no spaces around `=` on a host line. Ansible splits host lines on whitespace, so `ansible_port = 2222` breaks the whole file.

```plaintext
[WARNING]: Failed to parse inventory with 'ini' plugin: Failed to parse inventory: Expected key=value host variable assignment, got: ansible_port
```

*The error ansible-core 2.21 prints for db-primary ansible_port = 2222.*

---

## 4. Group Variables with :vars, and the String Trap

A `[group:vars]` section sets variables for every host in that group, one per line. Spaces around `=` are allowed here, and everything after the `=` is the value.

Older guides, and the ini plugin's own documentation, say `:vars` values are always strings. In practice, ansible-core 2.21 tries the same literal parsing here and falls back to a string when it fails. Either way, the rule that protects you is the same: **unquoted lowercase true, false, yes and no are strings**, because none of them is a Python literal.

![How the ini plugin reads one value. At the top is the black node  app:vars  enable_debug=false. The ini plugin tries Python literal parsing. If it parses, values like 4, True and a list get real types. If it fails, as with false, the value is kept as the string false, highlighted in yellow. From there, a Jinja2 if on the string false treats any non empty string as true, shown in grey. The fix, in a black node, is the bool filter or moving the value to YAML group_vars.](../images/ansible-ini-inventory/1796031678735-548966683.png)

*The value that caused Aadhya's incident took the yellow path.*

You can see the stored type with `type_debug`. This ad hoc command runs only on your own machine, so it is safe to try. It produced this output on ansible-core 2.21:

```bash
ansible app03 -i hosts.ini -c local -m ansible.builtin.debug -a 'msg={{ enable_debug | type_debug }}'
```

```plaintext
app03 | SUCCESS => {
    "msg": "str"
}
```

A `when: enable_debug` condition now fails loudly on recent ansible-core, because conditionals must return a real boolean. Templates are not that strict. `{% if enable_debug %}` and `'True' if enable_debug else 'False'` quietly treat the string as true, which is exactly what bit Aadhya.

---

## 5. Groups of Groups with :children

A `[parent:children]` section lists group names, not hosts. Targeting `backend` reaches every host in `app` and `db`. A child group's variables win over the parent's, and `[all:vars]` is the weakest of all, which makes it a good place for defaults like `ansible_user`.

> **Note**
> 
> If a :children section names a group that is defined nowhere, such as apps instead of app, recent ansible-core refuses the whole file with "Section [backend:children] includes undefined group 'apps'". The danger is the opposite case: a typo that matches another real group adds the wrong servers without any error.

---

## 6. Checking an INI File

Read the file the way Ansible reads it. `--graph` shows group membership with ranges expanded, and `--host` shows final values with their types.

```bash
ansible-inventory -i hosts.ini --graph
ansible-inventory -i hosts.ini --host app03
```

```plaintext
@all:
  |--@ungrouped:
  |--@web:
  |  |--web01.kochi.example.in
  |  |--web02.kochi.example.in
  |  |--web03.kochi.example.in
  |  |--web04.kochi.example.in
  |--@backend:
  |  |--@app:
  |  |  |--app01
  |  |  |--app02
  |  |  |--app03
  |  |--@db:
  |  |  |--db-primary
  |  |  |--db-replica
{
    "ansible_host": "10.30.2.13",
    "ansible_python_interpreter": "/usr/bin/python3",
    "ansible_user": "deploy",
    "enable_debug": "false",
    "gunicorn_workers": 4
}
```

*Output from ansible-core 2.21 on the file above. The quotes around "false" are the clue.*

In JSON, numbers and booleans have no quotes. `"false"` with quotes is a string, and that one pair of quote marks was the whole incident.

---

## 7. Aadhya's Inventory, Fixed Properly

Aadhya did not abandon INI. The host list stayed in INI because it was short and readable. Typed values moved to YAML, where `false` really is false.

```ini
[web]
web[01:04].kochi.example.in

[app]
app01 ansible_host=10.30.2.11
app02 ansible_host=10.30.2.12
app03 ansible_host=10.30.2.13

[db]
db-primary ansible_host=10.30.3.10
db-replica ansible_host=10.30.3.11

[backend:children]
app
db
```

*hosts.ini after the fix: only hosts, groups and addresses.*

```yaml
---
gunicorn_workers: 4
enable_debug: false
```

*group_vars/app.yml next to hosts.ini.*

```yaml
---
ansible_port: 2222
```

*group_vars/db.yml, so the port is written once instead of on every host line.*

```plaintext
DEBUG = {{ enable_debug | bool }}
WORKERS = {{ gunicorn_workers | int }}
```

*The settings.py.j2 template lines. The bool and int filters make the template safe even if a string slips in again.*

1. **Roll back first:** redeploy with `enable_debug` set in YAML and confirm `DEBUG = False` on all 3 app servers.
2. **Strip values out of hosts.ini:** keep only hosts, groups and `ansible_host`.
3. **Move typed values to group_vars:** one YAML file per group.
4. **Harden templates:** add `| bool` and `| int` wherever a value decides behaviour.
5. **Check types in review:** paste `ansible-inventory --host app01` into every pull request that touches variables.

Running `ansible-inventory --host app03` on the new layout now prints `"enable_debug": false` with no quotes, and the template renders `DEBUG = False`. The next release went out at 6 PM on a Thursday again, and nobody saw a debug page.

> 💡 **What changed**
> 
> The INI file went back to doing what it is good at, listing hosts and groups. Values that have a type went to YAML, and templates stopped trusting raw input. The bug class disappeared, not just the one bug.

---

## 8. INI or YAML?

|  | INI inventory | YAML inventory |
|---|---|---|
| Readability for host lists | Very compact | More lines, more indentation |
| Value types | Guessed; lowercase true and false stay strings | Real types: true, false, numbers, lists, dicts |
| Lists and dictionaries | Awkward, only as Python literals | Natural |
| Spaces around = | Break host lines | Not applicable |
| Best use | Short host lists with variables kept in group_vars | Inventories that carry structured variables |

#### Common myths

**✅ Pros**

- Reality: lowercase false in INI is a non empty string, and templates treat it as true.
- Reality: INI and YAML inventories produce the same groups, patterns and precedence.
- Reality: INI host lists plus YAML group_vars is a common, clean production setup.
- Reality: ansible-inventory --host shows every value with its type before anything runs.

**❌ Cons**

- Myth: writing enable_debug=false in INI gives you a boolean false.
- Myth: INI inventories are a different, older feature with different rules.
- Myth: you must choose INI or YAML for everything in a project.
- Myth: type problems only show up when a play runs on real servers.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Lowercase true or false in INI | Stored as strings, templates treat them as true | Put booleans in YAML group_vars, use \| bool |
| Spaces around = on a host line | The whole inventory fails to parse | Write key=value with no spaces |
| Typo in a :children entry | The file fails to parse, or the wrong group joins | Check with ansible-inventory --graph |
| Same variable on host lines and in :vars | Hard to know which value wins | Keep each value in one place |
| file_mode=644 written unquoted | Becomes the number 644, not octal | Set modes in YAML as quoted strings, like "0644" |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you define a group of groups in INI? | A [parent:children] section listing group names |
| How does INI handle variable types? | Python literal parsing, fallback to string; lowercase true and false stay strings |
| How do you add 20 numbered web servers? | A range like web[01:20].example.com |
| Where should variables live? | group_vars and host_vars YAML files, not long host lines |
| How do you see what Ansible parsed? | ansible-inventory --graph and --host, watching for quoted values |

#### A weak answer and a strong one

> An INI inventory is a file with groups in square brackets and the server names under them.

> An INI inventory lists hosts under [group] headers, supports ranges like web[01:04], host line variables, [group:vars] and [group:children]. The catch is types: Ansible tries Python literal parsing and falls back to strings, so lowercase false is a truthy string. I keep INI for host lists, put typed variables in group_vars YAML, use | bool in templates, and check with ansible-inventory --host. We once shipped Django DEBUG on for three hours because of that exact string.

The strong answer shows the syntax, explains the type behaviour, and gives the guardrails that came from a real incident.

---

## 11. Try This Today

Everything here runs locally with ansible-core and no servers, so it is free.

- **Create:** a `hosts.ini` with a `[web]` range, an `[app]` group, a `[backend:children]` section and an `[app:vars]` section containing `flag_a=false`, `flag_b=False` and `count=4`.
- **Inspect:** run `ansible-inventory -i hosts.ini --host` on one app host and note which values have quotes.
- **Break it:** add spaces around `=` on a host line and read the error, then fix it.
- **Fix it properly:** move the flags to `group_vars/app.yml` and run `--host` again to see real booleans.

---

## 12. Key Takeaways

- INI inventories use [group] headers, ranges, host line key=value pairs, :vars and :children.
- Values go through Python literal parsing; anything that fails, including lowercase true and false, becomes a string.
- Templates treat any non empty string as true, so use | bool and | int on values that drive behaviour.
- Keep INI for hosts and groups, and put typed variables in group_vars YAML.
- ansible-inventory --graph and --host show exactly what Ansible parsed, quotes and all.
- Next up is **YAML Inventory**, which writes the same hosts and groups in YAML, where values keep their real types.
