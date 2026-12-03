# What is SELinux and how does it differ from AppArmor

*Linux › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-is-selinux-and-how-does-it-differ-from-apparmor

#### **Interviewer:**

What is the difference between SELinux and AppArmor?

#### **Himanshu:**

Both are mandatory access control systems and restricting what a process can do beyond normal file permissions.

SELinux is label based.

Every file and every process gets a security context and policy rules decide what contexts can interact with each other.

#### **Interviewer:**

And AppArmor?

#### **Himanshu:**

AppArmor is path based instead.

You write profiles tied directly to file paths. This is generally a bit simpler to reason about than SELinux labels.

#### **Interviewer:**

Which one is more common in practice?

#### **Himanshu:**

RHEL and its family and like Rocky Linux and CentOS and lean toward SELinux.

Ubuntu leans toward AppArmor instead.

SELinux is more powerful overall. But it comes with a noticeably steeper learning curve.

#### **Interviewer:**

Is it common for people to just disable SELinux entirely when they run into issues with it?

#### **Himanshu:**

Unfortunately and yes and that happens a lot.

It is a bad habit though.

Disabling it entirely removes a real security layer and purely for short term convenience.

The better approach is understanding the actual denial message and fixing the policy properly and rather than turning off the protection altogether.

#### **Interviewer:**

How would you investigate an SELinux denial instead of just disabling it?

#### **Himanshu:**

Audit.log is the first place to check and it records every denial with details about what was blocked.

Tools like audit2allow can take that denial and generate a policy module to explicitly permit that specific action. This is a much more targeted fix than disabling SELinux system wide.

It takes more effort upfront than just switching it off. But it keeps the actual protection intact for everything else on the system.
