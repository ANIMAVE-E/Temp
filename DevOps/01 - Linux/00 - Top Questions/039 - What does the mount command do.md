# What does the mount command do

*Linux › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-does-the-mount-command-do

#### **Interviewer:**

What does the mount command do?

#### **Himanshu:**

It attaches a filesystem and like a disk or a partition and to a specific directory in the tree.

After that and you can access it through that path just like any normal folder.

#### **Interviewer:**

Does that mount survive a reboot automatically?

#### **Himanshu:**

No. Not by default.

For that and you would add an entry to etc fstab. This mounts it automatically every time the system boots.

Without that entry and the mount only exists until the next reboot.

#### **Interviewer:**

What happens if an fstab entry is written incorrectly?

#### **Himanshu:**

That can prevent the system from booting properly.

It can drop into an emergency shell and waiting for someone to manually fix the broken entry before continuing.

That is exactly why I always test a mount manually first and before adding anything permanent to fstab.

#### **Interviewer:**

Is there a safer way to test an fstab entry without rebooting the whole server?

#### **Himanshu:**

Yes. Mount -a.

That remounts everything currently listed in fstab and without needing a reboot at all.

If there is a mistake in the entry and it shows up immediately as an error and instead of surprising you at the next restart and possibly hours or days later.

#### **Interviewer:**

Can you unmount something that is currently in use?

#### **Himanshu:**

Not cleanly and no.

If a process has an open file on that mount or your shell's current directory is inside it and the unmount will fail with a device busy error.

You would need to close whatever is using it first or use a forced unmount as a last resort. This carries its own risk of leaving things in an inconsistent state.
