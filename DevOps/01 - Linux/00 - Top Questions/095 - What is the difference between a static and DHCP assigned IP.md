# What is the difference between a static and DHCP assigned IP

*Linux › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-is-the-difference-between-a-static-and-dhcp-assigned-ip

#### **Interviewer:**

Static IP versus DHCP assigned and what is the actual difference?

#### **Himanshu:**

Static means you set the IP address manually and it never changes on its own.

DHCP means a server hands the address out automatically and it can change if the lease expires and gets renewed with a different address.

#### **Interviewer:**

So which would you use for a production server?

#### **Himanshu:**

Servers usually want static.

You do not want a database's address randomly changing underneath you at some point.

Laptops moving between different networks are fine with DHCP and that flexibility is exactly what you want there instead.

#### **Interviewer:**

Can a DHCP lease be configured to always assign the same address to a particular device?

#### **Himanshu:**

Yes. That is called a DHCP reservation and tied to the device's MAC address.

It gives you the convenience of DHCP. While still behaving effectively like a static address in practice.

That is common for internal servers where a team still wants centralized IP management and without the risk of the address changing unexpectedly.

#### **Interviewer:**

What is the risk if two devices on the same network both end up claiming the same static IP address?

#### **Himanshu:**

That is called an IP conflict and it causes real problems for both devices.

Traffic meant for one of them can end up going to the other instead and intermittently. This produces confusing and hard to reproduce connectivity issues.

Most systems will warn about a detected IP conflict. But it is still worth being careful when assigning static addresses manually and to avoid accidentally reusing one that is already in use elsewhere on the network.
