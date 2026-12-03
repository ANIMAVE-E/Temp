# CAP Theorem

*Database Design › Distributed Database Concepts*

Source: https://algorithmxlr8.io/database-design/cap-theorem

Once data lives on many machines the network between them can fail. Each node must then either refuse requests to stay correct or answer with what it has.

![A partition forces each node to choose between consistency and availability](../images/cap-theorem/overview.png)

*A partition makes every node pick a side.*

You will learn what CAP really says and then PACELC and the consistency models and how to choose per feature.

---

## 1. Understanding the Words

Three letters carry this lesson.

- **Consistency (C):** Every read sees the latest write or gets an error.
- **Availability (A):** Every request to a live node gets an answer that may be stale.
- **Partition tolerance (P):** The system keeps running when a network cut splits the nodes.

The C in CAP is not the C in ACID from the ACID Properties lesson. There it means constraints hold while here it means nodes agree on the latest value.

> 💡 **Think of It Like This**
> 
> Two clerks at opposite gates of a town fair sell seats for one giant wheel and share the count by phone. The signal drops. Each can stop selling or keep selling and settle the count later.
> 
> **The clerks are nodes and the dropped signal is the partition. Stopping is choosing consistency. Selling on is choosing availability.**

---

## 2. The Real Choice Is C or A

The common myth says a database can pick any two of the three letters.

Networks fail anyway so P is not optional. The real question is what happens during a partition. You give up C or A for that moment and with a healthy network you get both.

- **CP**: A single leader database refuses writes on the minority side. Users see errors but never conflicting data.
- **AP**: Dynamo style stores accept writes on both sides and merge the conflicts after the cut heals.

> **Golden Rule**
> 
> Golden Rule: CAP is a choice made during a partition and not a label you pick once.

---

## 3. PACELC and Consistency Models

CAP only covers failures. PACELC says with a Partition choose A or C. Else choose Latency or Consistency.

![PACELC splits the trade off into partition time and normal time](../images/cap-theorem/pacelc.png)

*Even a healthy cluster trades speed for agreement.*

Waiting for every replica is consistent but slow. Reading the nearest replica is fast but may be stale because of replica lag from the Database Replication lesson.

| Model | What the reader is promised |
|---|---|
| Strong (linearizable) | Every read sees the latest write as if there were one copy |
| Read your writes | You always see your own changes |
| Causal | If one write caused another everyone sees them in that order |
| Eventual | Replicas agree once writes stop and reads may be stale until then |

---

## 4. Choosing Per Feature

Ask what a stale or lost write costs for each feature.

| Feature | Choice | Why |
|---|---|---|
| Payments | Consistency | A lost payment is real money |
| Stock counts | Consistency | Overselling the last unit breaks orders |
| Likes | Eventual | A count off by two hurts nobody |
| View counters | Eventual | Speed matters more than exact numbers |

---

## 5. A Real Story: The Oversold Dal Bags

A dal mill in Udgir sells 30 kg bags to grocers through an app.

> 💡 **Step by Step**
> 
> - Owner Vedika Ambekar found 40 orders for bags she did not have after a festival sale.
> - Developer Sohan Nagargoje found both data centres kept selling during a network cut.
> - He moved stock and payments to a single leader database.
> - Likes stayed on the fast eventual store.

---

## 6. CP and AP in Plain JavaScript

Two nodes start with 5 bags and each mode tries a sale on both sides of a partition.

The code needs Node.js 18 or newer. No packages are needed.

```js
function makeCluster(mode) {
  const nodes = {
    A: { side: "majority", stock: 5, ts: 100 },
    B: { side: "minority", stock: 5, ts: 100 },
  };
  let partitioned = false;
  let sold = 0;
  const peer = (name) => (name === "A" ? nodes.B : nodes.A);
  return {
    partition() {
      partitioned = true;
      console.log(`${mode}: network partition between A and B`);
    },
    sell(name, qty, ts) {
      const node = nodes[name];
      if (partitioned && mode === "CP" && node.side === "minority") {
        console.log(`${mode}: sell ${qty} on ${name} refused because ${name} has no majority`);
        return;
      }
      node.stock -= qty;
      sold += qty;
      node.ts = ts;
      if (!partitioned) Object.assign(peer(name), { stock: node.stock, ts });
      console.log(`${mode}: sell ${qty} on ${name} accepted and ${name} now shows stock ${node.stock}`);
    },
    heal() {
      partitioned = false;
      const { A, B } = nodes;
      console.log(`${mode}: partition healed with A = ${A.stock} at ts ${A.ts} and B = ${B.stock} at ts ${B.ts}`);
      const winner = A.ts >= B.ts ? A : B;
      if (mode === "CP") console.log(`${mode}: B copies the newer value from A and stock = ${winner.stock}`);
      else console.log(`${mode}: conflict resolved by last write wins and stock = ${winner.stock}`);
      console.log(`${mode}: total sold is ${sold} so the true stock is ${5 - sold} and the store shows ${winner.stock}`);
      A.stock = B.stock = winner.stock;
      A.ts = B.ts = winner.ts;
    },
  };
}

for (const mode of ["CP", "AP"]) {
  const cluster = makeCluster(mode);
  cluster.partition();
  cluster.sell("A", 1, 101);
  cluster.sell("B", 2, 102);
  cluster.heal();
}
```

Save the file as cap-theorem.mjs and run `node cap-theorem.mjs` in a terminal.

```plaintext
CP: network partition between A and B
CP: sell 1 on A accepted and A now shows stock 4
CP: sell 2 on B refused because B has no majority
CP: partition healed with A = 4 at ts 101 and B = 5 at ts 100
CP: B copies the newer value from A and stock = 4
CP: total sold is 1 so the true stock is 4 and the store shows 4
AP: network partition between A and B
AP: sell 1 on A accepted and A now shows stock 4
AP: sell 2 on B accepted and B now shows stock 3
AP: partition healed with A = 4 at ts 101 and B = 3 at ts 102
AP: conflict resolved by last write wins and stock = 3
AP: total sold is 3 so the true stock is 2 and the store shows 3
```

Here is what each part of the code does.

1. **makeCluster** builds nodes A and B with A on the majority side.
2. **sell** refuses a minority write in CP mode and accepts every write in AP mode.
3. **heal** keeps the value with the higher timestamp.
4. The last line compares true stock with shown stock.

![CP refuses the minority sale while AP accepts it and then loses one sale in the merge](../images/cap-theorem/result.png)

*Last write wins silently dropped a sale.*

CP refused a sale but kept the count right. AP served both buyers and then showed 3 bags when only 2 remain.

Try these changes yourself.

1. Swap the timestamps and see which sale survives.
2. Merge by adding both decrements instead of last write wins.
3. Give node B the majority and rerun CP mode.

---

## 7. Interview Questions

These come up most.

| Question | Short Answer |
|---|---|
| Why is pick two of three wrong? | Partitions happen anyway so the only choice is C or A during one. |
| What does PACELC add? | Without a partition you still trade latency against consistency. |
| Which features need strong consistency? | Payments and stock counts. |

---

## 8. Quick Revision

The lesson in five lines.

- During a partition a node refuses requests or answers with stale data.
- P is not optional so the real choice is C or A.
- PACELC adds latency against consistency when the network is fine.
- Strong and read your writes and causal and eventual are the main models.
- Choose per feature by the cost of a stale or lost write.

The next lesson **Saga Pattern** keeps a business action correct across services without one global transaction.
