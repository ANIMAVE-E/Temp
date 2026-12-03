# What is the difference between availability and reliability

*SRE › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-the-difference-between-availability-and-reliability

#### **Interviewer:**

What is the difference between availability and reliability?

#### **Himanshu:**

Availability measures whether a system is up and reachable while reliability measures whether it works correctly when reached.

A system can be available yet unreliable if it responds quickly but returns wrong or broken results.

#### **Interviewer:**

Could you give an example where a system looks perfectly available but is still failing users?

#### **Himanshu:**

- A web server returning a fast two hundred response with an empty or corrupted body
- An API that always responds but silently drops a portion of write requests
- A service that stays up but serves stale or incorrect data to every request

#### **Interviewer:**

Why do teams sometimes focus only on availability metrics while ignoring reliability?

#### **Himanshu:**

Availability is simpler to measure with a basic health check while correctness requires deeper functional validation.

That simplicity makes availability an easy metric to chase even when it hides the problems users truly experience.

#### **Interviewer:**

How would you design monitoring to catch reliability problems that plain uptime checks would miss?

#### **Himanshu:**

Add synthetic transactions that exercise real business logic rather than just pinging a health endpoint.

Comparing expected output against actual output on those synthetic checks surfaces correctness problems uptime alone would hide.

#### **Interviewer:**

Have you caught a reliability problem that basic availability monitoring completely missed?

#### **Himanshu:**

Yes an uptime dashboard stayed green for hours while a bug silently corrupted a fraction of incoming orders.

Only a synthetic end to end check that verified the actual order data caught the mismatch and triggered an alert.

That incident is why I always push for correctness checks alongside basic uptime monitoring on critical paths.
