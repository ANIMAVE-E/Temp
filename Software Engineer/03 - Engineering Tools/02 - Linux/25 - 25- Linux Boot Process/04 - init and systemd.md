# init and systemd

*Linux › 25: Linux Boot Process*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/init-and-systemd

The kernel starts one process and everything else descends from it. That process is PID 1 and its job is to bring the rest of the system up.

---

## 1. PID 1

![systemd reading its default target and starting the units it wants](../images/init-and-systemd/1785570537671-945152069.png)

```bash
ps -p 1 -o comm=
systemd
```

Every other process on the machine is a descendant of this one. Kill it and the system stops, which is why the kernel refuses to let you.

---

## 2. What Replaced What

The traditional system was SysV init, which ran numbered shell scripts in order. It was simple to understand and slow, because nothing could start until the previous script finished.

`systemd` starts things in parallel and works out the ordering from declared dependencies. A boot that took forty seconds takes eight.

---

## 3. A Real-Life Analogy

A checklist read aloud in order against a team with a dependency chart.

The checklist is easy to follow and everyone waits for their turn. The chart lets four people work at once and only blocks where something genuinely depends on something else.

---

## 4. Targets Instead of Runlevels

| Target | Means |
|---|---|
| multi-user.target | Full system no graphical desktop |
| graphical.target | Full system with a desktop |
| rescue.target | Single user minimal services |
| emergency.target | Almost nothing root shell only |

```bash
systemctl get-default
sudo systemctl set-default multi-user.target
sudo systemctl isolate rescue.target
```

Setting a server to `multi-user.target` stops it starting a desktop it will never display, which saves memory.

---

## 5. Units

```bash
systemctl list-units --type=service
systemctl cat nginx
systemctl list-dependencies graphical.target
```

Everything `systemd` manages is a unit. Services, mounts, timers, sockets and targets are all units with different suffixes, handled by the same commands.

---

## 6. Why It Is Controversial

`systemd` took over jobs that used to belong to separate programs. Logging, device management, name resolution and time synchronisation are all part of it now.

Critics say that is too much in one place. Supporters say the pieces genuinely needed to cooperate and doing so through separate tools was the actual problem.

Either way it is what almost every distribution ships, so it is what you will work with.

---

## 7. Diagnosing a Slow Boot

```bash
systemd-analyze                  # total boot time
systemd-analyze blame            # slowest units
systemd-analyze critical-chain   # what the boot actually waited on
```

`blame` lists what took longest and `critical-chain` shows what was actually blocking. They often disagree, and the second one is the useful one.

---

