# What is a read only root filesystem in Docker and why use it

*Docker › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-is-a-read-only-root-filesystem-in-docker-and-why-use-it

#### **Interviewer:**

What is a read only root filesystem in Docker and why would you use one?

#### **Himanshu:**

Running a container with --read-only makes its entire filesystem including the writable layer read only at runtime.

Any process inside that container attempting to write outside an explicitly mounted writable volume simply fails.

#### **Interviewer:**

Why would you want that restriction rather than allowing normal writes?

#### **Himanshu:**

It is a strong security boundary.

If an attacker compromises an application running with a read only root filesystem they cannot modify the application's own binaries.

They cannot drop a malicious script onto disk or tamper with configuration files sitting inside the container.

#### **Interviewer:**

Does this mean a container running read only cannot write anything at all even things it might legitimately need to?

#### **Himanshu:**

No. You can still explicitly mount specific writable locations.

- A tmpfs mount gives the container a writable memory backed scratch directory even under --read-only
- A named volume mounted at a specific path still allows writes to exactly that path and nowhere else
- Everything outside those explicitly granted writable locations stays read only

#### **Interviewer:**

What is the biggest practical challenge in adopting a read only root filesystem for an existing application?

#### **Himanshu:**

Finding every single place the application writes to. Some of which are not always obvious upfront.

Temp files. Cache directories. Log files. Sometimes even a library that writes a lock file the first time it runs.

It usually takes real trial and error running the application under read only mode and watching exactly where it fails.

#### **Interviewer:**

Have you gone through converting a real service to run with a read only root filesystem?

#### **Himanshu:**

Yes. For a particularly sensitive service we went through exactly that process.

It turned out to need writable access to just two specific locations. A tmp directory and a specific cache directory a library used internally.

Once those two were granted explicitly everything else on the filesystem stayed locked down.
