# The Home Directory

*Linux › 2: Linux File System*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/the-home-directory

Everything else in the tree belongs to the system. Your home directory is the part that belongs to you.

It is where you can create and delete freely without `sudo` and without risking anything important.

---

## 1. One Folder Per User

`/home` holds a folder for every user on the machine. Log in as asha and your home is `/home/asha`.

![The home directory holding one folder per user](../images/the-home-directory/1785520099429-26611432.png)

The shell gives you a shortcut for it. The tilde character `~` means your own home no matter where you are standing.

```bash
cd ~          # go home
cd            # same thing with no argument
echo $HOME    # the full path
```

---

## 2. A Real-Life Analogy

A shared office building gives each employee a locker.

You keep your own things in yours. You can rearrange it however you like. You cannot open anyone else's and nobody opens yours. Reception and the corridors belong to the building.

Your home directory is the locker. The rest of the tree is the building.

---

## 3. It Is Actually Private

This is not just convention. The permissions enforce it.

![One user allowed into their own home and refused entry to another's](../images/the-home-directory/1785520099429-947308766.png)

Try to open another user's home and you get `Permission denied`. Only root can walk in anywhere.

---

## 4. The Hidden Files

Run `ls` in your home and you see a handful of folders. Run `ls -a` and suddenly there are dozens more.

Any file whose name starts with a dot is hidden by default. This is where your settings live.

| File | What it holds |
|---|---|
| .bashrc | Shell settings applied every time you open a terminal |
| .ssh/ | Your SSH keys and known hosts |
| .config/ | Per-application configuration |
| .gitconfig | Your name and email for Git commits |

They are hidden so a normal listing stays readable. There is nothing secret about them.

---

## 5. Why Backups Get Easy

Because personal data lives in one place, backing up a user is copying one folder.

It also means you can reinstall the whole operating system and keep your files. Many people put `/home` on its own partition for exactly this. Wipe the system and leave home alone.

---

## 6. root Has a Different Home

The root user's home is `/root` and not `/home/root`.

There is a practical reason. `/home` is often on a separate disk that gets mounted during boot. If something goes wrong before that mount happens, root still needs a home that exists. Keeping it on the main disk guarantees that.

---

