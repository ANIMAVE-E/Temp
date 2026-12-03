# template

*Ansible › Modules*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-template

Charvi ran infrastructure for a food delivery startup in Hyderabad. The API ran on Gunicorn across a mix of 2 vCPU and 8 vCPU servers, with two nginx load balancers in front. The configs were plain files in the Ansible repo: `gunicorn-small.conf.py`, `gunicorn-large.conf.py`, `nginx-lb1.conf`, `nginx-lb2.conf` and ten more copies for staging and the test setup. Each was pushed with the `copy` module. Fourteen files that were almost the same.

On the night of a big cricket final, orders jumped to three times the normal rate. Charvi added four new 8 vCPU servers at 7:15 PM. In the rush, two mistakes slipped in. The new servers got the small Gunicorn file, so they ran 5 workers instead of 17. And the new IPs went into `nginx-lb1.conf` but not `nginx-lb2.conf`, so half the traffic never reached them. p95 latency climbed to 2.4 seconds and about 6,000 orders were delayed by up to 20 minutes. After the match Charvi deleted all fourteen copies and replaced them with two templates.

![Map of this topic. At the top is a black header node, template, pointing to a dashed box with six parts. Jinja2 basics: values, loops and conditions, highlighted in yellow. How rendering works: control node, then host. A real template: gunicorn workers per CPU. Fleet aware configs using groups and hostvars, highlighted in yellow. Safety options: validate, backup and diff. And Charvi's match night, 14 copies with one wrong, in grey.](../images/ansible-template/1796031864183-166802592.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the template Module Actually Is

> 💡 **In one line**
> 
> `ansible.builtin.template` takes a Jinja2 file from your Ansible project, fills in variables and facts for each host on the control node, and writes the result to the host only when it differs from what is already there.

Think of it as `copy` with a fill in the blanks step. `copy` sends the same bytes to every host. `template` sends one source file through Jinja2 first, so `api01` with 8 vCPUs and `api05` with 2 vCPUs each get a config that is right for them.

It accepts the same ownership options as `file` and `copy`: `owner`, `group` and `mode`. On top of that it adds options that matter for config files, like `validate` and `backup`, which you will see below.

---

## 2. How Rendering Works

The most important fact about templates: **rendering happens on the control node**. The managed host never sees Jinja2 and does not need it installed. It only receives the finished file.

![How template works, in two rows. Top row, left to right: the template file gunicorn.conf.py.j2, then variables and facts such as the port and vCPU count, then a yellow node, Jinja2 renders on the control node. Bottom row, left to right: a yellow node, compare checksum with the host file, then write if different, running validate first, then a black node, changed or ok, with the handler firing on change only.](../images/ansible-template/1796031865526-774177342.png)

*The host only receives the rendered result, and only when it changed.*

- **Where src is found:** a relative `src` is looked up in a `templates/` folder next to the playbook, or in the role's `templates/` folder when used inside a role.
- **Naming:** files end in `.j2` by convention, for example `nginx.conf.j2`. Ansible does not require it, but every team expects it.
- **Idempotence:** the rendered text is compared with the file on the host. Same content means **ok**, so handlers do not fire.

---

## 3. The Jinja2 You Need

You do not need all of Jinja2 to be productive. These pieces cover most real templates.

| Syntax | What it does | Example |
|---|---|---|
| `{{ ... }}` | Prints a value | `{{ app_port }}` |
| `{% if %}` | Includes lines only when true | `{% if app_env == "production" %}` |
| `{% for %}` | Repeats lines for each item | `{% for host in groups['api'] %}` |
| `\| default(x)` | Fallback when a variable is undefined | `{{ gunicorn_timeout \| default(30) }}` |
| `\| join(', ')` | Turns a list into one string | `{{ dns_servers \| join(' ') }}` |
| `{# ... #}` | Template comment, never rendered | Notes for whoever edits the .j2 file |
| `{{ ansible_managed }}` | Prints a marker string, Ansible managed by default | First line of every template |

The template module trims the newline after a block tag by default (`trim_blocks`), so `{% for %}` lines do not leave blank lines behind. Keep block tags at the start of the line and the output stays neat.

---

## 4. A Real Template: Gunicorn Workers per CPU

Gunicorn's documentation suggests about `2 x CPUs + 1` workers as a starting point. Instead of two hard coded files, Charvi wrote one template that reads the CPU count from facts.

```python
# {{ ansible_managed }}
bind = "127.0.0.1:{{ app_port }}"
workers = {{ ansible_facts['processor_vcpus'] * 2 + 1 }}
timeout = {{ gunicorn_timeout | default(30) }}
accesslog = "/var/log/api/access.log"
{% if app_env == "production" %}
loglevel = "warning"
{% else %}
loglevel = "debug"
{% endif %}
```

*templates/gunicorn.conf.py.j2. The workers line is plain arithmetic on a gathered fact.*

```yaml
- name: Render gunicorn config
  ansible.builtin.template:
    src: gunicorn.conf.py.j2
    dest: /etc/api/gunicorn.conf.py
    owner: root
    group: api
    mode: "0644"
  notify: Restart api
```

*The handler restarts the API only when the rendered file actually changed.*

On an 8 vCPU host with `app_port: 8000` and `app_env: production`, the file that lands on the server is:

```plaintext
# Ansible managed
bind = "127.0.0.1:8000"
workers = 17
timeout = 30
accesslog = "/var/log/api/access.log"
loglevel = "warning"
```

The same task on a 2 vCPU host writes `workers = 5`. One source file, correct on both.

---

## 5. Fleet Aware Configs with groups and hostvars

The second mistake on match night was a missing IP in one load balancer. A template can build the upstream list from the inventory itself, so a new server is added the moment it joins the `api` group.

```plaintext
    upstream api_backend {
{% for host in groups['api'] %}
        server {{ hostvars[host]['ansible_facts']['default_ipv4']['address'] }}:{{ app_port }};
{% endfor %}
    }
```

*The upstream part of templates/nginx.conf.j2. groups['api'] lists hosts, hostvars reads each host's facts.*

With three API servers in the inventory, the rendered block on the load balancer looks like this:

```plaintext
    upstream api_backend {
        server 10.0.2.11:8000;
        server 10.0.2.12:8000;
        server 10.0.2.13:8000;
    }
```

![Fleet aware nginx config, top to bottom. Play 1 runs on the api hosts and gathers each IP as a fact. A yellow node: the loop in nginx.conf.j2, for host in groups api. A yellow node: upstream api_backend gets one server line per host. Then validate with nginx -t, so a bad file never lands. Finally a black node: the handler reloads nginx and new servers get traffic.](../images/ansible-template/1796031868324-355611886.png)

*Facts gathered from the API hosts feed the load balancer's config in the same run.*

> **Note**
> 
> hostvars only holds facts for hosts that were gathered in this run or are in a fact cache. That is why the playbook configures the `api` hosts first, so their IPs are known when the `lb` play renders nginx.conf.

---

## 6. Safety Options: validate, backup and diff

A bad nginx config pushed to both load balancers takes the whole site down. These options stop that.

```yaml
- name: Render nginx config with every API server
  ansible.builtin.template:
    src: nginx.conf.j2
    dest: /etc/nginx/nginx.conf
    owner: root
    group: root
    mode: "0644"
    backup: true
    validate: /usr/sbin/nginx -t -c %s
  notify: Reload nginx
```

- **validate:** runs a command on the rendered file before it replaces the real one. `%s` is the temporary file path. If `nginx -t` fails, the task fails and the old config stays in place. This works here because the includes inside nginx.conf use absolute paths.
- **backup:** keeps a timestamped copy of the old file next to it, handy for a quick manual rollback.
- **--check --diff:** shows exactly which lines would change without writing anything.

Running the play with `--check --diff -e gunicorn_timeout=60` against one API server prints a unified diff like this; your temporary path will differ:

```plaintext
TASK [Render gunicorn config] **************************************************
--- before: /etc/api/gunicorn.conf.py
+++ after: /home/charvi/.ansible/tmp/ansible-local-48213k2x/tmpq8n1zd/gunicorn.conf.py.j2
@@ -1,6 +1,6 @@
 # Ansible managed
 bind = "127.0.0.1:8000"
 workers = 17
-timeout = 30
+timeout = 60
 accesslog = "/var/log/api/access.log"
 loglevel = "warning"

changed: [api01]
```

---

## 7. Charvi's Setup, Replayed Properly

Two weeks later the team scaled up again before a festival sale. This time it was boring, which is the goal.

1. **Add hosts:** four new servers go into the `[api]` group in the inventory. Nothing else is edited.
2. **Dry run:** `ansible-playbook site.yml --check --diff` shows four new `server` lines on both load balancers and `workers = 17` on the new hosts.
3. **Apply:** the API play renders Gunicorn configs and restarts only the hosts whose file changed.
4. **Validate:** the load balancer play renders nginx.conf, `nginx -t` passes on the temp file, and the handler reloads nginx.
5. **Verify:** a second run reports `changed=0` everywhere.

```plaintext
PLAY RECAP *********************************************************************
api01                      : ok=2    changed=0    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
api09                      : ok=3    changed=2    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
lb01                       : ok=3    changed=2    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
lb02                       : ok=3    changed=2    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
```

The existing `api01` did not restart, the new `api09` got its config and a restart, and both load balancers changed together. Latency stayed under 300 ms through the sale.

> 💡 **What changed**
> 
> Fourteen hand kept copies became two templates whose values come from facts and the inventory. A new server cannot be forgotten in one file because there is no list to forget it in.

---

## 8. Common Myths

**✅ Pros**

- Reality: Jinja2 runs on the control node; the host just receives a file.
- Reality: template compares content and reports ok when nothing changed.
- Reality: a handful of tags, filters and facts covers most real configs.
- Reality: validate catches syntax errors before the file replaces the live one.

**❌ Cons**

- Myth: every managed host needs Jinja2 installed.
- Myth: template rewrites the file on every run, so handlers always fire.
- Myth: you must master all of Jinja2 before using templates.
- Myth: a broken template is only discovered when the service fails to start.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Keeping near duplicate files per host | One copy drifts and nobody notices | One template with variables and facts |
| Using hostvars facts that were never gathered | Render fails with an undefined variable | Gather facts on those hosts earlier in the run |
| No `default()` for optional values | Missing variable breaks the whole play | Add sensible defaults in the template or role defaults |
| Pushing nginx or sudoers without `validate` | One typo takes the service or sudo down | Validate with `nginx -t -c %s` or `visudo -cf %s` |
| Editing the rendered file on the server | The next run silently overwrites the fix | Change the .j2 file and keep the ansible_managed header |

---

## 10. Interview Questions on This Topic

Expect template questions in any Ansible round, usually followed by a live scenario.

| Question | What a strong answer includes |
|---|---|
| copy vs template? | copy sends fixed bytes, template renders Jinja2 per host first |
| Where does rendering happen? | On the control node; hosts need no Jinja2 |
| How do you avoid pushing a broken config? | validate with %s, --check --diff, backup for rollback |
| How do you build a list of backend IPs? | Loop over groups with hostvars facts, gathered earlier |
| Why use ansible_managed? | Warns people not to hand edit a file Ansible owns |

#### A weak answer and a strong one

> The template module is like copy but you can put variables in the file.

> template renders a Jinja2 file on the control node with each host's variables and facts, compares the result with the file on the host and writes only on a difference, so handlers fire only on real change. For nginx I loop over groups['api'] with hostvars to build the upstream, validate with nginx -t -c %s, and check with --diff first. That removed fourteen hand kept copies in our setup.

The strong answer covers where rendering happens, idempotence, safety and a real use, all in under a minute.

---

## 11. Try This Today

All you need is a free Ubuntu VM (Multipass, WSL or a free tier cloud instance) and Ansible on your laptop. Plan for 30 to 40 minutes.

- **Write a template:** create `templates/motd.j2` that prints `inventory_hostname`, `ansible_facts['processor_vcpus']` and `ansible_facts['memtotal_mb']`.
- **Render it:** push it to `/etc/motd` with the template module and log in again to see your banner.
- **Add logic:** add an `{% if %}` block that prints a warning line when memory is below 2048 MB.
- **Diff first:** change one line, then run with `--check --diff` and read the diff before applying.
- **Validate:** template a sudoers drop in to `/etc/sudoers.d/` with `validate: /usr/sbin/visudo -cf %s`, break it on purpose and watch the task refuse.

---

## 12. Key Takeaways

- `ansible.builtin.template` renders Jinja2 on the control node and writes the result only when it differs.
- Variables, facts, `groups` and `hostvars` let one template produce the right file for every host.
- `{{ }}` prints values, `{% %}` adds logic, and `default()` keeps optional values safe.
- `validate`, `backup` and `--check --diff` stop a broken config from reaching production.
- Never hand edit a templated file on the server; change the .j2 source instead.
- Next up is **service**, which starts, stops, restarts and enables the services your templates configure, so a new config actually takes effect.
