# crontab

*Bash › 15: Scheduling Scripts*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/crontab

`crontab` is the command that edits your schedule. Five fields decide when, and everything after them is what to run.

---

## 1. The Five Fields

![The five schedule fields followed by the command](../images/crontab/1785574693442-652346851.png)

```bash
# min  hour  day-of-month  month  day-of-week  command
  0    2     *             *      *            /usr/local/bin/backup.sh
```

| Field | Range |
|---|---|
| Minute | 0 to 59 |
| Hour | 0 to 23 |
| Day of month | 1 to 31 |
| Month | 1 to 12 |
| Day of week | 0 to 7 where 0 and 7 are Sunday |

---

## 2. Common Schedules

```bash
0 2 * * *          # every day at 02:00
*/15 * * * *       # every fifteen minutes
0 9 * * 1-5        # weekdays at 09:00
0 0 1 * *          # the first of every month
@reboot            # once when the machine starts
@daily             # the same as 0 0 * * *
```

---

## 3. A Real-Life Analogy

A wall planner with five columns.

A star means every one of those. Filling in a column narrows it down, and the row only fires when every column agrees.

---

## 4. The Day Fields Are an OR

```bash
0 0 13 * 5        # the 13th, and also every Friday
```

Day of month and day of week are combined with OR, not AND. Everyone expects the opposite the first time, and it is the reason for a lot of surprise runs.

---

## 5. Editing Safely

```bash
crontab -e          # edit
crontab -l          # list
crontab -r          # remove everything, no confirmation

crontab -l > ~/crontab.bak
```

`-r` sits next to `-e` on the keyboard and deletes your entire schedule without asking. Take a backup before editing.

---

## 6. Percent Signs Are Special

```bash
0 2 * * * echo $(date +%F)         # breaks, the % ends the command
0 2 * * * echo $(date +\%F)        # escaped, works
```

In a crontab a `%` means a newline and everything after the first one becomes standard input. Escape every one.

---

## 7. Keep It in Version Control

```bash
# deploy the file rather than editing by hand
sudo cp myapp.cron /etc/cron.d/myapp
sudo chmod 644 /etc/cron.d/myapp
```

A schedule edited by hand on a server exists nowhere else. A file in `/etc/cron.d/` can live in the repository and be reviewed like any other change.

Note that files in `/etc/cron.d/` need a user column between the schedule and the command.

---

