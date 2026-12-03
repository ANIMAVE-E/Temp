# Ansible

*SRE › Infrastructure & Automation*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/sre-ansible

Parth was an SRE at a food delivery company in Hyderabad. The order API sat behind 140 Ubuntu servers running nginx. On the evening of an IPL final, traffic was expected to triple, so Parth had to raise nginx `worker_connections` from 768 to 4096 on every server. The team's usual tool was a bash loop: SSH into each host, run `sed` on the config, then `systemctl restart nginx`.

The `sed` line had a missing semicolon. The loop did not care. It went through all 140 servers in about four minutes, and on each one nginx failed to start with the broken file. The order API went dark during the first innings break. It took 18 minutes to notice, find the typo and fix it by hand on every host, and roughly 22,000 orders failed. In the postmortem, one action item stood out: "No more SSH loops for fleet changes. Use Ansible, with config tests and batches."

![Map of this topic. A black header node says Ansible and points to six parts. Playbooks, desired state in YAML. Safe rollouts, with batches and checks. How a run works, over SSH with no agent. Inventory, servers on AWS. Idempotency, Parth's IPL night fix. And interview questions, what they really ask.](../images/sre-ansible/1796027011226-676374653.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Ansible Actually Is

> 💡 **In one line**
> 
> Ansible is an agentless automation tool that connects to servers over SSH, runs small modules that bring each server to the state you describe in YAML playbooks, and reports exactly what it changed.

Ansible is open source and maintained by Red Hat, which also sells **Red Hat Ansible Automation Platform** for larger teams. The engine you install with `pip install ansible` or your package manager is **ansible-core**, and the bigger `ansible` package adds collections of modules for AWS, Kubernetes, network devices and more.

Where Terraform creates servers, load balancers and networks, Ansible configures what runs *inside* those servers: packages, config files, users, services and certificates. For an SRE it replaces the scary SSH loop with something that is reviewed in Git, tested before it touches a host, and rolled out in safe batches.

---

## 2. How an Ansible Run Works

Ansible has no agent and no central server it depends on. All you need is Python on the target hosts, which every mainstream Linux distribution ships.

![How an Ansible run works, top to bottom. The control node, in black, is a laptop or CI runner. It reads the inventory, which lists hosts and groups. It opens SSH to each host, and forks sets how many hosts at once. On each host a module runs, highlighted in yellow, as a small Python program. The module sends a JSON result back: ok, changed or failed.](../images/sre-ansible/1796027011863-555922773.png)

*The control node pushes a small module to each host, runs it, and reads the result.*

- **Control node:** the machine where you run `ansible-playbook`, often a CI runner or a bastion host.
- **Inventory:** the list of hosts and groups, static in a file or built live from AWS, Azure or GCP.
- **Modules:** units of work such as `ansible.builtin.apt`, `template` and `service`. Each knows how to check the current state before changing anything.
- **Forks:** how many hosts Ansible works on at once. The default is 5; `-f 20` raises it.
- **Handlers:** tasks that run only when another task reports a change, such as reloading nginx after its config changes.

---

## 3. Inventory: Finding Your Servers

Static inventory files go stale on the cloud, where Auto Scaling replaces servers every day. The `amazon.aws.aws_ec2` inventory plugin asks AWS for the current list every run.

```yaml
plugin: amazon.aws.aws_ec2
regions:
  - ap-south-1
filters:
  tag:role: web
  instance-state-name: running
keyed_groups:
  - key: tags.role
    prefix: role
hostnames:
  - private-ip-address
compose:
  ansible_user: "'ubuntu'"
```

*inventory/aws_ec2.yml. The file name must end in aws_ec2.yml. Every running instance tagged role=web lands in a group called role_web.*

Before changing anything, check you can reach every host and see what is installed. These are ad hoc commands: one module, run once, no playbook.

```bash
ansible-inventory -i inventory/aws_ec2.yml --graph
ansible role_web -i inventory/aws_ec2.yml -m ansible.builtin.ping
ansible role_web -i inventory/aws_ec2.yml -b -m ansible.builtin.command -a "nginx -v"
```

*`--graph` shows the groups, `ping` checks SSH and Python, and `-b` runs the command with sudo.*

On Parth's Ubuntu 24.04 fleet the output looked like this, trimmed to one host; your IPs will differ.

```plaintext
@all:
  |--@ungrouped:
  |--@aws_ec2:
  |  |--10.0.1.15
  |  |--10.0.1.22
  |--@role_web:
  |  |--10.0.1.15
  |  |--10.0.1.22

10.0.1.15 | SUCCESS => {
    "ansible_facts": {
        "discovered_interpreter_python": "/usr/bin/python3"
    },
    "changed": false,
    "ping": "pong"
}

10.0.1.15 | CHANGED | rc=0 >>
nginx version: nginx/1.24.0 (Ubuntu)
```

---

## 4. Writing a Safe Playbook

Here is the playbook Parth wrote after the outage. Every line exists because of something that went wrong that night.

```yaml
---
- name: Roll out nginx config safely
  hosts: role_web
  become: true
  serial: "10%"
  max_fail_percentage: 0

  tasks:
    - name: Install nginx
      ansible.builtin.apt:
        name: nginx
        state: present
        update_cache: true
        cache_valid_time: 3600

    - name: Render nginx.conf and test it before replacing
      ansible.builtin.template:
        src: templates/nginx.conf.j2
        dest: /etc/nginx/nginx.conf
        owner: root
        group: root
        mode: "0644"
        validate: nginx -t -c %s
        backup: true
      notify: Reload nginx

    - name: Keep nginx running and enabled
      ansible.builtin.service:
        name: nginx
        state: started
        enabled: true

  handlers:
    - name: Reload nginx
      ansible.builtin.service:
        name: nginx
        state: reloaded

  post_tasks:
    - name: Check the health endpoint on this host
      ansible.builtin.uri:
        url: http://127.0.0.1/healthz
        status_code: 200
      register: health
      retries: 5
      delay: 3
      until: health.status == 200
```

*site.yml. Passes `ansible-playbook --syntax-check` and `ansible-lint` with the production profile.*

- **serial: "10%":** works on 14 of the 140 servers at a time, not all of them.
- **max_fail_percentage: 0:** stops the whole play the moment any host in a batch fails.
- **validate: nginx -t -c %s:** writes the new file to a temporary path, tests it with nginx, and only replaces the real config if the test passes.
- **backup: true:** keeps a timestamped copy of the old file on the host for a quick manual rollback.
- **notify and handlers:** reload nginx only when the file actually changed. A reload keeps serving traffic, unlike a restart.
- **post_tasks:** run after the handlers, so the health check sees the new config live.

![A rolling Ansible run in two rows. First row: a batch of 14 servers, 10 percent of 140. Then the template task, in yellow, which runs nginx -t first. Then the handler, which reloads nginx. Second row: a health check where /healthz must return 200. Then a yellow check, any failure stops the whole play. Finally, in black, the next batch, until all 140 are done.](../images/sre-ansible/1796027012554-345343647.png)

*Small batches, a config test and a health check turn one typo into zero downtime.*

---

## 5. Idempotency, Check Mode and Diff

A module checks first and acts only if needed. Run the same playbook twice and the second run changes nothing. That property, **idempotency**, is what makes Ansible safe to rerun after a failure.

```bash
ansible-playbook -i inventory/aws_ec2.yml site.yml --check --diff --limit 10.0.1.15
```

*A dry run on one host. `--check` changes nothing; `--diff` shows the file changes it would make.*

```plaintext
TASK [Render nginx.conf and test it before replacing] **************************
--- before: /etc/nginx/nginx.conf
+++ after: /home/parth/infra/templates/nginx.conf.j2
@@ -6,7 +6,7 @@
 
 events {
-    worker_connections 768;
+    worker_connections 4096;
 }
 
changed: [10.0.1.15]
```

A real first run on one host ends with a recap. Six tasks were ok, including fact gathering, and two changed: the template and the reload handler. Run it again and the recap shows `changed=0`, because nothing needed doing.

```plaintext
PLAY RECAP *********************************************************************
10.0.1.15                  : ok=6    changed=2    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
```

> **Note**
> 
> Modules like `command` and `shell` are not idempotent on their own. They report *changed* every time. Prefer a real module, or add `creates`, `removes` or `changed_when` so reruns stay honest.

---

## 6. Ansible Compared With Other Ways

|  | SSH loop in bash | Ansible | Puppet or Chef | Terraform |
|---|---|---|---|---|
| Main job | Anything, unsafely | Configure servers, run ordered steps | Keep servers configured continuously | Create cloud resources |
| Agent on hosts | No | No, just SSH and Python | Yes, an agent pulls config | No, calls cloud APIs |
| Safe batches | Only if you write them | serial and max_fail_percentage | Agent run splay | Not its job |
| Dry run | No | --check --diff | noop mode | plan |
| Language | Bash | YAML with Jinja2 templates | Puppet DSL or Ruby | HCL |

Teams often use Terraform and Ansible together: Terraform builds the instances, then Ansible configures them, or bakes a golden image with Packer and Ansible so new servers boot already configured.

---

## 7. Secrets, Roles and Linting

Playbooks live in Git, so secrets cannot sit in them in plain text. **Ansible Vault** encrypts a variables file with AES256.

```bash
ansible-vault create group_vars/role_web/vault.yml
ansible-vault view group_vars/role_web/vault.yml
ansible-playbook -i inventory/aws_ec2.yml site.yml --vault-password-file ~/.vault_pass
ansible-lint site.yml
```

*In CI, the vault password comes from the CI secret store, never from the repo.*

As playbooks grow, split them into **roles**: folders with `tasks`, `handlers`, `templates` and `defaults`. A role like `nginx` can then be shared by every team. `ansible-lint` catches common problems such as missing names, short module names and `command` tasks that should be real modules.

> 💡 **The SRE way to see Ansible**
> 
> Ansible does not make changes safe by itself. A playbook without serial, validate and health checks is just a faster SSH loop. The safety comes from the guard rails you write into it, and from running it the same way every time through CI.

---

## 8. Parth's Next Big Night, Replayed Properly

Three weeks later, a bigger match needed the same change plus a new TLS certificate. Here is how it went.

1. **Pull request:** the template change and the vault encrypted certificate were reviewed by a second SRE, and CI ran `ansible-lint` and `--syntax-check`.
2. **Dry run:** `--check --diff --limit` on one host showed exactly two file changes.
3. **Canary:** the real run started with `--limit` on 2 hosts, and the health check passed.
4. **Rollout:** the full run went in batches of 14. Each batch passed its health checks before the next one started.
5. **Verify:** the recap showed `failed=0` on all 140 hosts in 11 minutes, with nginx reloaded, never restarted.
6. **Result:** peak traffic of 3.4 times normal, zero failed orders from config, and nobody SSHed into a single server.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: Ansible needs only SSH and Python on the hosts, no agent and no server.
- Reality: serial, validate and health checks make fleet changes safer than any manual method.
- Reality: Ansible and Terraform solve different problems and work well together.
- Reality: Ansible manages network devices, Windows over WinRM or SSH, and cloud APIs too.

**❌ Cons**

- Myth: Ansible needs a central server before you can use it.
- Myth: running one playbook on all servers is riskier than doing them by hand.
- Myth: you must choose between Terraform and Ansible.
- Myth: Ansible only works on Linux servers.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No serial on a big fleet | One bad change hits every server at once | serial with a small first batch and max_fail_percentage |
| Restarting instead of reloading | Dropped connections on every host | Use state: reloaded in a handler where the service supports it |
| shell for everything | Not idempotent, always reports changed | Use real modules, or creates and changed_when |
| Secrets in plain group_vars | Passwords end up in Git history | Ansible Vault or a secrets manager lookup |
| Static inventory on the cloud | Playbooks miss new servers or hit dead IPs | Use the aws_ec2 or azure_rm dynamic inventory plugin |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does agentless mean in Ansible? | Control node pushes modules over SSH, needs Python on hosts, nothing to install or patch |
| What is idempotency and why does it matter? | Modules check before acting, safe reruns, command and shell need changed_when |
| How do you roll out a change to 500 servers safely? | serial, max_fail_percentage, validate, handlers that reload, health checks, canary with --limit |
| Ansible or Terraform? | Terraform creates infrastructure with state; Ansible configures inside hosts; often used together |
| How do you handle secrets? | Ansible Vault, vault password from CI secrets, or lookups to a secrets manager |

#### A weak answer and a strong one

> Ansible is a configuration management tool. You write a playbook in YAML and it configures all the servers.

> Ansible pushes small modules over SSH, so hosts need only Python. Modules are idempotent, so a rerun is safe. For fleet changes I use serial batches with max_fail_percentage set to 0, validate config with nginx -t before replacing it, reload through handlers and finish each batch with a health check. That pattern turned a bad config typo from a full outage into a stopped run.

The strong answer shows the guard rails, not just the tool, and ties them to a failure the candidate actually prevented.

---

## 11. Try This Today

You can practise the full pattern for free on your laptop in about 30 minutes.

- **Get a host:** start an Ubuntu VM with Multipass, WSL or a free tier EC2 instance, and make sure you can SSH into it.
- **Install:** `pip install ansible ansible-lint` on your machine, then run `ansible all -i 'IP,' -u ubuntu -m ansible.builtin.ping`.
- **Write:** the playbook from this lesson with a small `nginx.conf.j2` template and a `/healthz` location returning 200.
- **Break it on purpose:** delete a semicolon in the template, run the playbook, and watch `validate` refuse the file while nginx keeps serving.
- **Rerun:** fix the typo, run twice, and confirm the second recap shows `changed=0`.

---

## 12. Key Takeaways

- Ansible is agentless: a control node pushes modules over SSH and reads JSON results.
- Dynamic inventory plugins keep the host list current on AWS, Azure and GCP.
- Idempotent modules make reruns safe; `--check --diff` shows changes before they happen.
- serial, max_fail_percentage, validate, reload handlers and health checks are what make fleet changes safe.
- Keep secrets in Ansible Vault and lint every playbook in CI.
- Next up is **CI/CD**, which runs these Terraform and Ansible changes through automated, reviewed pipelines.
