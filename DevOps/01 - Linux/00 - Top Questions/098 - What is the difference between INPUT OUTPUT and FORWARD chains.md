# What is the difference between INPUT OUTPUT and FORWARD chains

*Linux › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-is-the-difference-between-input-output-and-forward-chains

#### **Interviewer:**

What is the difference between the INPUT and OUTPUT and FORWARD chains?

#### **Himanshu:**

INPUT is for traffic coming into this machine.

OUTPUT is for traffic leaving this machine.

#### **Interviewer:**

And FORWARD?

#### **Himanshu:**

FORWARD is for traffic passing through the machine entirely and not destined for this machine at all.

That happens when this box is acting as a router or a gateway and passing traffic between two different networks.

#### **Interviewer:**

Would a typical single purpose application server ever need FORWARD rules?

#### **Himanshu:**

Usually not and no.

FORWARD mostly matters for routers and gateways or hosts specifically doing NAT for other machines sitting behind them.

A normal web server or database server almost never needs to touch FORWARD rules at all. Since it is neither routing nor forwarding traffic for anything else.

#### **Interviewer:**

If a server is unexpectedly forwarding traffic when it should not be and what would that indicate?

#### **Himanshu:**

That usually points at IP forwarding being enabled at the kernel level and when it should not be for that particular machine.

Checking net.ipv4.ip_forward would confirm that.

A single purpose server generally has no legitimate reason to have that enabled. So finding it turned on unexpectedly is worth investigating. Since it can be a sign of accidental misconfiguration or in rarer cases and of something more concerning happening on that server.
