# Rendezvous Hashing

*Master High Level Design › Load Balancing*

Source: https://algorithmxlr8.io/hld/rendezvous-hashing

A photo sharing app in Nagpur keeps one million popular images in memory across 4 cache servers. To decide which server holds an image it takes a hash of the image name and divides by 4. The remainder picks the server.

Traffic grows so the team adds a fifth cache server one evening. Within seconds the database behind the caches hits full CPU. Almost every image request now misses the cache because most images suddenly belong to a different server.

Adding one server should have moved about one fifth of the images. Instead it moved four fifths. A smarter way of picking servers fixes the problem.

![Each server gets a score for the key img-42 and the key goes to server C which has the highest score](../images/rendezvous-hashing/overview.png)

*Rendezvous hashing gives each key to the server with the highest score*

This topic explains **rendezvous hashing**. It is also called highest random weight hashing. It is one of the simplest ways to spread keys across servers so that adding or removing a server moves as few keys as possible.

---

## 1. The Problem With hash mod N

The simple method is server = hash(key) mod N where N is the number of servers. It spreads keys evenly and is fast to compute. Its weakness shows up when N changes.

When N goes from 4 to 5 a key stays on the same server only if hash mod 4 equals hash mod 5. That is true for just 4 out of every 20 numbers. So about 20% of keys stay and about 80% move.

| Servers Before | Servers After | Keys That Move With mod N | Keys That Should Move |
|---|---|---|---|
| 4 | 5 | About 80% | About 20% |
| 10 | 11 | About 91% | About 9% |
| 5 | 4 after one fails | About 80% | About 20% |

For a cache every moved key is a miss that hits the database. For a sharded store every moved key means data has to be copied. Moving four times more keys than needed can take a system down.

---

## 2. What Is Rendezvous Hashing?

Rendezvous hashing gives every key a score on every server. The score is a hash of the key and the server name together. The key belongs to the server with the highest score.

All clients use the same hash function so they all compute the same scores and agree on the winner without talking to each other.

> 💡 **Think of a Silent Auction**
> 
> At a charity auction each bidder writes a fixed bid for every item on a card. Each item goes to whoever wrote the highest bid for it.
> 
> A new bidder arrives late with their own card. They win only the items where their bid beats the current highest bid. Every other item stays with its old winner.
> 
> **Servers are the bidders and keys are the items. A new server only takes the keys where it scores highest and nothing else moves.**

---

## 3. How It Works

The algorithm fits in a few lines. To find the server for a key the client does three things.

1. Compute score = hash(key + server name) for every server.
2. Pick the server with the highest score.
3. Send the request to that server.

Because the hash spreads scores evenly every server wins roughly the same share of keys. No extra tricks are needed to keep the load balanced.

### 3.1 Adding and Removing Servers

When a server is added it joins every key's contest. It wins only the keys where its new score is the highest. With N servers already present that is about 1 ÷ (N + 1) of all keys. Every other key keeps its old winner.

When a server is removed only its own keys need a new home. Each of those keys goes to its second highest server. Those keys spread evenly over the remaining servers instead of piling onto one neighbour.

![When server C fails its keys split roughly evenly across servers A and B and D while their own keys stay put](../images/rendezvous-hashing/removal.png)

*Removing a server spreads its keys evenly*

This even spread is a real advantage. With a basic consistent hashing ring and no virtual nodes all keys of a failed server land on its single neighbour and can overload it. Rendezvous hashing avoids that without any extra setup.

![Adding a fifth server moves about 80 percent of keys with mod N but only about 20 percent with rendezvous hashing](../images/rendezvous-hashing/moves.png)

*How many keys move when a fifth server joins*

### 3.2 Why the Spread Is Even

A good hash gives every server an equal chance of producing the highest score for any key. So with N servers each one wins about 1 in N keys. Nothing has to be tuned to get this balance.

The balance is also tight in practice. With one million keys and 5 servers each server expects 200,000 keys. The normal variation is the square root of 1,000,000 × 0.2 × 0.8 which is 400 keys. That is a difference of only about 0.2% between servers.

### 3.3 Servers With Different Sizes

Sometimes one server has twice the memory of the others. Weighted rendezvous hashing scales each score by the weight of the server so bigger servers win more keys. The usual formula turns the hash into a number h between 0 and 1 and uses score = −weight ÷ ln(h).

With this formula each server wins a share of keys in proportion to its weight. If server A has weight 1 and server B has weight 2 then B wins about two thirds of the keys and A about one third. Changing one weight moves only the keys that need to move to reach the new balance.

### 3.4 Picking Replicas

Rendezvous hashing gives replicas for free. If each key needs 3 copies take the servers with the top 3 scores. If one of them fails the next server in the ranking takes its place.

### 3.5 Implementing It

A working version needs only a few careful choices.

1. Keep the same ordered list of server names on every client.
2. For a key compute a 64 bit hash of the server name joined with the key for every server.
3. Treat the hashes as unsigned numbers and pick the largest. Break ties by server name so every client agrees.
4. Cache the answer for hot keys if the server list is large.

Speed is rarely a problem. A fast hash such as xxHash takes only nanoseconds for a short key so scoring a hundred servers costs a few microseconds. For many thousands of servers a tree shaped version called skeleton based rendezvous hashing checks only a small number of servers per lookup.

---

## 4. A Worked Example

