# What is the difference between a CRD and a built in Kubernetes resource

*Kubernetes › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-the-difference-between-a-crd-and-a-built-in-kubernetes-resource

#### **Interviewer:**

What is the actual difference between a CRD and a built in Kubernetes resource?

#### **Himanshu:**

A built in resource like a Pod or a Deployment ships as part of core Kubernetes itself with dedicated controller logic already built in.

A CRD is a resource type someone else defined and extended the API with. Its behavior comes entirely from a separately deployed controller. Usually an Operator.

#### **Interviewer:**

Does a CRD behave identically to a built in resource from kubectl's point of view?

#### **Himanshu:**

Largely yes. You can kubectl get kubectl describe and kubectl apply against a custom resource exactly the same way as a built in one.

The API server treats both the same way structurally once the CRD is registered. The real difference is entirely about who wrote the reconciliation logic behind it.

#### **Interviewer:**

What happens if a CRD is deleted while custom resources of that type still exist in the cluster?

#### **Himanshu:**

- By default deleting the CRD also deletes every custom resource instance of that type
- Any Operator managing real infrastructure behind those resources may not clean that infrastructure up automatically
- This can leave orphaned real world resources behind if the Operator was not designed to handle that case

#### **Interviewer:**

Why does that orphaning risk matter more for a CRD than it would for deleting a built in resource type?

#### **Himanshu:**

Because built in resource types are never deleted from the cluster at all. That risk simply does not exist for them.

CRDs can be removed by an administrator which makes understanding this cleanup behavior a real operational concern before doing so.

#### **Interviewer:**

Have you had to think carefully about this before removing a CRD from a real cluster?

#### **Himanshu:**

Yes before decommissioning an old database Operator we had to check whether removing its CRD would leave the underlying cloud database instances still running and unmanaged.

We manually verified and cleaned up the actual infrastructure first before removing the CRD itself to avoid leaving anything orphaned and forgotten.

It was a good reminder that CRDs backed by real external infrastructure need careful decommissioning. Not just a quick kubectl delete.
