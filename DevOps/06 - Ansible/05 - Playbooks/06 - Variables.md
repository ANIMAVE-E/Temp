# Variables

*Ansible › Playbooks*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-variables

Advik worked on the platform team of an insurance company in Chennai. The policy service ran on 8 Ubuntu servers behind nginx, and about 1,100 field agents used it every day to issue policies from their phones. The service listened on port 8080, and that number was typed by hand in 9 places across three playbooks and two config templates.

Then the security team asked for the app to move to port 8443. Advik searched for `8080`, changed 8 of the 9 places and ran the deploy at 6 PM. The app came up on 8443, but the nginx template still had `proxy_pass http://127.0.0.1:8080;`. For 40 minutes every agent saw `502 Bad Gateway`, and around 260 policy quotes were lost. The fix took one minute. Finding it took the rest. A value that matters should live in exactly one place, and in Ansible that place is a variable.

![Map of this topic. A black header node says Variables and points to six parts. What a variable is, one name and one value. Where values come from, inventory, play and runtime. vars and vars_files, defining them in a play. Which value wins, precedence in short. Jinja2 in tasks, quotes, lists and defaults. And interview questions, what they really ask.](../images/ansible-variables/1796032529768-252807016.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Variable Is

> 💡 **In one line**
> 
> An Ansible variable is a named value, such as app_port: 8443, defined once in a play, a file, the inventory or the command line, and inserted into tasks and templates with Jinja2 syntax like {{ app_port }} when the playbook runs.

Variables let the same playbook work for different apps, servers and environments. The tasks stay the same. Only the values change. Instead of writing `8443` in nine places, you write `{{ app_port }}` in nine places and `app_port: 8443` once.

Names must start with a letter or underscore and can contain letters, numbers and underscores. `app_port` is fine. `app-port` and `2fa_enabled` are not. Avoid names Ansible already uses, such as `environment`, `name` or `hosts`, because they clash with keywords.

---

## 2. Defining Variables in a Play

The two places you will use first are `vars` inside the play and `vars_files`, which loads YAML files. Here is Advik's rewritten deploy play:

```yaml
---
- name: Deploy the policy service
  hosts: app
  become: true
  vars:
    app_name: policy-api
    app_version: "3.4.1"
    app_port: 8443
  vars_files:
    - vars/app.yml

  tasks:
    - name: Download the release jar
      ansible.builtin.get_url:
        url: "https://artifacts.example.in/{{ app_name }}/{{ app_version }}/{{ app_name }}.jar"
        dest: "{{ app_dir }}/{{ app_name }}-{{ app_version }}.jar"
        owner: "{{ app_user }}"
        mode: "0644"

    - name: Write the app config
      ansible.builtin.template:
        src: application.yml.j2
        dest: "{{ app_dir }}/application.yml"
        owner: "{{ app_user }}"
        mode: "0640"

    - name: Point nginx at the app port
      ansible.builtin.template:
        src: policy.conf.j2
        dest: /etc/nginx/sites-available/policy.conf
        mode: "0644"
```

*deploy.yml: values at the top, tasks only refer to names.*

```yaml
---
app_user: policy
app_dir: /opt/policy
java_opts: "-Xms512m -Xmx2g"
```

*vars/app.yml: loaded by vars_files. The path is relative to the playbook.*

Both templates now use the same variable. The nginx one has `proxy_pass http://127.0.0.1:{{ app_port }};` and the app config has `port: {{ app_port }}`. The two can no longer disagree. Templates get their own module later in this course.

> **Note**
> 
> Quote version numbers such as "3.4.1" and "1.20". Unquoted, YAML reads 1.20 as the number 1.2, and your download URL quietly points at the wrong release.

---

## 3. Using Variables With Jinja2

Ansible fills in `{{ name }}` with the Jinja2 template engine just before each task runs. There is one rule that catches every beginner: **if a value starts with `{{`, wrap the whole value in quotes**. Otherwise YAML thinks you are starting a dictionary.

```yaml
- name: Show the app port
  ansible.builtin.debug:
    msg: {{ app_port }}
```

*Wrong: the value starts with {{ and has no quotes.*

With ansible-core 2.19 and later, the syntax check stops with this message before anything runs (trimmed):

```plaintext
[ERROR]: YAML parsing failed: This may be an issue with missing quotes around a template block.

For example:

    raw: {{ some_var }}

Should be:

    raw: "{{ some_var }}"
```

If a variable is not defined anywhere, the task fails on that host. A typo like `{{ app_prot }}` gives `'app_prot' is undefined`. When a missing value is acceptable, give it a fallback with the `default` filter: `{{ log_level | default('info') }}`. To leave an optional module argument out completely, use `default(omit)`.

Jinja2 also gives you **filters**, small functions written after a pipe. `{{ app_name | upper }}` prints POLICY-API, `{{ allowed_cidrs | join(',') }}` turns a list into one comma separated string, and `{{ app_port | int }}` makes sure a value read from a file is treated as a number. You will meet many more filters later, but these three already cover a lot of daily playbook work.

---

## 4. Lists and Dictionaries

Variables are not only strings and numbers. Real playbooks use lists and dictionaries all the time.

```yaml
---
- name: Explore list and dictionary variables
  hosts: localhost
  connection: local
  gather_facts: false
  vars:
    allowed_cidrs:
      - 10.40.0.0/16
      - 10.41.0.0/16
    db:
      host: db-01.internal
      port: 5432
      name: policies

  tasks:
    - name: Show list and dictionary access
      ansible.builtin.debug:
        msg:
          - "first cidr: {{ allowed_cidrs[0] }}"
          - "db url: postgresql://{{ db.host }}:{{ db['port'] }}/{{ db.name }}"
          - "log level: {{ log_level | default('info') }}"
```

*Index a list with [0]. Read a dictionary key with a dot or with brackets.*

Running it on any machine with ansible-core installed prints this; the play talks only to localhost and changes nothing:

```plaintext
TASK [Show list and dictionary access] *****************************************
ok: [localhost] => {
    "msg": [
        "first cidr: 10.40.0.0/16",
        "db url: postgresql://db-01.internal:5432/policies",
        "log level: info"
    ]
}
```

Prefer bracket notation, `db['port']`, when a key could clash with a Python method name such as `keys` or `items`. Dot notation is shorter and fine for ordinary keys.

---

## 5. Where Variables Come From

A play's `vars` section is only one source. When a task runs on a host, Ansible merges values from many places into one set for that host.

![How variables reach a task, in two rows. Top row: the inventory with group_vars and host_vars, the playbook with vars and vars_files, and runtime values from facts, register and -e. Bottom row: values are merged per host and precedence decides, highlighted in yellow. Jinja2 renders the template so app_port becomes 8443, also yellow. Then the module runs with real values, shown in black.](../images/ansible-variables/1796032531038-406185345.png)

*Each host gets its own merged set of variables before any task runs.*

| Source | Where you write it | Typical use |
|---|---|---|
| Play vars | vars: in the play | Values used by this playbook only |
| vars_files | Separate YAML files | Longer settings, one file per app |
| group_vars | group_vars/app.yml next to the inventory | Values shared by every host in a group |
| host_vars | host_vars/app-03.yml | One server's differences |
| Facts | Gathered by the setup module | OS, IP addresses, memory, CPU count |
| Registered | register: on a task | Use one task's output in a later task |
| Extra vars | -e on the command line | One off overrides, such as a release version |

To see every variable a host ends up with from the inventory, run `ansible-inventory -i inventory.ini --host app-03`. Group, host and extra variables each get a full topic later in this course.

---

## 6. Which Value Wins

If the same name is set in two places, Ansible follows a fixed precedence order with 22 levels. You do not need all of them today. These six cover most real playbooks, from weakest to strongest:

![Variable precedence in two rows, from lowest to highest. Top row: role defaults, lowest and easy to override, in grey. group_vars, all first, then each group. host_vars, for one server. Bottom row: play vars, then vars_files. Task vars for one task only, highlighted in yellow. Extra vars passed with -e always win, shown in black.](../images/ansible-variables/1796032532249-445461551.png)

*More specific beats more general, and -e beats everything.*

```bash
ansible-playbook -i inventory.ini deploy.yml -e app_version=3.4.2
```

*Release a new version without editing any file. Extra vars override vars in the play.*

The rule of thumb is simple: the closer a value is to the task, the stronger it is. Put safe defaults low, environment values in `group_vars`, and keep `-e` for deliberate one off changes. A full topic on precedence comes later.

---

## 7. Advik's Port Change, Done Properly

A month later the security team asked for one more change: a new port, 9443, for a partner API. This time Advik followed a plan.

1. **Find every literal:** `grep -rn '8443' playbooks/ templates/` showed where the port was still hard coded.
2. **Define it once:** `app_port` went into `group_vars/app.yml`, shared by all three playbooks.
3. **Replace the literals:** every task and template now uses `{{ app_port }}`.
4. **Check the value per host:** `ansible -i inventory.ini app -m ansible.builtin.debug -a 'var=app_port'` printed the same port for all 8 servers.
5. **Dry run:** `--check --diff` on one server showed both templates changing together.
6. **Deploy:** the full run, then a curl through nginx to confirm a 200.

The partner port went live in 12 minutes with zero errors for agents. When someone later asked where the port is set, the answer was a single file and a single line.

> 💡 **What changed**
> 
> Advik did not get better at searching. The playbooks stopped storing the same fact in many places. When a value exists once, changing it is one edit, and the tasks and templates that use it move together.

---

## 8. Common Myths

**✅ Pros**

- Reality: variables come from many sources and are merged per host, not only from vars.
- Reality: quotes are needed only when a value starts with {{, but they never hurt.
- Reality: -e beats every other source, so it is a strong tool to use carefully.
- Reality: plain variables are visible in Git, so secrets belong in Ansible Vault.

**❌ Cons**

- Myth: a variable can only be defined in the vars section of a play.
- Myth: every Jinja2 expression in YAML must be quoted or it fails.
- Myth: a value in the play's vars always beats a value passed with -e.
- Myth: a password in vars is safe because only the team reads the repo.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Hard coding a value in many tasks | One place is missed during a change | Define it once as a variable |
| msg: {{ var }} without quotes | YAML parsing fails before the run | Quote any value that starts with {{ |
| Unquoted version like 1.20 | YAML turns it into the number 1.2 | Quote versions: "1.20" |
| Dashes in names like app-port | Ansible stops with Invalid variable name | Use underscores: app_port |
| Same name set in five places | Nobody knows which value wins | One home per variable, documented |
| Secrets in plain vars | Passwords end up in Git history | Use Ansible Vault for secrets |

---

## 10. Interview Questions on This Topic

Variable questions test whether you can keep a growing playbook maintainable.

| Question | What a strong answer includes |
|---|---|
| How do you define variables in a playbook? | vars, vars_files, and inventory group_vars and host_vars |
| Why must {{ var }} sometimes be quoted? | A value starting with { looks like a YAML dictionary |
| How do you handle a possibly undefined variable? | default filter, default(omit), or fail early with a clear check |
| If a value is set in vars and with -e, which wins? | Extra vars always win; they are the highest precedence |
| Where do you keep environment specific values? | group_vars per environment inventory, not inside tasks |

#### A weak answer and a strong one

> Variables are values you put in the vars section and then use with curly braces.

> A variable is a named value Ansible merges per host from the inventory, the play, vars_files, facts, registered results and -e, with a fixed precedence where extra vars win. I quote values that start with {{, use default for optional values, and keep each value in one home, usually group_vars. A port hard coded in nine places once cost us 40 minutes of 502s, so now every shared value is a variable.

The strong answer names sources, precedence and quoting, and ties them to a real outage the candidate fixed.

---

## 11. Try This Today

This exercise runs only against localhost and changes nothing, so it is free on any Linux machine, WSL or Mac with Ansible installed.

- **Create:** the list and dictionary play from section 4 as `vars.yml`, and run `ansible-playbook vars.yml`.
- **Override:** run it again with `-e log_level=debug` and watch the default disappear.
- **Break it:** remove the quotes around one `{{ }}` value and read the error, then misspell a variable and read that error too.
- **Move values:** put `db` into `vars/db.yml`, load it with `vars_files`, and confirm the output is the same.

---

## 12. Key Takeaways

- A variable is a named value defined once and inserted with {{ name }} wherever it is needed.
- vars and vars_files define values in a play; inventory, facts, register and -e add more.
- Quote any YAML value that starts with {{, and quote version numbers.
- Use default for optional values; an undefined variable fails the task on that host.
- Extra vars from -e always win; more specific sources beat more general ones.
- Next up is **Handlers**, which shows how to restart a service only when a task actually changed its config.
