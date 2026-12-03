# What is fail2ban and how does it work

*Linux › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-is-fail2ban-and-how-does-it-work

#### **Interviewer:**

What is fail2ban and how does it work?

#### **Himanshu:**

It is a tool that watches log files for signs of malicious activity like repeated failed login attempts and automatically bans the offending IP.

It is very commonly used to protect SSH but it can watch any service that logs failed attempts.

#### **Interviewer:**

Can you walk through how it detects and reacts to an attack?

#### **Himanshu:**

It tails a log file matching lines against a regex filter that identifies a failed login attempt.

Once a single IP crosses a configured threshold of failures within a time window fail2ban triggers a ban action adding a firewall rule that drops all traffic from that IP.

The ban stays in place for a configured duration then expires automatically unless the IP offends again.

#### **Interviewer:**

What are jails since that term comes up a lot with fail2ban?

#### **Himanshu:**

A jail is the configuration binding a specific log filter to a specific ban action for a specific service.

- Sshd jail watches SSH auth logs for failed password attempts
- Nginx-http-auth jail watches nginx basic auth failures
- Postfix jail watches mail server auth failures

#### **Interviewer:**

Is fail2ban enough on its own or would you pair it with anything else?

#### **Himanshu:**

On its own it is a solid layer but it is reactive. It only bans after a certain number of failures have already happened.

Pairing it with key based SSH auth removes most of the actual risk fail2ban is compensating for.

#### **Interviewer:**

Have you tuned fail2ban settings after seeing it either miss something or overreact?

#### **Himanshu:**

Yes the default ban time was quite short and the same attacking IPs kept coming back and getting rebanned repeatedly.

Extending the ban time and adding a recidive jail for repeat offenders cut down the noise in the logs considerably.
