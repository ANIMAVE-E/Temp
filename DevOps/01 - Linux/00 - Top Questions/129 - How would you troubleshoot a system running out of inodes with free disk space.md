# How would you troubleshoot a system running out of inodes with free disk space

*Linux › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-how-would-you-troubleshoot-a-system-running-out-of-inodes-with-free-disk-space

#### **Interviewer:**

A system shows plenty of free disk space but is reporting no space left on device. How would you troubleshoot that?

#### **Himanshu:**

That specific combination is the classic signature of running out of inodes not actual disk space.

Df -i shows inode usage specifically separate from df -h which shows block usage and that is the first thing I would check.

#### **Interviewer:**

Why does a filesystem run out of inodes while still having free space?

#### **Himanshu:**

Every file no matter how small consumes exactly one inode regardless of the file's actual size.

A filesystem has a fixed number of inodes allocated at creation time so a huge number of tiny files can exhaust that count before disk space fills up.

#### **Interviewer:**

Once you have confirmed it is an inode exhaustion problem how would you find what is consuming them?

#### **Himanshu:**

- Find on a directory tree counting files gives a rough file count
- Du with inode support on systems that support it shows inode usage per directory
- Checking common offenders first like tmp session storage or application cache directories

#### **Interviewer:**

Once you have identified the directory full of small files how would you fix the immediate problem?

#### **Himanshu:**

Deleting the excess files frees the inodes immediately and resolves the immediate crisis.

The real fix is addressing why that many tiny files accumulated in the first place. A cleanup job that stopped running or a cache that never expires old entries.

#### **Interviewer:**

Have you run into this exact scenario in production?

#### **Himanshu:**

Yes a session storage directory had accumulated millions of tiny session files because a cleanup cron job had silently stopped running.

Df -h looked completely fine but df -i showed inode usage at 100 percent.

Cleaning up the old sessions and fixing the broken cron job prevented it from silently recurring.
