# tee

*Linux › 14: Redirection*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/tee

A pipe sends output onward and a redirect sends it to a file. `tee` does both at once.

---

## 1. Splitting the Stream

![tee writing to a file and passing the output along](../images/tee/1785569350970-323570673.png)

```bash
make | tee build.log
./deploy.sh | tee -a deploy.log     # append instead of replace
```

You watch the output as it happens and you also have a copy afterwards. Without `tee` you have to choose one.

---

## 2. A Real-Life Analogy

A carbon copy.

The letter goes out and an identical copy stays in the file. One writing action and two results, which is exactly where the name comes from.

---

## 3. The sudo Problem

![A redirect running as you against tee running as root](../images/tee/1785569350970-606159061.png)

```bash
sudo echo "text" > /etc/config      # Permission denied
echo "text" | sudo tee /etc/config   # works
```

This confuses people constantly. In the first line, `sudo` applies to `echo`. The redirect is done by your shell, which is not root, so opening the file fails.

In the second, `tee` is the thing running under `sudo`, and `tee` is what opens the file.

```bash
echo "127.0.0.1 dev.local" | sudo tee -a /etc/hosts
```

Use `-a` for appending. Without it you replace `/etc/hosts` with a single line, which breaks name resolution immediately.

---

## 4. Writing to Several Files

```bash
command | tee out1.log out2.log
command | tee /var/log/app.log ~/backup.log
```

`tee` accepts any number of files and writes to all of them.

---

## 5. Inspecting the Middle of a Pipeline

```bash
grep ERROR app.log | tee errors.txt | wc -l
cat data.csv | tee raw.txt | cut -d, -f2 | tee col2.txt | sort
```

This is a debugging technique. When a long pipeline gives the wrong answer, insert `tee` between stages and look at what each one actually produced.

---

## 6. Including Errors

```bash
make 2>&1 | tee build.log
```

`tee` only sees stdout. A build log without `2>&1` is missing the compiler errors, which are the part you wanted.

---

## 7. Ignoring Interrupts

```bash
long-job.sh | tee -i job.log
```

`-i` makes `tee` ignore interrupt signals, so pressing `Ctrl-C` stops the job while `tee` finishes writing what it already received.

Without it you can lose the last few lines of the log, which are usually the ones explaining why you interrupted it.

---

