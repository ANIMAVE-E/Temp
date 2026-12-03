# What is copy on write and how does it apply to container layers

*Docker › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-is-copy-on-write-and-how-does-it-apply-to-container-layers

#### **Interviewer:**

What is copy on write and how does it apply specifically to Docker's container layers?

#### **Himanshu:**

It is an optimization where a container's writable layer starts out effectively empty sharing everything with the read only image layers beneath it.

Only when it needs to modify something does the union filesystem copy that specific file up into the writable layer first.

#### **Interviewer:**

Why is this specific copy up behavior beneficial rather than just always duplicating everything upfront?

#### **Himanshu:**

It means multiple containers can share the exact same underlying image layers without needing to duplicate that data.

If ten containers are all running from the same image they all share the same read only layers on disk.

#### **Interviewer:**

Does this copy up mechanism have any actual observable performance implications?

#### **Himanshu:**

Yes. The very first write to a specific file can be noticeably slower than subsequent writes to that same already copied up file.

- For a small file this copy up overhead is negligible in practice
- For a large file the first write can be measurably slower
- This is one reason large files that get frequently modified are often better placed on a volume instead

#### **Interviewer:**

Have you observed this copy up overhead affecting real application performance in practice?

#### **Himanshu:**

Yes. An application that wrote frequently to a fairly large log file stored directly within its own writable layer showed a measurable performance hit.

Specifically on the very first write to that file after every single container restart.

Moving that log file's location onto a mounted volume instead eliminated that specific copy up overhead entirely.
