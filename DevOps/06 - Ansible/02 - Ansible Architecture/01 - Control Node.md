# Control Node

*Ansible › Ansible Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-control-node

Aadhya worked as a DevOps engineer at an edtech company in Pune that ran live coding classes every evening. The platform sat on 48 Ubuntu web servers on AWS in the Mumbai region, and four engineers managed them with Ansible. Each engineer ran playbooks from their own laptop. One laptop had ansible-core 2.16 from an old Homebrew install, another had 2.21 in a virtual environment, and nobody had ever written down which collections were installed where.

One Wednesday at 7:40 PM Aadhya started a rolling nginx change from home over the office VPN. At server 29 of 48 the VPN dropped. The SSH sessions died, the run stopped, and 19 servers were left with the old config while the load balancer mixed traffic across both versions. For 22 minutes about 3,400 students saw 502 errors in the middle of a live class. When a teammate tried to finish the run from a different laptop, a task failed with an unsupported parameter error, because that laptop had an older module.

Nothing was wrong with the playbook. The problem was the machine running it. That machine has a name in Ansible: the **control node**.

![Map of this topic. At the top is Control Node. Below it, inside a dashed box, are six parts. First row: what it is, where Ansible runs. What can be one, Linux, macOS, WSL and CI. ansible.cfg, which config wins. Second row: pinned versions, core and collections. Where it should live, laptop, bastion or CI. And interview questions, what they ask.](../images/ansible-control-node/1796031724214-637422368.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Control Node Is

> 💡 **In one line**
> 
> The control node is the machine where Ansible is installed and where you run `ansible`, `ansible-playbook` and the other Ansible commands; it reads your playbooks and inventory, opens connections to the managed nodes and collects every result.

Ansible has two kinds of machines. The **control node** does all the thinking: it parses YAML, works out variables and templates, decides which hosts run which tasks and in what order, and prints the results. The **managed nodes** are the servers being configured. They only run the small pieces of module code the control node sends them.

Any machine with ansible-core installed can be a control node. Your laptop is one the moment you run `pip install ansible-core`. A team can have many control nodes, and a single run from one of them can target one server or a thousand.

> The managed nodes decide nothing. Every decision in an Ansible run happens on the control node.

---

## 2. What Can and Cannot Be a Control Node

The control node needs a POSIX style operating system and a recent Python. Current ansible-core releases, including 2.21 used in this lesson, need Python 3.12 or newer on the control node.

| Machine | Works as a control node? | Notes |
|---|---|---|
| Ubuntu 24.04, Debian 12 and similar | Yes | Ubuntu 24.04 ships Python 3.12, so a venv works straight away |
| RHEL 9, Rocky Linux 9, AlmaLinux 9 | Yes | Default python3 is 3.9, so install the python3.12 package for the venv |
| macOS | Yes | Fine for learning; laptop sleep and VPN drops make it a poor place for production runs |
| Windows | Not natively | Use WSL with Ubuntu; Windows servers can still be managed nodes |
| A container image | Yes | Execution environments package ansible-core, collections and Python libraries together |
| CI runners such as GitHub Actions or GitLab | Yes | Every run starts clean, which is great for repeatability |

Notice the Windows row. Ansible manages Windows servers well over WinRM or SSH, but the commands themselves must run on Linux, macOS or WSL.

---

## 3. What Lives on the Control Node

Everything Ansible needs for a run sits on the control node. The managed nodes hold none of it.

- **ansible-core and Python:** the engine itself and the interpreter it runs on.
- **Collections:** packages of modules and plugins such as `community.general` or `amazon.aws`, installed with `ansible-galaxy`.
- **Playbooks, roles and inventory:** usually a Git checkout of your automation repo.
- **ansible.cfg:** settings such as forks, the remote user and the inventory path.
- **Credentials:** the SSH private key, the vault password file and any cloud credentials the inventory plugins need.

![How a control node connects to the fleet, in two rows. First row: the Git repo with playbooks, inventory and config feeds the control node, which runs ansible-core on Python 3.12 and is highlighted in yellow. Second row: the control node opens SSH sessions with the deploy key, 20 forks in parallel, which reach the 48 web servers, the managed nodes, shown in black.](../images/ansible-control-node/1796031729953-261574092.png)

*The control node holds the code, the tools and the keys. The managed nodes only receive tasks.*

That last point matters. A control node that can reach every server with sudo rights is the most valuable machine in your setup. Treat it like production, not like a personal scratchpad.

---

## 4. Installing It Properly

Ansible comes in two Python packages. `ansible-core` is the engine with the `ansible.builtin` modules. `ansible` is a bigger bundle that adds a large set of community collections on top. For a team, installing `ansible-core` plus only the collections you use keeps things small and predictable.

Aadhya put the versions in a file so every control node installs exactly the same thing.

```plaintext
ansible-core==2.21.6
ansible-lint==26.11.1
```

*requirements.txt in the root of the automation repo. Exact versions, not open ranges.*

```bash
sudo apt update && sudo apt install -y python3-venv git tmux
python3 -m venv /opt/ansible/venv
/opt/ansible/venv/bin/pip install -r requirements.txt
/opt/ansible/venv/bin/ansible --version
```

*A virtual environment keeps Ansible away from the system Python, so an OS upgrade cannot break it and nobody needs sudo for pip.*

On an Ubuntu 24.04 control node the version check looks like this; your paths will differ.

```plaintext
ansible [core 2.21.6]
  config file = /opt/ansible/edu-infra/ansible.cfg
  configured module search path = ['/home/ops/.ansible/plugins/modules', '/usr/share/ansible/plugins/modules']
  ansible python module location = /opt/ansible/venv/lib/python3.12/site-packages/ansible
  ansible collection location = /opt/ansible/edu-infra/collections
  executable location = /opt/ansible/venv/bin/ansible
  python version = 3.12.3 (main, Nov  6 2025, 13:44:16) [GCC 13.3.0] (/opt/ansible/venv/bin/python3)
  jinja version = 3.1.6
  pyyaml version = 6.0.2 (with libyaml v0.2.5)
```

Read it line by line. `config file` tells you which ansible.cfg is active. `ansible collection location` tells you where collections are loaded from. `python version` is the control node's Python, which is separate from whatever Python the managed nodes use.

#### Pin the collections too

```yaml
---
collections:
  - name: community.general
    version: ">=10.0.0,<11.0.0"
  - name: ansible.posix
    version: ">=2.0.0,<3.0.0"
  - name: amazon.aws
    version: ">=9.0.0,<10.0.0"
```

*collections/requirements.yml. Locking the major version stops a surprise breaking change on the next install.*

```bash
ansible-galaxy collection install -r collections/requirements.yml -p ./collections
```

*`-p ./collections` installs them inside the project, so they match the `collections_path` in ansible.cfg below.*

---

## 5. ansible.cfg and Which Config Wins

Ansible reads only one config file per run, and it picks the first one it finds in this order:

1. The path in the `ANSIBLE_CONFIG` environment variable.
2. `ansible.cfg` in the current directory.
3. `~/.ansible.cfg` in your home directory.
4. `/etc/ansible/ansible.cfg`.

Files are not merged. If an ansible.cfg exists in the folder you run from, your home and system files are ignored completely. That is why the project file is the one to commit.

```plaintext
[defaults]
inventory = inventory/prod.yml
collections_path = ./collections
remote_user = deploy
private_key_file = ~/.ssh/ansible_deploy
forks = 20
interpreter_python = auto_silent

[ssh_connection]
pipelining = True
```

*ansible.cfg in the project root. forks raises parallel hosts from the default of 5 to 20.*

```bash
ansible-config dump --only-changed
```

*Shows only the settings that differ from the defaults, and which file each one came from.*

```plaintext
COLLECTIONS_PATHS(/opt/ansible/edu-infra/ansible.cfg) = ['/opt/ansible/edu-infra/collections']
CONFIG_FILE() = /opt/ansible/edu-infra/ansible.cfg
DEFAULT_FORKS(/opt/ansible/edu-infra/ansible.cfg) = 20
DEFAULT_HOST_LIST(/opt/ansible/edu-infra/ansible.cfg) = ['/opt/ansible/edu-infra/inventory/prod.yml']
DEFAULT_PRIVATE_KEY_FILE(/opt/ansible/edu-infra/ansible.cfg) = /home/ops/.ssh/ansible_deploy
DEFAULT_REMOTE_USER(/opt/ansible/edu-infra/ansible.cfg) = deploy
INTERPRETER_PYTHON(/opt/ansible/edu-infra/ansible.cfg) = auto_silent
```

> **Note**
> 
> Ansible ignores an ansible.cfg in the current directory if that directory is world writable, and prints a warning. This stops another user on a shared machine from slipping in their own config.

---

## 6. Where the Control Node Should Live

| Option | Good for | Watch out for |
|---|---|---|
| Your laptop | Learning, labs, quick checks on dev servers | Sleep, VPN drops, version drift, keys on a device that travels |
| A dedicated server or bastion in the VPC | Long runs close to the servers, one shared setup | Must be patched, access controlled and backed up |
| CI runner (GitHub Actions, GitLab CI, Jenkins) | Every change reviewed, logged and run the same way | Secrets handling and network access to private servers |
| AWX or Red Hat Ansible Automation Platform | Large teams needing RBAC, schedules and an audit trail | More moving parts to install and run |

Most teams end up with two control nodes in practice: laptops for writing and testing against dev, and a shared server or CI pipeline for anything that touches production.

![A CI pipeline acting as the control node, top to bottom. A playbook change is reviewed and merged to main. A CI runner starts on a fresh Ubuntu machine. It installs the pinned tools from requirements.txt and requirements.yml, highlighted in yellow. It does a dry run first with ansible-playbook --check. Then the real run happens with the same versions every time, shown in black.](../images/ansible-control-node/1796031737199-532358337.png)

*When CI is the control node, every production run uses the same tools and leaves a log.*

```yaml
name: deploy-web
on:
  workflow_dispatch:
jobs:
  deploy:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-python@v5
        with:
          python-version: "3.12"
      - run: pip install -r requirements.txt
      - run: ansible-galaxy collection install -r collections/requirements.yml -p ./collections
      - name: Load SSH key
        run: |
          install -m 700 -d ~/.ssh
          printf '%s\n' "$DEPLOY_KEY" > ~/.ssh/ansible_deploy
          chmod 600 ~/.ssh/ansible_deploy
        env:
          DEPLOY_KEY: ${{ secrets.ANSIBLE_DEPLOY_KEY }}
      - run: ansible-playbook web.yml --check --diff
      - run: ansible-playbook web.yml
```

*A GitHub Actions workflow started by hand. The runner becomes a throwaway control node with exactly the pinned versions.*

> 💡 **Protect the control node like a crown jewel**
> 
> Whoever can log in to the control node can reach every managed node with sudo. Limit who can SSH into it, keep the deploy key readable only by one service account, store secrets in Ansible Vault or the CI secret store, and never copy the production key to laptops.

---

## 7. Aadhya's Deploy, Replayed Properly

Aadhya set up a small control node called `ansible-ctl-01`, a t3.small Ubuntu 24.04 instance in a private subnet of the same VPC as the web servers. The whole fix took one afternoon.

1. **One install:** a venv at `/opt/ansible/venv` built from the pinned `requirements.txt`, and collections from `requirements.yml`.
2. **One config:** the repo's `ansible.cfg`, checked with `ansible-config dump --only-changed`.
3. **One key:** the deploy key now lives only on this machine, owned by the `ops` account with mode 600. The copies on four laptops were removed and the key was rotated.
4. **Runs survive disconnects:** engineers start production runs inside `tmux`, so a dropped VPN no longer kills the run.
5. **Safer rollout:** the playbook uses `serial: 8` so only 8 servers change at a time.
6. **Check first:** every production change starts with `ansible-playbook web.yml --check --diff`.

```bash
ssh ops@ansible-ctl-01
tmux new -s deploy
cd /opt/ansible/edu-infra && git pull
source /opt/ansible/venv/bin/activate
ansible-playbook web.yml --check --diff
ansible-playbook web.yml
```

The next nginx change ran during the evening rush. Aadhya's home Wi-Fi did drop once, but the run kept going inside tmux on the control node. All 48 servers finished in 6 minutes and the load balancer never saw a mixed config.

---

## 8. Common Myths

**✅ Pros**

- Reality: any Linux, macOS or WSL machine with Python 3.12 and ansible-core is a control node.
- Reality: Ansible lives only on the control node; managed nodes need no Ansible install.
- Reality: a team can have many control nodes as long as they share pinned versions.
- Reality: a control node is a production system, because it holds keys to every server.

**❌ Cons**

- Myth: a control node is a special server you have to license and install separately.
- Myth: every managed node also needs Ansible installed to receive tasks.
- Myth: there can only ever be one control node for a fleet.
- Myth: it is just a laptop, so security rules do not apply to it.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Installing Ansible with no version pin | Two engineers get different module behaviour | Pin ansible-core and collections in requirements files |
| Running long production plays from a laptop | Sleep or a VPN drop stops the run halfway | Run from a shared control node inside tmux, or from CI |
| Relying on ~/.ansible.cfg | Settings differ per person and are not reviewed | Commit ansible.cfg in the project root |
| Copying the deploy key to every laptop | One lost laptop exposes the whole fleet | Keep the key on one control node or in CI secrets |
| Installing with sudo pip into the system Python | OS upgrades break Ansible, or Ansible breaks the OS | Use a venv or pipx |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a control node? | The machine with ansible-core that runs playbooks and connects to managed nodes |
| Can Windows be a control node? | Not natively; use WSL. Windows can still be a managed node |
| Which ansible.cfg does Ansible use? | ANSIBLE_CONFIG, then current directory, then home, then /etc/ansible; files are not merged |
| How do you keep control nodes consistent? | Pinned requirements.txt and requirements.yml, a venv or execution environment, CI runs |
| How do you secure a control node? | Limited logins, one service account for keys, Vault or CI secrets, patching |

#### A weak answer and a strong one

> The control node is the main server where Ansible is installed, and it controls the other servers.

> The control node is any Linux, macOS or WSL machine with ansible-core on Python 3.12 or newer. It holds the playbooks, inventory, ansible.cfg, collections and SSH keys, and pushes tasks to managed nodes over SSH. At my last job a VPN drop stopped a run halfway, so we moved production runs to a pinned control node inside the VPC and ran them in tmux, with versions locked in requirements files.

The strong answer covers requirements, what the control node holds and how it reaches servers, then shows a real problem the candidate fixed.

---

## 11. Try This Today

Build a pinned control node on your own machine in about 15 minutes. It is free.

- **Get Linux:** use Ubuntu 24.04 on WSL, a Multipass VM, or a free tier cloud instance.
- **Create the venv:** `python3 -m venv ~/ansible-venv`, then `~/ansible-venv/bin/pip install ansible-core==2.21.6`.
- **Add a project config:** make a folder with the ansible.cfg from section 5, then run `ansible-config dump --only-changed` inside it and outside it, and compare.
- **Run a first command:** `ansible localhost -m ping` uses the control node as its own target, so no other server is needed.

---

## 12. Key Takeaways

- The control node is where Ansible is installed and where every decision in a run is made.
- Linux, macOS, WSL, containers and CI runners can be control nodes; native Windows cannot.
- Pin ansible-core and collections so every control node behaves the same.
- Only one ansible.cfg is used per run, and the project file beats your home file.
- The control node holds keys to the fleet, so protect it like production.
- Next up is **Managed Nodes**, which covers what a server needs before Ansible can manage it and how to prepare one properly.
