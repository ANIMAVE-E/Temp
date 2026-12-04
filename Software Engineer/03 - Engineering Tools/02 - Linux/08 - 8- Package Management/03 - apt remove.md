# apt remove

*Linux › 8: Package Management*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/apt-remove

Removing software has a choice in it. Do you want the configuration gone too, or might you reinstall later and want your settings back?

---

## 1. Remove or Purge

![apt remove keeping configuration while apt purge deletes it](../images/apt-remove/1785567924332-911371688.png)

```bash
sudo apt remove nginx    # program gone, /etc/nginx stays
sudo apt purge nginx     # program and configuration both gone
```

`remove` is reversible in the sense that matters. Reinstall and your carefully tuned config is exactly as you left it.

`purge` gives you a clean slate. Use it when the config is the thing you want to be rid of.

---

## 2. A Real-Life Analogy

Moving out of a flat.

Taking your furniture is `remove`. The shelves you fitted stay on the wall, so moving back in later is easy. `purge` is stripping it back to bare walls.

---

## 3. Read Before You Confirm

```bash
sudo apt remove python3
The following packages will be REMOVED:
  python3 python3-apt ubuntu-desktop ...
0 upgraded, 0 newly installed, 143 to remove.
```

This is the moment to stop and read. Removing something that other packages depend on takes all of them with it.

Removing `python3` from Ubuntu removes a large part of the system, because system tools are written in it. The summary tells you before it happens and people press `y` without looking.

> **The number to check**
> 
> Look at how many packages will be removed. Removing one thing should remove roughly one thing. A count in the dozens means you are about to take out something structural.

---

## 4. Orphaned Dependencies

Removing a package does not remove what was installed alongside it.

```bash
sudo apt remove nginx
sudo apt autoremove      # now clean up what nginx needed
```

Without the second command, libraries installed only for `nginx` sit there forever. `autoremove` is what actually reclaims the space.

---

## 5. Finding Leftover Config

```bash
dpkg -l | grep '^rc'
```

Packages in state `rc` have been removed but their configuration is still present. That is exactly what `remove` leaves behind.

```bash
dpkg -l | grep '^rc' | awk '{print $2}' | xargs sudo apt purge -y
```

That clears all of them at once, which is a reasonable thing to run on a machine that has been through a lot of changes.

---

## 6. Stop the Service First

Removing a package usually stops its service. Usually is doing some work in that sentence.

```bash
sudo systemctl stop nginx
sudo systemctl disable nginx
sudo apt purge nginx
```

Being explicit costs two commands and avoids a running process holding files that were just deleted, which produces confusing behaviour until the next reboot.

---

