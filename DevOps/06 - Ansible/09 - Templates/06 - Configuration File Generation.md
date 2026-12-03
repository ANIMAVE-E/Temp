# Configuration File Generation

*Ansible › Templates*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-configuration-file-generation

Saanvi was the only SRE at a logistics startup in Pune. The dispatch API handled about 40,000 deliveries a day across two environments: staging with one app server and one load balancer, and production with four app servers behind one nginx load balancer. Every server had a `config.json` and every load balancer had an `nginx.conf`, and all of them had been copied by hand from a folder called `configs_final_v3` on a shared drive.

One Tuesday a new production app server went live. The engineer who set it up copied the config from staging, because it was the most recent file in the folder, and changed the port but missed the database host. For 18 minutes the new server wrote real orders into the staging database. About 2,300 orders had to be moved back by hand, and the nginx upstream list on the load balancer still did not include the new server, so it barely got traffic anyway. Saanvi spent the evening comparing six files line by line and decided that no config file would ever be hand edited again.

![Map of this topic. A black header node says Configuration File Generation and points to six parts. One template, many files, the core idea. Layered variables, all, group and host. Real files, nginx.conf and config.json. Safe rollout, check, diff and validate. Which module to use, template, copy or lineinfile. And interview questions, what they really ask.](../images/ansible-configuration-file-generation/1796031916112-252513159.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Configuration File Generation Means

> 💡 **In one line**
> 
> Configuration file generation is the practice of keeping one Jinja2 template per config file and letting Ansible render the correct, complete file for every host from layered variables, inventory data and facts, then validating it before it replaces the live file.

This topic closes the templates module. You already know variables, filters, loops, conditionals and the `template` module on their own. Here they come together for one job: the file on the server is never edited by a person. It is an output. The inputs are a template and some data, both stored in Git.

That flips how you think about a config change. You do not change `nginx.conf` on the load balancer. You change a variable or the template, review the diff, and let Ansible write the file. If the file on the server ever differs from what the template produces, Ansible reports *changed* and puts it back.

---

## 2. Why Hand Edited Config Files Break

Saanvi's incident had three causes, and each one is common in Indian startups that grew fast.

| Problem | What it looked like | How generation fixes it |
|---|---|---|
| Copy and paste between environments | Staging database host in a production file | Each environment's values live in its own group_vars file |
| Lists maintained by hand | nginx upstream missing the new server | The upstream list is built from the inventory group |
| No review of the final file | Nobody saw the wrong host until orders went missing | --check --diff shows the exact lines before anything changes |
| Silent drift | Someone fixed one server at 2 AM and never wrote it down | Every run puts the file back to what the template says |

The fix is not a smarter folder of files. The fix is having exactly one source for each kind of file and generating every copy from it.

---

## 3. How the Pieces Fit Together

![How a generated file is produced, in two parts. At the top, variables from group_vars and host_vars, and inventory and facts such as groups and hostvars, are stacked and both feed a yellow template node, the .j2 file with loops, if blocks and filters. Bottom row: the rendered text, one file per host, goes to a yellow validate step that runs nginx -t on a temporary file, and then to the black final file node, where a handler reloads the service.](../images/ansible-configuration-file-generation/1796031917004-391088320.png)

*Data goes in, one complete file per host comes out, and nothing reaches the real path until it passes validation.*

- **Variables:** defaults in `group_vars/all.yml`, environment values in `group_vars/prod.yml` and `group_vars/staging.yml`, rare exceptions in `host_vars`.
- **Inventory and facts:** `groups['prod_app']` lists the app servers, `hostvars` gives each one's address, and gathered facts give CPU and memory if you need them.
- **Template:** a `.j2` file that mixes fixed text with `{{ }}` expressions and `{% %}` logic.
- **validate:** a command Ansible runs on the rendered temporary file. If it fails, the real file is left untouched.
- **Handler:** reloads or restarts the service only when the file actually changed.

---

## 4. The Project Layout and the Data

Here is the structure Saanvi ended up with. Everything sits in one Git repository.

```plaintext
dispatch-infra/
  inventory.ini
  site.yml
  group_vars/
    all.yml
    prod.yml
    staging.yml
  templates/
    nginx.conf.j2
    config.json.j2
```

```plaintext
[prod_app]
prod-app-01 ansible_host=10.20.1.11
prod-app-02 ansible_host=10.20.1.12
prod-app-03 ansible_host=10.20.1.13
prod-app-04 ansible_host=10.20.1.14

[prod_lb]
prod-lb-01 ansible_host=10.20.0.10

[staging_app]
stg-app-01 ansible_host=10.30.1.11

[staging_lb]
stg-lb-01 ansible_host=10.30.0.10

[prod:children]
prod_app
prod_lb

[staging:children]
staging_app
staging_lb

[app:children]
prod_app
staging_app

[lb:children]
prod_lb
staging_lb
```

*inventory.ini. Hosts are grouped by role (app, lb) and by environment (prod, staging) at the same time.*

```yaml
dispatch_port: 8080
nginx_worker_connections: 1024
nginx_enable_tls: false
dispatch_defaults:
  server:
    port: 8080
  log:
    level: info
  db:
    port: 5432
    pool_size: 10
  features:
    live_tracking: false
dispatch_overrides: {}
```

*group_vars/all.yml. Safe defaults that every host gets.*

```yaml
app_env: prod
app_group: prod_app
nginx_server_name: dispatch.example.in
nginx_worker_connections: 4096
nginx_enable_tls: true
nginx_cert_path: /etc/ssl/dispatch/fullchain.pem
nginx_key_path: /etc/ssl/dispatch/privkey.pem
dispatch_overrides:
  db:
    host: orders-db.prod.internal
    pool_size: 40
  features:
    live_tracking: true
```

*group_vars/prod.yml. Only what is different in production. staging.yml has the same shape with staging values.*

Notice there is no full copy of the app config per environment. Production only states the handful of keys that differ. That is what makes the staging database mistake impossible: a production host can only ever get `orders-db.prod.internal`, because that value lives in the file that applies to the `prod` group.

---

## 5. Generating nginx.conf From the Inventory

```plaintext
# {{ ansible_managed }}
user www-data;
worker_processes auto;
pid /run/nginx.pid;
error_log /var/log/nginx/error.log;

events {
    worker_connections {{ nginx_worker_connections }};
}

http {
    include /etc/nginx/mime.types;
    default_type application/octet-stream;
    sendfile on;
    keepalive_timeout 65;
    access_log /var/log/nginx/access.log;

    upstream dispatch {
{% for host in groups[app_group] | sort %}
        server {{ hostvars[host]['ansible_host'] }}:{{ dispatch_port }};
{% endfor %}
    }

    server {
        listen 80;
{% if nginx_enable_tls %}
        listen 443 ssl;
        ssl_certificate {{ nginx_cert_path }};
        ssl_certificate_key {{ nginx_key_path }};
{% endif %}
        server_name {{ nginx_server_name }};

        location / {
            proxy_pass http://dispatch;
            proxy_set_header Host $host;
            proxy_set_header X-Real-IP $remote_addr;
        }
    }
}
```

*templates/nginx.conf.j2. The upstream list comes from the inventory, and TLS lines appear only where nginx_enable_tls is true.*

- **{{ ansible_managed }}:** renders as a comment line, *Ansible managed* by default, so anyone who opens the file knows not to edit it by hand.
- **groups[app_group] | sort:** loops over every host in `prod_app` or `staging_app`. Sorting keeps the order stable, so the file does not show a fake change when the inventory order shifts.
- **hostvars[host]['ansible_host']:** reads another host's address from the inventory. This is how the load balancer learns about app servers.
- **{% if nginx_enable_tls %}:** staging stays on plain HTTP; production gets the 443 lines.

Rendered for `prod-lb-01` with Ansible core 2.21, the middle of the file looks like this:

```plaintext
    upstream dispatch {
        server 10.20.1.11:8080;
        server 10.20.1.12:8080;
        server 10.20.1.13:8080;
        server 10.20.1.14:8080;
    }

    server {
        listen 80;
        listen 443 ssl;
        ssl_certificate /etc/ssl/dispatch/fullchain.pem;
        ssl_certificate_key /etc/ssl/dispatch/privkey.pem;
        server_name dispatch.example.in;
```

The `{% for %}` and `{% if %}` lines leave no blank lines behind because the template module turns on `trim_blocks` by default.

---

## 6. Generating config.json From a Dictionary

For structured formats like JSON and YAML, do not hand write the file inside the template. Build a dictionary and let a filter print it. That way brackets, commas and quoting are always correct.

```plaintext
{{ dispatch_defaults | combine(dispatch_overrides, recursive=True) | combine({'env': app_env}) | to_nice_json(indent=2) }}
```

*templates/config.json.j2. The whole template is one expression.*

- **combine(..., recursive=True):** merges the production overrides into the defaults key by key, so `db.port` survives while `db.host` and `db.pool_size` are replaced.
- **to_nice_json(indent=2):** prints valid, indented JSON. It sorts keys by default, which keeps diffs stable. `to_nice_yaml` does the same for YAML files.

Rendered for `prod-app-01`:

```plaintext
{
  "db": {
    "host": "orders-db.prod.internal",
    "pool_size": 40,
    "port": 5432
  },
  "env": "prod",
  "features": {
    "live_tracking": true
  },
  "log": {
    "level": "info"
  },
  "server": {
    "port": 8080
  }
}
```

> **Note**
> 
> JSON has no comment syntax, so there is no `ansible_managed` header in this file. Add the header only to formats that support comments, like nginx, YAML, INI and shell environment files.

---

## 7. The Playbook: validate, backup and Handlers

```yaml
- name: Generate dispatch-api config
  hosts: app
  become: true
  tasks:
    - name: Create config directory
      ansible.builtin.file:
        path: /etc/dispatch-api
        state: directory
        owner: root
        group: dispatch
        mode: "0750"

    - name: Render config.json
      ansible.builtin.template:
        src: templates/config.json.j2
        dest: /etc/dispatch-api/config.json
        owner: root
        group: dispatch
        mode: "0640"
        backup: true
        validate: python3 -m json.tool %s
      notify: Restart dispatch-api

  handlers:
    - name: Restart dispatch-api
      ansible.builtin.systemd_service:
        name: dispatch-api
        state: restarted

- name: Generate nginx config on load balancers
  hosts: lb
  become: true
  tasks:
    - name: Render nginx.conf
      ansible.builtin.template:
        src: templates/nginx.conf.j2
        dest: /etc/nginx/nginx.conf
        owner: root
        group: root
        mode: "0644"
        backup: true
        validate: nginx -t -c %s
      notify: Reload nginx

  handlers:
    - name: Reload nginx
      ansible.builtin.systemd_service:
        name: nginx
        state: reloaded
```

*site.yml. Two plays: one for app servers, one for load balancers.*

- **validate:** Ansible renders to a temporary file, replaces `%s` with its path and runs the command. A non zero exit code fails the task and the live file is never touched. The `%s` is required.
- **backup: true:** keeps the old file next to the new one with a timestamp in its name, for a quick manual rollback.
- **notify:** restarts the app or reloads nginx only on hosts where the file changed.

---

## 8. Rolling Out a Change Safely

![Safe rollout in two rows. Top row: change variables through a pull request in Git, then a yellow dry run with --check --diff, then review the diff for only the expected lines. Bottom row: a yellow real run with validate and backup, then the handler reloads or restarts once, then a black verify step with curl and logs.](../images/ansible-configuration-file-generation/1796031917867-569835866.png)

*Every config change follows the same six steps, whether it is one line or forty.*

A month later a fifth production app server arrived. Saanvi added one line to `inventory.ini` under `[prod_app]` and ran a dry run against the load balancer first.

```bash
ansible-playbook -i inventory.ini site.yml --limit prod-lb-01 --check --diff
```

The relevant part of the output looked like this; the temporary path will differ on your machine.

```plaintext
TASK [Render nginx.conf] *******************************************************
--- before: /etc/nginx/nginx.conf
+++ after: /home/saanvi/.ansible/tmp/ansible-local-48213k2x9f1/tmp7q3h2c1n/nginx.conf.j2
@@ -20,6 +20,7 @@
         server 10.20.1.12:8080;
         server 10.20.1.13:8080;
         server 10.20.1.14:8080;
+        server 10.20.1.15:8080;
     }
 
     server {

changed: [prod-lb-01]
```

One added line, exactly what was expected. The real run then validated the file with `nginx -t`, wrote it, kept a backup and reloaded nginx once. The new app server got its `config.json` from the same play as the other four, with the production database host, because it was in the `prod` group.

> 💡 **What changed**
> 
> The servers and the files were the same as before. What changed was where the truth lived. Saanvi stopped asking "which copy is correct?" because there was only one template and one set of variables, and every file on every server was a printout of them.

---

## 9. Which Module Should Write the File?

| Module | Best for | Avoid when |
|---|---|---|
| ansible.builtin.template | Whole files that differ per host or environment | The file is owned by a package and changes every upgrade |
| ansible.builtin.copy | Static files, or short files built with content: | Values differ per host and logic grows |
| ansible.builtin.lineinfile | One line in a file someone else owns, like sshd_config | You are changing more than two or three lines |
| ansible.builtin.blockinfile | A marked block inside a shared file | You actually want to own the whole file |
| community.general.ini_file | Single keys in INI style files | The INI file has no stable structure |
| ansible.builtin.assemble | Joining fragment files from a directory into one file | A single template would be simpler |

The rule of thumb: if your team decides every line of the file, template the whole file. If another tool or package owns the file and you only need one setting, use `lineinfile` or `blockinfile`.

---

## 10. Myths and Mistakes

**✅ Pros**

- Reality: a template with layered variables replaces many copies with one reviewed source.
- Reality: to_nice_json and to_nice_yaml produce valid structured files every time.
- Reality: validate tests the new file before it ever replaces the live one.
- Reality: --check --diff shows the exact lines that will change on each host.

**❌ Cons**

- Myth: keeping one config file per environment is simpler and safer.
- Myth: JSON and YAML files should be hand written inside the template.
- Myth: a handler that restarts the service is enough testing.
- Myth: you cannot know what a template will change until you run it.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running nginx -t -c %s on a conf.d fragment | Validation fails because a server block alone is not a full nginx.conf | Validate full files, or test with nginx -t in a handler before reload |
| Forgetting %s in validate | The task fails with an error asking for %s | Always pass the temporary file path as %s |
| Looping over an unsorted group | Order changes create noisy diffs and needless reloads | Pipe the group through the sort filter |
| Hand editing a generated file on the server | The next run silently puts the old content back | Change the variable or template in Git |
| Copying the whole config into each env's group_vars | The same drift moves from servers into YAML | Keep defaults in all.yml and only differences per environment |

---

## 11. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you manage config for many environments with Ansible? | One template, defaults in group_vars/all, differences per environment group, rare host_vars |
| How do you stop a bad config from breaking a service? | validate with %s, backup: true, a handler that reloads only on change |
| How would a load balancer learn about new app servers? | Loop over groups[...] and read hostvars for each address |
| How do you generate JSON or YAML safely? | Build a dict, merge with combine, print with to_nice_json or to_nice_yaml |
| How do you preview a config change? | --check --diff with --limit, then review before the real run |

#### A weak answer and a strong one

> I keep config files for each environment in a folder and use the copy module to push the right one to each server.

> I keep one Jinja2 template per file. Defaults live in group_vars/all, each environment only overrides what differs, and lists like nginx upstreams come from inventory groups through hostvars. Every template task has validate and backup, and a handler reloads the service only on change. Before any rollout I run --check --diff with --limit and read the diff. That setup made adding a fifth app server a one line inventory change at my last job.

The strong answer explains where data lives, how a bad file is stopped, and how changes are previewed, and it ends with a real result.

---

## 12. Try This Today and Key Takeaways

You can do this exercise on your laptop in about 30 minutes, with no servers and no cost. Install Ansible with `pipx install ansible-core` or inside a Python virtual environment.

1. Create the `inventory.ini`, `group_vars` files and both templates from this lesson.
2. Write a small playbook with `hosts: all` and `gather_facts: false` that renders each template to `/tmp/render/{{ inventory_hostname }}` instead of `/etc`.
3. Run it with `-e ansible_connection=local` and open the files for `prod-lb-01` and `stg-lb-01`. Compare the upstream lists and TLS lines.
4. Add `prod-app-05` to the inventory, run again with `--check --diff` and confirm only one line changes.
5. Break the JSON on purpose by writing the file by hand, then add `validate: python3 -m json.tool %s` and watch the task fail safely.

#### Key Takeaways

- Generated config files are outputs; the template and variables in Git are the only source of truth.
- Put defaults in group_vars/all and only the differences in each environment group.
- Build lists like upstream servers from inventory groups and hostvars, sorted for stable diffs.
- Print JSON and YAML from dictionaries with combine plus to_nice_json or to_nice_yaml.
- Protect every important file with validate, backup and a handler, and preview with --check --diff.
- Next up is **What is a Role?**, which shows how to package templates, tasks, variables and handlers into one reusable unit.
