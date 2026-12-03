# What is a Role?

*Ansible › Roles*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-what-is-a-role

Advik was the DevOps engineer at an edtech company in Noida with three products: a quiz app, a live classes platform and an admin portal for teachers. Each product had its own Ansible playbook, and each playbook had grown its own copy of the nginx setup. The three files together were about 1,900 lines, and roughly 360 of those lines did the same job in three slightly different ways.

Then a security audit arrived. All 26 web servers needed a request body limit and the default nginx site removed. Advik made the change in the quiz and live classes playbooks, ran them, and closed the ticket. The admin portal playbook was in a different repository, so it was missed. Two weeks later the auditor flagged six servers, and Advik spent two days finding and fixing every copy. The problem was not nginx. The problem was that the same automation existed three times. Ansible has a standard answer for that, and it is called a role.

![Map of this topic. A black header node says What is a Role? and points to six parts. A reusable package of tasks, vars and templates. Why playbooks outgrow themselves, copy paste drift. Your first role with ansible-galaxy role init. Using a role through roles, import and include. Where roles come from, roles_path and Galaxy. And interview questions, what they really ask.](../images/ansible-what-is-a-role/1796032097830-205846705.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Role Is

> 💡 **In one line**
> 
> A role is a folder with a fixed layout that packages the tasks, handlers, templates, files and default variables for one job, like setting up nginx, so any playbook can apply that job to any hosts just by naming the role.

You already know every piece that goes inside a role. Tasks, handlers, templates and variables are the same things you have written in playbooks. A role only changes *where* they live. Instead of sitting inside one long playbook, they sit in named folders such as `tasks/` and `handlers/`, and Ansible loads them automatically by convention.

A role cannot run on its own. It has no `hosts` line. A playbook decides *which* servers to configure, and the role decides *how*. That split is the whole idea: one role, used by many playbooks, each passing its own values.

> A playbook says where and when. A role says how.

---

## 2. Why Playbooks Outgrow Themselves

| Without roles | With roles |
|---|---|
| The same nginx tasks copied into three playbooks | One nginx role used by all three |
| A fix must be made in every copy, and one gets missed | A fix is made once and every playbook gets it |
| A 700 line playbook nobody wants to review | A 15 line playbook that lists roles and values |
| New products start by copying an old playbook | New products start by listing existing roles |
| Hard to test one piece on its own | Each role can be tested alone with Molecule or a small test play |

Roles are also how the wider Ansible community shares work. Ansible Galaxy hosts thousands of community roles, and collections bundle roles together with modules and plugins. Learning roles is the step from writing scripts to building a reusable automation library.

---

## 3. Creating Your First Role

Ansible ships a command that creates the standard layout for you. Run it from your project folder.

```bash
ansible-galaxy role init --init-path roles nginx
find roles -print | sort
```

*--init-path sets the parent folder. The last argument is the role name.*

With ansible-core 2.21 the output looks like this:

```plaintext
- Role nginx was created successfully
roles
roles/nginx
roles/nginx/README.md
roles/nginx/defaults
roles/nginx/defaults/main.yml
roles/nginx/files
roles/nginx/handlers
roles/nginx/handlers/main.yml
roles/nginx/meta
roles/nginx/meta/main.yml
roles/nginx/tasks
roles/nginx/tasks/main.yml
roles/nginx/templates
roles/nginx/tests
roles/nginx/tests/inventory
roles/nginx/tests/test.yml
roles/nginx/vars
roles/nginx/vars/main.yml
```

You do not need every folder. A role with only `tasks/main.yml` is a valid role. The next topic, Role Structure, walks through each folder in detail. For now, four matter most:

- **tasks/main.yml:** the entry point. Ansible runs this file when the role is applied.
- **handlers/main.yml:** handlers that the role's tasks can notify.
- **templates/:** Jinja2 files. Inside a role, `src: site.conf.j2` finds them here without a path.
- **defaults/main.yml:** default values for the role's variables, with the lowest priority so any playbook can override them.

---

## 4. Filling the Role

Advik moved the nginx tasks out of the quiz playbook into the role. The tasks are exactly what they were before, just in a new home.

```yaml
- name: Install nginx
  ansible.builtin.apt:
    name: nginx
    state: present
    update_cache: true
    cache_valid_time: 3600

- name: Render site config
  ansible.builtin.template:
    src: site.conf.j2
    dest: /etc/nginx/sites-available/app.conf
    owner: root
    group: root
    mode: "0644"
  notify: Reload nginx

- name: Enable site
  ansible.builtin.file:
    src: /etc/nginx/sites-available/app.conf
    dest: /etc/nginx/sites-enabled/app.conf
    state: link
  notify: Reload nginx

- name: Remove default site
  ansible.builtin.file:
    path: /etc/nginx/sites-enabled/default
    state: absent
  notify: Reload nginx

- name: Start and enable nginx
  ansible.builtin.service:
    name: nginx
    state: started
    enabled: true
```

*roles/nginx/tasks/main.yml. No hosts, no become, no play header. Just a list of tasks.*

```yaml
nginx_listen_port: 80
nginx_server_name: _
nginx_app_port: 3000
nginx_client_max_body_size: 10m
```

*roles/nginx/defaults/main.yml. Every variable the role uses gets a sensible default, prefixed with the role name.*

```yaml
- name: Reload nginx
  ansible.builtin.service:
    name: nginx
    state: reloaded
```

*roles/nginx/handlers/main.yml.*

```plaintext
# {{ ansible_managed }}
server {
    listen {{ nginx_listen_port }};
    server_name {{ nginx_server_name }};
    client_max_body_size {{ nginx_client_max_body_size }};

    location / {
        proxy_pass http://127.0.0.1:{{ nginx_app_port }};
        proxy_set_header Host $host;
    }
}
```

*roles/nginx/templates/site.conf.j2.*

> **Note**
> 
> Prefix every role variable with the role name, like `nginx_app_port` rather than `app_port`. Variables share one namespace across a play, and two roles that both use `port` will quietly overwrite each other.

---

## 5. Using a Role in a Playbook

The nginx part of the quiz playbook, about 120 lines, shrank to this:

```yaml
- name: Set up quiz web servers
  hosts: web
  become: true
  roles:
    - role: nginx
      vars:
        nginx_server_name: quiz.example.in
        nginx_app_port: 4000
```

*quiz.yml. The play picks the hosts and the values; the role does the work.*

```bash
ansible-playbook -i inventory.ini quiz.yml --list-tasks
```

```plaintext
playbook: quiz.yml

  play #1 (web): Set up quiz web servers	TAGS: []
    tasks:
      nginx : Install nginx	TAGS: []
      nginx : Render site config	TAGS: []
      nginx : Enable site	TAGS: []
      nginx : Remove default site	TAGS: []
      nginx : Start and enable nginx	TAGS: []
```

Every task name is prefixed with `nginx :`, so in a real run you always know which role a task came from. On two Ubuntu 24.04 servers a first real run ends like this; your host names will differ.

```plaintext
TASK [nginx : Start and enable nginx] ******************************************
ok: [quiz-web-01]
ok: [quiz-web-02]

RUNNING HANDLER [nginx : Reload nginx] *****************************************
changed: [quiz-web-01]
changed: [quiz-web-02]

PLAY RECAP *********************************************************************
quiz-web-01                : ok=7    changed=5    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
quiz-web-02                : ok=7    changed=5    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
```

![How one role serves many playbooks. Top row: three white playbook nodes, quiz.yml with server name quiz, live.yml with server name live, and admin.yml with server name admin. All three point down to one yellow node, the nginx role, written and tested once. The role points to a black node, 26 web servers, the same setup with their own values.](../images/ansible-what-is-a-role/1796032098546-414596260.png)

*Three playbooks, one role. A fix in the role reaches every server the next time each playbook runs.*

---

## 6. Three Ways to Call a Role

The `roles:` keyword is the classic way, but you can also call a role from inside `tasks`.

```yaml
- name: Set up live class servers
  hosts: web
  become: true
  tasks:
    - name: Apply the shared nginx role
      ansible.builtin.import_role:
        name: nginx
      vars:
        nginx_server_name: live.example.in

    - name: Add the monitoring role only on production
      ansible.builtin.include_role:
        name: node_exporter
      when: env_name == "prod"
```

*live.yml. import_role is static; include_role is dynamic.*

| Way | When it is processed | Good for | Watch out for |
|---|---|---|---|
| roles: keyword | Static, when the playbook is parsed | Simple plays that apply a few roles | Runs before the play's tasks section |
| import_role | Static, when the playbook is parsed | Placing a role at an exact point among tasks | A when on it is copied to every task inside |
| include_role | Dynamic, when the task is reached | Conditional roles and roles inside loops | A missing role fails only at run time |

You can see the difference with `--syntax-check`. If the `node_exporter` role does not exist, the play above still passes the syntax check, because `include_role` is only resolved at run time. Change it to `import_role` and the syntax check fails straight away.

#### Where roles run in a play

![Order of sections in one play, in two rows. Top row: pre_tasks run first, then a grey handlers flush where queued handlers run, then a yellow roles node where each role's tasks run. Bottom row: tasks, the play's own tasks, then another grey handlers flush, then a black post_tasks node followed by a final flush.](../images/ansible-what-is-a-role/1796032099306-56091823.png)

*Roles listed under roles: always run before the play's own tasks, whatever order you write the keys in.*

---

## 7. Where Ansible Looks for Roles

When a play says `role: nginx`, Ansible searches in this order and uses the first match:

1. A `roles/` folder next to the playbook.
2. The folders in `roles_path`, which defaults to `~/.ansible/roles`, `/usr/share/ansible/roles` and `/etc/ansible/roles`.
3. The folder of the playbook itself.

```plaintext
[defaults]
roles_path = ./roles:~/.ansible/roles
```

*ansible.cfg. Teams often pin roles_path so every engineer and CI runner finds the same roles.*

Shared roles can be installed from Ansible Galaxy or a Git repository with a `requirements.yml` file. Roles that ship inside a collection are called by their full name, for example `my_namespace.my_collection.nginx`.

```bash
ansible-galaxy role install -r requirements.yml -p roles/
ansible-galaxy role list -p roles/
```

*Install pinned shared roles into the project, then list what is there.*

---

## 8. Advik's Audit Fix, Done Properly

1. **Create the role:** `ansible-galaxy role init --init-path roles nginx` in a new shared repository.
2. **Move the tasks:** copy the best of the three nginx sections into `tasks/main.yml`, and the template into `templates/`.
3. **Pull out the differences:** server name, app port and body limit become variables with defaults.
4. **Shrink each playbook:** quiz, live and admin each list the role with their own values.
5. **Apply the audit change once:** set `client_max_body_size` in the template and remove the default site in one task.
6. **Roll out:** run each playbook with `--check --diff`, then for real. All 26 servers now match.

The three playbooks lost about 360 duplicated lines between them, the nginx part of each was now eight lines, and the role itself was about 60 lines in one place. The next audit request, a header change, took Advik 20 minutes, including review.

> 💡 **What changed**
> 
> Advik did not write cleverer tasks. The same tasks moved into one place with a name. Once the nginx logic had exactly one home, there was no copy left to forget.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: a role with only tasks/main.yml is perfectly valid; add folders when you need them.
- Reality: small teams gain the most, because nobody has time to fix the same bug three times.
- Reality: a role never has hosts; the playbook chooses the servers.
- Reality: roles and collections work together; collections often ship roles inside them.

**❌ Cons**

- Myth: a role must contain every folder that role init creates.
- Myth: roles are only worth it for large enterprises.
- Myth: you can run a role directly like a playbook.
- Myth: collections have replaced roles.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Generic variable names like port | Two roles overwrite each other's values | Prefix variables with the role name |
| Hard coding values in role tasks | The role only works for one product | Put them in defaults/main.yml |
| One giant role called common | It becomes the old long playbook again | One role per job: nginx, users, node_exporter |
| Expecting roles: to run after tasks: | Order surprises during a rollout | Remember roles run first, or use import_role |
| Using include_role for everything | Typos in role names show up only in production runs | Prefer import_role or roles: unless you need dynamic behaviour |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is an Ansible role? | A fixed folder layout for one reusable job; no hosts; applied from a playbook |
| Why use roles instead of one playbook? | Reuse, one place to fix things, smaller playbooks, testing in isolation |
| roles: vs import_role vs include_role? | Static versus dynamic, where each runs, conditionals and loops |
| How does Ansible find a role? | roles/ next to the playbook, then roles_path, collection names |
| How do you pass values to a role? | Defaults inside the role, overridden by vars from the playbook or inventory |

#### A weak answer and a strong one

> A role is a way to organise Ansible code into folders so it looks cleaner.

> A role packages tasks, handlers, templates and defaults for one job in a standard layout, and a playbook applies it to hosts with its own values. Roles run before the play's tasks when listed under roles, while import_role is static and include_role is dynamic, which matters for conditionals and loops. At my last company three products had copied nginx tasks; we built one nginx role, and an audit change that once took two days became one commit that reached all 26 servers.

The strong answer covers what a role is, how it runs and a real problem it solved, which is exactly what interviewers probe next.

---

## 11. Try This Today

This takes about 30 minutes on your laptop. No servers needed for the first steps.

- **Install:** `pipx install ansible-core`, or use a Python virtual environment.
- **Create:** run `ansible-galaxy role init --init-path roles nginx` and look at every folder it made.
- **Fill:** add the four tasks, the handler, the defaults and the template from this lesson.
- **Use:** write `quiz.yml` and run `ansible-playbook -i inventory.ini quiz.yml --list-tasks`. Confirm each task shows the `nginx :` prefix.
- **Compare:** add an `include_role` for a role that does not exist, run `--syntax-check`, then switch it to `import_role` and run it again.
- **Go further:** launch a free tier Ubuntu instance on AWS and run the playbook for real.

---

## 12. Key Takeaways

- A role packages one job's tasks, handlers, templates and defaults in a fixed folder layout.
- A role has no hosts; a playbook picks the servers and passes values.
- ansible-galaxy role init creates the standard layout, but only tasks/main.yml is required.
- Roles under roles: run before the play's tasks; import_role is static and include_role is dynamic.
- Prefix role variables with the role name and give each one a default.
- Next up is **Role Structure**, which goes through every folder in a role and what Ansible does with each one.
