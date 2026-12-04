# apt update

*Linux › 8: Package Management*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/apt-update

On Windows you download an installer from a website. On Linux you ask a package manager, and it fetches software from a repository the distribution maintains.

`apt update` is how that catalogue stays current.

---

## 1. It Only Refreshes the List

![apt update refreshing the local catalogue of available packages](../images/apt-update/1785567924332-252400864.png)

```bash
sudo apt update
```

This command installs nothing and upgrades nothing. It contacts the repositories, downloads their package lists and updates the local catalogue.

After it runs, `apt` knows what versions exist. Before it runs, it is working from whatever it last heard, which may be weeks old.

---

## 2. Update Against Upgrade

![apt update refreshing the catalogue and apt upgrade installing new versions](../images/apt-update/1785567924332-998250571.png)

```bash
sudo apt update      # learn what is available
sudo apt upgrade     # actually install it
```

These two names are close enough that people run the wrong one and wonder why nothing changed. `update` is knowledge. `upgrade` is action.

You almost always run them together, and `update` must come first.

---

## 3. A Real-Life Analogy

A restaurant menu.

`update` is being handed today's menu. `upgrade` is placing the order. Reading the menu changes nothing about what is on your table.

---

## 4. Why It Is Needed First

```bash
sudo apt install some-package
E: Unable to locate package some-package
```

This error usually does not mean the package is missing. It means your catalogue is stale and does not list it.

On a freshly installed system or a new container, `apt update` is always the first command. The image ships with an empty or outdated list.

---

## 5. Where the Lists Come From

```bash
cat /etc/apt/sources.list
ls /etc/apt/sources.list.d/
```

These files name the repositories. Each line is a server, a distribution version and a set of components.

Adding third party software usually means adding a file here plus its signing key. Everything `apt` installs is verified against those keys, which is what stops a compromised mirror from serving you altered packages.

---

## 6. Reading the Output

```bash
sudo apt update
Hit:1 http://archive.ubuntu.com/ubuntu jammy InRelease
Get:2 http://security.ubuntu.com/ubuntu jammy-security InRelease
12 packages can be upgraded. Run 'apt list --upgradable' to see them.
```

`Hit` means nothing changed there. `Get` means it downloaded a newer list. The last line is the useful one.

```bash
apt list --upgradable    # exactly what would change
```

---

## 7. Do It Before Anything Else

Make it a reflex. Before installing, before upgrading, and always as the first line of a Dockerfile that installs anything.

```bash
sudo apt update && sudo apt install -y nginx
```

The `&&` matters. It only installs if the update actually succeeded, so a network failure does not leave you installing from a stale list.

---

