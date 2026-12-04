# locate

*Linux › 12: Searching*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/locate-searching

`locate` answers filename questions instantly by reading an index. This topic covers when to trust it and when not to.

---

## 1. Instant Because It Cheats

```bash
locate nginx.conf
locate -i README
locate -c '*.conf'      # just count the matches
```

It never touches the disk. A background job called `updatedb` walks the file system on a schedule and records every path in a database.

---

## 2. What It Cannot Do

`locate` matches paths only. It knows nothing about size, ownership, permissions or modification time.

Every question beyond what is this file called needs `find`. That is the whole division between the two tools.

---

## 3. A Real-Life Analogy

Asking the front desk against searching the building.

The desk answers immediately from a list. The list was accurate this morning. For anything that changed since, you have to go and look.

---

## 4. Keeping It Current

![updatedb rebuilding the index that locate reads](../images/locate-searching/1785569134109-788627087.png)

```bash
sudo updatedb              # rebuild now
locate -S                  # when was it last built
```

If you just created a file and `locate` cannot see it, the index is stale rather than broken. One command fixes it.

The reverse also happens. A path that no longer exists still appears, because it was there when the index was built.

---

## 5. Useful Options

```bash
locate -b '\nginx.conf'     # match the basename exactly
locate -e nginx.conf        # only paths that still exist
locate -l 5 conf            # stop after five results
locate -r '\.conf$'         # regular expression
```

`-e` is worth adding by default. It filters out entries for files that have since been deleted, which removes the most confusing failure mode.

---

## 6. Configuring What Gets Indexed

```bash
cat /etc/updatedb.conf
```

That file lists paths and file system types to skip. Network mounts and `/tmp` are usually excluded, which is why `locate` silently misses things there.

If a directory you care about never appears, check this file before assuming something is wrong.

---

## 7. The Practical Habit

```bash
locate -e nginx.conf || sudo find /etc -name nginx.conf
```

Try `locate` first because it costs nothing. Fall back to `find` when it comes up empty or when the answer looks wrong.

---

