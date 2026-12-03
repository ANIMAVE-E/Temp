# What is AppArmor's role in constraining what a container can do

*Docker › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-is-apparmors-role-in-constraining-what-a-container-can-do

#### **Interviewer:**

What is AppArmor's actual role in constraining what a Docker container can do?

#### **Himanshu:**

AppArmor is a Linux kernel security module that restricts a process's access to specific files network capabilities and other sensitive resources.

Docker applies a sensible default AppArmor profile automatically on systems where AppArmor is available.

#### **Interviewer:**

How does AppArmor's actual approach differ from seccomp?

#### **Himanshu:**

Seccomp restricts specifically which syscalls can be made at all at a low kernel interface level.

AppArmor instead restricts access to specific resources based on more path aware resource specific rules.

#### **Interviewer:**

Can you give a concrete example of something AppArmor would restrict that seccomp would not address on its own?

#### **Himanshu:**

- AppArmor can restrict a container from reading or writing specific sensitive host file paths
- Seccomp cannot express that same kind of path based restriction at all
- This is exactly why they are complementary rather than redundant with each other

#### **Interviewer:**

Is AppArmor available and enabled by default across every Linux distribution?

#### **Himanshu:**

It is more limited than seccomp's availability.

AppArmor is specifically prominent on Ubuntu and Debian based distributions while other distributions more commonly use SELinux instead.

#### **Interviewer:**

Have you had to write or meaningfully customize an AppArmor profile for a real specific container?

#### **Himanshu:**

Yes. For a sensitive workload we wrote a custom AppArmor profile restricting it to only the exact narrow set of file paths it needed.

Getting that custom profile right took real careful iterative testing since an overly restrictive one causes confusing permission denied errors.
