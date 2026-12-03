# What is Ansible?

*Ansible › Ansible Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-what-is-ansible

Advik was the only DevOps engineer at an edtech company in Hyderabad that ran online exams for engineering colleges. The platform sat on 40 Ubuntu servers on AWS, all behind nginx. One Thursday the support team escalated a problem: students could not upload assignment PDFs larger than 1 MB. nginx was rejecting them with `413 Request Entity Too Large`. The fix was one line in the nginx config, changed on all 40 servers before the submission deadline on Friday night.

Advik wrote a quick bash loop that connected to each server with SSH, ran `sed` on the config and reloaded nginx. It took 80 minutes to finish and printed hundreds of lines nobody could read. On Friday morning about 2,300 students still got the 413 error. Three servers had been unreachable during the loop, and two older servers had a slightly different config line, so `sed` matched nothing and reported nothing. The loop said nothing about any of this. Advik needed a tool that knew which servers it had changed, which it had skipped and which had failed. That tool is Ansible.

![Map of this topic. At the top is What is Ansible. Below it, inside a dashed box, are six parts. First row: agentless automation, SSH plus YAML files. Building blocks, inventory, modules and playbooks. How a task runs, push, run and report back. Second row: first commands, ping and a playbook. Ansible at work, Advik's upload limit fix. And interview questions, what they really ask.](../images/ansible-what-is-ansible/1796031582474-773509725.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Ansible Actually Is

> 💡 **In one line**
> 
> Ansible is a free and open source automation tool that connects to your servers over SSH, runs small programs called modules to bring each server to the state you described in YAML, and reports exactly what it changed, with no agent installed on the servers.

Ansible was first released in 2012 and Red Hat bought the company behind it in 2015. It is written in Python. Today it comes in two forms you will see on job descriptions. **ansible-core** is the engine plus the built in modules. The **ansible** package installs ansible-core together with a large set of community collections for clouds, network devices and more. Red Hat also sells **Red Hat Ansible Automation Platform**, which adds a web UI, access control and scheduling on top for large teams.

The key word is **agentless**. Tools like Puppet and Chef need their own agent program running on every server. Ansible only needs what a Linux server already has: an SSH server and Python. You install Ansible on one machine, and that machine drives everything else.

> If you can SSH into a server, Ansible can manage it.

---

## 2. The Building Blocks

A handful of words come up in every Ansible conversation. Learn them once and every playbook becomes readable.

| Term | What it is | Example |
|---|---|---|
| Control node | The machine where Ansible is installed and run | Your laptop in WSL, a CI runner, a bastion host |
| Managed node | A server Ansible configures; needs SSH and Python | web-01, db-01 |
| Inventory | A file or script listing hosts and groups | inventory.ini with [web] and [db] groups |
| Module | A small unit of work Ansible ships to a host | ansible.builtin.apt, ansible.builtin.copy |
| Task | One call to a module with its arguments | Install nginx |
| Play | A set of tasks aimed at a group of hosts | Prepare web servers |
| Playbook | A YAML file holding one or more plays | site.yml |
| Role and collection | Ways to package and share playbook content | A role for nginx, the amazon.aws collection |

Module names like `ansible.builtin.apt` are called fully qualified collection names. The first two parts say which collection the module lives in. Writing the full name is the recommended style, because it removes any doubt about which module will run.

---

## 3. How Ansible Runs a Task

Ansible uses a **push** model. Nothing happens on the servers until you run a command on the control node. Then, for every host and every task, the same short cycle repeats.

![How Ansible runs one task, from top to bottom. The control node reads the playbook and inventory. It opens an SSH connection, one per managed host. It copies the module, a small Python file, to a temp folder, highlighted in yellow. It runs the module with python3 on the host, highlighted in yellow. The module returns JSON and the temp file is deleted. At the bottom, the result appears on screen as ok, changed, failed or unreachable.](../images/ansible-what-is-ansible/1796031584008-521320659.png)

*Every task is a short visit: copy a module, run it, collect the result, clean up.*

The result of each task is one of a few states. **ok** means the host was already correct and nothing changed. **changed** means Ansible had to change something. **failed** means the module ran and hit an error. **unreachable** means Ansible could not even connect. Those four words are exactly what Advik's bash loop could not give.

![Ansible architecture. Two inputs at the top: the inventory, which lists hosts and groups, and the playbook, tasks written in YAML. Both point to the control node, a Linux or macOS machine with Ansible, highlighted in yellow. From the control node, arrows go to three targets: web servers over SSH, database servers over SSH, and Windows hosts over WinRM or SSH. Each target has no agent installed.](../images/ansible-what-is-ansible/1796031584914-106886904.png)

*One control node, many managed nodes, and no agent running anywhere.*

> **Note**
> 
> The control node must be Linux or macOS. On a Windows laptop you run Ansible inside WSL. Windows servers can still be managed nodes, reached over WinRM or SSH with modules from the ansible.windows collection.

---

## 4. Installing Ansible and Your First Commands

The simplest install is with pipx or pip on the control node. Most distributions also package it, for example `sudo apt install ansible` on Ubuntu, though that version can lag behind.

```bash
pipx install --include-deps ansible
ansible --version
```

*pipx keeps Ansible in its own virtual environment so it does not clash with system Python packages.*

```plaintext
ansible [core 2.21.6]
  config file = None
  python version = 3.12.3
  jinja version = 3.1.6
```

The output above is trimmed from a Mac; your versions will differ. Next, tell Ansible which servers exist. An inventory in INI format is the easiest start.

```plaintext
[web]
web-01 ansible_host=10.0.1.11
web-02 ansible_host=10.0.1.12

[db]
db-01 ansible_host=10.0.2.21

[all:vars]
ansible_user=ubuntu
```

*inventory.ini: two groups, the real IP of each host, and the SSH user for all of them.*

#### Can Ansible reach my servers?

```bash
ansible all -i inventory.ini -m ansible.builtin.ping
```

*`-m` picks the module. The ping module logs in, checks Python and answers pong. It is not an ICMP ping.*

```plaintext
web-01 | SUCCESS => {
    "ansible_facts": {
        "discovered_interpreter_python": "/usr/bin/python3.12"
    },
    "changed": false,
    "ping": "pong"
}
web-02 | SUCCESS => {
    "ansible_facts": {
        "discovered_interpreter_python": "/usr/bin/python3.12"
    },
    "changed": false,
    "ping": "pong"
}
db-01 | UNREACHABLE! => {
    "changed": false,
    "msg": "Failed to connect to the host via ssh: ssh: connect to host 10.0.2.21 port 22: Connection timed out",
    "unreachable": true
}
```

These are **ad hoc commands**: one module, run once, from the command line. Notice how clearly db-01 is reported as unreachable instead of being silently skipped. Ad hoc commands are handy for quick checks, like uptime on every web server.

```bash
ansible web -i inventory.ini -a "uptime"
```

*With no `-m`, Ansible uses the command module and runs the text after `-a`.*

```plaintext
web-01 | CHANGED | rc=0 >>
 11:02:45 up 23 days,  4:11,  1 user,  load average: 0.08, 0.05, 0.01
web-02 | CHANGED | rc=0 >>
 11:02:45 up 23 days,  4:09,  1 user,  load average: 0.12, 0.07, 0.02
```

The command module always reports CHANGED because Ansible cannot know what an arbitrary command did. Purpose built modules know better, which is why playbooks use them.

---

## 5. Your First Playbook

A playbook writes down the state you want, not the keystrokes to get there.

```yaml
---
- name: Prepare web servers
  hosts: web
  become: true
  tasks:
    - name: Install nginx
      ansible.builtin.apt:
        name: nginx
        state: present
        update_cache: true
        cache_valid_time: 3600

    - name: Make sure nginx is running and enabled
      ansible.builtin.service:
        name: nginx
        state: started
        enabled: true

    - name: Create the deploy user
      ansible.builtin.user:
        name: deploy
        groups: www-data
        append: true
        shell: /bin/bash
```

*site.yml*

- **hosts: web:** run this play on every host in the web group of the inventory.
- **become: true:** use sudo on the host, because installing packages needs root.
- **state: present:** make sure nginx is installed; do nothing if it already is.
- **cache_valid_time: 3600:** refresh the apt cache only if it is older than an hour.
- **append: true:** add deploy to www-data without removing it from other groups.

```bash
ansible-playbook -i inventory.ini site.yml
```

```plaintext
PLAY [Prepare web servers] *****************************************************

TASK [Gathering Facts] *********************************************************
ok: [web-01]
ok: [web-02]

TASK [Install nginx] ***********************************************************
changed: [web-01]
changed: [web-02]

TASK [Make sure nginx is running and enabled] **********************************
ok: [web-01]
ok: [web-02]

TASK [Create the deploy user] **************************************************
changed: [web-01]
changed: [web-02]

PLAY RECAP *********************************************************************
web-01  : ok=4  changed=2  unreachable=0  failed=0  skipped=0  rescued=0  ignored=0
web-02  : ok=4  changed=2  unreachable=0  failed=0  skipped=0  rescued=0  ignored=0
```

This is a first run against two fresh Ubuntu 24.04 servers, with the recap spacing trimmed. The service task shows ok because Ubuntu starts nginx right after installing it. Run the same playbook again and every task shows ok with `changed=0`. That property is called **idempotency**: running a playbook many times gives the same end state and only changes what is wrong.

---

## 6. Ansible Compared With Other Tools

|  | Ansible | Bash over SSH | Puppet | Terraform |
|---|---|---|---|---|
| Agent on servers | No | No | Yes | No, talks to cloud APIs |
| Language | YAML playbooks | Shell script | Puppet DSL | HCL |
| Model | Push from control node | Push | Agents pull every 30 minutes by default | Plan and apply |
| Safe to rerun | Yes, modules are idempotent | Only if you write it carefully | Yes | Yes |
| Best at | Configuring servers, deploying apps | Small one off jobs | Keeping big fleets in shape | Creating cloud resources |
| Clear per host report | Yes, the play recap | No | Yes, in its reports | Yes, per resource |

Ansible and Terraform are often used together. Terraform creates the servers, Ansible configures what runs on them. You will compare them properly later in this course.

---

## 7. Advik's Upload Limit, Fixed Properly

Here is the Friday fix redone with Ansible. Instead of editing a line that might not match, Advik puts the setting in its own file under `/etc/nginx/conf.d`, which the default Ubuntu nginx config already includes inside the http block.

```yaml
---
- name: Raise the upload limit on web servers
  hosts: web
  become: true
  serial: 10
  tasks:
    - name: Set client_max_body_size to 25m
      ansible.builtin.copy:
        dest: /etc/nginx/conf.d/uploads.conf
        content: "client_max_body_size 25m;\n"
        owner: root
        group: root
        mode: "0644"
      notify: Reload nginx

  handlers:
    - name: Reload nginx
      ansible.builtin.service:
        name: nginx
        state: reloaded
```

*uploads.yml: serial: 10 updates ten servers at a time, and the handler reloads nginx only on servers where the file changed.*

1. **Check reach first:** `ansible web -i inventory.ini -m ansible.builtin.ping` lists the three dead servers before anything changes.
2. **Preview:** `ansible-playbook -i inventory.ini uploads.yml --check --diff` shows the new file on each host without writing it.
3. **Apply:** run the playbook for real, ten servers per batch.
4. **Read the recap:** 37 hosts show `changed=2`, 3 show `unreachable=1`.
5. **Fix the rest:** once the three servers are back, rerun with `--limit web-17,web-23,web-31`, or simply rerun the whole playbook, since finished hosts just report ok.

```plaintext
PLAY RECAP *********************************************************************
web-01  : ok=3  changed=2  unreachable=0  failed=0  skipped=0  rescued=0  ignored=0
web-02  : ok=3  changed=2  unreachable=0  failed=0  skipped=0  rescued=0  ignored=0
web-17  : ok=0  changed=0  unreachable=1  failed=0  skipped=0  rescued=0  ignored=0
...
```

*Trimmed recap from the real run. Each line is one server, so a problem cannot hide.*

The whole run took about four minutes. The two older servers with the odd config line did not matter, because the playbook never searched for an old line. It wrote a known file. Saturday's submissions went through without a single 413.

> 💡 **What changed**
> 
> Advik still used SSH, still used the same servers and still changed one nginx setting. What changed was describing the result instead of the keystrokes, and getting a per server report of ok, changed and unreachable instead of a wall of text.

---

## 8. Common Myths

**✅ Pros**

- Reality: Ansible needs no agent; SSH and Python on the host are enough for most modules.
- Reality: playbooks are YAML, and you can read one on your first day without knowing Python.
- Reality: Ansible manages Windows servers, network switches and cloud APIs too.
- Reality: the free open source tool is complete; the paid platform adds a UI and team features.

**❌ Cons**

- Myth: you must install an Ansible agent on every server.
- Myth: you need to be a Python developer to use Ansible.
- Myth: Ansible only works with Linux servers.
- Myth: Ansible is a paid Red Hat product.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using command or shell for everything | Tasks always report changed and are not safe to rerun | Use purpose built modules like apt, copy, service |
| Editing lines with sed through shell | Silent no match on servers with a different line | Manage a whole file with copy or template |
| Ignoring the play recap | Unreachable and failed hosts go unnoticed | Read the recap after every run |
| Skipping --check on production | A typo changes 40 servers at once | Preview with --check --diff, then use serial |
| Short module names like apt | Ambiguity when collections add modules with the same name | Write fully qualified names like ansible.builtin.apt |

---

## 10. Interview Questions on This Topic

This is usually the first Ansible question in a DevOps interview, and the follow ups go deep quickly.

| Question | What a strong answer includes |
|---|---|
| What is Ansible? | Open source, agentless, push over SSH, YAML playbooks, idempotent modules |
| What does agentless mean? | No daemon on hosts; needs SSH and Python; modules are copied, run and removed |
| Control node vs managed node? | Control node runs Ansible on Linux or macOS; managed nodes are the targets |
| Ad hoc command vs playbook? | Ad hoc is one module run once; a playbook is versioned, ordered and repeatable |
| What is idempotency? | Rerunning gives the same state; second run reports changed=0 |

#### A weak answer and a strong one

> Ansible is a tool to automate servers. You write scripts and it runs them on many machines.

> Ansible is an open source, agentless automation tool. A control node reads an inventory and YAML playbooks, connects over SSH, pushes small Python modules to each host, runs them and removes them. Modules are idempotent, so the second run reports changed=0. I used it to change an nginx setting on 40 servers in four minutes, and the play recap showed exactly which three hosts were unreachable.

The strong answer explains the mechanism, names idempotency and ends with a real result, which gives the interviewer something concrete to dig into.

---

## 11. Try This Today

You can practise for free in about 20 minutes, even without any servers, by managing your own machine.

- **Get a Linux shell:** WSL on Windows with `wsl --install`, or a Multipass VM on a Mac with `multipass launch --name lab`.
- **Install Ansible:** `pipx install --include-deps ansible`, then `ansible --version`.
- **Ping yourself:** `ansible localhost -m ansible.builtin.ping` works with no inventory, because localhost is built in.
- **Run a playbook:** write a play with `hosts: localhost` and `connection: local` that creates a folder with `ansible.builtin.file`, run it twice, and compare the two recaps.

---

## 12. Key Takeaways

- Ansible is an open source, agentless automation tool that works over SSH and is driven by YAML playbooks.
- A control node reads the inventory and playbook, copies modules to each host, runs them and collects JSON results.
- Every task ends as ok, changed, failed or unreachable, and the play recap shows this per host.
- Purpose built modules are idempotent, so rerunning a playbook only fixes what is wrong.
- Describe the end state, like a whole config file, instead of editing lines with shell commands.
- Next up is **Why Ansible?**, which looks at why teams choose it over bash scripts, Puppet and Chef, and where it is not the right fit.
