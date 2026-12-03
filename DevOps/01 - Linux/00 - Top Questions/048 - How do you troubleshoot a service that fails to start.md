# How do you troubleshoot a service that fails to start

*Linux › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-how-do-you-troubleshoot-a-service-that-fails-to-start

#### **Interviewer:**

A service will not start. Where do you begin?

#### **Himanshu:**

Systemctl status servicename first.

It usually shows the immediate error right there and without needing to dig any further.

#### **Interviewer:**

What if that is not enough detail?

#### **Himanshu:**

Journalctl -u servicename gives the full log history for just that one service.

Between those two commands and I can find most issues fairly quickly.

- A bad configuration file
- A missing file the service expects
- A port that is already in use

#### **Interviewer:**

What is a common cause you see over and over again?

#### **Himanshu:**

Config file typos.

A missing quote or bad indentation in a YAML file and is really common.

The error message usually points directly at the exact line. If you read it carefully instead of skimming past it.

#### **Interviewer:**

What would you check if the config looks completely fine. But the service still will not start?

#### **Himanshu:**

Check if the port it needs is already taken by something else first.

Also check file permissions.

A service running as a non root user often cannot read a config file that is owned by root with restrictive permissions and that failure is easy to overlook if you assume the config content itself is the problem.

#### **Interviewer:**

Have you ever dealt with a service that appeared to start successfully. But was silently broken?

#### **Himanshu:**

Yes. That happens more often than people expect.

Systemd can report a service as active. Even though the application inside it is not working correctly. If the process itself is still running.

That is exactly why health checks matter so much beyond just checking the systemd status.

A process being alive is not the same thing as the service doing its job correctly.
