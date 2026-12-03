# Byzantine Fault Tolerance

*Master High Level Design › Coordination and Consensus*

Source: https://algorithmxlr8.io/hld/byzantine-fault-tolerance

A group of seven cooperative sugar mills and banks around Sangli shares one ledger of payments to sugarcane farmers. Each member runs its own server and none of them fully trusts the others. A payment is final only when the members agree on it.

The first version used a standard consensus algorithm designed for servers inside one company. It assumed that a server either works correctly or stops. One day a member's server is hacked. It does not stop. It tells half the members that a farmer was paid ₹2 lakh and tells the other half that the same farmer was paid nothing. The algorithm had no defence against a member that lies.

Servers that crash are a solved problem. Servers that lie need a different kind of protocol.

![A traitor commander tells lieutenant 1 to attack and lieutenant 2 to retreat and when they compare notes each sees a conflict but cannot tell who lied so 3 generals with 1 traitor cannot reach a safe agreement](../images/byzantine-fault-tolerance/generals.png)

*The Byzantine Generals problem with one traitor among three*

This topic explains **Byzantine fault tolerance** or BFT. You will learn what makes a fault Byzantine and why tolerating f liars needs at least 3f + 1 nodes. You will also learn how the PBFT protocol works step by step and how modern BFT protocols and blockchains use these ideas and when BFT is worth its cost.

---

## 1. What Is a Byzantine Fault?

A **Byzantine fault** is any arbitrary misbehaviour by a node. The node might lie or send different answers to different peers or corrupt data or follow the protocol only when it suits it. It may be hacked or buggy or deliberately dishonest.

| Fault Type | What the Node Does | Example |
|---|---|---|
| Crash | Stops and sends nothing more | A server loses power |
| Omission | Drops some messages | An overloaded node skips replies |
| Byzantine | Does anything including lying | A hacked node sends conflicting payment records |

Crash faults are the common case inside one company. Byzantine faults matter when participants do not trust each other or when an attacker might control some nodes.

> 💡 **Think of a Panel of Exam Evaluators**
> 
> A university sends each answer sheet to several evaluators. Most are honest. One might be bribed to give wrong marks to one student and correct marks to all the others.
> 
> If the university simply trusted one evaluator the bribed one could change results. Instead it collects marks from several evaluators and accepts a result only when enough of them agree.
> 
> **Byzantine fault tolerance is that rule. Accept a decision only when enough independent members agree that a few liars cannot change it.**

---

## 2. The Byzantine Generals Problem

Leslie Lamport and Robert Shostak and Marshall Pease described the problem in 1982 using a story. Several generals surround a city. They must all attack together or all retreat together. They communicate only by messengers. Some generals may be traitors who send different messages to different generals.

The loyal generals need two things. All loyal generals must reach the same decision. If the commander is loyal they must follow the commander's order.

The paper proved a surprising result. With only spoken messages that can be forged there is no solution unless more than two thirds of the generals are loyal. Three generals with one traitor cannot solve it as the figure shows. Each loyal lieutenant sees conflicting stories and cannot tell whether the commander or the other lieutenant is lying.

---

## 3. Why 3f + 1 Nodes

To tolerate f Byzantine nodes a system needs at least **n = 3f + 1** nodes. The reasoning uses quorums.

1. The system must make progress even when f nodes are silent. So it can wait for at most n − f replies.
2. Among those replies up to f may come from liars. The honest replies must still outnumber the lying ones.
3. With n = 3f + 1 a quorum is 2f + 1 nodes.
4. Any two quorums of 2f + 1 overlap in at least 2(2f + 1) − (3f + 1) = f + 1 nodes.
5. Since at most f nodes lie at least one node in every overlap is honest. That honest node prevents two conflicting decisions.

![Four nodes where node 3 may lie and two quorums of three overlap in nodes 2 and 3 so at least one honest node sees both decisions](../images/byzantine-fault-tolerance/overlap.png)

*Majority style quorums always share an honest node*

| Faults Tolerated | Crash Tolerant Nodes Needed | Byzantine Tolerant Nodes Needed |
|---|---|---|
| 1 | 3 | 4 |
| 2 | 5 | 7 |
| 3 | 7 | 10 |

Crash tolerant protocols such as Raft and Paxos need only 2f + 1 nodes because a crashed node never lies. The overlap of two majorities needs just one node and that node is always truthful.

### 3.1 What Signatures Change

