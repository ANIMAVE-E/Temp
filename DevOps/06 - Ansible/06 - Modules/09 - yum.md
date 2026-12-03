# yum

*Ansible › Modules*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-yum

Aadhya was the platform engineer at a lending company in Chennai. The loan platform ran on 96 Rocky Linux 9 servers, plus 22 old CentOS 7 machines that still ran the nightly interest batch. The Ansible control node was a CentOS 7 jump box with Ansible 2.9 on it, and it was finally being retired. Aadhya built a new control node on Rocky 9 with ansible-core 2.21, copied the repository over and pointed the nightly jobs at it.

The first night looked half fine. Every role still used `yum:` tasks, and on the 96 Rocky servers they all passed. On all 22 CentOS 7 servers the play died at *Gathering Facts*. That mattered, because one of the nightly jobs built the installed package sheet for the RBI IT audit, and the auditors were arriving in five days with a list of 118 servers. A teammate suggested swapping every yum task for `shell: yum install -y`. Aadhya was not sure why the Rocky hosts worked, why CentOS failed, or whether that swap would help at all. The answer is in what the `yum` module actually is in 2026.

![Map of this topic. A black header node says The yum module and points to six parts. What yum is today, a name that points to dnf, shown in yellow. The redirect, what really runs. Where it breaks, CentOS 7 and Amazon Linux 2. yum_repository, still alive and useful, shown in yellow. Aadhya's audit week, done properly. And interview questions, what they really ask, in grey.](../images/ansible-yum/1796032701615-786867996.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the yum Module Is Today

> 💡 **In one line**
> 
> In ansible-core 2.17 and later, `ansible.builtin.yum` is only a name: Ansible redirects every yum task to the `ansible.builtin.dnf` action, so old playbooks keep working on dnf based systems, while hosts that still have the real yum 3 tool cannot be managed by it at all.

For years yum was the package manager on Red Hat systems, and Ansible had a yum module that talked to it. Red Hat moved to DNF in RHEL 8, and kept a `yum` command that simply runs dnf. Ansible followed. The real yum backend was removed in ansible-core 2.17, because the libraries it needed were not available for any Python version that ansible-core still supports.

So when you read `yum:` in a playbook today, read it as `dnf:`. Everything from the dnf topic applies: `state`, idempotency, `security`, `exclude` and check mode.

> yum is still the word on the box. dnf is what runs.

---

## 2. Where yum Lives in 2026

| System | What the yum command is | Module that fits |
|---|---|---|
| CentOS 7, RHEL 7, Amazon Linux 2 | Real yum 3 on Python 2 | yum, only with ansible-core 2.16 or older |
| RHEL 8, Rocky 8, Alma 8 | A link to dnf 4 | dnf, but dnf here runs on Python 3.6, so check your ansible-core release |
| RHEL 9 and 10, Rocky, Alma | A link to dnf | dnf |
| Amazon Linux 2023 | A link to dnf | dnf |
| Fedora 41 and later | A link to dnf5 | dnf, which hands off to dnf5 |

CentOS 7 reached end of life in June 2024, and Amazon Linux 2 reached end of support on 30 June 2026. Any yum 3 host you still run is a migration project, not a long term target.

You can see the link yourself on a Rocky Linux 9 server:

```bash
readlink -f /usr/bin/yum
rpm -qf /usr/bin/yum
```

```plaintext
/usr/bin/dnf-3
yum-4.14.0-17.el9.noarch
```

Even the `yum` package on Rocky 9 is built from the dnf project. Your exact version will differ.

---

## 3. What Runs When a Playbook Says yum

Here is a task straight from Aadhya's old role.

```yaml
- name: Legacy payments base role
  hosts: payments
  become: true
  tasks:
    - name: Install base tools the old way
      ansible.builtin.yum:
        name:
          - git
          - chrony
          - nfs-utils
        state: present
```

*legacy.yml. Nothing in this file is wrong. It just does not do what its name says.*

Run it with `-vv` and the redirect shows up near the top of the output. This is from ansible-core 2.21 against a Rocky 9 host, trimmed.

```bash
ansible-playbook -i prod.ini legacy.yml -vv
```

```plaintext
redirecting (type: action) ansible.builtin.yum to ansible.builtin.dnf

TASK [Install base tools the old way] ******************************************
ok: [pay-rk-01] => {"changed": false, "msg": "Nothing to do", "rc": 0, "results": []}
```

![What runs when a task says yum, top to bottom. The task says yum with name git and state present. It is redirected to dnf, an action plugin with no yum code, shown in yellow. The plugin reads the pkg_mgr fact, which can be dnf, dnf5 or yum. If it is dnf or dnf5, the dnf backend runs on Rocky, RHEL 9 or Amazon Linux 2023, shown in black. If it is yum on an old host, the task fails because no yum backend is left, shown in grey.](../images/ansible-yum/1796032702641-396797922.png)

*The yum name survives only as a redirect. On a host whose package manager really is yum 3, there is nothing left to call.*

> **Note**
> 
> `use_backend: yum` in an old task now means the same as `auto`, and `yum4` means dnf. They are kept so old syntax still parses.

---

## 4. Old yum Tasks That Still Work

The yum and dnf modules always shared one argument list, so most old tasks run unchanged on dnf hosts. The old state names `installed` and `removed` are still accepted as aliases.

```yaml
- name: Old yum tasks that still run on Rocky 9
  hosts: payments
  become: true
  tasks:
    - name: Install with the old installed alias
      ansible.builtin.yum:
        name: httpd
        state: installed

    - name: Security errata only, JDK excluded
      ansible.builtin.yum:
        name: "*"
        state: latest
        security: true
        exclude:
          - java-17-openjdk*

    - name: List installed kernels for the audit sheet
      ansible.builtin.yum:
        list: kernel
      register: kernels
```

*compat.yml. All three tasks are executed by the dnf module.*

- **state: installed:** an alias of present. `removed` is an alias of absent.
- **security and exclude:** work exactly as in the dnf topic, because dnf is what runs.
- **list:** returns package details without changing anything. It always reports ok, so it is not idempotent in the usual sense; it is a query.

---

## 5. Where It Breaks

The redirect only helps when dnf exists on the target. On a yum 3 host there are two walls, one after the other.

| Wall | Why it fails | What you see |
|---|---|---|
| Python on the target | ansible-core 2.21 needs Python 3.9 or newer on managed nodes; CentOS 7 ships Python 2.7 | Gathering Facts fails before any task runs |
| No yum backend | pkg_mgr is yum, and the yum module code is gone | Could not find a dnf module backend |
| Old option names | Options that only the old yum module had are rejected | Unsupported parameters error |

This is what the 22 CentOS 7 hosts printed that first night, trimmed; the full result lists the module's Python error underneath.

```plaintext
TASK [Gathering Facts] *********************************************************
fatal: [loan-c7-01]: FAILED! => {"changed": false, "msg": "The following modules failed to execute: ansible.legacy.setup."}
```

That also answers the teammate's idea. Switching yum tasks to `shell` does not help, because the shell module also needs Python on the target. Only the `raw` module runs without Python, and it gives up everything that makes Ansible useful, so it is fine for a read only query and nothing else.

---

## 6. yum_repository Is Very Much Alive

One yum named module is not a leftover. `ansible.builtin.yum_repository` writes `.repo` files into `/etc/yum.repos.d`, and dnf reads that same directory and format. It is the normal way to add repositories on Rocky 9, RHEL 10 and Amazon Linux 2023.

```yaml
- name: Repositories on Rocky 9 payments servers
  hosts: payments
  become: true
  tasks:
    - name: Add EPEL 9 as a repo file
      ansible.builtin.yum_repository:
        name: epel
        description: Extra Packages for Enterprise Linux 9
        metalink: https://mirrors.fedoraproject.org/metalink?repo=epel-9&arch=$basearch
        gpgcheck: true
        gpgkey: https://dl.fedoraproject.org/pub/epel/RPM-GPG-KEY-EPEL-9
        enabled: true

    - name: Install htop from the new repo
      ansible.builtin.dnf:
        name: htop
        state: present
        update_cache: true
```

*repo.yml. `name` is the repo id; `description` becomes the name line in the file.*

The file it writes, `/etc/yum.repos.d/epel.repo`, looks like this:

```plaintext
[epel]
enabled = 1
gpgcheck = 1
gpgkey = https://dl.fedoraproject.org/pub/epel/RPM-GPG-KEY-EPEL-9
metalink = https://mirrors.fedoraproject.org/metalink?repo=epel-9&arch=$basearch
name = Extra Packages for Enterprise Linux 9
```

A few options that only mattered to old yum, such as `keepalive` and `http_caching`, are deprecated in current ansible-core because dnf ignores them. If ansible-lint or a run warns about them, delete them.

---

## 7. Migrating yum Tasks to dnf

Renaming is cheap and makes playbooks honest. Start by finding every yum task in the repository. This script only reads files.

```bash
#!/usr/bin/env bash
set -euo pipefail

repo_dir="${1:-.}"

grep -rnE '^\s*-?\s*(ansible\.builtin\.)?yum:' \
  --include='*.yml' --include='*.yaml' "$repo_dir" || echo "No yum tasks found"
```

*find-yum.sh. It matches yum: and ansible.builtin.yum: but not yum_repository.*

```plaintext
roles/base/tasks/main.yml:12:    ansible.builtin.yum:
roles/base/tasks/main.yml:31:    yum:
roles/audit/tasks/main.yml:8:    ansible.builtin.yum:
playbooks/patch.yml:19:      yum:
```

Here is the base role after the rename. The options did not change, only the module name, and the audit task now uses `package_facts`.

```yaml
- name: Payments base role after migration
  hosts: payments
  become: true
  tasks:
    - name: Install base tools
      ansible.builtin.dnf:
        name:
          - git
          - chrony
          - nfs-utils
        state: present

    - name: Record installed packages for the audit
      ansible.builtin.package_facts:
        manager: rpm
```

*migrated.yml*

![Migration plan in two rows. First row, left to right: find yum tasks by grepping the repo. Rename them to dnf, since the same options work, shown in yellow. Dry run with check and diff on staging. Second row: old CentOS 7 hosts move to their own inventory. A bridge virtual environment with ansible-core 2.16 manages them for now, shown in yellow. Final step in black: rebuild them on Rocky 9, then delete the bridge.](../images/ansible-yum/1796032703666-162232341.png)

*Modern hosts get renamed tasks. Old hosts get a short lived bridge and a rebuild date.*

---

## 8. Aadhya's Audit Week, Done Properly

1. **Audit sheet first:** a small play with `gather_facts: false` ran `ansible.builtin.raw: rpm -qa --qf '%{NAME} %{VERSION}-%{RELEASE}\n'` on the 22 CentOS 7 hosts. raw needs no Python, so the sheet had all 118 servers by the next morning.
2. **Split the inventory:** the CentOS 7 machines moved into a `legacy_c7` inventory that the new control node never touches.
3. **A bridge, with an end date:** a separate virtual environment, `python3.11 -m venv ~/venvs/core216` then `pip install "ansible-core==2.16.*"`, runs only against legacy_c7. Version 2.16 still has the real yum backend and Python 2.7 target support, but it is past end of life, so the bridge had a delete date.
4. **Rename on modern hosts:** find-yum.sh listed 41 yum tasks, all became dnf, and `--check --diff` on staging showed zero changes.
5. **Rebuild:** the interest batch moved to Rocky 9 over eight weeks, and the bridge venv was deleted on the day the last CentOS 7 server was switched off.

> 💡 **What changed**
> 
> Aadhya stopped treating yum as a module and started treating it as a host problem. On modern systems it was only a name to rename. On yum 3 systems it was a sign of an operating system past its end of life, which needed a short bridge and a real migration, not a shell workaround.

---

## 9. Myths and Beginner Mistakes

#### Myth vs reality

**✅ Pros**

- Reality: since ansible-core 2.17, every yum task is run by the dnf module.
- Reality: yum_repository is current and is how you add repos on dnf systems.
- Reality: yum 3 hosts fail on Python first, so shell tasks fail too.
- Reality: renaming yum to dnf is safe because both share one argument list.

**❌ Cons**

- Myth: yum tasks run the yum tool on RHEL 9.
- Myth: yum_repository is deprecated along with yum.
- Myth: switching to shell: yum fixes CentOS 7 on a new control node.
- Myth: migrating yum tasks to dnf means rewriting every option.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Pointing a new control node at CentOS 7 | Every play fails at Gathering Facts | Separate inventory and a short lived bridge |
| Shell tasks to dodge the error | Still needs Python, and loses idempotency | raw only for read only queries |
| Keeping yum names in new roles | Readers think yum 3 is involved | Write ansible.builtin.dnf |
| Replacing yum_repository with copy | Hand written .repo files drift | Keep yum_repository |
| Using list in a task meant to install | It only queries and never installs | Use name with state present |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What happens to a yum task in ansible-core 2.17 and later? | It is redirected to the dnf action; the yum backend was removed |
| Can you manage CentOS 7 with the latest ansible-core? | No; Python 2.7 on the target and no yum backend; use an old core briefly and migrate |
| Is yum_repository deprecated? | No; it writes .repo files that dnf reads |
| Why does the yum command still exist on RHEL 9? | It is a link to dnf for compatibility |
| How would you migrate a repo full of yum tasks? | grep, rename to dnf, dry run with check and diff, split legacy hosts |

#### A weak answer and a strong one

> yum is for older Red Hat systems and dnf is for newer ones, so I use whichever matches the OS.

> Since ansible-core 2.17 the yum module is only a redirect to dnf, so on RHEL 9 or Rocky a yum task is a dnf task with the same options. Real yum 3 hosts like CentOS 7 cannot be managed by current ansible-core at all, because of Python 2.7 and the removed backend. I would keep yum_repository for repo files, rename yum tasks to dnf, and put any yum 3 hosts on a separate, short lived ansible-core 2.16 environment while they are migrated.

The first answer was true in 2018. The second shows the candidate knows what actually runs today and how to handle a legacy fleet.

---

## 11. Try This Today

This takes about 20 minutes on your laptop with Docker, at no cost.

- **Start a target:** `docker run -d --name rk rockylinux/rockylinux:9 sleep infinity` and add it to an inventory with `ansible_connection=community.docker.docker`.
- **See the link:** `docker exec rk readlink -f /usr/bin/yum` and compare with section 2.
- **See the redirect:** run legacy.yml with `-vv` and find the redirecting line.
- **Add a repo:** run repo.yml, then `docker exec rk cat /etc/yum.repos.d/epel.repo`.
- **Migrate:** run find-yum.sh on your own playbooks and rename what it finds to dnf.

---

## 12. Key Takeaways

- Since ansible-core 2.17, `ansible.builtin.yum` is a redirect to the dnf action, and the yum backend is gone.
- Old yum tasks run unchanged on dnf hosts, including `installed` and `removed` states.
- yum 3 hosts such as CentOS 7 and Amazon Linux 2 fail on Python first; use a short lived old ansible-core and migrate them.
- `yum_repository` is current and is the right way to manage `.repo` files on dnf systems.
- Rename yum tasks to dnf so playbooks say what actually runs.
- Next up is **dnf**, which goes deep on the module that really does the work: states, versions, repos and safe patching on the RHEL family.
