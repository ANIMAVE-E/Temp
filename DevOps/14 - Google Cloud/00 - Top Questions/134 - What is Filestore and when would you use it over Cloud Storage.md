# What is Filestore and when would you use it over Cloud Storage

*Google Cloud › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-filestore-and-when-would-you-use-it-over-cloud-storage

#### **Interviewer:**

What is Filestore and when would you use it over Cloud Storage?

#### **Himanshu:**

Filestore is a managed network file system providing POSIX compliant shared file storage that multiple VMs or containers can mount simultaneously.

You would use it over Cloud Storage when an application specifically needs a traditional file system interface rather than object storage's API based access.

#### **Interviewer:**

Why would an application needing a POSIX file system interface not work well with Cloud Storage's object based access model?

#### **Himanshu:**

- Many legacy or specialized applications expect to read and write files through standard file system calls
- Cloud Storage's object based API does not present that same file system interface those applications expect
- Filestore bridges that gap by presenting a real POSIX compliant file system those applications can mount directly

#### **Interviewer:**

What kind of application would fail to work correctly if forced onto Cloud Storage instead of a proper file system like Filestore?

#### **Himanshu:**

A legacy application built assuming direct file system access rather than being rewritten to use an object storage API.

Filestore lets that application keep working unmodified by presenting the file system interface it was originally built to expect.

#### **Interviewer:**

Would you use Filestore for storing large volumes of infrequently accessed archival data instead of Cloud Storage?

#### **Himanshu:**

No Cloud Storage fits that archival use case far better both in cost and in design intent than Filestore's shared file system model.

Filestore earns its value specifically for shared POSIX file access rather than general purpose object storage needs.

#### **Interviewer:**

Have you used Filestore to support a real legacy application that specifically needed POSIX file system access?

#### **Himanshu:**

Yes a legacy application depended on direct file system reads and writes that could not be easily rewritten for an object storage API.

Mounting Filestore gave that application the shared file system access it needed without requiring a costly application rewrite.

That choice matched the storage type to the application's real technical requirement rather than forcing a mismatched alternative.
