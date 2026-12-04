# File Permissions in Scripts

*Bash › 10: File Handling*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/file-permissions-in-scripts

A script that creates files decides who can read them. Getting that wrong is how credentials end up world readable.

---

## 1. umask Decides the Default

![umask setting the default mode unless the script is explicit](../images/file-permissions-in-scripts/1785574094212-211435158.png)

```bash
umask                       # usually 0022
touch newfile && ls -l newfile     # 644
mkdir newdir && ls -ld newdir     # 755
```

Files are created from a base of 666 and directories from 777, with the umask bits removed. That is where 644 and 755 come from.

---

## 2. Being Explicit

```bash
touch secrets.env
chmod 600 secrets.env

# or set the umask for the whole script
umask 077
touch secrets.env        # created as 600
```

Setting `umask 077` at the top of a script that handles sensitive data means every file it creates is private by default.

---

## 3. There Is a Window

```bash
touch secrets.env          # created 644, readable by everyone
chmod 600 secrets.env      # fixed a moment later
```

Between those two lines the file is readable. On a shared machine that window is enough.

```bash
(umask 077; touch secrets.env)
install -m 600 /dev/null secrets.env
```

Both of these create the file with the right mode from the start, closing the window entirely.

---

## 4. A Real-Life Analogy

Putting a document in an envelope before leaving the room.

Sealing it afterwards works if nobody walked past. Doing it in one movement removes the question.

---

## 5. Making a Script Executable

```bash
chmod +x deploy.sh
chmod 755 deploy.sh          # owner writes, everyone runs
chmod 700 deploy.sh          # only the owner
```

A script others can modify is a script others can make do anything. 755 lets people run it without letting them change it.

---

## 6. Checking Before Reading

```bash
[[ -r "$config" ]] || { echo "cannot read $config" >&2; exit 1; }

perms=$(stat -c '%a' "$keyfile")
[[ "$perms" == "600" ]] || { echo "$keyfile has permissions $perms, expected 600" >&2; exit 1; }
```

That second check is what SSH does with private keys. Refusing to use an over-permissive key file is correct behaviour and worth copying.

---

## 7. Ownership

```bash
sudo chown appuser:appgroup /var/lib/myapp
sudo chmod 750 /var/lib/myapp
```

A script running as root that creates files leaves them owned by root. The service that has to read them later runs as a different user and cannot.

This is the single most common cause of a service failing on a file that clearly exists.

---

