# What is an inode in Linux

*Linux › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-is-an-inode-in-linux

#### **Interviewer:**

What is an inode?

#### **Himanshu:**

It is the real record of a file on disk.

- The file size
- Permissions
- Owner and group
- Timestamps
- Pointers to where the actual data blocks live

Everything except the file name itself.

#### **Interviewer:**

So where does the file name come from then?

#### **Himanshu:**

The directory entry.

A directory is really just a list mapping names to inode numbers.

That mapping is the only place the name exists.

This is exactly why a hard link works the way it does.

Two different names in a directory can point at the exact same inode number.

#### **Interviewer:**

Can two files ever accidentally end up sharing an inode?

#### **Himanshu:**

Not accidentally and no.

That only happens on purpose and when you deliberately create a hard link.

Every normal new file gets its own fresh inode automatically.

There is no scenario where the filesystem randomly reuses an inode across two unrelated files while both are still in use.

#### **Interviewer:**

Is the inode number unique across the whole system or just within one filesystem?

#### **Himanshu:**

Just within one filesystem.

Two completely different disks can absolutely have files that both happen to have inode number 500 and for example.

That is exactly why hard links cannot cross filesystems.

The inode number alone is not enough to identify a file globally and it only makes sense combined with which filesystem it belongs to.

#### **Interviewer:**

What happens to an inode when you delete a file?

#### **Himanshu:**

The directory entry pointing at that inode gets removed first.

The inode's link count drops by one.

If the link count reaches zero and no running process still has the file open and the inode and its data blocks get freed.

That space then becomes available for new files to use.

This is also why deleting a huge file that a process still has open does not immediately free disk space.

The data stays allocated until that process closes the file. Even though the file no longer shows up in any directory listing.
