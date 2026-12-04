# crontab -e

*Linux › 20: Cron Jobs*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/crontab-e

`crontab -e` opens your personal schedule of recurring jobs. It is how anything gets run automatically on a Linux machine.

---

## 1. Editing Your Schedule

![crontab -e opening an editor and cron reloading on save](../images/crontab-e/1785570109825-811519228.png)

```bash
crontab -e
```

The first time it asks which editor to use. After saving, cron picks up the change immediately with no reload command needed.

---

## 2. Never Edit the File Directly

```bash
crontab -e                        # correct
nano /var/spool/cron/crontabs/asha  # wrong
```

`crontab -e` writes to a temporary file, checks the syntax and only then installs it.

Editing the real file bypasses that check. A malformed line means the whole crontab is ignored and nothing runs, with no error anywhere obvious.

---

## 3. A Real-Life Analogy

Booking through the system rather than writing on the wall chart.

The system checks the slot exists and that the entry makes sense. Writing on the chart yourself means nobody notices the mistake until the meeting does not happen.

---

## 4. A Line Looks Like This

```bash
0 2 * * * /home/asha/backup.sh

# m h dom mon dow  command
```

Five time fields then the command. That example runs at two in the morning every day.

---

## 5. Use Full Paths

```bash
0 2 * * * backup.sh                        # will not work
0 2 * * * /home/asha/scripts/backup.sh     # correct
```

Cron runs with a very small `PATH`, usually just `/usr/bin` and `/bin`. It does not read your `.bashrc`.

This is the number one reason a script that works when you run it does nothing under cron. Use absolute paths for the script and for anything it calls.

> **Testing properly**
> 
> Run your job with env -i to simulate cron's empty environment: env -i /bin/bash -c '/path/to/script.sh'. If it works there it will work under cron.

---

## 6. Capture the Output

```bash
0 2 * * * /home/asha/backup.sh >> /var/log/backup.log 2>&1
0 3 * * * /home/asha/cleanup.sh > /dev/null 2>&1
```

Anything a cron job prints is emailed to you, and on most servers that mail goes nowhere. Redirect to a log file instead.

Without `2>&1` the errors are lost, which are exactly the lines you would want when it stops working.

---

## 7. Setting the Environment

```bash
SHELL=/bin/bash
PATH=/usr/local/bin:/usr/bin:/bin
MAILTO=asha@example.com

0 2 * * * /home/asha/backup.sh
```

Variables set at the top of the crontab apply to every job below. Setting `PATH` there is often easier than writing absolute paths everywhere.

---

