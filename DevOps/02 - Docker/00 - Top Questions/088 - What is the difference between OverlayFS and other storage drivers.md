# What is the difference between OverlayFS and other storage drivers

*Docker › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-is-the-difference-between-overlayfs-and-other-storage-drivers

#### **Interviewer:**

What is the difference between overlayfs and other Docker storage drivers?

#### **Himanshu:**

Overlayfs specifically overlay2 in its current form is the modern default on most Linux systems.

Older drivers like aufs devicemapper and btrfs each took a different underlying approach with their own distinct tradeoffs.

#### **Interviewer:**

Why did overlay2 become the standard default over those older alternatives?

#### **Himanshu:**

It generally offers better performance and is directly built into the mainline Linux kernel itself.

Aufs required an out of tree kernel patch that was never merged into the kernel proper.

Devicemapper in its default configuration had known real performance issues and was easy to misconfigure.

#### **Interviewer:**

Are there still legitimate cases where a different storage driver might be the better choice today?

#### **Himanshu:**

- Btrfs or zfs if you already want their native snapshot capabilities for other reasons beyond just Docker itself
- Very old kernel versions that lack proper overlay2 support
- Specific storage backend requirements dictated by particular infrastructure already in place

#### **Interviewer:**

How would you check which storage driver a given Docker installation is currently using?

#### **Himanshu:**

Docker info shows the currently active storage driver directly in its output.

It is worth checking this occasionally especially on an older host that may have been set up some time ago.

#### **Interviewer:**

Have you had to migrate a host from an older storage driver to overlay2?

#### **Himanshu:**

Yes. An older host was still running devicemapper from when it had originally been set up years earlier.

It was showing poor disk performance for anything involving heavy container churn.

Migrating to overlay2 required completely wiping and rebuilding the local Docker cache but the resulting performance improvement was substantial.
