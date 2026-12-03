# Building Blocks of System Design

*Master High Level Design › Introduction to System Design*

Source: https://algorithmxlr8.io/hld/building-blocks-of-system-design

Meera has her first system design round at a product company in Pune. The interviewer says design a food delivery app. Her college project ran on one server with one MySQL database. She draws a phone and a box and a database. Then she stops.

The interviewer asks a few questions. What happens when 50,000 people open menus at lunch? Where do the restaurant photos live? How does the kitchen hear about an order if its tablet is offline for a minute? Each answer needs some extra piece. Meera just does not know the names of the pieces.

Senior engineers are not smarter in that moment. They carry a small toolbox of standard parts and every question points them to one part. This lesson gives you that toolbox.

![Requests pass the entry layer to compute which uses data and async and storage layers](../images/building-blocks-of-system-design/overview.png)

*The six layers of building blocks*

**Building blocks of system design** are the standard components that appear in almost every large system. This lesson is a map. For each block you learn what it does and when to reach for it and what it costs. Every block has its own full lesson later.

---

## 1. What Is a Building Block?

A building block is a component with one clear job that you can drop into many designs. A cache does the same job in a food app and a banking app.

Every block exists to remove one specific pain. A queue removes the pain of making the user wait for slow work. Remember the pain and you will remember the block.

> 💡 **Think of a Shopping Mall**
> 
> Every mall is built from the same parts. Guards at the gate. A help desk that sends you to the right floor. Shops and storerooms. A token counter at the food court. CCTV in every corridor.
> 
> No architect invents these from scratch. A small market needs only shops and a huge mall needs all of them.
> 
> **System design works the same way. You pick standard blocks to match the problems your system actually has.**

### 1.1 Four Questions for Every Block

1. **What is it?** One line that says what the block does.
2. **What problem does it remove?** The pain you feel without it.
3. **When do you reach for it?** The symptom or requirement that calls for it.
4. **What does it cost?** The new complexity or money or failure it brings.

---

## 2. The Six Layers

Blocks are easier to remember when you group them by where they sit on the path of a request.

| Layer | Blocks | Main Job |
|---|---|---|
| Entry and traffic | DNS and CDN and reverse proxy and load balancer and API gateway and rate limiter | Get each request to a healthy server safely |
| Compute | App servers and workers and service discovery | Run the business logic |
| Data | Databases and caches and read replicas and shards and search | Store and find structured data fast |
| Async | Message queues and publish subscribe | Do slow work later and tell many services about an event |
| Storage | Object storage | Keep large files cheaply and safely |
| Observability | Logs and metrics and traces | Show what the system is doing and why it broke |

---

## 3. Entry and Traffic Blocks

These blocks sit between the user and your code. They find your servers and protect them and spread the load.

- **DNS:** turns a name like api.example.com into an IP address. Answers are cached so a change takes time to spread. See [DNS](/hld/topic/dns).
- **CDN:** servers in many cities that keep copies of static files such as images and videos. Reach for it when users are far away or the same files are downloaded again and again. An old copy can linger after you change a file. See [Content Delivery Network](/hld/topic/content-delivery-network).
- **Reverse proxy:** a server in front of your servers that receives every request meant for them. It handles HTTPS and hides your internal machines. See [Proxy vs Reverse Proxy](/hld/topic/proxy-vs-reverse-proxy).
- **Load balancer:** spreads requests across many copies of a server and skips copies that are down. Reach for it when one server is not enough or you must survive a crash. It must not become a single point of failure itself. See [What Are Load Balancers](/hld/topic/what-are-load-balancers).
- **API gateway:** one front door for many backend services. It checks login and routes each path to the right service. Reach for it when you have several services. Every request passes through it so it must be fast and always up. See [API Gateways](/hld/topic/api-gateways).
- **Rate limiter:** caps requests per user or key such as 100 per minute. Set it too low and real users get blocked. See [Rate Limiting](/hld/topic/rate-limiting).

![A user app uses DNS and a CDN while API calls pass a gateway and load balancer](../images/building-blocks-of-system-design/entry.png)

*The entry path of a request*

In small systems one Nginx server can be the reverse proxy and the load balancer and the rate limiter together.

---

## 4. Compute Blocks

Compute is where your own code runs.

