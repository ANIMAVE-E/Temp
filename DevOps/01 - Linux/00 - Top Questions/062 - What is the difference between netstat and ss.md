# What is the difference between netstat and ss

*Linux › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-is-the-difference-between-netstat-and-ss

#### **Interviewer:**

Netstat versus ss and why would you pick one over the other?

#### **Himanshu:**

Same basic job and showing network connections and listening ports.

Ss is just the modern replacement and it is noticeably faster.

It is also what ships by default on most newer distributions now.

#### **Interviewer:**

Is netstat still worth learning at all and then?

#### **Himanshu:**

It still works on most systems and it is just considered legacy at this point.

I default to ss myself. But I would still recognize netstat output if I came across it on an older server.

A lot of existing documentation and scripts still reference netstat too. So it is worth being able to read and even if you are not actively choosing to use it.

#### **Interviewer:**

Why is ss faster than netstat under the hood?

#### **Himanshu:**

Netstat reads connection information from proc net and parsing text files each time it runs.

Ss talks directly to the kernel through a netlink socket instead. This is a much more efficient interface.

On a server with a huge number of active connections and that difference becomes very noticeable and netstat can lag while ss stays responsive.

#### **Interviewer:**

Can you give an example of a common ss command you would run?

#### **Himanshu:**

Ss -tulnp is a good one.

T for TCP and u for UDP and l for listening sockets only and n for numeric output instead of resolving hostnames and p to show the owning process.

That single command gives a pretty complete picture of what is listening on the server and what is responsible for each one.
