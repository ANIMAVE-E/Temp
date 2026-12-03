# How do you extend a filesystem after resizing a disk

*Linux › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-how-do-you-extend-a-filesystem-after-resizing-a-disk

#### **Interviewer:**

You resized a disk. How do you extend the filesystem to use that new space?

#### **Himanshu:**

Resizing the disk itself does not automatically resize the filesystem sitting on top of it.

You need to grow the partition or the logical volume and first.

Then run something like resize2fs for ext4 or xfs_growfs for xfs and on top of that.

#### **Interviewer:**

Does the order of those steps matter?

#### **Himanshu:**

Yes. Resize the block device first and then the filesystem on top of it.

Trying to grow the filesystem before the underlying partition or volume is bigger simply will not work.

#### **Interviewer:**

Is this something that requires downtime to perform?

#### **Himanshu:**

Usually not and no.

Both ext4 and xfs support online resizing. Meaning growing them while the filesystem is still mounted and actively in use.

Shrinking is a different story though and that often does need the filesystem unmounted first and xfs specifically cannot shrink at all once created.

#### **Interviewer:**

What is a common mistake people make when doing this?

#### **Himanshu:**

Forgetting to resize the partition table entry itself and before resizing the filesystem.

Growing the disk in a cloud provider's console does not automatically grow the partition sitting inside it.

That is a separate step most people miss the first time and end up confused why the filesystem still shows the old and smaller size afterward.

#### **Interviewer:**

How would you verify the resize worked correctly and after running through all these steps?

#### **Himanshu:**

Df -h afterward should show the new and larger size for that mount point.

I would also check that the filesystem is not reporting any errors. Since an interrupted resize partway through can occasionally leave things in an inconsistent state that is worth catching early rather than discovering later.