- **App servers:** run the business logic. Keep them stateless so no user data stays in one server's memory and any copy can serve any request. [Stateful vs Stateless Architecture](/hld/topic/stateful-vs-stateless-architecture) explains why.
- **Workers:** background processes that take slow jobs such as emails from a queue.
- **Service discovery:** a registry of current service addresses. Reach for it when servers come and go. Stale entries cause failed calls. See [Service Discovery](/hld/topic/service-discovery).

---

## 5. Data Blocks

The data layer is usually the hardest part to scale because data must stay correct while many servers use it.

### 5.1 The Database

The database is the source of truth. A relational database such as PostgreSQL gives tables and joins and transactions. A NoSQL store such as MongoDB gives flexible shapes and easier growth across machines. [Database Types](/hld/topic/database-types) lists the families and [SQL vs NoSQL](/hld/topic/sql-vs-nosql) shows how to choose.

### 5.2 Blocks That Help the Database

- **Cache:** a fast in memory store such as Redis. Reach for it when the same data is read far more often than it changes. The cost is stale data. See [What Is Caching](/hld/topic/what-is-caching).
- **Read replicas:** copies that serve reads while the main database takes writes. Reach for them when reads overload one database. A replica can lag so a user may not see their own write at once. See [Read Replicas](/hld/topic/read-replicas).
- **Sharding:** splits data across many databases by a key such as user id. Reach for it when writes or data outgrow one machine. Queries across shards get hard so it is usually one of the last blocks you add. See [Sharding](/hld/topic/sharding).
- **Search system:** a store such as Elasticsearch built for full text search with typos. Reach for it when a LIKE query on the database is too slow. It is a second copy of the data to keep in sync. See [Elasticsearch and Search Systems](/hld/topic/elasticsearch-and-search-systems).

---

## 6. Async Blocks

Some work does not need to finish before the user gets a reply. Async blocks move that work out of the request.

- **Message queue:** a buffer where a producer drops a job and one consumer picks it up later. Reach for it when work is slow or traffic comes in bursts. You must handle retries and duplicate jobs. See [Message Queues](/hld/topic/message-queues).
- **Publish subscribe:** a producer publishes an event to a topic and every subscriber gets its own copy. Reach for it when one event must reach many services. Flows get harder to trace. See [Publish Subscribe](/hld/topic/publish-subscribe).

![An order service sends a job to one worker and an event to three subscribers](../images/building-blocks-of-system-design/async.png)

*A queue feeds one worker while a topic feeds every subscriber*

A queue hands each job to one worker. A topic hands each event to every subscriber.

---

## 7. Storage Blocks

Databases are poor homes for big files. A 2 MB photo inside a table row makes backups huge and queries slow.

**Object storage** such as Amazon S3 keeps files as objects under a key inside a bucket. It is cheap per GB and very durable. Reach for it for images and videos and backups. Keep only the file key in the database. See [Object Storage](/hld/topic/object-storage).

Object storage and a CDN are the classic pair. Files live in the bucket and the CDN serves copies near users.

---

## 8. Observability Blocks

Once you have many blocks something will break and you need to know where.

- **Logs:** records of single events such as a failed order.
- **Metrics:** numbers over time such as error rate. Alerts fire on them.
- **Traces:** the path of one request across every service.

Logs and metrics cost storage at scale so teams sample them. See [Three Pillars of Observability](/hld/topic/three-pillars-of-observability).

---

## 9. From Symptom to Block

Interviewers describe a pain and never ask for a block by name. Map each pain to its block and its cost.

| Symptom | Block to Reach For | Watch Out For |
|---|---|---|
| The same menu query runs a million times a day | Cache | Stale data after a price change |
| One server hits 90% CPU at lunch | Load balancer with more app servers | Servers must be stateless |
| Users in far cities wait seconds for images | CDN | Old images after an update |
| Database reads are slow but writes are few | Read replicas | Replica lag |
| Data and writes no longer fit one database | Sharding | Queries across shards |
| Users wait 8 seconds while an email is sent | Message queue with workers | Retries and duplicates |
| One order event must reach kitchen and rider and analytics | Publish subscribe | Harder debugging |
| Photos and videos make the database huge | Object storage | Keep only the key in the database |
| Search by dish name with typos is slow | Search system | Keeping it in sync |
| Bots send 5,000 requests a minute with one key | Rate limiter | Blocking real users |
| Three apps call ten services directly | API gateway | One more critical hop |
| Services lose each other after servers restart | Service discovery | Stale registry entries |
| Nobody knows why checkout failed last night | Logs and metrics and traces | Storage cost |

