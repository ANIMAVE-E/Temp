# What is the difference between CNI plugins like Calico and Flannel

*Kubernetes › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-the-difference-between-cni-plugins-like-calico-and-flannel

#### **Interviewer:**

What is the actual difference between CNI plugins like Calico and Flannel?

#### **Himanshu:**

Flannel is a simple overlay network plugin focused mainly on basic Pod to Pod connectivity.

Calico supports that same connectivity but adds real NetworkPolicy enforcement and more advanced routing options on top.

#### **Interviewer:**

Why would a team ever choose the simpler Flannel option if Calico offers strictly more capability?

#### **Himanshu:**

Because simplicity itself is a real advantage for a small cluster that does not need advanced network policy enforcement.

Fewer moving parts means less to troubleshoot when something does eventually go wrong with cluster networking.

#### **Interviewer:**

What would break if a team assumed NetworkPolicy was being enforced while running plain Flannel?

#### **Himanshu:**

- NetworkPolicy objects would be accepted by the API server without error
- Flannel on its own does not enforce those rules at the network level
- Traffic the team believed was blocked would still flow freely between Pods

#### **Interviewer:**

Do Calico and Flannel differ in how they route traffic between nodes under the hood?

#### **Himanshu:**

Yes Flannel typically uses a simple overlay network encapsulating traffic between nodes.

Calico can use that same style of overlay or route traffic natively without encapsulation depending on configuration. Which can matter for performance at larger scale.

#### **Interviewer:**

Have you had to choose between these two or a similar pair of CNI plugins for a real cluster?

#### **Himanshu:**

Yes an early small internal cluster ran Flannel just fine since it never needed policy enforcement.

Once that same cluster started hosting sensitive workloads we migrated to Calico specifically to get real NetworkPolicy enforcement that Flannel had never provided.

That migration was the direct trigger for us finally being able to implement the network segmentation our security requirements had been asking for all along.
