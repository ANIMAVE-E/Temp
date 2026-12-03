# Why is passing secrets via environment variables considered risky

*Docker › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-why-is-passing-secrets-via-environment-variables-considered-risky

#### **Interviewer:**

Why is passing secrets through environment variables generally considered risky?

#### **Himanshu:**

Environment variables end up exposed in more places than people usually expect.

Docker inspect output. Process listings on some systems. Crash dumps. Application logs when something logs its full environment for debugging.

A secret sitting in an environment variable has effectively no access control around it.

#### **Interviewer:**

Can you walk through a specific concrete way an environment variable secret could leak?

#### **Himanshu:**

A very common one is an error tracking tool that automatically captures the full process environment as part of its crash report.

If an application crashes and that tool captures the environment a secret sitting in an environment variable now potentially lives inside that error tracking system too.

A system that was never intended to store secrets at all.

#### **Interviewer:**

Is child process inheritance also a specific concern here?

#### **Himanshu:**

Yes. Environment variables are inherited by any child process a container's main process happens to spawn.

- A logging library or monitoring agent could potentially read that inherited environment
- A supply chain compromise in even a fairly minor dependency could target reading environment variables to exfiltrate secrets
- File based secrets do not have this same broad inheritance exposure

#### **Interviewer:**

What is the actual recommended alternative and what does it change about that exposure?

#### **Himanshu:**

Secret mounts whether Docker secrets in Swarm Kubernetes Secrets or BuildKit secret mounts deliver the secret as a file at a specific path.

A file has to be explicitly opened and read by name. It does not automatically propagate to every child process.

#### **Interviewer:**

Have you traced a real secret leak back to something like a crash report capturing environment variables?

#### **Himanshu:**

Yes. We discovered a database password had ended up sitting in our error tracking tool's stored crash reports.

Purely because the application had crashed at some point and that tool automatically captured the full environment.

Moving every secret to file based secret mounts instead of environment variables closed off that entire class of exposure.
