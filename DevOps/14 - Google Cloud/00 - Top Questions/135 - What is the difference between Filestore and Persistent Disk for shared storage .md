# What is the difference between Filestore and Persistent Disk for shared storage needs

*Google Cloud › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-the-difference-between-filestore-and-persistent-disk-for-shared-storage-needs

#### **Interviewer:**

What is the difference between Filestore and Persistent Disk for shared storage needs?

#### **Himanshu:**

Filestore is natively designed for simultaneous shared access from multiple VMs or containers at once.

A standard Persistent Disk generally attaches to a single VM at a time with read write access limiting its usefulness for true shared access needs.

#### **Interviewer:**

Why would an application needing simultaneous access from several instances specifically need Filestore rather than a standard Persistent Disk?

#### **Himanshu:**

- A standard Persistent Disk's single VM read write attachment model does not support true concurrent multi instance access
- Filestore is purpose built for exactly that kind of simultaneous shared access pattern across many instances
- Choosing the wrong storage type for that requirement would create a real access bottleneck or outright failure

#### **Interviewer:**

What would happen if an application requiring simultaneous multi instance write access was built on a standard Persistent Disk instead of Filestore?

#### **Himanshu:**

That access pattern would not work correctly since a standard Persistent Disk is not designed for true concurrent multi instance writes.

Filestore's shared file system design directly supports that access pattern in a way Persistent Disk fundamentally does not.

#### **Interviewer:**

Would you use Filestore for a single VM's local storage needs where no sharing across instances is required at all?

#### **Himanshu:**

No a standard Persistent Disk fits that single VM case simply and more cost effectively than Filestore's shared file system model.

Matching the storage type to the real sharing requirement avoids paying for shared file system capability that is not needed.

#### **Interviewer:**

Have you chosen between Filestore and Persistent Disk for a real application based on its actual shared access requirement?

#### **Himanshu:**

Yes an application needed several instances to read and write the same files simultaneously which a standard Persistent Disk could not support.

Choosing Filestore for that specific shared access requirement while keeping single instance storage on Persistent Disk elsewhere matched each need correctly.

That distinction reflected matching storage type to real access pattern rather than defaulting to one option universally.
