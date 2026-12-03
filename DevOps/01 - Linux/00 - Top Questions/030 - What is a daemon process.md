# What is a daemon process

*Linux › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-is-a-daemon-process

#### **Interviewer:**

What makes something a daemon?

#### **Himanshu:**

It runs in the background and with no terminal attached.

Usually started at boot and it just keeps running indefinitely.

#### **Interviewer:**

Can you give some real examples?

#### **Himanshu:**

Sshd is a classic one and handling incoming SSH connections.

Nginx is another and sitting there handling web requests.

Neither of those needs anyone logged in to keep working.

They just run continuously in the background and responding to whatever comes in.

#### **Interviewer:**

How would you check if a specific daemon is running?

#### **Himanshu:**

Systemctl status daemonname and on most modern systems.

That shows whether it is active and its process ID if it is currently up.

If it is not running and the same command usually shows the last error that caused it to fail. This is a good starting point for troubleshooting.

#### **Interviewer:**

Is there a naming convention for daemons?

#### **Himanshu:**

A lot of them end in the letter d and like sshd or crond and short for daemon.

It is not a strict requirement. But it is common enough that you will start recognizing the pattern quickly.

Seeing a process name ending in d is a decent hint that it is a background service and even before checking anything else about it.

#### **Interviewer:**

How is a daemon different from a regular background job you start manually?

#### **Himanshu:**

A regular background job is usually tied to your shell session and even if you run it with an ampersand at the end.

Close the terminal without nohup or something similar and it can get killed along with the session.

A proper daemon detaches itself entirely and has no controlling terminal at all and typically gets managed by systemd rather than by a person's shell session.

That makes it resilient in a way a casual background job usually is not.
