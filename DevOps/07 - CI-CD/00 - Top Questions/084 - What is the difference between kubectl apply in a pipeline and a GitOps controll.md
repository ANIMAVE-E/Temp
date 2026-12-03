# What is the difference between kubectl apply in a pipeline and a GitOps controller applying changes

*CI/CD › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-is-the-difference-between-kubectl-apply-in-a-pipeline-and-a-gitops-controller-applying-changes

#### **Interviewer:**

What is the actual difference between kubectl apply run directly in a pipeline and a GitOps controller applying changes?

#### **Himanshu:**

A pipeline running kubectl apply pushes a change once when triggered with no ongoing awareness afterward.

A GitOps controller continuously watches and reconciles. Maintaining that awareness of drift long after the original change was first applied.

#### **Interviewer:**

This mirrors the same ArgoCD versus traditional CD pipeline distinction discussed earlier. Why does it matter specifically in the context of kubectl apply?

#### **Himanshu:**

- Kubectl apply from a pipeline is a one time push with no continuous monitoring
- A GitOps controller catches drift that happens well after that initial apply
- The credential exposure difference between the two approaches also applies here the same way

#### **Interviewer:**

Would a team get meaningful value from switching to a GitOps controller if their kubectl apply pipeline already worked reliably?

#### **Himanshu:**

Yes for the drift detection and reduced credential exposure alone. Even a reliably working pipeline still lacks that ongoing continuous reconciliation awareness.

Reliability of the initial apply is a different concern from ongoing drift detection after that apply has already happened.

#### **Interviewer:**

Is there ever a legitimate case where a team would deliberately stick with kubectl apply in a pipeline rather than adopting a GitOps controller?

#### **Himanshu:**

Yes for a small team or project where the added GitOps tooling and workflow change is not yet justified by actual real need.

Simplicity has real value too. Not every team needs to adopt the most sophisticated approach available regardless of their actual current scale and needs.

#### **Interviewer:**

Have you compared these two approaches directly for the same real project and confirmed the benefit GitOps delivered?

#### **Himanshu:**

Yes running both approaches side by side during our migration period let us directly observe our GitOps controller catching drift that our previous kubectl apply pipeline had never detected at all.

That direct side by side comparison gave us real concrete evidence of the benefit. Not just a theoretical argument for why GitOps was supposedly better.

It made the migration decision easy to justify to the rest of the team once we had that real concrete evidence in hand.
