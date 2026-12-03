# Templates

*Ansible › Roles*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-templates

Harsh was an SRE at an event ticketing company in Mumbai. Fourteen nginx edge servers sat in front of the booking API, and a role called `nginx_edge` configured all of them. Its key task said `src: nginx-site.conf.j2`. Nobody had noticed that the template was never inside the role. It lived in the old project's top level `templates/` folder, and Ansible had been finding it there for two years.

When the platform team moved the role into its own Git repository and pulled it into a new project for concert sales, the new project already had a `templates/nginx-site.conf.j2`. It was a copy someone had made long before the team added per IP rate limiting. Ansible found that file, rendered it, and every run was green. At 12 noon on the day tickets opened for a stadium concert, about 1.8 lakh people and a lot of bots hit the site in ten minutes. With no `limit_req`, bot traffic pushed the booking API servers to 100% CPU and bookings stopped for 22 minutes.

![Map of this topic. A black header node says Templates and points to six parts. The templates folder, which travels with the role. The search path, role first and playbook last. Layout and a real file, mirrored paths and loops. Rendering safely, with validate, nginx -t and handlers. Your own template, through an override variable. And interview questions, what they really ask.](../images/ansible-templates/1796032958728-251916764.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Role's templates Folder Is

> 💡 **In one line**
> 
> A role's `templates` folder holds the Jinja2 files, usually ending in `.j2`, that the role's `template` tasks render with the role's defaults, vars and host facts into real config files on each managed node, found by a name relative to that folder.

You already know the `template` module and Jinja2 basics from earlier modules. This topic is about where the template lives when it belongs to a role. The rule is simple: if a role renders a file, the `.j2` file is inside that role's `templates/` folder. Then the role carries everything it needs, and it renders the same output from a laptop, a CI runner or AWX.

The previous two topics gave the role its inputs: defaults for what users tune and vars for internal values. Templates are where those inputs turn into the actual `nginx.conf`, `redis.conf` or systemd unit on the server.

---

## 2. How Ansible Finds a Role Template

When a task inside a role uses a bare name, Ansible walks a fixed list of folders on the controller and takes the first match. It does not stop at the role.

![Search path for src booking.conf.j2, a bare name in a role task, shown in black at the top. Row one, left to right: 1, the role templates folder, the normal home, in yellow. 2, the role root, roles/nginx_edge/. 3, the role's tasks/templates folder, rarely used. Row two continues: 4, the role's tasks folder, next to main.yml. 5, the playbook's templates folder, outside the role, in grey. 6, the playbook folder itself, the last place checked, in grey.](../images/ansible-templates/1796032965113-962624871.png)

*The role's own templates folder is checked first. If the file is not there, Ansible keeps looking in the playbook's folders.*

You can see the real order by asking for a file that does not exist. This is ansible-core 2.21 on Harsh's CI runner; your paths will differ.

```plaintext
TASK [nginx_edge : Render booking site config] *********************************
[ERROR]: Task failed: Could not find or access 'booking.conf.j2'
Searched in:
	/builds/infra/concerts/roles/nginx_edge/templates/booking.conf.j2
	/builds/infra/concerts/roles/nginx_edge/booking.conf.j2
	/builds/infra/concerts/roles/nginx_edge/tasks/templates/booking.conf.j2
	/builds/infra/concerts/roles/nginx_edge/tasks/booking.conf.j2
	/builds/infra/concerts/templates/booking.conf.j2
	/builds/infra/concerts/booking.conf.j2 on the Ansible Controller.
```

Steps 5 and 6 are what bit Harsh. A missing role template does not always fail. If a file with the same name exists in the playbook's `templates/` folder, Ansible quietly uses it. The role then depends on whatever project it happens to run from.

---

## 3. Laying Out templates/

A simple habit makes role templates easy to find: mirror the destination path under `templates/` and add `.j2`.

```plaintext
roles/nginx_edge/
  defaults/main.yml
  handlers/main.yml
  tasks/main.yml
  templates/
    etc/
      nginx/
        nginx.conf.j2
        conf.d/
          booking.conf.j2
      logrotate.d/
        nginx.j2
```

*The nginx_edge role after Harsh's fix.*

| Choice | Example | Why it helps |
|---|---|---|
| Mirror the destination path | `templates/etc/nginx/conf.d/booking.conf.j2` | You know where each file lands without reading tasks |
| Keep the .j2 extension | `nginx.conf.j2` | Editors and linters know it is a template, not a final file |
| One template per output file | Main config and site config apart | Small diffs and clear ownership |
| Static files go to files/ | A fixed logo or script | templates/ is only for content with variables |

In a task, the path is written relative to `templates/`, so `src: etc/nginx/conf.d/booking.conf.j2` works without any `role_path` prefix.

---

## 4. A Real Role Template

Here is the site template from the fixed role. The values come from the role's defaults and the inventory.

```yaml
nginx_edge_server_name: tickets.example.in
nginx_edge_rate_limit_rps: 20
nginx_edge_rate_limit_burst: 40
nginx_edge_upstreams: []
nginx_edge_site_template: etc/nginx/conf.d/booking.conf.j2
```

*roles/nginx_edge/defaults/main.yml*

```plaintext
{{ ('Managed by Ansible from ' ~ (template_fullpath | relpath(playbook_dir))) | comment }}
limit_req_zone $binary_remote_addr zone=per_ip:10m rate={{ nginx_edge_rate_limit_rps }}r/s;

upstream booking_api {
{% for server in nginx_edge_upstreams %}
    server {{ server.host }}:{{ server.port | default(8080) }} max_fails=3 fail_timeout=10s;
{% endfor %}
    keepalive 64;
}

server {
    listen 80;
    server_name {{ nginx_edge_server_name }};

    location /api/ {
        limit_req zone=per_ip burst={{ nginx_edge_rate_limit_burst }} nodelay;
        limit_req_status 429;
        proxy_pass http://booking_api;
        proxy_http_version 1.1;
        proxy_set_header Connection "";
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }
}
```

*roles/nginx_edge/templates/etc/nginx/conf.d/booking.conf.j2*

- **The first line:** uses `template_fullpath`, a variable Ansible sets only while rendering, made relative to the playbook folder and turned into a comment by the `comment` filter. Anyone reading the file on a server sees exactly which template produced it.
- **limit_req_zone:** creates a 10 MB shared zone that tracks request rates per client IP. It must be in the `http` context, which is where Ubuntu's `nginx.conf` includes `conf.d/*.conf`.
- **The for loop:** writes one `server` line per upstream, with port 8080 unless the inventory says otherwise.
- **limit_req_status 429:** returns Too Many Requests instead of nginx's default 503, so bots are clearly rate limited and real errors stay visible.

With three upstreams in `group_vars/edge.yml`, one of them on port 8081, the rendered file starts like this on every edge server:

```plaintext
#
# Managed by Ansible from roles/nginx_edge/templates/etc/nginx/conf.d/booking.conf.j2
#
limit_req_zone $binary_remote_addr zone=per_ip:10m rate=20r/s;

upstream booking_api {
    server 10.20.1.11:8080 max_fails=3 fail_timeout=10s;
    server 10.20.1.12:8080 max_fails=3 fail_timeout=10s;
    server 10.20.1.13:8081 max_fails=3 fail_timeout=10s;
    keepalive 64;
}
```

Had the old setup carried this header, the bad file would have said `from templates/nginx-site.conf.j2`, and Harsh would have spotted it in seconds.

---

## 5. Rendering It Safely

Rendering is only half the job. The other half is making sure a bad template never reaches a running nginx.

```yaml
- name: Refuse to render an empty upstream block
  ansible.builtin.assert:
    that: nginx_edge_upstreams | length > 0
    fail_msg: Set nginx_edge_upstreams in group_vars for this host group

- name: Render main nginx.conf
  ansible.builtin.template:
    src: etc/nginx/nginx.conf.j2
    dest: /etc/nginx/nginx.conf
    owner: root
    group: root
    mode: "0644"
    validate: nginx -t -c %s
  notify: Reload nginx

- name: Render booking site config
  ansible.builtin.template:
    src: "{{ nginx_edge_site_template }}"
    dest: /etc/nginx/conf.d/booking.conf
    owner: root
    group: root
    mode: "0644"
  notify: Reload nginx

- name: Check the full nginx config before any reload
  ansible.builtin.command: nginx -t
  changed_when: false
```

*roles/nginx_edge/tasks/main.yml*

- **assert:** an empty upstream list renders an `upstream` block with no servers, which nginx rejects. Failing early gives a clear message instead.
- **validate:** tests the rendered temp file before it replaces the real one. It works for `nginx.conf` because that is a complete config.
- **nginx -t for the site file:** a `conf.d` snippet cannot be tested alone, because `nginx -t -c` needs a full config. So the role tests the whole config after writing it. If the test fails, the play stops for that host and the reload handler never runs.
- **notify:** both templates notify one handler, so nginx reloads once at the end, and only when a file actually changed.

![What happens for one template task, in two rows. Row one, left to right: render on the controller using defaults, vars and facts. Compare checksums, in yellow; if they are the same, report ok and stop. Write the file with owner, group and mode. Row two continues: run nginx -t, in yellow, so the whole config is checked. Then the reload handler runs, in black, only if the check passed.](../images/ansible-templates/1796032966491-952762755.png)

*A template only changes a server when the rendered content differs, and nginx only reloads after the full config passes.*

> **Note**
> 
> When `nginx -t` fails, the broken snippet is already on disk even though nginx keeps running the old config. Fix the template and run again soon, because a later restart by anyone would load the broken file.

Before the real run, Harsh previewed the change on two servers:

```bash
ansible-playbook -i inventories/prod site.yml --limit edge-01,edge-02 --check --diff
```

```plaintext
TASK [nginx_edge : Render booking site config] *********************************
--- before: /etc/nginx/conf.d/booking.conf
+++ after: /home/harsh/.ansible/tmp/ansible-local-48213x9k2/tmpq81z_c7d/booking.conf.j2
@@ -1,3 +1,7 @@
+#
+# Managed by Ansible from roles/nginx_edge/templates/etc/nginx/conf.d/booking.conf.j2
+#
+limit_req_zone $binary_remote_addr zone=per_ip:10m rate=20r/s;
 
 upstream booking_api {
     server 10.20.1.11:8080 max_fails=3 fail_timeout=10s;

changed: [edge-01]
changed: [edge-02]
```

*Trimmed to the first hunk. A second hunk adds the limit_req lines inside the location block.*

---

## 6. Letting Users Bring Their Own Template

Sometimes one team really does need a different site file. Editing the shared role is the wrong answer. Instead, the role exposes the template path as a default, as in `nginx_edge_site_template` above. A team overrides it in its own inventory:

```yaml
nginx_edge_site_template: "{{ inventory_dir }}/templates/partner-booking.conf.j2"
```

*inventories/partners/group_vars/edge.yml*

- **A full path skips the search:** Ansible uses that exact file, so there is no chance of picking up a different file with the same name.
- **The override is visible:** anyone reading the inventory sees that this group uses its own template, which is the opposite of Harsh's silent fallback.
- **Everything else stays shared:** the assert, the `nginx -t` check and the handler still run for the custom file.

> 💡 **Explicit beats lucky**
> 
> A role should never work because a file happens to exist in the playbook folder. Either the template is in the role, or the user names a different one on purpose through a variable. Both are explicit, and both survive moving the role to a new project.

---

## 7. Harsh's Ticket Drop, Replayed Properly

1. **Find what was really used:** Harsh ran the role with the template temporarily removed and read the *Searched in* list, which showed the playbook folder in play.
2. **Move templates into the role:** the correct site template went to `roles/nginx_edge/templates/etc/nginx/conf.d/booking.conf.j2` and the stale project copy was deleted.
3. **Add the source header:** every rendered file now names its template.
4. **Add the guards:** the upstream assert, `validate` on `nginx.conf` and `nginx -t` before any reload.
5. **Preview, then roll out:** `--check --diff` on two servers, then all 14 with `serial: 4` in the play so the fleet updated four at a time.
6. **Prove the limit works:** a burst of 200 requests from one IP against a staging edge server.

```bash
seq 200 | xargs -P 50 -I{} curl -s -o /dev/null -w "%{http_code}\n" http://tickets.example.in/api/ping | sort | uniq -c
```

*200 requests, 50 at a time, from one IP. Run it only against your own staging server.*

```plaintext
     61 200
    139 429
```

The burst of 40 plus the steady 20 per second let about 60 requests through and turned the rest away with 429. At the next concert sale, bots were throttled at the edge, the booking API stayed under 55% CPU, and tickets sold out in 14 minutes without an outage.

---

## 8. Common Myths

**✅ Pros**

- Reality: a missing role template can be silently replaced by a playbook level file.
- Reality: templates should live inside the role that renders them.
- Reality: template only reports changed when the rendered content differs.
- Reality: validate needs a complete config; snippets need a full nginx -t check.

**❌ Cons**

- Myth: if a role template is missing, the task always fails.
- Myth: keeping templates in the project folder is just as good.
- Myth: a template task rewrites the file on every run.
- Myth: validate: nginx -t -c %s works for any nginx file.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Template outside the role | A same named project file is used silently | Keep every .j2 in the role's templates/ |
| Flat names like site.j2 | Nobody knows where each file lands | Mirror the destination path |
| validate on a conf.d snippet | nginx -t -c fails on a partial file | Run nginx -t on the full config |
| Loops over an empty list | An upstream block with no servers | Assert the list is not empty |
| Editing the shared role for one team | The role forks and drifts | Expose the template path as a default |
| Restarting nginx on every run | Dropped connections for no change | Notify a reload handler instead |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Where should a role keep its templates? | In the role's templates/, referenced by a relative name |
| How does Ansible find src in a role? | Role templates, role root, tasks folders, then playbook templates and folder |
| How do you validate a generated config? | validate with %s for full files; a full config test before reload for snippets |
| How can a user change a role's template? | A default holding the template path, overridden with a full path |
| How do you know which template produced a file? | A header using template_fullpath or ansible_managed with the comment filter |

#### A weak answer and a strong one

> Templates are Jinja2 files in the templates folder. The template module copies them to the server with the variables filled in.

> A role's templates live in its own templates folder with paths that mirror the destination, so the role renders the same everywhere. A bare src is searched in the role first and then in the playbook folders, so a missing role file can be replaced silently by a project file. I add a header from template_fullpath, validate full configs with %s, run nginx -t on the whole config before a reload handler, and expose the template path as a default for teams that need their own. We once lost rate limiting during a ticket sale because of exactly that fallback.

The strong answer shows the search path, the safety steps and a real incident, which is what separates someone who has used roles in production.

---

## 11. Try This Today

All of this runs on your laptop or a free tier VM, against localhost, in about 25 minutes.

- **Create the role:** `ansible-galaxy role init roles/demo_web`, then add `templates/etc/demo/app.conf.j2` with a loop over a list from `defaults/main.yml`.
- **Render locally:** point `dest` at a folder in `/tmp` and run the role with `ansible_connection=local`.
- **Watch the search path:** rename the template and read the *Searched in* list in the error.
- **Reproduce the trap:** put a different file with the same name in the playbook's `templates/` folder and see it used without any error.
- **Add the header:** add the `template_fullpath | relpath(playbook_dir)` comment line and run with `--check --diff` to see the change.

---

## 12. Key Takeaways

- A role's `.j2` files belong in its own `templates/` folder, referenced by a path relative to that folder.
- Ansible searches the role first and the playbook folders last, so a missing role template can be replaced silently.
- Mirror destination paths, add a source header and keep one template per output file.
- Use `validate` for complete files, a full `nginx -t` before reloads for snippets, and handlers for reloads.
- Let teams bring their own template through a default holding the path, never by editing the shared role.
- Next up is **Files**, which covers the role's `files` folder for static content that is copied byte for byte with no rendering.
