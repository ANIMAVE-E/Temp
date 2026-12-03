# Role Structure

*Ansible › Roles*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-role-structure

Aadhya had moved from backend work to the platform team at a lending fintech in Chennai. The company's PostgreSQL servers were built by a `postgres` role that a contractor had written two years earlier. It worked, so nobody opened it. Its `tasks/main.yml` was 540 lines long, templates sat in the `files/` folder, and the handlers were written as ordinary tasks at the bottom.

On the 5th of the month, EMI collection day, the app tier scaled from 4 to 9 servers. Each one opened up to 30 database connections. Within minutes the logs filled with `FATAL: sorry, too many clients already`, and for 40 minutes about 3,800 EMI payments failed and had to be retried. The strange part was that the team had already raised `postgres_max_connections` to 300 in `group_vars` three weeks earlier. The pull request was merged and the playbook ran green. The server still said 100. It took Aadhya three hours to find out why, and the answer was in the role's folder layout.

![Map of this topic. A black header node says Role Structure and points to six parts. The full layout, every folder and main.yml. Tasks and handlers, split into small files. Defaults versus vars, who can override what. Templates and files, found without paths. The meta folder, dependencies and arg specs. And interview questions, what they really ask.](../images/ansible-role-structure/1796032275911-9915104.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Role Structure Means

> 💡 **In one line**
> 
> Role structure is the fixed set of folder names inside a role, such as tasks, handlers, defaults, vars, templates, files and meta, each with its own main.yml or purpose, which Ansible loads automatically and treats differently, especially when deciding which variable value wins.

In the last topic you saw that a role is a folder with a known layout. This topic is about that layout. The names are not a style choice. Ansible looks for exact folder names and gives each one a specific job. Put a file in the wrong folder and Ansible either ignores it or, worse, treats it with a different priority than you expected.

That is exactly what happened to Aadhya's team. The contractor had put `postgres_max_connections: 100` in `vars/main.yml` instead of `defaults/main.yml`. One folder name decided that the inventory value of 300 would never win.

---

## 2. The Full Layout at a Glance

Here is the `postgres` role after Aadhya rebuilt it. Every folder is a standard name.

```plaintext
roles/postgres/
  README.md
  defaults/
    main.yml
  vars/
    main.yml
  tasks/
    main.yml
    install.yml
    configure.yml
    backup.yml
  handlers/
    main.yml
  templates/
    tuning.conf.j2
    pg_hba.conf.j2
  files/
    pg_backup.sh
  meta/
    main.yml
    argument_specs.yml
```

| Folder | Loaded automatically | What it is for |
|---|---|---|
| tasks/ | main.yml | The role's entry point; other files are pulled in with import_tasks |
| handlers/ | main.yml | Handlers the role's tasks can notify |
| defaults/ | main.yml | Default values with the lowest priority; meant to be overridden |
| vars/ | main.yml | Internal constants with high priority; not meant to be overridden |
| templates/ | Nothing, searched by name | Jinja2 files for the template module |
| files/ | Nothing, searched by name | Static files for copy, script and unarchive |
| meta/ | main.yml, argument_specs.yml | Dependencies, Galaxy info and input validation |
| library/, module_utils/, filter_plugins/ | Made available to the role | Custom modules and plugins shipped with the role |
| tests/, README.md | Not used by Ansible | Test playbooks and documentation for people |

Only `tasks/main.yml` is truly needed. Delete any folder you do not use; an empty `vars/` or `tests/` just adds noise.

---

## 3. tasks: One Entry Point, Small Files

A 540 line `tasks/main.yml` is hard to review and hard to debug. Keep `main.yml` short and let it pull in focused files from the same folder.

```yaml
- name: Install packages
  ansible.builtin.import_tasks: install.yml

- name: Configure PostgreSQL
  ansible.builtin.import_tasks: configure.yml

- name: Set up nightly backups
  ansible.builtin.import_tasks: backup.yml
```

*roles/postgres/tasks/main.yml. Paths are relative to the role's tasks folder.*

```yaml
- name: Render tuning settings
  ansible.builtin.template:
    src: tuning.conf.j2
    dest: "{{ postgres_conf_dir }}/conf.d/tuning.conf"
    owner: postgres
    group: postgres
    mode: "0644"
  notify: Restart postgresql

- name: Render client access rules
  ansible.builtin.template:
    src: pg_hba.conf.j2
    dest: "{{ postgres_conf_dir }}/pg_hba.conf"
    owner: postgres
    group: postgres
    mode: "0640"
  notify: Reload postgresql
```

*roles/postgres/tasks/configure.yml. On Ubuntu, postgresql.conf already reads every file in conf.d, so the role only owns a small drop in file.*

Use `import_tasks` when the file list is fixed, which is most of the time. Use `include_tasks` when the file name depends on a variable, for example `include_tasks: "{{ ansible_facts['os_family'] }}.yml"` to pick `Debian.yml` or `RedHat.yml`.

#### handlers: notified by name

```yaml
- name: Restart postgresql
  ansible.builtin.service:
    name: "{{ postgres_service }}"
    state: restarted

- name: Reload postgresql
  ansible.builtin.service:
    name: "{{ postgres_service }}"
    state: reloaded
```

*roles/postgres/handlers/main.yml. max_connections needs a restart; pg_hba.conf changes only need a reload.*

---

## 4. defaults versus vars: The Folder That Caused the Outage

Both folders hold variables, and both have a `main.yml` that Ansible loads automatically. The difference is priority. Ansible has more than twenty levels of variable precedence, and these two sit at very different places.

![Variable precedence for the role, from lowest to highest, in two rows. Top row: role defaults in defaults/main.yml, the lowest, shown in yellow. Then inventory group_vars such as group_vars/db.yml. Then play vars in the playbook. Bottom row: role vars in vars/main.yml, which beat all of the above, shown in yellow. Last, extra vars passed with -e on the command line, the highest, shown in black.](../images/ansible-role-structure/1796032276571-978368238.png)

*A value in vars/main.yml beats your inventory and your play. Only a few things, like -e, can beat it.*

```yaml
postgres_listen_addresses: localhost
postgres_max_connections: 100
postgres_shared_buffers: 128MB
postgres_allowed_networks: []
postgres_backup_dir: /var/backups/postgres
postgres_backup_hour: "2"
```

*roles/postgres/defaults/main.yml. Everything a user of the role may want to change.*

```yaml
postgres_version: 16
postgres_packages:
  - postgresql-16
  - postgresql-client-16
postgres_conf_dir: "/etc/postgresql/{{ postgres_version }}/main"
postgres_service: postgresql
```

*roles/postgres/vars/main.yml. Facts about how the role works, not choices for the user.*

```yaml
postgres_listen_addresses: "*"
postgres_max_connections: 300
postgres_shared_buffers: 4GB
postgres_allowed_networks:
  - 10.50.1.0/24
```

*group_vars/db.yml. Now that max_connections lives in defaults, this value of 300 wins.*

A simple test decides the folder. If a reasonable person using your role might ever want a different value, it goes in `defaults/`. If changing it would break the role, like the package names that match PostgreSQL 16, it goes in `vars/`.

> **Note**
> 
> The playbook ran green for three weeks because nothing failed. Ansible rendered the file with 100 every time, exactly as the higher priority variable said. A wrong folder never causes an error, only a wrong value.

---

## 5. templates and files: Found Without a Path

Inside a role, `template: src: tuning.conf.j2` looks in the role's `templates/` folder, and `copy: src: pg_backup.sh` looks in `files/`. No `../` paths and no full paths, so the role works wherever it is installed.

```plaintext
# {{ ansible_managed }}
listen_addresses = '{{ postgres_listen_addresses }}'
max_connections = {{ postgres_max_connections }}
shared_buffers = {{ postgres_shared_buffers }}
```

*roles/postgres/templates/tuning.conf.j2. Anything with {{ }} belongs in templates/.*

```bash
#!/usr/bin/env bash
set -euo pipefail

backup_dir="${1:-/var/backups/postgres}"
stamp="$(date +%Y%m%d-%H%M)"

pg_dumpall | gzip > "${backup_dir}/all-${stamp}.sql.gz"
find "${backup_dir}" -name 'all-*.sql.gz' -mtime +7 -delete
```

*roles/postgres/files/pg_backup.sh. A static file is copied byte for byte, so it belongs in files/.*

The contractor's role kept a Jinja2 file in `files/` and copied it with the `copy` module. The server received a config file full of literal `{{ postgres_max_connections }}` text, and someone had "fixed" it by hand on two servers. Templates go in `templates/` and are rendered; files go in `files/` and are copied as they are.

---

## 6. meta: Dependencies and Argument Specs

```yaml
galaxy_info:
  author: platform-team
  description: Installs and tunes PostgreSQL 16 on Ubuntu
  license: MIT
  min_ansible_version: "2.15"
  platforms:
    - name: Ubuntu
      versions:
        - noble
dependencies: []
```

*roles/postgres/meta/main.yml. dependencies lists roles that must run before this one.*

`meta/argument_specs.yml` lets the role check its own inputs before it does anything. Ansible adds a validation task at the start of the role automatically.

```yaml
argument_specs:
  main:
    short_description: Install and tune PostgreSQL
    options:
      postgres_max_connections:
        type: int
        description: Maximum client connections.
        default: 100
      postgres_listen_addresses:
        type: str
        description: Addresses PostgreSQL listens on.
        default: localhost
      postgres_allowed_networks:
        type: list
        elements: str
        description: CIDR ranges allowed to connect with a password.
        default: []
```

*roles/postgres/meta/argument_specs.yml. The key main matches tasks/main.yml.*

With ansible-core 2.21, passing a bad value such as `-e postgres_max_connections=lots` stops the role at its first task. The output below is trimmed:

```plaintext
TASK [postgres : Validating arguments against arg spec 'main' - Install and tune PostgreSQL] ***
fatal: [ledger-db-01]: FAILED! => {"argument_errors": ["argument 'postgres_max_connections' is of type str and we were unable to convert to int: \"'lots'\" cannot be converted to an int"], "changed": false, "msg": "Validation of arguments failed: ..."}

PLAY RECAP *********************************************************************
ledger-db-01               : ok=0    changed=0    unreachable=0    failed=1    skipped=0    rescued=0    ignored=0
```

---

## 7. How Ansible Walks Through a Role

![How a role runs, in two rows. Top row: meta/main.yml, where dependencies run first, then a yellow argument_specs step where inputs are checked, then tasks/main.yml, which imports smaller files. Bottom row: templates and files, found by relative name, then a yellow handlers/main.yml step that runs at the flush, then a black node, host configured and the role finished.](../images/ansible-role-structure/1796032277258-970997095.png)

*The folders are read in a predictable order every time the role is applied.*

```bash
ansible-playbook -i inventory.ini db.yml --list-tasks
```

```plaintext
playbook: db.yml

  play #1 (db): Set up ledger database	TAGS: []
    tasks:
      postgres : Validating arguments against arg spec 'main' - Install and tune PostgreSQL	TAGS: [always]
      postgres : Install PostgreSQL packages	TAGS: []
      postgres : Start and enable PostgreSQL	TAGS: []
      postgres : Render tuning settings	TAGS: []
      postgres : Render client access rules	TAGS: []
      postgres : Create backup directory	TAGS: []
      postgres : Install backup script	TAGS: []
      postgres : Schedule nightly backup	TAGS: []
```

The validation task is tagged `always`, so it runs even when you limit a run with `--tags`. The tasks from `install.yml`, `configure.yml` and `backup.yml` appear in import order, which is why splitting files costs nothing in readability of the run.

---

## 8. Aadhya's Role, Rebuilt

1. **Find the cause:** `grep -rn max_connections roles/postgres` showed the value in `vars/main.yml`.
2. **Sort the variables:** user choices moved to `defaults/main.yml`; version, package names and paths stayed in `vars/main.yml`.
3. **Split the tasks:** the 540 line file became `install.yml`, `configure.yml` and `backup.yml`, imported from a 9 line `main.yml`.
4. **Move the files:** Jinja2 files went to `templates/`, the static backup script stayed in `files/`.
5. **Add real handlers:** restart for `max_connections`, reload for `pg_hba.conf`.
6. **Guard the inputs:** `meta/argument_specs.yml` now rejects a non integer connection limit.

A dry run with `--check --diff` showed one line changing in `tuning.conf`, from 100 to 300. After the real run and a planned restart at 1 AM, `SHOW max_connections;` returned 300. The next EMI day peaked at 214 connections with no errors.

> 💡 **What changed**
> 
> No task logic changed at all. Aadhya moved files into the folders whose names match their purpose, and the role finally behaved the way everyone assumed it already did.

---

## 9. Myths and Reality

**✅ Pros**

- Reality: only tasks/main.yml is required; remove folders you do not use.
- Reality: defaults are for user choices and vars are for internal constants.
- Reality: a wrong folder rarely errors; it silently gives the wrong priority or behaviour.
- Reality: argument_specs catches bad inputs before any task touches the server.

**❌ Cons**

- Myth: a proper role must keep every folder that role init creates.
- Myth: defaults and vars are two names for the same thing.
- Myth: if the playbook runs green, the structure must be fine.
- Myth: input checks need a long list of assert tasks.

---

## 10. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Putting tunable settings in vars/main.yml | group_vars and play vars are silently ignored | Put anything users may change in defaults/main.yml |
| Keeping .j2 files in files/ and using copy | Servers get literal {{ }} text | Templates in templates/ with the template module |
| One huge tasks/main.yml | Reviews are slow and failures are hard to locate | Split into files and import_tasks them |
| Writing ../templates/x.j2 style paths | The role breaks when installed elsewhere | Use bare names; the role folders are searched |
| Restart handlers written as normal tasks | The service restarts on every run | Put them in handlers/main.yml and notify them |

---

## 11. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Name the standard folders of a role. | tasks, handlers, defaults, vars, templates, files, meta, plus optional library and tests |
| defaults/main.yml vs vars/main.yml? | Lowest priority versus high priority; user choices versus internal constants |
| Why does my group_vars value not apply? | A role var, include_vars, set_fact or -e is overriding it; check vars/main.yml first |
| templates/ vs files/? | Rendered with Jinja2 versus copied as is; both found by bare name |
| What is meta/argument_specs.yml? | Typed input definitions; an automatic validation task runs first, tagged always |

#### A weak answer and a strong one

> A role has folders like tasks, vars and templates where you put the different parts of your code.

> Ansible loads tasks/main.yml, handlers/main.yml, defaults/main.yml, vars/main.yml and meta/main.yml automatically, and searches templates/ and files/ by bare name. The key trap is precedence: defaults are the lowest, so users override them, while vars/main.yml beats inventory and play vars. I once traced a max_connections value that ignored group_vars to exactly that, moved it to defaults and added an argument spec so bad values fail early.

The strong answer names the folders, explains the precedence trap and shows a real debugging story.

---

## 12. Try This Today and Key Takeaways

This exercise runs on your laptop in about 30 minutes, free, with no servers.

- **Create:** `ansible-galaxy role init --init-path roles postgres`, then delete `tests/` and any folder you will not use.
- **Fill:** add the defaults, vars, split task files, handlers and both templates from this lesson.
- **Prove precedence:** set `postgres_max_connections: 300` in `group_vars/db.yml`, then also add it to `vars/main.yml` with 100. Add a debug task that prints it and see which wins.
- **Validate:** add `meta/argument_specs.yml` and run with `-e postgres_max_connections=lots` against `localhost` in `--check` mode to watch the validation fail.
- **Inspect:** run `--list-tasks` and confirm the validation task comes first.

#### Key Takeaways

- Role folder names are fixed, and each one has a specific job that Ansible applies automatically.
- defaults/main.yml has the lowest priority and holds user choices; vars/main.yml has high priority and holds constants.
- Keep tasks/main.yml short and import focused task files from the same folder.
- Jinja2 files go in templates/, static files in files/, and both are found by bare name.
- meta holds dependencies and argument_specs.yml, which validates inputs before any task runs.
- Next up is **Defaults**, which looks closely at designing role defaults that are safe, documented and easy to override.
