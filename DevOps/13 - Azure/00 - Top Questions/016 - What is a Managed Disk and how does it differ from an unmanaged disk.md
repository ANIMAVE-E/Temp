# What is a Managed Disk and how does it differ from an unmanaged disk

*Azure › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-what-is-a-managed-disk-and-how-does-it-differ-from-an-unmanaged-disk

#### **Interviewer:**

What is a Managed Disk and how does it differ from an unmanaged disk?

#### **Himanshu:**

A Managed Disk is a fully managed storage resource where Azure handles the underlying storage account details automatically.

An unmanaged disk requires you to manage the storage account yourself including scaling and avoiding hitting storage account limits.

#### **Interviewer:**

Why did unmanaged disks create real operational challenges that led Azure to introduce Managed Disks as the recommended approach?

#### **Himanshu:**

- Storage accounts had scalability limits that could be silently hit as more disks accumulated within them
- Manually managing which disks lived in which storage account added unnecessary operational complexity
- Managed Disks abstract that complexity away letting Azure handle storage account scaling behind the scenes

#### **Interviewer:**

What specific problem would a team encounter using unmanaged disks at meaningful scale that Managed Disks avoid entirely?

#### **Himanshu:**

Hitting a storage account's IOPS or capacity limit unexpectedly because too many unmanaged disks had accumulated in the same account.

That kind of silent scaling failure is exactly what Managed Disks were designed to eliminate through automatic underlying management.

#### **Interviewer:**

Would you recommend using unmanaged disks for any new deployment today?

#### **Himanshu:**

No Managed Disks are the current recommended default and unmanaged disks are essentially a legacy option at this point.

There is little reason to choose the added operational burden of unmanaged disks for new infrastructure being built today.

#### **Interviewer:**

Have you migrated a deployment from unmanaged to Managed Disks and eliminated a real storage account scaling risk?

#### **Himanshu:**

Yes a legacy deployment on unmanaged disks was approaching its storage account's IOPS limit without anyone realizing it until performance degraded.

Migrating to Managed Disks removed that entire category of risk since Azure now handled the underlying storage account scaling automatically.

That migration resolved a problem that had been quietly building for a long time before it finally became visible through degraded performance.
