# cron

*Ansible › Modules*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-cron

Vanya ran infrastructure for an online grocery startup in Jaipur that delivered to about 25,000 homes a day. The PostgreSQL database was close to 200 GB, and the nightly backup was meant to run at 2 AM, when almost nobody was ordering. The job had been added by an Ansible shell task: `(crontab -l; echo '0 2 * * * /opt/scripts/backup.sh') | crontab -`. It added the line again every time the playbook ran.

Two problems hid in that one line. The servers ran on UTC, so `0 2 * * *` meant 7:30 AM in India, right in the morning ordering rush. And because the task appended without checking, the playbook had run 14 times since the last cleanup, so the crontab held 14 copies of the same job. One Monday morning, 14 `pg_dump` processes started together. The checkout API went from 300 ms to 9 seconds for 35 minutes, the backup disk hit 92%, and the support team took about 600 complaints.

Vanya needed jobs that existed exactly once, at the right time, and could be changed or removed from code. That is what the cron module is for.

![Map of this topic. A black header node named cron points to a dashed box with six parts. One job, one name, using the #Ansible: marker, in yellow. cron.d files, system jobs with a user, in yellow. Your first job with minute, hour and job. Jobs that behave, with locks, logs and time zones. Env and special times: MAILTO, @reboot and disabled. And interview questions, what they really ask, in grey.](../images/ansible-cron/1796032369823-512932639.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the cron Module Actually Is

> 💡 **In one line**
> 
> `ansible.builtin.cron` makes sure a named scheduled job, or a crontab environment variable, exists with exactly the schedule and command you describe, in a user's crontab or in a file under `/etc/cron.d`, and removes it when you say `state: absent`.

It ships with ansible-core and works on Linux and other Unix systems that have a cron daemon, such as `cron` on Ubuntu and Debian or `cronie` on RHEL family systems. The module does not run your job. It only edits the crontab; the cron daemon on the server runs the job at the scheduled time.

The key idea is the **name**. Since ansible-core 2.12 it is always required. The module writes it as a comment line, `#Ansible: <name>`, directly above the job. That comment is how it finds the same job on the next run, which is exactly what Vanya's `echo` could never do.

> Appending to a crontab adds a job. The cron module describes a job, so running it 14 times still leaves one.

---

## 2. How the Module Tracks Jobs

![How the cron module decides what to write, from top to bottom. Read the crontab, either a user crontab or a cron.d file. Find the marker, for example #Ansible: nightly pg backup, in yellow. If it is not found, add the marker and job at the end of the file. If it is found, compare the job line under that marker. If the line is the same, nothing is written and the task reports ok. If it is different, the line is replaced in place. Adding or replacing leads to the black final node: write the crontab, and the task reports changed.](../images/ansible-cron/1796032370562-589624952.png)

*The name is the identity of a job. Change the schedule and the same entry is updated.*

- **Same name, new schedule:** the entry is updated in place. You never get a second copy.
- **New name:** Ansible sees a brand new job. Renaming a job without removing the old name leaves both running.
- **Jobs without a marker:** lines someone added by hand have no `#Ansible:` comment, so the module cannot see or manage them.

---

## 3. Your First cron Job

Each part of the familiar five field schedule has its own option. Anything you leave out defaults to `*`.

| Crontab field | Module option | Allowed values | Example |
|---|---|---|---|
| Minute | minute | 0 to 59, *, */15, 0,30 | minute: "30" |
| Hour | hour | 0 to 23, *, */2 | hour: "20" |
| Day of month | day | 1 to 31, * | day: "1" |
| Month | month | 1 to 12 or JAN to DEC | month: "*" |
| Day of week | weekday | 0 to 6 (0 is Sunday) or SUN to SAT | weekday: "1-5" |
| Nickname | special_time | reboot, hourly, daily, weekly, monthly, yearly, annually | special_time: daily |

```yaml
- name: Clean old uploads every night
  ansible.builtin.cron:
    name: clean old uploads
    minute: "15"
    hour: "21"
    user: www-data
    job: find /srv/uploads/tmp -type f -mtime +3 -delete
```

*This lands in the crontab of the www-data user. special_time cannot be combined with the five time fields.*

Quote the time values in YAML. `minute: 05` without quotes is read as a number and can surprise you. On an Ubuntu 24.04 server, `sudo crontab -l -u www-data` then shows the marker and the job:

```plaintext
#Ansible: clean old uploads
15 21 * * * find /srv/uploads/tmp -type f -mtime +3 -delete
```

---

## 4. User Crontabs vs /etc/cron.d Files

Without `cron_file`, the module edits the crontab of `user` (or of the user Ansible runs as). With `cron_file`, it writes a separate file under `/etc/cron.d`, where every line also carries the user the job runs as.

|  | User crontab | /etc/cron.d file |
|---|---|---|
| Where it lives | Managed through the crontab command | /etc/cron.d/NAME |
| Who the job runs as | The crontab's owner | A user column on each line |
| Seen with | crontab -l -u USER | cat /etc/cron.d/NAME |
| Good for | Jobs that belong to one app user | System jobs shipped with a role |
| Removing all of it | One state: absent per job | Delete the whole file |

When you use `cron_file`, set `user` too, because the module needs it for the user column. Keep the file name to letters, digits, underscores and hyphens. Debian and Ubuntu run `/etc/cron.d` through run-parts style naming rules, and a file named `pg.backup` with a dot is silently ignored. The module even prints a warning for such names.

---

## 5. Environment, Special Times, Disabling and Removing

#### Environment variables

```yaml
- name: Send cron mail to the ops inbox
  ansible.builtin.cron:
    name: MAILTO
    env: true
    job: ops-alerts@example.in
    user: postgres
    cron_file: pg-backup
```

*With env: true, name is the variable and job is its value.*

#### Run at boot, pause, or remove

```yaml
- name: Warm the cache after every boot
  ansible.builtin.cron:
    name: warm cache
    special_time: reboot
    job: /usr/local/bin/warm-cache.sh

- name: Pause the weekly report during the sale
  ansible.builtin.cron:
    name: weekly report
    special_time: weekly
    user: postgres
    cron_file: pg-backup
    job: /usr/local/bin/report.sh
    disabled: true

- name: Remove the retired sitemap job
  ansible.builtin.cron:
    name: rebuild sitemap
    state: absent
```

- **disabled: true:** comments the job out but keeps it in the file, so turning it back on is a one word change.
- **state: absent:** removes the marker and the job. You only need the name, not the schedule.
- **backup: true:** saves a copy of the crontab before changing it, which is handy on servers with old hand made entries.

---

## 6. Writing Jobs That Behave

A correct crontab entry is half the job. The other half is a command that is safe when cron fires it at 2 AM with nobody watching.

![One nightly backup run in two rows. Top row from left to right: 20:30 UTC, which is 2:00 AM in India. The cron daemon reads the pg-backup file in /etc/cron.d. Then flock -n, in yellow, skips the run if one is already running. Bottom row: pg-backup.sh runs as the postgres user. The log file keeps stdout and stderr. And finally, in black, one backup with old dumps pruned.](../images/ansible-cron/1796032371268-252124706.png)

*Time zone, lock and log turn a cron line into a dependable job.*

- **Time zone:** cron uses the server's system time zone, and most cloud servers run on UTC. India is UTC+5:30, so 2:00 AM IST is `hour: "20"` and `minute: "30"` on the previous UTC day. Check with `timedatectl`.
- **Overlap:** `flock -n /run/lock/name.lock command` exits at once if the previous run still holds the lock, so a slow job never stacks up.
- **Logs:** cron only mails output, and only when the server can send mail, so most output is simply lost. Redirect with `>> /var/log/app/job.log 2>&1`.
- **PATH:** cron starts with a very small PATH. Use full paths such as `/usr/bin/flock` or set PATH with an env entry.

> 💡 **Why the lock matters as much as the schedule**
> 
> Vanya's outage was not caused by a wrong command. It was the same correct command running 14 times at once. A lock makes a job safe even if something else goes wrong, such as a slow disk making one run take longer than the gap to the next.

> **Note**
> 
> On modern Linux, systemd timers are another way to schedule jobs, with logs in journald and built in overlap protection. Many teams still use cron because it is everywhere and simple, and the cron module makes it manageable.

---

## 7. Vanya's Backups, Replayed Properly

1. **Clean up once:** remove the 14 hand made lines with `sudo crontab -e`, since they carry no marker.
2. **Ship the script:** copy `pg-backup.sh` with the copy module and create its folders.
3. **Move the job to /etc/cron.d:** one named job in `cron_file: pg-backup`, run as postgres.
4. **Fix the time:** 20:30 UTC, which is 2:00 AM in India.
5. **Add a lock, a log and MAILTO:** no overlaps, and failures reach a human.

```bash
#!/usr/bin/env bash
set -euo pipefail
backup_dir=/var/backups/postgres
stamp=$(date +%F)
pg_dump --format=custom --file="$backup_dir/shop-$stamp.dump" shop
find "$backup_dir" -name 'shop-*.dump' -mtime +7 -delete
echo "$(date '+%F %T') backup ok: shop-$stamp.dump"
```

*files/pg-backup.sh. Keeps seven days of custom format dumps.*

```yaml
- name: Schedule database backups
  hosts: db
  become: true
  tasks:
    - name: Create backup and log folders
      ansible.builtin.file:
        path: "{{ item }}"
        state: directory
        owner: postgres
        group: postgres
        mode: "0750"
      loop:
        - /var/backups/postgres
        - /var/log/pg-backup

    - name: Install the backup script
      ansible.builtin.copy:
        src: files/pg-backup.sh
        dest: /usr/local/bin/pg-backup.sh
        owner: root
        group: root
        mode: "0755"

    - name: Send cron mail to the ops inbox
      ansible.builtin.cron:
        name: MAILTO
        env: true
        job: ops-alerts@example.in
        user: postgres
        cron_file: pg-backup

    - name: Nightly database backup at 2 AM IST
      ansible.builtin.cron:
        name: nightly pg backup
        minute: "30"
        hour: "20"
        user: postgres
        cron_file: pg-backup
        job: /usr/bin/flock -n /run/lock/pg-backup.lock /usr/local/bin/pg-backup.sh >> /var/log/pg-backup/backup.log 2>&1
```

*backups.yml*

Run with `--diff`, the backup task shows exactly what lands in the file. This is real ansible-core 2.21 output; the env line was added by the task before it, which is why it already appears as context.

```plaintext
TASK [Nightly database backup at 2 AM IST] *************************************
--- before: /etc/cron.d/pg-backup
+++ after: /etc/cron.d/pg-backup
@@ -1 +1,3 @@
 MAILTO="ops-alerts@example.in"
+#Ansible: nightly pg backup
+30 20 * * * postgres /usr/bin/flock -n /run/lock/pg-backup.lock /usr/local/bin/pg-backup.sh >> /var/log/pg-backup/backup.log 2>&1

changed: [db01]
```

A second run reports `changed=0`, however many times it runs. The next morning, `tail -1 /var/log/pg-backup/backup.log` showed `2026-11-28 20:41:07 backup ok: shop-2026-11-28.dump`, and checkout latency stayed flat through breakfast.

---

## 8. Common Myths

**✅ Pros**

- Reality: the module finds each job by its name marker, so repeated runs never duplicate it.
- Reality: cron follows the server's time zone, which on most cloud servers is UTC.
- Reality: removing a job needs only its name and state: absent.
- Reality: the module edits the schedule; the cron daemon on the server runs the job.

**❌ Cons**

- Myth: running a cron task again adds another copy of the job.
- Myth: 0 2 * * * always means 2 AM in your own city.
- Myth: you must repeat the full schedule to delete a job.
- Myth: Ansible itself wakes up at the scheduled time and runs the job.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Appending lines with shell or lineinfile | Duplicates pile up with every run | Use the cron module with a fixed name |
| Renaming a job in the playbook | The old job keeps running beside the new one | Remove the old name with state: absent first |
| Assuming local time | Jobs run 5.5 hours off on UTC servers | Convert to UTC and check timedatectl |
| A dot in cron_file | Debian and Ubuntu ignore the file | Use letters, digits, hyphens and underscores |
| No lock on long jobs | Slow runs overlap and pile up | Wrap the command in flock -n |
| No output redirect | Failures vanish silently | Log to a file and set MAILTO |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How does the cron module stay idempotent? | The #Ansible: name marker identifies the job; same name updates in place |
| User crontab or /etc/cron.d? | cron_file for system jobs with a user column; user crontab for an app user's jobs |
| How do you remove a job? | name plus state: absent; disabled: true only comments it out |
| A job works by hand but not from cron. Why? | Small PATH, different user, missing env vars, time zone, output not logged |
| How do you stop overlapping runs? | flock -n with a lock file, or a systemd timer |

#### A weak answer and a strong one

> I use the cron module to add a cron job with the schedule and command.

> I give every job a stable name, because the module writes it as an #Ansible: marker and uses it to update the job in place instead of adding duplicates. System jobs go into /etc/cron.d through cron_file with an explicit user. I convert times to UTC, wrap long jobs in flock, log output to a file and set MAILTO. We moved to this after duplicate backup jobs, all starting at 7:30 AM IST, slowed our checkout for 35 minutes.

The strong answer explains the mechanism behind idempotence and covers the problems that actually break cron jobs in production, then backs it with a real incident.

---

## 11. Try This Today

This exercise is free and safe because it writes to a file in a practice folder instead of a real crontab. It needs only ansible-core.

```yaml
- name: Practise the cron module
  hosts: localhost
  connection: local
  gather_facts: false
  tasks:
    - name: Add a practice job
      ansible.builtin.cron:
        name: practice job
        minute: "*/10"
        user: root
        cron_file: /tmp/cron-practice/practice
        job: /usr/bin/true
```

*try-cron.yml. Create the folder first with mkdir -p /tmp/cron-practice. An absolute cron_file path is used as it is.*

- **Run it twice:** `ansible-playbook try-cron.yml --diff`. The first run is changed, the second is ok.
- **Change the schedule:** set minute to `"*/5"`, run again and see one line replaced.
- **Rename it:** change the name, run again and notice two jobs. Then fix it with `state: absent`.
- **Disable it:** add `disabled: true` and look at the commented line in the file.

---

## 12. Key Takeaways

- `ansible.builtin.cron` manages named jobs and env variables in user crontabs or `/etc/cron.d` files.
- The required `name` becomes an `#Ansible:` marker, which is what keeps the module idempotent.
- Use `cron_file` with `user` for system jobs, and keep the file name free of dots.
- cron runs in the server's time zone, usually UTC, so convert times and wrap long jobs in `flock`.
- Remove jobs with `state: absent`, pause them with `disabled: true`.
- Next up is **lineinfile**, which shows how to make sure one exact line is present or absent in a config file without rewriting the rest of it.
