# How does DNS resolution work for Services inside a cluster

*Kubernetes › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-how-does-dns-resolution-work-for-services-inside-a-cluster

#### **Interviewer:**

How does DNS resolution work for Services inside a Kubernetes cluster?

#### **Himanshu:**

Every Service automatically gets a DNS name based on its name and namespace served by the cluster's internal DNS.

A Pod can reach a Service just by using that name rather than needing to know its actual IP address at all.

#### **Interviewer:**

What does that actual DNS name look like and what determines its structure?

#### **Himanshu:**

- The short form is just the Service name when called from within the same namespace
- The fully qualified form adds the namespace and a cluster local domain suffix
- Both forms resolve to the exact same underlying Service

#### **Interviewer:**

What component inside the cluster is responsible for answering these DNS queries?

#### **Himanshu:**

CoreDNS runs as a cluster addon and handles resolving these internal Service names.

Every Pod is configured through its resolv.conf to send DNS queries to CoreDNS by default rather than an external resolver directly.

#### **Interviewer:**

Does a Pod need to know whether it is talking to another Pod in the same namespace or a different one for DNS to work?

#### **Himanshu:**

Not if it uses the fully qualified name including the namespace. That works regardless of which namespace the calling Pod itself lives in.

Using just the short name only works reliably when both the caller and the Service are in the same namespace.

#### **Interviewer:**

Have you run into a real problem caused by using the short DNS name across namespaces?

#### **Himanshu:**

Yes a Pod in one namespace tried reaching a Service using just its short name assuming DNS would somehow figure out the right namespace.

It resolved to a completely different Service that happened to share the same short name in the calling Pod's own namespace instead.

Switching to the fully qualified name including the correct namespace fixed it and became a standard practice for any cross namespace service call after that.
