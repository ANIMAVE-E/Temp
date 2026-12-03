# What is the difference between TCP and UDP at the OS level

*Linux › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-is-the-difference-between-tcp-and-udp-at-the-os-level

#### **Interviewer:**

How does the OS treat TCP differently from UDP?

#### **Himanshu:**

TCP is connection based.

The kernel tracks state for it and does the handshake and handles retransmission if packets get lost along the way.

UDP is fire and forget.

The kernel just sends the packet and with no tracking and no guarantee it ever arrives.

#### **Interviewer:**

So which one has more overhead at the kernel level?

#### **Himanshu:**

TCP and by a fair amount.

All that state tracking and sequence numbers and acknowledgments and retransmission timers and costs real CPU and memory per connection.

UDP has much less overhead. But that means you have to handle reliability yourself in your own application if you need it.

#### **Interviewer:**

Why would anyone choose UDP if it does not guarantee delivery at all?

#### **Himanshu:**

Speed and simplicity and mostly.

Some use cases do not need guaranteed delivery and like live video streaming or certain gaming traffic and where a dropped packet is better handled by just skipping ahead than by waiting for a retransmission.

DNS also uses UDP for most queries. Since a lost query can just be retried quickly without needing the overhead of a full TCP connection.

#### **Interviewer:**

Does the kernel maintain any per connection state for UDP at all?

#### **Himanshu:**

Minimal. If any.

There is no real concept of a connection for UDP the way there is for TCP.

Each UDP packet is essentially independent.

The kernel does track the local socket it is bound to. But it is not tracking sequence numbers and acknowledgments or connection state the way it does for every single TCP socket.
