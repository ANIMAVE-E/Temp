# Project Structure

*Ansible › Best Practices*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-project-structure

Kartik joined a logistics startup in Pune as its second DevOps engineer. The company tracked about 2 lakh shipments a day, and every server was configured with Ansible. On day one Kartik cloned the repo and found 63 YAML files sitting in a single folder: `deploy.yml`, `deploy-new.yml`, `deploy-api-final2.yml`, a single `hosts` file with staging and production servers mixed together, and an `ansible.cfg` pointing at it.

Three weeks later a developer ran `ansible-playbook deploy-api-final2.yml` to test a config change on staging. The `api` group in that shared hosts file held one staging server and 12 production servers. All 12 production API servers restarted with an untested heap setting at 7:40 PM, the busiest hour for delivery updates. Tracking pages failed for 18 minutes and about 41,000 customers saw errors. Nobody had done anything unusual. The folder itself made the mistake easy.

Kartik's manager gave a simple brief: make it impossible to hit production by accident, and make the repo easy enough that a new joiner can find anything in five minutes. The answer was a proper project structure, and that is what this topic teaches.

![Map of this topic. A black header node, Project Structure, points to six parts. The standard layout, folder by folder, in yellow. Scaffold it, mkdir and role init. Inventories per environment, staging and production apart, in yellow. ansible.cfg and playbooks, site.yml composes roles. Kartik's repo rebuilt, no more prod surprises. Interview questions, what they really ask, in grey.](../images/ansible-project-structure/1796032158371-123558044.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Project Structure Means in Ansible

> 💡 **In one line**
> 
> An Ansible project structure is an agreed folder layout that keeps inventories, variables, roles, playbooks and collection requirements in predictable places, so every run picks the right hosts and the right values without guesswork.

Ansible does not force a layout. You can run a playbook from any folder with any inventory file. That freedom is nice for a 20 line playbook and painful for a repo that 8 engineers touch every week. The Ansible documentation shows a sample directory layout, and most teams use a close variant of it.

A good structure answers three questions instantly. Which servers will this run touch? Where does this value come from? Which file do I change to fix this? If anyone on the team needs more than a minute to answer those, the structure is not doing its job.

> A good Ansible repo makes the safe action the default and the risky action deliberate.

---

## 2. The Standard Layout, Folder by Folder

Here is the layout Kartik settled on for the shipment platform. It follows the alternative layout from the Ansible docs, where each environment gets its own inventory folder.

```plaintext
shipment-ansible/
├── ansible.cfg
├── README.md
├── collections/
│   └── requirements.yml
├── inventories/
│   ├── staging/
│   │   ├── hosts.yml
│   │   └── group_vars/
│   │       └── all.yml
│   └── production/
│       ├── hosts.yml
│       ├── group_vars/
│       │   ├── all.yml
│       │   └── api.yml
│       └── host_vars/
├── playbooks/
│   ├── site.yml
│   ├── web.yml
│   └── api.yml
└── roles/
    ├── common/
    ├── nginx/
    └── shipment_api/
```

*The project tree. Every folder has one clear job.*

![Layout of an Ansible repo. A black header node, Repo root, shipment-ansible, points to six parts. ansible.cfg, defaults for every run, in yellow. inventories, one folder per environment, in yellow. playbooks, site.yml and one per tier. roles, one folder per role. collections, requirements.yml pins versions. group_vars and host_vars, inside each inventory, in grey.](../images/ansible-project-structure/1796032159782-489930802.png)

*Each top level folder has one job, so nobody has to guess where something lives.*

- **ansible.cfg:** project wide settings such as the default inventory, roles path and number of forks. Ansible reads it from the folder you run commands in.
- **inventories/:** one folder per environment, each with its own hosts file plus `group_vars` and `host_vars`. Staging and production never share a file.
- **playbooks/:** thin files that map host groups to roles. `site.yml` imports the others so one command can converge everything.
- **roles/:** the real work, one role per component, each with the standard tasks, handlers, templates, defaults, vars and meta folders.
- **collections/requirements.yml:** the exact collection versions the project needs, installed with `ansible-galaxy`, so every laptop and CI runner uses the same modules.
- **README.md:** how to install requirements, how to run against each environment and who owns what.

---

## 3. Scaffolding the Structure With Real Commands

You do not need a special tool. Plain `mkdir` creates the folders, and `ansible-galaxy role init` creates each role with the standard sub folders.

```bash
mkdir -p shipment-ansible/{inventories/{staging,production}/group_vars,inventories/production/host_vars,playbooks,roles,collections}
cd shipment-ansible
ansible-galaxy role init --init-path roles common
ansible-galaxy role init --init-path roles nginx
ansible-galaxy role init --init-path roles shipment_api
```

*`--init-path roles` puts each new role inside the roles folder.*

```plaintext
- Role common was created successfully
- Role nginx was created successfully
- Role shipment_api was created successfully
```

Each role comes with `defaults`, `files`, `handlers`, `meta`, `tasks`, `templates`, `tests` and `vars` folders and a README. Delete the folders a role does not use, so a reader is not left opening empty files. Then pin the collections the project depends on.

```yaml
collections:
  - name: community.general
    version: ">=11.0.0,<12.0.0"
  - name: ansible.posix
    version: ">=2.0.0,<3.0.0"
```

*collections/requirements.yml. A version range keeps everyone on the same major version.*

```bash
ansible-galaxy collection install -r collections/requirements.yml -p collections
```

*Installs the pinned collections into the project folder instead of the home directory.*

---

## 4. One Inventory Folder per Environment

This is the single change that would have prevented Kartik's outage. Staging and production get separate folders, each with a hosts file and its own variables.

```yaml
all:
  children:
    web:
      hosts:
        prd-web-[01:06].pune.internal:
    api:
      hosts:
        prd-api-[01:12].pune.internal:
```

*inventories/production/hosts.yml. The range syntax expands to 6 web and 12 API hosts.*

```yaml
shipment_api_replicas: 4
shipment_api_heap_size: 2g
```

*inventories/production/group_vars/api.yml. Values that only production API servers get.*

When you pass a folder to `-i`, Ansible loads the hosts file and the `group_vars` and `host_vars` folders sitting next to it. Check what Ansible sees before you run anything.

```bash
ansible-inventory -i inventories/production --graph
ansible-inventory -i inventories/production --host prd-api-03.pune.internal
```

```plaintext
@all:
  |--@ungrouped:
  |--@web:
  |  |--prd-web-01.pune.internal
  |  |--prd-web-02.pune.internal
  |  |--prd-web-03.pune.internal
  |  |--prd-web-04.pune.internal
  |  |--prd-web-05.pune.internal
  |  |--prd-web-06.pune.internal
  |--@api:
  |  |--prd-api-01.pune.internal
  |  |--prd-api-02.pune.internal
  |  |--...
  |  |--prd-api-12.pune.internal
{
    "env_name": "production",
    "ntp_server": "0.in.pool.ntp.org",
    "shipment_api_heap_size": "2g",
    "shipment_api_replicas": 4
}
```

This output comes from ansible-core 2.21 on the sample project; the middle API hosts are trimmed here. The graph shows every host the inventory holds. The `--host` output shows the final merged variables for one server, which is the fastest way to answer "where does this value come from".

> **Note**
> 
> Keep `group_vars` inside the inventory folder, not next to the playbooks. Ansible reads both places, and values next to the playbook win for the same group, so having two copies creates confusing overrides.

---

## 5. ansible.cfg and Thin Playbooks

The project `ansible.cfg` sets the defaults every run uses. Kartik made staging the default inventory, so production always needs an explicit `-i`.

```plaintext
[defaults]
inventory = inventories/staging/hosts.yml
roles_path = roles
collections_path = collections
forks = 20
host_key_checking = True
retry_files_enabled = False

[ssh_connection]
pipelining = True
```

*ansible.cfg at the repo root. Relative paths are resolved from the folder that holds this file.*

Ansible looks for its config in this order and uses the first one it finds: the `ANSIBLE_CONFIG` environment variable, `ansible.cfg` in the current folder, `~/.ansible.cfg`, then `/etc/ansible/ansible.cfg`. That is why you always run commands from the repo root. Ansible also ignores an `ansible.cfg` in a world writable folder, for security.

Playbooks stay thin. They say which roles run on which groups, and nothing else.

```yaml
- name: Import web server play
  ansible.builtin.import_playbook: web.yml

- name: Import API server play
  ansible.builtin.import_playbook: api.yml
```

*playbooks/site.yml*

```yaml
- name: Configure shipment API servers
  hosts: api
  become: true
  roles:
    - common
    - shipment_api
```

*playbooks/api.yml*

![Flow of one run in two rows. First row: you run ansible-playbook with -i inventories/production, then ansible.cfg supplies roles_path and forks, then the inventory loads hosts plus group_vars, in yellow. Second row: site.yml imports web.yml and api.yml, then roles resolve from the roles folder, in yellow, then tasks run on 18 production hosts, in black.](../images/ansible-project-structure/1796032160855-263577834.png)

*One command, and every piece is picked up from a predictable folder.*

```bash
ansible-playbook playbooks/api.yml --list-hosts
ansible-playbook -i inventories/production playbooks/api.yml --list-hosts
```

*The first uses the staging default from ansible.cfg. The second targets production on purpose.*

```plaintext
playbook: playbooks/api.yml

  play #1 (api): Configure shipment API servers	TAGS: []
    pattern: ['api']
    hosts (1):
      stg-api-01.pune.internal

playbook: playbooks/api.yml

  play #1 (api): Configure shipment API servers	TAGS: []
    pattern: ['api']
    hosts (12):
      prd-api-04.pune.internal
      prd-api-02.pune.internal
      ...
```

> 💡 **The safety rule**
> 
> With this layout, the risky command is the long one. Forgetting `-i` touches one staging server, not 12 production servers. Structure turned a memory test into a default.

---

## 6. Layout Options Compared

| Layout | Good for | Where it hurts |
|---|---|---|
| Flat folder, one hosts file | A single 20 line playbook you run alone | Environments mix, names drift, nobody knows which file is live |
| Docs sample: playbooks at root, inventories folder | Small to medium teams with a few playbooks | Root gets crowded once you pass about 10 playbooks |
| Playbooks folder plus inventories per environment | Most product teams, CI pipelines, several environments | Needs roles_path in ansible.cfg because roles sit outside playbooks/ |
| Roles shipped as a collection in their own repo | Many teams sharing the same roles | Needs versioning and release discipline |

Start with the third option for any real project. Move shared roles into their own repo or collection only when more than one project actually uses them. That topic comes next.

---

## 7. Kartik's Repo, Rebuilt Properly

Kartik did the migration over five working days without a freeze, one piece at a time.

1. **Split the inventory:** created `inventories/staging` and `inventories/production` and checked both with `ansible-inventory --graph`.
2. **Move variables:** moved every value from the old shared `group_vars` into the right environment folder, then compared `ansible-inventory --host` output before and after.
3. **Pull tasks into roles:** turned the 63 loose files into 3 roles and 3 thin playbooks, deleting 41 dead files no pipeline called.
4. **Set safe defaults:** made staging the default inventory in `ansible.cfg`.
5. **Check before every production run:** `--syntax-check`, then `--list-hosts`, then `--check --diff` on one host with `--limit`.
6. **Document it:** a short README with the exact commands for each environment.

```bash
ansible-playbook -i inventories/production playbooks/site.yml --syntax-check
ansible-playbook -i inventories/production playbooks/api.yml --check --diff --limit prd-api-01.pune.internal
```

Two months later the same developer tested a heap change again, ran the command without `-i`, and it touched only `stg-api-01`. A new joiner found the production API heap value in under a minute by opening `inventories/production/group_vars/api.yml`. No accidental production run has happened since.

---

## 8. Common Myths

**✅ Pros**

- Reality: a clean structure costs about an hour on day one and saves days later.
- Reality: separate inventory folders are the simplest guard against touching production by mistake.
- Reality: Ansible has no fixed layout, but the documented one is what every new hire already knows.
- Reality: thin playbooks plus roles make reviews faster because each change lives in one place.

**❌ Cons**

- Myth: structure only matters for big companies with huge repos.
- Myth: careful engineers do not need guardrails against the wrong environment.
- Myth: any layout is fine because Ansible does not enforce one.
- Myth: putting all tasks in one big playbook is simpler to follow.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| One hosts file for every environment | A group like api quietly includes production servers | One inventory folder per environment |
| Production as the default inventory | Forgetting -i hits live servers | Make staging or nothing the default |
| group_vars in two places | Playbook side values silently override inventory values | Keep group_vars inside the inventory folder |
| Running from a sub folder | Ansible misses the project ansible.cfg and roles_path | Always run from the repo root |
| Keeping old copies like deploy-final2.yml | Nobody knows which file is real | Delete dead files; Git keeps the history |

---

## 10. Interview Questions on This Topic

Interviewers use this topic to check whether you have worked on a shared Ansible repo or only written solo playbooks.

| Question | What a strong answer includes |
|---|---|
| How do you structure an Ansible project? | ansible.cfg, inventories per environment, thin playbooks, roles, pinned collections |
| How do you keep staging and production apart? | Separate inventory folders with their own group_vars, explicit -i for production |
| Where does Ansible read ansible.cfg from? | ANSIBLE_CONFIG, current folder, home folder, then /etc/ansible |
| How do you check which hosts a run will touch? | ansible-inventory --graph and ansible-playbook --list-hosts |
| Why thin playbooks? | Logic lives in roles, playbooks only map groups to roles, so changes stay small |

#### A weak answer and a strong one

> I keep my playbooks and hosts file in one folder and run them from there.

> I keep ansible.cfg at the root, one inventory folder per environment with its own group_vars, thin playbooks that import roles, and a pinned collections requirements file. Staging is the default inventory, so production always needs an explicit -i. Before a production run I check --list-hosts and do a --check --diff on one host. At my last job this layout stopped accidental production runs completely.

The strong answer names concrete folders, explains the safety reason behind the layout and ends with a habit and a result from real work.

---

## 11. Try This Today

You only need Python and a terminal. No servers are required for these checks.

- **Install:** `python3 -m pip install ansible-core` in a virtual environment, or use WSL on Windows.
- **Scaffold:** create the tree from section 3 and three roles with `ansible-galaxy role init --init-path roles`.
- **Inventories:** write a staging and a production `hosts.yml` with made up host names.
- **Verify:** run `ansible-inventory --graph` for both, then `ansible-playbook playbooks/site.yml --list-tasks` and `--list-hosts` with and without `-i`.
- **Stretch:** run `ansible-config dump --only-changed` from the repo root and from a sub folder, and see what changes.

---

## 12. Key Takeaways

- Ansible does not enforce a layout, so the team has to choose one and stick to it.
- Use ansible.cfg at the root, one inventory folder per environment, thin playbooks, roles and pinned collections.
- Make staging the default inventory so production always needs an explicit -i.
- ansible-inventory --graph, --host and ansible-playbook --list-hosts show what a run will touch before it runs.
- Keep group_vars inside each inventory folder to avoid hidden overrides.
- Next up is **Role Reusability**, which shows how to write roles that work across projects and environments without copying and editing them.
