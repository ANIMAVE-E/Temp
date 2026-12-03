# How would you set up a pipeline to deploy to Kubernetes automatically

*CI/CD › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-how-would-you-set-up-a-pipeline-to-deploy-to-kubernetes-automatically

#### **Interviewer:**

How would you set up a pipeline to deploy to Kubernetes automatically?

#### **Himanshu:**

Either having your CI pipeline directly apply manifests through kubectl after a successful build. Or updating a Git repository that a GitOps controller like ArgoCD watches and reconciles.

The second approach is the more modern recommended pattern given the benefits discussed earlier around drift detection and reduced credential exposure.

#### **Interviewer:**

What would the actual steps look like for the more traditional direct kubectl apply approach?

#### **Himanshu:**

- Building and testing the application image
- Pushing that image to a registry with a proper tag
- Updating the Kubernetes manifest to reference that new tag
- Running kubectl apply against the target cluster

#### **Interviewer:**

Why would a team still choose this direct approach despite GitOps generally being the more recommended modern pattern?

#### **Himanshu:**

Simplicity for a smaller team or project not yet ready to adopt the additional GitOps tooling and workflow change.

It is a reasonable starting point that a team can migrate away from once their actual needs grow to justify GitOps's added capability.

#### **Interviewer:**

Does a direct kubectl apply approach require the CI pipeline to hold broad credentials against the target cluster?

#### **Himanshu:**

Yes it needs credentials with sufficient permission to apply those manifests. Exactly the kind of credential exposure GitOps's pull based model specifically avoids.

This is one of the real practical tradeoffs between the simpler direct approach and the more secure but more involved GitOps pattern.

#### **Interviewer:**

Have you started with a direct kubectl apply pipeline and later migrated to GitOps as your needs grew?

#### **Himanshu:**

Yes an early small project used a direct kubectl apply pipeline since it was simple to set up and our needs at the time did not justify GitOps's added complexity.

As that project grew and drift detection and reduced credential exposure started mattering we migrated to ArgoCD following the pull based GitOps model instead.

That progression felt appropriate. Starting simple and adopting more sophisticated tooling only once real needs justified the added investment.
