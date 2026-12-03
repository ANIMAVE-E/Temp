# What is etcd's role in cluster high availability

*Kubernetes › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-etcds-role-in-cluster-high-availability

#### **Interviewer:**

What is etcd's actual role in cluster high availability?

#### **Himanshu:**

Etcd itself runs as a clustered quorum based system so it can survive losing individual members.

A healthy etcd quorum is required for the rest of the control plane to keep functioning at all.

#### **Interviewer:**

How does etcd's quorum requirement work in practice for surviving node failures?

#### **Himanshu:**

It uses the Raft consensus algorithm which requires a majority of members to agree before any write is considered committed.

A cluster of three etcd members can survive losing one and still have quorum. A cluster of five can survive losing two.

#### **Interviewer:**

Why would running just a single etcd instance rather than a proper quorum be a serious risk for a production cluster?

#### **Himanshu:**

- A single instance has no redundancy at all if that one machine fails
- Losing it means losing the entire cluster's state with no failover possible
- This is why production grade Kubernetes clusters almost always run etcd across at least three dedicated nodes

#### **Interviewer:**

Does adding more etcd members always improve availability without any real tradeoff?

#### **Himanshu:**

No there is a tradeoff. More members means more network round trips needed to reach quorum on every single write.

Most production clusters settle on three or five members specifically because that balances real fault tolerance against write latency reasonably well.

#### **Interviewer:**

Have you had to reason carefully about etcd's quorum sizing for a real cluster you managed?

#### **Himanshu:**

Yes for a self managed cluster we specifically chose five etcd members spread across separate availability zones rather than the minimum of three.

That gave us tolerance for losing an entire zone and still keeping quorum which mattered a lot more to us than the small extra write latency it added.

On managed cloud Kubernetes this decision is made for you which is honestly one less thing to worry about when choosing a managed control plane.