---

## 10. Assembling a Design From Blocks

Back to Meera and the food delivery app. Assume a hypothetical city app with 2 lakh orders a day. She adds one block per requirement and says why.

> 💡 **Dry Run**
> 
> - **Core:** the app calls stateless app servers. Orders live in PostgreSQL because they need transactions.
> - **Reach the servers:** DNS maps the API name to a load balancer that spreads requests over three app servers.
> - **Photos:** images go to object storage and a CDN serves them near users.
> - **Menus:** a menu is read thousands of times per change so a cache serves it from memory.
> - **Search:** users type biryani with typos so dish names are copied into a search system.
> - **Placing an order:** payment is confirmed inside the request. Then one OrderPlaced event goes to the kitchen and rider and receipt services.
> - **Safety:** an API gateway checks login and rate limits each user.
> - **Result:** about ten blocks and each one maps to a requirement.

![The food app built from a gateway and load balancer and app servers and data blocks](../images/building-blocks-of-system-design/design.png)

*The food delivery app assembled from blocks*

Notice what she did not add. There is no sharding and no read replica. 2 lakh orders a day is about 2 or 3 orders a second and even a lunch peak ten times higher fits one well sized database. How a design grows with traffic is covered in [Scaling from Zero to a Million Users](/hld/topic/scaling-from-zero-to-million-users).

---

## 11. Every Block Has a Price

Each block solves one problem and brings new ones. It is one more thing to run and pay for and one more place to fail.

> **Golden Rule**
> 
> Never add a block because big companies use it. Add a block when you can name the symptom it removes and the cost you accept for it. A design with five justified blocks beats one with fifteen unexplained boxes.

---

## 12. Common Mistakes

These make a design busy without making it better.

- **Drawing every block on day one:** a college project with 1,000 users does not need sharding or Kafka.
- **A block without a reason:** saying add a cache without knowing which reads it serves.
- **Files in the database:** big photos and videos belong in object storage.
- **Forgetting backups for the front door:** one load balancer or one gateway with no spare is a [Single Point of Failure](/hld/topic/single-point-of-failure).

---

## 13. Questions Interviewers Ask

These questions test the blocks and the reason behind each.

- **What are the core building blocks of a web system?** DNS and load balancers for entry. Stateless app servers. A database with a cache. Queues for slow work. Object storage with a CDN. Logs and metrics and traces.
- **When would you add a cache?** When the same data is read much more often than it changes. Then say how stale entries are handled.
- **What is the difference between a message queue and publish subscribe?** A queue gives each message to one consumer. Publish subscribe gives each event to every subscriber.
- **Load balancer or API gateway?** A load balancer spreads traffic over copies of one service. A gateway is the single front door that routes to many services and handles login and limits. Large systems often use both.
- **How do you decide which blocks to include?** Start from the requirements. Add a block only for a named symptom and state its cost.

---

## 14. Quick Revision

Use this table to revise the whole map in two minutes.

| Point | Remember This |
|---|---|
| Building block | A standard component with one clear job |
| Four questions | What it is and what it removes and when and what it costs |
| Six layers | Entry and compute and data and async and storage and observability |
| Load balancer | Spreads requests over copies and skips dead ones |
| API gateway | One front door with login and routing and limits |
| Cache | Many reads of the same data with few changes |
| Replicas and shards | Replicas for heavy reads and shards when one machine is full |
| Queue and topic | Queue to one worker and topic to every subscriber |
| Object storage and CDN | Files in a bucket served near users |
| Golden rule | Add a block only for a named symptom and say its cost |

---

## 15. Where to Go Next

Each block on this map has a full lesson. Start with these.

- [What Are Load Balancers](/hld/topic/what-are-load-balancers): how traffic is spread.
- [What Is Caching](/hld/topic/what-is-caching): where caches sit and how they stay fresh.
- [SQL vs NoSQL](/hld/topic/sql-vs-nosql): how to pick the database.
- [Message Queues](/hld/topic/message-queues): how slow work leaves the request.
- [Object Storage](/hld/topic/object-storage): how large files are stored.
- [Scaling from Zero to a Million Users](/hld/topic/scaling-from-zero-to-million-users): the order in which blocks join a growing system.
