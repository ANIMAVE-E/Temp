# Meta

*Ansible › Roles*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-meta

Vanya was on the platform team at a private bank's technology centre in Chennai. The team owned a shared Ansible role called `nginx_edge`, and nine application teams used it to put nginx in front of their services. The role had a README, but almost nobody read it. Each team simply copied someone else's playbook and changed a few variables.

One Tuesday the loan processing team ran the role with `nginx_edge_listen_port: "443 ssl"`, a log level of `warning` and no upstream servers at all. The template rendered a broken config, the handler restarted nginx, and nginx refused to start on all four edge servers. For 22 minutes about 3,500 branch staff saw 502 errors on the loan portal. The role had never told anyone what it expected. Vanya fixed that in a small folder most people skip: `meta`.

![Map of this topic. A black header node says Meta and points to six parts. What meta/main.yml is, a role describing itself. galaxy_info, with author, licence and platforms. Keys that run, dependencies and duplicates. argument_specs, which checks inputs first. Lint and docs, with ansible-lint and ansible-doc. And interview questions, what they really ask.](../images/ansible-meta/1796032259528-801376021.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What meta/main.yml Is

> 💡 **In one line**
> 
> `meta/main.yml` is a role's description of itself: who wrote it, its licence and supported platforms under `galaxy_info`, plus a few keys that Ansible actually acts on, mainly `dependencies` and `allow_duplicates`, while `meta/argument_specs.yml` declares and validates the role's inputs.

Every other folder in a role does work on servers. `tasks` runs modules, `files` and `templates` ship content, `handlers` restart things. The `meta` folder does not touch servers. It tells people, tools and Ansible itself what this role is and how it should be used.

A role works without a `meta` folder. A shared role that nine teams depend on should not.

---

## 2. What ansible-galaxy role init Gives You

The quickest way to see the shape of `meta/main.yml` is to generate a role.

```bash
cd roles
ansible-galaxy role init nginx_edge
```

```plaintext
- Role nginx_edge was created successfully
```

With ansible-core 2.21 the generated `meta/main.yml` looks like this, with its long comments trimmed.

```yaml
galaxy_info:
  author: your name
  description: your role description
  company: your company (optional)
  license: license (GPL-2.0-or-later, MIT, etc)
  min_ansible_version: 2.2
  galaxy_tags: []
dependencies: []
```

*The skeleton. Every value is a placeholder.*

Two things are worth noticing. First, these are placeholders, and many internal roles ship with "your name" still in them forever. Second, `min_ansible_version: 2.2` is an unquoted number, and as you will see in section 6, ansible-lint rejects it until you quote it.

---

## 3. galaxy_info, Field by Field

Here is the `meta/main.yml` Vanya wrote for the edge role.

```yaml
galaxy_info:
  role_name: nginx_edge
  namespace: platform
  author: Platform Team
  description: Install and configure nginx as a TLS edge proxy
  company: Example Bank Technology Centre
  license: MIT
  min_ansible_version: "2.16"
  platforms:
    - name: Ubuntu
      versions:
        - jammy
        - noble
    - name: EL
      versions:
        - "9"
  galaxy_tags:
    - nginx
    - proxy
    - web
dependencies: []
allow_duplicates: false
```

*roles/nginx_edge/meta/main.yml*

| Key | What it means | Does Ansible act on it? |
|---|---|---|
| `author`, `company`, `description` | Who owns the role and what it does | No, information only |
| `license` | An SPDX licence ID such as MIT or Apache-2.0 | No, but Galaxy shows it |
| `min_ansible_version` | Oldest ansible-core the role is tested with, as a quoted string | No, it does not block a run |
| `platforms` | Distributions and versions the role supports | No, it does not block a run |
| `galaxy_tags` | Search keywords, single lowercase words | No, used by Galaxy search |
| `role_name`, `namespace` | The name Galaxy publishes the role under | Used when importing to Galaxy |

> **Note**
> 
> A common surprise: listing only Ubuntu under `platforms` does not stop someone running the role on a CentOS 7 box. If a role truly cannot work on a platform, add an `assert` task on `ansible_facts['distribution']` as well.

```yaml
- name: Stop on platforms this role does not support
  ansible.builtin.assert:
    that:
      - ansible_facts['distribution'] in ['Ubuntu', 'RedHat', 'Rocky', 'AlmaLinux']
    fail_msg: "nginx_edge supports Ubuntu and EL 9 only, not {{ ansible_facts['distribution'] }}"
```

*The first task in roles/nginx_edge/tasks/main.yml. This is what actually blocks a run; platforms only describes it.*

---

## 4. The Keys That Change How a Play Runs

Most of `meta` is documentation. A small set of keys and one extra file change what `ansible-playbook` actually does.

![Two groups of meta keys. A grey node, read by people and Galaxy, never blocks a run, points to a row of three white nodes: galaxy_info with author, licence and tags. platforms, such as Ubuntu noble and EL 9. min_ansible_version, a quoted string. Below, a black node, read at run time, changes what runs, points to a row of three yellow nodes: dependencies, roles that run first. allow_duplicates, run more than once. argument_specs, checks inputs at start.](../images/ansible-meta/1796032260255-584181501.png)

*Only the yellow row changes what happens during a play.*

- **dependencies:** a list of roles that run before this one. It gets its own topic next, so here it stays an empty list.
- **allow_duplicates:** by default Ansible runs a role only once per play, even if it is listed twice with the same parameters. Setting this to `true` lets it run every time it is listed.
- **argument_specs:** a description of every input the role accepts. It usually lives in its own file, `meta/argument_specs.yml`, and Ansible uses it to validate variables before the role's tasks start.

---

## 5. Validating Role Inputs With argument_specs

This is the part that would have saved the loan portal. Vanya listed every variable the role accepts, with types, allowed values and which ones are required.

```yaml
argument_specs:
  main:
    short_description: Install and configure nginx as a TLS edge proxy
    options:
      nginx_edge_listen_port:
        type: int
        default: 443
        description: Port nginx listens on for HTTPS traffic.
      nginx_edge_worker_processes:
        type: str
        default: auto
        description: Value for the worker_processes directive.
      nginx_edge_upstream_hosts:
        type: list
        elements: str
        required: true
        description: Backend servers nginx forwards requests to.
      nginx_edge_log_level:
        type: str
        default: warn
        choices: [debug, info, notice, warn, error]
        description: Error log level.
```

*roles/nginx_edge/meta/argument_specs.yml. The main entry point matches tasks/main.yml.*

Now replay the loan team's playbook with the same bad values.

```yaml
- name: Edge proxies for the loan portal
  hosts: loan_edge
  become: true
  roles:
    - role: nginx_edge
      vars:
        nginx_edge_listen_port: "443 ssl"
        nginx_edge_log_level: warning
```

*loan-edge.yml with the original mistakes*

On ansible-core 2.21 the run stops at the very first task of the role, trimmed here to the useful lines; your host names will differ.

```plaintext
TASK [nginx_edge : Validating arguments against arg spec 'main' - Install and configure nginx as a TLS edge proxy] ***
[ERROR]: Task failed: Action failed: Validation of arguments failed:
missing required arguments: nginx_edge_upstream_hosts
argument 'nginx_edge_listen_port' is of type str and we were unable to convert to int: "'443 ssl'" cannot be converted to an int
value of nginx_edge_log_level must be one of: debug, info, notice, warn, error, got: warning

PLAY RECAP *********************************************************************
edge-chn-01                : ok=1    changed=0    unreachable=0    failed=1    skipped=0    rescued=0    ignored=0
```

All three mistakes in one message, and not a single nginx file touched. Ansible inserts this validation task automatically whenever the role has an argument spec. You do not write it in `tasks/main.yml`.

The key `main` matches `tasks/main.yml`. If the role has a second task file that callers run with `tasks_from: renew_certs`, add a second entry point called `renew_certs` with its own options. Each entry point is checked only when that task file is the one being run.

![How argument_specs protects a role, top to bottom. The play lists nginx_edge with the team's vars. The validation task runs first against argument_specs, in yellow. If the inputs are invalid, the host fails at once with a clear list of errors, in grey. If they are valid, the role tasks run, the template and the handler, and nginx reloads with checked input, shown in black.](../images/ansible-meta/1796032260866-633192894.png)

*Bad input stops before any task changes a server.*

> 💡 **Defaults still live in defaults/main.yml**
> 
> The `default` values in an argument spec document the role and appear in `ansible-doc`, but they do not set the variables. When Vanya tested a play without `defaults/main.yml`, the task failed with `'nginx_edge_listen_port' is undefined`. Keep both files, with the same default values.

```yaml
nginx_edge_listen_port: 443
nginx_edge_worker_processes: auto
nginx_edge_log_level: warn
```

*roles/nginx_edge/defaults/main.yml*

---

## 6. Reading and Checking Meta

Two tools turn `meta` into something teams actually use. The first is `ansible-doc`, which reads the argument spec and prints it like module documentation.

```bash
ansible-doc -t role -r roles nginx_edge
```

```plaintext
> ROLE: *nginx_edge* (/home/vanya/infra/roles/nginx_edge)

ENTRY POINT: *main* - Install and configure nginx as a TLS edge proxy

Options (= indicates it is required):

- nginx_edge_listen_port  Port nginx listens on for HTTPS traffic.
          default: 443
          type: int

- nginx_edge_log_level  Error log level.
          choices: [debug, info, notice, warn, error]
          default: warn
          type: str

= nginx_edge_upstream_hosts  Backend servers nginx forwards requests
                              to.
          elements: str
          type: list
```

*Output trimmed. The = sign marks a required option.*

The second is `ansible-lint`, which checks `meta/main.yml` against a schema. Run on the skeleton from section 2, with an early draft of `defaults/main.yml` that still used the name `nginx_log_level`, it reports this (other findings trimmed):

```bash
ansible-lint roles/nginx_edge
```

```plaintext
schema[meta]: $.galaxy_info.min_ansible_version 2.2 is not of type 'string'.
roles/nginx_edge/meta/main.yml:1

var-naming[no-role-prefix]: Variables names from within roles should use nginx_edge_ as a prefix. (vars: nginx_log_level)
roles/nginx_edge/defaults/main.yml:3:1
```

Quote the version and prefix every role variable with the role name, and the same command ends with `Passed: 0 failure(s), 0 warning(s)`. The prefix rule matters for shared roles, because two roles that both use `port` will silently overwrite each other.

---

## 7. Vanya's Role, Fixed Properly

1. **Fill in galaxy_info:** real owner, description, licence, a quoted `min_ansible_version` and the platforms the role is tested on.
2. **Rename variables:** every input got the `nginx_edge_` prefix, with the old names listed in the changelog.
3. **Write argument_specs.yml:** types, choices and `required: true` for the upstream list.
4. **Match defaults:** copied every default into `defaults/main.yml` so the values agree.
5. **Gate the repo:** added `ansible-lint` to the merge request pipeline so a broken meta file never merges.
6. **Share the docs:** told all nine teams to run `ansible-doc -t role` instead of copying old playbooks.

Three weeks later another team made almost the same mistake with the log level. The run failed in under two seconds on the validation task, the team fixed one word, and the portal never noticed.

---

## 8. Common Myths

**✅ Pros**

- Reality: meta matters for every shared role, because dependencies and argument_specs change how plays run.
- Reality: platforms and min_ansible_version are information; add an assert task if a platform must be blocked.
- Reality: argument_specs defaults are documentation; the real defaults still go in defaults/main.yml.
- Reality: Ansible adds the validation task itself whenever an argument spec exists.

**❌ Cons**

- Myth: meta/main.yml only matters if you publish to Ansible Galaxy.
- Myth: listing Ubuntu under platforms stops the role running on other systems.
- Myth: a default in argument_specs sets the variable for you.
- Myth: you must write a validate task at the top of tasks/main.yml.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Leaving the init placeholders | Nobody knows who owns the role | Fill author, description and licence on day one |
| Unquoted min_ansible_version | ansible-lint fails with schema[meta] | Write it as a string, like "2.16" |
| Trusting platforms to block runs | The role runs on unsupported hosts | Add an assert on distribution facts |
| No argument spec on a shared role | Bad input breaks servers mid run | Add meta/argument_specs.yml with types and required |
| Defaults only in the argument spec | Variables are undefined at run time | Keep defaults/main.yml in sync |

---

## 10. Interview Questions on This Topic

Senior Ansible interviews often ask how you keep shared roles safe for other teams.

| Question | What a strong answer includes |
|---|---|
| What is in meta/main.yml? | galaxy_info, dependencies and allow_duplicates, and which ones Ansible acts on |
| Does platforms stop a role on unsupported OSes? | No, it is information; use an assert task to block |
| How do you validate role inputs? | meta/argument_specs.yml with types, choices, required; auto inserted check |
| Do argument spec defaults set variables? | No, defaults/main.yml still provides them |
| How do other teams learn a role's inputs? | ansible-doc -t role reads the argument spec |

#### A weak answer and a strong one

> The meta folder has information about the role and its dependencies.

> meta/main.yml holds galaxy_info, which is mostly documentation like owner, licence and platforms, and the keys Ansible acts on: dependencies and allow_duplicates. For shared roles I add meta/argument_specs.yml with types, choices and required inputs. Ansible inserts a validation task, so bad input fails in seconds before any server changes. Defaults still live in defaults/main.yml, and teams read the inputs with ansible-doc -t role. On our nginx edge role this turned a 22 minute portal outage into a two second failed run.

The strong answer separates documentation from behaviour, mentions validation and its limits, and backs it with a real result.

---

## 11. Try This Today

This exercise runs free on your laptop, WSL or a free tier VM, using only localhost, in about 20 minutes.

- **Generate:** run `ansible-galaxy role init demo_web` and open `meta/main.yml`.
- **Lint:** run `ansible-lint roles/demo_web`, read the schema error, then quote the version and fill real values.
- **Add a spec:** create `meta/argument_specs.yml` with one required list and one `int` option with `choices`.
- **Break it:** call the role from a play on `localhost` with `connection: local`, pass a wrong type and leave out the required list. Read the validation error.
- **Document it:** run `ansible-doc -t role -r roles demo_web` and compare it with your spec.

---

## 12. Key Takeaways

- meta/main.yml is how a role describes itself; most of galaxy_info is information for people and Galaxy.
- platforms and min_ansible_version do not block a run; quote the version so ansible-lint passes.
- dependencies and allow_duplicates are the meta keys that change how a play runs.
- meta/argument_specs.yml makes Ansible validate inputs before any task touches a server.
- Argument spec defaults are documentation only; keep defaults/main.yml in sync.
- Next up is **Role Dependencies**, which shows how the dependencies key pulls in other roles, in what order they run, and when a shared role runs only once.
