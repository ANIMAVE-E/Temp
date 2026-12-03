# What is journaling in a filesystem and why does it matter

*Linux › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-is-journaling-in-a-filesystem-and-why-does-it-matter

#### **Interviewer:**

What does journaling do for a filesystem?

#### **Himanshu:**

It logs changes before committing them to the main part of the disk.

If power cuts out mid write and the filesystem can replay that journal on the next boot and instead of ending up corrupted.

#### **Interviewer:**

What would happen without journaling if a crash occurred at the wrong moment?

#### **Himanshu:**

A crash at the wrong moment can leave the filesystem in a broken and inconsistent state.

That typically needs a full manual filesystem check afterward. This can take a long time on a large disk and does not always fully recover everything cleanly.

#### **Interviewer:**

Does journaling come with any performance cost?

#### **Himanshu:**

A small one and yes.

Every write technically happens twice in a sense and once to the journal and once to the actual final location on disk.

It is generally considered a very good tradeoff though and the small performance cost buys a lot of safety against corruption.

#### **Interviewer:**

Are all Linux filesystems journaled by default?

#### **Himanshu:**

No. Not all of them.

Ext4 and xfs are both journaled by default.

Older filesystems like ext2 were not journaled at all. This is part of why ext3 and later ext4 became the standard and journaling was one of the major improvements they introduced.

#### **Interviewer:**

If you inherited a server running an unjournaled filesystem and would you consider that worth fixing?

#### **Himanshu:**

Almost certainly and yes and for anything running in production.

The risk of extended downtime and potential data loss after an unexpected crash is a real operational risk that is simple to avoid entirely by using a journaled filesystem.

Migrating to ext4 or xfs is usually a fairly routine piece of work compared to the risk it removes.
