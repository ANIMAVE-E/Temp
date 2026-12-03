# Ansible Use Cases

*Ansible › Ansible Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-ansible-use-cases

Vanya was the only platform engineer at an edtech startup in Pune that ran online mock exams for engineering entrance tests. The company had 48 Ubuntu 24.04 servers on AWS: 8 web servers, 16 API servers, 20 background workers and 4 database servers. Every month two engineers gave up a full Saturday, about 9 hours, to SSH into each machine and run security updates. Setting up a new API server meant following a 40 step wiki page, which took close to 3 hours and was never done exactly the same way twice.

Releases were worse. Before a big mock exam weekend, Vanya pushed a new API build by hand to all 16 servers. On server 11 a config file was copied from an old folder, 1,800 students got errors for 25 minutes, and the support team received 340 angry emails. The CTO had heard that Ansible could help and asked a simple question in the Monday meeting: *"Where exactly would we use it?"*

This lesson answers that question: the concrete jobs Ansible does in real teams, and the jobs it should not be given.

![Map of this topic. At the top is Ansible Use Cases in a black box. Below it, inside a dashed box, are six parts. Config management, servers set up alike. Rolling deployments, a few servers at a time. Patching and compliance, updates and drift checks. Ad hoc operations, one command on many servers. Where it does not fit, where other tools win. And interview questions, what they ask.](../images/ansible-ansible-use-cases/1796031742389-447501721.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Ansible Is Used For

> 💡 **In one line**
> 
> Ansible is an open source, agentless automation tool that connects to machines over SSH or WinRM and brings them to a described state, so its main use cases are the repeatable jobs you would otherwise do by hand on many servers: configuring, deploying, patching, checking and running commands.

A good rule of thumb: if you have ever written the same steps in a wiki page, or SSHed into more than three servers to do the same thing, that job is an Ansible use case.

The free command line tool is `ansible-core` plus collections of modules. Red Hat sells **Ansible Automation Platform** on top for a web UI, access control and support, but this lesson needs only the free tool.

---

## 2. The Main Use Cases at a Glance

| Use case | Typical job | Ansible features you use |
|---|---|---|
| Configuration management | Install nginx, write configs, create users | Modules like apt, template, user, service, handlers |
| Application deployment | Ship a new build to 16 API servers | serial, max_fail_percentage, unarchive, uri |
| Patching | Monthly OS updates with safe reboots | apt or dnf modules, reboot module, serial |
| Security and compliance | Disable root SSH login, check drift | lineinfile with validate, --check --diff mode |
| Ad hoc operations | Check disk on all API servers right now | The ansible command with any module |
| Orchestration | Database first, then API, then web | Multiple plays in order, delegate_to, run_once |
| Network and Windows | Push VLAN config, manage Windows services | Network collections, WinRM, ansible.windows modules |

---

## 3. Use Case 1: Configuration Management

Configuration management means every server in a group ends up with the same packages, files, users and services, and stays that way. Ansible uses an **inventory** listing the servers and a **playbook** describing the end state.

```yaml
all:
  vars:
    ansible_user: ubuntu
  children:
    web:
      hosts:
        web[01:08].exam.internal:
    api:
      hosts:
        api[01:16].exam.internal:
    workers:
      hosts:
        worker[01:20].exam.internal:
    db:
      hosts:
        db[01:04].exam.internal:
```

*inventory.yml: Vanya's 48 servers in four groups. The range `web[01:08]` expands to web01 through web08.*

```yaml
- name: Configure web servers
  hosts: web
  become: true
  tasks:
    - name: Install nginx
      ansible.builtin.apt:
        name: nginx
        state: present
        update_cache: true
        cache_valid_time: 3600

    - name: Deploy the site config
      ansible.builtin.template:
        src: templates/exam-portal.conf.j2
        dest: /etc/nginx/sites-available/exam-portal.conf
        mode: "0644"
      notify: Reload nginx

    - name: Enable the site
      ansible.builtin.file:
        src: /etc/nginx/sites-available/exam-portal.conf
        dest: /etc/nginx/sites-enabled/exam-portal.conf
        state: link
      notify: Reload nginx

    - name: Keep nginx running at boot
      ansible.builtin.service:
        name: nginx
        state: started
        enabled: true

  handlers:
    - name: Reload nginx
      ansible.builtin.service:
        name: nginx
        state: reloaded
```

*web.yml: `become: true` runs tasks with sudo. The handler reloads nginx only when a config file actually changed.*

```bash
ansible-playbook -i inventory.yml web.yml
```

The recap from a first run on two fresh servers, then a second run a minute later:

```plaintext
PLAY RECAP *********************************************************************
web01.exam.internal        : ok=6    changed=4    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
web02.exam.internal        : ok=6    changed=4    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0

PLAY RECAP *********************************************************************
web01.exam.internal        : ok=5    changed=0    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
web02.exam.internal        : ok=5    changed=0    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
```

The first run installs nginx, writes the config, creates the link and fires the handler, so `changed=4`. The second run finds everything already correct and changes nothing. This property is called **idempotency**, and it is why you can run the same playbook every day without fear.

---

## 4. Use Case 2: Application Deployment Without Downtime

Vanya's bad release changed 16 servers by hand with no checks. Ansible turns a release into a **rolling deployment**: a few servers at a time leave the load balancer, get the new build, prove they are healthy and come back.

![Rolling deployment in two rows. First row: a batch of 4 servers chosen by serial 25 percent, the server leaves the load balancer because its ready file is removed, then open connections drain using wait_for with state drained, highlighted in yellow. Second row: the new release is unpacked, linked and restarted, highlighted in yellow, the health check uses the uri module until it returns 200, and finally the server is back in rotation before the next batch starts, shown in black.](../images/ansible-ansible-use-cases/1796031745612-651852413.png)

*Only a quarter of the API servers are ever out of service, and a failed health check stops the release.*

```yaml
- name: Release the exam API
  hosts: api
  become: true
  serial: "25%"
  max_fail_percentage: 0
  vars:
    release: "2026.11.3"
  tasks:
    - name: Mark the server as not ready for the load balancer
      ansible.builtin.file:
        path: /var/www/health/ready
        state: absent

    - name: Wait for open connections to drain
      ansible.builtin.wait_for:
        port: 8080
        state: drained
        timeout: 60

    - name: Unpack the new release
      ansible.builtin.unarchive:
        src: "https://artifacts.exam.internal/api/{{ release }}.tar.gz"
        dest: /opt/exam-api/releases
        remote_src: true

    - name: Point current at the new release
      ansible.builtin.file:
        src: "/opt/exam-api/releases/{{ release }}"
        dest: /opt/exam-api/current
        state: link

    - name: Restart the API
      ansible.builtin.systemd_service:
        name: exam-api
        state: restarted

    - name: Wait until the health check passes
      ansible.builtin.uri:
        url: http://127.0.0.1:8080/healthz
        status_code: 200
      register: health
      until: health.status == 200
      retries: 10
      delay: 3

    - name: Mark the server as ready again
      ansible.builtin.file:
        path: /var/www/health/ready
        state: touch
        mode: "0644"
```

*release.yml: the load balancer health check reads the ready file through nginx, so removing it takes the server out of rotation.*

- **serial: "25%":** runs the play on 4 of the 16 servers, then the next 4.
- **max_fail_percentage: 0:** one failed server stops the release before the next batch.
- **wait_for with state: drained:** waits until active connections on port 8080 close.
- **uri with until and retries:** checks the health endpoint every 3 seconds, up to 10 times.

---

## 5. Use Case 3: Patching and Security Compliance

Patching usually convinces managers. One playbook updates every server in small batches and reboots only where needed.

```yaml
- name: Monthly security patching
  hosts: all:!db
  become: true
  serial: 4
  tasks:
    - name: Upgrade all packages
      ansible.builtin.apt:
        upgrade: dist
        update_cache: true

    - name: Check whether a reboot is needed
      ansible.builtin.stat:
        path: /var/run/reboot-required
      register: reboot_flag

    - name: Reboot and wait for the server to return
      ansible.builtin.reboot:
        reboot_timeout: 600
      when: reboot_flag.stat.exists
```

*patch.yml: `all:!db` means every host except the db group, because databases get their own careful runbook. Ubuntu creates /var/run/reboot-required when a new kernel or core library needs a restart.*

Compliance is the other half. Security teams want proof that rules like *no root login over SSH* hold on every machine. Ansible can describe the rule and check it without changing anything.

```yaml
- name: SSH hardening baseline
  hosts: all
  become: true
  tasks:
    - name: Disable root login over SSH
      ansible.builtin.lineinfile:
        path: /etc/ssh/sshd_config
        regexp: "^#?PermitRootLogin"
        line: "PermitRootLogin no"
        validate: /usr/sbin/sshd -t -f %s
      notify: Restart ssh

  handlers:
    - name: Restart ssh
      ansible.builtin.service:
        name: ssh
        state: restarted
```

*hardening.yml: `validate` tests the new file with `sshd -t` before saving it, so a typo can never lock you out.*

```bash
ansible-playbook -i inventory.yml hardening.yml --check --diff --limit worker07.exam.internal
```

*`--check` is a dry run and `--diff` prints what would change.*

```plaintext
TASK [Disable root login over SSH] *********************************************
--- before: /etc/ssh/sshd_config (content)
+++ after: /etc/ssh/sshd_config (content)
@@ -30,7 +30,7 @@
 # Authentication:
 
 #LoginGraceTime 2m
-PermitRootLogin yes
+PermitRootLogin no
 #StrictModes yes
 #MaxAuthTries 6
 #MaxSessions 10

changed: [worker07.exam.internal]
```

That output is a drift report. Someone had turned root login back on for worker07 during an old debugging session and forgotten. Running the playbook without `--check` fixes it.

---

## 6. Use Case 4: Ad Hoc Operations and Incident Response

Not everything needs a playbook. During an incident you often want one answer from many servers, right now. The `ansible` command runs a single module across a group.

```bash
ansible api -i inventory.yml -m ansible.builtin.command -a "df -h /"
```

*Check disk space on all 16 API servers in one go.*

```plaintext
api02.exam.internal | CHANGED | rc=0 >>
Filesystem      Size  Used Avail Use% Mounted on
/dev/root        30G   11G   19G  37% /
api03.exam.internal | CHANGED | rc=0 >>
Filesystem      Size  Used Avail Use% Mounted on
/dev/root        30G   29G  1.2G  97% /
```

The output is trimmed to two hosts. A nearly full server stands out at once. The command module always reports CHANGED because Ansible cannot know what an arbitrary command did. A few more one liners:

```bash
ansible all -i inventory.yml -m ansible.builtin.ping
ansible api -i inventory.yml -m ansible.builtin.service -a "name=exam-api state=restarted" --become --limit api03.exam.internal
ansible workers -i inventory.yml -m ansible.builtin.shell -a "systemctl is-active exam-worker" -f 20
```

*`ping` tests SSH and Python, not ICMP. `--limit` narrows to one host. `-f 20` raises parallel connections from the default 5 to 20.*

> **Note**
> 
> If you run the same ad hoc command more than twice, turn it into a playbook and commit it to Git. Ad hoc commands are for questions; playbooks are for decisions.

---

## 7. Orchestration, Network, Windows, and Where Ansible Does Not Fit

Ansible also handles a few wider jobs. **Orchestration** means ordering work across tiers: one playbook can have a play for the database group, then the API group, then the web group, and later plays wait for earlier ones. **Network automation** uses collections such as `cisco.ios` and `arista.eos` that talk to switches over SSH or APIs instead of running Python on the device. **Windows** hosts are managed over WinRM or SSH with the `ansible.windows` collection.

It is just as important to know what to give other tools.

![Decision flow from top to bottom. First question: does the machine exist yet? If no, Terraform creates it, such as a VPC, EC2 or RDS, shown in grey. If yes, the next question: is it a Kubernetes workload? If yes, Helm or Argo CD deploys it, shown in grey. If no, the next question, highlighted in yellow: will you repeat it on many machines? If yes, write an Ansible playbook kept in Git and reviewed, shown in black. If no, just once, use an Ansible ad hoc command, which is quick and logged.](../images/ansible-ansible-use-cases/1796031747129-239950646.png)

*Ansible owns the space between creating machines and running containers on Kubernetes.*

| Job | Better tool | Why |
|---|---|---|
| Creating VPCs, EC2 instances, RDS databases | Terraform or OpenTofu | Keeps a state file and plans changes to cloud resources |
| Deploying apps onto Kubernetes | Helm, Kustomize, Argo CD | Kubernetes already reconciles desired state itself |
| Building container images | Dockerfile with docker build or Buildah | Images should be built once in CI, not configured live |
| Continuous drift correction every few minutes | Agent based tools like Puppet, or AAP schedules | Plain Ansible only runs when someone or something triggers it |

Ansible can create cloud resources through collections like `amazon.aws`, but it keeps no state file and cannot show a full plan. Most teams pair the two: Terraform builds the server, Ansible configures it.

---

## 8. Vanya's Fleet, Done Properly

Vanya automated the use cases above over three weeks, highest pain first.

1. **Inventory first:** wrote inventory.yml with the four groups and tested it with `ansible all -m ansible.builtin.ping`. All 48 servers answered pong.
2. **Patching next:** patch.yml ran across 44 servers in batches of 4. The monthly 9 hour Saturday became a 35 minute run on a Tuesday evening.
3. **The wiki becomes code:** the 40 step server setup page turned into a playbook. A new API server is ready in 12 minutes, identical to the others.
4. **Releases become rolling:** release.yml with `serial: "25%"` and a health check. A deliberately broken build in staging stopped after the first batch.
5. **Compliance on a schedule:** hardening.yml runs with `--check --diff` every Monday from a CI job, and any drift lands in Slack.
6. **Ad hoc during incidents:** disk, memory and service checks across a group take seconds instead of 16 SSH sessions.

> 💡 **What changed**
> 
> The steps were the same ones from the wiki page and the Saturday checklist. What changed was writing them once as code, running them the same way everywhere, and letting Ansible report exactly what changed.

The next exam weekend, 22,000 students logged in and the release went out in four batches with zero errors. The support inbox stayed quiet.

---

## 9. Myths and Mistakes

#### Common myths

**✅ Pros**

- Reality: Ansible is used daily for patching, deployments and compliance in banks, telecoms and startups.
- Reality: ansible-core is free and open source; the paid platform only adds a UI, RBAC and support.
- Reality: Ansible works best alongside Terraform, each doing its own job.
- Reality: network devices and Windows servers are fully supported through collections.

**❌ Cons**

- Myth: Ansible is only for installing packages on a few Linux boxes.
- Myth: you need to buy a licence to use Ansible at work.
- Myth: Ansible replaces Terraform, so pick one.
- Myth: Ansible only works on Linux servers.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running a release on all hosts at once | One bad build takes down every server together | Use serial and max_fail_percentage |
| Using shell or command for everything | Playbooks report changed every time and are not idempotent | Use real modules like apt, template and service |
| Using Ansible to create and track cloud resources | No state file, so deletes and drift are hard to see | Let Terraform provision, Ansible configure |
| Patching databases with the general playbook | A surprise reboot during peak hours | Exclude them with all:!db and give them their own runbook |
| Skipping --check --diff on risky changes | Surprises in production config files | Dry run against one host with --limit first |

---

## 10. Interview Questions on This Topic

Interviewers ask about use cases to check whether you have used Ansible on real servers.

| Question | What a strong answer includes |
|---|---|
| Where have you used Ansible? | Concrete jobs: patching, config, rolling releases, with numbers |
| How do you deploy with zero downtime? | serial, max_fail_percentage, drain, health check with uri |
| Ansible or Terraform for a new VPC? | Terraform for provisioning because of state and plan; Ansible for configuration |
| How do you prove servers are compliant? | --check --diff runs on a schedule, lineinfile with validate |
| When would you not use Ansible? | Kubernetes app deploys, image builds, constant drift correction |

#### A weak answer and a strong one

> Ansible is used for automation. We used it to install software on servers and it is easy because it uses YAML.

> I use Ansible for four things: configuration, patching, rolling releases and compliance checks. At my last job, patching 44 Ubuntu servers in batches of 4 with a reboot only when /var/run/reboot-required existed took a 9 hour manual job down to about 35 minutes. Releases used serial 25 percent with a health check, so a bad build stopped after one batch. For creating the servers we used Terraform, and Ansible took over once they existed.

The strong answer names specific use cases, explains a safe release and draws the line between provisioning and configuration.

---

## 11. Try This Today

You can try three use cases for free in about 30 minutes, with nothing but your laptop.

- **Install:** `pipx install ansible-core` on Linux or WSL, or `brew install ansible` on a Mac.
- **Get a target:** an Ubuntu VM from Multipass (`multipass launch --name lab`) or a free tier AWS instance you can SSH into with a key.
- **Ad hoc:** write a one host inventory and run `ansible all -i inventory.yml -m ansible.builtin.ping` and the `df -h /` command from section 6.
- **Configuration:** run web.yml from section 3 twice (use an empty template file to start) and compare `changed` in the two recaps.
- **Compliance:** run hardening.yml with `--check --diff` and read the diff before applying it.

---

## 12. Key Takeaways

- Ansible's core use cases are configuration management, application deployment, patching, compliance checks and ad hoc operations on machines that already exist.
- Idempotent modules mean the same playbook can run every day and only change what is wrong.
- serial, max_fail_percentage, connection draining and a uri health check turn a risky release into a rolling one.
- --check --diff makes Ansible a drift detector as well as a fixer.
- Terraform creates infrastructure, Kubernetes tools deploy to clusters, and Ansible configures the servers in between.
- Next up is **Ansible Workflow**, which walks through how an Ansible run actually happens, from inventory and playbook to the PLAY RECAP, and how teams fit it into Git and CI.
