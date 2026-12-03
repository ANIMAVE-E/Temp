# How would you write a Bash script to back up a directory and compress it

*Scripting › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-write-a-bash-script-to-back-up-a-directory-and-compress-it

#### **Interviewer:**

How would you write a Bash script to back up a directory and compress it?

#### **Himanshu:**

Using tar to bundle the directory into a single archive then compressing that archive with a standard tool like gzip.

Naming the output file with a timestamp so multiple backups stay distinguishable from each other over time.

#### **Interviewer:**

Why would you want the backup filename to include a timestamp rather than a fixed static name?

#### **Himanshu:**

- A fixed name would overwrite the previous backup every single time the script runs
- A timestamp lets multiple backups coexist for comparison or rollback purposes
- It also makes it easy to tell at a glance exactly when each backup was taken

#### **Interviewer:**

Would you verify the backup archive after creating it or just trust that the tar command succeeded?

#### **Himanshu:**

Verifying it matters. Running a quick integrity check against the archive confirms it is usable rather than silently corrupted.

Trusting a successful exit code alone does not fully guarantee the actual archive content is intact and restorable.

#### **Interviewer:**

How would you handle old backups accumulating and consuming disk space over time?

#### **Himanshu:**

Adding a retention step that deletes backups older than a defined threshold after each new backup completes.

That retention policy keeps disk usage bounded rather than letting backups accumulate indefinitely without any actual cleanup.

#### **Interviewer:**

Have you built and run this kind of backup script for a real system?

#### **Himanshu:**

Yes I built a script backing up a configuration directory nightly with a timestamped compressed archive.

It included an integrity check after creation and a retention policy removing backups older than thirty days.

That combination gave reliable recoverable backups without letting disk usage grow unbounded over time.
