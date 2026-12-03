# Conditions

*Ansible › Templates*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-conditions

Charvi was the SRE at a healthtech startup in Kochi that ran patient record software for about 60 clinics and two hospitals. Eighteen nginx servers sat in front of the app: Ubuntu 24.04 in production, Rocky Linux 9 for staging and for two servers hosted inside a hospital's own data centre. Over two years the team had ended up with six nginx templates, one for each mix of OS, environment and TLS.

Then a hospital ran its yearly security scan. Four servers still accepted TLS 1.0 and TLS 1.1. The fix to remove them had been made months earlier, but only in five of the six template copies. The hospital gave the team seven days to fix it or the contract, worth about ₹38 lakh a year, would be put on hold. Charvi spent the first evening just working out which servers used which template.

Six files existed because the configs were *almost* the same. The differences were small: a different nginx user on Rocky, TLS on some hosts, stricter headers in production. Those small differences belong inside one template as conditions, so a security fix is made once and reaches every server.

![Map of this topic. A black header node reads Conditions and points to six parts. if, elif and else, include or drop blocks. Jinja2 tests, defined, in and version. Truthy values, why the string false is true. Facts and groups, OS, memory and environment. Charvi's TLS fix, six templates become one. Interview questions, what they really ask.](../images/ansible-conditions/1796032577655-351496252.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Template Condition Is

> 💡 **In one line**
> 
> A template condition is an `{% if %}` block inside a Jinja2 template that decides, for each host, whether a piece of text appears in the rendered file, so one template can produce the right config for many kinds of servers.

You already know the `when` keyword. It decides whether a whole **task** runs on a host. A template condition works one level lower: the task always runs, and the condition decides which **lines** end up in the file.

|  | when: on a task | {% if %} in a template |
|---|---|---|
| Decides | Whether a task runs on this host | Whether a block of text is written |
| Written in | Playbook YAML, without braces | The .j2 file, inside {% %} tags |
| Result needed | A real boolean in ansible-core 2.19 and later | Normal Jinja2 truthiness |
| Good for | Install a package only on Debian | One line differs between Debian and RHEL |
| Overuse looks like | Six template tasks with six when lines | Deeply nested ifs nobody can read |

A good rule: if the *files* are different, use separate templates or `when`. If the files are mostly the same with a few lines that change, use `{% if %}` inside one template.

---

## 2. if, elif and else

A condition opens with `{% if test %}`, can have any number of `{% elif test %}` branches and one optional `{% else %}`, and must close with `{% endif %}`. Jinja2 checks the branches from the top and uses the first one that is true. The rest are ignored.

```plaintext
{% if ansible_facts['os_family'] == 'Debian' %}
user www-data;
{% elif ansible_facts['os_family'] == 'RedHat' %}
user nginx;
{% else %}
user nobody;
{% endif %}
```

*Ubuntu and Debian packages run nginx as www-data. Rocky, AlmaLinux and RHEL packages run it as nginx.*

![Decision flow. A black node says Jinja2 reaches the if tag and reads this host's facts. A yellow decision asks whether os_family is Debian. If yes, the output is user www-data, because the first true branch wins. If no, a second yellow decision asks whether os_family is RedHat. If yes, the output is user nginx from the elif branch. If no, the grey node shows user nobody from the else fallback.](../images/ansible-conditions/1796032578519-912561955.png)

*Branches are checked top to bottom, and only the first true one is rendered.*

Comparisons use the usual operators: `==`, `!=`, `<`, `>=`, plus `and`, `or` and `not`. Use parentheses when you mix `and` with `or` so the next reader does not have to guess.

---

## 3. Jinja2 Tests: defined, in and version

A **test** checks something about a value and returns true or false. You write it with the `is` keyword. These are the tests that show up in real Ansible templates.

| Test or operator | Example | True when |
|---|---|---|
| is defined | client_max_body_size is defined | The variable exists for this host |
| is none | proxy_host is none | The variable exists but is empty (null) |
| in | 'prod' in group_names | The host belongs to the prod group |
| is version | nginx_version is version('1.25.1', '>=') | A version string compares correctly |
| is match | inventory_hostname is match('ehr-prod-') | The name starts with that pattern |
| is number | app_port is number | The value is an integer or float |

`is defined` is the one to remember. In Ansible, using a variable that does not exist inside an `{% if %}` stops the task. On ansible-core 2.21 the error is short and clear:

```plaintext
[ERROR]: Task failed: 'client_max_body_size' is undefined
```

Write `{% if client_max_body_size is defined %}` for optional settings, so hosts that do not set the variable simply skip the line.

The `is version` test compares versions properly. A plain string comparison says `'1.9.0' > '1.25.1'` because the character 9 sorts after 2. The version test knows that 1.25 is newer.

---

## 4. Truthy Values and the bool Filter

When you write `{% if enable_tls %}`, Jinja2 does not ask whether the value is the boolean `true`. It asks whether the value is *truthy*, using Python's rules. This is where most template bugs come from. Here is a small test template rendered on ansible-core 2.21:

```plaintext
"false" -> truthy, bool filter -> False
"no" -> truthy, bool filter -> False
"" -> falsy, bool filter -> False
0 -> falsy, bool filter -> False
[] -> falsy, bool filter -> False
"yes" -> truthy, bool filter -> True
1 -> truthy, bool filter -> True
```

Look at the first line. The **string** `"false"` is not empty, so it is truthy. Values typed as `enable_tls=false` in an INI inventory, or passed with `-e enable_tls=false` on the command line, arrive as strings. Without a filter, TLS would be turned *on*.

The fix is the `bool` filter, which understands `yes`, `no`, `true`, `false`, `1` and `0` in any case. Combine it with `default` so a missing variable is safe too:

```plaintext
{% if enable_tls | default(false) | bool %}
```

> **Note**
> 
> Tasks are stricter now. Since ansible-core 2.19, a `when` condition that produces a string fails with *Conditionals must have a boolean result*. Templates still follow plain Jinja2 truthiness, so the bool filter matters even more inside .j2 files, where nothing warns you.

---

## 5. Inline if, default and ternary

For a single value, a full block is overkill. Jinja2 has an inline form that reads like a sentence:

```plaintext
worker_connections {{ 4096 if ansible_facts['memtotal_mb'] >= 8000 else 1024 }};
scheme = {{ enable_tls | bool | ternary('https', 'http') }}
log_level = {{ app_log_level | default('info') }}
```

*Inline if picks between two values. The ternary filter does the same from a boolean. default fills in a value when the variable is missing.*

| Need | Best tool | Why |
|---|---|---|
| Whole block in or out | {% if %} ... {% endif %} | Readable for several lines |
| Pick one of two values | Inline if, or ternary | Keeps the line on one line |
| Fallback for a missing variable | default('value') | No condition needed at all |
| Optional line | {% if x is defined %} | Hosts without x skip it cleanly |

---

## 6. Conditions on Facts and Groups

Here is the single template Charvi wrote to replace all six. It reads OS and memory from gathered facts, the environment from `group_names`, and optional settings from group variables.

```plaintext
# {{ ansible_managed }}
{% if ansible_facts['os_family'] == 'Debian' %}
user www-data;
{% elif ansible_facts['os_family'] == 'RedHat' %}
user nginx;
{% else %}
user nobody;
{% endif %}
worker_processes auto;

events {
    worker_connections {{ 4096 if ansible_facts['memtotal_mb'] >= 8000 else 1024 }};
}

http {
    include /etc/nginx/mime.types;
    access_log /var/log/nginx/access.log;
{% if 'prod' in group_names %}
    server_tokens off;
{% endif %}

    server {
{% if enable_tls | default(false) | bool %}
{% if nginx_version is version('1.25.1', '>=') %}
        listen 443 ssl;
        http2 on;
{% else %}
        listen 443 ssl http2;
{% endif %}
        ssl_certificate     {{ tls_cert_path }};
        ssl_certificate_key {{ tls_key_path }};
        ssl_protocols       TLSv1.2 TLSv1.3;
{% else %}
        listen 80;
{% endif %}
        server_name {{ server_name }};
{% if maintenance_mode | default(false) | bool %}
        return 503;
{% else %}
        location / {
            proxy_pass http://127.0.0.1:{{ app_port }};
        }
{% endif %}
{% if client_max_body_size is defined %}
        client_max_body_size {{ client_max_body_size }};
{% endif %}
    }
}
```

*templates/nginx.conf.j2. nginx 1.25.1 added the http2 directive and deprecated http2 on the listen line, so the version test picks the right syntax.*

```yaml
enable_tls: true
tls_cert_path: /etc/ssl/ehr/fullchain.pem
tls_key_path: /etc/ssl/ehr/privkey.pem
server_name: ehr.example.in
app_port: 8000
nginx_version: "1.24.0"
client_max_body_size: 25m
```

*group_vars/prod.yml. Ubuntu 24.04 ships nginx 1.24.0.*

Rendered with ansible-core 2.21 for `ehr-prod-01`, an Ubuntu host with 16 GB of RAM in the `prod` group, the server block looks like this:

```plaintext
user www-data;
...
    worker_connections 4096;
...
    server_tokens off;

    server {
        listen 443 ssl http2;
        ssl_certificate     /etc/ssl/ehr/fullchain.pem;
        ssl_certificate_key /etc/ssl/ehr/privkey.pem;
        ssl_protocols       TLSv1.2 TLSv1.3;
        server_name ehr.example.in;
        location / {
            proxy_pass http://127.0.0.1:8000;
        }
        client_max_body_size 25m;
    }
```

For `ehr-stg-01`, a 4 GB Rocky Linux 9 host in `staging` running nginx 1.26.3 from the nginx.org repository, the same template writes `user nginx;`, `worker_connections 1024;`, no `server_tokens` line, `listen 443 ssl;` with `http2 on;`, and no body size line.

![One template, two hosts. The black node nginx.conf.j2, one template with many ifs, feeds two hosts. ehr-prod-01 is Ubuntu with 16 GB in the prod group, and its rendered file, in yellow, has www-data, 4096 connections and server tokens off. ehr-stg-01 is Rocky with 4 GB in the staging group, and its rendered file, in yellow, has the nginx user, 1024 connections and http2 on.](../images/ansible-conditions/1796032579227-173467589.png)

*The same file, rendered per host, comes out different because each host brings its own facts and groups.*

---

## 7. Charvi's Fix, Done Properly

With six days left on the audit deadline, Charvi made the change in one pull request.

1. **Diff the six templates:** every difference became either a condition or a group variable.
2. **Write one template:** `nginx.conf.j2` with the OS, environment, TLS and version conditions shown above, and `ssl_protocols TLSv1.2 TLSv1.3;` written exactly once.
3. **Guard every flag:** `| default(false) | bool` on booleans and `is defined` on optional settings.
4. **Validate before writing:** run `nginx -t -c %s` on the rendered temp file, so a bad branch never reaches the live config.
5. **Preview, then roll out:** `--check --diff --limit staging` first, then production.

```yaml
---
- name: Configure nginx on every web server
  hosts: web
  become: true
  tasks:
    - name: Render nginx.conf for this host
      ansible.builtin.template:
        src: nginx.conf.j2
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

*site.yml*

On the four forgotten servers the dry run showed the line that mattered; your temporary path will differ.

```plaintext
--- before: /etc/nginx/nginx.conf
+++ after: /home/charvi/.ansible/tmp/ansible-local-51207xq1v8c2/tmp3k9d2w1a/nginx.conf.j2
@@ -15,7 +15,7 @@
         listen 443 ssl http2;
         ssl_certificate     /etc/ssl/ehr/fullchain.pem;
         ssl_certificate_key /etc/ssl/ehr/privkey.pem;
-        ssl_protocols       TLSv1 TLSv1.1 TLSv1.2;
+        ssl_protocols       TLSv1.2 TLSv1.3;
         server_name ehr.example.in;
```

The real run validated and reloaded all 18 servers in under four minutes. The hospital's rescan two days later came back clean, and the contract stayed. A month after that, a new header was added to production only, with one `{% if 'prod' in group_names %}` line, and it reached every production server on the first run.

> 💡 **What changed**
> 
> Charvi stopped keeping a copy of the file per situation. The situations became data (facts, groups, variables) and the template became the single place where config is written, so a fix cannot miss a copy.

---

## 8. Common Myths

**✅ Pros**

- Reality: the string false is truthy in Jinja2, so use the bool filter on every flag.
- Reality: conditions are evaluated on the control node with that host's variables, before the file is sent.
- Reality: one template with a few clear conditions is easier to keep secure than many copies.
- Reality: an undefined variable inside if stops the task unless you test it with is defined.

**❌ Cons**

- Myth: if enable_tls works the same for true and "false".
- Myth: the managed server decides which branch to use when the file arrives.
- Myth: separate templates per OS are simpler and safer.
- Myth: a missing variable just makes the if false.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Testing a string flag directly | "false" turns the feature on | Use \| default(false) \| bool |
| Forgetting {% endif %} | Template error, nothing is written | Close each if as soon as you open it |
| Comparing versions as strings | 1.9 looks newer than 1.25 | Use the version test |
| Nesting ifs five levels deep | Nobody can tell which lines a host gets | Move logic into variables or split the template |
| Using = instead of == | Template syntax error | == compares, = only appears in set |
| Indenting if tags inside the config | Extra spaces appear in the output | Keep tags at column one or use lstrip_blocks |

---

## 10. Interview Questions on This Topic

Expect these after a question on templates, often as a small live exercise.

| Question | What a strong answer includes |
|---|---|
| when vs {% if %}? | when skips a task; if includes or drops lines inside one file |
| How do you handle an optional variable in a template? | is defined, or the default filter |
| Why might TLS turn on when the flag is false? | String truthiness; fix with the bool filter |
| How do you write one template for Ubuntu and RHEL? | Branch on ansible_facts['os_family'] |
| How do you compare software versions? | The version test with an operator |

#### A weak answer and a strong one

> I use if conditions in templates when something is different between servers, like if TLS is enabled.

> Inside templates I use if, elif and else to include whole blocks, inline if or ternary for single values, and default for fallbacks. I branch on facts such as os_family, on group_names for the environment, and I always pipe flags through default(false) | bool, because the string false is truthy. Optional settings get is defined and versions get the version test. That let us replace six nginx templates with one and fix a TLS audit finding on 18 servers in one run.

The strong answer covers the syntax, the data the conditions read, the truthiness trap and a real outcome.

---

## 11. Try This Today

You need only ansible-core on a laptop, WSL or a free tier VM. This takes about 20 minutes and writes only to `/tmp`.

- **Write a template:** create `flags.j2` with `{% if enable_tls %}TLS ON{% else %}TLS OFF{% endif %}`.
- **Render it:** run `ansible localhost -c local -m ansible.builtin.template -a "src=flags.j2 dest=/tmp/flags.txt" -e enable_tls=false` and read `/tmp/flags.txt`. It says TLS ON.
- **Fix it:** change the test to `enable_tls | default(false) | bool`, render again, and confirm it says TLS OFF.
- **Add facts:** ad hoc runs do not gather facts, so put the same template task in a small playbook for `localhost` with `connection: local`. Plays gather facts by default, so an `if` on `ansible_facts['os_family']` now works. Ubuntu reports Debian and a Mac reports Darwin.
- **Stretch:** add `{% if nginx_version is version('1.25.1', '>=') %}` and try it with `-e nginx_version=1.24.0` and `1.26.3`.

---

## 12. Key Takeaways

- `{% if %}`, `{% elif %}` and `{% else %}` decide which lines a host gets; the first true branch wins.
- Use when to skip tasks and template conditions to vary lines inside one file.
- Tests like is defined, in and is version make conditions safe and readable.
- The string false is truthy in templates, so pipe flags through default(false) | bool.
- Facts, group_names and group variables let one template serve every OS and environment.
- Next up is **Template Module**, which covers every option of ansible.builtin.template, from validate and backup to custom delimiters.
