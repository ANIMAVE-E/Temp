# What is an admission controller and what role does it play

*Kubernetes › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-an-admission-controller-and-what-role-does-it-play

#### **Interviewer:**

What is an admission controller and what role does it play?

#### **Himanshu:**

Code that intercepts requests to the API server after authentication and authorization but before the object is persisted.

It can validate reject or even modify the request as it passes through.

#### **Interviewer:**

Where exactly does an admission controller sit in the overall request flow through the API server?

#### **Himanshu:**

- Authentication happens first to confirm who is making the request
- Authorization happens next to confirm they are allowed to perform that action
- Admission control happens last as a final check or transformation before the object is stored

#### **Interviewer:**

What are some concrete built in admission controllers that ship with Kubernetes itself?

#### **Himanshu:**

Things like the ResourceQuota controller enforcing namespace limits and the Pod Security Admission controller enforcing security standards.

These built in ones cover common needs. Anything more custom is usually handled through a dynamically configured webhook instead.

#### **Interviewer:**

Why would a team need a custom admission controller beyond what ships built in with Kubernetes?

#### **Himanshu:**

For enforcing organization specific rules that no built in controller was ever designed to handle.

Something like requiring every Deployment to have a specific label identifying its owning team is a common custom requirement no built in controller covers.

#### **Interviewer:**

Have you built or configured a custom admission controller for a real organizational requirement?

#### **Himanshu:**

Yes we deployed a policy engine as a webhook based admission controller to require every namespace have an owner label before any resource could be created in it.

It caught several attempts to create resources without that label almost immediately after rolling it out. Something manual review had been missing consistently for a long time.

That single small rule improved our ability to trace ownership during incidents where we needed to quickly find who was responsible for a given workload.
