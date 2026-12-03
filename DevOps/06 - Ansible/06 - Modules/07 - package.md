# package

*Ansible › Modules*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-package

Saanvi was a DevOps engineer at an edtech company in Hyderabad that sold recorded lectures for engineering entrance exams. The video pipeline ran on 30 transcoding workers. Eighteen were Ubuntu 24.04 servers from the early days. Twelve were Rocky Linux 9 machines that a new infrastructure lead had added three weeks before the exam season. Every worker mounted a shared NFS volume where lecturers uploaded raw videos.

The bootstrap role had grown into two copies of everything: an `apt` block with `when: ansible_facts['os_family'] == 'Debian'` and a `dnf` block for Red Hat, about 140 lines that said the same thing twice. Months earlier someone had added the NFS client only to the apt block. On the Rocky workers that task simply showed as *skipping*, and nobody reads skipping lines. When the twelve new workers picked up jobs, the NFS mount failed and 4,800 lecture uploads sat in the queue for three hours on a Sunday evening, while students waited for the mock test explanations. Saanvi's first fix was to switch the task to the generic `package` module with `name: nfs-common`. The next run failed on every Rocky host with *No package nfs-common available*. That failure taught the real lesson of this topic.

![Map of this topic. A black header node says The package module and points to six parts. What it is, one task for any distro, shown in yellow. How it picks a backend, using pkg_mgr, use and overrides. Options that pass through, and the ones that break. The name problem, nfs-common versus nfs-utils, shown in yellow. Saanvi's mixed fleet, fixed properly. And interview questions, what they really ask, in grey.](../images/ansible-package/1796032326152-287227799.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the package Module Is

> 💡 **In one line**
> 
> `ansible.builtin.package` is a generic Ansible module that installs or removes packages by handing your task to the right package manager module for each host, such as apt on Ubuntu or dnf on RHEL, so one task can cover a mixed fleet.

Every Linux family has its own package manager. Debian and Ubuntu use apt. RHEL, Rocky, AlmaLinux, Fedora and Amazon Linux 2023 use dnf. SUSE uses zypper and Alpine uses apk. Ansible has a dedicated module for each one, with options that match that tool.

The `package` module sits on top of them. It does not install anything by itself. It looks at the host, picks the matching module and passes your arguments along. That makes it a good fit for simple installs across distributions, and a poor fit when you need features that only one package manager has.

> package translates the package manager, not the package name.

---

## 2. Your First package Tasks

Some packages have the same name on both families. For those, one task is enough.

```yaml
- name: Base tools on every server
  hosts: all
  become: true
  tasks:
    - name: Install tools that share one name on both families
      ansible.builtin.package:
        name:
          - git
          - curl
          - chrony
          - rsync
        state: present

    - name: Remove telnet everywhere
      ansible.builtin.package:
        name: telnet
        state: absent
```

*first.yml. A list in `name` becomes one transaction in apt or dnf.*

- **name:** one package or a list. Version syntax depends on the backend, for example `git=1:2.43.0-1ubuntu7` for apt and `git-2.43.5` for dnf.
- **state:** `present` or `absent` work everywhere. `latest` works only when the backend supports it, which apt and dnf both do.
- **become: true:** installing and removing packages needs root on every distribution.

You can run it ad hoc too. Here it is against two hosts, one Ubuntu 24.04 and one Rocky Linux 9, where git was already installed on both; your versions will differ.

```bash
ansible workers -i inventory.ini -m ansible.builtin.package -a "name=git state=present" --become
```

```plaintext
worker-ub-01 | SUCCESS => {
    "cache_update_time": 1795892531,
    "cache_updated": false,
    "changed": false
}
worker-rk-01 | SUCCESS => {
    "changed": false,
    "msg": "Nothing to do",
    "rc": 0,
    "results": []
}
```

The two results look different because they come from two different modules. The Ubuntu reply has apt's cache fields. The Rocky reply has dnf's `results` list. That is the clearest proof that `package` is only a dispatcher.

---

## 3. How package Picks the Real Module

The work happens in an action plugin on the controller before anything reaches the host.

![How the package module picks a backend, top to bottom. A task on the controller says package name=chrony. A yellow check asks whether an override is set, through use or ansible_package_use. If yes, that module is used, for example dnf. If no, a yellow step reads the pkg_mgr fact and gathers it if missing, which gives apt on Ubuntu and dnf on Rocky and RHEL. Both paths end in a black node: the real module runs on the host with the same arguments passed through.](../images/ansible-package/1796032326832-403386634.png)

*The package module only decides which module to call. The real install is done by apt, dnf or another backend.*

1. If the task has `use: dnf` or similar, that module wins.
2. Otherwise, if the host has the variable `ansible_package_use` (available since ansible-core 2.17), that value is used.
3. Otherwise it reads the `pkg_mgr` fact. If facts were not gathered, it runs a small setup call that collects only that fact.
4. It calls the chosen module with every argument except `use`.

You can see what Ansible detects with the setup module.

```bash
ansible workers -i inventory.ini -m ansible.builtin.setup -a "filter=ansible_pkg_mgr"
```

```plaintext
worker-ub-01 | SUCCESS => {
    "ansible_facts": {
        "ansible_pkg_mgr": "apt"
    },
    "changed": false
}
worker-rk-01 | SUCCESS => {
    "ansible_facts": {
        "ansible_pkg_mgr": "dnf"
    },
    "changed": false
}
```

Output trimmed to the fact itself. On Fedora 41 and later the fact says `dnf5`, and on Alpine it says `apk`. When detection goes wrong, for example on a stripped container image, force it.

```yaml
- name: Force a backend when detection is wrong
  hosts: odd_images
  become: true
  tasks:
    - name: Install git with dnf even if facts are missing
      ansible.builtin.package:
        name: git
        state: present
        use: dnf
```

*use.yml. You can also set `ansible_package_use=dnf` for those hosts in the inventory.*

---

## 4. The Name Problem

This is the part that caught Saanvi. The module documentation says it plainly: package names are not translated. These are common pairs you will meet.

| What you want | Debian and Ubuntu | RHEL, Rocky, Alma | Same name? |
|---|---|---|---|
| NFS client | nfs-common | nfs-utils | No |
| Apache web server | apache2 | httpd | No |
| dig and nslookup | dnsutils | bind-utils | No |
| Cron daemon | cron | cronie | No |
| YAML headers for builds | libyaml-dev | libyaml-devel | No |
| Time sync | chrony | chrony | Yes, but the service is chrony vs chronyd |
| git, curl, rsync, tar | same | same | Yes |

The clean pattern is to keep the names in variable files, one per OS family, and load the right file from facts. The tasks stay identical for every host.

```yaml
base_packages:
  - nfs-common
  - chrony
  - rsync
chrony_service: chrony
```

*vars/Debian.yml*

```yaml
base_packages:
  - nfs-utils
  - chrony
  - rsync
chrony_service: chronyd
```

*vars/RedHat.yml. The file names match the `os_family` fact exactly.*

---

## 5. Options That Pass Through, and Ones That Break

Everything you put in a package task, except `use`, goes straight to the backend. If the backend does not know an option, the task fails with an *Unsupported parameters* error on that host.

| Option | apt | dnf | Safe in a mixed package task? |
|---|---|---|---|
| name, state present or absent | Yes | Yes | Yes |
| state: latest | Yes | Yes | Yes on these two |
| update_cache | Yes, runs apt-get update | Yes, refreshes metadata | Yes |
| autoremove | Yes | Yes | Yes |
| cache_valid_time | Yes | No | No, fails on RHEL hosts |
| install_recommends | Yes | No | No |
| enablerepo, security, exclude | No | Yes | No, fails on Ubuntu hosts |

Check mode follows the backend as well. apt and dnf both support `--check`, so a dry run with package works on both families.

> **Note**
> 
> A good rule: if a task needs one option from the No rows, it is not a package task any more. Write it with apt or dnf and a `when` on `os_family`.

---

## 6. A Role That Works on Both Families

Here is the playbook Saanvi ended up with. The NFS mount itself lives in the storage role, so this one only makes sure the client and time sync are in place.

```yaml
- name: Bootstrap transcoding workers
  hosts: workers
  become: true
  tasks:
    - name: Load package and service names for this OS family
      ansible.builtin.include_vars:
        file: "vars/{{ ansible_facts['os_family'] }}.yml"

    - name: Install shared storage and time sync packages
      ansible.builtin.package:
        name: "{{ base_packages }}"
        state: present
        update_cache: true

    - name: Start and enable the time sync service
      ansible.builtin.service:
        name: "{{ chrony_service }}"
        state: started
        enabled: true
```

*workers.yml. Three tasks replace the 140 line copy and paste role.*

![A role that works on both families, in two rows. First row, left to right: facts gathered, the os_family is Debian or RedHat. Then include_vars loads the family file, shown in yellow. Then the host names, nfs-common or nfs-utils. Second row: the package task with one list and state present, shown in yellow. Then the service task with chrony or chronyd. Then the outcome in black: the same role for both families.](../images/ansible-package/1796032327518-164535286.png)

*Facts pick the variable file, the variable file picks the names, and package picks the package manager.*

If you want a report of what is installed afterwards, `package_facts` reads the package database on any supported family and fills `ansible_facts.packages`.

```yaml
- name: Report installed versions
  hosts: workers
  become: true
  tasks:
    - name: Read the package database
      ansible.builtin.package_facts:
        manager: auto

    - name: Show the installed chrony version
      ansible.builtin.debug:
        msg: "chrony {{ ansible_facts.packages['chrony'][0].version }}"
      when: "'chrony' in ansible_facts.packages"
```

*facts.yml. Each key in `ansible_facts.packages` holds a list, because a package can be installed in more than one version.*

---

## 7. package Compared With the Specific Modules

| Module | Works on | Strength | Use it when |
|---|---|---|---|
| ansible.builtin.package | Any family with a known backend | One task for a mixed fleet | Plain installs and removals |
| ansible.builtin.apt | Debian, Ubuntu | cache_valid_time, .deb files, upgrade modes | You need apt specific control |
| ansible.builtin.dnf | RHEL family, Fedora, Amazon Linux 2023 | security, exclude, enablerepo, groups | Patching and repo control |
| ansible.builtin.package_facts | Most families | Reads what is installed | Reports, audits and conditions |
| ansible.windows.win_package | Windows | MSI and EXE installs | package does not cover Windows |

---

## 8. Saanvi's Fix, Step by Step

1. **Find the gap:** `ansible workers -m ansible.builtin.setup -a "filter=ansible_pkg_mgr"` confirmed 18 apt hosts and 12 dnf hosts.
2. **Split names from logic:** the names went into `vars/Debian.yml` and `vars/RedHat.yml`.
3. **One task:** the two package blocks became a single package task with `name: "{{ base_packages }}"`.
4. **Dry run:** `ansible-playbook -i prod.ini workers.yml --check --diff` showed nfs-utils as a change on exactly 12 Rocky hosts and nothing on Ubuntu.
5. **Apply:** the real run took four minutes, the storage role mounted the share on all 30 workers, and the 4,800 queued uploads cleared by 11 PM.
6. **Guard it:** a CI job now runs the role against one Ubuntu and one Rocky container on every pull request.

> 💡 **What changed**
> 
> Saanvi stopped writing two copies of every task and stopped expecting Ansible to guess package names. The package manager is chosen by the package module, the names are chosen by a variable file, and a missing name now fails loudly in CI instead of hiding behind a skipping line.

---

## 9. Myths and Beginner Mistakes

#### Myth vs reality

**✅ Pros**

- Reality: package only picks the package manager; names still differ per family.
- Reality: options are passed through, so apt only or dnf only options break other hosts.
- Reality: package is idempotent because apt and dnf check the installed state first.
- Reality: for patching with security or exclude you should use dnf directly.

**❌ Cons**

- Myth: package translates names like apache2 into httpd for you.
- Myth: any option from the apt docs works in a package task.
- Myth: package is a lighter, less safe version of the real modules.
- Myth: package is the right choice for every package task.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Hardcoding a Debian name in package | Fails on RHEL with No package available | Keep names in per family vars files |
| Duplicate apt and dnf blocks with when | Changes land in one block only | One package task plus vars |
| Adding cache_valid_time to package | Unsupported parameters error on dnf hosts | Use update_cache, or apt with a when |
| Looping over packages one by one | One transaction per item, slow runs | Pass the whole list to name |
| Using package on Windows hosts | No backend is found | Use ansible.windows.win_package |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does the package module do? | Picks apt, dnf or another backend from pkg_mgr and passes arguments through |
| Does package translate package names? | No; use per family vars and include_vars |
| When would you not use package? | When you need security, exclude, enablerepo, cache_valid_time or .deb files |
| How do you force a backend? | use on the task, or ansible_package_use as a host variable |
| How do you check what is installed? | package_facts and ansible_facts.packages |

#### A weak answer and a strong one

> The package module installs packages on any Linux, so I use it everywhere instead of apt and yum.

> package is a dispatcher. It reads the pkg_mgr fact, or use and ansible_package_use if set, and runs apt, dnf or another module with the same arguments. It does not translate names, so I keep names like nfs-common and nfs-utils in vars per os_family. I use it for plain installs on mixed fleets, and switch to dnf or apt when I need options like security, exclude or cache_valid_time, because those break on the other family.

The second answer explains the mechanism, names the limit and gives a clear rule for when to switch. That is what interviewers listen for.

---

## 11. Try This Today

This runs on your laptop with Docker and costs nothing, in about 20 minutes.

- **Start two targets:** `docker run -d --name ub ubuntu:24.04 sleep infinity` and `docker run -d --name rk rockylinux/rockylinux:9 sleep infinity`, then install Python in the Ubuntu one with `docker exec ub bash -c "apt-get update && apt-get install -y python3"`.
- **Inventory:** create `inventory.ini` with `ub` and `rk` under `[workers]` and `ansible_connection=community.docker.docker` (install the collection with `ansible-galaxy collection install community.docker`).
- **Detect:** run the setup command from section 3 and note apt and dnf.
- **Break it:** run package with `name=nfs-common` and read the error on the Rocky container.
- **Fix it:** add the two vars files and run workers.yml, then run it again and check that every task says ok.

---

## 12. Key Takeaways

- `ansible.builtin.package` chooses the backend module from `pkg_mgr`, `use` or `ansible_package_use`.
- It never translates names; keep per family names in vars files loaded from `os_family`.
- Every option except `use` is passed through, so stick to name, state, update_cache and autoremove in mixed tasks.
- Switch to apt or dnf when you need options only one of them has.
- `package_facts` tells you what is installed on any supported family.
- Next up is **apt**, which goes deep on Ubuntu and Debian: cache control, version pins, upgrades, .deb files and adding third party repositories safely.
