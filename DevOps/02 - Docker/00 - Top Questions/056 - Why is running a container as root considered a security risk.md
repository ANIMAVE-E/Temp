# Why is running a container as root considered a security risk

*Docker › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-why-is-running-a-container-as-root-considered-a-security-risk

#### **Interviewer:**

Why is running a container as root considered a security risk?

#### **Himanshu:**

If an attacker manages to break out of that container through a kernel vulnerability or a runtime bug they inherit root privileges on the host itself.

Not just root inside the isolated container.

Running as an unprivileged user inside the container limits the damage even if such an escape were to happen.

#### **Interviewer:**

Even without a full container escape does running as root inside the container still carry any risk on its own?

#### **Himanshu:**

Yes. Within the container itself root can do considerably more damage than a limited user could.

Modify files it should not be able to touch. Install unexpected software. Tamper with the application's own configuration.

If the application itself has a vulnerability root privileges turn a limited bug into something with a much wider blast radius.

#### **Interviewer:**

How would you run a container as a non root user in practice?

#### **Himanshu:**

- USER instruction in the Dockerfile switching to a specific non root user for subsequent instructions
- Creating that user explicitly first since most minimal base images do not include a non root user by default
- Making sure file ownership and permissions are set correctly for that user to be able to read and write what the application needs

#### **Interviewer:**

Is there ever a legitimate reason a container needs to run as root?

#### **Himanshu:**

Occasionally. Binding to a privileged port below 1024 traditionally required root.

Linux capabilities now offer a narrower alternative to full root for that specific need.

Beyond a handful of narrow cases most application workloads do not need root at all.

#### **Interviewer:**

Have you had to fix a container running unnecessarily as root and what motivated that fix?

#### **Himanshu:**

Yes. A security audit flagged that a fairly large number of our services were running as root with no functional reason for it.

Adding an explicit USER instruction and adjusting file ownership closed that whole finding across every affected service.

None of those changes required any real application code changes at all. Purely a Dockerfile and file permission adjustment.
