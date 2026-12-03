# dnf

*Ansible › Modules*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-dnf

Yuvan was a DevOps engineer at a health insurance company in Pune. The claims platform ran on 48 RHEL 9 virtual machines, and every month the security team sent a list of CVEs that had to be patched within seven days. The patch playbook had been written in a hurry two years earlier. Its main task was a single line: `shell: dnf -y update`.

One Saturday night in the 11 PM maintenance window, Yuvan ran it on all 48 servers at once. Everything reported *changed*, as it always did. By 11:40 PM the claims API was returning errors. The blanket update had pulled in a new OpenJDK build along with 212 other packages, and an old library in the claims service did not like it. Every server had the same change, so there was nothing healthy left to fail over to. Claims stayed down for 52 minutes, and about 3,100 hospital cashless approvals were stuck in a queue. On Monday the security lead asked a simple question: what exactly did we install, and why on every server at the same time? Yuvan had no clean answer. The fix was not a different tool. It was using Ansible's `dnf` module properly.

![Map of this topic. A black header node says The dnf module and points to six parts. What it is, packages on the RHEL family. state and idempotency, present, latest and absent. Versions and repos, groups, streams and EPEL. Safe patching, security, exclude and reboot. Yuvan's patch night, done properly. And interview questions, what they really ask.](../images/ansible-dnf/1796031774154-787238308.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the dnf Module Is

> 💡 **In one line**
> 
> `ansible.builtin.dnf` is the Ansible module that installs, upgrades and removes RPM packages on Red Hat family systems by describing the state you want, so a second run changes nothing if the server is already right.

DNF is the package manager on RHEL 8, 9 and 10, on Rocky Linux, AlmaLinux, Fedora and Amazon Linux 2023. It replaced the old `yum` tool, which is why `yum install` on these systems is just a pointer to dnf. The Ansible module talks to DNF through its Python API instead of running shell commands and guessing from the output.

That difference matters. `shell: dnf -y install git` always reports changed and tells you nothing. The module first checks whether git is already installed. If it is, the task reports *ok*. If not, it installs it and tells you exactly which packages went in. That is the idempotency you learned about in the modules topic, applied to packages.

> **Note**
> 
> Fedora 41 and later ship dnf5. You do not need a separate playbook for it: `ansible.builtin.dnf` has `use_backend: auto` by default and hands the work to `ansible.builtin.dnf5` when the target's `pkg_mgr` fact says dnf5.

---

## 2. Your First dnf Tasks

Here is the smallest useful playbook. It installs three packages in one transaction and makes sure telnet is gone.

```yaml
- name: Prepare claims API servers
  hosts: claims
  become: true
  tasks:
    - name: Install base tools in one transaction
      ansible.builtin.dnf:
        name:
          - git
          - tar
          - java-17-openjdk-headless
        state: present

    - name: Remove telnet if it exists
      ansible.builtin.dnf:
        name: telnet
        state: absent
```

*first.yml. Passing a list to `name` resolves all three packages in one dnf transaction.*

- **become: true:** package changes need root, so the play escalates with sudo.
- **name:** one package, a list, a version spec, a group, a URL or a local .rpm path.
- **state:** what you want: `present`, `latest` or `absent`.

You can also run the module ad hoc, which is handy when you want one package on a group of servers right now.

```bash
ansible claims -i inventory.ini -m ansible.builtin.dnf -a "name=git state=present" --become
```

Against a fresh RHEL 9 server the output looks like this; your package versions will differ.

```plaintext
claims-01 | CHANGED => {
    "changed": true,
    "msg": "",
    "rc": 0,
    "results": [
        "Installed: git-2.43.5-1.el9_4.x86_64",
        "Installed: git-core-2.43.5-1.el9_4.x86_64",
        "Installed: git-core-doc-2.43.5-1.el9_4.noarch",
        "Installed: perl-Git-2.43.5-1.el9_4.noarch"
    ]
}
```

Notice that `results` lists dependencies too. Run the same command again and you get `claims-01 | SUCCESS` with `"changed": false` and `"msg": "Nothing to do"`.

---

## 3. The state Option and Idempotency

Picking the right `state` is the most important decision in a dnf task.

| state | What it does | Changes on a rerun? | Use it for |
|---|---|---|---|
| present (or installed) | Installs the package if missing, never upgrades it | No, once installed | Most packages in a role |
| latest | Installs or upgrades to the newest version in enabled repos | Yes, whenever a repo has something newer | Planned patching only |
| absent (or removed) | Removes the package if installed | No, once removed | Cleaning up risky tools like telnet |
| no state, autoremove: true | Removes leaf dependencies nothing needs now | Only when leaves exist | Clean up after removals |

`present` is the safe default. A role that says `state: latest` for every package quietly turns every run into a patch run, which is exactly what bit Yuvan. Keep `latest` for the patching playbook, where you mean it.

---

## 4. How the Module Works Under the Hood

![How a dnf task runs, top to bottom. The task on the controller says dnf name=git state=present. The module is copied over SSH and runs with become on the target. The backend is picked, dnf or dnf5, from the pkg_mgr fact, shown in yellow. The module reads the rpm database and the repo metadata. A yellow decision asks whether the package is already in the wanted state. If yes, the result is ok with changed false and the message Nothing to do. If no, the transaction runs, GPG signatures are checked, and changed is true, shown in black.](../images/ansible-dnf/1796031798064-499065242.png)

*The module checks first and changes only what is different. That check is what makes reruns safe.*

- **Python bindings:** the module needs the dnf Python bindings on the target, the `python3-dnf` package, which RHEL family systems have by default.
- **Repo metadata:** dnf uses its cache. `update_cache: true` forces a check for fresh metadata, which you want before installs on long running servers.
- **GPG checks:** packages are verified against trusted keys. `disable_gpg_check` exists, but turning it on in production is a red flag.
- **Check mode:** the module fully supports `--check` and `--diff`, so you can see a transaction before it happens.

---

## 5. Versions, Groups, Module Streams and Repos

Real servers need more than plain package names. These are the forms you will use most.

```yaml
- name: Versions, groups, streams and repos
  hosts: claims
  become: true
  tasks:
    - name: Install httpd at version 2.4 or newer
      ansible.builtin.dnf:
        name: httpd >= 2.4
        state: present

    - name: Install a package group
      ansible.builtin.dnf:
        name: "@Development Tools"
        state: present

    - name: Install Node.js 20 from its module stream
      ansible.builtin.dnf:
        name: "@nodejs:20"
        state: present

    - name: Trust the EPEL signing key
      ansible.builtin.rpm_key:
        key: https://dl.fedoraproject.org/pub/epel/RPM-GPG-KEY-EPEL-9
        state: present

    - name: Install the EPEL release package
      ansible.builtin.dnf:
        name: https://dl.fedoraproject.org/pub/epel/epel-release-latest-9.noarch.rpm
        state: present

    - name: Install htop from EPEL only for this task
      ansible.builtin.dnf:
        name: htop
        state: present
        enablerepo: epel
        update_cache: true
```

*repos.yml for RHEL 9. Version operators need spaces around them, groups start with @, and streams use @name:stream.*

- **Version specs:** `httpd >= 2.4` or an exact `name-version`. The spaces around the operator are required.
- **Groups:** `@Development Tools` installs a whole group, the same as `dnf group install`.
- **Module streams:** `@nodejs:20` picks a version stream on RHEL 8 and 9. RHEL 10 ships alternative versions as normal packages, so check your release first.
- **enablerepo and disablerepo:** turn a repo on or off for this one transaction only. Nothing is saved in `/etc/yum.repos.d`.

---

## 6. Patching Safely With security, exclude and update_only

This is the playbook Yuvan wrote after the outage. It patches in batches, installs only security errata, leaves the JDK for its own tested change and reboots only when the kernel or core libraries changed.

```yaml
- name: Monthly security patching for claims servers
  hosts: claims
  become: true
  serial: "25%"
  max_fail_percentage: 0
  tasks:
    - name: Apply security updates only
      ansible.builtin.dnf:
        name: "*"
        state: latest
        security: true
        update_only: true
        update_cache: true
        exclude:
          - java-17-openjdk*
      register: patch_result

    - name: Show what changed
      ansible.builtin.debug:
        var: patch_result.results

    - name: Make sure the needs-restarting plugin is present
      ansible.builtin.dnf:
        name: dnf-plugins-core
        state: present

    - name: Check whether a reboot is needed
      ansible.builtin.command: dnf needs-restarting -r
      register: reboot_check
      changed_when: false
      failed_when: reboot_check.rc > 1

    - name: Reboot when core packages changed
      ansible.builtin.reboot:
        reboot_timeout: 900
      when: reboot_check.rc == 1

    - name: Wait for the claims API health check
      ansible.builtin.uri:
        url: http://localhost:8080/actuator/health
        status_code: 200
      register: health
      retries: 10
      delay: 15
      until: health.status == 200
```

*patch.yml. Twelve servers at a time, security errata only, and the play stops at the first failed batch.*

- **security: true:** with `state: latest`, only updates marked as security errata are installed, like `dnf upgrade --security`.
- **update_only: true:** upgrades what is installed and never installs anything new because of the `*`.
- **exclude:** keeps matching packages out of this transaction. The JDK gets its own change after testing.
- **dnf needs-restarting -r:** exits 1 when a reboot is needed and 0 when it is not, so the task treats only higher codes as failures.
- **serial and max_fail_percentage:** patch a quarter of the fleet at a time and stop everything if any host fails.

On a RHEL 9 server that just received a kernel update, the reboot check prints this:

```plaintext
Core libraries or services have been updated since boot-up:
  * kernel

Reboot is required to fully utilize these updates.
More information: https://access.redhat.com/solutions/27943
```

![Safe patch rollout in two rows. First row, left to right: a dry run with check and diff first, then a batch of 25 percent so the rest keep serving, then security updates that exclude the JDK, shown in yellow. Second row: needs-restarting -r, where exit 1 means reboot, shown in yellow, then reboot if needed followed by a health check, then the next batch or a stop on failure, shown in black.](../images/ansible-dnf/1796031805637-30961834.png)

*One batch at a time, security errata only, and a reboot only when the system says it needs one.*

---

## 7. dnf Compared With yum, package and apt

| Module | Works on | Status in late 2026 | When to use it |
|---|---|---|---|
| ansible.builtin.dnf | RHEL 8 to 10, Rocky, Alma, Fedora, Amazon Linux 2023 | Main module for the RHEL family | Any Red Hat family host |
| ansible.builtin.dnf5 | Fedora 41 and later | Picked automatically by dnf on dnf5 hosts | Rarely called directly |
| ansible.builtin.yum | Same hosts as dnf | Kept as a name only; the yum backend was removed in ansible-core 2.17 | Old playbooks; switch to dnf |
| ansible.builtin.package | Any distro | Generic wrapper, fewer options | Simple installs across mixed fleets |
| ansible.builtin.apt | Debian, Ubuntu | Main module for the Debian family | Ubuntu servers |

If your fleet mixes Ubuntu and RHEL, use `package` for simple names, or use `when: ansible_facts['os_family'] == 'RedHat'` to call dnf with its richer options like `security` and `exclude`.

---

## 8. Yuvan's Patch Night, Done Properly

The next month's window went like this, and the whole run took about 70 minutes for 48 servers.

1. **Dry run on Friday:** `ansible-playbook -i prod.ini patch.yml --check --diff` listed 31 security updates per host and no JDK change. The security lead signed off on that list.
2. **First batch at 11 PM:** `serial: "25%"` patched 12 servers while 36 kept serving claims.
3. **Reboots only where needed:** a kernel errata made `needs-restarting -r` return 1, so those 12 rebooted one batch at a time.
4. **Health gate:** the `uri` task waited for the actuator health endpoint before Ansible moved to the next batch.
5. **Proof for audit:** the registered `results` list went into the change ticket, package by package.
6. **JDK on its own:** the OpenJDK update went to staging first and reached production a week later as a separate change.

> 💡 **What changed**
> 
> Yuvan stopped asking dnf to update everything everywhere. The module now describes a narrow, reviewed change: security errata only, the JDK held back, a quarter of the fleet at a time, and proof of exactly what was installed.

---

## 9. Myths and Beginner Mistakes

#### Myth vs reality

**✅ Pros**

- Reality: the module checks the rpm database first, so reruns report ok and change nothing.
- Reality: state latest is a patch instruction; present is the right default for roles.
- Reality: on ansible-core 2.17 and later, yum in a playbook is handled by the dnf code.
- Reality: security, exclude and check mode make patching reviewable and safe.

**❌ Cons**

- Myth: shell with dnf -y install does the same job as the module.
- Myth: state latest everywhere keeps servers secure with no downside.
- Myth: you must keep using the yum module on RHEL 9.
- Myth: patching with Ansible means updating everything at once.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Looping over packages one by one | One dnf transaction per item, slow runs | Pass a list to name |
| state: latest in every role | Every run becomes an unplanned upgrade | Use present; patch in a separate playbook |
| disable_gpg_check: true to make an error go away | Unsigned or tampered packages can install | Import the key with rpm_key |
| Patching all hosts at once | A bad package takes down the whole service | Use serial and max_fail_percentage |
| Rebooting every server after patching | Needless downtime | Reboot only when needs-restarting -r returns 1 |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Why use the dnf module instead of shell? | Idempotency, accurate changed status, check mode, clear results |
| present versus latest? | present installs if missing; latest upgrades on every run when repos have newer builds |
| How do you apply only security patches? | state latest with name *, security true, update_only true |
| How do you install from a repo that is disabled? | enablerepo for that task only, with update_cache |
| How do you patch 200 servers without an outage? | serial batches, max_fail_percentage, health checks, conditional reboot |

#### A weak answer and a strong one

> I use the dnf module with state latest so all packages stay updated, and then I reboot the servers.

> For roles I use dnf with state present and a list of names, so reruns are no ops. Patching is a separate playbook: name star, state latest, security true and update_only, with exclude for packages that need their own testing. It runs with serial 25 percent and max_fail_percentage 0, checks dnf needs-restarting -r and reboots only when it returns 1, then waits on a health check. I dry run it with check and diff and attach the results to the change ticket.

The second answer separates configuration from patching and shows how the candidate protects production. Interviewers push on exactly that.

---

## 11. Try This Today

This takes about 30 minutes on the AWS free tier.

- **Launch:** an Amazon Linux 2023 instance on a free tier eligible type and note its public IP. Amazon Linux 2023 uses dnf.
- **Inventory:** create `inventory.ini` with a `[lab]` group holding the IP and `ansible_user=ec2-user`.
- **Install:** run the ad hoc command from section 2 with `name=git`, then run it again and compare changed with ok.
- **Dry run:** write a playbook with `name: "*"`, `state: latest` and `security: true`, and run it with `--check --diff` to see what would update.
- **Clean up:** remove git with `state=absent` and terminate the instance.

---

## 12. Key Takeaways

- `ansible.builtin.dnf` manages RPM packages on the RHEL family and hands off to dnf5 where needed.
- Use `state: present` with a list of names for roles; keep `latest` for patching.
- Version specs, `@groups`, module streams, URLs and `enablerepo` cover most real installs.
- Safe patching is `security`, `update_only`, `exclude`, `serial` and a reboot only when needed.
- Never silence GPG errors; import the key with `rpm_key`.
- Next up is **user**, which shows how to create, change and lock Linux accounts and their SSH access with Ansible.
