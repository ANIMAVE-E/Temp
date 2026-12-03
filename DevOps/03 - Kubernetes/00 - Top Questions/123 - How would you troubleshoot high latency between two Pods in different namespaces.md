# How would you troubleshoot high latency between two Pods in different namespaces

*Kubernetes › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-how-would-you-troubleshoot-high-latency-between-two-pods-in-different-namespaces

#### **Interviewer:**

How would you troubleshoot high latency between two Pods sitting in different namespaces?

#### **Himanshu:**

Start by checking whether the latency is network related or happening inside one of the applications themselves.

A quick way to isolate that is measuring raw connection latency directly between the two Pod IPs rather than going through any Service or application layer at all.

#### **Interviewer:**

What are some actual network layer causes that could explain elevated latency between two Pods?

#### **Himanshu:**

- The Pods landing in different availability zones adding real cross zone network latency
- A NetworkPolicy causing extra processing overhead on every packet
- CNI plugin encapsulation overhead if traffic is going through an overlay network
- Node level resource pressure on the CPU handling network processing

#### **Interviewer:**

If raw connection latency looks fine but the application level request still feels slow what would you check next?

#### **Himanshu:**

At that point the problem is very likely inside the application itself. Not the network at all.

Things like slow downstream dependency calls or serialization overhead belong to the application layer and would not show up in a raw network level latency test.

#### **Interviewer:**

Does the specific Kubernetes network layer you check change depending on whether the two Pods share a node or not?

#### **Himanshu:**

Somewhat. Pods on the same node avoid cross node network hops entirely which usually rules out a whole category of network causes.

Once Pods are on different nodes you have to consider the full path including the CNI plugin the underlying physical network and potentially cross zone latency as well.

#### **Interviewer:**

Have you diagnosed a real cross namespace latency issue down to its actual root cause?

#### **Himanshu:**

Yes two services communicating across namespaces showed noticeably higher latency than expected for what should have been a simple internal call.

Testing raw Pod to Pod latency directly showed it was fine which ruled out the network and pointed us at a slow downstream database call inside one of the services instead.

That process of isolating network from application layer saved us from wasting time investigating network configuration that was never the real problem.
