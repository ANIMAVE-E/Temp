# CAP Theorem

*Master High Level Design › Core System Design Concepts*

Source: https://algorithmxlr8.io/hld/cap-theorem

## 1. What the CAP Theorem Actually Says

In a distributed system something will eventually go wrong: a network cable gets cut, a switch drops packets, a server crashes mid-request. The CAP theorem, stated by Eric Brewer in 2000, tells you exactly what you have to give up the moment that happens, and forces you to make that choice consciously ahead of time instead of discovering it during an outage.

![A distributed system can genuinely promise at most two of these three properties at the same time](../images/cap-theorem/1785272664922-216065218.png)

The theorem says a distributed system can guarantee at most two of three properties simultaneously: Consistency, Availability, and Partition Tolerance.

- Consistency (C): every read returns the most recent write. Once a write completes, every node in the cluster returns that same updated value. If the system cannot guarantee the latest data, it would rather return an error than serve something stale.
- Availability (A): every request that reaches a working node gets a response, even while other nodes have failed. That response might not carry the newest data, but the system keeps answering rather than refusing to serve.
- Partition Tolerance (P): the system keeps functioning even when a network failure prevents some nodes from talking to each other. The cluster may split into isolated groups, but it does not simply stop.

> **A Bit of History**
> 
> Eric Brewer first stated this as a conjecture in a 2000 keynote, based on years of building distributed systems at Inktomi. Seth Gilbert and Nancy Lynch formally proved it two years later in 2002, which is why it is sometimes cited as "Brewer's theorem" and sometimes as the "Gilbert-Lynch proof", both names refer to the same result.

---

## 2. Why Partition Tolerance Is Never Optional

![Because real networks partition eventually, partition tolerance is not a choice you get to opt out of](../images/cap-theorem/1785396026157-665803739.png)

A network partition is any failure that splits nodes into groups that cannot reach each other: a cut fibre line, a misconfigured switch, an entire cloud region going dark. If a system runs on more than one node connected over a network, a partition will happen sooner or later, it is not a rare edge case worth ignoring.

That makes P effectively mandatory for any real multi-node system. The theorem's famous "pick two" framing is a little misleading on its own, in practice the meaningful choice is not really which two of three you want, it is what happens to C and A specifically once a partition actually occurs.

> **The Real Lesson**
> 
> CAP does not mean a system permanently sacrifices one property forever. During normal operation, with no partition happening, a system can offer both consistency and availability at once. The tradeoff only activates the moment a partition actually occurs, it describes behavior in failure mode, not steady state.

![Both properties are available together right up until a partition forces the choice](../images/cap-theorem/1785272668403-804410909.png)

---

## 3. CP Systems: Consistency Over Availability

A CP system prioritizes correctness. The instant it detects a partition, it stops serving requests it cannot be certain about rather than risk returning inconsistent data. A node either returns an error immediately or blocks until the partition heals.

![When a CP system can no longer confirm a replica is caught up, it rejects the request rather than guess](../images/cap-theorem/1785396026910-236876477.png)

Concretely: the primary node loses contact with a replica. It cannot know whether that replica received the latest writes or what state it is actually in. If it kept serving reads or writes anyway, different nodes could end up returning different answers, breaking the consistency guarantee. So instead it returns something like a 503 Service Unavailable or simply times out, guaranteeing that whatever a client does receive is never wrong, even though sometimes it receives nothing at all.

CP systems make sense when correctness is genuinely non-negotiable: distributed locks, leader election, configuration stores, financial ledgers, anywhere returning the wrong answer is strictly worse than returning no answer. ZooKeeper, etcd, and HBase are built this way.

---

## 4. AP Systems: Availability Over Consistency

An AP system prioritizes staying up. When it detects a partition, it keeps serving requests from whichever nodes are reachable, even knowing different nodes might currently disagree, and reconciles the divergence later once the partition heals, a process called eventual consistency.

![A partitioned AP system keeps answering with whatever data it currently has, then reconciles once the partition heals](../images/cap-theorem/1785396026908-807234052.png)

Concretely: a client writes x = 5 to Node A, but a partition hits before that update reaches Node B. A second client then reads from Node B and gets x = 3, the older value, because Node B answers anyway rather than refusing the request. The system stays available throughout, at the cost of some clients temporarily seeing stale data, until the partition heals and the nodes synchronize back to agreement.

