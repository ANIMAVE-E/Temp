# rmdir

*Linux › 3: File Management*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/rmdir

`rmdir` removes directories. It only works on empty ones, and that limitation is the reason to use it.

---

## 1. Empty Only

![rmdir refusing a non-empty directory while rm -r removes everything](../images/rmdir/1785566878610-462974562.png)

```bash
rmdir olddir              # works if it is empty
rmdir: failed to remove 'olddir': Directory not empty
```

That refusal is not an inconvenience. It is a safety net. `rmdir` cannot destroy anything you did not know was there.

---

## 2. Why Not Just Use rm -r

`rm -r` removes the directory and everything inside without looking.

If you believe a directory is empty and you are right then both commands do the same thing. If you are wrong then `rmdir` tells you and `rm -r` silently deletes files you forgot about.

Use the tool that fails when your assumption is wrong.

---

## 3. A Real-Life Analogy

Two ways to get rid of a cupboard.

One person checks it is empty and then removes it. The other takes it away with whatever is inside. Both clear the space. Only one tells you when you were about to lose something.

---

## 4. Removing a Chain

```bash
rmdir -p a/b/c    # removes c, then b, then a if each becomes empty
```

This is the mirror image of `mkdir -p`. It works upward and stops at the first directory that still has something in it.

---

## 5. The Hidden File Problem

A directory can look empty and refuse to be removed.

```bash
ls olddir       # shows nothing
ls -a olddir    # shows .DS_Store or .gitkeep
```

Files beginning with a dot are hidden from a plain `ls`. Always check with `-a` before assuming `rmdir` is being difficult for no reason.

---

## 6. In Scripts

```bash
rmdir tmpwork 2>/dev/null || true
```

A cleanup script often wants to remove a working directory if it is empty and carry on if it is not. Sending the error to `/dev/null` and adding `|| true` keeps the script from stopping on a failure that does not matter.

---

