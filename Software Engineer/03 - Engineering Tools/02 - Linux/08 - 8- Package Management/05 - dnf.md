# dnf

*Linux › 8: Package Management*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/dnf

`dnf` is the current package manager on Fedora and Red Hat. It replaced `yum` and kept the commands identical on purpose.

---

## 1. Same Commands Better Engine

```bash
sudo dnf install nginx
sudo dnf remove nginx
sudo dnf update
sudo dnf search postgres
dnf info nginx
```

If you know `yum` you already know `dnf`. The rewrite was about what happens underneath.

---

## 2. What Actually Improved

- A proper dependency solver, so it fails clearly instead of proposing something broken.
- Much faster metadata handling.
- Clean removal of dependencies that are no longer needed.
- A usable Python API, so other tools can drive it.

The dependency solver is the real change. `yum` could get stuck in situations where a correct answer existed and it could not find it.

---

## 3. A Real-Life Analogy

Replacing a satnav while keeping the same buttons.

You press the same things and say the same destinations. It just stops routing you through the town centre at rush hour.

---

## 4. History and Undo

![dnf history letting a single transaction be undone](../images/dnf/1785568290007-510455180.png)

```bash
dnf history                # every transaction, numbered
dnf history info 42        # what transaction 42 did
sudo dnf history undo 42   # reverse it
```

This is the feature worth knowing about. An upgrade broke something and you can roll back exactly that transaction.

`apt` has no equivalent. Undoing there means working out what changed and reinstalling the old versions by hand.

---

## 5. Groups

```bash
dnf group list
sudo dnf group install "Development Tools"
```

A group is a named bundle of packages. Installing the development tools group gets you the compiler, make, and the usual build dependencies in one command instead of fifteen.

---

## 6. Modules

```bash
dnf module list nodejs
sudo dnf module enable nodejs:18
sudo dnf install nodejs
```

Modules let one distribution release offer several major versions of the same software. You pick Node 18 or Node 20 and the system tracks updates within that stream.

It solves a real problem. Without it, a conservative distribution is stuck on whatever version it shipped with for its entire life.

---

## 7. Checking Before Committing

```bash
dnf check-update            # what would be upgraded
sudo dnf update --security  # only security fixes
sudo dnf install --downloadonly nginx
```

`--security` is the one to know for production. It applies what matters without pulling in every unrelated version bump.

---

