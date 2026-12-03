# What is GitOps and how does it change the deployment model

*CI/CD › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-is-gitops-and-how-does-it-change-the-deployment-model

#### **Interviewer:**

What is GitOps and how does it change the deployment model?

#### **Himanshu:**

An approach where Git becomes the single source of truth for your desired infrastructure and application state.

Rather than a pipeline actively pushing changes out a separate controller continuously watches Git and reconciles the real environment to match it.

#### **Interviewer:**

Why does making Git the single source of truth matter compared to a traditional pipeline pushing changes directly?

#### **Himanshu:**

- Every change has a full auditable history through normal git commits
- The actual running state can always be compared against Git to detect drift
- Rolling back is as simple as reverting a commit rather than needing a separate rollback mechanism

#### **Interviewer:**

What does that separate reconciliation controller do differently from a traditional CI pipeline pushing a deployment?

#### **Himanshu:**

It continuously and actively watches for any difference between Git's desired state and what is running. Correcting drift automatically whenever it detects one.

A traditional pipeline only pushes a change once when triggered. It has no ongoing awareness of whether that state stays correct afterward.

#### **Interviewer:**

Does GitOps replace the need for a CI pipeline entirely or does it work alongside one?

#### **Himanshu:**

It works alongside CI. CI still builds and tests your actual application. GitOps specifically handles the deployment side by watching Git for the desired state.

The boundary shifts. CI's job ends once it updates Git with the new desired state. The GitOps controller takes over from there to apply it.

#### **Interviewer:**

Have you adopted GitOps for a real deployment workflow and what changed compared to your previous traditional pipeline approach?

#### **Himanshu:**

Yes we adopted GitOps for our Kubernetes deployments and it gave us continuous drift detection our previous push based pipeline never had at all.

A manual change accidentally made directly against the cluster was automatically detected and reverted back to match Git within minutes. Something our old approach would never have caught.

That continuous reconciliation gave us confidence our actual running state always matched what was committed. Not just at the moment of the last deployment.
