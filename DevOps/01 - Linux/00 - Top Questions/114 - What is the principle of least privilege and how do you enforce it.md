# What is the principle of least privilege and how do you enforce it

*Linux › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-is-the-principle-of-least-privilege-and-how-do-you-enforce-it

#### **Interviewer:**

What is the principle of least privilege?

#### **Himanshu:**

Every user process and service should have only the minimum access it needs to do its job.

Nothing more since any extra access granted beyond that is pure unnecessary risk.

#### **Interviewer:**

How would you enforce this on a Linux server?

#### **Himanshu:**

- Run application processes as a dedicated non root user never as root
- Grant sudo access only for specific commands a user needs not blanket ALL access
- Use file permissions and ownership tightly avoid world writable files and directories
- Use Linux capabilities to grant a narrow privilege instead of full root when a process needs just one root level operation

#### **Interviewer:**

Can you give an example of using capabilities instead of full root for that last point?

#### **Himanshu:**

A web server binding to port 80 traditionally needed root since ports below 1024 require elevated privilege to bind.

Instead of running the whole server as root just for that one bind call granting it CAP_NET_BIND_SERVICE lets it bind while running as an unprivileged user everywhere else.

If that server is ever compromised the attacker only gets that one narrow capability not full root.

#### **Interviewer:**

Where have you seen least privilege violated in practice and what was the actual consequence?

#### **Himanshu:**

A deployment script was running as root because it occasionally needed to write to a directory owned by root.

That meant a bug in the script would have had full root access to the entire machine far beyond what the actual task needed.

We fixed it by changing ownership of just that one directory to the deploy user instead.

#### **Interviewer:**

Does least privilege apply the same way to service accounts and automation not just human users?

#### **Himanshu:**

Yes if anything it matters more there since automation runs constantly and unattended.

A CI pipeline's deploy credentials should be scoped to exactly the resources that pipeline needs to touch nothing broader.
