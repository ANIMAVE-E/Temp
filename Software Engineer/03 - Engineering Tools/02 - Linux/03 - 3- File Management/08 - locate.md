# locate

*Linux › 3: File Management*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/locate

`locate` answers the same question as `find` and answers it in a fraction of a second. The trade it makes is worth understanding.

---

## 1. It Reads an Index

![locate reading a prebuilt index instead of walking the disk](../images/locate/1785566879310-306050490.png)

```bash
locate sshd_config
locate -i README        # case insensitive
locate -n 10 .conf      # only the first ten results
```

`find` walks the disk every time you ask. `locate` never touches the disk. It searches a database that was built earlier.

---

## 2. A Real-Life Analogy

A library catalogue against walking the shelves.

The catalogue answers instantly because someone recorded everything last night. Walking the shelves is slow and always current. A book that arrived this morning is on the shelf and not in the catalogue.

---

## 3. The Cost of Speed

![A newly created file missing from the index until it is rebuilt](../images/locate/1785566879310-400826574.png)

The index is rebuilt on a schedule, usually once a day. Anything created since then is invisible to `locate`, and anything deleted since then still shows up.

```bash
sudo updatedb    # rebuild the index now
```

If `locate` gives you a path that does not exist, that is why. The file was deleted after the last index run.

---

## 4. When to Use Which

| Situation | Use |
|---|---|
| Where is this program's config | locate |
| Find files I created in the last hour | find |
| Search by size age or owner | find |
| Quick guess at a filename | locate |
| Do something to each result | find |

A good habit is to reach for `locate` first because it is instant, and fall back to `find` when the answer looks wrong or you need more than names.

---

## 5. It May Not Be Installed

```bash
sudo apt install plocate    # Debian and Ubuntu
sudo dnf install mlocate    # Fedora and Red Hat
```

Many minimal server images and containers leave it out. That is worth knowing before you rely on it in a script.

---

## 6. It Respects Permissions

The index records everything on the system including files you cannot read.

`locate` filters the results so you only see paths you would be allowed to see anyway. Running it as root shows more than running it as yourself.

---

