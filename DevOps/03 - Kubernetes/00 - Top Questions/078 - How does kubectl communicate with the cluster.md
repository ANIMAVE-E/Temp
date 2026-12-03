# How does kubectl communicate with the cluster

*Kubernetes › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-how-does-kubectl-communicate-with-the-cluster

#### **Interviewer:**

How does kubectl communicate with the cluster?

#### **Himanshu:**

It sends HTTPS requests directly to the API server based on the current context in your kubeconfig file.

Every kubectl command from get to apply ultimately becomes a REST call against the API server.

#### **Interviewer:**

What information does that kubeconfig file hold that lets kubectl reach the right cluster?

#### **Himanshu:**

- The API server's URL for each cluster kubectl knows about
- Credentials or a reference to a credential provider for authenticating
- The current context selecting which cluster user and namespace to use by default

#### **Interviewer:**

What happens the very first time kubectl authenticates against the API server?

#### **Himanshu:**

It presents whatever credentials the kubeconfig specifies. A client certificate a bearer token or an external auth plugin depending on setup.

The API server validates that identity and then checks its authorization rules before letting the actual command through.

#### **Interviewer:**

Does kubectl talk to any other control plane component directly like etcd or the scheduler?

#### **Himanshu:**

No it only ever talks to the API server. Every other control plane component is completely invisible to kubectl directly.

This is the same centralized access pattern every other client of the cluster follows. Nothing bypasses the API server.

#### **Interviewer:**

Have you had to debug a kubeconfig or authentication issue with kubectl?

#### **Himanshu:**

Yes after a cluster's certificate authority was rotated kubectl started failing with a certificate validation error for everyone still using an old kubeconfig.

Regenerating kubeconfig files against the new certificate authority resolved it for the whole team once we identified that was the root cause.

It was a good reminder that kubectl errors are not always about permissions. Sometimes the connection itself is the actual problem.