AP systems fit anywhere staying up matters more than always showing the freshest value: social feeds, product catalogs, shopping carts, DNS. Being briefly stale is tolerable there; going down is not. Cassandra, DynamoDB, and CouchDB are built this way.

---

## 5. CA Systems: A Special Case, Not a Real Third Option

![CA only survives contact with the real, multi-node, networked world if there is no network to partition in the first place](../images/cap-theorem/1785396026163-877251838.png)

A CA system promises both consistency and availability but gives up partition tolerance, which sounds appealing until you notice what giving up P actually means: it cannot handle a network split at all. The moment a partition occurs, a true CA system has no defined behavior for it.

In practice the only honest CA systems are single-node databases, or clusters where every node genuinely lives on the same machine with zero possibility of a network partition between them. The instant a system spans more than one node connected over a real network, partition tolerance stops being optional, meaning CA was never actually a choice available to it. A traditional single-node RDBMS is the common example, and it stays CA only for as long as it stays single-node.

---

## 6. Real-World Systems and Where They Land

![Well-known systems each make an explicit, deliberate CAP choice rather than trying to dodge it](../images/cap-theorem/1785272675649-663082315.png)

| System | Choice | Why |
|---|---|---|
| ZooKeeper / etcd | CP | Used for leader election and distributed locks, where a wrong answer is worse than a rejected request |
| HBase | CP | Built on HDFS with a single active region server per range, favoring correctness over uptime during a split |
| Cassandra | AP | Tunable, but defaults toward staying available across node failures, tolerating temporary divergence |
| DynamoDB | AP | Designed for always-on availability at massive scale, with eventual consistency as the default read mode |
| CouchDB | AP | Multi-master replication that favors accepting writes everywhere over blocking on a partition |
| Single-node PostgreSQL / MySQL | CA | Only true CA in practice, and only because there is no second node to partition from |

---

## 7. Quorums: Tuning Between CP and AP Instead of Picking One

CP and AP are not the only two settings available, many real systems let you tune the tradeoff per operation using quorums. With N total replicas, a write is confirmed only after W of them acknowledge it, and a read queries R of them and returns the newest value seen.

![Whether reads and writes are guaranteed to overlap comes down to one inequality, W plus R compared against N](../images/cap-theorem/1785272677680-584804146.png)

The key rule is whether W + R > N. When it holds, every possible set of W replicas that accepted a write and every possible set of R replicas a later read queries are guaranteed to share at least one common replica, so that read is mathematically guaranteed to see the latest write, strong consistency without needing every single replica to participate in every operation. When W + R <= N, the read set and write set can miss each other entirely, and a read might return stale data even with no partition happening at all.

![Sliding W and R lets one system behave more like CP or more like AP without changing anything else](../images/cap-theorem/1785272679736-165548335.png)

| Configuration | Behavior | Used By |
|---|---|---|
| W = N, R = 1 | Slowest writes (every replica must ack), fastest, always-consistent reads | Systems where reads vastly outnumber writes |
| W = 1, R = N | Fastest writes, slower reads that must check every replica for the newest value | Write-heavy workloads tolerating slower reads |
| W = majority, R = majority | Balanced latency both ways, tolerates up to floor(N/2) replicas being down | Cassandra's QUORUM level, DynamoDB's tunable consistency |

This is exactly how systems like Cassandra let a single cluster serve both CP-leaning and AP-leaning operations: a critical write can request QUORUM or ALL, while a less critical read can request ONE for lower latency, all on the very same cluster and the very same table, without redeploying anything.

---

## 8. CAP Is Not Binary: The PACELC Extension

CAP only describes what happens during a partition, but partitions are comparatively rare. Daniel Abadi's PACELC extension points out that even with no partition at all, distributed systems still face a tradeoff between latency and consistency on every single write.

![Even with a perfectly healthy network, a distributed write still trades latency against consistency](../images/cap-theorem/1785272681499-325003138.png)

PACELC reads as: if Partition, choose between Availability and Consistency; Else, choose between Latency and Consistency. To write consistently across three nodes, the system waits for all three, or a quorum, to acknowledge before confirming success to the client, and that waiting adds latency proportional to the slowest replica. To answer faster, the system can acknowledge after just one node responds, but if that node fails before the write finishes propagating, the write can be lost.

This tradeoff is constant, it exists on every single write regardless of whether a partition is happening, which is exactly why PACELC is considered a more complete picture than CAP alone for describing a distributed system's day-to-day behavior.

