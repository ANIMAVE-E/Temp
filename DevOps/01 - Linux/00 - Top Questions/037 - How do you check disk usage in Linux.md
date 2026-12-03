# How do you check disk usage in Linux

*Linux › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-how-do-you-check-disk-usage-in-linux

#### **Interviewer:**

How do you check disk usage on a Linux server?

#### **Himanshu:**

Df -h for overall usage and broken down per mounted filesystem.

The -h flag gives human readable sizes. So you see gigabytes instead of raw byte counts.

That is my very first check whenever a disk is filling up somewhere.

#### **Interviewer:**

What if df says there is free space. But you are still getting disk full errors?

#### **Himanshu:**

That usually means inode exhaustion and not actual space.

I would check df -i next. This shows inode usage instead of block usage.

If inodes are at a hundred percent but disk space looks fine and that confirms it.

#### **Interviewer:**

How often should disk usage be monitored in production?

#### **Himanshu:**

Continuously and ideally and through whatever monitoring stack the team already has in place.

You want an alert well before it hits a hundred percent and not after the disk is already full and things start failing.

Waiting until something breaks to notice a full disk is far too late in a production environment.

#### **Interviewer:**

What is a reasonable threshold to alert at?

#### **Himanshu:**

Somewhere around eighty percent is a common starting point.

That gives enough time to react before things become critical.

Critical systems and like a primary database and might alert even earlier and closer to seventy percent. Since running out of disk mid operation there can be disruptive.

#### **Interviewer:**

Once you find that a disk is nearly full and what is your actual investigation process from there?

#### **Himanshu:**

First and du -sh on the top level directories and to see which one is the biggest offender.

Then keep drilling one level deeper into whichever directory is the largest and repeating that until I find the specific files responsible.

Logs are the most common culprit in my experience and especially when log rotation was never configured properly for a particular service.
