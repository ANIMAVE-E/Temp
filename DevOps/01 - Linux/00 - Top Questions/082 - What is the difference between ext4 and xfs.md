# What is the difference between ext4 and xfs

*Linux › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-is-the-difference-between-ext4-and-xfs

#### **Interviewer:**

Ext4 versus xfs and how would you choose between them?

#### **Himanshu:**

Ext4 is the safe default.

Well understood and works everywhere and it is a solid general purpose choice for most workloads.

#### **Interviewer:**

And xfs?

#### **Himanshu:**

Xfs handles large files and high throughput workloads noticeably better.

It is common for databases and for big storage systems that deal with very large individual files or heavy parallel I O.

#### **Interviewer:**

So for a typical application server. This would you pick?

#### **Himanshu:**

Ext4 is usually fine there.

No real reason to overcomplicate a general purpose server's filesystem choice. Unless the specific workload benefits from what xfs offers.

#### **Interviewer:**

Are there any meaningful limitations of xfs compared to ext4 worth knowing about?

#### **Himanshu:**

The biggest one is that xfs cannot shrink once created.

Ext4 supports shrinking a filesystem and xfs simply does not support that operation at all.

That is worth keeping in mind if there is any chance you might need to reduce a volume's size later. Since with xfs you would need to recreate the filesystem entirely rather than just shrinking it in place.

#### **Interviewer:**

Is there ever a scenario where switching an existing server from ext4 to xfs would be worth the effort?

#### **Himanshu:**

If the workload is I O heavy and with lots of large files or high concurrency and yes and it can be worth it.

A database server handling large tables and heavy write throughput is a reasonable candidate.

For a typical application server just running a web app and the switch is rarely worth the migration effort. Since ext4 already performs perfectly well for that kind of workload.
