# What is Azure Files and when would you use it instead of Blob Storage

*Azure › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-what-is-azure-files-and-when-would-you-use-it-instead-of-blob-storage

#### **Interviewer:**

What is Azure Files and when would you use it instead of Blob Storage?

#### **Himanshu:**

Azure Files provides fully managed file shares accessible via standard SMB or NFS protocols mountable like a traditional network drive.

You would use it when an application expects traditional file system semantics that Blob Storage's object based model does not naturally provide.

#### **Interviewer:**

Why can Blob Storage not solve this same traditional file system access need that Azure Files is specifically designed for?

#### **Himanshu:**

- Blob Storage is accessed through an object API rather than traditional file system protocols like SMB
- Legacy applications often expect a mountable file share with directories and POSIX like semantics
- Azure Files was purpose built specifically to fill that traditional file system access gap Blob Storage leaves open

#### **Interviewer:**

What kind of application workload would specifically need this traditional file system access Azure Files provides?

#### **Himanshu:**

A legacy application originally built to expect a network file share rather than being rewritten to use an object storage API.

Migrating that application's storage backend to Azure Files avoids the significant rewrite that adapting to Blob Storage's API would require.

#### **Interviewer:**

Would you use Azure Files for a brand new application with no existing file system access dependency?

#### **Himanshu:**

Generally no Blob Storage's cost efficiency and scalability usually make it the better default choice for new application development.

Azure Files earns its place specifically for compatibility needs rather than being the preferred starting point for greenfield work.

#### **Interviewer:**

Have you adopted Azure Files to migrate a legacy application without rewriting its existing file system based storage integration?

#### **Himanshu:**

Yes a legacy application built against a traditional network file share migrated to Azure without touching its existing storage integration code at all.

Azure Files gave it that same mountable file share experience while running fully within Azure's managed infrastructure.

That compatibility saved significant engineering effort compared to what a full rewrite toward Blob Storage's object API would have required.