The 1982 paper also studied signed messages. If a traitor cannot forge another general's signature it cannot lie about what someone else said. With signatures the original generals problem becomes solvable even with many traitors. Practical replication protocols still need 3f + 1 nodes because messages can also be delayed and a slow honest node looks the same as a silent liar. Signatures remain essential in every real BFT system so that forged votes are rejected.

### 3.2 Safety and Liveness

BFT protocols make two promises. **Safety** means honest nodes never commit conflicting decisions as long as at most f nodes are faulty. It holds even when the network is slow or messages arrive in a strange order. **Liveness** means the system keeps making progress. It needs the network to behave reasonably for long enough which is the partial synchrony assumption from the **What is a Distributed System?** topic. During a long network disruption a BFT system may pause but it will not record a wrong decision.

---

## 4. Crash Tolerance Versus Byzantine Tolerance

The two families make different assumptions and pay different costs.

| Factor | Crash Fault Tolerant | Byzantine Fault Tolerant |
|---|---|---|
| Assumes | Nodes are honest but may stop | Some nodes may lie |
| Nodes for f faults | 2f + 1 | 3f + 1 |
| Messages per decision | Grows linearly with nodes | Classic protocols grow with the square of nodes |
| Signatures | Not needed | Usually needed so messages cannot be forged |
| Examples | Raft and Paxos and ZooKeeper | PBFT and Tendermint and HotStuff |
| Typical use | Inside one organisation | Across organisations or open networks |

The **Consensus Algorithms Overview** topic covers the crash tolerant family.

---

## 5. How PBFT Works

Practical Byzantine Fault Tolerance or PBFT by Miguel Castro and Barbara Liskov in 1999 was the first BFT protocol fast enough for real systems. It runs with 3f + 1 replicas and one of them acts as the primary.

![A client sends a request then in pre prepare the leader proposes an order then in prepare replicas echo and wait for 2f + 1 then in commit replicas confirm and wait for 2f + 1 and finally the client trusts f + 1 matching answers](../images/byzantine-fault-tolerance/pbft.png)

*The phases of PBFT*

1. **Request:** the client sends a signed request to the primary.
2. **Pre prepare:** the primary assigns a sequence number and sends the request to all replicas.
3. **Prepare:** each replica broadcasts that it accepts this order. A replica moves on when it has matching prepare messages from 2f + 1 replicas including itself.
4. **Commit:** each replica broadcasts a commit. When it has 2f + 1 commits it executes the request.
5. **Reply:** replicas reply to the client. The client accepts the result once f + 1 replicas give the same answer because at least one of them must be honest.

### 5.1 A Lying Primary

If the primary itself is faulty it might stall or send different orders to different replicas. Replicas run a timer for each request. If progress stops they start a **view change** that elects the next replica as primary. The new primary collects proof of what was already prepared so nothing committed is lost.

---

## 6. Modern BFT Protocols

Later protocols kept PBFT's safety and cut its cost.

| Protocol | Key Idea | Used In |
|---|---|---|
| Tendermint | Rounds of proposal and voting with a rotating proposer | Cosmos blockchains |
| HotStuff | Messages flow through a leader so cost grows linearly with nodes | Basis for several blockchain systems |
| Istanbul BFT | PBFT style rounds adapted for Ethereum style chains | Permissioned Ethereum networks |
| SmartBFT | A BFT ordering service | Hyperledger Fabric from version 3.0 |

HotStuff's linear message pattern matters at scale. With 100 nodes an all to all phase needs about 10,000 messages while a leader based phase needs about 200.

---

## 7. Open Networks and Sybil Attacks

Classic BFT assumes a known list of members. In an open network anyone could create thousands of fake identities and outvote honest members. This is a **Sybil attack**.

- **Proof of work:** Bitcoin ties voting power to computing power so fake identities do not help. Agreement is probabilistic and grows stronger as more blocks are added.
- **Proof of stake:** voting power follows locked up money and many proof of stake chains run a BFT protocol among the chosen validators.
- **Permissioned networks:** consortiums like the Sangli mills simply list members by identity so classic BFT applies directly.

---

## 8. Where BFT Matters and Where It Does Not

Whether BFT is worth it depends on who runs the nodes.

| Setting | Need BFT? | Why |
|---|---|---|
| Servers inside one company | Usually no | Nodes are trusted so crash tolerance is enough and cheaper |
| Consortium of companies | Often yes | Members do not fully trust each other |
| Public blockchains | Yes | Anyone may join including attackers |
| Aircraft and spacecraft control | Yes | Faulty hardware can give wrong readings so redundant computers vote |

Inside one company most corruption is accidental such as a bad disk. Checksums and validation catch it far more cheaply than full BFT. The **Checksums** topic covers the details.

