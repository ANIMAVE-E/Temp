# What is ArgoCD and what role does it play in GitOps

*CI/CD › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-is-argocd-and-what-role-does-it-play-in-gitops

#### **Interviewer:**

What is ArgoCD and what role does it play in GitOps?

#### **Himanshu:**

A popular pull based GitOps controller specifically for Kubernetes. It watches a Git repository and continuously reconciles the cluster to match it.

It is exactly the kind of controller discussed in the pull based GitOps model. Living inside the cluster and pulling changes in rather than being pushed to.

#### **Interviewer:**

What are the actual practical capabilities ArgoCD provides beyond just basic reconciliation?

#### **Himanshu:**

- A visual interface showing exactly what is deployed and whether it matches Git
- Automated or manual sync policies controlling when changes get applied
- Detection and clear visualization of any drift between Git and the actual cluster

#### **Interviewer:**

Why would that visual interface matter beyond what a command line tool could already show you?

#### **Himanshu:**

Because it gives the whole team easy visibility into deployment state without needing deep command line familiarity.

That accessibility broadens who on a team can confidently check on deployment status. Not just the engineers most comfortable with the underlying tooling.

#### **Interviewer:**

Does ArgoCD replace the need for kubectl entirely once adopted?

#### **Himanshu:**

Not entirely. Kubectl still has its place for direct debugging and investigation. ArgoCD specifically owns the actual deployment and reconciliation process.

Understanding when to reach for ArgoCD's own interface versus direct kubectl access is part of working effectively within a GitOps workflow.

#### **Interviewer:**

Have you adopted ArgoCD for a real Kubernetes deployment workflow and what benefit did it deliver for your team?

#### **Himanshu:**

Yes we adopted ArgoCD and its visual interface became the first place anyone on the team checked to understand what was deployed and whether it matched Git.

Its drift detection also caught several manual changes made directly against the cluster during past incidents that had never been properly reflected back into our Git repository.

That combination of visibility and drift enforcement made our whole deployment process meaningfully more trustworthy than our previous push based pipeline had ever been.
