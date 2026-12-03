# How does serial help with rolling deployments

*Ansible › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-how-does-serial-help-with-rolling-deployments

#### **Interviewer:**

How does serial help with rolling deployments?

#### **Himanshu:**

It processes hosts in defined batches so a new version rolls out gradually rather than replacing every instance simultaneously.

Combined with a health check task between batches it gives you a chance to verify each batch is healthy before proceeding to the next one.

#### **Interviewer:**

What would a careful rolling deployment playbook using serial look like structurally?

#### **Himanshu:**

- Serial set to a small batch size to limit exposure of any single deployment step
- A task after deployment verifying that batch's health before continuing
- A failure in that health check stopping the rest of the rollout automatically

#### **Interviewer:**

Why does that health check step between batches matter beyond just the batching itself?

#### **Himanshu:**

Because batching alone only limits exposure. It does not verify each batch is healthy before moving forward.

Without that explicit health verification a bad deployment could still silently roll all the way through every batch before anyone noticed something was wrong.

#### **Interviewer:**

Does using serial guarantee zero downtime during a rolling deployment on its own?

#### **Himanshu:**

Not entirely on its own. It depends on your load balancer or service discovery correctly routing traffic away from hosts currently being updated.

Serial handles the deployment pacing. The actual traffic routing during that process depends on separate infrastructure working correctly alongside it.

#### **Interviewer:**

Have you built a real rolling deployment playbook combining serial with health checks between batches?

#### **Himanshu:**

Yes we deployed application updates using serial set to roughly ten percent of our fleet per batch with a health check task verifying each batch before continuing.

A batch that failed its health check automatically halted the rest of the rollout. Preventing a bad deployment from ever reaching our full fleet.

That combination gave us confidence to deploy frequently without the anxiety of a single bad release potentially affecting every instance simultaneously.
