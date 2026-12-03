# What is Pod Security Admission and how does it enforce security standards in Kubernetes

*Security (DevSecOps) › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-what-is-pod-security-admission-and-how-does-it-enforce-security-standards-in-kubernetes

#### **Interviewer:**

What is Pod Security Admission and how does it enforce security standards in Kubernetes?

#### **Himanshu:**

It is a built in Kubernetes mechanism enforcing predefined security standards at the namespace level.

A namespace gets labeled with a specific standard and Pods violating that standard get rejected automatically.

#### **Interviewer:**

Why would enforcing this at the namespace level be more practical than configuring each Pod individually?

#### **Himanshu:**

- A namespace label applies consistently to every Pod created within it going forward
- Teams do not need to remember to configure security settings for each individual Pod manually
- That consistency scales far better than relying on per Pod configuration discipline

#### **Interviewer:**

What levels of strictness does Pod Security Admission typically support for different namespaces?

#### **Himanshu:**

Predefined levels ranging from a permissive baseline up to a fully restricted standard for the most sensitive workloads.

Applying different levels to different namespaces lets strictness match the actual sensitivity of what runs there.

#### **Interviewer:**

Would you apply the strictest level to every single namespace in a cluster regardless of workload?

#### **Himanshu:**

Not necessarily since an overly strict setting could break a legitimate workload with real unusual requirements.

Matching the level to each namespace's actual needs avoids unnecessary friction while still closing real gaps elsewhere.

#### **Interviewer:**

Have you used Pod Security Admission to enforce standards on a real cluster and did it prevent a real issue?

#### **Himanshu:**

Yes applying a restricted standard to our most sensitive namespace blocked a Pod requesting unnecessary elevated privileges.

That automatic rejection happened before anyone needed to manually review the manifest for that specific setting.

It reinforced why built in enforcement mechanisms matter more than relying purely on manual review discipline.
