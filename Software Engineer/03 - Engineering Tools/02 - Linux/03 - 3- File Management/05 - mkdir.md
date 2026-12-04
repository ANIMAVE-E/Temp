# mkdir

*Linux › 3: File Management*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/mkdir

`mkdir` creates directories. It is a small command with one flag that you will use constantly.

---

## 1. The Basic Form

```bash
mkdir project
mkdir docs images    # several at once
```

It creates the directory in your current location unless you give it a path.

---

## 2. The Flag That Matters

![mkdir failing on a missing parent while mkdir -p creates the whole chain](../images/mkdir/1785566878610-85779302.png)

```bash
mkdir project/src/utils      # fails unless project/src already exists
mkdir -p project/src/utils   # creates all three levels
```

`-p` means make parents. It builds every missing directory along the path.

It has a second useful behaviour. It does not complain if the directory already exists, which makes it safe to run in a script that might run twice.

```bash
mkdir -p /var/log/myapp    # safe whether or not it is already there
```

---

## 3. A Real-Life Analogy

Filing a document three folders deep.

Without `-p` you must create each folder yourself before you can put anything in the last one. With `-p` you state the full path and every missing folder along the way gets made for you.

---

## 4. Creating a Structure in One Line

```bash
mkdir -p project/{src,tests,docs}
mkdir -p project/src/{models,views}
```

The braces are shell expansion again. The first line makes three sibling folders inside `project`.

---

## 5. Setting Permissions as You Create

```bash
mkdir -m 700 private     # only you can enter it
```

Without `-m` the permissions come from your `umask`, which gets its own topic later. For anything sensitive it is better to set the mode at creation than to create it open and fix it a moment later.

---

## 6. When It Fails

Two errors and both are quick to read.

`File exists` means something with that name is already there. `Permission denied` means you cannot write to the parent directory, which is what happens when you try to create something under `/etc` or `/var` without `sudo`.

---

