# Collections

*Ansible › Ansible Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-collections

Kartik was a DevOps engineer at a warehouse software company in Pune. The product tracked parcels for 140 warehouses, and every Monday at 7 AM a GitLab pipeline ran an Ansible playbook that rolled the new shipment tracker container onto 22 servers. It had worked for a year. Then the platform team rebuilt the CI runner image to make it smaller, and the Monday deploy failed in 9 seconds with `couldn't resolve module/action 'community.docker.docker_container'`.

Nobody had touched the playbook. The old image had the big `ansible` package with dozens of collections inside. The new image had only `ansible-core`, which carries none of them. Kartik spent three hours bisecting runner images while 1,800 warehouse staff waited for a fix to a label printing bug. Two weeks later a second surprise came: the playbook passed on Kartik's laptop but failed on a teammate's, because their laptops had different versions of `community.general`. Both problems had the same root cause. The team depended on collections without ever saying which ones, or which versions.

![Map of this topic. A black header node says Collections and points to six parts. What it is, namespace.name packages. requirements.yml, pinned versions. core versus ansible, what ships in the box. FQCN in playbooks, no guessing. Install and list, Kartik's Monday deploy. And interview questions, what they ask.](../images/ansible-collections/1796032096283-614548882.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Collection Is

> 💡 **In one line**
> 
> A collection is a versioned package of Ansible content, such as modules, plugins, roles and playbooks, published under a `namespace.name` like `amazon.aws` or `community.docker`, and installed with `ansible-galaxy` separately from Ansible itself.

In the last two topics you met modules and plugins. Almost none of the ones you use daily live inside Ansible itself any more. They live in collections. The `docker_container` module lives in `community.docker`. The EC2 inventory plugin lives in `amazon.aws`. The `sysctl` module lives in `ansible.posix`.

The name has two parts. The **namespace** is the owner, such as `amazon`, `community`, `ansible`, `kubernetes` or your own company. The **collection name** is the package inside it. Put a module name after both and you get the **fully qualified collection name**, or FQCN: `community.docker.docker_container`.

Each collection has its own version number and its own release cycle. That is the whole point. The AWS modules can ship a fix next week without waiting for a new Ansible release, and your project decides when to take it.

---

## 2. ansible-core Versus the ansible Package

This difference is exactly what broke Kartik's Monday. There are two things you can install with pip, and they have confusingly similar names.

|  | ansible-core | ansible (community package) |
|---|---|---|
| What it contains | The engine, CLI tools and ansible.builtin only | ansible-core plus dozens of popular collections |
| Example modules included | copy, file, apt, dnf, service, template | Those plus community.docker, amazon.aws, ansible.posix and more |
| Install command | pip install ansible-core | pip install ansible |
| Install size | Small | Much bigger, because of all the collections |
| Who picks collection versions | You, through requirements.yml | The package maintainers, per release |
| Good for | CI images and controlled projects | Learning and quick experiments |

Check which one you have with `ansible --version`. The first line says `ansible [core 2.21.x]` either way, so look at the collection list instead. If `ansible-galaxy collection list` prints almost nothing, you have core only.

> **Note**
> 
> The ansible package is a convenience bundle. It does not freeze what a project needs. Two engineers with different ansible package versions can still get different collection versions, so serious projects list their collections explicitly.

---

## 3. What Is Inside a Collection

A collection is a folder with a fixed layout. When it is installed, it lands at `ansible_collections/<namespace>/<name>/` inside a collections path.

![Where an installed collection lives and what is inside it, from top to bottom. A black node says ansible_collections, inside a collections path. It contains community, the namespace folder, which contains docker, the collection folder, highlighted in yellow. Inside the collection folder, shown in a dashed box, are four parts: MANIFEST.json with the name, version and dependencies; meta/runtime.yml with requires_ansible and redirects; plugins, highlighted in yellow, with modules, inventory plugins and filters; and roles, with reusable automation.](../images/ansible-collections/1796032097133-438227993.png)

*The folder path is the name: ansible_collections/community/docker is community.docker.*

- **galaxy.yml:** the source metadata you write: namespace, name, version, authors, license and dependencies on other collections. When built, it becomes `MANIFEST.json`.
- **meta/runtime.yml:** declares `requires_ansible`, the minimum ansible-core version, and redirects old module names to new ones.
- **plugins/:** modules, inventory, lookup, filter, connection and callback plugins, plus shared `module_utils`.
- **roles/ and playbooks/:** roles you can call as `namespace.name.role_name`.

You can create the skeleton for your own collection in one command. This is how companies package internal modules and roles once several teams need them.

```bash
ansible-galaxy collection init acme.shipping
find acme -maxdepth 3 | sort
```

*`collection init` creates the folder layout and a starter `galaxy.yml`.*

```plaintext
- Collection acme.shipping was created successfully
acme
acme/shipping
acme/shipping/README.md
acme/shipping/docs
acme/shipping/galaxy.yml
acme/shipping/meta
acme/shipping/meta/runtime.yml
acme/shipping/plugins
acme/shipping/plugins/README.md
acme/shipping/roles
```

Later, `ansible-galaxy collection build` turns the folder into a tarball like `acme-shipping-1.0.0.tar.gz` that you can upload to Galaxy, a private Automation Hub, or simply install from a file.

---

## 4. Installing and Listing Collections

`ansible-galaxy collection install` downloads a collection from **Ansible Galaxy** at galaxy.ansible.com by default. Companies on Red Hat Ansible Automation Platform also pull certified collections from Automation Hub.

```bash
ansible-galaxy collection install community.docker
ansible-galaxy collection install 'amazon.aws:==10.1.0'
ansible-galaxy collection install 'community.general:>=11.0.0,<12.0.0'
ansible-galaxy collection install community.docker --upgrade
```

*Install the latest, an exact version, a version range, and upgrade an existing one. Quote the version so the shell does not read the angle brackets.*

Without any options, collections go to `~/.ansible/collections/ansible_collections`. That folder belongs to one user on one machine, which is exactly why laptops drift apart. To see what you have, list it.

```bash
ansible-galaxy collection list
```

This output is from Kartik's project folder on an Ubuntu 24.04 runner after the fix. Your paths and versions will differ.

```plaintext
# /home/kartik/tracker-ops/collections/ansible_collections
Collection                               Version
---------------------------------------- -------
amazon.aws                               10.1.0
ansible.posix                            2.0.0
community.docker                         4.6.0
community.general                        11.1.0
community.library_inventory_filtering_v1 1.1.5
```

Notice the last line. Kartik never asked for `community.library_inventory_filtering_v1`. It came in because `community.docker` declares it as a dependency, and `ansible-galaxy` resolves dependencies for you, like pip does for Python packages.

#### Python libraries are a separate step

A collection brings Ansible code, not the Python libraries that code imports. The `amazon.aws` modules need `boto3` and `botocore` on whichever machine the module runs, usually the control node for cloud modules. Many collections ship a `requirements.txt` listing them. Forgetting this gives a clear but annoying error at run time.

```bash
ansible-doc -l community.docker | head -3
ansible-doc community.docker.docker_container
```

*`ansible-doc` lists the modules in a collection and shows full documentation for one, from the version you actually installed.*

---

## 5. Pinning Versions With requirements.yml

The fix for drifting laptops and broken runners is one file in the repository that names every collection and version the project needs.

```yaml
---
collections:
  - name: amazon.aws
    version: "10.1.0"
  - name: community.docker
    version: "4.6.0"
  - name: community.general
    version: "11.1.0"
  - name: ansible.posix
    version: "2.0.0"
```

*requirements.yml at the root of the project. Exact versions mean every run gets the same code.*

```bash
ansible-galaxy collection install -r requirements.yml -p ./collections
```

*`-r` reads the file. `-p` installs into a folder inside the project instead of the home directory.*

```plaintext
Starting galaxy collection install process
Process install dependency map
Starting collection install process
Installing 'amazon.aws:10.1.0' to '/home/kartik/tracker-ops/collections/ansible_collections/amazon/aws'
amazon.aws:10.1.0 was installed successfully
Installing 'community.docker:4.6.0' to '/home/kartik/tracker-ops/collections/ansible_collections/community/docker'
community.docker:4.6.0 was installed successfully
```

Then tell Ansible to look there, in the project's `ansible.cfg`. A relative path here is resolved from the folder that holds the config file.

```plaintext
[defaults]
collections_path = ./collections
```

*ansible.cfg in the project root. Without it, Ansible still finds a collections folder that sits right next to the playbook, but the setting makes it explicit for every command.*

A `requirements.yml` entry can also point at a Git repository with `type: git` and a tag as the version, or at a local tarball. Internal collections often come in that way.

---

## 6. Using Collections in a Playbook

Always call modules by their FQCN, even the builtin ones. It removes any doubt about which module runs when two collections have modules with the same short name.

```yaml
---
- name: Deploy the shipment tracker
  hosts: app
  become: true
  tasks:
    - name: Set the server time zone to IST
      community.general.timezone:
        name: Asia/Kolkata

    - name: Raise the connection backlog
      ansible.posix.sysctl:
        name: net.core.somaxconn
        value: "4096"
        state: present

    - name: Run the tracker container
      community.docker.docker_container:
        name: tracker
        image: registry.example.in/tracker:3.8.2
        state: started
        restart_policy: unless-stopped
        published_ports:
          - "8080:8080"

    - name: Copy the release notes
      ansible.builtin.copy:
        src: files/RELEASE.txt
        dest: /opt/tracker/RELEASE.txt
        mode: "0644"
```

*deploy.yml using four collections, each module named in full.*

When a task names a module, Ansible searches in a fixed order. If the collection is not in any of those places, the run stops before touching a single server.

![How Ansible finds a module, in two rows. Top row: a task names a module by FQCN, such as community.docker.docker_container. Ansible checks the adjacent folder, a collections directory next to the playbook, highlighted in yellow. Then it checks collections_path from ansible.cfg or the default. Bottom row: if found, shown in black, the module is sent to the node. If not found, shown in grey, the run fails with couldn't resolve module.](../images/ansible-collections/1796032098051-704899710.png)

*No collection, no run. The error appears before any host is contacted.*

Here is the exact error Kartik saw on the new runner, from ansible-core 2.21. A syntax check gives the same error, which makes it a cheap first CI step.

```plaintext
[ERROR]: couldn't resolve module/action 'community.docker.docker_container'. This often indicates a misspelling, missing collection, or incorrect module path.
Origin: /builds/ops/tracker-ops/deploy.yml:16:7
```

There is also a play level `collections:` keyword that lets you write short names like `docker_container`. It still works, but linters such as `ansible-lint` flag short names through their `fqcn` rules, and most teams avoid it.

---

## 7. Kartik's Pipeline, Fixed Properly

Kartik rebuilt the setup so that the runner image no longer matters. The steps took one afternoon.

1. **List what is used:** `grep -rhoE '[a-z_]+\.[a-z_]+\.[a-z_0-9]+:' playbooks roles | sort -u` showed four collections in use.
2. **Pin them:** wrote `requirements.yml` with the exact versions that already worked in production.
3. **Install inside the project:** set `collections_path = ./collections` in `ansible.cfg` and added `collections/` to `.gitignore`.
4. **Rename to FQCN:** changed every short module name and let `ansible-lint` catch the ones missed.
5. **Install in CI:** added one `ansible-galaxy` step before the playbook runs.
6. **Upgrade on purpose:** bump one version in a merge request, read the changelog, run against staging first.

```yaml
deploy:
  image: python:3.12-slim
  stage: deploy
  script:
    - pip install "ansible-core==2.21.*"
    - ansible-galaxy collection install -r requirements.yml -p ./collections
    - ansible-playbook -i inventory/prod.ini deploy.yml
```

*The deploy job in .gitlab-ci.yml. The runner only needs Python; everything else is declared in the repository.*

The collection install step takes about 40 seconds on that runner. The next Monday deploy finished in 6 minutes, and the laptop mismatch disappeared because every laptop now ran the same install command.

> 💡 **What changed**
> 
> Kartik did not change a single task's behaviour. The project simply stopped relying on whatever happened to be installed on the machine and started declaring its own dependencies, the same way a Node project has package.json and a Python project has requirements.txt.

---

## 8. Common Myths

**✅ Pros**

- Reality: ansible-core ships only ansible.builtin; most cloud, container and Linux extras come from collections.
- Reality: a pinned requirements.yml gives everyone the same versions, whichever ansible package they have.
- Reality: Ansible never downloads collections during a run; they must be installed first.
- Reality: any team can build a collection for internal modules and roles and install it from Git or a tarball.

**❌ Cons**

- Myth: installing Ansible gives you every module you will ever need.
- Myth: if everyone installs the ansible package, versions will match.
- Myth: a playbook fetches missing collections on its own when it runs.
- Myth: collections are only for vendors like AWS and Red Hat.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No requirements.yml | CI and laptops run different module code | Commit requirements.yml with exact versions |
| Short module names | The wrong same named module can run, linters complain | Use FQCN for every task |
| Installing only to the home folder | Old versions linger and differ per user | Install with -p ./collections and set collections_path |
| Forgetting Python libraries | amazon.aws fails asking for boto3 | Install the collection's requirements.txt too |
| Upgrading majors blindly | Removed options break playbooks | Read the changelog and test on staging first |
| Committing the collections folder | Huge diffs and stale code in Git | Ignore it and install in CI |

---

## 10. Interview Questions on This Topic

Collections come up whenever an interviewer checks whether you have run Ansible in a real team, not just on a laptop.

| Question | What a strong answer includes |
|---|---|
| What is an Ansible collection? | Versioned package of modules, plugins and roles under namespace.name, installed with ansible-galaxy |
| ansible-core vs ansible? | Core has only ansible.builtin; the ansible package bundles many collections |
| What is an FQCN and why use it? | namespace.collection.module; removes ambiguity, required by lint rules |
| How do you make runs reproducible? | Pinned requirements.yml, project collections_path, install step in CI |
| Where does Ansible look for collections? | Adjacent collections folder, then collections_path, default under ~/.ansible |

#### A weak answer and a strong one

> Collections are groups of modules. You install them with ansible-galaxy when a module is missing.

> A collection is a versioned package of modules, plugins and roles named namespace.name, like community.docker. ansible-core only ships ansible.builtin, so a project should declare its collections in requirements.yml with exact versions, install them into the project in CI and call every module by its FQCN. On my last team a slimmer runner image broke our deploy with couldn't resolve module/action, and pinning collections this way stopped it from happening again.

The strong answer explains the naming, separates core from collections, gives the reproducibility pattern and ends with a real failure and fix.

---

## 11. Try This Today

Everything here runs free on WSL, a Multipass VM or any Linux laptop in about 20 minutes.

- **Set up:** `python3 -m venv lab`, activate it with `. lab/bin/activate` and run `pip install ansible-core`. Then run `ansible-galaxy collection list` and see how little is there.
- **Pin:** create the `requirements.yml` from section 5 and run `ansible-galaxy collection install -r requirements.yml -p ./collections`.
- **Point to it:** add `collections_path = ./collections` under `[defaults]` in `ansible.cfg` and list again.
- **Break it:** write a playbook using `community.general.timezone`, delete the collections folder and run `ansible-playbook --syntax-check` to see the error.
- **Explore:** run `ansible-doc -l ansible.posix` and read one module's documentation.

---

## 12. Key Takeaways

- A collection is a versioned package of modules, plugins and roles named namespace.name.
- ansible-core ships only ansible.builtin; the ansible package bundles many collections for convenience.
- requirements.yml with exact versions, installed into the project, makes every run use the same code.
- Call every module by its FQCN, such as community.docker.docker_container.
- Collections bring Ansible code only; Python libraries like boto3 are a separate install.
- Next up is **Facts**, which shows how Ansible discovers details about each server, such as its OS, IP addresses and memory, and how to use them in playbooks.
