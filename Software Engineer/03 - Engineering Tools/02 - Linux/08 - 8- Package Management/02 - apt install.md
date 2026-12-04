# apt install

*Linux › 8: Package Management*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/apt-install

`apt install` is how software gets onto a Debian or Ubuntu system. It does considerably more than copy files.

---

## 1. Dependencies Are the Point

![apt reading a package's dependencies and fetching all of them](../images/apt-install/1785567924332-753268659.png)

```bash
sudo apt install nginx
```

A program is never alone. It needs libraries, and those libraries need other libraries. `apt` reads the whole chain, works out what is missing and installs all of it.

That is the entire reason package managers exist. Doing this by hand is where the phrase dependency hell comes from.

---

## 2. A Real-Life Analogy

Ordering a bookshelf that arrives with its screws.

Nobody expects you to source the fixings separately and work out which size. The order includes everything the thing needs to actually stand up.

---

## 3. Useful Forms

```bash
sudo apt install -y nginx              # do not ask for confirmation
sudo apt install nginx curl git       # several at once
sudo apt install nginx=1.18.0-0ubuntu1  # a specific version
sudo apt install ./package.deb        # a local file, with dependencies resolved
```

`-y` is for scripts. Typing it by hand skips the summary of what is about to change, which is worth reading.

---

## 4. Finding the Right Name

```bash
apt search postgres          # search descriptions
apt show nginx               # what a package actually is
apt list --installed | grep nginx
```

Package names rarely match the marketing name. Node.js is `nodejs`. The Postgres server is `postgresql` and the client tools are a separate package.

---

## 5. Where Things Land

| Location | What goes there |
|---|---|
| /usr/bin | The programs |
| /etc | Configuration |
| /var/lib | Data the service keeps |
| /usr/share/doc | Documentation |

```bash
dpkg -L nginx    # every file this package installed
```

That last command is genuinely useful. When you install something and cannot find its config, ask the package where it put things.

---

## 6. Services Start Automatically

On Debian and Ubuntu, installing a service usually starts it and enables it at boot.

```bash
sudo apt install nginx
systemctl status nginx    # already running
```

This surprises people coming from Red Hat, where installation and starting are separate steps. It also means installing a database on a public server exposes it immediately, so check before you install.

---

## 7. Cleaning Up

```bash
sudo apt autoremove     # packages installed as dependencies and no longer needed
sudo apt clean          # delete downloaded .deb files
```

`autoremove` is worth running occasionally. Old kernels in particular accumulate and fill `/boot`, which then breaks the next upgrade.

---

