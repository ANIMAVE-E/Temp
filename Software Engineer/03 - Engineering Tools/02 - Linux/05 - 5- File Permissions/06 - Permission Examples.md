# Permission Examples

*Linux › 5: File Permissions*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/permission-examples

The previous topics covered the mechanism. This one is the short list of numbers you will actually type, and what each is for.

---

## 1. The Four That Cover Almost Everything

![The common permission numbers and where each belongs](../images/permission-examples/1785567216065-257148445.png)

| Number | Means | Use for |
|---|---|---|
| 755 | Owner all everyone else read and execute | Scripts programs directories |
| 644 | Owner read and write everyone else read | Config files documents web pages |
| 600 | Owner read and write nobody else anything | SSH keys passwords private data |
| 700 | Owner everything nobody else anything | Private directories |

Ninety percent of real work is one of these four.

---

## 2. 755 for Anything Runnable

```bash
chmod 755 deploy.sh
```

The owner can edit and run it. Everyone else can run it but not change it. That last part is the point. A script others can modify is a script others can make do anything.

Directories want 755 for the same shape of reason. People need `x` to enter and `r` to list, and they should not be able to create files in a directory that is not theirs.

---

## 3. 644 for Ordinary Files

```bash
chmod 644 index.html
```

Readable by everyone and writable only by the owner. This is the correct setting for web content, configuration and documents.

Note what is missing. No execute. A HTML file or a config file has no business being runnable and giving it `x` gains nothing.

---

## 4. 600 for Secrets

```bash
chmod 600 ~/.ssh/id_rsa
chmod 700 ~/.ssh
```

SSH refuses to use a private key that other users can read. It will simply not connect and the error is explicit about permissions.

That strictness is correct. A private key readable by others is not private, and the tool would rather fail than pretend otherwise.

---

## 5. What Not to Do

`chmod 777` gives everyone full control including the ability to replace the file. It is the answer in a lot of forum posts and it is almost never the right one.

`chmod 666` is not much better. Any user can rewrite the contents. For a config file that a service reads, that means any user can change how that service behaves.

If a permission error pushed you toward 777, check the owner first. The real problem is usually that the file belongs to the wrong user.

---

## 6. Fixing a Whole Project

```bash
find . -type d -exec chmod 755 {} +
find . -type f -exec chmod 644 {} +
chmod 755 scripts/*.sh
```

Directories to 755, files to 644, then put `x` back on the handful of things that genuinely need to run. This is the repair to reach for after unpacking an archive or restoring a backup that arrived with strange modes.

---

## 7. Reading Before Changing

```bash
ls -l file.txt          # see the current permissions
stat -c '%a %n' file.txt # the same thing as a number
```

Check what is set before you change it. Half of permission problems turn out to be an ownership problem, and `chmod` will not fix those no matter which number you use.

---

