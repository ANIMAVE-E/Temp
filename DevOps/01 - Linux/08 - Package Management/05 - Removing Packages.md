# Removing Packages

*Linux › Package Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-removing-packages

Shanaya was a DevOps engineer at an edtech company in Hyderabad that served live classes to about 1.5 lakh students. The team had just moved all 30 web servers from Apache to nginx, and the old Apache packages were still sitting there. The task looked like a five minute job: run `sudo apt remove apache2` and then `sudo apt autoremove -y` on every server with a quick loop.

The loop finished in four minutes. Three days later a database engineer asked why there were no MySQL backups since Monday. The nightly cron script on the backup server called `mysqldump`, and `mysqldump` was gone. Months earlier someone had installed a monitoring package that pulled in `mysql-client-core-8.0` as a dependency. Shanaya's loop removed the monitoring package as part of the cleanup, so autoremove saw the MySQL client as an orphan and removed it too. On top of that, `/etc/apache2` was still present on every server, and a security scan flagged 30 machines for leftover Apache configuration.

Removing software looks like the easy half of package management. It is actually where quiet damage happens. This lesson shows what each removal command really deletes and how to clean a server without losing something you needed.

![Map of this topic. A black header node says Removing Packages and points to six parts in two rows. Top row: remove vs purge, what stays behind, in yellow. dnf and rpm, the RHEL side. Leftover configs, rc state and .rpmsave. Bottom row: autoremove, orphans and surprises, in yellow. Safe removal flow, check, simulate, verify. And interview questions, what they really ask, in grey.](../images/linux-removing-packages/1796021448663-43167575.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Removing a Package Means

> 💡 **In one line**
> 
> Removing a package means asking the package manager to delete the files that package installed and update its database, while deciding separately what happens to its configuration files and to the dependencies that came along with it.

Every package manager keeps a record of which files belong to which package. On Debian and Ubuntu that lives under `/var/lib/dpkg`; on the RHEL family it is the rpm database under `/var/lib/rpm`. Removal walks that list and deletes the files. Anything the package did not install, such as your own data in `/var/lib/mysql` or logs written later, is usually not on that list.

There are three separate questions in every removal. Do the program files go? Do the config files go? Do the dependencies that were installed only for this package go? Different commands answer them differently, and that is where Shanaya got caught.

---

## 2. remove, purge and autoremove on Ubuntu

![Diagram of three removal commands starting from a black node, installed package apache2 on Ubuntu. Left: apt remove deletes binaries and the service unit, leading to a grey node, state rc, config kept for reinstall. Middle, in yellow: apt purge deletes binaries and the /etc config, leading to a black node, clean slate, package fully forgotten. Right: apt autoremove deletes unused automatic dependencies, leading to a yellow node, watch the list, tools you rely on can vanish.](../images/linux-removing-packages/1796021449291-345618501.png)

*Three commands, three different amounts of cleanup.*

| Command | Program files | Config files in /etc | Auto installed dependencies |
|---|---|---|---|
| `apt remove pkg` | Deleted | Kept | Kept, listed as no longer required |
| `apt purge pkg` | Deleted | Deleted | Kept, listed as no longer required |
| `apt autoremove` | Not touched | Kept | Deleted if nothing needs them |
| `apt autoremove --purge` | Not touched | Deleted for removed orphans | Deleted if nothing needs them |

Here is what `apt remove` printed on one of Shanaya's Ubuntu 24.04 servers. Version and size numbers will differ on yours.

```bash
sudo apt remove apache2
```

```plaintext
Reading package lists... Done
Building dependency tree... Done
Reading state information... Done
The following packages were automatically installed and are no longer required:
  apache2-bin apache2-data apache2-utils libapr1t64 libaprutil1-dbd-sqlite3
  libaprutil1-ldap libaprutil1t64 liblua5.4-0 ssl-cert
Use 'sudo apt autoremove' to remove them.
The following packages will be REMOVED:
  apache2
0 upgraded, 0 newly installed, 1 to remove and 0 not upgraded.
After this operation, 465 kB disk space will be freed.
Do you want to continue? [Y/n]
```

Only 465 kB, because `apache2` itself is a small package. The real Apache binary lives in `apache2-bin`, which is now an orphan. That orphan list is exactly what autoremove will delete, so read it every time.

---

## 3. Leftover Configs and the rc State

After a plain remove, dpkg still remembers the package because its config files are on disk. `dpkg -l` shows this as the `rc` state: desired state Remove, current state Config files only.

```bash
dpkg -l apache2 | tail -1
ls /etc/apache2
```

```plaintext
rc  apache2        2.4.58-1ubuntu8.8 amd64        Apache HTTP Server
apache2.conf  conf-available  conf-enabled  envvars  magic  mods-available  mods-enabled  ports.conf  sites-available  sites-enabled
```

Keeping config is deliberate. If you reinstall, your tuned settings come back. But on a server you are retiring from a role, those files are noise for security scanners and confusion for the next engineer. This script purges every package left in the rc state; run it as root after you have reviewed the list.

```bash
#!/usr/bin/env bash
set -euo pipefail
mapfile -t leftovers < <(dpkg -l | awk '/^rc/ {print $2}')
if [ "${#leftovers[@]}" -eq 0 ]; then
  echo "No leftover config packages"
  exit 0
fi
printf 'Purging %s\n' "${leftovers[@]}"
apt-get purge -y "${leftovers[@]}"
```

*`mapfile` reads the package names into an array so names are passed safely to apt-get.*

> **Note**
> 
> Purge removes the package's config files, not your data. Some packages, such as MySQL server, ask during purge whether to delete their data directory too. Read that prompt slowly, and take a backup before purging anything that stores data.

---

## 4. How autoremove Decides What Is an Orphan

apt marks every package as either **manual** (you asked for it) or **automatic** (it came in as a dependency). autoremove deletes automatic packages that no installed package depends on any more. It has no idea that a cron script calls `mysqldump`; scripts are not dependencies.

```bash
apt-cache rdepends --installed mysql-client-core-8.0
sudo apt-mark manual mysql-client-core-8.0
apt-mark showmanual | grep mysql
```

*See which installed packages still need the client, mark it manual so autoremove leaves it alone, then confirm the mark.*

```plaintext
mysql-client-core-8.0
Reverse Depends:
mysql-client-core-8.0 set to manually installed.
mysql-client-core-8.0
```

The empty Reverse Depends list is the warning sign: nothing installed needs this package, so while it is marked automatic it is an autoremove target. After `apt-mark manual`, the last line confirms it now appears in the manual list.

> 💡 **The rule Shanaya now follows**
> 
> If a script, cron job or human uses a tool directly, that tool must be installed on purpose and marked manual. Dependencies are a package manager's private business; your scripts should never rely on them.

---

## 5. Removing on RHEL, Rocky and Amazon Linux

dnf behaves differently by default. `dnf remove` also removes dependencies that were pulled in only for that package, because `clean_requirements_on_remove` is on by default. This output is from a Rocky Linux 9 server; versions will differ.

```bash
sudo dnf remove httpd
```

```plaintext
Dependencies resolved.
================================================================================
 Package                Arch      Version                Repository       Size
================================================================================
Removing:
 httpd                  x86_64    2.4.62-4.el9           @appstream       61 k
Removing unused dependencies:
 apr                    x86_64    1.7.0-12.el9_3         @appstream      289 k
 apr-util               x86_64    1.6.1-23.el9           @appstream      211 k
 apr-util-bdb           x86_64    1.6.1-23.el9           @appstream       15 k
 apr-util-openssl       x86_64    1.6.1-23.el9           @appstream       24 k
 httpd-core             x86_64    2.4.62-4.el9           @appstream      4.6 M
 httpd-filesystem       noarch    2.4.62-4.el9           @appstream      400
 httpd-tools            x86_64    2.4.62-4.el9           @appstream      201 k
 mod_http2              x86_64    2.0.26-4.el9           @appstream      384 k
 mod_lua                x86_64    2.4.62-4.el9           @appstream      144 k
 rocky-logos-httpd      noarch    90.16-1.el9            @appstream       21 k

Transaction Summary
================================================================================
Remove  11 Packages

Freed space: 5.8 M
Is this ok [y/N]:
```

There is no purge on the RHEL family. Unmodified config files are deleted. Config files you changed are kept with a `.rpmsave` suffix, for example `/etc/httpd/conf/httpd.conf.rpmsave`, so your edits are never lost silently.

| Task | Debian and Ubuntu | RHEL family |
|---|---|---|
| Remove a package | `apt remove pkg` | `dnf remove pkg` |
| Remove config too | `apt purge pkg` | Automatic; edited files kept as .rpmsave |
| Remove orphans | `apt autoremove` | `dnf autoremove` |
| Dry run | `apt-get remove -s pkg` | `dnf remove --assumeno pkg` |
| Who needs this package? | `apt-cache rdepends --installed` | `dnf repoquery --installed --whatrequires` |
| Undo the last change | Reinstall by hand | `dnf history undo ID` |

`dnf history` is a real safety net. `sudo dnf history list` shows numbered transactions, and `sudo dnf history undo 14` reinstalls whatever transaction 14 removed, as long as those versions are still available in the repositories.

---

## 6. Guard Rails You Should Know About

- **Essential packages:** if a removal would take out a package marked Essential, apt stops and makes you type `Yes, do as I say!`. Treat that as a hard stop, not a hurdle.
- **Protected packages:** dnf refuses to remove packages listed as protected, such as dnf itself, and protects the running kernel.
- **Low level removal:** `dpkg -r` and `rpm -e` skip dependency resolution. They fail if something depends on the package, and forcing them breaks the system.
- **Open files:** removing a package does not stop a process that is still running from it. Stop the service first, then remove, or the old binary keeps running from deleted files until restart.

---

## 7. A Safe Removal Flow

![Safe removal flow in two rows. Top row from left to right: who depends on it, using rdepends or whatrequires. Simulate with apt-get -s or dnf --assumeno, highlighted in yellow. Mark keepers with apt-mark manual. Bottom row: remove or purge, the real run. Autoremove after reading the list, in yellow. The final black node is verify ports, jobs and disk.](../images/linux-removing-packages/1796021449913-339191916.png)

*Check, simulate, protect, then remove.*

At fleet scale, put the whole flow into a playbook so every server gets the same decisions. This one protects the MySQL client first, then purges Apache and its orphans.

```yaml
- name: Remove Apache after the nginx migration
  hosts: web
  become: true
  tasks:
    - name: Keep the MySQL client for the backup job
      ansible.builtin.command: apt-mark manual mysql-client-core-8.0
      register: mark
      changed_when: "'was already' not in mark.stdout"

    - name: Purge apache2 and its unused dependencies
      ansible.builtin.apt:
        name: apache2
        state: absent
        purge: true
        autoremove: true
```

*`changed_when` reports a change only when apt-mark actually changed the mark. Run it first with `--check --diff` on two servers.*

---

## 8. Myths and Mistakes

**✅ Pros**

- Reality: apt remove keeps config files; only purge deletes them.
- Reality: autoremove only knows about package dependencies, not your scripts.
- Reality: dnf remove already cleans unused dependencies by default.
- Reality: package removal rarely touches the data your app wrote.

**❌ Cons**

- Myth: apt remove leaves the server exactly as it was before install.
- Myth: autoremove is always safe because it only removes unused things.
- Myth: dnf leaves orphans behind just like apt remove.
- Myth: purging a database package always deletes the database.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running autoremove -y without reading the list | A tool your scripts use disappears | Simulate first and mark keepers manual |
| Using remove when retiring a role | Old config lingers and fails security scans | Use purge, then clean rc packages |
| Removing while the service runs | Old code keeps serving from deleted files | Stop and disable the service first |
| Forcing dpkg -r or rpm -e --nodeps | Broken dependencies and half working tools | Use apt or dnf and read what they propose |
| Purging a data package without a backup | Data directory may be deleted on confirm | Back up and read every purge prompt |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| remove vs purge? | Both delete program files; purge also deletes config; rc state after remove |
| What does autoremove remove? | Automatic packages nothing depends on; manual vs auto marks; apt-mark |
| How do you remove safely in production? | Reverse dependencies, dry run, mark keepers, stop service, verify |
| How is dnf different? | Removes unused dependencies by default, .rpmsave for edited configs, history undo |
| Disk not freed after removal? | A running process still holds deleted files open; restart it |

#### A weak answer and a strong one

> I use apt remove to uninstall a package and apt autoremove to clean up whatever is left.

> apt remove deletes the program files but keeps /etc config, leaving the package in rc state; purge deletes the config too. autoremove deletes automatic dependencies that nothing needs, so I always read its list and mark tools my scripts use as manual. On RHEL, dnf remove cleans unused dependencies itself and saves edited configs as .rpmsave. I once lost nightly backups because autoremove took mysql-client-core, so now I simulate first.

The strong answer separates files, config and dependencies, covers both distro families and ends with a lesson learned the hard way.

---

## 10. Shanaya's Cleanup, Done Properly

Shanaya restored the backups first, then redid the cleanup on all 30 servers with a plan.

1. **Restore:** `sudo apt install mysql-client-core-8.0` on the backup server, which marks it manual, and a manual backup run to confirm it worked.
2. **Audit:** listed every tool called by cron jobs and scripts and checked each with `apt-mark showmanual`.
3. **Simulate:** `apt-get purge -s apache2` and `apt-get autoremove -s` on two servers and read every line.
4. **Roll out:** ran the playbook above in batches of five servers.
5. **Verify:** `ss -tlnp` showed only nginx on port 80, `/etc/apache2` was gone, and the security scan came back clean.

Each server freed a few MB of disk, the scan stopped flagging 30 machines, and backups never broke again from a cleanup.

#### Try This Today

On a free tier Ubuntu instance, WSL or a Multipass VM, in about 20 minutes:

- Install apache2, then run `sudo apt remove apache2` and note the orphan list it prints.
- Check `dpkg -l apache2` for the rc state and `ls /etc/apache2` for leftover config.
- Run `apt-get autoremove -s` to see what would go, then `sudo apt purge apache2` and `sudo apt autoremove --purge`.
- Mark any package manual with `sudo apt-mark manual` and confirm with `apt-mark showmanual`.

---

## 11. Key Takeaways

- apt remove deletes program files but keeps config; purge deletes config too.
- autoremove deletes automatic dependencies nothing needs, and it does not know about your scripts.
- Mark every tool you use directly as manual with apt-mark manual.
- dnf remove cleans unused dependencies by default and keeps edited configs as .rpmsave; dnf history undo can reverse a removal.
- Check reverse dependencies, simulate, stop the service, then remove and verify.
- Next up is **Updating Packages**, which covers update versus upgrade, security patches, holding versions and rolling updates across a fleet without downtime.
