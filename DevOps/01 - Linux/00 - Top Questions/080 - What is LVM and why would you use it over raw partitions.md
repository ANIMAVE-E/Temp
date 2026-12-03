# What is LVM and why would you use it over raw partitions

*Linux › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-is-lvm-and-why-would-you-use-it-over-raw-partitions

#### **Interviewer:**

Why would you choose LVM instead of just using plain partitions?

#### **Himanshu:**

LVM adds a whole layer of flexibility on top of raw storage.

- You can resize volumes without unmounting them
- You can add more physical disks into the same storage pool
- You can take snapshots for consistent backups

None of that requires touching the underlying partitions directly.

#### **Interviewer:**

How does that compare against raw partitions in practice?

#### **Himanshu:**

With raw partitions and resizing is far more painful.

Sometimes it is impossible without backing everything up first and wiping the disk and recreating the partition table from scratch.

LVM makes storage a lot less rigid to work with over the life of a server.

#### **Interviewer:**

What is an LVM snapshot used for in practice?

#### **Himanshu:**

Taking a point in time copy of a volume and without any downtime for whatever is using it.

That is often used to get a consistent state for backup purposes and especially for something like a database that is actively being written to.

The snapshot only stores the differences from the original volume and not a full separate copy. This makes it fairly space efficient compared to a naive full copy.

#### **Interviewer:**

Is there any real downside to using LVM?

#### **Himanshu:**

A slight added complexity and a small performance overhead from that extra abstraction layer.

For most workloads and that overhead is negligible compared to the flexibility you get back in return.

The complexity mostly shows up when something goes wrong and troubleshooting an LVM issue does require understanding an extra layer that a plain partition setup would not have.

#### **Interviewer:**

How would you extend an LVM volume that is running low on space?

#### **Himanshu:**

First extend the underlying physical volume. If there is room on the disk or add a new physical volume to the volume group entirely.

Then extend the logical volume itself and using lvextend.

Finally and resize the actual filesystem sitting on top of it and using something like resize2fs. So the filesystem recognizes and can use the additional space.
