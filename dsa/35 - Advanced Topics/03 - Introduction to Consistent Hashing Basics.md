# Introduction to Consistent Hashing Basics

*Advanced Topics › Consistent Hashing Basics*

> Distribute keys across servers so that adding or removing one moves almost no data

Source: https://algorithmxlr8.io/dsa-topic/advanced-topics-consistent-hashing-basics

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/advanced-topics-consistent-hashing-basics-a65c8d88f1771cc09b7f.mp4)

[![Video lesson](images/advanced-topics-consistent-hashing-basics/video-poster.webp)](https://media.algorithmxlr8.io/dsa/advanced-topics-consistent-hashing-basics-a65c8d88f1771cc09b7f.mp4)

## Introduction

**Consistent hashing** is a way to decide which server stores each key. Its special power is that adding or removing a server moves only a small share of the keys.

Think of a round dining table with a few waiters standing around it. Each guest is served by the next waiter you meet walking clockwise. If one more waiter joins, only the guests just before him change waiters. Everyone else keeps the same one.

Caches, databases and load balancers all spread data over many machines. Machines fail and new ones are added all the time. Consistent hashing keeps that change cheap, and it is a favourite topic in system design interviews.

By the end you will be able to build a hash ring by hand and in code.

![Three servers Delhi at 2, Jaipur at 13 and Surat at 67 on a ring with keys pointing to the next server clockwise](images/advanced-topics-consistent-hashing-basics/01-overview-399ba87a.png)

*Each key goes to the next server clockwise on the ring.*

## 1. The Problem It Solves

Say we run a cache on 3 servers. Every piece of data has a **key**, such as a user name or a product id. We need a rule that tells us which server holds each key.

A **hash function** turns a key into a number. The same key always gives the same number. In this doc our hash gives numbers from 0 to 99, and these are our six keys.

| Key | plum | pear | berry | grape | apple | mango |
|---|---|---|---|---|---|---|
| Hash | 3 | 17 | 31 | 40 | 67 | 93 |

### The Naive Way

The obvious rule is `server = hash(key) mod N`. Here N is the number of servers. With N = 3, plum goes to server 3 mod 3 = 0 and pear goes to server 17 mod 3 = 2.

This spreads keys evenly as long as N never changes. The trouble starts when it does.

### Adding One Server

Traffic grows and we add a fourth server. Now the rule is `hash(key) mod 4`. Look at what happens to our six keys.

| Key | Hash | mod 3 | mod 4 | Moves |
|---|---|---|---|---|
| plum | 3 | 0 | 3 | yes |
| pear | 17 | 2 | 1 | yes |
| berry | 31 | 1 | 3 | yes |
| grape | 40 | 1 | 0 | yes |
| apple | 67 | 1 | 3 | yes |
| mango | 93 | 0 | 1 | yes |

![Six keys with their old server under mod 3 and new server under mod 4, all different](images/advanced-topics-consistent-hashing-basics/02-modulo-moves-b19a4022.png)

*Going from mod 3 to mod 4 moved every one of our six keys.*

### Why the Naive Way Is Costly

Every single key changed server. In a cache that means 6 misses out of 6. Each miss is a slow trip to the database.

This is not bad luck. A key stays put only when `hash mod 3` equals `hash mod 4`. Over many keys that is true for only about 1 key in 4. So about 75% of all keys move.

In general, going from N servers to N + 1 moves about N out of every N + 1 keys. With 100 servers that is 99% of the data moving because of one new machine.

## 2. The Core Idea

The fix is to stop dividing by N. Bend the range of hash values 0 to 99 into a circle called the **hash ring**. Then put the servers on the same ring as the keys.

A server's position is the hash of its name. A key's position is the hash of the key. To find a key's server, start at the key and **walk clockwise** until you meet a server.

![Key pear at 17 walks clockwise and meets Surat at 67 first](images/advanced-topics-consistent-hashing-basics/03-core-idea-dc83c1e0.png)

*The first server clockwise from a key owns that key.*

> 💡 **A key belongs to the first server at or after its position, going clockwise.** If you pass 99 you wrap round to 0.

Why does this keep changes small? A server's position never depends on how many servers there are. When a server joins or leaves, the other servers stay exactly where they were.

So a key can change owner only if the new or leaving server sits between that key and its old owner. That is one short stretch of the ring. Every other key keeps walking to the same server as before.

## 3. The Hash Ring

A **position** is a number on the ring. Our ring has 100 positions, 0 to 99. After 99 the next position is 0 again, and that is why we call it a ring.

![Positions 0, 25, 50, 75 and 99 in a line with an arrow from 99 back to 0](images/advanced-topics-consistent-hashing-basics/04-hash-ring-992bf320.png)

*The largest position wraps round to the smallest.*

Real systems use a much bigger ring, such as 0 to 2³² − 1. The idea is the same. We use 100 so every number fits in your head.

### Place the Servers

We have 3 servers named Delhi, Jaipur and Surat. Hashing them puts Delhi at 2, Jaipur at 13 and Surat at 67. The code hashes the label `Delhi#0` rather than plain Delhi. The `#0` will make sense in section 6.

Each server owns the **arc** that ends at its own position. An arc starts just after the previous server and runs clockwise up to this one.

- Jaipur at 13 owns 3 to 13. That is 11 positions.
- Surat at 67 owns 14 to 67. That is 54 positions.
- Delhi at 2 owns 68 to 99 and then 0 to 2. Its arc wraps past 99, so it has 32 + 3 = 35 positions.

### Place the Keys

The keys go on the same ring at their hash values. Each key lands inside exactly one arc. The owner of that arc stores it.

![Six keys grouped under the arc of the server that owns them](images/advanced-topics-consistent-hashing-basics/05-arcs-229df684.png)

*Jaipur holds plum, Surat holds four keys and Delhi holds mango.*

Surat holds 4 of the 6 keys. The arcs are uneven, so the load is uneven too. Section 6 fixes that with virtual nodes.

## 4. Finding the Server for a Key

A program cannot really walk round a circle. Instead it keeps the server positions in a **sorted list**: [2, 13, 67]. Each position remembers its server.

Walking clockwise from a key means finding the **first position that is ≥ the key's hash**. On a sorted list that is a binary search. It is also called **lower bound**.

### A Normal Lookup

pear hashes to 17. Positions 2 and 13 are less than 17. The first position ≥ 17 is 67 at index 2. So pear belongs to Surat.

![Sorted positions 2, 13 and 67 with the search for 17 landing on 67](images/advanced-topics-consistent-hashing-basics/06-lookup-pear-3fd6f116.png)

*The first position at or after 17 is Surat at 67.*

apple hashes to 67, which is exactly Surat's position. The rule says at or after, so 67 itself counts. apple also belongs to Surat.

### The Wrap Around

mango hashes to 93. Every position in the list is less than 93, so the search runs off the end. On a ring the next server after 99 is the first one. So we go back to index 0 and mango belongs to Delhi.

![Sorted positions 2, 13 and 67 with the search for 93 wrapping to index 0](images/advanced-topics-consistent-hashing-basics/07-lookup-wrap-fd8cf4af.png)

*No position is at or after 93, so the search wraps to Delhi at 2.*

> 💡 **owner = the first position ≥ hash(key). If there is none, take the first position in the list.**

| Key | Hash | First position ≥ hash | Owner |
|---|---|---|---|
| plum | 3 | 13 | Jaipur |
| pear | 17 | 67 | Surat |
| berry | 31 | 67 | Surat |
| grape | 40 | 67 | Surat |
| apple | 67 | 67 | Surat |
| mango | 93 | none, wrap to 2 | Delhi |

## 5. Adding and Removing a Server

Now the payoff. We change the set of servers and watch which keys move.

### Add Ranchi

A new server Ranchi joins and hashes to 35. It lands inside Surat's arc, between Jaipur at 13 and Surat at 67.

Ranchi now owns 14 to 35. Surat keeps only 36 to 67. Keys in 14 to 35 used to walk on to Surat. Now they stop at Ranchi first.

![Arcs after Ranchi joins at 35 with pear and berry moved to Ranchi](images/advanced-topics-consistent-hashing-basics/08-add-ranchi-ed8e6666.png)

*Only the keys between Jaipur and Ranchi change server.*

Only pear and berry move, both from Surat to Ranchi. plum, grape, apple and mango stay where they were. With mod 4 every key moved.

### Remove Jaipur

Now Jaipur at 13 goes down. Its arc was 3 to 13. Keys there now walk past 13 and reach the next server clockwise, which is Ranchi at 35.

![Arcs after Jaipur leaves with plum moved to Ranchi](images/advanced-topics-consistent-hashing-basics/09-remove-jaipur-e161121e.png)

*Jaipur's arc joins Ranchi's arc, so only plum moves.*

Only plum moves, from Jaipur to Ranchi. Every other key keeps its server.

### How Many Keys Move

A new server takes keys from just one neighbour, the next server clockwise. A leaving server hands its keys to just one neighbour too. No other server is touched.

If the servers are spread evenly, each of N servers owns about 1/N of the ring. Removing one moves about 1/N of the keys. Adding one to N servers moves about 1/(N + 1) of the keys. That is the share the new server takes.

| Change | Modulo hashing | Consistent hashing |
|---|---|---|
| Add 1 server to N | about N/(N + 1) of keys move | about 1/(N + 1) of keys move |
| 3 servers to 4 | about 75% | about 25% |
| 100 servers to 101 | about 99% | about 1% |

> **Note:** With only a few servers the arcs are random in size. So the real share can be far from 1/N. Ranchi took 22 positions here, not 25. Virtual nodes bring every share close to 1/N.

## 6. Virtual Nodes

Look back at the arcs from section 3. Surat owns 54 positions and Jaipur only 11. With just one point per server, the arc sizes depend on luck and are often very uneven.

There is a second problem. When a server leaves, its whole arc goes to one neighbour. If Surat went down, Delhi would suddenly own 35 + 54 = 89 positions.

A **virtual node** is one of several points on the ring that all belong to the same server. Each server is placed several times by hashing labels like `Delhi#0`, `Delhi#1` and `Delhi#2`. The number of points per server is called the **replica count**.

![Delhi, Jaipur and Surat each with three labelled points and their positions](images/advanced-topics-consistent-hashing-basics/10-virtual-nodes-d000b69b.png)

*With 3 virtual nodes each server sits at 3 places on the ring.*

A key still walks clockwise to the first point it meets. That point tells us the real server. Many small arcs average out, so every server ends up with a fair share.

In our example 3 virtual nodes change the shares from 35, 11 and 54 to 32, 35 and 33. Section 7 works this out by hand.

- **Even load.** More points per server give each server close to 1/N of the ring.
- **Shared failover.** A leaving server's arcs are scattered, so its keys go to several different servers.
- **Weights.** A server with twice the memory can get twice as many virtual nodes.

> **Note:** Real systems use tens to hundreds of virtual nodes per server. We use 3 so the example fits on one page. More points cost a little more memory and slightly slower updates.

## 7. Step by Step Example

Let us run the ring with 3 virtual nodes for each of Delhi, Jaipur and Surat. We will find each server's share, look up all six keys and then remove Surat.

### Hash Every Label

Each server gets the labels `#0`, `#1` and `#2`. Our hash gives these positions.

| Server | #0 | #1 | #2 |
|---|---|---|---|
| Delhi | 2 | 21 | 64 |
| Jaipur | 13 | 94 | 75 |
| Surat | 67 | 48 | 5 |

### Sort the Points

Sorted, the 9 points are 2, 5, 13, 21, 48, 64, 67, 75 and 94. Each point owns the arc from just after the previous point up to itself. The first point at 2 wraps round and takes 95 to 99 as well.

![Nine sorted points on the ring with the server each one belongs to](images/advanced-topics-consistent-hashing-basics/11-vnode-ring-a4180c80.png)

*The three servers now take turns around the ring.*

| Point | Server | Arc | Size |
|---|---|---|---|
| 2 | Delhi | 95 to 99 and 0 to 2 | 8 |
| 5 | Surat | 3 to 5 | 3 |
| 13 | Jaipur | 6 to 13 | 8 |
| 21 | Delhi | 14 to 21 | 8 |
| 48 | Surat | 22 to 48 | 27 |
| 64 | Delhi | 49 to 64 | 16 |
| 67 | Surat | 65 to 67 | 3 |
| 75 | Jaipur | 68 to 75 | 8 |
| 94 | Jaipur | 76 to 94 | 19 |

Add the sizes for each server. Delhi gets 8 + 8 + 16 = 32. Jaipur gets 8 + 8 + 19 = 35. Surat gets 3 + 27 + 3 = 33. With one point each the split was 35, 11 and 54.

### Look Up the Keys

Each key takes the first point ≥ its hash, exactly as in section 4.

| Key | Hash | First point ≥ hash | Owner |
|---|---|---|---|
| plum | 3 | 5 | Surat |
| pear | 17 | 21 | Delhi |
| berry | 31 | 48 | Surat |
| grape | 40 | 48 | Surat |
| apple | 67 | 67 | Surat |
| mango | 93 | 94 | Jaipur |

No key needs the wrap around this time, because Jaipur has a point at 94. A key with hash 95 to 99 would wrap to Delhi at 2.

Surat still holds 4 of our 6 keys. With only 6 keys the counts are noisy. With millions of keys each server's load follows its share of the ring.

### Remove Surat

Surat's three points at 5, 48 and 67 leave the ring. Each of its arcs goes to the next point clockwise that is still there.

- 3 to 5 goes to Jaipur at 13. That is 3 positions.
- 22 to 48 goes to Delhi at 64. That is 27 positions.
- 65 to 67 goes to Jaipur at 75. That is 3 positions.

![Surat's three arcs handed to Jaipur at 13, Delhi at 64 and Jaipur at 75](images/advanced-topics-consistent-hashing-basics/12-vnode-remove-5e259159.png)

*Surat's load is split between Delhi and Jaipur.*

Delhi ends with 32 + 27 = 59 positions and Jaipur with 35 + 6 = 41. With one point per server Delhi would have taken all 54 of Surat's positions alone. Here two servers share the extra load, and with more virtual nodes the split gets closer to half and half.

| Ring | Delhi | Jaipur | Surat |
|---|---|---|---|
| 1 point each | 35 | 11 | 54 |
| 3 points each | 32 | 35 | 33 |
| 3 points, Surat removed | 59 | 41 | 0 |

## 8. Code Implementation

The class `ConsistentHash` holds the ring. `addServer` puts a server's virtual nodes on it and `removeServer` takes them off. `getServer` returns the server for a key.

`hashFn` uses FNV-1a, a short and well known string hash. It then takes the result mod 100. It gives the same numbers in every language, so the output matches this doc.

C++ and Java keep the ring in a sorted map (`map` and `TreeMap`). Python, C# and Go keep a sorted list of positions plus a dictionary from position to server. Python uses snake_case names. C# and Go use PascalCase for the methods.

**cpp**

```cpp
#include <cstdint>
#include <iostream>
#include <map>
#include <string>
#include <vector>
using namespace std;

const uint32_t RING_SIZE = 100;

uint32_t hashFn(const string& s) {
    uint32_t h = 2166136261u;
    for (unsigned char c : s) {
        h ^= c;
        h *= 16777619u;
    }
    return h % RING_SIZE;
}

class ConsistentHash {
    map<uint32_t, string> ring;
    int replicas;

public:
    ConsistentHash(int r) : replicas(r) {}

    void addServer(const string& server) {
        for (int i = 0; i < replicas; i++) {
            ring[hashFn(server + "#" + to_string(i))] = server;
        }
    }

    void removeServer(const string& server) {
        for (int i = 0; i < replicas; i++) {
            auto it = ring.find(hashFn(server + "#" + to_string(i)));
            if (it != ring.end() && it->second == server) {
                ring.erase(it);
            }
        }
    }

    string ownerOf(uint32_t position) {
        if (ring.empty()) {
            return "none";
        }
        auto it = ring.lower_bound(position);
        if (it == ring.end()) {
            it = ring.begin();
        }
        return it->second;
    }

    string getServer(const string& key) {
        return ownerOf(hashFn(key));
    }
};

void showKeys(ConsistentHash& ch, const vector<string>& keys) {
    for (const string& key : keys) {
        cout << key << " " << hashFn(key) << " -> " << ch.getServer(key) << "\n";
    }
}

void showShares(ConsistentHash& ch, const vector<string>& servers) {
    map<string, int> count;
    for (uint32_t p = 0; p < RING_SIZE; p++) {
        count[ch.ownerOf(p)]++;
    }
    for (const string& s : servers) {
        cout << s << " owns " << count[s] << "\n";
    }
}

int main() {
    vector<string> servers = {"Delhi", "Jaipur", "Surat"};
    vector<string> keys = {"plum", "pear", "berry", "grape", "apple", "mango"};

    ConsistentHash ch(1);
    for (const string& s : servers) {
        ch.addServer(s);
    }
    cout << "3 servers\n";
    showKeys(ch, keys);
    showShares(ch, servers);

    ch.addServer("Ranchi");
    cout << "add Ranchi\n";
    showKeys(ch, keys);

    ch.removeServer("Jaipur");
    cout << "remove Jaipur\n";
    showKeys(ch, keys);

    ConsistentHash vnodes(3);
    for (const string& s : servers) {
        vnodes.addServer(s);
    }
    cout << "3 virtual nodes each\n";
    showKeys(vnodes, keys);
    showShares(vnodes, servers);

    vnodes.removeServer("Surat");
    cout << "remove Surat\n";
    showShares(vnodes, {"Delhi", "Jaipur"});
    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    static final long RING_SIZE = 100;

    static long hashFn(String s) {
        int h = 0x811C9DC5;
        for (byte b : s.getBytes(java.nio.charset.StandardCharsets.UTF_8)) {
            h ^= (b & 0xFF);
            h *= 16777619;
        }
        return Integer.toUnsignedLong(h) % RING_SIZE;
    }

    static class ConsistentHash {
        TreeMap<Long, String> ring = new TreeMap<>();
        int replicas;

        ConsistentHash(int r) {
            replicas = r;
        }

        void addServer(String server) {
            for (int i = 0; i < replicas; i++) {
                ring.put(hashFn(server + "#" + i), server);
            }
        }

        void removeServer(String server) {
            for (int i = 0; i < replicas; i++) {
                long pos = hashFn(server + "#" + i);
                if (server.equals(ring.get(pos))) {
                    ring.remove(pos);
                }
            }
        }

        String ownerOf(long position) {
            if (ring.isEmpty()) {
                return "none";
            }
            Map.Entry<Long, String> e = ring.ceilingEntry(position);
            if (e == null) {
                e = ring.firstEntry();
            }
            return e.getValue();
        }

        String getServer(String key) {
            return ownerOf(hashFn(key));
        }
    }

    static void showKeys(ConsistentHash ch, String[] keys) {
        for (String key : keys) {
            System.out.println(key + " " + hashFn(key) + " -> " + ch.getServer(key));
        }
    }

    static void showShares(ConsistentHash ch, String[] servers) {
        Map<String, Integer> count = new HashMap<>();
        for (long p = 0; p < RING_SIZE; p++) {
            count.merge(ch.ownerOf(p), 1, Integer::sum);
        }
        for (String s : servers) {
            System.out.println(s + " owns " + count.getOrDefault(s, 0));
        }
    }

    public static void main(String[] args) {
        String[] servers = {"Delhi", "Jaipur", "Surat"};
        String[] keys = {"plum", "pear", "berry", "grape", "apple", "mango"};

        ConsistentHash ch = new ConsistentHash(1);
        for (String s : servers) {
            ch.addServer(s);
        }
        System.out.println("3 servers");
        showKeys(ch, keys);
        showShares(ch, servers);

        ch.addServer("Ranchi");
        System.out.println("add Ranchi");
        showKeys(ch, keys);

        ch.removeServer("Jaipur");
        System.out.println("remove Jaipur");
        showKeys(ch, keys);

        ConsistentHash vnodes = new ConsistentHash(3);
        for (String s : servers) {
            vnodes.addServer(s);
        }
        System.out.println("3 virtual nodes each");
        showKeys(vnodes, keys);
        showShares(vnodes, servers);

        vnodes.removeServer("Surat");
        System.out.println("remove Surat");
        showShares(vnodes, new String[] {"Delhi", "Jaipur"});
    }
}

```

**python**

```python
import bisect

RING_SIZE = 100


def hash_fn(s):
    h = 2166136261
    for c in s.encode("utf-8"):
        h ^= c
        h = (h * 16777619) & 0xFFFFFFFF
    return h % RING_SIZE


class ConsistentHash:
    def __init__(self, replicas):
        self.replicas = replicas
        self.positions = []
        self.owner = {}

    def add_server(self, server):
        for i in range(self.replicas):
            pos = hash_fn(f"{server}#{i}")
            if pos not in self.owner:
                bisect.insort(self.positions, pos)
            self.owner[pos] = server

    def remove_server(self, server):
        for i in range(self.replicas):
            pos = hash_fn(f"{server}#{i}")
            if self.owner.get(pos) == server:
                del self.owner[pos]
                self.positions.remove(pos)

    def owner_of(self, position):
        if not self.positions:
            return "none"
        idx = bisect.bisect_left(self.positions, position)
        if idx == len(self.positions):
            idx = 0
        return self.owner[self.positions[idx]]

    def get_server(self, key):
        return self.owner_of(hash_fn(key))


def show_keys(ch, keys):
    for key in keys:
        print(f"{key} {hash_fn(key)} -> {ch.get_server(key)}")


def show_shares(ch, servers):
    count = {}
    for p in range(RING_SIZE):
        o = ch.owner_of(p)
        count[o] = count.get(o, 0) + 1
    for s in servers:
        print(f"{s} owns {count.get(s, 0)}")


if __name__ == "__main__":
    servers = ["Delhi", "Jaipur", "Surat"]
    keys = ["plum", "pear", "berry", "grape", "apple", "mango"]

    ch = ConsistentHash(1)
    for s in servers:
        ch.add_server(s)
    print("3 servers")
    show_keys(ch, keys)
    show_shares(ch, servers)

    ch.add_server("Ranchi")
    print("add Ranchi")
    show_keys(ch, keys)

    ch.remove_server("Jaipur")
    print("remove Jaipur")
    show_keys(ch, keys)

    vnodes = ConsistentHash(3)
    for s in servers:
        vnodes.add_server(s)
    print("3 virtual nodes each")
    show_keys(vnodes, keys)
    show_shares(vnodes, servers)

    vnodes.remove_server("Surat")
    print("remove Surat")
    show_shares(vnodes, ["Delhi", "Jaipur"])

```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Text;

class ConsistentHash
{
    public const uint RingSize = 100;
    private readonly int replicas;
    private readonly List<uint> positions = new List<uint>();
    private readonly Dictionary<uint, string> owner = new Dictionary<uint, string>();

    public ConsistentHash(int r)
    {
        replicas = r;
    }

    public static uint HashFn(string s)
    {
        uint h = 2166136261;
        foreach (byte b in Encoding.UTF8.GetBytes(s))
        {
            h ^= b;
            h = unchecked(h * 16777619u);
        }
        return h % RingSize;
    }

    public void AddServer(string server)
    {
        for (int i = 0; i < replicas; i++)
        {
            uint pos = HashFn(server + "#" + i);
            if (!owner.ContainsKey(pos))
            {
                int idx = positions.BinarySearch(pos);
                positions.Insert(~idx, pos);
            }
            owner[pos] = server;
        }
    }

    public void RemoveServer(string server)
    {
        for (int i = 0; i < replicas; i++)
        {
            uint pos = HashFn(server + "#" + i);
            if (owner.TryGetValue(pos, out string current) && current == server)
            {
                owner.Remove(pos);
                positions.Remove(pos);
            }
        }
    }

    public string OwnerOf(uint position)
    {
        if (positions.Count == 0)
        {
            return "none";
        }
        int idx = positions.BinarySearch(position);
        if (idx < 0)
        {
            idx = ~idx;
        }
        if (idx == positions.Count)
        {
            idx = 0;
        }
        return owner[positions[idx]];
    }

    public string GetServer(string key)
    {
        return OwnerOf(HashFn(key));
    }
}

class Program
{
    static void ShowKeys(ConsistentHash ch, string[] keys)
    {
        foreach (string key in keys)
        {
            Console.WriteLine(key + " " + ConsistentHash.HashFn(key) + " -> " + ch.GetServer(key));
        }
    }

    static void ShowShares(ConsistentHash ch, string[] servers)
    {
        var count = new Dictionary<string, int>();
        for (uint p = 0; p < ConsistentHash.RingSize; p++)
        {
            string o = ch.OwnerOf(p);
            count[o] = count.TryGetValue(o, out int c) ? c + 1 : 1;
        }
        foreach (string s in servers)
        {
            Console.WriteLine(s + " owns " + (count.TryGetValue(s, out int n) ? n : 0));
        }
    }

    static void Main()
    {
        string[] servers = { "Delhi", "Jaipur", "Surat" };
        string[] keys = { "plum", "pear", "berry", "grape", "apple", "mango" };

        var ch = new ConsistentHash(1);
        foreach (string s in servers)
        {
            ch.AddServer(s);
        }
        Console.WriteLine("3 servers");
        ShowKeys(ch, keys);
        ShowShares(ch, servers);

        ch.AddServer("Ranchi");
        Console.WriteLine("add Ranchi");
        ShowKeys(ch, keys);

        ch.RemoveServer("Jaipur");
        Console.WriteLine("remove Jaipur");
        ShowKeys(ch, keys);

        var vnodes = new ConsistentHash(3);
        foreach (string s in servers)
        {
            vnodes.AddServer(s);
        }
        Console.WriteLine("3 virtual nodes each");
        ShowKeys(vnodes, keys);
        ShowShares(vnodes, servers);

        vnodes.RemoveServer("Surat");
        Console.WriteLine("remove Surat");
        ShowShares(vnodes, new[] { "Delhi", "Jaipur" });
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"sort"
	"strconv"
)

const RingSize = 100

func hashFn(s string) uint32 {
	h := uint32(2166136261)
	for i := 0; i < len(s); i++ {
		h ^= uint32(s[i])
		h *= 16777619
	}
	return h % RingSize
}

type ConsistentHash struct {
	replicas  int
	positions []uint32
	owner     map[uint32]string
}

func NewConsistentHash(r int) *ConsistentHash {
	return &ConsistentHash{replicas: r, owner: map[uint32]string{}}
}

func (ch *ConsistentHash) AddServer(server string) {
	for i := 0; i < ch.replicas; i++ {
		pos := hashFn(server + "#" + strconv.Itoa(i))
		if _, ok := ch.owner[pos]; !ok {
			idx := sort.Search(len(ch.positions), func(j int) bool { return ch.positions[j] >= pos })
			ch.positions = append(ch.positions, 0)
			copy(ch.positions[idx+1:], ch.positions[idx:])
			ch.positions[idx] = pos
		}
		ch.owner[pos] = server
	}
}

func (ch *ConsistentHash) RemoveServer(server string) {
	for i := 0; i < ch.replicas; i++ {
		pos := hashFn(server + "#" + strconv.Itoa(i))
		if ch.owner[pos] == server {
			delete(ch.owner, pos)
			idx := sort.Search(len(ch.positions), func(j int) bool { return ch.positions[j] >= pos })
			ch.positions = append(ch.positions[:idx], ch.positions[idx+1:]...)
		}
	}
}

func (ch *ConsistentHash) OwnerOf(position uint32) string {
	if len(ch.positions) == 0 {
		return "none"
	}
	idx := sort.Search(len(ch.positions), func(j int) bool { return ch.positions[j] >= position })
	if idx == len(ch.positions) {
		idx = 0
	}
	return ch.owner[ch.positions[idx]]
}

func (ch *ConsistentHash) GetServer(key string) string {
	return ch.OwnerOf(hashFn(key))
}

func showKeys(ch *ConsistentHash, keys []string) {
	for _, key := range keys {
		fmt.Printf("%s %d -> %s\n", key, hashFn(key), ch.GetServer(key))
	}
}

func showShares(ch *ConsistentHash, servers []string) {
	count := map[string]int{}
	for p := uint32(0); p < RingSize; p++ {
		count[ch.OwnerOf(p)]++
	}
	for _, s := range servers {
		fmt.Printf("%s owns %d\n", s, count[s])
	}
}

func main() {
	servers := []string{"Delhi", "Jaipur", "Surat"}
	keys := []string{"plum", "pear", "berry", "grape", "apple", "mango"}

	ch := NewConsistentHash(1)
	for _, s := range servers {
		ch.AddServer(s)
	}
	fmt.Println("3 servers")
	showKeys(ch, keys)
	showShares(ch, servers)

	ch.AddServer("Ranchi")
	fmt.Println("add Ranchi")
	showKeys(ch, keys)

	ch.RemoveServer("Jaipur")
	fmt.Println("remove Jaipur")
	showKeys(ch, keys)

	vnodes := NewConsistentHash(3)
	for _, s := range servers {
		vnodes.AddServer(s)
	}
	fmt.Println("3 virtual nodes each")
	showKeys(vnodes, keys)
	showShares(vnodes, servers)

	vnodes.RemoveServer("Surat")
	fmt.Println("remove Surat")
	showShares(vnodes, []string{"Delhi", "Jaipur"})
}

```

`main` builds the 3 server ring and prints every key's owner. It then adds Ranchi and removes Jaipur. Last it builds the ring with 3 virtual nodes and removes Surat. Every printed number matches sections 3 to 7.

- `hashFn(server + "#" + i)` gives the position of virtual node i. With 1 replica Delhi sits at `hashFn("Delhi#0")`, which is 2.
- `lower_bound`, `ceilingEntry`, `bisect_left`, `BinarySearch` and `sort.Search` all find the first position ≥ the hash. This is the clockwise walk.
- If that search returns the end of the ring, the code takes the first position instead. This is the wrap around that sends mango to Delhi.
- `removeServer` deletes a point only if it still belongs to that server. Two labels can land on the same position. This check stops one server from deleting another server's point.
- `showShares` asks `ownerOf` about every position from 0 to 99 and counts the answers. That is how the program prints 35, 11 and 54.

## 9. Time and Space Complexity

Let S be the number of servers and R the replica count. The ring holds V = S × R points.

| Operation | Time | Space | Why |
|---|---|---|---|
| Lookup with modulo | O(1) | O(1) | One division, but a server change moves about N/(N + 1) of keys |
| Lookup on the ring | O(log V) | O(1) | Binary search over V sorted points |
| Add or remove a server, sorted map | O(R log V) | O(R) | R inserts or deletes in a balanced tree |
| Add or remove a server, sorted list | O(R × V) | O(R) | Each insert or delete shifts the list |
| Build the whole ring | O(V log V) | O(V) | One entry per virtual node |

Hashing the key itself takes time in proportion to its length. For short keys we count it as O(1).

The ring lookup is slower than modulo by a log factor. That is a tiny price. log₂ of a million points is about 20 steps, and in return a server change moves only one arc of keys.

Servers change rarely compared with lookups. So the O(R × V) update of the sorted list in Python, C# and Go is fine in practice.

## 10. Common Mistakes

These are the bugs and wrong ideas beginners hit most often.

- **Using hash mod N for servers that change.** It looks fine until the first new server moves almost every key. Fix: use a hash ring whenever servers can join or leave.
- **Forgetting the wrap around.** For a key past the last server the search returns the end of the list. The code then crashes or returns nothing. Fix: when the search runs off the end, use the first position.
- **Using a hash that differs between machines.** Python's `hash()` on strings changes every time the program starts. Two machines would then disagree on where a key lives. Fix: use a fixed hash such as FNV-1a or MD5 that gives the same number everywhere.
- **Only one point per server.** Arcs come out uneven, like Surat's 54 against Jaipur's 11. When a server leaves, one neighbour takes its whole load. Fix: give every server many virtual nodes.
- **Ignoring collisions.** Two labels can hash to the same position, and on a small ring this happens often. Fix: use a large ring such as 2³² positions and check the owner before deleting a point, as `removeServer` does.

## 11. When To Use It

Look for these signals in a problem or a design question.

- Data or requests are split across **many servers** like cache nodes or database shards.
- Servers **join or leave** over time because of scaling, failures or upgrades.
- Moving data is **expensive**, so a change should touch as few keys as possible.
- The same key must keep going to the **same server**. For example a user's session should stay on one backend.

![Decision chart from many servers to whether servers change, ending in modulo or consistent hashing](images/advanced-topics-consistent-hashing-basics/13-when-to-use-be585931.png)

*If servers join or leave, reach for consistent hashing.*

### Classic Uses

- Sharding a distributed cache such as a memcached cluster. Client libraries like ketama use a hash ring.
- Placing rows on nodes in databases built on the Dynamo design. Apache Cassandra and Riak are two examples.
- Sticky load balancing, where a user's requests always reach the same backend. Nginx supports this with `hash $key consistent`.
- Mapping web content to cache servers in a content delivery network. This was the original use in a 1997 paper from MIT, and that work grew into Akamai.
- Interview questions such as design a distributed cache or design a key value store.

## 12. Key Takeaways

- `hash(key) mod N` moves about N/(N + 1) of all keys when one server is added. Going from 3 to 4 servers moved all 6 of our keys.
- Consistent hashing puts servers and keys on one ring. A key belongs to the first server at or after its position, wrapping round from 99 to 0.
- In code the ring is a sorted list or a sorted map of positions. A lookup is a binary search plus a wrap around, so it costs O(log V).
- Adding or removing a server moves only the keys in one arc. Adding Ranchi moved 2 keys and removing Jaipur moved 1.
- Virtual nodes place each server at many points. They turned the shares 35, 11 and 54 into 32, 35 and 33. They also spread a failed server's keys over several servers.
- Use it whenever servers change over time and moving data is costly.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Design HashMap](https://leetcode.com/problems/design-hashmap/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Hash%20Tables/design-hashmap.md) |
| 2 | [Design HashSet](https://leetcode.com/problems/design-hashset/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Data%20Structure%20Design/design-hashset.md) |
