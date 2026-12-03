# What is a file lock and how would you use one to prevent two script instances running simultaneously

*Scripting › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-what-is-a-file-lock-and-how-would-you-use-one-to-prevent-two-script-instances-running-simultaneously

#### **Interviewer:**

What is a file lock and how would you use one to prevent two script instances running simultaneously?

#### **Himanshu:**

A file lock uses the filesystem to mark that a specific process holds exclusive access to a resource.

A script checks for that lock at startup and exits immediately if another instance is already holding it.

#### **Interviewer:**

Why would you want to prevent two instances of the same script from running simultaneously?

#### **Himanshu:**

- Two concurrent instances could race and corrupt shared state they both touch
- A overlapping scheduled run could waste resources doing duplicate actual work
- Preventing that overlap keeps the script's behavior predictable and safe

#### **Interviewer:**

What would you do to prevent a stale lock from a crashed process blocking every future run indefinitely?

#### **Himanshu:**

Writing the process id into the lock file and checking whether that process is still alive before honoring the lock.

If the recorded process is no longer running the script can safely reclaim and remove the stale lock.

#### **Interviewer:**

Would you use this same file lock pattern on a distributed system with multiple machines?

#### **Himanshu:**

Not directly since a local file lock only protects against concurrency on that single machine.

For a distributed system a proper distributed lock service is needed rather than relying on a local filesystem lock.

#### **Interviewer:**

Have you used a file lock in a real script and did it prevent a concurrency problem?

#### **Himanshu:**

Yes a scheduled script occasionally overlapped with a slow previous run still finishing when the next one triggered.

Adding a file lock with stale lock detection prevented that overlap from causing a race condition going forward.

It was a simple fix that eliminated a class of intermittent bugs that had been hard to reproduce before.
