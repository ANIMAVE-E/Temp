# chmod

*Linux › 5: File Permissions*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/chmod

`chmod` changes permissions. It accepts two completely different notations and both are worth knowing, because you will meet both in the wild.

---

## 1. Two Ways to Say the Same Thing

![chmod accepting symbolic or numeric permissions](../images/chmod/1785567216065-910610333.png)

```bash
chmod u+x script.sh     # symbolic
chmod 755 script.sh     # numeric
```

Symbolic adjusts what is already there. Numeric replaces everything at once.

---

## 2. Symbolic Notation

| Part | Options |
|---|---|
| Who | u for user g for group o for others a for all |
| What | + to add - to remove = to set exactly |
| Which | r w x |

```bash
chmod u+x script.sh      # let the owner run it
chmod go-w notes.txt     # stop group and others writing
chmod a+r public.txt     # everyone can read
chmod u=rw,go=r file.txt # set each audience exactly
```

Use symbolic when you want one specific change and do not want to think about the rest.

---

## 3. Numeric Notation

![Read write and execute as the numbers four two and one](../images/chmod/1785567216065-931588088.png)

Each permission has a value. Add them for each audience and you get one digit.

| Digit | Means |
|---|---|
| 7 | rwx |
| 6 | rw- |
| 5 | r-x |
| 4 | r-- |
| 0 | none |

```bash
chmod 755 script.sh    # owner rwx, group r-x, others r-x
chmod 644 notes.txt    # owner rw-, group r--, others r--
chmod 600 id_rsa       # owner rw-, nobody else anything
```

Three digits in order. Owner, group, others. Once you know that 7 is everything and 4 is read only, the common ones stop needing any thought.

---

## 4. A Real-Life Analogy

Two ways to give instructions about a door.

Symbolic is saying give the cleaner a key. Numeric is saying here is the full list of who holds keys, replace the current list with this one. Both work and only one of them can accidentally take away a key you forgot about.

---

## 5. Recursive Changes

```bash
chmod -R 755 website/
```

`-R` applies the change to everything inside. It is also where people cause real damage, because files and directories want different permissions.

Directories need `x` to be usable. Ordinary files usually should not have it. Setting 755 on everything makes every text file executable, which is untidy at best and a security problem at worst.

```bash
find website/ -type d -exec chmod 755 {} +    # directories
find website/ -type f -exec chmod 644 {} +    # files
```

That pair is the correct way to fix a whole tree.

---

## 6. Never Use 777

`chmod 777` grants everyone full control. It appears in a lot of bad advice because it makes permission errors go away.

It makes them go away by removing the protection entirely. Any user on the machine can now edit or replace that file, and if it is a script that something runs automatically then you have handed over the ability to run code.

When 777 fixes your problem, the real fix is almost always correct ownership plus 755 or 644.

---

## 7. You Must Own It

Only the owner of a file and root can change its permissions. Being able to write to a file is not enough.

```bash
chmod: changing permissions of 'file.txt': Operation not permitted
```

That message means the file belongs to someone else. You need `sudo` or you need ownership, which is the next topic.

---

