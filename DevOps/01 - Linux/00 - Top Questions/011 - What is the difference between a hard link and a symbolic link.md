# What is the difference between a hard link and a symbolic link

*Linux › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-is-the-difference-between-a-hard-link-and-a-symbolic-link

#### **Interviewer:**

What is the difference between a hard link and a symbolic link?

#### **Himanshu:**

Every file on Linux has an inode.

The inode is the file's real identity.

It stores the data location and permissions and size and everything else and except the file name.

A hard link is a second name pointing to that same inode.

A symbolic link is a separate file with its own inode and it just stores a path to the original.

So the core difference comes down to a few things:

- A hard link shares the same inode as the original
- A symlink has its own inode and just stores a path
- A hard link has no real original and both names are equal
- A symlink depends entirely on the original still existing at that path

#### **Interviewer:**

Can you go a bit deeper into what an inode stores?

#### **Himanshu:**

Sure. This is worth being precise about.

An inode is a data structure the filesystem keeps for every file.

It holds things like the file size and owner and permissions and timestamps and pointers to where the actual data blocks live on disk.

What it does not hold is the file name.

The name only exists in the directory entry. This is really just a mapping from a name to an inode number.

This is why a directory listing is sometimes called a link table internally.

Each entry links a name to an inode.

Every inode also keeps a link count and tracking how many names currently point to it.

A brand new file starts with a link count of one.

Creating a hard link bumps that count to two.

The actual data on disk is only freed once the link count drops to zero and no process still has the file open.

#### **Interviewer:**

Can you explain this with a simple real world example?

#### **Himanshu:**

Sure.

Imagine you have a file called original.txt with some data in it.

If you create a hard link called hardlink.txt and both names now point to the exact same data on disk.

There is no original anymore and just two names sharing one file.

If you instead create a symlink called symlink.txt and that file is tiny and only contains the text original.txt inside it.

Opening symlink.txt just tells the system to go follow that path and open whatever is there.

If you list both with their inode numbers and you would see:

- Original.txt and hardlink.txt share the same inode number
- Symlink.txt has a completely different inode number
- Symlink.txt shows up with an arrow pointing at original.txt
- Symlink.txt's own size is tiny and just enough to store the path string

That size difference is a good way to tell them apart at a glance.

A hard link shows the real file size and same as the original.

A symlink shows something like a handful of bytes and just the length of the path it stores.

#### **Interviewer:**

What happens if you delete the original file in each case?

#### **Himanshu:**

For the hard link and nothing bad happens.

Hardlink.txt still opens fine with the same content. Because it was never dependent on original.txt in the first place.

Both names had equal standing from the start.

The link count just drops from two to one and the data stays exactly where it was.

For the symlink and it breaks.

Symlink.txt only ever stored a path and that path is gone now.

Opening it gives a broken link error.

This is called a dangling symlink and it is a fairly common source of confusing bugs.

The tricky part is that the symlink file itself still exists.

Ls will still show it sitting there and arrow and all and it just points at nothing.

#### **Interviewer:**

Are there any limitations that hard links have but symlinks don't?

#### **Himanshu:**

Yes. A few important ones.

A hard link cannot cross filesystems.

Inode numbers are only unique within a single filesystem. So you cannot hard link a file on one disk to a file on a different mounted disk.

A symlink has no such restriction. Since it is just a path string.

It can point anywhere and even across disks or to a path that does not exist yet.

Most systems also block hard links to directories entirely. Because that can create loops that break tools like find or rm.

Symlinks to directories are completely fine and very common.

So the limitations are:

- Hard links only work within the same filesystem
- Hard links to directories are usually not allowed
- Symlinks have neither restriction. But can go dangling
- Symlinks add a tiny bit of extra lookup overhead since the kernel has to follow the path

That last point rarely matters in practice and the overhead is negligible for normal use.

#### **Interviewer:**

Where have you used symlinks in real production work?

#### **Himanshu:**

The most common one for me is zero downtime deployment.

Every release gets deployed into its own folder and something like releases dated by timestamp.

Instead of pointing the web server directly at a release folder and I keep one symlink called current and that always points at whichever release is live.

Deploying a new version becomes just two steps.

- Unpack the new release into its own folder
- Flip the current symlink to point at that new folder

Rolling back is the same idea in reverse and just point the symlink back to the previous release.

This is close to zero downtime. Because switching a symlink is atomic at the filesystem level.

The web server never sees a half deployed folder mid swap.

Shared libraries use the same trick too.

A file like libssl.so often points to libssl.so.3. This points to the real versioned file.

That lets you upgrade the library on disk without touching every program compiled against the generic name.

Package managers rely on this pattern heavily as well.

Installing a new version of a tool often just means dropping the new binary in place and repointing a symlink and rather than touching every reference to it.

#### **Interviewer:**

Have you seen a dangling symlink cause a real production issue?

#### **Himanshu:**

Yes..

I once saw a cleanup script that deleted old release folders more aggressively than it should have.

It removed a release folder that the current symlink was still pointing at. Because the script only checked folder age and not whether anything was still using it.

The web server kept running. But every new request that touched a file through that symlink started failing.

It looked like a random intermittent error at first and not an obvious deployment problem.

The fix was simple once we found it and just repoint current at a valid release.

But it taught the team to always check what a symlink points to before deleting anything it might depend on.

After that we added a safety check to the cleanup script and skip any folder that the current symlink resolves to and no matter how old it looks.

#### **Interviewer:**

Would you ever use a hard link in a real workflow or is it mostly symlinks in practice?

#### **Himanshu:**

Hard links show up less often. But they do have real uses.

Backup tools are a good example.

Some backup systems create a new backup folder every run. But hard link every unchanged file back to the previous backup instead of copying it again.

That way each backup looks like a full snapshot. But unchanged files barely use any extra disk space. Since they are all sharing the same inode across many backup folders.

Only files that changed get a real new copy.

That is a pretty elegant use of the link count idea we talked about earlier.

#### **Interviewer:**

So what is the biggest takeaway here?

#### **Himanshu:**

The biggest takeaway is this.

A hard link means the same file with two names and tightly bound to one inode and it cannot cross filesystems.

A symlink is a pointer file that can point anywhere. This is exactly why it is useful for things like a current release pointer or a versioned shared library.

But that flexibility is also its weakness.

A symlink is only as reliable as whatever it is pointing at. So anything that manages symlinks in production needs to be careful about what it deletes.

If I had to summarize it in one line for an interview and I would say a hard link is a second identity for the same file. While a symlink is a note pointing at wherever the real file happens to be.
