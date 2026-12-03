# How do you check which process is listening on a port

*Linux › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-how-do-you-check-which-process-is-listening-on-a-port

#### **Interviewer:**

How do you find which process is listening on a given port?

#### **Himanshu:**

Ss -tlnp shows all listening TCP ports along with the process that owns each one.

#### **Interviewer:**

What if you only care about one specific port?

#### **Himanshu:**

Lsof -i :8080 and for example and narrows it down to just that one port.

That is quicker than scanning through the entire listening port list when you already know exactly what you are looking for.

#### **Interviewer:**

When would this come up in real debugging?

#### **Himanshu:**

A classic case is an address already in use error when trying to start a service.

You check what is already bound to that port and either stop that conflicting process or configure your new service to use a different port instead.

#### **Interviewer:**

Does checking this need root access to run?

#### **Himanshu:**

Sometimes and yes and specifically to see the process name behind connections owned by other users.

Without root and you might see that a port is in use and without knowing exactly which process owns it. Since process ownership details for other users are restricted.

#### **Interviewer:**

If the same port shows two different processes trying to use it and what would happen?

#### **Himanshu:**

Only one of them can bind to that port successfully.

The second one to try would fail immediately with an address already in use error and would not start at all.

Some applications support an option called SO_REUSEPORT and letting multiple processes share the same port cooperatively. But that has to be explicitly supported and configured and it is not the default behavior.
