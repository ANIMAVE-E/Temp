# What is systemd and why did it replace init

*Linux › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-is-systemd-and-why-did-it-replace-init

#### **Interviewer:**

Why did systemd replace the old init system?

#### **Himanshu:**

The old init started services one after another and strictly in order.

That was slow.

It also did not really track dependencies well between services.

#### **Interviewer:**

How is systemd different from that?

#### **Himanshu:**

Systemd can start things in parallel.

It also understands dependencies properly and this service needs that one to be up first.

Boot time got noticeably faster as a direct result of that parallelism.

#### **Interviewer:**

Does systemd do more than just handle startup ordering?

#### **Himanshu:**

Yes. It also gives you much better tooling.

- Systemctl and for managing and inspecting services
- Journalctl and for centralized structured logging
- Timers and as a modern alternative to plain cron

Managing services became a lot easier once these existed and compared to the older scattered scripts approach.

#### **Interviewer:**

Is systemd controversial in the Linux community?

#### **Himanshu:**

Yes. A bit.

Some people prefer simpler and more minimal init systems and see systemd as doing too much beyond just starting services.

It touches logging and device management and a lot more. This some people feel violates the traditional Unix philosophy of small tools that each do one job.

Regardless of that debate and it is the default on most major distributions now. So it is what you will encounter in practice on the vast majority of production systems.

#### **Interviewer:**

If you had to debug a slow boot and how would systemd help you figure out what was slow?

#### **Himanshu:**

Systemd-analyze is the tool for that.

It shows total boot time and breaks it down by which services took the longest to start.

Systemd-analyze blame specifically ranks every unit by how long it took and sorted from slowest to fastest.

That usually points directly at the actual culprit and instead of guessing which service might be the problem.
