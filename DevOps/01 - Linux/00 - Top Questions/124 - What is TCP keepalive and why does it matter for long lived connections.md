# What is TCP keepalive and why does it matter for long lived connections

*Linux › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-is-tcp-keepalive-and-why-does-it-matter-for-long-lived-connections

#### **Interviewer:**

What is TCP keepalive and why does it matter?

#### **Himanshu:**

It is a mechanism where the kernel periodically sends a small probe packet on an otherwise idle TCP connection to check the other side is still there.

Without it a connection where one side has silently disappeared can sit open indefinitely with neither side ever noticing.

#### **Interviewer:**

Why would a dead connection sitting open indefinitely be a problem?

#### **Himanshu:**

Resources on both ends stay tied up for a connection that will never receive a response.

File descriptors. Memory for connection state. Sometimes an entry in a connection pool that other requests are waiting on.

A slow accumulation of dead but unrecognized connections can eventually exhaust resources.

#### **Interviewer:**

How do you configure TCP keepalive on Linux?

#### **Himanshu:**

- Tcp_keepalive_time is how long a connection must be idle before the first probe is sent
- Tcp_keepalive_intvl is how long to wait between probes if no response comes back
- Tcp_keepalive_probes is how many unanswered probes before the connection is considered dead

#### **Interviewer:**

Are the default keepalive settings usually good enough or do you typically need to tune them?

#### **Himanshu:**

The Linux defaults are quite conservative. The default idle time before the first probe is two hours.

That is far too slow for most production services that need to detect a dead peer quickly.

For something like a load balancer tuning these down considerably is usually the right call.

#### **Interviewer:**

Have you had to tune TCP keepalive to fix a real production issue?

#### **Himanshu:**

Yes a service was holding onto database connections that had gone dead on the database side after a network blip.

With default keepalive settings it took nearly two hours to notice and reclaim them.

During that window the connection pool looked full of healthy connections while being half dead weight causing new requests to time out.

Tuning keepalive down to detect dead connections within around thirty seconds instead of two hours fixed it.
