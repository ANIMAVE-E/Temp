# Naming Conventions

*Ansible › Best Practices*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-naming-conventions

Aarav was an SRE at an online grocery company in Noida. Two weeks before a big festive sale, the team ran a load test on 40 checkout servers. Halfway through, the Grafana dashboards went blank. Prometheus could not scrape a single server, and nobody could see CPU or latency while 18,000 test users hammered the site.

It took Aarav and a teammate 3 hours to find the cause. A developer had added `listen_port: 8443` to `group_vars/all.yml` for the checkout app. The node_exporter role also used a variable called `listen_port`, with a default of 9100. Inventory values beat role defaults, so node_exporter tried to start on 8443, found the port taken and quit on every server. Searching the repo for `listen_port` returned 57 matches across 11 roles. Task names like `copy` and `config` in the run logs did not help either.

No code was wrong in the usual sense. The names were. This topic covers the naming rules that keep a large Ansible codebase searchable and free of silent clashes, and how Aarav's team made those rules automatic.

![Map of this topic. A black header node, Naming Conventions, points to six parts. Variable names, prefix and snake case, in yellow. Roles, files and groups, lowercase and underscores. Tasks, plays and handlers, logs that read clearly. Enforce with ansible-lint, CI blocks bad names, in yellow. Aarav's cleanup, 3 hours down to 1 minute. Interview questions, what they really ask, in grey.](../images/ansible-naming-conventions/1796032547566-621581877.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Naming Conventions Cover

> 💡 **In one line**
> 
> Ansible naming conventions are team rules for naming variables, roles, files, inventory groups, plays, tasks, handlers and tags, so every name says who owns it and what it does, and no two parts of the code can quietly overwrite each other.

Ansible itself accepts almost any name. Most rules here come from three places: what Ansible can actually parse safely, what the official `ansible-lint` tool checks, and what large teams learned the hard way. The good news is that once the rules are agreed, a linter can enforce nearly all of them.

> A name should answer two questions without opening another file: who owns this, and what does it do?

---

## 2. Variable Names: Prefix, Snake Case, No Reserved Words

Variables cause the worst naming bugs because Ansible merges them from many places into one namespace per host. Three rules prevent almost all of the trouble.

- **Prefix role variables with the role name:** `checkout_listen_port`, not `listen_port`. Anyone reading the inventory knows which role uses it, and two roles can never collide.
- **Use lowercase snake case:** letters, digits and underscores only, starting with a letter or underscore. `appPort` and `app-port` are out. A dash is not even valid in a Jinja variable name.
- **Avoid reserved names:** words like `port`, `name`, `environment` and `hosts` are playbook keywords. Using them as variables gives confusing results.

![How an unprefixed name causes a clash. At the top, group_vars all.yml sets listen_port to 8443, in yellow. It flows to the checkout role, which wanted 8443, and to the node_exporter role, whose default of 9100 is overridden. Both lead to a port clash in grey, both trying to bind 8443. That leads to the fix, prefix every name, checkout_listen_port, in yellow, and finally each role owns its values with no silent overrides, in black.](../images/ansible-naming-conventions/1796032548269-415160572.png)

*One shared name in inventory silently overrode a different role's default.*

Here is the same clash reproduced with two tiny roles that both use a plain variable name, run with ansible-core 2.21. Each role has its own default, but one inventory value overrides both.

```plaintext
TASK [app : Show app port] *****************************************************
    "msg": "app sees port 8443"
TASK [metrics : Show metrics port] *********************************************
    "msg": "metrics sees port 8443"
```

After Aarav's fix, the inventory reads clearly and nothing can overlap.

```yaml
checkout_listen_port: 8443
node_exporter_listen_port: 9100
```

*inventories/production/group_vars/checkout_web.yml*

```yaml
---
checkout_listen_port: 8443
checkout_server_name: checkout.example.in
checkout_tls_enabled: true
checkout_upstream_hosts: []
```

*roles/checkout/defaults/main.yml. Prefix, snake case, booleans as true or false, and lists named in the plural.*

---

## 3. Roles, Files and Inventory Groups

Role names follow the same pattern as variables: lowercase letters, digits and underscores, starting with a letter. `ansible-lint` checks this with its `role-name` rule, and collections only accept such names. So `node_exporter` is right and `Web-Server` or `nginx.role` is not.

Inventory group names should also use underscores. Ansible still accepts a dash, but it warns on every run, and a dashed group name cannot be used in a Jinja expression like `groups.order-api`.

```bash
ansible-inventory -i inventories/production/hosts.ini --graph
```

```plaintext
[WARNING]: Invalid characters were found in group names but not replaced, use -vvvv to see details
@all:
  |--@ungrouped:
  |--@order-api:
  |  |--ord-api-01
```

Renaming the group to `order_api` removes the warning. For files, pick one extension and stick to it; most teams use `.yml`. Name playbooks after what they do or which tier they target, such as `checkout.yml` or `rotate_certs.yml`, never `deploy_new2.yml`. Templates keep the target file name plus `.j2`, for example `checkout.conf.j2`.

---

## 4. Tasks, Plays, Handlers, Registers and Tags

Task names are what you read in the run output at 2 AM, so they deserve a little care.

- **Name every play and task:** start with a capital letter and describe the action and object: `Install nginx package`, not `nginx`.
- **Templates only at the end:** `Render checkout site config for {{ checkout_server_name }}`. Ansible lint flags names that put Jinja in the middle.
- **Handlers are verbs plus service:** `Reload nginx`, `Restart node_exporter`. The `notify` text must match exactly, including case.
- **Registered results:** prefix them too and end with `_result`: `checkout_nginx_config_result`.
- **Tags:** short lowercase words from an agreed list, like `packages`, `config` and the role name.

```yaml
---
- name: Install nginx package
  ansible.builtin.package:
    name: nginx
    state: present
  tags:
    - checkout
    - packages

- name: Render checkout site config for {{ checkout_server_name }}
  ansible.builtin.template:
    src: checkout.conf.j2
    dest: /etc/nginx/conf.d/checkout.conf
    owner: root
    group: root
    mode: "0644"
  register: checkout_nginx_config_result
  notify: Reload nginx
  tags:
    - checkout
    - config
```

*roles/checkout/tasks/main.yml with clear names, a prefixed register and agreed tags.*

```bash
ansible-playbook -i inventories/production checkout.yml --list-tasks
```

```plaintext
playbook: checkout.yml

  play #1 (checkout_web): Configure checkout web servers	TAGS: []
    tasks:
      checkout : Install nginx package	TAGS: [checkout, packages]
      checkout : Render checkout site config for {{ checkout_server_name }}	TAGS: [checkout, config]
```

This is real output from ansible-core 2.21. The listing reads like a plain English summary of the playbook, and the role name before each colon tells you where the task lives.

---

## 5. Enforce It With ansible-lint

Rules that live only in a wiki drift within a month. Aarav's team put them into `ansible-lint`, which checks names along with many other things.

```yaml
---
profile: production
exclude_paths:
  - collections/
  - .github/
```

*.ansible-lint at the repo root. The production profile turns on the naming rules and more.*

On a repo full of the old habits, `ansible-lint` reports each naming problem with the rule, file and line. This trimmed output is from ansible-lint 26.11; rule text can vary slightly between releases.

```plaintext
name[play]: All plays should be named.
bad.yml:1:3
name[missing]: All tasks should be named.
bad.yml:3 Task/Handler: debug msg=deploying
name[casing]: All names should start with an uppercase letter.
bad.yml:5:13 Task/Handler: copy config
var-naming[pattern]: Variables names should match ^[a-z_][a-z0-9_]*$ regex. (appPort)
bad.yml:11:5
var-naming[no-role-prefix]: Variables names from within roles should use app_ as a prefix. (vars: listen_port)
roles/app/defaults/main.yml:2:1
var-naming[no-reserved]: Variables names must not be Ansible reserved names. (port) (vars: port)
role-name: Role name Web-Server does not match ``^[a-z][a-z0-9_]*$`` pattern.
roles/Web-Server:1
name[template]: Jinja templates should only be at the end of 'name'
```

Then a small CI job runs the same check on every pull request.

```yaml
name: ansible-lint
on:
  pull_request:
    branches:
      - main
jobs:
  lint:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v5
      - uses: actions/setup-python@v6
        with:
          python-version: "3.12"
      - name: Install Ansible tools
        run: pip install ansible-core ansible-lint
      - name: Run ansible-lint
        run: ansible-lint
```

*.github/workflows/ansible-lint.yml*

![Flow of naming checks in CI, in two rows. First row: an engineer pushes a pull request, then CI runs ansible-lint with the production profile, in yellow, then the naming rules name, var-naming and role-name are checked. Second row: a violation is found with the file and line shown, then the engineer renames and pushes again, then a clean merge where names stay consistent, in black.](../images/ansible-naming-conventions/1796032548918-921966683.png)

*Naming rules enforced by a machine never drift.*

> 💡 **Why automate it**
> 
> Reviewers get tired and argue about style. A linter applies the same rule to every pull request in seconds, so code review can focus on what the change actually does.

---

## 6. Naming Cheat Sheet

| Thing | Convention | Good example | Avoid |
|---|---|---|---|
| Role variable | role prefix, snake case | checkout_listen_port | listen_port, appPort |
| Role name | lowercase, underscores | node_exporter | Web-Server |
| Inventory group | lowercase, underscores | order_api | order-api |
| Play and task | capital first letter, action plus object | Install nginx package | nginx, copy config |
| Handler | verb plus service | Reload nginx | handler1 |
| Registered result | prefix plus _result | checkout_nginx_config_result | out, Result |
| Playbook file | purpose or tier, .yml | rotate_certs.yml | deploy_new2.yaml |
| Tag | short lowercase, agreed list | config | Config_Stuff |

---

## 7. Aarav's Cleanup

1. **Agree the rules:** a one page naming section in the repo README, based on the cheat sheet above.
2. **Measure the damage:** ran `ansible-lint` once on the whole repo and got 412 naming violations across 11 roles.
3. **Rename role variables first:** one role per pull request, updating `defaults`, templates and every inventory file together, then checking `ansible-inventory --host` output before and after.
4. **Fix task and handler names:** mostly mechanical, done in two afternoons.
5. **Rename groups:** `order-api` became `order_api`, with matching `group_vars` file names.
6. **Turn on CI:** the lint job became a required check, so new violations cannot merge.

Before the festive sale, the team ran the load test again on all 40 servers. Dashboards stayed live the whole time. A week later a new joiner needed the checkout port and found it by searching `checkout_listen_port`: one default, one inventory value, found in under a minute. The 3 hour hunt never happened again.

---

## 8. Common Myths

**✅ Pros**

- Reality: names are the main way people search and read Ansible code, so they matter as much as logic.
- Reality: prefixes prevent real outages caused by one value silently overriding another.
- Reality: ansible-lint can enforce most naming rules automatically in CI.
- Reality: clear task names turn run output into useful logs during an incident.

**❌ Cons**

- Myth: naming is cosmetic and only matters to perfectionists.
- Myth: short names like port and user are cleaner and safer.
- Myth: naming rules can only be enforced by strict code reviewers.
- Myth: task names are optional because Ansible prints the module name anyway.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Plain names like listen_port in roles | An inventory value overrides two roles at once | Prefix with the role: checkout_listen_port |
| Using reserved words like port or name | Clashes with playbook keywords and confuses readers | Pick a prefixed, specific name |
| Dashes in groups and roles | Warnings, broken Jinja lookups, rejected role names | Use underscores everywhere |
| Tasks without names | Logs show only module calls like copy | Name every task with action plus object |
| Renaming a variable in only one place | Old values in inventory are silently ignored | Rename defaults, templates and inventory together |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you name variables in roles? | Role prefix, snake case, no reserved names, booleans as true or false |
| Why prefix role variables? | Shared namespace per host, inventory overrides can hit several roles |
| Can a group name contain a dash? | Accepted with a warning, but breaks Jinja access; use underscores |
| How do you enforce naming in a team? | ansible-lint with a profile, a .ansible-lint file, required CI check |
| What makes a good task name? | Capital first letter, action plus object, Jinja only at the end |

#### A weak answer and a strong one

> I try to give variables meaningful names and keep them consistent.

> Every role variable starts with the role name in snake case, like checkout_listen_port, because Ansible merges variables per host and an unprefixed inventory value can override several roles at once. Groups and roles use underscores, tasks start with a capital and say what they do, and registered results end in _result. We enforce it with ansible-lint on the production profile as a required CI check. That stopped a port clash that once took our team 3 hours to debug.

The strong answer gives the rule, the reason behind it, how it is enforced and a real incident it prevented.

---

## 11. Try This Today

Everything here runs on your laptop for free.

- **Install:** `python3 -m pip install ansible-core ansible-lint` inside a virtual environment.
- **Break the rules:** write a playbook with an unnamed task, a lowercase task name, a variable called `appPort` and a role folder called `Web-Server`.
- **Lint:** run `ansible-lint` and match each message to a row of the cheat sheet.
- **Reproduce the clash:** make two roles that both default `listen_port`, set it once in `group_vars/all.yml`, and print it from both with `ansible.builtin.debug` against `localhost`.
- **Fix it:** prefix the variables, rerun and confirm each role keeps its own value.

---

## 12. Key Takeaways

- Prefix every role variable with the role name and use lowercase snake case.
- Avoid reserved names like port, name and environment as variables.
- Use underscores in role and group names; dashes cause warnings and broken lookups.
- Name every play and task with a capital letter, an action and an object.
- Enforce naming with ansible-lint as a required CI check, not with memory.
- Next up is **Variable Organization**, which shows where each kind of variable should live so values are easy to find and override.