---

## 9. Evidence and Accountability

Signed messages give BFT systems a useful side effect. A node that sends two conflicting signed votes for the same step has produced proof of its own misbehaviour. Anyone can check the two signatures.

- **Consortiums:** the evidence justifies removing a member or taking legal action.
- **Proof of stake chains:** a validator caught voting twice loses part of its locked stake. This is called slashing.
- **Audits:** the full signed history shows exactly who approved each record.

Test BFT systems the way they will be attacked. Inject nodes that send conflicting votes or stay silent or delay messages. Verify that honest nodes never disagree and that a bad leader is replaced.

---

## 10. The Costs

BFT is expensive. Choose it only when the threat is real.

- **More nodes:** 3f + 1 instead of 2f + 1.
- **More messages:** classic protocols send messages from every node to every other node.
- **Cryptography:** signing and verifying every message costs CPU.
- **Latency:** several rounds of voting before a decision.
- **Independence matters:** if every node runs the same software one bug can make all of them fail the same way. Diversity of implementations and operators adds real protection.

---

## 11. A Worked Example

The Sangli consortium has 7 members. Each runs one node of a PBFT style ledger.

> 💡 **Dry Run**
> 
> - **Faults tolerated:** with n = 7 the formula n ≥ 3f + 1 gives f = 2. Two members can lie or fail and the ledger stays correct.
> - **Quorum size:** 2f + 1 = 5 members must agree in each phase.
> - **The hacked member:** it sends conflicting payment records. It can gather at most its own vote plus one other faulty node so it never reaches 5 and the false record is never committed.
> - **Message count:** each of the prepare and commit phases sends about 7 × 6 = 42 messages. A decision takes roughly 90 messages compared with about 12 for a crash tolerant protocol with the same nodes.
> - **Latency:** members are in nearby towns with about 10 ms between them. Three rounds of messages make a decision in about 30 to 50 ms which is fine for payment records.
> - **Detection:** conflicting signed messages from the hacked node are proof of misbehaviour. The consortium removes that member.

| Measure | Crash Tolerant Protocol | BFT Protocol |
|---|---|---|
| Nodes for 2 faults | 5 | 7 |
| Survives a lying member | No | Yes |
| Messages per decision with 7 nodes | About 12 | About 90 |
| Proof of who lied | None | Signed conflicting messages |

---

## 12. Common Mistakes

BFT is easy to misapply.

- **Using crash tolerant consensus between untrusting parties:** one dishonest member can corrupt the record.
- **Using BFT inside one trusted company:** paying a large cost for a threat that does not exist.
- **Too few nodes:** 3 nodes cannot tolerate even one Byzantine fault.
- **Unsigned messages:** forged messages break the protocol's guarantees.
- **Identical software everywhere:** one shared bug acts like many faulty nodes at once.
- **Open membership without Sybil protection:** attackers simply create more identities.

---

## 13. Questions Interviewers Ask

BFT comes up in blockchain and consortium designs and in distributed systems theory questions. These answers cover the usual follow ups.

- **What is a Byzantine fault?** Arbitrary misbehaviour including lying and sending conflicting messages.
- **How many nodes do you need?** At least 3f + 1 to tolerate f Byzantine nodes.
- **Why 3f + 1 and not 2f + 1?** Two quorums of 2f + 1 then overlap in f + 1 nodes so at least one honest node sees both.
- **How does PBFT work?** Pre prepare then prepare then commit with 2f + 1 matching messages per phase and view changes for a bad primary.
- **Why not use BFT everywhere?** It needs more nodes and messages and cryptography. Trusted environments only need crash tolerance.
- **How do public blockchains handle fake identities?** Proof of work or proof of stake ties voting power to a scarce resource.

> **Golden Rule**
> 
> Use crash tolerance among parties that trust each other and Byzantine tolerance among parties that do not. To survive f liars you need 3f + 1 members and agreement from 2f + 1 of them.

---

## 14. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Byzantine fault | A node that may lie or act arbitrarily |
| Generals problem | Lamport and Shostak and Pease in 1982 |
| Nodes needed | 3f + 1 for f liars |
| Quorum | 2f + 1 so any two overlap in f + 1 |
| Crash tolerance | 2f + 1 nodes as in Raft and Paxos |
| PBFT | Pre prepare and prepare and commit by Castro and Liskov in 1999 |
| Client rule | Trust f + 1 matching replies |
| View change | Replace a faulty primary |
| Modern BFT | Tendermint and HotStuff and SmartBFT |
| Sybil defence | Proof of work or proof of stake or known members |
