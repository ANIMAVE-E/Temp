# Role Reusability

*Ansible › Best Practices*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-role-reusability

Charvi worked on the platform team of a payroll SaaS company in Hyderabad. Seven product teams ran their own services, and every one of them put nginx in front of their app. Two years earlier someone had written a decent nginx role. Each team copied it into their repo and edited it: one changed the port in the template, one hardcoded a domain, one added a TLS block straight into the tasks. By 2026 there were seven nginx roles with the same name and seven different behaviours.

Then a security audit arrived. The client wanted TLS 1.0 and 1.1 switched off on every public endpoint within a week. Charvi had to patch seven copies, each with its own quirks. It took 9 working days, two teams missed the change, and the auditor flagged 23 servers still accepting old protocols. The fix itself was one line. Finding and testing it in seven places was the real cost.

Charvi set a goal: one nginx role, written once, tested once, used by every team without editing a single line inside it. This topic is how to write roles like that.

![Map of this topic. A black header node, Role Reusability, points to six parts. What makes a role reusable, no project baked in, in yellow. defaults versus vars, the tunable surface, in yellow. argument_specs, fail fast on bad input. Many operating systems, one role for Ubuntu and RHEL. Versioned sharing, Git tags and requirements.yml. Interview questions, what they really ask, in grey.](../images/ansible-role-reusability/1796032363782-606905109.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Makes a Role Reusable

> 💡 **In one line**
> 
> A reusable role does one job, takes every project specific value as a variable with a safe default, checks its inputs, works on the operating systems it claims to support and is shared by version, so any team can use it without editing the role itself.

The test is simple. If a team has to open the role's tasks or templates to make it fit their project, the role is not reusable. They should only ever set variables. Here is the kind of task Charvi found in the old copies.

```yaml
- name: Render payroll site configuration
  ansible.builtin.template:
    src: payroll.conf.j2
    dest: /etc/nginx/conf.d/payroll.conf
    mode: "0644"
```

*Hardcoded. The file name, path and template only make sense for one team.*

```yaml
- name: Render nginx site configuration
  ansible.builtin.template:
    src: site.conf.j2
    dest: "{{ nginx_conf_dir }}/{{ nginx_site_name }}.conf"
    owner: root
    group: root
    mode: "0644"
  notify: Reload nginx
```

*Reusable. The team supplies the site name, and the role works out the folder for the operating system.*

Signs a role is not reusable yet: literal domains or IP addresses in tasks, one team's name in file names, a `hosts:` line copied into the role, settings people change by editing `vars/main.yml`, and a role that also installs the database, the app and monitoring all at once.

---

## 2. defaults Versus vars: The Tunable Surface

Roles have two variable folders, and mixing them up is the most common reason a role cannot be customised.

| Folder | Priority | Use it for |
|---|---|---|
| defaults/main.yml | Lowest of all variables | Every value a user may want to change, with a safe default |
| vars/main.yml | Higher than inventory group_vars and play vars | Internal constants the user should not change |
| vars/Debian.yml, vars/RedHat.yml | Same as role vars once loaded | Operating system differences like package names and users |
| Role params at the call site | Higher than role vars | Values one specific play needs |

Because `vars/main.yml` beats inventory `group_vars`, putting a tunable like a port there means a team cannot override it from their inventory. They end up editing the role, and the copy problem starts again.

```yaml
---
nginx_listen_port: 80
nginx_worker_connections: 1024
nginx_upstreams: []
nginx_tls_enabled: false
nginx_tls_protocols: TLSv1.2 TLSv1.3
```

*roles/nginx/defaults/main.yml. Every value is prefixed with the role name and has a safe default.*

![How a value reaches the role, in two rows. First row: role defaults, lowest priority, then inventory group_vars with team values, then role params set at the call site, in yellow. Second row: argument_specs, which checks types, in yellow, then tasks run with the final values, then server done, the same role for any team, in black.](../images/ansible-role-reusability/1796032364516-246595018.png)

*Safe defaults at the bottom, team values on top, and a check before any task runs.*

---

## 3. Validate Inputs With argument_specs

A reusable role should fail in the first second with a clear message, not halfway through with a broken nginx config. Since ansible-core 2.11 a role can describe its inputs in `meta/argument_specs.yml`, and Ansible checks them before the first task.

```yaml
---
argument_specs:
  main:
    short_description: Install nginx and configure one reverse proxy site
    options:
      nginx_site_name:
        type: str
        required: true
        description: File name for the site config, usually the service name.
      nginx_server_name:
        type: str
        required: true
        description: Domain the site answers on.
      nginx_listen_port:
        type: int
        default: 80
        description: Port nginx listens on.
      nginx_upstreams:
        type: list
        elements: str
        default: []
        description: Backend addresses in host:port form.
```

*roles/nginx/meta/argument_specs.yml. The entry point main matches tasks/main.yml.*

When the attendance team forgot the site name and typed `eighty` for the port, the run stopped at once. This is trimmed output from ansible-core 2.21; the exact wording varies a little between versions.

```plaintext
TASK [nginx : Validating arguments against arg spec 'main' - Install nginx and configure one reverse proxy site] ***
fatal: [att-web-01]: FAILED! => {"argument_errors": ["missing required arguments: nginx_site_name", "argument 'nginx_listen_port' is of type str and we were unable to convert to int: \"'eighty'\" cannot be converted to an int"], "changed": false, ...}

PLAY RECAP *********************************************************************
att-web-01                 : ok=0    changed=0    unreachable=0    failed=1    skipped=0    rescued=0    ignored=0
```

The same file doubles as documentation. `ansible-doc -t role -r roles nginx` prints every option with its type and default, so teams never have to read the tasks to learn how to call the role.

---

## 4. One Role, Many Operating Systems

Two of Charvi's teams ran Ubuntu 24.04 and one ran Rocky Linux 9. Instead of two roles, the differences go into small vars files that load by OS family.

```yaml
---
nginx_user: www-data
nginx_conf_dir: /etc/nginx/conf.d
```

*roles/nginx/vars/Debian.yml*

```yaml
---
nginx_user: nginx
nginx_conf_dir: /etc/nginx/conf.d
```

*roles/nginx/vars/RedHat.yml*

```yaml
- name: Load OS specific variables for nginx
  ansible.builtin.include_vars: "{{ ansible_facts['os_family'] }}.yml"

- name: Install nginx package
  ansible.builtin.package:
    name: nginx
    state: present
```

*The first tasks in roles/nginx/tasks/main.yml. Inside a role, include_vars looks in the role's vars folder.*

Using `ansible.builtin.package` instead of `apt` or `dnf` keeps the install task the same on both families. List the supported platforms in `meta/main.yml` so nobody assumes the role works on Alpine or Windows when it was never tested there.

> **Note**
> 
> Keep a role focused. An nginx role configures nginx. If the payroll app also needs Redis, that is a separate redis role the playbook lists next to it. Small roles combine; one giant role fits only the project that wrote it.

---

## 5. Share Roles by Version, Not by Copy

Charvi moved the role into its own Git repo, `ansible-role-nginx`, and tagged releases. Each team lists the version it wants in `roles/requirements.yml`.

```yaml
roles:
  - name: nginx
    src: https://gitlab.example.in/platform/ansible-role-nginx.git
    scm: git
    version: v2.4.0
```

*roles/requirements.yml in each team's project*

```bash
ansible-galaxy role install -r roles/requirements.yml -p roles/ --force
```

*`-p` installs into the project roles folder. `--force` replaces an older installed version.*

```plaintext
Starting galaxy role install process
- changing role nginx from v2.3.0 to v2.4.0
- extracting nginx to /home/charvi/payroll-infra/roles/nginx
- nginx (v2.4.0) was installed successfully
```

A typical install looks like this; your paths will differ. The team's playbook then only sets values.

```yaml
- name: Configure payroll proxy
  hosts: payroll_web
  become: true
  roles:
    - role: nginx
      vars:
        nginx_site_name: payroll
        nginx_server_name: payroll.example.in
        nginx_upstreams:
          - 10.20.1.11:8080
          - 10.20.1.12:8080
```

![Flow of sharing a role in two rows. First row: the role repo, ansible-role-nginx, then a Git tag v2.4.0 after tests pass, in yellow, then requirements.yml where each team pins a version. Second row: ansible-galaxy install into the project roles folder, then the team playbook that sets its own variables, then one tested role used by 7 teams with zero copies, in black.](../images/ansible-role-reusability/1796032365384-913898861.png)

*The role changes in one place, and each team upgrades by changing one version line.*

For many related roles, the next step is an Ansible collection with its own version. Roles inside a collection are called by their full name, such as `platform.web.nginx`. Either way, test the role with Molecule or at least a CI job that runs it against fresh containers for each supported OS before every tag.

---

## 6. Copied Roles Versus a Reusable Role

|  | Copied and edited per team | One reusable versioned role |
|---|---|---|
| Fixing a security issue | Patch every copy by hand | Release a new tag, teams bump one line |
| Knowing what is deployed | Read each repo's edited tasks | Read the pinned version |
| Customising | Edit tasks and templates | Set documented variables |
| Bad input | Fails late with a broken config | argument_specs stops it before any change |
| Testing | Each copy tested differently or not at all | Tested once in CI for every supported OS |

---

## 7. Charvi's Rollout

1. **Diff the copies:** compared all seven roles and listed every real difference: port, domain, TLS, upstreams.
2. **Turn differences into variables:** each one became a prefixed variable in `defaults/main.yml`.
3. **Add argument_specs:** required inputs and types for every option.
4. **Support both OS families:** `vars/Debian.yml` and `vars/RedHat.yml`, tested in CI on Ubuntu 24.04 and Rocky Linux 9 containers.
5. **Tag and publish:** released v2.3.0, then moved one team at a time from its copy to `requirements.yml`.
6. **Delete the copies:** once a team ran clean with the shared role, its old copy was removed from Git.

> 💡 **The payoff**
> 
> Three months later a new audit asked for HTTP Strict Transport Security headers. Charvi added one template line and a variable, tagged v2.4.0, and all seven teams bumped their version within 2 days. The rescan showed zero flagged servers.

---

## 8. Common Myths

**✅ Pros**

- Reality: reuse comes from variables and defaults, not from copying files around.
- Reality: a small focused role is easier to reuse than one that does everything.
- Reality: argument_specs gives a role a clear contract and doubles as documentation.
- Reality: pinning versions lets teams upgrade on their own schedule without surprises.

**❌ Cons**

- Myth: copying a role into each repo is the same as reusing it.
- Myth: one big role covering every case is the most reusable design.
- Myth: documentation for a role is optional because people can read the tasks.
- Myth: always installing the latest commit of a shared role keeps everyone safest.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Tunables in vars/main.yml | Inventory values cannot override them | Put tunables in defaults/main.yml |
| Unprefixed names like port | Two roles in one play clash on the same variable | Prefix with the role name: nginx_port |
| Using apt directly in a cross platform role | Fails on RHEL family hosts | Use ansible.builtin.package and OS vars files |
| Installing a shared role from the main branch | An untested change reaches production | Pin a Git tag in requirements.yml |
| Many dependencies in meta/main.yml | Hidden roles run that the caller did not expect | List roles explicitly in the playbook |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What makes an Ansible role reusable? | Single purpose, prefixed variables with defaults, no hardcoded project values, input checks |
| defaults versus vars in a role? | defaults is lowest priority and overridable; vars is higher and meant for constants |
| How do you validate role inputs? | meta/argument_specs.yml, checked before tasks run |
| How do you share roles across teams? | Own repo or collection, Git tags, requirements.yml with a pinned version |
| How do you support Ubuntu and RHEL in one role? | Vars files per os_family, the package module, tested in CI |

#### A weak answer and a strong one

> I make roles reusable by putting them in a shared folder so other people can copy them.

> A reusable role does one job and exposes every project value as a prefixed variable in defaults with a safe default. It validates inputs with argument_specs, handles OS differences in vars files per family, and is tested in CI on each supported OS. Teams pin a tagged version in requirements.yml. When we did this for nginx, a security fix that once took 9 days across seven copies shipped to every team in 2 days.

The strong answer covers design, validation, testing and versioning, and backs it with a measured result.

---

## 11. Try This Today

All of this runs on your laptop with no servers and no cloud account.

- **Create:** a role with `ansible-galaxy role init --init-path roles nginx` and move two hardcoded values into `defaults/main.yml`.
- **Contract:** add `meta/argument_specs.yml` with one required string and one integer option.
- **Break it:** call the role from a playbook on `localhost` with `gather_facts: false`, leave out the required option and pass a word for the integer. Read the validation error.
- **Document:** run `ansible-doc -t role -r roles nginx` and see your options listed.
- **Lint:** install `ansible-lint` and run it on the role until it reports zero failures.

---

## 12. Key Takeaways

- A reusable role is used by setting variables, never by editing its files.
- Put tunables in defaults with role prefixed names; keep vars for constants and OS differences.
- meta/argument_specs.yml stops bad input before any change and documents the role.
- Share roles from their own repo or collection, pinned by Git tag in requirements.yml.
- Small focused roles combine well; giant roles fit only the project that wrote them.
- Next up is **Naming Conventions**, which covers how to name roles, variables, tasks and files so a large Ansible codebase stays searchable and clash free.
