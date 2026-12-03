# Common Ansible CLI Commands

*Ansible › Ad-Hoc Commands*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-common-ansible-cli-commands

Samar was three weeks into a DevOps job at a payments company in Chennai. The checkout service sat behind 48 nginx web servers, and the team rule was simple: every config change goes to the 2 canary servers first, waits 30 minutes, then goes everywhere else. Samar's task that Wednesday was to raise an upstream timeout from 30 to 60 seconds.

Samar edited the template, typed `ansible-playbook -i prod.ini nginx.yml` and pressed Enter. There was no `--limit`. The play ran on all 48 servers in under a minute, and the new template had a wrong upstream port. For 6 minutes checkout returned errors, and about 2,300 payments failed before a senior engineer rolled it back. Nothing about Ansible was broken. Samar simply did not yet know the handful of flags that show you what a command will touch before it touches anything. This lesson is those commands and flags.

![Map of this topic. At the top is a black header node, Common Ansible CLI Commands, pointing to a dashed box with six parts. ansible, one task on many hosts. Config, Galaxy and Vault, for settings and secrets. ansible-playbook with check, diff, limit and tags. A safe run order, look before you change. Inventory and docs, to see hosts and read options. And Samar's slip, 48 servers instead of 2.](../images/ansible-common-ansible-cli-commands/1796032345782-807642122.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. The Ansible Command Line Toolkit

> 💡 **In one line**
> 
> Installing ansible-core gives you a small set of command line programs, `ansible`, `ansible-playbook`, `ansible-inventory`, `ansible-doc`, `ansible-config`, `ansible-galaxy` and `ansible-vault` among them, and each one does one clear job.

You will spend most of your time in two of them: `ansible` for quick one off tasks and `ansible-playbook` for real changes. The others help you look things up, check what Ansible sees and manage collections and secrets. Start by confirming what is installed.

```bash
ansible --version
```

On a control node the output looks like this; versions and paths will differ on yours.

```plaintext
ansible [core 2.21.6]
  config file = /home/samar/ansible/ansible.cfg
  configured module search path = ['/home/samar/.ansible/plugins/modules', '/usr/share/ansible/plugins/modules']
  ansible python module location = /home/samar/.local/lib/python3.12/site-packages/ansible
  ansible collection location = /home/samar/.ansible/collections:/usr/share/ansible/collections
  executable location = /home/samar/.local/bin/ansible
  python version = 3.12.3 (main, Nov  6 2025, 13:44:16) [GCC 13.3.0] (/usr/bin/python3)
  jinja version = 3.1.6
  pyyaml version = 6.0.1 (with libyaml v0.2.5)
```

The line that matters most is `config file`. It tells you which `ansible.cfg` is active, and many "why is Ansible doing this" questions end right there.

---

## 2. ansible: Ad Hoc Commands

`ansible` runs a single module against a group of hosts. Every ad hoc command has the same shape.

![Two rows showing the parts of an ad hoc command. First row: ansible canary, the host pattern, in black. Then -i prod.ini, which inventory to read. Then -m service, which module to run, in yellow. Second row: -a name=nginx, the module arguments, in yellow. Then -b, become root. Then -f 10, how many hosts run in parallel.](../images/ansible-common-ansible-cli-commands/1796032346475-520559806.png)

*Pattern, inventory, module, arguments, privilege and parallelism.*

```bash
ansible canary -i prod.ini -m ansible.builtin.ping
```

*Check that Ansible can log in and run Python on the two canary hosts.*

```plaintext
web01 | SUCCESS => {
    "ansible_facts": {
        "discovered_interpreter_python": "/usr/bin/python3"
    },
    "changed": false,
    "ping": "pong"
}
```

```bash
ansible canary -i prod.ini -b -m ansible.builtin.service -a "name=nginx state=reloaded"
ansible web -i prod.ini -a "df -h /" -f 10
ansible web -i prod.ini --list-hosts
```

*Reload nginx with sudo, check disk on all web servers 10 at a time, and list the hosts a pattern matches.*

When you leave out `-m`, Ansible uses `ansible.builtin.command`, so `-a "df -h /"` runs that command. The `--list-hosts` flag connects to nothing; it only prints the hosts the pattern matches. For the `web` group it printed `hosts (48):` followed by every name.

#### Host patterns worth knowing

The first argument is a pattern, not just a group name. `web01,web02` picks two hosts, `'web:!canary'` means web but not canary, `'web:&prod'` means hosts in both groups, and `'web0*'` matches by wildcard. Wrap anything with `!`, `&` or `*` in single quotes so your shell does not interpret it first. The same patterns work with `--limit` in `ansible-playbook`, so learning them once pays off everywhere.

---

## 3. ansible-playbook and Its Safety Flags

`ansible-playbook` runs a playbook. Its real power for beginners is the flags that let you look before you change anything. Here is the playbook Samar ran, with tags on each task.

```yaml
---
- name: Update nginx config
  hosts: web
  become: true
  tasks:
    - name: Copy the nginx site config
      ansible.builtin.template:
        src: templates/checkout.conf.j2
        dest: /etc/nginx/conf.d/checkout.conf
        mode: "0644"
      notify: Reload nginx
      tags: config

    - name: Make sure nginx is running
      ansible.builtin.service:
        name: nginx
        state: started
        enabled: true
      tags: service

  handlers:
    - name: Reload nginx
      ansible.builtin.service:
        name: nginx
        state: reloaded
```

*nginx.yml*

```bash
ansible-playbook -i prod.ini nginx.yml --syntax-check
ansible-playbook -i prod.ini nginx.yml --list-tasks
ansible-playbook -i prod.ini nginx.yml --list-hosts --limit canary
```

These three connect to no server at all. The last one shows exactly who would be touched:

```plaintext
playbook: nginx.yml

  play #1 (web): Update nginx config	TAGS: []
    pattern: ['web']
    hosts (2):
      web02
      web01
```

Next, a dry run. `--check` (or `-C`) asks each module what it would change without changing it, and `--diff` (or `-D`) prints the file differences.

```bash
ansible-playbook -i prod.ini nginx.yml --limit canary --check --diff
```

```plaintext
TASK [Copy the nginx site config] **********************************************
--- before: /etc/nginx/conf.d/checkout.conf
+++ after: /home/samar/ansible/templates/checkout.conf.j2
@@ -4,7 +4,7 @@
     location /api/ {
         proxy_pass http://checkout_backend;
-        proxy_read_timeout 30s;
+        proxy_read_timeout 60s;
     }

changed: [web01]
changed: [web02]
```

- **--limit or -l:** narrows the play to a host, group or pattern such as `'web:!canary'`.
- **--tags and --skip-tags:** run or skip tasks by tag, for example `--tags config`.
- **-e or --extra-vars:** sets variables from the command line with the highest precedence.
- **--start-at-task and --step:** start from a named task, or confirm each task one by one.
- **-v to -vvvv:** more detail each time; `-vvvv` shows SSH connection debugging.
- **-K:** asks for the sudo password when your user needs one.

> **Note**
> 
> Check mode is a prediction, not a guarantee. Modules like command and shell cannot predict their effect, so they are skipped in check mode, and later tasks that depend on them may report differently on the real run.

---

## 4. ansible-inventory and ansible-doc

#### See what Ansible sees

`ansible-inventory` shows the inventory after Ansible has parsed it, including groups, children and variables. It is the fastest way to catch a host sitting in the wrong group.

```bash
ansible-inventory -i prod.ini --graph
ansible-inventory -i prod.ini --host web01
```

*`--graph` draws the group tree; `--host` prints one host's variables as JSON.*

```plaintext
@all:
  |--@ungrouped:
  |--@canary:
  |  |--web01
  |  |--web02
  |--@prod:
  |  |--@web:
  |  |  |--web01
  |  |  |--web02
  |  |  |--web03
```

The output above is trimmed after web03; the real one lists all 48 web hosts and then the db group. Notice that web01 and web02 sit in both `canary` and `web`, which is exactly why `hosts: web` with no limit reached them and everyone else.

#### Read module docs offline

```bash
ansible-doc -l | grep reboot
ansible-doc ansible.builtin.service
ansible-doc -s ansible.builtin.service
```

*List modules, read the full page with examples, or print a short snippet of all options.*

```plaintext
ansible.builtin.reboot                 Reboot a machine
```

`ansible-doc` reads the docs of the version you actually have installed, which avoids copying an option from a web page for a newer release.

---

## 5. ansible-config, ansible-galaxy and ansible-vault

#### ansible-config

```bash
ansible-config dump --only-changed
ansible-config init --disabled > ansible.cfg
```

*Show only settings that differ from the defaults, or generate a full commented config to start from.*

```plaintext
CONFIG_FILE() = /home/samar/ansible/ansible.cfg
DEFAULT_FORKS(/home/samar/ansible/ansible.cfg) = 20
DEFAULT_HOST_LIST(/home/samar/ansible/ansible.cfg) = ['/home/samar/ansible/prod.ini']
HOST_KEY_CHECKING(/home/samar/ansible/ansible.cfg) = False
```

Each line names the setting, where its value came from in brackets, and the value. Here the team's `ansible.cfg` sets 20 forks and points at `prod.ini` by default, which is worth knowing before you leave out `-i`.

#### ansible-galaxy

```bash
ansible-galaxy collection install community.general
ansible-galaxy collection install -r requirements.yml
ansible-galaxy collection list
```

*Install a collection, install everything a project pins, and list what is installed.*

#### ansible-vault

```bash
ansible-vault create group_vars/prod/vault.yml
ansible-vault view group_vars/prod/vault.yml
ansible-playbook -i prod.ini site.yml --ask-vault-pass
```

*Create an encrypted variables file, read it, and supply the password at run time.*

Vault encrypts files with AES256 so secrets like database passwords can live in Git safely. It gets its own lesson later in the course.

---

## 6. Quick Reference

| Command | What it does | Example |
|---|---|---|
| ansible | Runs one module on many hosts | ansible web -m ansible.builtin.ping |
| ansible-playbook | Runs a playbook | ansible-playbook site.yml --check --diff |
| ansible-inventory | Shows the parsed inventory | ansible-inventory --graph |
| ansible-doc | Shows module and plugin docs | ansible-doc -s ansible.builtin.copy |
| ansible-config | Shows and creates configuration | ansible-config dump --only-changed |
| ansible-galaxy | Installs collections and roles | ansible-galaxy collection install -r requirements.yml |
| ansible-vault | Encrypts and decrypts secrets | ansible-vault edit vault.yml |
| ansible-console | Interactive shell for ad hoc tasks | ansible-console web |
| ansible-pull | Pulls a playbook from Git and runs it locally | ansible-pull -U https://github.com/org/repo.git |
| ansible-lint | Checks playbooks for bad practice (separate package) | ansible-lint nginx.yml |

---

## 7. Samar's Change, Done Properly

The next Wednesday Samar had another nginx change, a new rate limit. This time the change went out in five steps and took 40 minutes end to end, most of it the planned canary wait.

![A top to bottom chain of five steps for a safe playbook run. First, --syntax-check, is the YAML valid. Second, highlighted in yellow, --list-hosts with --limit, who will it touch. Third, also yellow, --check with --diff, what would change. Fourth, run on the canary with --limit canary. Last, in black, verify, then run on the rest with --limit web:!canary.](../images/ansible-common-ansible-cli-commands/1796032347189-851984926.png)

*Three of the five steps change nothing at all. They just make sure the last two do what you expect.*

1. **Syntax:** `ansible-playbook -i prod.ini nginx.yml --syntax-check` passed.
2. **Targets:** `--list-hosts --limit canary` printed exactly web01 and web02.
3. **Preview:** `--limit canary --check --diff` showed one changed line per server, the new `limit_req` directive.
4. **Canary:** the real run on the two canaries, then 30 minutes of watching error rates in Grafana.
5. **Everyone else:** `ansible-playbook -i prod.ini nginx.yml --limit 'web:!canary'` rolled it to the other 46.

> 💡 **The habit that matters**
> 
> Before any command that changes servers, ask two questions and let Ansible answer them: who will this touch (`--list-hosts`) and what will it change (`--check --diff`). Both answers cost seconds and touch nothing.

---

## 8. Common Myths

**✅ Pros**

- Reality: --list-hosts, --list-tasks and --syntax-check never connect to a server.
- Reality: ad hoc commands are for quick checks; repeatable changes belong in playbooks.
- Reality: ansible-doc on your control node matches the exact version you run.
- Reality: check mode predicts most modules, but command and shell are skipped.

**❌ Cons**

- Myth: you only find out what a playbook does by running it.
- Myth: ad hoc commands can replace playbooks for production changes.
- Myth: web search is the best source for module options.
- Myth: a clean --check run guarantees the real run.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running a playbook with no --limit | Every host in the play pattern changes at once | Check --list-hosts and add --limit |
| Forgetting -b on a privileged task | Permission denied errors on every host | Add -b, and -K if sudo needs a password |
| Using shell for everything ad hoc | No idempotence and no check mode | Use a proper module with -m |
| Not knowing which ansible.cfg is active | Wrong inventory or forks from another folder | Read the config file line in ansible --version |
| Unquoted patterns like web:!canary | The shell treats ! specially and the command breaks | Wrap patterns in single quotes |
| Skipping --diff in check mode | You see changed but not what changed | Always pair --check with --diff |

---

## 10. Interview Questions on This Topic

Interviewers use CLI questions to see if you have actually run Ansible against real servers.

| Question | What a strong answer includes |
|---|---|
| ansible vs ansible-playbook? | One module ad hoc versus an ordered, repeatable set of tasks |
| How do you dry run a playbook? | --check with --diff, and its limits with command and shell |
| How do you run on only some hosts? | --limit with names, groups or patterns like web:!canary |
| How do you see which hosts a pattern matches? | --list-hosts, or ansible-inventory --graph |
| How do you find a module's options offline? | ansible-doc, and ansible-doc -s for a snippet |

#### A weak answer and a strong one

> I use ansible-playbook to run playbooks and ansible for ad hoc commands.

> For any production change I run --syntax-check, then --list-hosts with --limit to confirm targets, then --check --diff to preview the change, then a canary run with --limit before the rest. I use ansible-inventory --graph to check groups and ansible-doc to read options for the version installed. That routine is how we roll nginx changes to 48 servers with no surprises.

The strong answer describes a routine, names the flags and ties them to a real rollout.

---

## 11. Try This Today

This works on any laptop with Python, free and in about 20 minutes. Everything below runs locally.

- **Install:** `pipx install --include-deps ansible`, then run `ansible --version` and read the config file line.
- **Make an inventory:** write a `prod.ini` with `[canary]`, `[web]` using `web[01:10]`, and a `[prod:children]` group.
- **Explore it:** run `ansible-inventory -i prod.ini --graph` and `ansible 'web:!canary' -i prod.ini --list-hosts`.
- **Read docs:** run `ansible-doc -s ansible.builtin.template` and note the required options.
- **Preview a playbook:** save nginx.yml above and run `--syntax-check`, `--list-tasks` and `--list-hosts --limit canary`.

---

## 12. Key Takeaways

- `ansible` runs one module on many hosts; `ansible-playbook` runs repeatable changes.
- `--syntax-check`, `--list-hosts` and `--list-tasks` show what will happen without touching a server.
- `--check --diff` previews changes; `--limit` controls who gets them.
- `ansible-inventory --graph` and `ansible-doc` answer most questions before you search the web.
- `ansible-config dump --only-changed` shows which settings are really in effect.
- Next up is **What is a Playbook?**, which explains plays, tasks, handlers and how a playbook file is structured from top to bottom.
