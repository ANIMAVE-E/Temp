# /home

*Linux › 2: Linux File System*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/home

An earlier topic covered your own home directory. This one is about the folder that contains all of them and why it is treated differently from everything else in the tree.

---

## 1. The Container

`/home` is a plain directory whose job is to hold one folder per user. Nothing more.

```bash
ls -l /home    # one entry per user, each owned by that user
```

Notice the ownership column. Each folder belongs to its user, which is what makes the separation real rather than polite.

---

## 2. Why It Is Often a Separate Partition

On servers and on machines set up carefully, `/home` is put on its own partition or disk.

![A reinstall wiping the system partition while a separate /home survives](../images/home/1785520297359-257170686.png)

The payoff is that the system and the people using it become independent. You can reinstall the operating system, format the system partition and leave `/home` untouched. Every user logs back in and finds their files exactly as they left them.

---

## 3. A Real-Life Analogy

A block of flats has a shared structure and private apartments.

The landlord can rewire the corridors and replace the lift. Nobody's furniture moves. The building was renovated and the homes were not.

Reinstalling Linux with a separate `/home` is exactly that renovation.

---

## 4. It Fills Up Quietly

User data grows without anyone deciding to grow it. Downloads, caches, virtual machine images, container layers.

```bash
du -sh /home/*        # size of each user's home
df -h /home           # how much space is left
```

On a shared machine this matters. One user filling the disk affects everyone who shares it.

---

## 5. Quotas

Linux can cap how much space each user is allowed. This is called a disk quota.

It is common on university and company systems where dozens of people share one machine. It turns a shared problem into an individual one, which is the correct place for it.

---

## 6. What Does Not Belong Here

Shared data used by a service should not live inside somebody's home.

If a web application stores uploads in `/home/asha/uploads`, then the day asha leaves and the account is removed, the application breaks. Service data belongs in `/var` or `/srv` where it is nobody's personal property.

---

