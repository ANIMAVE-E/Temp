# Jinja2 Basics

*Ansible › Templates*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-jinja2-basics

Samar was the only DevOps engineer at an edtech company in Hyderabad that ran live classes and online exams for about 40,000 students. The platform sat behind 24 nginx servers split across dev, staging and prod. Each server had its own hand edited `/etc/nginx/conf.d/learnhub.conf`, and an Ansible playbook simply copied the right file from a folder of 24 near identical copies.

During a Sunday mock exam, someone copied the staging file over a prod one to fix a timeout. The staging file pointed at staging app servers. For 18 minutes, a third of the exam traffic went to machines with test data, and 6,000 students saw the wrong question paper. The post mortem had one clear action item: stop keeping 24 copies of the same file. Samar needed one file with blanks that Ansible fills in per server. That is exactly what Jinja2 does.

![Map of this topic. A black header node reads Jinja2 Basics and points to six parts in a dashed box. Top row from left to right: what Jinja2 is, templates with logic, in yellow; where it runs, on the control node; three delimiters, output, logic and comments. Bottom row: your first template, nginx config per host, in yellow; whitespace control, clean rendered files; interview questions, what they really ask, in grey.](../images/ansible-jinja2-basics/1796032079574-4133623.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Jinja2 Is

> 💡 **In one line**
> 
> Jinja2 is the Python templating language Ansible uses to fill variables, expressions, conditions and loops into text, both inside playbooks and in `.j2` template files that become real configuration files on your servers.

A template is a normal text file with placeholders. The nginx config stays an nginx config, but the parts that differ between servers, such as IP addresses, domain names and limits, become expressions. Ansible evaluates them for each host and writes out plain text.

You have already used Jinja2 without noticing. Every `{{ some_var }}` in a playbook, every `when:` condition and every `changed_when:` expression goes through the same engine. This module makes it explicit, starting with the basics: delimiters, variables, expressions and how a template turns into a file.

> Write the config once with blanks. Let the inventory decide what goes in the blanks.

---

## 2. Where Jinja2 Runs

A detail that surprises beginners: templates are rendered on the **control node**, the machine running `ansible-playbook`. The managed server never needs Jinja2 installed. It only receives the finished text.

![Rendering flow from top to bottom. Two inputs feed a yellow node: variables from inventory, group_vars and facts, and the template file learnhub.conf.j2. The yellow node is the Jinja2 engine, which runs on the control node. It produces rendered plain text with no Jinja2 syntax left. The last node, in black, shows the file copied to the host over SSH and then checked.](../images/ansible-jinja2-basics/1796032081072-953358370.png)

*The control node does the thinking; the server only gets the result.*

- **Variables:** come from inventory, `group_vars`, `host_vars`, play vars, registered results and gathered facts.
- **Templates:** are files ending in `.j2`, kept in a `templates/` folder next to the playbook or inside a role.
- **Rendering:** happens once per host, so every server gets its own version with its own values.
- **Delivery:** is done by `ansible.builtin.template`, which works like `copy` and reports changed only when the rendered text differs from the file already on the server.

---

## 3. The Three Delimiters

Jinja2 has three kinds of tags. Learn these and you can read any Ansible template.

| Delimiter | Name | What it does | Example |
|---|---|---|---|
| `{{ ... }}` | Expression | Prints the value of a variable or expression | `{{ site_domain }}` |
| `{% ... %}` | Statement | Runs logic such as if and for; prints nothing itself | `{% if env_name == "prod" %}` |
| `{# ... #}` | Comment | Notes for template authors; never reaches the server | `{# rendered per host #}` |

Every statement block that opens must close: `{% if %}` ends with `{% endif %}`, and `{% for %}` ends with `{% endfor %}`. Forgetting the closing tag is the most common template syntax error.

---

## 4. Variables and Expressions

Inside `{{ }}` you can do more than print a variable. These are the forms you will use every week.

| You want | Write | Notes |
|---|---|---|
| A plain variable | `{{ app_port }}` | Looked up for the current host |
| A dictionary key | `{{ db.host }}` or `{{ db['host'] }}` | Brackets work for keys with dashes or from variables |
| A list item | `{{ app_servers[0] }}` | Indexes start at 0 |
| A fact | `{{ ansible_facts['hostname'] }}` | Needs fact gathering enabled |
| Maths | `{{ timeout_s * 2 }}` | +, -, *, / and // all work |
| Join strings | `{{ site_domain ~ ':' ~ app_port }}` | `~` converts numbers to text |
| A comparison | `{% if env_name == "prod" %}` | Returns true or false |
| Another host's data | `{{ hostvars['db01']['ansible_host'] }}` | Useful for linking servers |

Here is a quick check you can run on any machine with ansible-core installed. The output is from a local run on ansible-core 2.21.

```yaml
- name: Show expressions
  ansible.builtin.debug:
    msg: "{{ site_domain ~ ':' ~ app_port }} has {{ app_servers | length }} backends, first {{ app_servers[0] }}"
```

*The `| length` part is a filter, the subject of the next topic.*

```plaintext
TASK [Show expressions] ********************************************************
ok: [localhost] => {
    "msg": "learn.example.in:8080 has 3 backends, first 10.20.1.11"
}
```

> **Note**
> 
> In a playbook, a value that starts with `{{` must be quoted. `msg: {{ x }}` breaks because YAML reads the opening brace as the start of a dictionary. Write `msg: "{{ x }}"`.

---

## 5. Your First Real Template

This is the template Samar wrote to replace all 24 copies. It lives at `templates/learnhub.conf.j2`.

```plaintext
{# Rendered by Ansible for each web server #}
# {{ ansible_managed }}
upstream learnhub_app {
{% for server in app_servers %}
    server {{ server }}:{{ app_port }};
{% endfor %}
}

server {
    listen 80;
    server_name {{ site_domain }};
    client_max_body_size {{ upload_limit_mb }}m;
{% if env_name == "prod" %}
    access_log /var/log/nginx/learnhub_access.log;
{% else %}
    access_log off;
{% endif %}

    location / {
        proxy_pass http://learnhub_app;
        proxy_read_timeout {{ timeout_s * 2 }}s;
    }
}
```

*`ansible_managed` prints a warning line so people know not to edit the file by hand.*

The values come from group variables, one file per environment.

```yaml
env_name: prod
site_domain: learn.example.in
app_port: 8080
upload_limit_mb: 25
timeout_s: 30
app_servers:
  - 10.20.1.11
  - 10.20.1.12
  - 10.20.1.13
```

*`group_vars/prod.yml`. Dev and staging have the same keys with different values.*

```yaml
- name: Render nginx site config
  ansible.builtin.template:
    src: learnhub.conf.j2
    dest: /etc/nginx/conf.d/learnhub.conf
    owner: root
    group: root
    mode: "0644"
  notify: Reload nginx

- name: Check full nginx config
  ansible.builtin.command: nginx -t
  changed_when: false
```

*The tasks that deliver and check it. `src` is looked up in the `templates/` folder automatically.*

If `nginx -t` fails, the play stops and the reload handler never runs, so nginx keeps serving the config it already has in memory. For a file that is a complete config on its own, the template module also has a `validate` option, such as `validate: nginx -t -c %s`, which tests the rendered file before it replaces the old one. A conf.d snippet is not a complete config, so Samar checks it right after.

For a prod host, the rendered file looks like this. It was produced by the same template on ansible-core 2.21; your IPs will differ.

```plaintext
# Ansible managed
upstream learnhub_app {
    server 10.20.1.11:8080;
    server 10.20.1.12:8080;
    server 10.20.1.13:8080;
}

server {
    listen 80;
    server_name learn.example.in;
    client_max_body_size 25m;
    access_log /var/log/nginx/learnhub_access.log;

    location / {
        proxy_pass http://learnhub_app;
        proxy_read_timeout 60s;
    }
}
```

Notice three things. The comment vanished. The `for` loop produced one `server` line per IP, a pattern the Loops topic covers in depth. And `timeout_s * 2` became `60`.

---

## 6. Whitespace Control

Statement tags sit on their own lines, and those lines can leave blank lines or stray spaces in the output. Ansible's template module turns on `trim_blocks` by default, which removes the newline after a statement tag. That is why the rendered file above has no empty lines where the `for` and `if` tags were.

`lstrip_blocks` is off by default. If you indent a tag, the spaces before it stay in the output. Take this snippet:

```plaintext
location / {
    {% if env_name == "prod" %}
    access_log on;
    {% endif %}
}
```

```plaintext
location / {
        access_log on;
    }
```

*Rendered on ansible-core 2.21 with default settings: the tag's indent is added to the next line.*

There are two fixes. Put a header line at the very top of the template, or use a minus sign inside the tag to strip whitespace on that side.

```plaintext
#jinja2: lstrip_blocks: True
location / {
    {% if env_name == "prod" %}
    access_log on;
    {% endif %}
}
```

*The header turns on lstrip_blocks for this file only. `{%- ... -%}` strips whitespace manually tag by tag.*

```plaintext
location / {
    access_log on;
}
```

You can also set `lstrip_blocks: true` as a parameter on the `ansible.builtin.template` task itself. Whitespace rarely breaks nginx, but it does break YAML and Python files, where indentation has meaning.

---

## 7. Samar's Fix, Step by Step

![Flow in two rows. Top row from left to right: one template, learnhub.conf.j2, in yellow; group vars for dev, staging and prod; rendered per host with the right IPs and domain. Bottom row: checked by nginx -t before nginx reloads, in yellow, leading to a black outcome node, 24 servers in sync with one source of truth.](../images/ansible-jinja2-basics/1796032082080-441945971.png)

*One template plus per environment values replaced 24 hand edited copies.*

1. **Diff the copies:** `diff` across the 24 files showed only six things ever differed: environment, domain, port, upload limit, timeout and the upstream IPs.
2. **Make those six things variables:** one file each in `group_vars/dev.yml`, `staging.yml` and `prod.yml`.
3. **Write one template:** `learnhub.conf.j2` with `{{ }}` for values and `{% %}` for the access log choice and the upstream list.
4. **Preview before touching servers:** `ansible-playbook web.yml --check --diff --limit staging` showed exactly which lines would change.
5. **Add a safety net:** a `nginx -t` task right after the template, so a broken render stops the play before the reload handler runs.
6. **Delete the 24 copies** from the repo so nobody can copy the wrong one again.

```bash
ansible-playbook -i inventory/hosts.ini web.yml --check --diff --limit staging
```

*Dry run with a diff of the rendered file against what is on each staging server.*

```plaintext
TASK [Render nginx site config] ************************************************
--- before: /etc/nginx/conf.d/learnhub.conf
+++ after: /home/samar/.ansible/tmp/ansible-local-48213k2x9/tmpq1v7mz0a/learnhub.conf.j2
@@ -1,3 +1,4 @@
+# Ansible managed
 upstream learnhub_app {
     server 10.30.1.11:8080;
     server 10.30.1.12:8080;

changed: [stg-web-01]
```

The only difference on staging was the new `Ansible managed` header, which proved the template matched what was already running. The next mock exam ran on templated configs, and a later change to the upload limit took one line in `group_vars/prod.yml` instead of eight file edits.

> 💡 **What changed**
> 
> The servers did not change at all. What changed was where the truth lived: in one template and three small variable files, instead of 24 copies that could drift apart or be swapped by mistake.

---

## 8. Common Myths

**✅ Pros**

- Reality: Jinja2 runs on the control node; managed servers only receive plain text.
- Reality: the same engine renders playbook values, when conditions and template files.
- Reality: a template stays a readable config file with a few placeholders.
- Reality: the template module reports changed only when the rendered text differs.

**❌ Cons**

- Myth: every managed server needs Jinja2 and Python libraries for templates.
- Myth: Jinja2 is only for .j2 files, not for playbooks.
- Myth: templating makes configs too complex for the team to read.
- Myth: a template task rewrites the file and restarts things on every run.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Unquoted value starting with {{ | YAML syntax error before the play runs | Quote it: `msg: "{{ x }}"` |
| Forgetting {% endif %} or {% endfor %} | Template fails to render with an unexpected end of template error | Close every block, and indent template logic consistently |
| Using a variable not defined for that host | Task fails with `'db_host' is undefined` | Define it in group_vars, or check with `is defined` |
| Editing the rendered file on the server | Next run overwrites the change | Edit the template or variables, then rerun |
| Indenting statement tags without lstrip_blocks | Extra spaces break YAML or Python output | Add `#jinja2: lstrip_blocks: True` or use `{%-` |

---

## 10. Interview Questions on This Topic

Templating questions come up whenever a role involves configuration management.

| Question | What a strong answer includes |
|---|---|
| What is Jinja2 in Ansible? | Python templating engine behind variables, conditions and template files |
| Difference between {{ }} and {% %}? | Expression prints a value; statement runs logic like if and for |
| Where are templates rendered? | On the control node, per host, then copied over |
| template vs copy module? | template renders Jinja2 first; copy sends the file as is |
| How do you stop a bad config reaching a server? | --check --diff to preview, nginx -t before reload, validate for complete files |

#### A weak answer and a strong one

> Jinja2 is used for templates. You put variables in double curly braces.

> Jinja2 is the templating engine Ansible uses for every expression, from when conditions to .j2 files. {{ }} prints values, {% %} runs if and for logic, and {# #} is a comment. Rendering happens on the control node for each host, so servers get plain text. We replaced 24 hand copied nginx files with one template and three group_vars files, previewed with --check --diff and ran nginx -t before the reload handler, so a broken render never goes live.

The strong answer names all three delimiters, knows where rendering happens and shows a real use with safety checks.

---

## 11. Try This Today

This takes about 20 minutes on your laptop with ansible-core installed. It writes only into a folder you choose.

- **Create:** a folder with `templates/app.conf.j2` containing a `{{ app_name }}` line, an `{% if debug %}` block and a `{% for p in ports %}` loop.
- **Write:** a playbook on `localhost` with `connection: local`, vars for `app_name`, `debug` and `ports`, and a template task whose `dest` is `"{{ playbook_dir }}/out/app.conf"`.
- **Run it twice:** and note that the second run reports ok, not changed.
- **Break it:** remove the `{% endif %}` and read the error, then reference an undefined variable and read that error too.
- **Clean it:** indent the if tags, see the extra spaces, then add `#jinja2: lstrip_blocks: True` as the first line.

---

## 12. Key Takeaways

- Jinja2 is the engine behind every expression in Ansible, not just .j2 files.
- {{ }} prints values, {% %} runs logic and {# #} holds comments that never reach the server.
- Templates render on the control node for each host; servers receive plain text.
- Quote playbook values that start with {{, close every block, and keep values in group_vars.
- trim_blocks is on by default; turn on lstrip_blocks when tags are indented.
- Next up is **Filters**, which shows how the pipe symbol transforms values with defaults, joins, case changes and more.
