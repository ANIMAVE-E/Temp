# What is the difference between push based and pull based deployment in GitOps

*CI/CD › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-is-the-difference-between-push-based-and-pull-based-deployment-in-gitops

#### **Interviewer:**

What is the actual difference between push based and pull based deployment in GitOps?

#### **Himanshu:**

Push based means a CI pipeline actively pushes changes out to the target environment.

Pull based means a controller running inside the target environment actively watches Git and pulls changes in on its own. The more common approach in true GitOps.

#### **Interviewer:**

Why is pull based considered the more GitOps approach compared to push based?

#### **Himanshu:**

- The controller lives inside the target environment with direct access to apply changes
- No external credentials need to be granted to a CI pipeline to reach into that environment
- The controller can continuously reconcile rather than only reacting to a specific push event

#### **Interviewer:**

Why does that point about not needing external credentials matter for security?

#### **Himanshu:**

Because a push based CI pipeline needs credentials with write access to your production environment. A real credential that could be compromised or misused.

Pull based flips that entirely. The controller inside the environment only needs read access to Git. Reducing what a compromised CI pipeline could do.

#### **Interviewer:**

Does pull based deployment mean CI has zero role in the overall deployment process at all?

#### **Himanshu:**

No CI still builds tests and updates Git with the new desired state. It just stops there rather than reaching into the environment itself.

The pull based controller then takes over from that point. Applying what CI has already committed to Git.

#### **Interviewer:**

Have you migrated from a push based to a pull based deployment model and what security benefit did it deliver?

#### **Himanshu:**

Yes our previous push based pipeline held broad credentials with write access to our production cluster which had always felt like a real risk.

Migrating to a pull based GitOps controller meant our CI pipeline no longer needed any of those broad production credentials at all. Only needing to update Git which it already had access to.

That change reduced our real attack surface since a compromised CI pipeline could no longer directly reach into and modify our production environment.
