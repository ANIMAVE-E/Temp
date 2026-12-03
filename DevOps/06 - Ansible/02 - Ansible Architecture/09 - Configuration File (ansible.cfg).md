# Configuration File (ansible.cfg)

*Ansible › Ansible Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-configuration-file-ansible-cfg

Aarav was an SRE at a health insurance company in Gurugram. Every night at 2 AM, a Jenkins job ran an Ansible playbook that applied security patches to 250 Linux servers. The company had a strict maintenance window from 2 to 3 AM, and for a year the job finished in about 9 minutes.

One Wednesday it took 47 minutes, and the next night the Jenkins timeout of 45 minutes killed it halfway, leaving 38 servers unpatched before a security audit. The playbook had not changed. The inventory had not changed. After two hours of reading logs, Aarav found one line at the very top of a 6,000 line console output: `Ansible is being run in a world writable directory`. A teammate had fixed a permissions error on the Jenkins agent with `chmod -R 777` on the workspace. From that moment Ansible silently ignored the project's `ansible.cfg`, and with it the 25 forks, SSH pipelining and fact caching that made the job fast.

![Map of this topic. A black header node says ansible.cfg and points to six parts. What it is, Ansible's settings file. Effective config, with dump and validate. Where Ansible looks, first file wins. Precedence, with environment variables, flags and variables. A project file, Aarav's slow patch night. And interview questions, what they ask.](../images/ansible-configuration-file-ansible-cfg/1796032481137-515553030.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What ansible.cfg Is

> 💡 **In one line**
> 
> `ansible.cfg` is an INI style file that sets Ansible's default behaviour, such as the inventory path, remote user, number of forks, privilege escalation, fact caching and SSH options, so that every command run from a project behaves the same way without long command line flags.

Every Ansible setting has a built in default. Forks default to 5. Fact gathering defaults to `implicit`. Pipelining defaults to off. Those defaults are safe for a laptop and a handful of servers, and slow for 250. The config file is where you change them once for the whole project.

The file is split into sections in square brackets. Most settings live in `[defaults]`. Privilege escalation lives in `[privilege_escalation]`, and SSH tuning lives in `[ssh_connection]`. Lines starting with `#` or `;` are ignored.

---

## 2. Where Ansible Looks for It

Ansible checks four places in a fixed order and uses the **first file it finds**. The files are never merged. If `./ansible.cfg` exists, your `~/.ansible.cfg` is completely ignored for that run.

![Search order for the config file, in two rows. Top row: first the ANSIBLE_CONFIG environment variable, highlighted in yellow, then ./ansible.cfg in the current directory, then ~/.ansible.cfg in your home folder. Bottom row: then /etc/ansible/ansible.cfg, the system wide file. The first file found is the only one used, shown in black.](../images/ansible-configuration-file-ansible-cfg/1796032481949-114932200.png)

*Ansible stops at the first file it finds. Nothing is merged.*

There is one important safety rule. If the current directory is **world writable**, Ansible refuses to load `./ansible.cfg` from it, because any user on that machine could otherwise plant a config that runs their own code. It prints a warning and moves on to the next location. That is exactly what happened on Aarav's Jenkins agent.

This is what `ansible --version` printed on the agent before and after the bad `chmod`. The path is from that Jenkins agent; yours will differ.

```plaintext
ansible [core 2.21.6]
  config file = /var/lib/jenkins/workspace/patch-nightly/ansible.cfg

[WARNING]: Ansible is being run in a world writable directory (/var/lib/jenkins/workspace/patch-nightly), ignoring it as an ansible.cfg source. For more information see https://docs.ansible.com/ansible/devel/reference_appendices/config.html#cfg-in-world-writable-dir
ansible [core 2.21.6]
  config file = None
```

`config file = None` means every setting is back at its default. Make `ansible --version` the first thing you check when Ansible behaves differently on two machines.

---

## 3. A Project ansible.cfg, Line by Line

Keep one `ansible.cfg` in the root of each Ansible repository and commit it. This is close to the file Aarav's team uses.

```plaintext
[defaults]
inventory = ./inventory/prod.ini
remote_user = deploy
forks = 25
timeout = 30
roles_path = ./roles
collections_path = ./collections
gathering = smart
fact_caching = jsonfile
fact_caching_connection = ./.cache/facts
fact_caching_timeout = 7200
callback_result_format = yaml
interpreter_python = auto_silent

[privilege_escalation]
become = True
become_method = sudo

[ssh_connection]
pipelining = True
ssh_args = -o ControlMaster=auto -o ControlPersist=60s
```

*ansible.cfg in the project root.*

| Setting | Default | What it changes |
|---|---|---|
| inventory | /etc/ansible/hosts | Which inventory is used when you do not pass -i |
| remote_user | Not set, so SSH uses your local user | The SSH user for managed nodes |
| forks | 5 | How many hosts Ansible works on in parallel |
| timeout | 10 | Seconds to wait for an SSH connection |
| gathering | implicit | smart skips hosts whose facts are already known or cached |
| callback_result_format | json | yaml makes task results much easier to read |
| become | False | Run tasks with sudo unless a play says otherwise |
| pipelining | False | Sends modules over the open SSH session, fewer round trips |

- **forks:** 250 hosts at 5 forks means 50 batches per task. At 25 forks it is 10 batches. Raise it gradually; each fork is a process using CPU and memory on the control node.
- **pipelining:** runs modules without first copying files into a temp folder on the node. It needs `requiretty` to be off in sudoers, which is the default on modern distributions.
- **ssh_args with ControlPersist:** keeps one SSH connection open for 60 seconds and reuses it for the next tasks.
- **Relative paths:** for path settings such as `roles_path` and `collections_path`, a relative path is resolved from the folder that holds `ansible.cfg`.

> **Note**
> 
> Never put passwords or vault passwords directly in ansible.cfg. It gets committed to Git. Point `vault_password_file` at a file or script that lives outside the repository instead.

---

## 4. Seeing the Effective Configuration

Guessing which settings are active is how Aarav lost two hours. The `ansible-config` command shows you exactly.

```bash
ansible --version | head -2
ansible-config dump --only-changed
ansible-config validate -t all
ansible-config init --disabled -t all > ansible.cfg.example
```

*Show which file is loaded, list every setting that differs from the default, check the file for unknown keys, and generate a fully commented example file with every option.*

Run from the project folder, `dump --only-changed` prints each changed setting with the file it came from. This is a trimmed copy from Aarav's agent after the fix.

```plaintext
CONFIG_FILE() = /var/lib/jenkins/workspace/patch-nightly/ansible.cfg
DEFAULT_BECOME(/var/lib/jenkins/workspace/patch-nightly/ansible.cfg) = True
DEFAULT_FORKS(/var/lib/jenkins/workspace/patch-nightly/ansible.cfg) = 25
DEFAULT_GATHERING(/var/lib/jenkins/workspace/patch-nightly/ansible.cfg) = smart
DEFAULT_REMOTE_USER(/var/lib/jenkins/workspace/patch-nightly/ansible.cfg) = deploy
DEFAULT_TIMEOUT(/var/lib/jenkins/workspace/patch-nightly/ansible.cfg) = 30
```

`validate` catches typos that Ansible would otherwise ignore. A misspelt `forcks = 25` does nothing at run time, so forks silently stay at 5. Validate reports it.

```plaintext
[ERROR]: Found unknown key 'forcks' in section 'defaults' in '/home/aarav/patching/ansible.cfg.
```

Add `-t all` so that plugin settings, such as `pipelining` in `[ssh_connection]`, are checked too. Without it, validate only knows the base settings and reports plugin sections as unknown.

---

## 5. Precedence: Config, Environment, Flags and Variables

The config file is the *lowest* layer. Anything more specific overrides it.

![Setting precedence from lowest to highest, in two rows. Top row: ansible.cfg has the lowest priority, then ANSIBLE_ environment variables such as ANSIBLE_FORKS=50, then command line options such as --forks, -u and -i. Bottom row: then playbook keywords such as remote_user and become, highlighted in yellow, and finally variables such as ansible_user, which win, shown in black.](../images/ansible-configuration-file-ansible-cfg/1796032482755-342247937.png)

*Each layer overrides the one before it. Variables win.*

| Layer | Example | Typical use |
|---|---|---|
| ansible.cfg | forks = 25 | Project defaults everyone shares |
| Environment variable | ANSIBLE_FORKS=50 | One CI job or one shell session |
| Command line | --forks 10, -u admin | A single run |
| Playbook keyword | remote_user: ubuntu in a play | One play needs something different |
| Variable | ansible_user: ec2-user for a host | One host or group is different |

```bash
ANSIBLE_FORKS=50 ansible-playbook playbooks/patch.yml
ansible-playbook playbooks/patch.yml --forks 10
```

*The first run uses 50 forks from the environment. The second uses 10 from the flag, whatever ansible.cfg says.*

Almost every setting has an environment variable named `ANSIBLE_` plus the setting name, and `ansible-config list` shows the exact names. `dump --only-changed` also tells you which layer won, for example `DEFAULT_FORKS(env: ANSIBLE_FORKS) = 50`.

---

## 6. Aarav's Nightly Patch, Fixed Properly

Aarav fixed the immediate problem in five minutes and the underlying one the same week.

1. **Prove it:** ran `ansible --version` in the Jenkins workspace and saw `config file = None`.
2. **Fix permissions:** set the workspace back to `755`, owned by the jenkins user, instead of 777.
3. **Be explicit:** exported `ANSIBLE_CONFIG` in the job so the file is chosen by path, not by luck.
4. **Fail early:** added `ansible-config validate -t all`, which stops the job on an unknown key.
5. **Show the config:** printed `ansible-config dump --only-changed` at the top of every run so the log shows forks and pipelining.
6. **Keep it in Git:** any change to ansible.cfg now goes through a reviewed merge request.

```bash
#!/usr/bin/env bash
set -euo pipefail
chmod 755 "${WORKSPACE}"
export ANSIBLE_CONFIG="${WORKSPACE}/ansible.cfg"
ansible-config validate -t all
ansible-config dump --only-changed
ansible-playbook -i inventory/prod.ini -u deploy playbooks/patch.yml
```

*ci-patch.sh, the script the Jenkins job runs. WORKSPACE is set by Jenkins.*

The next night the job finished in 9 minutes again and patched all 250 servers well inside the window. A month later, someone misspelt a setting in a merge request, and the job failed in 2 seconds at the validate step instead of running slowly for 40 minutes.

> 💡 **What changed**
> 
> The settings themselves were never wrong. What Aarav changed was making the config visible and explicit: a known path, a validation step and a printed summary in every log, so a silent fallback to defaults can never happen unnoticed again.

---

## 7. Common Myths

**✅ Pros**

- Reality: Ansible uses only the first config file it finds and never merges them.
- Reality: misspelt keys are ignored at run time, so use ansible-config validate to catch them.
- Reality: environment variables, flags, keywords and variables all override ansible.cfg.
- Reality: a world writable directory makes Ansible skip ./ansible.cfg on purpose.

**❌ Cons**

- Myth: settings from ~/.ansible.cfg and the project file are combined.
- Myth: Ansible stops with an error when a setting name is wrong.
- Myth: whatever ansible.cfg says always wins.
- Myth: if ansible.cfg is in the folder, Ansible always reads it.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Relying on ~/.ansible.cfg | Works on one laptop, differs on CI | Commit a project ansible.cfg |
| chmod 777 on the project folder | ansible.cfg is skipped with only a warning | Use 755 and correct ownership |
| host_key_checking = False everywhere | Man in the middle risk on every host | Manage known_hosts properly |
| Huge forks on a small runner | Control node runs out of memory | Raise forks step by step and watch the runner |
| Passwords in ansible.cfg | Secrets end up in Git history | Use vault_password_file pointing outside the repo |
| Never checking the effective config | Hours lost on silent defaults | Run ansible --version and dump --only-changed |

---

## 9. Interview Questions on This Topic

Config questions show whether you have debugged Ansible on more than one machine.

| Question | What a strong answer includes |
|---|---|
| Where does Ansible look for ansible.cfg? | ANSIBLE_CONFIG, ./ansible.cfg, ~/.ansible.cfg, /etc/ansible/ansible.cfg, first wins |
| Are config files merged? | No, only the first one found is used |
| How do you see which settings are active? | ansible --version, ansible-config dump --only-changed |
| What overrides ansible.cfg? | Env vars, command line, playbook keywords, variables |
| Which settings speed up a big run? | forks, pipelining, ControlPersist, smart gathering with a cache |

#### A weak answer and a strong one

> ansible.cfg is the configuration file for Ansible. It is in /etc/ansible and you can change settings like forks there.

> ansible.cfg sets defaults like inventory, forks, become and SSH options. Ansible uses the first file it finds: ANSIBLE_CONFIG, then the current directory, then the home folder, then /etc/ansible, with no merging, and it skips a world writable current directory. Env vars, flags, keywords and variables override it. I keep one per repo, validate it in CI and print dump --only-changed so the log shows the real settings. That caught a world writable Jenkins workspace that had silently dropped us back to 5 forks.

The strong answer gives the full search order, the no merge rule, precedence and a real debugging story, which is usually what the follow up questions dig into.

---

## 10. Try This Today

Everything here is free on any Linux machine, WSL or a free tier VM with Ansible installed. Plan for about 20 minutes.

- **Look:** run `ansible --version` in your home folder and note the config file line.
- **Create:** make a folder with an `ansible.cfg` setting `forks = 20`, then run `ansible-config dump --only-changed` inside it.
- **Override:** run `ANSIBLE_FORKS=40 ansible-config dump --only-changed` and see the source change to env.
- **Break it:** add a typo key, run `ansible-config validate -t all`, and read the error.
- **Test the rule:** run `chmod 777` on that practice folder, run `ansible --version`, read the warning, then set it back to 755.

---

## 11. Key Takeaways

- ansible.cfg holds project defaults such as inventory, remote_user, forks, become, gathering and SSH options.
- Ansible uses the first file found: ANSIBLE_CONFIG, ./ansible.cfg, ~/.ansible.cfg, /etc/ansible/ansible.cfg. Files are never merged.
- A world writable current directory makes Ansible ignore ./ansible.cfg.
- Environment variables, command line options, playbook keywords and variables all override the file.
- ansible --version, ansible-config dump --only-changed and ansible-config validate -t all show what is really in effect.
- Next up is **Static Inventory**, which shows how to list your servers and groups in a file, the very inventory that ansible.cfg points to.
