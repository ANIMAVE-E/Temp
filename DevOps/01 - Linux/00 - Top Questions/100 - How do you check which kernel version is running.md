# How do you check which kernel version is running

*Linux › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-how-do-you-check-which-kernel-version-is-running

#### **Interviewer:**

How do you check which kernel version is currently running?

#### **Himanshu:**

Uname -r.

Quick one liner and gives you the exact kernel version string right away.

#### **Interviewer:**

When does that matter in practice?

#### **Himanshu:**

Mostly when a specific feature or a bug fix and depends on running a particular kernel version.

It also matters when installing kernel modules. Since those are usually built specifically for one particular kernel version and will not work correctly against a different one.

#### **Interviewer:**

How would you check the full operating system version too and not just the kernel?

#### **Himanshu:**

Cat etc os-release gives you the distro name and its specific release version.

Uname only tells you about the kernel itself and it does not tell you which distribution or release you are running on top of that kernel.

#### **Interviewer:**

Would kernel version ever affect which Docker or container features are available on a host?

#### **Himanshu:**

Yes. Definitely.

Some newer container features rely on kernel capabilities that only exist starting from a specific version.

Cgroups v2 support is a good example of that and it requires a sufficiently recent kernel to be available and usable.

#### **Interviewer:**

If you inherited a fleet of servers running noticeably different kernel versions and would that be a concern?

#### **Himanshu:**

Yes. Generally.

Inconsistent kernel versions across a fleet can lead to subtle behavior differences between servers that are otherwise supposed to be identical.

It also complicates security patching. Since different versions may have different known vulnerabilities that need tracking separately.

Keeping kernel versions reasonably consistent across a fleet is usually worth the effort and both for predictability and for simplifying patch management.
