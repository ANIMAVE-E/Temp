# What is the control plane in Kubernetes and what components make it up

*Kubernetes › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-the-control-plane-in-kubernetes-and-what-components-make-it-up

#### **Interviewer:**

What is the control plane in Kubernetes and what components make it up?

#### **Himanshu:**

The set of components responsible for the overall cluster state and decision making rather than running application workloads.

It includes the API server the scheduler the controller manager and etcd.

#### **Interviewer:**

Can you describe what each of those specific components is responsible for?

#### **Himanshu:**

- The API server exposes the Kubernetes API and is the entry point for every request
- Etcd stores the entire cluster's actual state
- The scheduler decides which node each new Pod should run on
- The controller manager runs the reconciliation loops that keep actual state matching desired state

#### **Interviewer:**

Why does Kubernetes separate these responsibilities into distinct components rather than one single monolithic process?

#### **Himanshu:**

Because each one can be scaled secured and updated independently based on its own specific needs.

The API server for example can run multiple replicas for availability while etcd has completely different consistency and quorum requirements of its own.

#### **Interviewer:**

What happens to a running cluster's workloads if the entire control plane goes down temporarily?

#### **Himanshu:**

Existing Pods keep running on their nodes since the kubelet on each node continues managing them independently.

What stops working is anything requiring new decisions. New Pods cannot be scheduled and failed Pods will not be automatically rescheduled until the control plane comes back.

#### **Interviewer:**

Have you experienced a control plane outage and seen this behavior firsthand?

#### **Himanshu:**

Yes during a managed cluster's control plane upgrade we briefly lost API server availability for a couple of minutes.

Every existing Pod kept serving traffic completely normally throughout that entire window since the data plane on each node was unaffected.

It was a useful confirmation that the control plane and data plane really are as decoupled in practice as the architecture diagrams always suggest.
