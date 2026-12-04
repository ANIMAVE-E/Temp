# whoami

*Linux › 6: Users and Groups*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/whoami

`whoami` prints your username. It is the smallest command in this module and it answers a question that comes up constantly.

---

## 1. One Line of Output

```bash
whoami
asha
```

That is all it does. It is equivalent to `id -un` and easier to remember.

---

## 2. Why You Need It

![whoami reporting your account and sudo whoami reporting root](../images/whoami/1785567364966-596965138.png)

```bash
whoami        # asha
sudo whoami   # root
```

The second line is the useful demonstration. `sudo` runs the command as root, so the command itself reports root.

This is how you confirm that a script is running with the privileges you thought it had.

---

## 3. A Real-Life Analogy

Glancing at your own badge in an unfamiliar building.

You know who you are. What you want to confirm is which badge you are currently wearing, because that is what the doors respond to.

---

## 4. After Switching User

```bash
whoami          # asha
su - ravi
whoami          # ravi
exit
whoami          # asha again
```

After a few `su` and `sudo` commands it is genuinely easy to lose track. One word tells you where you stand.

---

## 5. In Scripts

```bash
if [ "$(whoami)" != "root" ]; then
    echo "This script needs root"
    exit 1
fi
```

Readable and fine for a small script. For anything serious prefer the numeric check, because uid 0 is always root while the name can in principle differ.

```bash
[ "$(id -u)" -eq 0 ] || { echo "Run as root"; exit 1; }
```

---

## 6. whoami and logname

```bash
sudo whoami     # root, the effective user
logname         # asha, who originally logged in
```

`logname` reports the account that started the login session regardless of how many times you have switched since.

A script running under `sudo` can use it to find out which real person invoked it, which is exactly what you want when writing to a log.

---

