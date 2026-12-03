# What is a Managed Disk's Shared Disk feature used for

*Azure › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-what-is-a-managed-disks-shared-disk-feature-used-for

#### **Interviewer:**

What is a Managed Disk's Shared Disk feature used for?

#### **Himanshu:**

Shared Disk lets multiple VMs simultaneously attach to the same managed disk for scenarios requiring shared block storage access.

It is used for clustered applications like a shared file system or a clustered database needing multiple nodes to access the same underlying storage.

#### **Interviewer:**

Why does simultaneous multi VM access to the same disk matter specifically for clustered application architectures?

#### **Himanshu:**

- Traditional clustered applications like certain database engines expect shared storage accessible from every cluster node
- Without Shared Disk that clustering pattern would have no way to achieve the shared storage access it fundamentally requires
- That capability lets certain traditional clustering patterns migrate to Azure without a complete architectural redesign

#### **Interviewer:**

What coordination challenge does an application need to handle itself when using Shared Disk across multiple VMs?

#### **Himanshu:**

The application needs its own clustering software to coordinate concurrent access and avoid data corruption from simultaneous writes.

Shared Disk provides the underlying shared storage access but does not itself handle that application level coordination logic.

#### **Interviewer:**

Would you use Shared Disk for a typical stateless application with no clustering requirement at all?

#### **Himanshu:**

No a typical stateless application has no need for shared block storage and Shared Disk would add unnecessary complexity.

Reserve it specifically for real clustered application scenarios that truly require that shared storage access pattern.

#### **Interviewer:**

Have you used Shared Disk to migrate a traditional clustered application to Azure without a complete architectural redesign?

#### **Himanshu:**

Yes a traditional clustered database expecting shared storage access needed exactly that pattern replicated to migrate to Azure successfully.

Shared Disk gave that clustering software the same shared storage access it expected without requiring a full application redesign.

It was a practical solution for migrating a specific legacy architectural pattern that would otherwise have been difficult to bring to Azure at all.
