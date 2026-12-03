# How do you enable a service to start on boot

*Linux › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-how-do-you-enable-a-service-to-start-on-boot

#### **Interviewer:**

How do you make a service start automatically on boot?

#### **Himanshu:**

Systemctl enable servicename.

That sets it up to start on the next boot. But it does not start it right now.

#### **Interviewer:**

So how do you start it immediately as well?

#### **Himanshu:**

Systemctl enable --now servicename.

That enables it for future boots and starts it right away and both in one single command.

I use that combined form almost every time. Since I usually want both effects at once anyway.

#### **Interviewer:**

How would you undo that later. If needed?

#### **Himanshu:**

Systemctl disable servicename stops it from auto starting on future boots.

But it does not stop it if it is currently running.

You would need a separate systemctl stop for that. If you want it to stop right now too.

#### **Interviewer:**

How would you check whether a service is set to start on boot?

#### **Himanshu:**

Systemctl is-enabled servicename tells you directly and enabled or disabled.

That is quicker than reading through the full status output just to check that one specific thing.

I use it a lot when auditing a server and going through a list of expected services and confirming each one is set to survive a reboot.
