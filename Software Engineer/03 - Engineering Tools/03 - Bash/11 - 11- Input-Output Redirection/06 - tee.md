# tee

*Bash › 11: Input/Output Redirection*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/tee

A pipe sends output onward and a redirect sends it to a file. `tee` does both at once.

---

## 1. Splitting the Stream

![tee writing to a file and passing the output along](../images/tee/1785574094539-224384715.png)

```bash
make | tee build.log
./deploy.sh | tee -a deploy.log        # append
```

You watch the output as it happens and you also have a copy afterwards. Without `tee` you choose one or the other.

---

## 2. The sudo Case

```bash
sudo echo "text" > /etc/config        # Permission denied
echo "text" | sudo tee /etc/config     # works
echo "text" | sudo tee -a /etc/hosts   # append
```

In the first line `sudo` applies to `echo`, and your shell does the redirect as you rather than as root.

In the second, `tee` is the thing running under `sudo` and it opens the file. Use `-a` or you replace the file with one line.

---

## 3. A Real-Life Analogy

A carbon copy.

The letter goes out and an identical copy stays in the file. One action and two results, which is where the name comes from.

---

## 4. Several Files

```bash
command | tee out1.log out2.log
command | tee /var/log/app.log ~/backup.log
```

`tee` accepts any number of files and writes to all of them.

---

## 5. Debugging a Pipeline

```bash
grep ERROR app.log | tee errors.txt | wc -l
cat data.csv | tee raw.txt | cut -d, -f2 | tee col2.txt | sort
```

When a long pipeline gives the wrong answer, inserting `tee` between stages shows what each one actually produced. It is far quicker than reasoning about it.

---

## 6. Include Errors

```bash
make 2>&1 | tee build.log
```

`tee` only sees stdout. A build log without `2>&1` is missing the compiler errors, which are the part you wanted.

---

## 7. Surviving an Interrupt

```bash
long-job.sh | tee -i job.log
```

`-i` makes `tee` ignore interrupts, so pressing `Ctrl-C` stops the job while `tee` finishes writing what it already received.

Without it you can lose the last few lines, which are usually the ones explaining why you interrupted.

---

