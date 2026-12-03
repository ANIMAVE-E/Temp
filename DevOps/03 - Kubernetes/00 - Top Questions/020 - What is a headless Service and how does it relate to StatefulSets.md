# What is a headless Service and how does it relate to StatefulSets

*Kubernetes › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-a-headless-service-and-how-does-it-relate-to-statefulsets

#### **Interviewer:**

What is a headless Service and how does it relate to StatefulSets?

#### **Himanshu:**

A Service created with clusterIP set to None. It skips the usual virtual IP and load balancing behavior entirely.

StatefulSets use one to give each of their Pods its own directly resolvable DNS entry.

#### **Interviewer:**

What happens differently when you query DNS against a headless Service compared to a normal one?

#### **Himanshu:**

A normal Service's DNS name resolves to one single virtual IP that gets load balanced across backing Pods.

A headless Service's DNS name resolves directly to the list of individual Pod IPs behind it instead.

#### **Interviewer:**

Why would a StatefulSet want that individual Pod level resolution rather than simple load balancing?

#### **Himanshu:**

- StatefulSet Pods often need to talk to a specific peer rather than any random replica
- Load balancing across replicas would defeat the purpose of stable per Pod identity
- Clients like database drivers frequently need the full list of nodes rather than one balanced endpoint

#### **Interviewer:**

Does a headless Service still handle regular service discovery for cases where load balancing is wanted?

#### **Himanshu:**

Not on its own since it deliberately skips that virtual IP layer entirely.

If a StatefulSet's workload also needs a normal load balanced entrypoint a separate regular Service pointing at the same Pods is usually added alongside the headless one.

#### **Interviewer:**

Have you configured a headless Service for a real StatefulSet workload?

#### **Himanshu:**

Yes for our self managed Kafka cluster each broker Pod needed to be individually addressable by other brokers for replication traffic.

The headless Service gave us that direct per broker DNS resolution while a separate regular Service handled client connections that just needed any healthy broker.

Splitting those two concerns into separate Service objects kept both use cases clean without either one compromising the other.
