# What is copy on write and where does Linux use it

*Linux › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-is-copy-on-write-and-where-does-linux-use-it

#### **Interviewer:**

What is copy on write?

#### **Himanshu:**

It is an optimization where two things share the same underlying data until one of them tries to modify it.

Only at that point does the kernel make a private copy for the writer. The reader keeps using the original.

#### **Interviewer:**

Where does Linux use this technique?

#### **Himanshu:**

- Fork the classic example a child process initially shares its parent's memory pages rather than copying them all upfront
- Overlay filesystems where a file from a read only lower layer is copied up only when a container writes to it
- Some filesystems like Btrfs and ZFS use copy on write for snapshots at the block level

#### **Interviewer:**

Why does fork specifically benefit so much from copy on write?

#### **Himanshu:**

Without it every fork would need to duplicate the entire parent process's memory immediately.

That would be extremely expensive for a large process.

With copy on write fork is nearly instant since it just sets up shared page table mappings marked read only.

Actual copying only happens later and only for the specific pages that get modified.

#### **Interviewer:**

What happens at the moment a shared page gets written to?

#### **Himanshu:**

The write triggers a page fault since the page is marked read only even though the process technically has write permission on it logically.

The kernel's fault handler sees this is a copy on write page allocates a fresh physical page copies the original content into it and updates that process's page table.

Only then does it let the write proceed. From the process's perspective this all happens transparently.

#### **Interviewer:**

Has understanding copy on write ever helped you explain unexpected behavior in production?

#### **Himanshu:**

Yes a process using fork to spawn many short lived workers was showing surprisingly low memory usage despite spawning hundreds of children.

That confused a teammate looking at total memory numbers.

Explaining that most of the children's memory was still shared with the parent via copy on write not duplicated cleared up the confusion.
