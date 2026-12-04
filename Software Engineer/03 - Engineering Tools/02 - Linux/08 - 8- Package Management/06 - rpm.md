# rpm

*Linux › 8: Package Management*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/rpm

`rpm` is the low level tool underneath `yum` and `dnf`. It handles one package file and does not fetch anything.

---

## 1. One File at a Time

![rpm failing on missing dependencies while dnf resolves them](../images/rpm/1785567924333-591161066.png)

```bash
sudo rpm -ivh package.rpm     # install
sudo rpm -Uvh package.rpm     # upgrade
sudo rpm -e packagename       # erase
```

`rpm` installs exactly the file you handed it. If that package needs three libraries you do not have, it stops and tells you their names.

It will not go and get them. That is the whole difference between `rpm` and `dnf`.

---

## 2. A Real-Life Analogy

A screwdriver against a fitted kitchen service.

The screwdriver does exactly one thing very reliably. The service turns up with the units, the fixings and someone who knows what else is needed. Both have their place and you would not build a kitchen with only a screwdriver.

---

## 3. Where It Is Genuinely Better

`rpm` is the query tool. When you want to ask questions about what is installed, it answers faster and more precisely.

```bash
rpm -qa                    # every installed package
rpm -q nginx               # is this one installed
rpm -qi nginx              # detailed information
rpm -ql nginx              # every file it installed
rpm -qf /etc/nginx/nginx.conf   # which package owns this file
```

That last one is excellent. You find a mystery config file and want to know what put it there.

---

## 4. Verifying an Installation

```bash
rpm -V nginx
```

This compares every installed file against what the package said it should be. Output means something changed.

| Letter | Means |
|---|---|
| S | Size differs |
| M | Permissions differ |
| 5 | Contents differ |
| T | Timestamp differs |

It is a quick integrity check. A binary in `/usr/bin` reporting `5` is worth investigating properly.

---

## 5. Checking a File Before Installing

```bash
rpm -qip package.rpm      # information about the file
rpm -qlp package.rpm      # what it would install
rpm --checksig package.rpm  # verify the signature
```

The `p` means the query applies to a package file rather than to something installed. Reading what a downloaded package contains before installing it is a sensible habit.

---

## 6. When to Reach for It

Use `dnf` to install things. Use `rpm` to ask questions.

The one case for installing with `rpm` is a single vendor package on a machine with no internet access, where you have already gathered every dependency yourself.

```bash
sudo dnf install ./package.rpm    # better, resolves dependencies from repos
```

Even then, `dnf` accepts a local file and handles the dependencies. That is almost always the better command.

---

