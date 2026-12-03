# Ansible Architecture

*Ansible › Ansible Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-ansible-architecture

Charvi worked on the platform team of a payments company in Chennai. The company ran 220 Red Hat Enterprise Linux 9 servers on AWS, and a nightly Ansible job checked SSH hardening on all of them for the PCI DSS audit. The job had always run from a senior engineer's laptop with a cron entry. When that engineer moved teams, Charvi copied the playbooks to a new shared automation server, installed ansible-core with pip, set up the same cron line and moved on.

Eleven days later the auditor asked for the last report. The logs showed the job had "succeeded" every night, with exit code 0, but the recap was empty. It had not checked a single server. On the new box the AWS dynamic inventory could not load because the `boto3` library was missing, so Ansible found zero hosts, skipped the play and exited cleanly. The team spent two days re running checks and writing an explanation for the auditor.

Nothing was wrong with the playbook. Charvi simply did not know which parts of Ansible ran where, and what each part needed. That is what architecture means, and it is what this lesson covers.

![Map of this topic. At the top is Ansible Architecture in a black box. Below it, inside a dashed box, are six parts. Control node, where Ansible runs. Managed nodes, Linux, Windows and network devices. Inventory, static or dynamic. Modules versus plugins, where code runs. Collections and execution environments, packaged dependencies. And interview questions, what they ask.](../images/ansible-ansible-architecture/1796032145885-813732604.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Ansible Architecture Is

> 💡 **In one line**
> 
> Ansible architecture is a push model with one control node that holds ansible-core, the inventory, playbooks and collections, and connects over SSH, WinRM or network APIs to managed nodes, where small modules do the work and report JSON back, with no agent or central database required.

There is no Ansible server process that must always be running, and nothing is installed permanently on the machines you manage. That makes the design simple, but it also means every dependency must be present on the control node at the moment the run starts. Charvi learned that the hard way.

---

## 2. The Big Picture

![Ansible architecture from top to bottom. Three inputs point into the control node: the inventory, a static file or plugin; playbooks and roles, the desired state in YAML; and collections, which hold modules and plugins. The control node, highlighted in yellow, runs ansible-core with Python and ansible.cfg. From the control node three arrows go down: over SSH to Linux servers where Python runs modules; over WinRM or SSH to Windows servers that run PowerShell modules; and over network_cli or an API to switches and firewalls that need no Python. The three targets are shown in black.](../images/ansible-ansible-architecture/1796032146785-368706754.png)

*Everything starts on the control node. The managed nodes only receive work.*

| Component | Lives on | Job |
|---|---|---|
| ansible-core | Control node | The engine: parses playbooks, runs tasks, handles connections |
| ansible.cfg | Control node | Settings such as inventory path, forks and remote user |
| Inventory | Control node (static file or plugin) | Which hosts exist and how they are grouped |
| Playbooks and roles | Control node, usually from Git | The desired state, task by task |
| Collections | Control node | Packages of modules, plugins and roles, like amazon.aws |
| Modules | Copied to and run on managed nodes | Do one job, such as install a package or edit a file |
| Plugins | Control node only | Extend Ansible itself: connections, inventory, output, lookups |

---

## 3. The Control Node

The control node is any machine with ansible-core installed: a Linux server, a Mac, a CI runner or a container. Windows cannot be a control node natively, so Windows users run Ansible inside WSL. Teams usually pick one dedicated control node, or a platform like AWX or Red Hat Ansible Automation Platform, so every run uses the same versions.

```bash
ansible --version
```

*The first command to run on any control node. It tells you which ansible-core, which Python and which config file are in use.*

On Charvi's new automation server the output looked like this; your versions and paths will differ.

```plaintext
ansible [core 2.21.6]
  config file = /opt/automation/ansible.cfg
  configured module search path = ['/home/svc-ansible/.ansible/plugins/modules', '/usr/share/ansible/plugins/modules']
  ansible python module location = /usr/local/lib/python3.12/site-packages/ansible
  ansible collection location = /home/svc-ansible/.ansible/collections:/usr/share/ansible/collections
  executable location = /usr/local/bin/ansible
  python version = 3.12.9 (main, Jun 10 2025, 00:00:00) [GCC 11.5.0] (/usr/bin/python3.12)
  jinja version = 3.1.6
  pyyaml version = 6.0.2 (with libyaml v0.2.5)
```

Look at **python version**. Every Python library a plugin needs, such as `boto3` for the AWS inventory, must be installed for *that* interpreter. Installing it for a different Python on the same box does nothing.

---

## 4. Managed Nodes

A managed node is anything Ansible configures. What it needs depends on its type.

| Managed node | How Ansible connects | What it needs |
|---|---|---|
| Linux or Unix server | SSH, the default | An SSH login, Python 3 and usually sudo |
| Windows server | WinRM, PSRP or OpenSSH | PowerShell; modules are written in PowerShell |
| Network switch or firewall | network_cli over SSH, or httpapi and netconf | Nothing extra; modules run on the control node |
| Cloud API like AWS | HTTPS API calls from the control node | Credentials on the control node |

On a Linux node, Ansible copies a small module file over SSH into a temp folder, runs it with Python, collects the JSON result and deletes the file. Nothing stays running afterwards. Network devices usually cannot run Python, so their modules run on the control node and send CLI commands or API calls to the device instead.

---

## 5. Inventory: Static and Dynamic

A static inventory is a file you write by hand. In the cloud, servers come and go, so most teams use an **inventory plugin** that asks the cloud API for the current list on every run. Charvi's company used the AWS one.

```yaml
plugin: amazon.aws.aws_ec2
regions:
  - ap-south-1
filters:
  instance-state-name: running
  tag:Env: prod
keyed_groups:
  - key: tags.Role
    prefix: role
hostnames:
  - private-ip-address
```

*inventory/aws_ec2.yml. The file name must end in aws_ec2.yml or aws_ec2.yaml. keyed_groups turns a tag Role=payments into a group called role_payments.*

```bash
ansible-inventory -i inventory/aws_ec2.yml --graph
```

```plaintext
@all:
  |--@ungrouped:
  |--@aws_ec2:
  |  |--10.20.1.14
  |  |--10.20.1.37
  |  |--10.20.2.51
  |--@role_payments:
  |  |--10.20.1.14
  |  |--10.20.1.37
  |--@role_ledger:
  |  |--10.20.2.51
```

*Trimmed output with the plugin working. The real list had 220 hosts.*

This plugin runs on the control node and needs `boto3` and `botocore` there. On the new box they were missing, and the nightly log showed this:

```plaintext
[WARNING]:  * Failed to parse /opt/automation/inventory/aws_ec2.yml with auto plugin: Failed to import the required Python library (botocore and boto3)
[WARNING]: Unable to parse /opt/automation/inventory/aws_ec2.yml as an inventory source
[WARNING]: No inventory was parsed, only implicit localhost is available
[WARNING]: provided hosts list is empty, only localhost is available. Note that the implicit localhost does not match 'all'
```

*Trimmed. Only warnings, no error, and the play matched no hosts, so ansible-playbook still exited with 0.*

> **Note**
> 
> Always alert on an empty or unusually small host list in scheduled jobs. A run that touches zero hosts is not a success, even if the exit code says so.

---

## 6. Modules and Plugins: Where Code Runs

This is the distinction interviewers love. **Modules** are the units of work that run on the managed node, or on the control node for network and cloud targets. **Plugins** extend Ansible itself and always run on the control node.

![Where code runs during one task, in two rows. First row: the inventory plugin builds the host list. The connection plugin opens SSH or WinRM. The module runs on the managed node, highlighted in yellow. Second row: a JSON result comes back saying ok, changed or failed. The callback plugin prints the output. Finally the PLAY RECAP is shown on the control node, in black.](../images/ansible-ansible-architecture/1796032147499-768630181.png)

*Only the yellow step runs on the managed node. Every plugin runs on the control node.*

| Plugin type | What it does | Example |
|---|---|---|
| connection | How to reach a host | ssh, winrm, psrp, local |
| inventory | Builds the host list from a source | amazon.aws.aws_ec2, yaml, ini |
| become | How to gain privileges | sudo, su, runas |
| callback | Formats and sends output | default, json, profile_tasks |
| lookup | Reads data on the control node | file, env, password |
| filter | Transforms data in Jinja2 | to_json, regex_replace, default |
| strategy | Controls task order across hosts | linear, free |

```bash
ansible-doc -t connection -l
```

*Lists installed connection plugins. Swap connection for inventory, callback or lookup to explore other types.*

```plaintext
ansible.builtin.local execute on controller
ansible.builtin.psrp  Run tasks over Microsoft PowerShell Remoting Protocol
ansible.builtin.ssh   connect via SSH client binary
ansible.builtin.winrm Run tasks over Microsoft's WinRM
```

*Output from a plain ansible-core install with no extra collections.*

---

## 7. Collections and Execution Environments

ansible-core ships only the `ansible.builtin` modules and plugins. Everything else, from AWS to Cisco, comes in **collections** from Ansible Galaxy or Red Hat Automation Hub. Pin them in a requirements file and install with `ansible-galaxy collection install -r requirements.yml`.

```yaml
collections:
  - name: amazon.aws
    version: ">=10.0.0,<11.0.0"
  - name: ansible.posix
    version: ">=2.0.0,<3.0.0"
```

*requirements.yml. Version ranges stop a surprise major upgrade.*

Collections still need their own Python libraries, and those live outside Galaxy. An **execution environment** (EE) solves this by packing ansible-core, collections, Python libraries and system packages into one container image. You describe it in a file and build it with `ansible-builder`.

```yaml
version: 3

images:
  base_image:
    name: quay.io/fedora/fedora:42

dependencies:
  python_interpreter:
    package_system: python3
    python_path: /usr/bin/python3
  ansible_core:
    package_pip: ansible-core==2.21.6
  ansible_runner:
    package_pip: ansible-runner
  galaxy: requirements.yml
  python:
    - boto3>=1.35
    - botocore>=1.35
```

*execution-environment.yml in the ansible-builder version 3 format.*

```bash
ansible-builder build -t registry.example.in/payments/ee-aws:1.4 -f execution-environment.yml
ansible-navigator run playbooks/harden.yml -i inventory/aws_ec2.yml --eei registry.example.in/payments/ee-aws:1.4 --mode stdout
```

*Build the image with Podman (the default) or Docker, then run the playbook inside it. `--eei` picks the execution environment image.*

The same image runs on a laptop, in CI and in AWX or Ansible Automation Platform, so "it works on my machine" stops being a thing.

---

## 8. Charvi's Fix, Done Properly

1. **Map the parts:** Charvi listed what ran where: inventory plugin and boto3 on the control node, modules on the 220 RHEL servers.
2. **Pin collections:** requirements.yml with version ranges went into the Git repo.
3. **Build one EE:** execution-environment.yml with ansible-core, amazon.aws, ansible.posix and boto3, tagged `ee-aws:1.4`.
4. **Run inside it:** the cron job now calls ansible-navigator with `--eei`, so the box's own Python no longer matters.
5. **Guard the host count:** a pre check runs `ansible-inventory --list` and fails the job if fewer than 200 hosts come back.
6. **Save the evidence:** the recap and a JSON callback output are stored for the auditor every night.

> 💡 **What changed**
> 
> The hardening playbook stayed exactly the same. What changed was knowing that plugins and their Python libraries live on the control node, modules run on the targets, and the whole control side can be packed into one versioned image.

At the next quarterly audit Charvi handed over 90 nightly reports, each listing all 220 hosts with `failed=0`. The review took 40 minutes instead of two days.

---

## 9. Myths and Mistakes

#### Common myths

**✅ Pros**

- Reality: Ansible needs no daemon or agent; only the control node has Ansible installed.
- Reality: plugins run on the control node, while modules usually run on the managed node.
- Reality: network modules mostly run on the control node, so switches need no Python.
- Reality: AWX and Automation Platform add a UI and API on top of the same ansible-core.

**❌ Cons**

- Myth: Ansible needs a central server running all the time.
- Myth: modules and plugins are two names for the same thing.
- Myth: every managed device must have Python installed.
- Myth: Automation Platform is a different engine from open source Ansible.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Installing plugin libraries on the managed nodes | The inventory plugin still fails on the control node | Install them where ansible --version says Python is |
| Treating exit code 0 as proof of work | Zero matched hosts looks like success | Check the host count and the recap |
| Unpinned collections on each machine | Different behaviour on laptop and server | requirements.yml with version ranges |
| Trying to run Ansible natively on Windows | The control node will not work | Use WSL, a Linux VM or a container |
| Mixing system and pip installs of Ansible | Two versions, confusing paths | One install method, or an execution environment |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Explain Ansible's architecture | Control node, inventory, playbooks, modules, plugins, managed nodes, push over SSH |
| Module vs plugin? | Modules do work on targets; plugins extend Ansible on the control node |
| What does a managed Linux node need? | SSH access, Python 3, sudo if become is used |
| How does Ansible manage a Cisco switch? | network_cli or API, modules run on the control node |
| What is an execution environment? | Container image with ansible-core, collections and Python deps, built by ansible-builder |

#### A weak answer and a strong one

> Ansible has a master and nodes, and the master sends playbooks to the nodes, which run them.

> Ansible is a push model with no agents. One control node holds ansible-core, the inventory, playbooks and collections. For each task, a connection plugin opens SSH or WinRM, the module is copied over and run on the managed node, and JSON comes back to a callback plugin that prints it. Plugins always run on the control node, which is why a missing boto3 there once left our AWS dynamic inventory empty. We now run everything in an execution environment built with ansible-builder.

The strong answer separates modules from plugins, shows where each runs and backs it with a real failure.

---

## 11. Try This Today

Explore the architecture on your own laptop in about 20 minutes, for free.

- **Install:** `pipx install ansible-core` on Linux or WSL, or `brew install ansible` on a Mac, then run `ansible --version` and note the Python path.
- **List plugins:** run `ansible-doc -t connection -l`, then the same with `inventory` and `callback`.
- **Watch a module run:** run `ansible localhost -m ansible.builtin.ping -vvv` and find the line where an AnsiballZ file is executed.
- **Install a collection:** `ansible-galaxy collection install amazon.aws`, then run `ansible-doc amazon.aws.aws_ec2 -t inventory` and read its requirements section.

---

## 12. Key Takeaways

- Ansible is agentless and push based: one control node, many managed nodes, no central database.
- Modules do the work and usually run on the managed node; plugins extend Ansible and run on the control node.
- Linux nodes need SSH and Python, Windows nodes use PowerShell modules, and network modules run on the control node.
- Dynamic inventory plugins and their Python libraries must be installed on the control node.
- Execution environments pack ansible-core, collections and Python dependencies into one container image.
- Next up is **Ansible vs Terraform**, which compares the two tools side by side and shows how teams use them together.
