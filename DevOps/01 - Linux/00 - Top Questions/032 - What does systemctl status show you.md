# What does systemctl status show you

*Linux › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-does-systemctl-status-show-you

#### **Interviewer:**

What do you see from systemctl status?

#### **Himanshu:**

Whether the service is active or failed.

When it started.

Its process ID.

Usually the last few log lines right there too and giving a quick summary of what happened.

#### **Interviewer:**

Is that always enough to diagnose an issue on its own?

#### **Himanshu:**

Often and yes and for simple problems.

If I need more log history than what fits on that summary screen and I follow up with journalctl for that specific service.

But systemctl status is almost always my very first command when something is not behaving.

#### **Interviewer:**

What does the enabled or disabled line in that output tell you?

#### **Himanshu:**

Whether the service is set to start automatically on boot.

That is a separate concern from whether it is currently running.

A service can be running right now. But disabled. Meaning it will not come back after the next reboot unless someone starts it manually.

That distinction has caught people off guard more than once and especially after an unexpected server restart.

#### **Interviewer:**

If a service shows as failed and what would your next few steps be?

#### **Himanshu:**

First and read whatever error message is right there in the status output. Since it often points directly at the problem.

Then journalctl -u servicename for the fuller history leading up to the failure.

From there it is usually one of a few common culprits.

- A bad configuration file
- A port already in use by something else
- A missing file or dependency the service expects to exist
- A permissions issue preventing it from starting

Working through those in order usually finds the actual root cause fairly quickly.
