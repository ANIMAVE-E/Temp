# Design a Social Network

*Low Level Design Interview Practice › More pages*

Source: https://algorithmxlr8.io/lld-problems/design-social-network

## Content

**11:57 PM in Bengaluru**.  
The Flipkart war room feels like a launchpad. Dashboards glow in the dim light traffic per second, inventory count

ers, Kafka lags, CPU & memory graphs. Some lines are green, a few turn amber, one or two flirt with red.

Thanks for reading Himanshu’s Substack! Subscribe for free to receive new posts and support my work.

Coffee cups clutter the table. Engineers sit quietly, not coding anymore. Code freeze happened days ago. Tonight is not about writing code, it’s about watching systems *perform*.

Someone whispers: *“T-minus 3 minutes.”*

At exactly **12:00:00**, the Flipkart banner flips to **Big Billion Sale**. Push notifications blast across India. **Crores of taps per second** slam into the system.

And somewhere in Pune, **Himanshu taps “Buy Now.”**  
This is the story of what happens next.

### **The Mall in the Cloud**

“Imagine Flipkart as a giant mall, but it exists in the cloud.”

- **CDN (Content Delivery Network)** → Like billboards all over India. Instead of fetching banners and scripts from Bengaluru, you read them from a server near your house. That’s why the homepage loads instantly.
- **WAF (Web Application Firewall) + API Gateway** → Like the mall’s main gate and security guards. They filter bots, block abusive traffic, and decide if Himanshu’s request is legitimate.
- **Load Balancers** → The traffic cops. A global LB sends Himanshu to the nearest regional data center (Mumbai, Chennai, Delhi). Then a regional LB routes him to a healthy server pod.
- **Microservices** → Inside the mall, each shop does one job: catalog, cart, payments, inventory, orders, notifications. They run inside Kubernetes, wrapped in a service mesh so they can talk securely.
- **Kafka** → The conveyor belt between shops. Instead of yelling, services drop messages on Kafka and others pick them up at their own pace.
- **Databases** → Stockrooms. Strict vaults (MySQL/Postgres) for money; wide bins (Cassandra/ElasticSearch) for catalog and search; fast drawers (Redis) for ultra-hot data like carts and stock.
- **Observability** → CCTV everywhere: Prometheus for metrics, Grafana dashboards, ELK logs, tracing. If one corridor jams, alerts ring instantly.

### **Himanshu’s Midnight Order, The Flow**

Let’s trace Himanshu’s iPhone order in real-time.

### **1. Homepage**

When Himanshu opens the app:

- **80% of the load** is served by **CDNs**: banners, images, JS.
- Dynamic API calls go through the **API Gateway**, where a **rate limiter**ensures one user/device/IP doesn’t flood the system. Suspicious ones get challenged.
- **Feature flags** (simple config switches) decide if Himanshu sees an experimental banner or a bank-specific promo.

The secret: by handling most stuff at the **edge**, core servers are shielded.

### **2. Search**

Himanshu types **“iPhone 15 Pro.”**

- The query hits the **Search microservice**, backed by **ElasticSearch**. Optimized indexes return results in ~50 ms.
- Each result needs prices/promos. Instead of hitting MySQL every time, the **Pricing service** pulls from **Redis**(periodically synced with MySQL).

Why not just MySQL? Because at this scale, even reading 10 million rows/sec would melt it. Redis handles micro-updates and insane read volume.

### **3. Product Page**

Himanshu taps the iPhone listing.

- **Catalog service** fetches structured product details from **Cassandra + ElasticSearch**.
- **Inventory service** checks **Redis** for stock count.
- That little line *“Only 3 left in stock” *is not fake. It’s updated in near real-time by **Kafka events** flowing from warehouse DBs.

This separation (catalog vs. inventory) avoids bottlenecks. Catalog = descriptive data (read-heavy). Inventory = small, hot, transactional counters.

### **4. Add to Cart**

Himanshu adds the iPhone to his cart.

- **Redis** is updated immediately (primary source for speed).
- An **async background write** persists the cart in **Cassandra** for durability.

Why this hybrid? Redis alone is too risky (data lost if memory crashes). Cassandra ensures persistence without slowing the hot path.

### **5. Checkout**

The **Order Orchestrator** takes charge. Think of it as a conductor ensuring the orchestra plays in sync:

1. Calls **Inventory** to reserve the item.
2. Confirms **address & delivery slot**.
3. Passes to **Payment Orchestrator**.

Every microservice call is logged with a correlation ID. If something goes wrong, engineers can trace Himanshu’s journey across dozens of services.

### **6. Reservation**

This is the heart of the system. Here’s how Flipkart avoids overselling:

- Acquire a **distributed lock** (via Redis/ZooKeeper) on the iPhone SKU.
- Check the **stock counter** in Redis.
- If enough units exist → decrement atomically.
- Create a **reservation TTL (5 minutes)** → Himanshu has this time to finish payment.
- Kafka event informs other systems: “Item reserved.”
- Release the lock.

If Himanshu fails to pay, stock auto-releases when TTL expires. That’s why 1000 iPhones don’t become 2000 oversold orders.

### **7. Payments**

Payments are unpredictable. Banks can be slow. Gateways can timeout.

The **Payment Orchestrator** is built for this:

