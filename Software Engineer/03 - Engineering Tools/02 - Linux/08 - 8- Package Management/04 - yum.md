# yum

*Linux › 8: Package Management*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/yum

`yum` is the package manager on older Red Hat systems. If you work with CentOS 7 or an older enterprise server, this is what you will find.

---

## 1. The Red Hat Side

![The two package manager families and their file formats](../images/yum/1785567924333-346613975.png)

Debian systems use `apt` and `.deb` files. Red Hat systems use `yum` or `dnf` and `.rpm` files.

The concepts are identical. Repositories, dependency resolution, signed packages. Only the command names differ.

---

## 2. The Commands

| Task | apt | yum |
|---|---|---|
| Refresh lists | apt update | Automatic on each run |
| Install | apt install nginx | yum install nginx |
| Remove | apt remove nginx | yum remove nginx |
| Upgrade everything | apt upgrade | yum update |
| Search | apt search nginx | yum search nginx |
| Package details | apt show nginx | yum info nginx |

Note the trap in that table. `apt update` refreshes lists while `yum update` upgrades every package on the machine. Same word and very different outcomes.

> **The word that catches everyone**
> 
> On Debian update means refresh the catalogue. On Red Hat update means install upgrades. Running yum update expecting apt update behaviour upgrades the whole system.

---

## 3. No Separate Refresh Step

`yum` checks its repositories automatically as part of each command and caches the result.

```bash
sudo yum clean all      # force it to forget the cache
sudo yum makecache      # rebuild it now
```

You rarely need these. They come up when a repository was just fixed and `yum` is still serving you the broken cached list.

---

## 4. A Real-Life Analogy

Two supermarkets with the same products and different aisle layouts.

You know what you want to buy. Finding it takes a minute longer in the unfamiliar one. Nothing about shopping changed.

---

## 5. Repositories

```bash
yum repolist                    # which repositories are enabled
ls /etc/yum.repos.d/            # their configuration files
sudo yum install epel-release   # add the common extra repository
```

The base Red Hat repositories are conservative. EPEL is the community collection that carries the packages people actually need and it is usually the first thing added to a fresh install.

---

## 6. It Has Been Replaced

![yum superseded by dnf on modern Red Hat systems](../images/yum/1785567924332-47609824.png)

On Fedora, RHEL 8 and later, and Rocky, `yum` is a link to `dnf`. Typing either one runs the same tool.

You will still see `yum` everywhere in documentation and in muscle memory. It keeps working, and knowing it is really `dnf` explains why the output looks different from what old guides show.

---

