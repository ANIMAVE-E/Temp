# sar

*Linux › 33: Performance Monitoring*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/sar

Every other tool in this module shows you now. `sar` shows you last Tuesday afternoon, which is when the problem actually happened.

---

## 1. Historical Data

![Live tools showing now against sar showing the past](../images/sar/1785571019826-12879986.png)

```bash
sudo apt install sysstat
sudo systemctl enable --now sysstat
sudo nano /etc/default/sysstat     # set ENABLED="true"
```

A collector runs every ten minutes and writes to `/var/log/sysstat/`. Without enabling it there is no history to read.

---

## 2. Reading It

```bash
sar                        # CPU today
sar -r                     # memory
sar -d                     # disk
sar -n DEV                 # network
sar -q                     # load average
```

```bash
sar -f /var/log/sysstat/sa15          # the 15th of this month
sar -s 14:00:00 -e 15:00:00          # a specific hour
```

That last pair is the point of the tool. Somebody reports the site was slow at two o'clock yesterday and you can go and look.

---

## 3. A Real-Life Analogy

A flight recorder against watching the instruments.

Watching only helps if you were there. The recorder answers what was happening at the moment things went wrong, days later.

---

## 4. Set It Up Before You Need It

This is the one thing to take from this topic. `sar` is useless the first time you want it unless somebody enabled it weeks ago.

```bash
sudo sed -i 's/ENABLED="false"/ENABLED="true"/' /etc/default/sysstat
sudo systemctl restart sysstat
sudo nano /etc/cron.d/sysstat        # collection interval and retention
```

Enabling it on every server you set up costs one command and eventually saves an entire investigation.

---

## 5. Retention

```bash
# in /etc/sysstat/sysstat
HISTORY=28
```

The default keeps a week or so. Extending it to a month is cheap, since the files are small, and a month covers the gap between a problem happening and someone reporting it.

---

## 6. Building a Picture

```bash
sar -u -s 14:00 -e 15:00      # CPU during the incident
sar -r -s 14:00 -e 15:00      # memory at the same time
sar -d -s 14:00 -e 15:00      # disk at the same time
```

Running the same window against several resources is how you correlate. A memory spike and a disk spike at the same minute usually share a cause.

---

## 7. Alternatives

`sar` is text and lives on one machine. A real monitoring system such as Prometheus or Netdata gives graphs, alerts and a view across a fleet.

`sar` is still worth enabling. It needs no server, no network access and no configuration beyond turning it on, and it is there when the monitoring system is the thing that broke.

---