- Generates an **idempotency key** so retries don’t double-charge.
- Chooses the best route (UPI/Card/Wallet) based on live success scores.
- Sets **hard timeouts** (e.g., UPI = 15 sec). If slow, retries on another gateway.
- Every transaction is logged in an **append-only ledger DB** → audit-proof, tamper-proof.

To Himanshu, this feels like: *“Processing your payment…”* even though in the backend, multiple retries and failovers may be happening.

### **8. Order Commit**

If payment succeeds:

- **Order service** writes the final record into **MySQL/Postgres (ACID-safe)**.
- Kafka events trigger:
- Notifications (SMS, email, push).
- Ekart logistics (nearest warehouse starts packing).

If payment fails? Himanshu sees a clear message not silence:

- *“Processing…”* if bank callback is late.
- *“Payment failed, stock restored.”* if reservation expires.

Predictable, honest UX > Silent failure.

### **Flash Sale Mechanics**

n a flash sale, lakhs of people hit *“Buy Now”* at the **same second**. Without guardrails, servers crash, stock oversells, and nobody is happy.

To stop this chaos, Flipkart uses five key tricks that work together.

First comes the **token bucket at the gateway**. Think of it like giving every user a handful of tokens maybe 10 per second.

Every time you send a request (like add to cart or check stock), you spend a token. If you run out, you wait.

This stops a single user or bot from hammering the system with thousands of requests while still letting normal customers through smoothly.

Next is the **waiting room (pre-queue)**. Imagine a stadium with only a few gates. If everyone pushes in at once, it’s chaos. Instead, the crowd waits outside, and security lets people in small waves.

That’s what happens here. You may see a “You’re in line” message for a few seconds, while the backend processes earlier requests. This way the system doesn’t collapse under sudden spikes, and users feel things are fair.

Now, the **hot key problem**. In Redis (or any cache), each product has a counter. During a flash sale, one product say the iPhone is requested millions of times.

That counter becomes a “hotspot” and one Redis server can melt under the load. The fix is **sharding**: split that iPhone counter into multiple smaller counters (like sku:iphone:a, sku:iphone:b…).

Updates spread across servers, and the system aggregates them when showing stock. This spreads the heat.

Another big issue is the **cache stampede**. Suppose a cache key (like the stock count) expires. Suddenly, thousands of requests rush to refresh it from the database at the same time, and the DB collapses.

The trick is **single-flight refresh**: the first request refreshes the data, and others just wait for that result instead of all hitting the DB.

Add in randomized expiries (jitter) so not everything expires together, and the system stays safe.

Finally, **reservation TTLs** keep things fair.

When Himanshu clicks *Buy Now*, the system reserves the item for him but only for a limited time (say 5 minutes). If payment succeeds, the item is his.

If he quits or fails to pay, the timer expires and the stock goes back into the pool. This prevents people from hoarding stock forever without completing the purchase.

### **Observability: Seeing Problems First**

During a flash sale, millions of people are buying at once. If something breaks, you can’t wait for users to complain you need to **spot problems instantly**.

That’s why engineers watch a few **golden signals** on dashboards all night.

### **Golden Signals (What They Watch)**

1. **Checkout speed** → Every checkout should finish fast. Target: under 300 ms for almost all users.
2. **Payment success** → At least 95% of payments should go through. If it drops, something’s wrong with a bank or gateway.
3. **Inventory locks** → Reserving stock should take less than 50 ms. If it’s slow, Redis or ZooKeeper is overloaded.
4. **Kafka lag** → Events (orders, stock updates, payments) should be processed within 2 seconds. If delayed, stock counts and notifications may be wrong.

### **What They Do When Things Break**

- If **Bank A fails** → router quickly sends less traffic to it and more to other banks.
- If **Redis shard is overloaded** → hot product counters (like iPhone) are split across multiple Redis keys to spread the load.
- If **Kafka is lagging** → new consumers are started, or non-critical traffic is paused, so important events catch up.
- Failures don’t shock the team. They *expect them*.

### **Midnight Failures**

- **12:12 AM** → UPI-X latency spikes. Router cuts share 30% → 2%. Wallets take over. Pending orders settle later.
- **Hot iPhone SKU overloads Redis** → counter is split across 8 shards. TTL jitter avoids synchronized expiries.
- **Kafka consumer lag** → engineers scale up consumers, backlog clears in minutes.
- **Cache stampede** → single-flight prevents collapse.

The system *bends but never breaks*.

> *In the weeks before Big Billion Day, engineers practice at **3 AM** when traffic is low. These are called **chaos drills**. They break things on purpose:*

- Kill a database server.
- Cut off a data center link.
- Pretend a bank goes down.

Every time, they practice how to recover. They write down what worked, update playbooks, and fine-tune alarms. So by the time the real sale night comes, **failures don’t surprise anyone** they’ve already seen them in practice.

That’s why during BBD night, there’s no panic and no “hero” trying to code last-minute fixes. Instead, it’s calm and methodical. Engineers sit with dashboards open, radios on, and checklists ready.

You’ll hear quiet voices say things like:

- *“Cut Bank-X traffic.”*
- *“Add more Kafka consumers.”*
- *“Turn off recommendations, keep checkout fast.”*

And it works. By sunrise, **crores of orders are confirmed**, warehouses are buzzing, and the war room finally relaxes. Another Big Billion Sale survived.

Thanks for reading Himanshu’s Substack! Subscribe for free to receive new posts and support my work.
