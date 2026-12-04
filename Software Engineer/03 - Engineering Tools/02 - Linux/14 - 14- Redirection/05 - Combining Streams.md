# Combining Streams

*Linux › 14: Redirection*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/combining-streams

Sometimes you want both outputs together in one place. That is what `2>&1` does, and the order you write it in matters.

---

## 1. Merging Errors Into Output

```bash
./script.sh > all.log 2>&1
```

Read `2>&1` as send stream 2 to wherever stream 1 is currently going. Because the redirect to the file came first, stream 1 is the file, so stream 2 goes there too.

---

## 2. Order Is Everything

![The same two redirects in different order giving different results](../images/combining-streams/1785569350969-852547658.png)

```bash
./script.sh > all.log 2>&1     # both into the file
./script.sh 2>&1 > all.log     # errors still on screen
```

The second version reads left to right. First stream 2 is pointed at wherever stream 1 is, which at that moment is still the terminal. Then stream 1 is moved to the file.

Stream 2 kept the old destination. This is the most common redirection mistake and the output looks almost right, which is why it survives.

> **The rule to remember**
> 
> Redirects are applied in the order they appear. Point the file first then merge. The pair 2>&1 always goes after the > redirect never before.

---

## 3. The Shorthand

```bash
./script.sh &> all.log         # both, in one operator
./script.sh &>> all.log        # both, appended
```

`&>` is a Bash convenience that does the same thing with no ordering to get wrong.

It is not POSIX, so a script that must run under `sh` should use the longer form. Inside a `#!/bin/bash` script it is clearer and safer.

---

## 4. A Real-Life Analogy

Two people directed to a meeting room.

Tell the second one to go where the first is going and then move the first, and the second ends up in the old room. Move the first person first, then tell the second to follow, and they arrive together.

---

## 5. Piping Everything

```bash
./script.sh 2>&1 | grep -i error
make 2>&1 | tee build.log
docker build . 2>&1 | tail -50
```

Here `2>&1` comes before the pipe, which is correct. Stream 1 is already going to the pipe at that point, so stream 2 joins it.

Without it, errors go to your terminal and never reach `grep`, which is why a build failure can be invisible in a filtered log.

---

## 6. Discarding Both

```bash
command > /dev/null 2>&1
command &> /dev/null
command >/dev/null 2>&1 &      # and run it in the background
```

The first form appears in almost every crontab. A cron job that prints anything generates mail, so silencing both streams is standard practice.

---

## 7. Keeping Them Apart Instead

```bash
./script.sh > out.log 2> err.log
```

Merging is not always right. Separate files mean you can check whether anything failed by looking at one file's size, without reading through successful output.

Merge when you need the interleaved order for debugging. Separate when you want to detect problems automatically.

---

