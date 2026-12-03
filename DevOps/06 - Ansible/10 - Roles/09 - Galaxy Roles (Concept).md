# Galaxy Roles (Concept)

*Ansible › Roles*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-galaxy-roles-concept

Charvi was the only DevOps engineer at an edtech company in Pune that ran live classes for about 60,000 students. The backend team wanted Docker on 40 Ubuntu servers before a big exam season sale. Charvi started writing a Docker role from scratch on Monday. By Wednesday it was 280 lines long, handled the apt repository key, the packages and the service, and still broke on the four older Ubuntu 20.04 machines because the repository setup was different there.

A senior from the backend team suggested a shortcut: "Just use the Docker role from Ansible Galaxy, everyone does." Charvi copied a role folder from a blog post into the repository and moved on. Two months later a new teammate downloaded the same role again, this time the latest version, and a renamed variable silently turned off the Compose plugin on 12 servers. Deployments failed for 35 minutes during a live class. The role was fine. The way the team pulled it in was not.

![Map of this topic. A black header node, Galaxy Roles (Concept), points to six parts. What Galaxy is, a public hub for roles. Where roles come from, Galaxy, Git or a private hub. Install and list, using ansible-galaxy role install. requirements.yml, pin every version. Trust before use, read the code first. Interview questions, what they really ask.](../images/ansible-galaxy-roles-concept/1796032478714-81131206.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Ansible Galaxy Is

> 💡 **In one line**
> 
> Ansible Galaxy is the public community hub at galaxy.ansible.com where people share ready made roles and collections, and `ansible-galaxy` is the command that downloads them into your project so your playbooks can use them like your own roles.

You already know what a role is: a folder with `tasks`, `handlers`, `defaults`, `templates` and `meta` that does one job, such as installing nginx. A **Galaxy role** is exactly the same thing, written by someone else and published so that anyone can install it. Galaxy itself does not run anything. It is a catalogue plus a download service.

Roles on Galaxy are named `namespace.role_name`. In `geerlingguy.docker`, `geerlingguy` is the namespace of the author, Jeff Geerling, and `docker` is the role. Most community roles live in a public GitHub repository, and Galaxy records which release tags exist so you can ask for a specific version.

> **Note**
> 
> Galaxy also hosts collections, which bundle modules, plugins and roles together. Collections are the main way Ansible content is shipped today, but plain standalone roles are still widely used and still installed with the same tool.

---

## 2. Where Roles Come From

A role does not have to come from the public Galaxy site. The `ansible-galaxy` command can pull roles from several places, and real teams usually mix them.

| Source | How you refer to it | Typical use |
|---|---|---|
| Public Galaxy | `geerlingguy.docker` | Popular community roles for Docker, Java, MySQL, nginx |
| Git repository | `src` with a Git URL and `scm: git` | Your company's internal roles on GitHub or GitLab |
| Tarball over HTTPS | `src` pointing to a .tar.gz file | Roles stored as build artefacts |
| Private automation hub | A hub URL set in `ansible.cfg` | Red Hat Ansible Automation Platform customers sharing approved content |
| Local folder | A path under `roles/` | Roles you wrote inside the same repository |

The idea is the same in every case. You describe which role and which version you want, the tool fetches it, and it lands in a roles folder that Ansible searches when a playbook says `roles:`.

---

## 3. Installing and Listing a Role

The simplest install pulls one role by name. The `-p` flag puts it inside the project instead of your home directory, which keeps the project self contained. The output below is from an Ubuntu 24.04 control node; paths and versions on your machine will differ.

```bash
ansible-galaxy role install geerlingguy.docker,7.4.1 -p roles/
```

*The text after the comma is the version tag. Without it you get whatever is latest today.*

```plaintext
Starting galaxy role install process
- downloading role 'docker', owned by geerlingguy
- downloading role from https://github.com/geerlingguy/ansible-role-docker/archive/7.4.1.tar.gz
- extracting geerlingguy.docker to /home/charvi/infra/roles/geerlingguy.docker
- geerlingguy.docker (7.4.1) was installed successfully
```

#### See what is installed

```bash
ansible-galaxy role list -p roles/
```

```plaintext
# /home/charvi/infra/roles
- geerlingguy.docker, 7.4.1
- nginx_base, v1.3.0
```

#### Tell Ansible where project roles live

Instead of passing `-p` every time, set `roles_path` in the project's `ansible.cfg`. Without it, roles go to `~/.ansible/roles` by default, and Ansible also searches `/usr/share/ansible/roles` and `/etc/ansible/roles`.

```plaintext
[defaults]
roles_path = ./roles
inventory = ./inventory.ini
```

*A minimal ansible.cfg at the root of the project.*

- **ansible-galaxy role remove geerlingguy.docker:** deletes the installed copy.
- **--force:** reinstalls even if a copy exists, for example to move to a new pinned version.
- **ansible-galaxy role init web_base:** creates an empty role skeleton with the same layout Galaxy roles use.

---

## 4. Pinning Everything With requirements.yml

Typing install commands by hand is how Charvi's team ended up with two different versions of the same role. The fix is a `requirements.yml` file committed to Git. It lists every role and collection the project needs, each with a fixed version.

```yaml
roles:
  - name: geerlingguy.docker
    version: 7.4.1
  - name: nginx_base
    src: https://github.com/acme-learn/ansible-role-nginx.git
    scm: git
    version: v1.3.0

collections:
  - name: community.docker
    version: ">=4.0.0,<5.0.0"
```

*Roles get an exact tag. The internal nginx role comes straight from the company's Git server.*

```bash
ansible-galaxy install -r requirements.yml -p roles/
```

*With no subcommand, install reads both the roles and the collections sections. The -p path applies to the roles.*

```plaintext
Starting galaxy role install process
- downloading role 'docker', owned by geerlingguy
- downloading role from https://github.com/geerlingguy/ansible-role-docker/archive/7.4.1.tar.gz
- extracting geerlingguy.docker to /home/charvi/infra/roles/geerlingguy.docker
- geerlingguy.docker (7.4.1) was installed successfully
- extracting nginx_base to /home/charvi/infra/roles/nginx_base
- nginx_base (v1.3.0) was installed successfully
Starting galaxy collection install process
Process install dependency map
Starting collection install process
```

![Flow of a Galaxy role install from top to bottom. requirements.yml lists role names and versions. ansible-galaxy install with the -r requirements.yml flag reads it, highlighted in yellow. Galaxy or Git finds the exact version. The role is extracted into the roles_path, here the ./roles folder. Finally the playbook runs and uses it with roles: geerlingguy.docker, shown as a black node.](../images/ansible-galaxy-roles-concept/1796032479400-705017333.png)

*The same file gives every laptop and every CI run the same role versions.*

Many teams add downloaded roles to `.gitignore` and run the install step at the start of every CI pipeline. Others commit the downloaded copy so a Galaxy outage cannot block a deploy. Both are fine, as long as the versions come from one file.

---

## 5. Using a Galaxy Role in a Playbook

Once installed, a Galaxy role is used exactly like a role you wrote. You change its behaviour through the variables it documents in `defaults/main.yml`, never by editing its files.

```yaml
- name: Prepare Docker hosts
  hosts: docker_hosts
  become: true
  vars:
    docker_edition: ce
    docker_install_compose_plugin: true
    docker_users:
      - deploy
  roles:
    - role: geerlingguy.docker
```

*docker.yml: three variables tune the role for this team.*

```bash
ansible-playbook -i inventory.ini docker.yml --limit staging
```

```plaintext
PLAY RECAP *********************************************************************
stg-app-01                 : ok=19   changed=8    unreachable=0    failed=0    skipped=9    rescued=0    ignored=0
stg-app-02                 : ok=19   changed=8    unreachable=0    failed=0    skipped=9    rescued=0    ignored=0
```

The skipped tasks are normal. A good community role carries tasks for several distributions and skips the ones that do not match the host. Your exact counts depend on the role version and the operating system.

> **Note**
> 
> If you must change how a Galaxy role behaves beyond its variables, do not edit the downloaded copy. The next install overwrites it. Fork the repository, tag your own release and point `src` at the fork.

---

## 6. Judging a Role Before You Trust It

A role you install will run with `become: true` on your servers. That makes it as powerful as any script you wrote yourself, so treat it like code review, not like downloading an app.

![Decision flow for using a Galaxy role. A black node at the top says Need: Docker on 40 servers. Next, check Galaxy for activity, supported platforms and licence. Then read the role code, its tasks, defaults and handlers, highlighted in yellow. If it fits, pin a version in requirements.yml. If it does not fit, write your own role with ansible-galaxy role init. Both paths lead to a black node: test on staging, then roll out.](../images/ansible-galaxy-roles-concept/1796032480053-276890385.png)

*Reading the code takes 20 minutes. Debugging a surprise role in production takes much longer.*

| Check | Where to look | Good sign |
|---|---|---|
| Is it maintained? | Release tags and recent commits on the source repository | Releases within the last year, issues answered |
| Does it support your OS? | `meta/main.yml` platforms and the README | Your exact distribution and version listed |
| What can you tune? | `defaults/main.yml` | Clear variables with sensible defaults |
| What does it really do? | `tasks/` and `handlers/` | No surprise downloads, reboots or firewall changes |
| Can you use it legally? | The licence field and LICENSE file | MIT, Apache 2.0 or another licence your company allows |
| Is it tested? | A `molecule/` folder or CI badge | Tests run on several platforms |

> 💡 **Galaxy versus writing your own**
> 
> Use a Galaxy role when it solves a common problem well and you can tune it with variables. Write your own when the job is specific to your company, or when the community role does far more than you need. Many teams do both: community roles for Docker or Java, and their own thin roles for app setup.

---

## 7. Charvi's Rollout, Done Properly

After the 35 minute outage Charvi spent one afternoon fixing the process instead of the servers.

1. **Pick and read:** compared the Docker role's `defaults/main.yml` with what the 280 line home grown role did, and found the variable that had been renamed.
2. **Pin:** wrote `requirements.yml` with `geerlingguy.docker` at 7.4.1 and the internal nginx role from Git at v1.3.0.
3. **Set the path:** added `roles_path = ./roles` to `ansible.cfg` and put the downloaded roles in `.gitignore`.
4. **Install in CI:** made the pipeline run `ansible-galaxy install -r requirements.yml -p roles/` before every playbook.
5. **Test first:** ran the playbook against two staging servers, then in batches of 10 across all 40.
6. **Upgrade on purpose:** any version bump now goes through a pull request that changes one line in requirements.yml.

The 280 line custom role was deleted. Docker on all 40 servers now comes from a role with a few hundred users testing it, and every engineer and every pipeline gets exactly the same version.

---

## 8. Common Myths

**✅ Pros**

- Reality: Galaxy roles are plain YAML you can read in minutes before running them.
- Reality: requirements.yml with exact versions makes community roles as stable as your own code.
- Reality: Git URLs and private hubs let you share internal roles with the same tool.
- Reality: roles are still fully supported alongside collections.

**❌ Cons**

- Myth: anything on Galaxy is reviewed and safe by default.
- Myth: community roles break all the time, so never use them.
- Myth: ansible-galaxy only works with the public website.
- Myth: roles are dead now that collections exist.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Installing without a version | A new release changes variables and breaks hosts | Pin an exact tag in requirements.yml |
| Editing the downloaded role | The next install wipes the change | Override variables, or fork and tag your own release |
| Installing into ~/.ansible/roles only | Works on one laptop, fails in CI | Use roles_path or -p to keep roles in the project |
| Skipping the code read | A role reboots hosts or opens ports you did not expect | Read tasks, handlers and defaults first |
| Copying role folders from blogs | No version, no source, no updates | Install from the original repository by name |

---

## 10. Interview Questions on This Topic

Galaxy questions often come up when interviewers check whether you have used Ansible in a team or only on your laptop.

| Question | What a strong answer includes |
|---|---|
| What is Ansible Galaxy? | Public hub for roles and collections, ansible-galaxy CLI, namespace.role naming |
| How do you install roles for a project? | requirements.yml, exact versions, ansible-galaxy install -r, roles_path |
| How do you share internal roles? | Git source with scm: git and a tag, or a private automation hub |
| How do you customise a Galaxy role? | Override defaults with variables, never edit the copy, fork if needed |
| Is it safe to use community roles? | Read the code, check maintenance and licence, pin, test on staging |

#### A weak answer and a strong one

> Galaxy is a website where you can download Ansible roles. I run ansible-galaxy install and use them.

> Galaxy is the community hub for roles and collections. In my last project every role came from a requirements.yml with exact tags, the community Docker role from Galaxy and our own nginx role from GitLab. CI ran ansible-galaxy install with -r before each playbook, and upgrades were one line pull requests tested on staging first.

The strong answer shows version pinning, mixed sources and a safe upgrade path. Those are exactly the things that break when a team uses Galaxy carelessly.

---

## 11. Try This Today

This takes about 20 minutes on any machine with Ansible installed, such as WSL, a Multipass VM or a free tier cloud instance.

- **Create a project:** make a folder with an `ansible.cfg` that sets `roles_path = ./roles`.
- **Write requirements.yml:** add one community role, for example `geerlingguy.docker`, with an exact version tag from its GitHub releases page.
- **Install it:** run `ansible-galaxy install -r requirements.yml -p roles/` and then `ansible-galaxy role list -p roles/`.
- **Read it:** open `roles/geerlingguy.docker/defaults/main.yml` and list three variables you would change.
- **Check a playbook:** write a playbook that uses the role and run `ansible-playbook --syntax-check` on it.

---

## 12. Key Takeaways

- Ansible Galaxy is a public hub for roles and collections; ansible-galaxy is the CLI that installs them.
- Galaxy roles are named namespace.role_name and behave exactly like your own roles.
- requirements.yml with exact versions keeps every laptop and pipeline on the same role code.
- Roles can also come from Git, tarballs or a private automation hub.
- Tune community roles through their variables, and read their tasks before trusting them with become.
- Next up is **What are Handlers?**, which explains the special tasks that run only when something changed, like restarting Docker after its config file is updated.
