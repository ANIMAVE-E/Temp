# date

*Linux › 23: Bash Commands*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/date

`date` prints or sets the system time. Its formatting options are what make it useful in scripts.

---

## 1. Printing the Time

![The plain date output and two useful formats](../images/date/1785570537667-915178541.png)

```bash
date                    # Fri  1 Aug 14:22:10 IST 2026
date +%F                # 2026-08-01
date +%T                # 14:22:10
date +"%Y-%m-%d %H:%M"  # 2026-08-01 14:22
date +%s                # 1785492130
```

`+%F` gives the ISO date, which sorts correctly as text. That is the format to use in filenames.

---

## 2. In Filenames

```bash
tar czf "backup-$(date +%F).tar.gz" /data
cp config.yml "config.yml.$(date +%F-%H%M).bak"
logfile="/var/log/job-$(date +%Y%m%d).log"
```

Dating a backup this way means an alphabetical listing is also chronological. Using `%d-%m-%Y` instead breaks that, which is why the ISO order is worth the habit.

---

## 3. A Real-Life Analogy

A date stamp on a document.

The information was always there. Stamping it in a consistent format is what makes a filing cabinet searchable.

---

## 4. Doing Arithmetic

```bash
date -d "yesterday" +%F
date -d "7 days ago" +%F
date -d "next monday" +%F
date -d "2026-08-01 + 30 days" +%F
```

This is very useful in scripts. Deleting logs older than a week or naming a file for yesterday needs no date arithmetic of your own.

---

## 5. Unix Time

```bash
date +%s                        # seconds since 1970
date -d @1785492130             # convert back to a date

start=$(date +%s)
# do work
echo "Took $(($(date +%s) - start)) seconds"
```

Unix time is a plain number, which makes it easy to compare and subtract. That last pattern is the simplest way to time a section of a script.

---

## 6. Time Zones

```bash
date                        # local time
date -u                     # UTC
TZ='America/New_York' date   # another zone
timedatectl                 # what the system is set to
```

Servers are usually set to UTC deliberately. It removes daylight saving from every log comparison, which is worth more than the convenience of local time.

---

## 7. Setting It

```bash
sudo timedatectl set-timezone Asia/Kolkata
sudo timedatectl set-ntp true
timedatectl status
```

Setting time by hand is almost never right. Enabling NTP keeps the clock correct automatically, and a wrong clock breaks TLS certificates, authentication and log correlation.

---

