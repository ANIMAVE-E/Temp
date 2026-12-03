# What is the difference between memory limit and memory reservation

*Docker › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-is-the-difference-between-memory-limit-and-memory-reservation

#### **Interviewer:**

What is the difference between a memory limit and a memory reservation for a Docker container?

#### **Himanshu:**

A memory limit is a hard ceiling. The container is not allowed to exceed it and gets OOM killed if it tries to.

A memory reservation is a soft target the kernel tries to respect under memory pressure but is not strictly enforced.

#### **Interviewer:**

Can you explain more precisely what soft means for a reservation?

#### **Himanshu:**

Under normal conditions with plenty of free memory a container can use more than its reservation without any issue.

Only when the host comes under real memory pressure does the reservation start to matter.

The kernel then tries to reclaim memory from containers using more than their reservation first.

#### **Interviewer:**

Why would you want both a reservation and a hard limit set at the same time?

#### **Himanshu:**

- Reservation is a realistic estimate of what the container needs under normal typical operation
- Limit is set meaningfully higher to absorb legitimate short lived spikes without triggering an unnecessary kill
- This combination gives efficient utilization while still protecting against a truly runaway process

#### **Interviewer:**

How would you go about setting sensible values for both in practice?

#### **Himanshu:**

Observing the container's actual real memory usage pattern over a representative period is the right starting point.

A reservation set close to typical steady state usage and a limit set high enough to comfortably absorb spikes.

That gives you both fair scheduling under contention and real protection against an actual runaway process.

#### **Interviewer:**

Have you had to tune these values based on observed production traffic patterns?

#### **Himanshu:**

Yes. A service had its limit and reservation set to nearly the same value.

Even a brief entirely normal traffic spike would occasionally push it right up against the hard limit and risk an unnecessary kill.

Widening the gap between reservation and limit based on the actual observed range over a representative week gave it enough headroom to absorb normal spikes comfortably.
