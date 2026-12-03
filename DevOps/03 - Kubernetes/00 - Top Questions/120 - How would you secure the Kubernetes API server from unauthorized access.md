# How would you secure the Kubernetes API server from unauthorized access

*Kubernetes › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-how-would-you-secure-the-kubernetes-api-server-from-unauthorized-access

#### **Interviewer:**

How would you secure the Kubernetes API server from unauthorized access?

#### **Himanshu:**

Layering strong authentication proper RBAC authorization and network level restrictions on who can even reach it at all.

No single control is enough on its own. It needs to be defense in depth across several layers.

#### **Interviewer:**

What are the actual concrete controls that together make up that defense in depth for the API server?

#### **Himanshu:**

- Strong authentication through client certificates or an identity provider rather than static tokens
- RBAC scoped tightly to exactly what each identity needs
- Network policies or firewall rules restricting which networks can even reach the API server endpoint
- Audit logging so any suspicious access attempt is recorded and reviewable later

#### **Interviewer:**

Why would restricting network access to the API server matter if RBAC already properly controls what an authenticated identity can do?

#### **Himanshu:**

Because RBAC only protects you after authentication succeeds. It does nothing to stop someone from even attempting to authenticate in the first place.

Restricting network reachability adds a separate layer that limits the attack surface before authentication even becomes relevant at all.

#### **Interviewer:**

What is a common real world mistake teams make that weakens API server security despite having RBAC in place?

#### **Himanshu:**

Leaving the API server publicly reachable on the internet without any network restriction. Relying entirely on authentication and RBAC to be the only line of defense.

That approach works until a credential leaks or a vulnerability in the authentication path is discovered. At which point the lack of network restriction becomes a real liability.

#### **Interviewer:**

Have you tightened API server access for a real cluster and what specific gap did you close?

#### **Himanshu:**

Yes we found our API server endpoint was reachable from the public internet with no network restriction beyond authentication.

We restricted it to only be reachable from our corporate VPN and CI pipeline IP ranges which closed a real exposure without breaking any legitimate access our team needed.

That change alone would have prevented a whole category of credential based attacks that authentication and RBAC alone could not have fully protected against.
