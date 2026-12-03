# How do you check network connectivity between two servers

*Linux › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-how-do-you-check-network-connectivity-between-two-servers

#### **Interviewer:**

How would you check connectivity between two servers?

#### **Himanshu:**

Start simple and with ping and to confirm basic reachability first.

Then curl or telnet against the actual port and to confirm the specific service itself is reachable and not just the host in general.

#### **Interviewer:**

Why is checking ping alone not enough?

#### **Himanshu:**

Ping can succeed even while the actual port you care about is blocked by a firewall somewhere along the path.

So checking the specific port matters more when debugging an actual application connection issue. Since that is what your app really cares about.

#### **Interviewer:**

What would you do if ping works. But the specific port check fails?

#### **Himanshu:**

Check the security group or the firewall rules and on the target server first. Since that is the usual culprit in that situation.

It is also worth confirming the service is listening on that port at all and using something like ss on the target and in case the service itself simply is not running or bound where you expect.

#### **Interviewer:**

Are there any other tools you would reach for in a trickier connectivity case?

#### **Himanshu:**

Mtr is handy for combining ping and traceroute into one continuous and live view.

If it turns out to be a DNS issue rather than actual network connectivity and I would use dig or nslookup to rule that out separately. Since DNS problems can look exactly like connectivity problems at first glance.

#### **Interviewer:**

How would you distinguish between a firewall actively blocking traffic versus the target service simply not running at all?

#### **Himanshu:**

A firewall blocking traffic usually results in the connection hanging and eventually timing out. Since packets are silently dropped.

A service that is simply not running usually results in an immediate connection refused error instead. Since the host actively rejects the connection attempt rather than ignoring it.

That difference in behavior and a slow timeout versus an instant rejection and is a pretty reliable way to tell the two situations apart without needing direct access to the target server.
