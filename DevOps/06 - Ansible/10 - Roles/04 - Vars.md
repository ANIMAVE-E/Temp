# Vars

*Ansible › Roles*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-vars

Esha was a DevOps engineer at a company in Bhubaneswar that ran exam results portals for state education boards. The results site ran on 16 Apache servers behind a load balancer: 10 on Ubuntu 24.04 and 6 on Rocky Linux 9, because one board's data centre only allowed RHEL family systems. All 16 were built by one Ansible role called `apache`, and every setting in it, including the package name, service name and config folder, lived in `defaults/main.yml`.

Two weeks before results day, a teammate added `apache_conf_dir: /etc/apache2` to `group_vars/all.yml` so a log shipping role could find the Apache config. It looked harmless. On the six Rocky servers it quietly overrode the role's own value, so the results virtual host was written into `/etc/apache2`, a folder that `httpd` never reads. The load balancer only checked that port 80 was open, so all six stayed in the pool. When results went live at 11 AM, about 3.2 lakh students arrived and roughly one request in three got a 404 page for 35 minutes. The role was fine. The variables were in the wrong folder.

![Map of this topic. A black header node says Vars and points to six parts. What role vars are, high priority constants. defaults or vars, the deciding question. Where vars sit, above group_vars. OS specific values with include_vars and first_found. Naming and visibility, the double underscore prefix and leaks. And interview questions, what they really ask.](../images/ansible-vars/1796032766323-837123526.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Role Vars Are

> 💡 **In one line**
> 
> Role vars are the variables in a role's `vars/main.yml` and any other files the role loads from its `vars` folder: values the role needs to work correctly, such as package names, service names and paths, placed at a high precedence so that inventory settings cannot accidentally change them.

In the previous topic, defaults were the role's public settings, kept at the lowest precedence so anyone could change them. Role vars are the opposite. They are the role's internal wiring. A user of the role should not need to know they exist, and a stray value in `group_vars` should not be able to bend them.

Ansible loads `vars/main.yml` automatically when the role runs. Other files in the same folder, like `vars/RedHat.yml`, are loaded only when a task asks for them, which is exactly what makes them useful for operating system differences.

---

## 2. defaults or vars: The Deciding Question

Ask one question about every variable: *should a user of this role ever change it?* If yes, it goes in defaults. If changing it would only break the role, it goes in vars.

|  | defaults/main.yml | vars/main.yml |
|---|---|---|
| Purpose | Settings users tune | Constants the role depends on |
| Precedence | Lowest of all | Above inventory and play vars |
| group_vars and host_vars | Override it | Are ignored for that name |
| Typical examples | Port, server name, memory limit | Package and service names, config paths |
| What a wrong value does | Changes behaviour on purpose | Breaks the role, so it should not be easy |

Esha's original role put everything in defaults. `apache_listen_port` belonged there. `apache_conf_dir` did not, because there is exactly one correct answer for each operating system and no team has a reason to choose a different one.

---

## 3. Where Role Vars Sit in Precedence

![A simplified precedence order, lowest to highest, in two rows. Row one, left to right: role defaults, the lowest of all. Inventory vars, group_vars and host_vars. Play vars, vars and vars_files. Row two continues: role vars in vars/main.yml, in yellow. Task vars and include_vars, loaded while running. Role params and -e, highest of all, in black.](../images/ansible-vars/1796032767152-653883816.png)

*Role vars beat everything in the inventory and the play. Only values set closer to the task, role params and extra vars beat them.*

You can prove this with one variable. Put `apache_log_format: combined` in the role's `vars/main.yml` and `apache_log_format: json` in `group_vars/web.yml`, then print it from a task in the role. On ansible-core 2.21 the output is:

```plaintext
TASK [apache : Show log format] ************************************************
ok: [res-web-01] => {
    "msg": "log=combined"
}
```

The inventory value lost. That is the whole point of role vars, and also why they are a trap when you put a user setting there by mistake: the user changes `group_vars`, the play runs green, and nothing happens.

> **Note**
> 
> Role params beat role vars. If a playbook calls `- role: apache` with `apache_log_format: json` written under it, or passes it in `vars:` on an `include_role` task, the role sees `json`. So role vars are hard to override by accident, but still possible on purpose.

---

## 4. What Belongs in vars/main.yml

Keep `vars/main.yml` short. It holds values that are the same on every system and that the role's logic depends on.

```yaml
__apache_supported_families:
  - Debian
  - RedHat
__apache_vhost_file: results-portal.conf
```

*roles/apache/vars/main.yml*

- **__apache_supported_families:** the list a guard task checks before doing anything, so the role fails clearly on an unsupported system instead of half configuring it.
- **__apache_vhost_file:** the file name the role creates. Monitoring and cleanup tasks inside the role refer to it, so it must never differ between runs.

The user settings stayed in `defaults/main.yml`: `apache_listen_port`, `apache_server_name`, `apache_document_root` and `apache_server_admin`. Each board's team can change those freely in `group_vars`.

---

## 5. OS Specific Values With include_vars

The six values that differ between Ubuntu and Rocky Linux each got their own file in the `vars` folder, one per OS family.

```yaml
__apache_packages:
  - apache2
__apache_service: apache2
__apache_vhost_dir: /etc/apache2/sites-enabled
__apache_log_dir: /var/log/apache2
__apache_user: www-data
```

*roles/apache/vars/Debian.yml, used by Ubuntu and Debian.*

```yaml
__apache_packages:
  - httpd
  - mod_ssl
__apache_service: httpd
__apache_vhost_dir: /etc/httpd/conf.d
__apache_log_dir: /var/log/httpd
__apache_user: apache
```

*roles/apache/vars/RedHat.yml, used by Rocky Linux, AlmaLinux and RHEL.*

The first tasks of the role check the platform and load the right file:

```yaml
- name: Stop on unsupported systems
  ansible.builtin.assert:
    that: ansible_facts['os_family'] in __apache_supported_families
    fail_msg: "Supported: {{ __apache_supported_families | join(', ') }}, got {{ ansible_facts['os_family'] }}"

- name: Load OS specific variables
  ansible.builtin.include_vars: "{{ lookup('ansible.builtin.first_found', apache_os_files) }}"
  vars:
    apache_os_files:
      files:
        - "{{ ansible_facts['distribution'] }}-{{ ansible_facts['distribution_major_version'] }}.yml"
        - "{{ ansible_facts['os_family'] }}.yml"
      paths:
        - "{{ role_path }}/vars"

- name: Install Apache
  ansible.builtin.package:
    name: "{{ __apache_packages }}"
    state: present

- name: Deploy results portal vhost
  ansible.builtin.template:
    src: vhost.conf.j2
    dest: "{{ __apache_vhost_dir }}/{{ __apache_vhost_file }}"
    owner: root
    group: root
    mode: "0644"
  notify: Reload apache
```

*roles/apache/tasks/main.yml, the first four tasks.*

- **first_found:** tries each file name in order and returns the first one that exists. A Rocky 9 server looks for `Rocky-9.yml` first, which lets you add a version specific file later, then falls back to `RedHat.yml`.
- **role_path:** a magic variable holding the role's own folder, so the lookup works wherever the role is installed.
- **include_vars:** loads the file at run time. Its precedence is even higher than `vars/main.yml`, so a `group_vars` value with the same name cannot replace it.

![Loading OS specific values, in two rows. Row one, left to right: gather facts, which reports Rocky, RedHat and version 9. first_found picks Rocky-9.yml or RedHat.yml, in yellow. include_vars loads the values. Row two continues: the tasks use them, httpd and the conf.d folder. The result, in black: the right files per OS, so Ubuntu and Rocky both work.](../images/ansible-vars/1796032767943-108543326.png)

*Facts pick the file, the file supplies the values, the tasks stay the same for every OS.*

With `gather_facts` on, a debug task after the include shows each host getting its own values. This is from Esha's staging run with one server of each type; your host names will differ.

```plaintext
TASK [apache : Show OS values] *************************************************
ok: [res-web-01] => {
    "msg": "Ubuntu 24: service=apache2 vhost_dir=/etc/apache2/sites-enabled"
}
ok: [res-web-11] => {
    "msg": "Rocky 9: service=httpd vhost_dir=/etc/httpd/conf.d"
}
```

---

## 6. Naming and Visibility

Two habits make role vars safe in a big project.

#### Mark internal names

Many community roles start internal variables with two underscores and the role name, like `__apache_service`. Ansible gives the prefix no special meaning. It is a signal to people: this is not a setting, do not set it in your inventory. Public settings keep the plain `apache_` prefix.

#### Know that role vars can leak

When a play lists roles under the `roles:` keyword, or uses `import_role`, the role's vars and defaults are added to the play. A role that runs later can see them, and they still outrank its `group_vars`. In Esha's test, a `monitor` role listed after `apache` printed `log=combined` from the apache role, not the `json` set in `group_vars`.

```plaintext
TASK [monitor : Show log format] ***********************************************
ok: [res-web-01] => {
    "msg": "monitor sees log=combined"
}
```

- **include_role:** keeps the role's variables to itself by default. Set `public: true` only when later tasks truly need them.
- **private_role_vars:** setting `private_role_vars = True` under `[defaults]` in `ansible.cfg` stops imported roles from publishing their vars to the rest of the play.
- **Unique names:** the simplest protection. Two roles cannot clash on `__apache_service` and `__nginx_service`.

> 💡 **Why the leak matters**
> 
> A generic name like `service_name` in one role's vars can silently replace the same name in the next role, even though that role set it in its own defaults. Prefix every name with the role and the problem disappears.

---

## 7. Esha's Results Day, Replayed Properly

1. **Sort every variable:** Esha listed all 14 role variables and asked the deciding question for each. Four stayed in defaults.
2. **Create OS files:** package, service, config folder, log folder and user moved to `vars/Debian.yml` and `vars/RedHat.yml` with the `__apache_` prefix.
3. **Add the guard:** the assert task stops the role on any OS family it does not support.
4. **Clean the inventory:** `apache_conf_dir` was removed from `group_vars/all.yml`. The log shipping role got its own variable.
5. **Prove it:** Esha put `__apache_vhost_dir: /etc/apache2/sites-enabled` in a test `group_vars` file on purpose. Rocky servers still used `/etc/httpd/conf.d`.
6. **Fix the health check:** the load balancer now requests `/results/health` instead of only checking port 80.

Then a check on a Rocky server after the rollout:

```bash
sudo httpd -S 2>/dev/null | grep results
curl -s -o /dev/null -w '%{http_code}\n' http://localhost/results/health
```

```plaintext
*:80                   results.example.in (/etc/httpd/conf.d/results-portal.conf:1)
200
```

For the next board's results, all 16 servers served the same page, and the 404 count stayed at zero.

---

## 8. Common Myths

**✅ Pros**

- Reality: group_vars and host_vars cannot override a name set in role vars.
- Reality: role params and -e still beat role vars, so they are firm, not locked.
- Reality: imported role vars can be seen by roles that run later in the play.
- Reality: OS specific files in vars/ load only when a task includes them.

**❌ Cons**

- Myth: vars/main.yml is just another place for defaults.
- Myth: role vars can never be changed by anyone.
- Myth: a role's vars stay inside that role.
- Myth: every file in vars/ is loaded automatically.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| User settings in vars/main.yml | Teams set group_vars and nothing changes | Keep tunable values in defaults |
| OS paths in defaults | One inventory line breaks a whole OS family | Put them in vars/<family>.yml |
| Generic names like service_name | One role's vars leak into the next role | Prefix with the role, like __apache_service |
| No fallback in first_found | A new distro fails with no file found | End the list with the os_family file |
| Using facts with facts off | first_found cannot build the file names | Keep gather_facts on for this role |
| Secrets in vars/main.yml | Passwords are committed with the role | Keep secrets in Vault in the inventory |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| defaults vs vars in a role? | Lowest versus high precedence; user settings versus internal constants |
| Can group_vars override role vars? | No; role params, task vars, include_vars, set_fact and -e can |
| How do you support Ubuntu and RHEL in one role? | OS files in vars/, include_vars with first_found on facts, same tasks |
| What is the __ prefix on role variables? | A naming convention for internal values, not an Ansible feature |
| Do role vars leak into other roles? | Yes with roles: or import_role; include_role keeps them private unless public |

#### A weak answer and a strong one

> vars has higher priority than defaults, so I use vars for important variables.

> defaults hold what users should change and sit at the lowest precedence. vars hold what the role needs to work, like package names and paths, and sit above inventory and play vars, so group_vars cannot bend them. For multi OS roles I keep vars/Debian.yml and vars/RedHat.yml and load them with include_vars and first_found. We once had an Apache config path in defaults, one line in group_vars/all broke all our Rocky servers, and moving it to vars fixed that for good.

The strong answer gives the rule, a real design pattern and a failure the candidate actually saw.

---

## 11. Try This Today

You need Ansible on a laptop or a free tier VM. Everything runs against localhost and takes about 20 minutes.

- **Make a role:** `ansible-galaxy role init roles/web`, then add `web_log_format: combined` to `vars/main.yml`.
- **Try to override it:** set `web_log_format: json` in `group_vars/all.yml`, print it from a role task, and see that vars wins.
- **Beat it on purpose:** call the role as `- role: web` with `web_log_format: json` under it, then try `-e`.
- **Add OS files:** create `vars/Debian.yml`, `vars/RedHat.yml` and a file named after your own `ansible_facts['os_family']`, and load them with `first_found`.
- **See the leak:** add a second role after `web` under `roles:` that prints `web_log_format`, then switch to `include_role` and compare.

---

## 12. Key Takeaways

- Role vars live in `vars/main.yml` and sit above inventory and play vars, so group_vars and host_vars cannot override them.
- Use defaults for settings users change and vars for constants the role depends on.
- Put OS specific names and paths in `vars/<family>.yml` and load them with `include_vars` and `first_found`.
- Role params and `-e` still beat role vars, so they are firm rather than locked.
- Prefix every name with the role, and use `__` for internal values, because imported role vars are visible to later roles.
- Next up is **Templates**, which shows how a role's own `templates` folder turns these defaults and vars into real config files on every server.
