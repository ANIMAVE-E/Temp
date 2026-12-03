# What is the difference between ping and traceroute

*Linux › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-is-the-difference-between-ping-and-traceroute

#### **Interviewer:**

Ping versus traceroute and what is the actual difference?

#### **Himanshu:**

Ping just checks whether a host is reachable and roughly how long a round trip takes.

Traceroute shows every single hop along the way and every router the packet passed through to reach its destination.

#### **Interviewer:**

How would you use them together when debugging?

#### **Himanshu:**

If ping fails and traceroute helps you see roughly where along the path things are breaking down.

Ping tells you something is wrong overall and traceroute helps narrow down specifically where in the network path that problem is happening.

#### **Interviewer:**

How does traceroute work under the hood and at a basic level?

#### **Himanshu:**

It sends packets with a gradually increasing time to live value and starting from one.

Each router along the path decrements that value and once it hits zero and that router sends back a message instead of forwarding the packet further.

By steadily increasing the time to live one hop at a time and traceroute maps out the entire path and one router at a time and based on those responses.

#### **Interviewer:**

Can traceroute output ever be misleading or is it always accurate?

#### **Himanshu:**

It can be misleading sometimes and yes.

Some routers are configured to deprioritize or entirely block the specific type of traffic traceroute uses. This makes a perfectly healthy hop show up as if it timed out.

So a hop showing no response in traceroute does not automatically mean that hop is broken and sometimes it just means that specific router chooses not to respond to that kind of probe.

#### **Interviewer:**

If ping and traceroute both work fine. But an application still cannot connect and what would you check next?

#### **Himanshu:**

At that point I would suspect it is not a raw network reachability issue at all.

The application layer itself and a firewall rule specific to that one port or the target service simply not listening where expected and all become more likely explanations than basic network connectivity. Since ping and traceroute already confirmed the network path itself is fine.
