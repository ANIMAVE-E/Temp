# apt

*Ansible › Modules*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-apt

Advik ran infrastructure for a quick commerce grocery app in Gurugram. The order API lived on 40 Ubuntu 24.04 servers on AWS, and two days before the Diwali sale the plan was to grow to 64. An AWX job ran the Ansible bootstrap role on every new instance. Nobody had touched that role in a year, and it had eleven separate `apt` tasks, each with `update_cache: true`, and nginx installed with `state: latest`.

The scale up went badly. Nine of the 24 new instances failed bootstrap with *Failed to lock apt for exclusive operation*, because Ubuntu's unattended upgrades were still running their first boot pass. The ones that worked took over 15 minutes each, and the job log showed the same `apt-get update` eleven times per host. Then on sale evening, a routine config deploy ran the same role on the old 40 servers. An nginx update had arrived that afternoon, `state: latest` pulled it on all 40 servers in one run, and the upgrade reloaded or restarted nginx everywhere within the same minute. About 1,900 orders failed at checkout in two minutes. Advik's postmortem had one line in bold: we use the apt module, but we do not use it properly.

![Map of this topic. A black header node says The apt module and points to six parts. What it is, for Debian and Ubuntu, shown in yellow. Cache and locks, fresh lists and a busy dpkg. Pins, repos and .deb files, holds and deb822. Upgrades and cleanup, safe, dist and autoremove, shown in yellow. Advik's sale night, done properly. And interview questions, what they really ask, in grey.](../images/ansible-apt/1796032471028-336366322.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the apt Module Is

> 💡 **In one line**
> 
> `ansible.builtin.apt` is the Ansible module that installs, upgrades, holds back and removes .deb packages on Debian and Ubuntu by describing the state you want, with full control over the package cache, versions, upgrade modes and cleanup.

APT is the package system on Debian, Ubuntu and their derivatives. On a server you would normally type `apt-get update` and `apt-get install`. The Ansible module does the same work through the `python3-apt` library, so it can check what is already installed before it changes anything.

In the last topic you saw the generic `package` module. It is fine for plain installs on a mixed fleet. The moment you need cache control, version pins, upgrade modes or .deb files, you need `apt` itself.

> Every apt task answers two questions: how fresh must the cache be, and how much change am I allowing?

---

## 2. Installing and Removing Packages

```yaml
- name: Base packages for order API servers
  hosts: orders
  become: true
  tasks:
    - name: Install runtime tools in one apt transaction
      ansible.builtin.apt:
        name:
          - nginx
          - curl
          - jq
          - unzip
        state: present
        update_cache: true
        cache_valid_time: 3600
        lock_timeout: 600

    - name: Remove telnet and its config files
      ansible.builtin.apt:
        name: telnet
        state: absent
        purge: true
```

*first.yml. One task, one transaction, one cache check.*

- **name:** a package or a list. Passing a list is far faster than a loop, which runs apt once per item.
- **state:** `present` (default), `absent`, `latest`, `build-dep` or `fixed`.
- **purge:** with `state: absent`, also deletes the package's config files, like `apt-get purge`.
- **lock_timeout:** seconds to wait for the dpkg lock. The default is 60.

The same install as an ad hoc command:

```bash
ansible orders -i inventory.ini -m ansible.builtin.apt -a "name=jq state=present update_cache=true cache_valid_time=3600" --become
```

On a fresh Ubuntu 24.04 server the output looks like this, trimmed; your counts and times will differ.

```plaintext
orders-41 | CHANGED => {
    "cache_update_time": 1796017722,
    "cache_updated": true,
    "changed": true,
    "stderr": "",
    "stdout_lines": [
        "Reading package lists...",
        "Building dependency tree...",
        "Reading state information...",
        "The following additional packages will be installed:",
        "  libjq1 libonig5",
        "The following NEW packages will be installed:",
        "  jq libjq1 libonig5",
        "0 upgraded, 3 newly installed, 0 to remove and 17 not upgraded."
    ]
}
```

Run it again within the hour and you get `SUCCESS` with `"cache_updated": false` and `"changed": false`. The cache was fresh enough, and jq was already there.

---

## 3. The Cache and the Lock

Most apt trouble in automation comes from two things: stale package lists and a busy dpkg lock.

| Setting | What happens | Good for |
|---|---|---|
| Neither update_cache nor cache_valid_time | Uses whatever lists are on disk, which can be days old on a new image | Hosts where another task just refreshed the cache |
| update_cache: true alone | Runs a full apt-get update on every run | One off tasks, never repeated in a role |
| cache_valid_time: 3600 | Refreshes only when the lists are older than an hour; it implies update_cache | Almost every role |
| lock_timeout: 600 | Waits up to ten minutes for unattended upgrades or cloud-init to finish | Freshly booted cloud instances |

With stale lists you get *No package matching 'jq' is available* even though the package exists. With a busy lock you get the error Advik saw. Both are timing problems, and both have a setting.

![How an apt task runs, in two rows. First row, left to right: the apt task arrives over SSH with become. It loads python3-apt and installs it if missing. It waits for the dpkg lock up to lock_timeout, shown in yellow. Second row: if the cache is older than cache_valid_time it refreshes it, shown in yellow. It compares installed versions with the wanted state. The black result is either ok, or apt-get runs and changed is true.](../images/ansible-apt/1796032471718-285168832.png)

*The lock wait and the cache check happen before apt-get ever runs. That is where most automation failures start.*

> **Note**
> 
> The module needs `python3-apt` on the target. Since `auto_install_module_deps` defaults to true, the module installs it for you when it is missing, which itself needs a working cache.

---

## 4. Versions, Pins and Holds

For anything that serves traffic, you want to control exactly which version is installed and when it changes.

```yaml
- name: Pin nginx on order API servers
  hosts: orders
  become: true
  tasks:
    - name: Install the tested nginx build
      ansible.builtin.apt:
        name: nginx=1.24.0-2ubuntu7*
        state: present
        allow_downgrade: true

    - name: Hold nginx so upgrades skip it
      ansible.builtin.dpkg_selections:
        name: nginx
        selection: hold

    - name: Upgrade openssl only where it is already installed
      ansible.builtin.apt:
        name: openssl
        state: latest
        only_upgrade: true
```

*pin.yml. Do not put quotes around the version inside the name.*

- **name=version:** `nginx=1.24.0-2ubuntu7*` uses a version wildcard, so any Ubuntu security rebuild of that release matches.
- **allow_downgrade:** lets apt move to the pinned version if a newer one is already installed.
- **dpkg_selections hold:** the same as `apt-mark hold nginx`. Upgrades skip the package until you set it back to install.
- **only_upgrade:** with `state: latest`, upgrades a package only if it is installed and never installs it fresh.

You can confirm the hold on the server itself:

```bash
apt-mark showhold
```

```plaintext
nginx
```

---

## 5. Upgrades and Cleanup

The `upgrade` option touches every installed package, so it belongs in a patching playbook, never in a base role. On a server without aptitude, which is the Ubuntu default, the module falls back to apt-get.

| upgrade value | What runs on Ubuntu 24.04 | Can remove packages? | Use it for |
|---|---|---|---|
| safe (or yes) | apt-get upgrade --with-new-pkgs | No | Routine weekly patching |
| dist | apt-get dist-upgrade | Yes, to resolve dependencies | Planned kernel and library jumps |
| full | aptitude full-upgrade, or apt-get dist-upgrade without aptitude | Yes | Rarely needed on servers |
| autoremove: true | Removes dependencies nothing needs any more | Yes, only unused ones | After upgrades, old kernels |

```yaml
- name: Weekly patching for order API servers
  hosts: orders
  become: true
  serial: 5
  max_fail_percentage: 0
  tasks:
    - name: Upgrade installed packages without removing any
      ansible.builtin.apt:
        upgrade: safe
        update_cache: true
        cache_valid_time: 3600
        lock_timeout: 600
      register: upgrade_result

    - name: Remove dependencies nothing needs any more
      ansible.builtin.apt:
        autoremove: true
        purge: true

    - name: Check for the reboot flag file
      ansible.builtin.stat:
        path: /var/run/reboot-required
      register: reboot_flag

    - name: Reboot only when Ubuntu asks for it
      ansible.builtin.reboot:
        reboot_timeout: 600
      when: reboot_flag.stat.exists

    - name: Wait for the health endpoint
      ansible.builtin.uri:
        url: http://localhost/healthz
        status_code: 200
      register: health
      retries: 10
      delay: 10
      until: health.status == 200
```

*patch.yml. Five servers at a time, and the held nginx is skipped by the upgrade.*

![Weekly patch flow in two rows. First row, left to right: serial 5, five servers at a time. Then upgrade safe with nginx held back, shown in yellow. Then autoremove, which clears old kernels and leftovers. Second row: a yellow check for the reboot-required flag file. Then reboot if flagged, followed by a health check. Then the black final step: the next five servers, or stop on failure.](../images/ansible-apt/1796032472549-586849991.png)

*Ubuntu writes /var/run/reboot-required when an update needs a reboot, so the playbook reboots only those servers.*

Two more options help on servers. `install_recommends: false` skips recommended extras and keeps images small. `policy_rc_d: 101` stops a newly installed service from starting until your config is in place.

---

## 6. Third Party Repos and .deb Files

The old way to add a repository was `apt_key` plus `apt_repository`. Both modules are deprecated in current ansible-core, because the `apt-key` tool itself is deprecated and gone from newer Debian releases. The replacement is `deb822_repository`, which writes a modern `.sources` file with its own signing key.

```yaml
- name: Add the official nginx repository
  hosts: orders
  become: true
  tasks:
    - name: Make sure the deb822 helper library is present
      ansible.builtin.apt:
        name: python3-debian
        state: present

    - name: Add nginx.org stable as a deb822 source
      ansible.builtin.deb822_repository:
        name: nginx
        types: deb
        uris: https://nginx.org/packages/ubuntu
        suites: "{{ ansible_facts['distribution_release'] }}"
        components: nginx
        signed_by: https://nginx.org/keys/nginx_signing.key
        state: present
      register: nginx_repo

    - name: Refresh the cache when the source changed
      ansible.builtin.apt:
        update_cache: true
      when: nginx_repo.changed

    - name: Install a .deb straight from a URL
      ansible.builtin.apt:
        deb: https://github.com/sharkdp/bat/releases/download/v0.24.0/bat_0.24.0_amd64.deb
        state: present
```

*repo.yml. deb822_repository never refreshes the cache by itself, so the next task does it only when the source changed.*

- **signed_by:** a key URL, a keyring path, a fingerprint or an inline key. The key applies to this repository only.
- **suites:** the release codename. The fact gives `noble` on Ubuntu 24.04.
- **deb:** a local path or URL to a .deb file. apt resolves its dependencies from your repositories.

---

## 7. Advik's Sale Night, Done Properly

Advik rewrote the role the week after Diwali and ran the next scale up, from 40 to 70 servers before a weekend sale, with these steps.

1. **One install task:** eleven apt tasks became one list with `cache_valid_time: 3600`, so each host refreshed the cache once.
2. **Wait, do not fail:** `lock_timeout: 600` let first boot unattended upgrades finish. All 30 new instances bootstrapped, each in under four minutes.
3. **No surprise upgrades:** nginx went to `state: present` with a version pin and a dpkg hold.
4. **Patching moved out:** upgrades now run only from patch.yml on Tuesday mornings, five servers at a time, with health checks.
5. **Dry run first:** `ansible-playbook -i prod.ini site.yml --check --diff` showed zero package changes on the old 40 servers before the sale deploy.
6. **nginx upgrades on purpose:** a new nginx build goes to staging, then production with the pin moved forward, as its own change.

> 💡 **What changed**
> 
> Advik's role stopped doing two jobs. The base role now only makes sure packages are present at known versions, and it waits politely for the lock. Changing versions is a separate, scheduled, batched playbook that nobody can trigger by accident during a sale.

---

## 8. apt Compared With Its Neighbours

| Module | What it manages | Typical task |
|---|---|---|
| ansible.builtin.apt | Installing, upgrading and removing .deb packages | Install nginx at a pinned version |
| ansible.builtin.package | Generic installs across families | Install git on Ubuntu and Rocky with one task |
| ansible.builtin.dpkg_selections | Hold or release packages | Hold nginx during a sale |
| ansible.builtin.deb822_repository | Repository sources and keys | Add the nginx.org or Docker repo |
| ansible.builtin.debconf | Answers to package install questions | Preseed a setting before install |

---

## 9. Myths and Beginner Mistakes

#### Myth vs reality

**✅ Pros**

- Reality: cache_valid_time gives fresh lists without an apt-get update on every run.
- Reality: state latest in a base role turns every deploy into a surprise upgrade.
- Reality: lock errors on new instances are a timing issue that lock_timeout solves.
- Reality: deb822_repository replaces apt_key and apt_repository in new playbooks.

**❌ Cons**

- Myth: update_cache true on every task is the safe choice.
- Myth: state latest is how you keep servers secure.
- Myth: dpkg lock errors mean the server is broken.
- Myth: apt_key is still the normal way to trust a repository.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| update_cache on every apt task | Minutes of repeated apt-get update | One task with cache_valid_time |
| Looping over packages | One apt run per item, slow | Pass the list to name |
| upgrade: dist in a base role | Packages can be removed on every run | Keep upgrades in a patch playbook |
| Quoting the version, name: "nginx='1.24*'" | apt cannot match the spec | Write nginx=1.24.0-2ubuntu7* with no inner quotes |
| Using apt_key with apt-key gone | Task fails on newer Debian | Use deb822_repository with signed_by |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| update_cache versus cache_valid_time? | Always refresh versus refresh only when older than N seconds |
| How do you stop one package from upgrading? | dpkg_selections hold, plus a version pin in name |
| Difference between upgrade safe and dist? | safe never removes packages; dist may remove to resolve dependencies |
| Why does apt fail with a lock error on new instances? | Unattended upgrades or cloud-init hold dpkg; raise lock_timeout |
| How do you add a third party repo today? | deb822_repository with signed_by, then refresh the cache |

#### A weak answer and a strong one

> I use apt with update_cache true and state latest so packages are always fresh and updated.

> In roles I use apt with a list, state present and cache_valid_time 3600, plus lock_timeout because new cloud instances often run unattended upgrades at boot. Critical packages like nginx get a version pin and a dpkg hold. Upgrades live in a separate patch playbook with upgrade safe, autoremove, serial batches, a reboot only when /var/run/reboot-required exists, and a health check. Repos come from deb822_repository with a scoped signing key.

The weak answer is exactly the setup that caused Advik's outage. The strong one shows the candidate knows where each risk lives.

---

## 11. Try This Today

This takes about 20 minutes and is free with Docker or Multipass on your laptop.

- **Get a target:** `multipass launch 24.04 --name lab`, or an Ubuntu 24.04 container with Python installed.
- **Install:** run the ad hoc command from section 2 twice and compare `cache_updated` and `changed`.
- **Pin and hold:** run pin.yml with the version from `apt-cache policy nginx` on your target, then check `apt-mark showhold`.
- **Dry run a patch:** run `ansible-playbook patch.yml --check --diff` and read which packages would upgrade, and confirm nginx is not one of them.
- **Clean up:** remove nginx with `state=absent purge=true` and delete the VM with `multipass delete --purge lab`.

---

## 12. Key Takeaways

- `ansible.builtin.apt` manages .deb packages with real control over cache, versions, upgrades and cleanup.
- Use one task with a list, `state: present` and `cache_valid_time` instead of repeated cache refreshes.
- Raise `lock_timeout` for freshly booted cloud instances.
- Pin versions and hold critical packages; keep `upgrade` and `state: latest` for a batched patch playbook.
- Add repositories with `deb822_repository` and a scoped `signed_by` key.
- Next up is **yum**, which shows what happens to old yum playbooks on today's RHEL family, where yum now points to dnf.
