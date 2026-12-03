# Ansible Workflow

*Ansible › Ansible Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-ansible-workflow

Kartik was one of four DevOps engineers at a logistics company in Gurugram whose app tracked about 12,000 delivery riders in real time. The fleet was small: 10 nginx web servers, 12 API servers and 8 workers, all Ubuntu 24.04. The team already used Ansible, but each engineer kept their own copy of the playbooks on a laptop, copied around over Slack and a shared drive.

In October one engineer raised the nginx `proxy_read_timeout` from 30 to 120 seconds, because a slow route planning API needed it. The change lived only on that one laptop. Three weeks later another engineer ran an older copy of the same playbook for an unrelated fix. The timeout quietly went back to 30 seconds on all 10 web servers, and at 8:40 PM, peak dinner time, riders started getting 504 errors. It took 18 minutes to find the cause and about 2,300 orders were delayed.

Ansible had done exactly what it was told. The problem was not the tool but the missing workflow around it. Kartik was asked to fix that, and this lesson follows what Kartik built.

![Map of this topic. At the top is Ansible Workflow in a black box. Below it, inside a dashed box, are six parts. Project layout, the config, inventory and roles. The daily loop, lint, check and run. Inside one run, from config to recap. Workflow in CI, checks on every pull request. Reading the output, ok, changed and failed. And interview questions, what they ask.](../images/ansible-ansible-workflow/1796031947767-241187869.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Ansible Workflow Is

> 💡 **In one line**
> 
> The Ansible workflow is the repeatable path a change takes: you describe the desired state in a Git versioned project of inventory, variables, roles and playbooks, check it with lint, syntax check and a dry run, then run ansible-playbook from one trusted place and read the recap to confirm what changed.

There are really two workflows to understand. The first is the **team workflow**: how a change goes from an idea to production safely. The second is the **run workflow**: what Ansible itself does, step by step, when you press Enter on `ansible-playbook`. Kartik's incident was a team workflow failure, so both matter.

---

## 2. The Pieces You Work With

| Piece | What it holds | Example from Kartik's project |
|---|---|---|
| ansible.cfg | Settings for every run: default inventory, remote user, forks | forks = 15, remote_user = deploy |
| Inventory | Which hosts exist and which groups they belong to | web, api and workers groups, 30 hosts |
| group_vars and host_vars | Variables per group or per host | nginx_proxy_read_timeout: 120 for web |
| Role | Reusable tasks, handlers, templates and defaults | roles/nginx |
| Playbook | Which hosts get which roles or tasks | playbooks/web.yml |
| requirements.yml | Collections and roles to install from Galaxy | community.general, ansible.posix |

---

## 3. A Project Layout That Lives in Git

The first thing Kartik did was move everything into one Git repository with a layout any engineer could read in a minute.

```plaintext
tracking-ansible/
  ansible.cfg
  requirements.yml
  inventories/
    staging/
      hosts.yml
    prod/
      hosts.yml
      group_vars/
        web.yml
  playbooks/
    web.yml
  roles/
    nginx/
      defaults/main.yml
      handlers/main.yml
      tasks/main.yml
      templates/tracking.conf.j2
```

*Staging and prod have separate inventories, so switching environments is one flag.*

```plaintext
[defaults]
inventory = inventories/prod/hosts.yml
remote_user = deploy
forks = 15
roles_path = roles

[ssh_connection]
pipelining = True
```

*ansible.cfg in INI format. Ansible reads it from the current directory, so everyone who runs from the repo root gets the same settings. forks raises parallel hosts from the default of 5.*

```yaml
all:
  children:
    web:
      hosts:
        web[01:10].track.internal:
    api:
      hosts:
        api[01:12].track.internal:
    workers:
      hosts:
        worker[01:08].track.internal:
```

*inventories/prod/hosts.yml*

```yaml
nginx_proxy_read_timeout: 120
```

*inventories/prod/group_vars/web.yml. The value that was lost in the incident now lives in Git, next to the inventory, with a commit message explaining why.*

```yaml
- name: Install nginx
  ansible.builtin.apt:
    name: nginx
    state: present
    update_cache: true
    cache_valid_time: 3600

- name: Write the proxy config
  ansible.builtin.template:
    src: tracking.conf.j2
    dest: /etc/nginx/conf.d/tracking.conf
    mode: "0644"
  notify: Reload nginx

- name: Keep nginx running
  ansible.builtin.service:
    name: nginx
    state: started
    enabled: true
```

*roles/nginx/tasks/main.yml. The role's defaults/main.yml sets the timeout to 30, and group_vars overrides it to 120 for prod web servers.*

```yaml
- name: Configure tracking web tier
  hosts: web
  become: true
  roles:
    - nginx
```

*playbooks/web.yml stays tiny. All the real work sits in the role.*

---

## 4. Inside One Run: What ansible-playbook Does

When Kartik types `ansible-playbook playbooks/web.yml`, Ansible follows the same order every time.

![One Ansible run in two rows. First row: read ansible.cfg for forks, user and paths. Load the inventory with hosts, groups and variables. Parse the playbook into plays, roles and tasks, highlighted in yellow. Second row: gather facts by running setup on each host. Run each task on all hosts, 15 at once, highlighted in yellow. Finally run notified handlers and print the recap with ok, changed and failed counts, shown in black.](../images/ansible-ansible-workflow/1796031948562-502858309.png)

*Each task finishes on every host before the next task starts. That is the default linear strategy.*

1. **Config:** Ansible looks for settings in `ANSIBLE_CONFIG`, then `./ansible.cfg`, then `~/.ansible.cfg`, then `/etc/ansible/ansible.cfg`, and uses the first file it finds.
2. **Inventory and variables:** hosts and groups are loaded, and group_vars and host_vars next to the inventory are attached to them.
3. **Playbook:** plays, roles and tasks are parsed. A YAML or syntax error stops everything here, before any server is touched.
4. **Facts:** for each play, the setup module collects details like OS version and IP addresses from every host.
5. **Tasks:** each task runs on up to `forks` hosts in parallel over SSH. The module runs on the host and sends back JSON saying ok, changed or failed. A failed host is dropped from the rest of the play; the others continue.
6. **Handlers and recap:** handlers that were notified run once at the end of the play, then the PLAY RECAP prints a line per host.

You can preview the first three steps without touching any server. These outputs came from running the commands against Kartik's project on a laptop.

```bash
ansible-playbook playbooks/web.yml --list-hosts
ansible-playbook playbooks/web.yml --list-tasks
```

```plaintext
playbook: playbooks/web.yml

  play #1 (web): Configure tracking web tier	TAGS: []
    pattern: ['web']
    hosts (10):
      web08.track.internal
      web05.track.internal
      web06.track.internal
      web07.track.internal
      web02.track.internal
      web10.track.internal
      web09.track.internal
      web04.track.internal
      web01.track.internal
      web03.track.internal

playbook: playbooks/web.yml

  play #1 (web): Configure tracking web tier	TAGS: []
    tasks:
      nginx : Install nginx	TAGS: []
      nginx : Write the proxy config	TAGS: []
      nginx : Keep nginx running	TAGS: []
```

---

## 5. The Daily Loop: Edit, Check, Review, Run

This is the team workflow Kartik wrote into the repo's README. Every change, however small, follows it.

![Team workflow in two rows. First row: branch and edit a role or group_vars file. Lint and syntax check with ansible-lint and the syntax check flag. Dry run on one host with check, diff and limit, highlighted in yellow. Second row: open a pull request where CI must be green and a peer reviews it. Merge to main, the one source of truth. Run from main, first on staging and then on prod, shown in black.](../images/ansible-ansible-workflow/1796031949425-719792130.png)

*Nobody runs a playbook from a branch or a laptop copy against production.*

```bash
ansible-lint playbooks/ roles/
ansible-playbook playbooks/web.yml --syntax-check
ansible-playbook playbooks/web.yml -i inventories/staging/hosts.yml
ansible-playbook playbooks/web.yml --check --diff --limit web01.track.internal
```

*Lint, syntax check, apply to staging, then dry run one prod host. `-i` on the command line overrides the inventory in ansible.cfg.*

Here is the dry run on prod web01 just after the incident. It shows the exact drift that caused the 504s. The temp path in the second header will differ on your machine.

```plaintext
TASK [nginx : Write the proxy config] ******************************************
--- before: /etc/nginx/conf.d/tracking.conf
+++ after: /home/kartik/.ansible/tmp/ansible-local-48213k2x9a/tmpq3n1v0ab/tracking.conf.j2
@@ -4,6 +4,6 @@
 
     location /api/ {
         proxy_pass http://127.0.0.1:8080;
-        proxy_read_timeout 30s;
+        proxy_read_timeout 120s;
     }
 }

changed: [web01.track.internal]

RUNNING HANDLER [nginx : Reload nginx] *****************************************
changed: [web01.track.internal]

PLAY RECAP *********************************************************************
web01.track.internal       : ok=5    changed=2    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
```

> **Note**
> 
> In check mode nothing is written and nginx is not really reloaded. Ansible only reports what would happen. A few modules, like command and shell, are skipped in check mode because Ansible cannot predict their effect.

---

## 6. Reading the PLAY RECAP

| Counter | Meaning | What to do |
|---|---|---|
| ok | Task ran and the host was already correct, or it gathered data | Nothing, this is good |
| changed | Task changed something on the host | On a second run this should be 0 |
| unreachable | Ansible could not connect over SSH | Check network, DNS, keys and the remote user |
| failed | A task returned an error and the host stopped | Read the task output above the recap |
| skipped | A when condition was false | Usually expected |
| rescued | A failure was caught by a rescue section | Check why the main block failed |
| ignored | A failure was ignored with ignore_errors | Make sure that was intended |

The exit code matters for automation: `ansible-playbook` exits with 0 when everything succeeded, and with a non zero code when any host failed or was unreachable. CI jobs use that to go red.

---

## 7. Putting the Workflow in CI

Rules in a README are easy to skip at 9 PM. So Kartik made the checks automatic with a GitHub Actions workflow that runs on every pull request.

```yaml
name: ansible-ci

on:
  pull_request:
    branches: [main]

jobs:
  check:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v5

      - uses: actions/setup-python@v6
        with:
          python-version: "3.12"

      - name: Install Ansible tools
        run: pip install ansible-core ansible-lint

      - name: Lint
        run: ansible-lint playbooks/ roles/

      - name: Syntax check
        run: ansible-playbook playbooks/web.yml --syntax-check
```

*.github/workflows/ansible-ci.yml. Branch protection on main requires this job to pass before merging.*

```plaintext
Passed: 0 failure(s), 0 warning(s) in 6 files processed of 8 encountered. Last profile that met the validation criteria was 'production'.
```

*The last line of a clean ansible-lint run.*

The actual production run happens from one place: a small control node in the same VPC that pulls `main` before each run. Bigger teams use AWX or Red Hat Ansible Automation Platform for this, which add job templates, credentials storage, approvals and a log of every run.

---

## 8. Kartik's Team, Done Properly

1. **One repo:** all playbooks moved to `tracking-ansible` on GitHub, and every laptop copy was deleted.
2. **Variables in Git:** the 120 second timeout went into group_vars with a commit message linking the incident.
3. **CI on every PR:** ansible-lint and syntax checks block bad YAML before review.
4. **Dry run first:** every prod change starts with `--check --diff --limit` on one host, pasted into the PR.
5. **One runner:** production runs only from the control node after `git pull` on main.
6. **Recap in the PR:** the PLAY RECAP is pasted back, so anyone can see what changed and where.

> 💡 **What changed**
> 
> The playbooks barely changed. What changed was that there was now exactly one version of the truth, every change was checked before it ran, and every run came from the same place. The workflow, not the YAML, prevented the next incident.

Six weeks later a new engineer tried to lower the timeout to 60 seconds to "tidy up". The dry run diff in the pull request showed the change on all 10 web servers, a reviewer recognised the number from the incident report, and the PR was closed in five minutes. Riders never noticed.

---

## 9. Myths and Mistakes

#### Common myths

**✅ Pros**

- Reality: Ansible has no central server by default, so the workflow around it is what keeps runs consistent.
- Reality: check mode is a strong preview, but command and shell tasks are skipped, so read the diff with care.
- Reality: a small team gains just as much from Git, lint and one runner as a big one.
- Reality: a failed host stops for that play, while the other hosts carry on.

**❌ Cons**

- Myth: since Ansible is agentless, any laptop is a fine place to run prod changes.
- Myth: --check guarantees the real run will behave exactly the same.
- Myth: a proper workflow is only worth it for large teams.
- Myth: one failed host stops the whole playbook on every server.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Keeping playbooks on laptops | Old copies undo newer changes | One Git repo, runs only from main |
| Hard coding values inside tasks | Prod and staging cannot differ safely | Use role defaults and group_vars |
| Running straight on all prod hosts | A mistake hits every server at once | Dry run with --limit on one host first |
| Ignoring changed on a second run | Hidden non idempotent tasks | A second run should show changed=0 |
| No ansible.cfg in the repo | Each person gets different forks and users | Commit ansible.cfg at the repo root |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Walk me through what happens when you run a playbook | Config, inventory, parse, facts, tasks across forks, handlers, recap |
| How do you test a change before production? | ansible-lint, --syntax-check, staging, --check --diff --limit |
| Where does Ansible look for ansible.cfg? | ANSIBLE_CONFIG, current directory, home, then /etc/ansible |
| How do you keep a team from overwriting each other? | Git, PR reviews, CI checks, runs only from main on one runner |
| What does the linear strategy mean? | Each task completes on all hosts before the next one starts |

#### A weak answer and a strong one

> We write a playbook in YAML and run it with ansible-playbook, and it configures the servers.

> Our playbooks, roles and group_vars live in one Git repo with ansible.cfg at the root. A change goes on a branch, CI runs ansible-lint and a syntax check, and I paste a --check --diff run on one prod host into the PR. After merge we run from main on a single control node, staging first. During the run Ansible reads the config and inventory, gathers facts, then runs each task across 15 hosts at a time and prints a recap. That process caught a timeout regression that had earlier caused 504s for our riders.

The strong answer covers both the team workflow and the run workflow, and ties them to a real outcome.

---

## 11. Try This Today

You can practise the whole loop in about 30 minutes without any server at all.

- **Install:** `pipx install ansible-core` and `pipx install ansible-lint` on Linux or WSL, or `brew install ansible ansible-lint` on a Mac.
- **Build the layout:** create the folders and files from section 3 in a new Git repo.
- **Preview:** run `--list-hosts`, `--list-tasks` and `--syntax-check` and compare with the outputs above.
- **Lint:** run `ansible-lint playbooks/ roles/`, then remove the `mode` line from the template task and see what it reports.
- **Automate:** push to a free GitHub repo, add the workflow from section 7 and open a pull request to watch it run.

---

## 12. Key Takeaways

- The team workflow is edit on a branch, lint and syntax check, dry run one host, review, merge, then run from main.
- The run workflow is config, inventory, playbook parse, facts, tasks across forks, handlers and the PLAY RECAP.
- Keep ansible.cfg, inventories, group_vars and roles together in one Git repo.
- --check --diff --limit is the cheapest way to see exactly what a change will do.
- A second run should report changed=0; anything else is a sign of a non idempotent task or drift.
- Next up is **Ansible Architecture**, which opens up the control node, managed nodes, modules and plugins that make each of these steps happen.