Let us follow two images through a change in the Nagpur cache. The scores below are small numbers to keep the example readable. A real system uses large hash values.

> 💡 **Dry Run**
> 
> - **img-42 on 4 servers:** the scores are A 71 and B 18 and C 93 and D 40. The highest is 93 so img-42 lives on server C.
> - **img-77 on 4 servers:** the scores are A 12 and B 64 and C 30 and D 47. The highest is 64 so img-77 lives on server B.
> - **Server E joins:** E scores 55 for img-42. That is lower than 93 so img-42 stays on C. E scores 88 for img-77. That beats 64 so img-77 moves to E.
> - **Server C fails:** img-42 needs a new home. Its next best score is A with 71 so it moves to A. img-77 was never on C so it does not move.

| Event | img-42 | img-77 | Share of All Keys That Move |
|---|---|---|---|
| 4 servers | C | B | Not applicable |
| Server E added | C | E | About 1 in 5 |
| Server C removed | A | E | Only the keys that were on C |

Across one million cached images adding E moves about 200,000 of them. With mod N the same change would have moved about 800,000 and flooded the database.

---

## 5. Rendezvous Hashing and Consistent Hashing

Both solve the same problem. The **Consistent Hashing** topic explains the ring based method. The main difference is how the owner of a key is found.

| Factor | Rendezvous Hashing | Consistent Hashing |
|---|---|---|
| How the owner is found | Score every server and take the highest | Walk a ring to the next server |
| Lookup cost | Grows with the number of servers | Fast lookup in a sorted ring |
| Even spread | Natural with no extra setup | Needs virtual nodes |
| Memory | Just the server list | The ring with many virtual nodes |
| Replicas | Top k scores | Next k servers on the ring |
| Best for | Tens or hundreds of servers | Very large clusters |

For a few hundred servers computing a few hundred hashes per lookup is cheap. For many thousands of nodes a ring or a tree based variant of rendezvous hashing is faster.

---

## 6. Keeping the Server List in Sync

Rendezvous hashing only works when every client uses the same list of servers. In real systems that list changes while traffic is flowing.

- **One source of truth:** keep the list in a config service or service discovery such as Consul or ZooKeeper and let clients watch it.
- **Short disagreement windows:** during an update some clients see the new list a little earlier. For a cache this only causes a few extra misses.
- **Coordinated moves for stores:** when data must move such as in a sharded database copy the keys to the new owner before clients switch to the new list.
- **Health versus membership:** a server that is briefly slow should not be removed from the list or its keys will move back and forth.

---

## 7. Rendezvous Hashing in Load Balancers

Load balancers sometimes need the same client to reach the same backend without keeping a table of every client. Rendezvous hashing over the client address and the backend names gives exactly that.

If one backend fails only the clients that were mapped to it move and they are shared fairly by the others. Every other client keeps its backend and its warm connections. GitHub built this idea into its load balancer so that losing one machine does not reshuffle every connection.

---

## 8. Where It Is Used

Rendezvous hashing is older than it looks. It was published in the late 1990s and many real systems rely on it.

- **Web proxy caches:** the Cache Array Routing Protocol used it to pick which proxy holds a URL.
- **Load balancers:** GitHub's GLB load balancer uses a form of it to map connections to backend servers.
- **Distributed data grids:** Apache Ignite uses it to decide which nodes own each partition.
- **Sharded caches in your own code:** a client library can pick a Redis or Memcached node with a few lines of rendezvous logic.

---

## 9. Common Mistakes

The idea is simple but small details break it.

- **Different hash functions on different clients:** clients must agree on the exact function and server names or they will disagree on the owner.
- **Using a weak hash:** a poor hash gives some servers far more keys. Use a well mixed hash such as MurmurHash or xxHash.
- **Renaming servers:** the server name is part of the score so renaming a server reshuffles its keys.
- **Ignoring warm up:** even 20% of keys moving is a burst of cache misses. Add servers during quiet hours.

---

## 10. Questions Interviewers Ask

Rendezvous hashing is a strong answer when an interviewer asks how keys map to cache nodes or shards. These answers cover the follow ups.

- **Why not use hash mod N?** Changing N moves most keys. Going from 4 to 5 servers moves about 80% of them.
- **How does rendezvous hashing pick a server?** It scores every server with a hash of the key and the server name and picks the highest score.
- **How many keys move when a server is added?** Only the keys the new server wins which is one in N + 1 on average and the minimum possible.
- **How do you handle bigger servers?** Use weighted scores so a server with twice the weight wins about twice the keys.
- **Rendezvous or consistent hashing?** Rendezvous for up to a few hundred servers because it is simpler and spreads evenly. A ring for very large clusters where lookup speed matters.

> **Golden Rule**
> 
> When servers come and go only the keys that must move should move. Never use plain mod N for a cache or a sharded store that will ever change size.

---

## 11. Quick Revision

Use this page to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Problem | hash mod N moves most keys when N changes |
| Idea | Score every server with hash of key and server and pick the highest |
| Other name | Highest random weight hashing |
| Adding a server | Moves one key in N + 1 on average |
| Removing a server | Its keys spread evenly over the rest |
| Weights | score = −weight ÷ ln(h) with h between 0 and 1 |
| Replicas | Take the top k scores |
| Cost | One hash per server per lookup |
| Compared with rings | No virtual nodes needed but lookup grows with server count |
| Must have | The same server list on every client |
