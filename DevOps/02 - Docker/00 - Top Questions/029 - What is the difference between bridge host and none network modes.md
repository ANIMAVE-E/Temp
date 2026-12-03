# What is the difference between bridge host and none network modes

*Docker › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-is-the-difference-between-bridge-host-and-none-network-modes

#### **Interviewer:**

What is the difference between bridge host and none network modes in Docker?

#### **Himanshu:**

Bridge gives the container its own isolated network namespace with its own IP connected to the host through a virtual bridge.

Host removes that isolation entirely. The container shares the host's own network namespace directly.

None gives the container no network interfaces at all beyond loopback.

#### **Interviewer:**

What is the practical effect of using host mode instead of bridge?

#### **Himanshu:**

A container in host mode binds directly to the host's own network interfaces.

If it listens on port 8080 that port is immediately taken on the host itself. No port publishing or mapping needed.

The tradeoff is losing network isolation entirely. Losing the ability to run multiple containers that all want the same port.

They are now all directly competing for the host's actual ports.

#### **Interviewer:**

Why would someone choose host mode despite losing that isolation?

#### **Himanshu:**

Performance is the main reason. Bridge networking adds a small amount of overhead from the extra network address translation and virtual bridge hop.

For a workload extremely sensitive to network latency host mode removes that overhead and gives direct access.

Monitoring tools that need to observe host level traffic are a common example.

#### **Interviewer:**

And what would motivate using none mode with no networking at all?

#### **Himanshu:**

A batch processing job that only reads and writes local files with no need for any network access at all is a good fit.

Removing network access entirely for a workload like that is also a real security benefit.

If that container were ever compromised it would have no network path out at all.

That meaningfully limits what an attacker could do with that compromise.

#### **Interviewer:**

Have you had to choose between these modes for a specific security or performance reason in practice?

#### **Himanshu:**

Yes. A network monitoring container needed visibility into the host's actual network traffic.

Bridge mode's isolated virtual network could not provide that since it sits behind that virtual bridge rather than seeing the host's real interfaces.

Switching that specific container to host mode gave it the direct visibility it needed.

A separate offline data processing job with no legitimate need for any network access was switched to none mode specifically to shrink its potential attack surface.

Neither choice was the default. Both were deliberate decisions made for that specific container's actual requirements.