---

## 9. Choosing Between CP and AP in Practice

![The real decision usually comes down to a single question about what a wrong answer costs versus what downtime costs](../images/cap-theorem/1785396026909-225587696.png)

The practical question to ask when designing a new component is simple: is returning wrong or stale data worse than returning no data at all, for this specific piece of functionality? A payments ledger answers yes, emphatically, lean CP. A social media feed answers no, a slightly stale feed beats an error page, lean AP.

> Most real systems do not pick one answer for the entire architecture. A single application commonly runs both: strong consistency for account balances, eventual consistency for a recommendation feed, session-level guarantees for a user's own recent actions. The choice is made per data type and per operation, not once for the whole system.

---

## 10. A Common Mistake: Treating CAP as a Permanent, All-or-Nothing Label

![CAP describes what happens during a partition specifically, not a system's behavior at every moment](../images/cap-theorem/1785272685033-938729948.png)

A frequent misunderstanding is treating a system as simply "a CP system" or "an AP system" as though that were true of every operation, all the time. In reality the CAP tradeoff only kicks in the instant a partition is actually occurring. A database can and usually does serve both consistent and available responses simultaneously during normal, healthy operation, the CP or AP label only describes what it chooses to do once a split actually happens.

A second common mistake is assuming CAP means picking exactly two properties forever, when what it actually constrains is behavior under partition specifically, everything else about a system's design, including its latency and durability tradeoffs, is a separate set of decisions PACELC and other models describe far better than CAP alone.

The example below models the CP-versus-AP tradeoff directly: a tiny replicated key-value store detects a simulated partition, and a CP configuration rejects the write outright while an AP configuration accepts it and marks the affected key as diverged, exactly mirroring the flows in sections 3 and 4 above.

**java**

```java
import java.util.*;

public class Main {
    enum Mode { CP, AP }

    static class ReplicatedStore {
        private final Mode mode;
        private final Map<String, String> primary = new HashMap<>();
        private final Map<String, String> replica = new HashMap<>();
        private boolean partitioned = false;

        ReplicatedStore(Mode mode) {
            this.mode = mode;
        }

        void setPartitioned(boolean value) {
            this.partitioned = value;
        }

        String write(String key, String value) {
            if (partitioned && mode == Mode.CP) {
                return "REJECTED: cannot confirm replica is caught up during partition";
            }
            primary.put(key, value);
            if (!partitioned) {
                replica.put(key, value);
            }
            return partitioned
                ? "ACCEPTED on primary only, replica now stale until partition heals"
                : "ACCEPTED and replicated";
        }

        String readFromReplica(String key) {
            if (partitioned && mode == Mode.CP) {
                return "REJECTED: replica cannot be trusted during partition";
            }
            return replica.getOrDefault(key, "no value");
        }
    }

    public static void main(String[] args) {
        ReplicatedStore cp = new ReplicatedStore(Mode.CP);
        ReplicatedStore ap = new ReplicatedStore(Mode.AP);

        cp.write("x", "3");
        ap.write("x", "3");

        cp.setPartitioned(true);
        ap.setPartitioned(true);

        System.out.println("CP write during partition: " + cp.write("x", "5"));
        System.out.println("CP read from replica during partition: " + cp.readFromReplica("x"));

        System.out.println("AP write during partition: " + ap.write("x", "5"));
        System.out.println("AP read from replica during partition: " + ap.readFromReplica("x"));
    }
}
```

**python**

```python
class Mode:
    CP = "CP"
    AP = "AP"


class ReplicatedStore:
    def __init__(self, mode):
        self.mode = mode
        self.primary = {}
        self.replica = {}
        self.partitioned = False

    def set_partitioned(self, value):
        self.partitioned = value

    def write(self, key, value):
        if self.partitioned and self.mode == Mode.CP:
            return "REJECTED: cannot confirm replica is caught up during partition"
        self.primary[key] = value
        if not self.partitioned:
            self.replica[key] = value
        if self.partitioned:
            return "ACCEPTED on primary only, replica now stale until partition heals"
        return "ACCEPTED and replicated"

    def read_from_replica(self, key):
        if self.partitioned and self.mode == Mode.CP:
            return "REJECTED: replica cannot be trusted during partition"
        return self.replica.get(key, "no value")


def main():
    cp = ReplicatedStore(Mode.CP)
    ap = ReplicatedStore(Mode.AP)

    cp.write("x", "3")
    ap.write("x", "3")

    cp.set_partitioned(True)
    ap.set_partitioned(True)

    print(f"CP write during partition: {cp.write('x', '5')}")
    print(f"CP read from replica during partition: {cp.read_from_replica('x')}")

    print(f"AP write during partition: {ap.write('x', '5')}")
    print(f"AP read from replica during partition: {ap.read_from_replica('x')}")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <unordered_map>
using namespace std;

enum class Mode { CP, AP };

class ReplicatedStore {
public:
    ReplicatedStore(Mode m) : mode(m), partitioned(false) {}

    void setPartitioned(bool value) { partitioned = value; }

    string write(const string& key, const string& value) {
        if (partitioned && mode == Mode::CP) {
            return "REJECTED: cannot confirm replica is caught up during partition";
        }
        primary[key] = value;
        if (!partitioned) {
            replica[key] = value;
        }
        return partitioned
            ? "ACCEPTED on primary only, replica now stale until partition heals"
            : "ACCEPTED and replicated";
    }

    string readFromReplica(const string& key) {
        if (partitioned && mode == Mode::CP) {
            return "REJECTED: replica cannot be trusted during partition";
        }
        auto it = replica.find(key);
        return it == replica.end() ? "no value" : it->second;
    }

private:
    Mode mode;
    unordered_map<string, string> primary;
    unordered_map<string, string> replica;
    bool partitioned;
};

int main() {
    ReplicatedStore cp(Mode::CP);
    ReplicatedStore ap(Mode::AP);

    cp.write("x", "3");
    ap.write("x", "3");

    cp.setPartitioned(true);
    ap.setPartitioned(true);

    cout << "CP write during partition: " << cp.write("x", "5") << endl;
    cout << "CP read from replica during partition: " << cp.readFromReplica("x") << endl;

    cout << "AP write during partition: " << ap.write("x", "5") << endl;
    cout << "AP read from replica during partition: " << ap.readFromReplica("x") << endl;

    return 0;
}
```

---

## 11. ACID vs BASE: Two Philosophies Built on the Same Tradeoff

![Traditional relational databases and large-scale distributed stores answer the CAP tradeoff with opposite defaults](../images/cap-theorem/1785272687103-174736732.png)

Traditional relational databases are built around ACID: Atomicity, Consistency, Isolation, Durability. Every transaction either fully happens or fully does not, and once committed it is guaranteed durable and immediately visible to every subsequent read. This is the CP mindset formalized into a transaction model.

Many large-scale distributed stores instead follow BASE: Basically Available, Soft State, Eventually Consistent. The system stays available above almost everything else, its internal state is allowed to change without an immediate write being the cause (soft state, e.g. TTL expiry or background repair), and it only promises that replicas converge eventually, not immediately. This is the AP mindset formalized.

|  | ACID | BASE |
|---|---|---|
| CAP Lean | CP | AP |
| Guarantee | Immediate, strict correctness | Eventual convergence |
| Typical Use | Banking ledgers, order processing, inventory counts | Social feeds, product catalogs, activity logs |
| Example Systems | PostgreSQL, MySQL, Spanner | Cassandra, DynamoDB, CouchDB |

Neither is universally "better", they are simply the two ends of the same CAP tradeoff turned into a concrete transaction model, which is exactly why the same application commonly uses ACID for its financial data and BASE for its high-volume, less critical data, echoing the mix-and-match pattern from section 9.

---

## 12. CAP Across Regions: A Real Multi-Region Pattern

![A common real architecture applies CP inside a region and AP across regions, rather than picking one label globally](../images/cap-theorem/1785272688940-811177382.png)

A global application commonly runs strongly consistent, CP-style replication within a single region, since the network between nodes in the same data center rarely partitions and the latency cost of a quorum write is small. Across regions, however, replication is typically asynchronous and AP-style, because forcing every write to wait for acknowledgment from a data center on another continent would add hundreds of milliseconds to every single request.

This is exactly how systems like DynamoDB Global Tables or Cosmos DB's multi-region writes work in practice: strong consistency is achievable and cheap locally, and the CAP tradeoff is deliberately pushed out to the cross-region boundary instead, where a brief, geography-driven inconsistency window is an acceptable cost for keeping every region independently available even if another region goes dark entirely.

> **Where the CAP Choice Actually Lives**
> 
> In a well-designed multi-region system, the meaningful CAP decision usually is not "CP or AP for this whole application", it is "where exactly is the partition boundary, and what happens on each side of it".

---

## 13. Worked Example 1: A Ride-Sharing App

A ride-sharing app needs a distributed lock to make sure two drivers never get assigned the same ride request at once. It uses a CP-style coordination service like etcd or ZooKeeper for that specific lock, if a partition happens mid-assignment, the system would rather briefly refuse new assignments than risk double-booking a ride.

The same app's driver location feed, shown on a rider's map, uses an AP-style store. If a partition briefly delays a location update, the rider seeing a driver's position from three seconds ago is a minor inconvenience, not a correctness problem, so availability wins there instead.

This single application therefore makes two different CAP choices for two different pieces of data, exactly the mix-and-match pattern from section 9, rather than picking one label for the whole system.

---

## 14. Worked Example 2: An E-Commerce Checkout

An online store's inventory count for a popular item uses a quorum-tuned CP configuration, W = majority and R = majority out of 3 replicas. During checkout, decrementing stock must never let two customers both buy the last unit, so the write path deliberately accepts the extra latency of waiting for a majority acknowledgment.

The same store's product recommendation section, "customers who bought this also bought", reads from an AP-style analytics store updated on a delay. If that data is a few minutes stale, nobody notices or cares, and the recommendation service staying up during a partition matters far more than it being perfectly current.

Order history shown to the logged-in customer uses read-your-writes style routing, covered in depth in the next topic, so a customer who just placed an order always sees it immediately in their own history, even while other parts of the system are still eventually consistent.

---

## 15. Worked Example 3: A Multiplayer Game Leaderboard

A real-time multiplayer game's global leaderboard reads and writes constantly as millions of matches finish every hour. It runs AP, backed by an eventually consistent store, because a leaderboard rank being a few seconds behind the very latest match result is invisible to players, and the leaderboard staying available during a regional network blip matters far more than it being instantly perfect.

The same game's in-match state, whether a player actually collected a specific item before an opponent did, cannot tolerate that same looseness, a wrong answer there is a cheating complaint waiting to happen. That state is kept on a single authoritative game server per match instead, sidestepping the CAP tradeoff entirely for the duration of that match by simply not distributing the decision across multiple nodes at all.

---

## Common Mistakes

- Treating CAP as describing a system's behavior at all times, when it only describes what happens specifically during a partition
- Assuming CA is a real, achievable option for any system spanning more than one node over a real network
- Picking a single CP-or-AP label for an entire application instead of making the choice per data type and per operation
- Forgetting PACELC: even with zero partitions, every consistent write still pays a latency cost proportional to how many replicas must acknowledge it
- Assuming a quorum setup with W + R > N eliminates partitions as a concern entirely, it only guarantees read/write overlap when enough replicas are actually reachable to form a quorum in the first place

---

## Practice

For a food delivery app, decide whether each of the following should lean CP or AP, and justify the choice: the payment charge itself, the live map showing the courier's location, the restaurant's menu and prices, and a distributed lock preventing two couriers from being assigned the same order.

Then explain, in your own words, why a system can offer both consistency and availability during normal operation, and exactly what changes the instant a real network partition begins.

With N = 5 replicas, pick a W and R that satisfy W + R > N, then pick a different W and R that do not, and explain concretely what could go wrong for a reader in the second case that cannot happen in the first.

---

## Key Takeaways

The CAP theorem says a distributed system can guarantee at most two of Consistency, Availability, and Partition Tolerance at once. Because real networks eventually partition, Partition Tolerance is effectively mandatory for any multi-node system, which means the meaningful choice in practice is between Consistency and Availability specifically during a partition, not a free pick of any two out of three.

CP systems reject uncertain requests to guarantee correctness; AP systems keep answering and reconcile divergence later. CA only survives contact with reality on a single node. PACELC extends the same thinking to normal operation, where a latency-versus-consistency tradeoff exists on every write regardless of whether a partition is happening.

Quorums let a single system tune between CP-like and AP-like behavior per operation instead of picking one label for everything, ACID and BASE are the same tradeoff formalized into two transaction philosophies, and real multi-region architectures usually apply CP inside a region and AP across regions rather than choosing one globally. The next topic, Consistency Models, goes deeper into exactly what "consistency" can mean once a system chooses to relax it.
