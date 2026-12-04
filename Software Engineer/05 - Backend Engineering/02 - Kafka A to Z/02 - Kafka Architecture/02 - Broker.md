# Broker

*Kafka A to Z › Kafka Architecture*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-2-kafka-architecture/kafka-a-to-z-broker

The last topic looked at a cluster from the outside. This one climbs inside a single broker and looks at what that one process is actually doing all day. Once you can picture the inside of one broker every cluster level idea from here on will make a lot more sense.

![A producer or consumer talking to network threads which hand a request to a queue then an IO thread which writes to the partition log on disk and touches the OS page cache](../images/kafka-a-to-z-broker/1788852192899-102676432.png)

*A single request walking through a single broker. Four stages. Network threads accept it. A queue holds it. An IO thread does the real work. Disk and page cache hold the result.*

---

## 1. A Broker Is Just A Process

Strip away the word broker for a second. What you actually have is one ordinary program running on one ordinary machine. It listens on a network port. It reads and writes files on disk. It is not magic hardware and it is not a special appliance you buy from a vendor.

Every broker in a cluster carries a small whole number called its broker id. That id is how the rest of the cluster refers to this specific machine in every piece of metadata from here on. Two brokers in the same cluster can never share the same id.

You can run a broker on a laptop for practice a rented cloud server for a small company or a large physical machine sitting in a data center. Kafka the software does not change. Only the resources available to it change.

Once you accept that a broker is just a process the rest of this topic stops feeling mysterious. Everything below is really just describing the parts of one ordinary program and the choices its authors made along the way.

---

## 2. What A Single Broker Actually Holds

A broker rarely cares about only one topic. In any real cluster a single broker ends up holding a mixed bag of partitions pulled from many completely unrelated topics at once with no relationship between them beyond happening to live on the same machine.

![Broker two holding the leader copy of orders partition one and payments partition zero alongside follower copies of clicks partition three and orders partition four](../images/kafka-a-to-z-broker/1788852193439-307042606.png)

*One broker holding a mixed bag of partitions from three unrelated topics. Some it leads. Some it only follows. Nothing here needs the partitions to be related.*

Notice something easy to miss in that picture. The same broker holds a follower copy of one orders partition while also leading a completely different orders partition. A broker's relationship to a partition is decided per partition. There is no such thing as one broker owning an entire topic.

- A broker can lead some partitions and follow others at the same time
- A broker has no concept of owning a whole topic only individual partitions
- Two partitions from the same topic can sit on completely different brokers
- How many partitions a broker holds depends entirely on cluster assignment not on the broker itself

This is exactly why a broker never needs to know or care what your topics mean to your business. It is handed a folder full of partition logs to look after and it looks after every one of them with the exact same code path regardless of whether the data inside is orders payments or sensor readings.

---

## 3. How A Broker Talks To The Network

A broker does not expose just one single door for everyone to knock on. It opens what Kafka calls listeners and a real production broker usually runs more than one of these at the same time for different kinds of traffic.

![Broker one exposing a PLAINTEXT listener on port 9092 for internal services an SSL listener on port 9093 for external clients and a CONTROLLER listener on port 9094 for other controllers](../images/kafka-a-to-z-broker/1788852193373-372112107.png)

*Three separate doors into the same broker process. Each listener can carry its own security rules and its own expected kind of visitor.*

A small local setup for practice usually gets away with a single plain listener and nobody thinks twice about it. A production broker handling real customer data almost always separates an encrypted listener for external facing traffic from a plain or lightly secured listener reserved for trusted internal services.

> 💡 **The listener mistake almost everyone makes once**
> 
> A broker has two closely related settings that sound like the same thing and are not. `listeners` is the address the broker actually binds to on its own machine. `advertised.listeners` is the address the broker tells clients to use when connecting. Running Kafka inside Docker or behind a load balancer without setting advertised.listeners correctly is one of the single most common first real bug every new Kafka user runs into. The broker binds fine. It starts fine. Then every outside client mysteriously fails to connect because the broker keeps handing out an internal address nothing outside the container can actually reach.

---

## 4. Following One Request Through A Broker

Vocabulary only goes so far. Watching one single request walk all the way through a broker makes the whole picture click into place. So follow one produce request from the moment it lands to the moment it gets acknowledged.

![Sequence diagram: a producer sends a produce request to a network thread which queues it for an io thread which appends to disk and confirms the write back up the chain](../images/kafka-a-to-z-broker/1788852193204-845485602.png)

*One produce request crossing four stages inside a single broker. Nothing here happens instantly. Each stage hands the work to the next one in line.*

**Stage one.** A small pool of network threads does nothing except accept incoming bytes off the wire and push a fully formed request onto an internal queue. These threads deliberately do the least possible work so they never become the bottleneck themselves.

**Stage two.** The request queue is just a waiting line. Under light traffic a request barely pauses here at all. Under heavy traffic this queue is exactly where a struggling broker starts backing up and requests start waiting longer than anyone would like.

**Stage three.** A pool of IO threads also called request handler threads pulls requests off that queue and does the actual work. For a produce request that means appending the message to the correct partition log sitting on disk.

**Stage four.** Once the write is safely on disk and any required replication has been confirmed the handler thread hands a response back through the network thread and out to the producer that has been waiting this whole time.

Notice that two separate thread pools are doing two separate jobs on purpose. Network threads stay light and fast so the broker never stops accepting new connections. IO threads absorb the heavier work so a slow disk never blocks the broker from talking to the network at all.

> **Why the OS page cache matters more than it sounds like it should**
> 
> A broker leans hard on the operating system's own page cache instead of building a private cache of its own. Recently written data tends to still be sitting in memory the moment a consumer asks for it which means Kafka can often serve a read straight from RAM instead of touching the disk a second time. This one design decision is a large part of why Kafka stays fast even while writing everything durably to disk on every single message.

---

## 5. Joining A Cluster

A broker does not simply come to life already knowing everything about the cluster around it. It goes through a short registration handshake with the controller quorum the very first time it starts up.

![A new broker registering its broker id and listeners with the controller quorum which sends back current cluster metadata before the broker marks itself ready](../images/kafka-a-to-z-broker/1788852193305-120017393.png)

*A brand new broker learns everything it needs to know from the controller quorum in one short exchange before it ever serves a single real request.*

The new broker sends over its broker id and the listener addresses it plans to serve on. The controller quorum records that this broker now exists and hands back the current cluster metadata so the new broker instantly knows about every topic and partition already in the cluster.

Only after this short exchange finishes does the broker mark itself ready and start accepting real traffic. A broker that crashed mid startup or lost network access partway through this handshake never reaches the ready state and the rest of the cluster simply treats it as not there yet.

This same registration step is also how the cluster notices a broker restarting after a crash. The broker reconnects announces itself again and the controller reconciles what it already knew about that broker id with whatever the broker reports about its own local state.

---

## 6. Broker Configuration That Actually Matters

A default Kafka broker configuration works fine for a first experiment and starts showing its limits the moment real traffic shows up. A short list of settings tends to matter far more than the dozens of other options most people never touch.

- broker.id gives this broker its permanent identity inside the cluster
- log.dirs tells the broker which disks or folders it is allowed to store partition logs on
- num.network.threads controls how many threads accept incoming connections
- num.io.threads controls how many threads actually read and write partition logs
- log.retention.hours and log.retention.bytes decide how long data sits around before Kafka clears it out

### 6.1 Spreading Log Directories Across Multiple Disks

A single broker can be told to use several separate disks at once through log.dirs rather than being limited to one. Kafka spreads new partitions across those disks on its own which lets one broker push more total throughput than any single disk could handle alone.

This setup is usually called JBOD which simply stands for a bunch of separate disks working independently rather than a single combined volume. It is a cheap way to grow one broker's storage and speed without buying a single enormous and expensive drive.

### 6.2 Sizing Network And IO Threads

Too few network threads and a broker starts rejecting or delaying new connections even though its disks sit mostly idle. Too few IO threads and requests pile up in the queue while network threads sit around waiting with nothing useful to hand off.

There is no single perfect number here. The right setting depends on how many cores the machine actually has and whether the workload leans more on network chatter or on raw disk writing. Most teams start from Kafka's sensible defaults and adjust only once real monitoring shows an actual bottleneck.

### 6.3 Running Several Brokers On One Machine

Anyone learning Kafka on a single laptop usually ends up running three separate broker processes side by side each with its own port and its own log directory just to get a real multi broker cluster to practice against.

That setup is genuinely useful for learning and completely defeats the actual point of a cluster in production. If the one laptop loses power all three of those brokers disappear at exactly the same moment which is precisely the single point of failure a real cluster exists to avoid.

A production cluster does the opposite on purpose. Each broker gets its own physical or virtual machine so that one piece of failing hardware only ever removes one broker's share of the cluster's total capacity rather than the whole thing at once.

---

## 7. Restarting A Broker Without Anyone Noticing

Brokers do not run forever untouched. Software needs patching machines need occasional maintenance and configuration sometimes needs to change. None of that should mean the whole cluster goes dark while it happens.

A broker shutting down cleanly tells the controller it is about to leave before it actually stops. The controller uses that warning to move leadership for every partition that broker was leading over to an already caught up follower first.

Compare that to the broker crash covered in the cluster topic. A crash gives the cluster zero warning so the controller only finds out through a missed heartbeat and only then starts picking new leaders. A clean shutdown skips that entire detection delay because the broker announces its own exit ahead of time.

> **Why you only ever restart one broker at a time**
> 
> Restarting several brokers at once for the same rolling upgrade feels faster and is exactly how a cluster loses durability by accident. If two brokers holding copies of the same partition both go down together the third copy is suddenly carrying the entire partition alone with no safety net left. A proper rolling restart takes down exactly one broker waits for every partition it was involved in to fully recover and only then moves on to the next one.

### 7.1 Why Order Matters During A Rolling Restart

The controller quorum itself needs to stay healthy through this whole process. Taking down too many controller eligible brokers back to back risks the quorum losing the ability to agree on anything at all which is a much bigger problem than a single regular broker being briefly unavailable.

Most teams restart brokers in a fixed careful order watching under replicated partitions fall back to zero after each one before touching the next. It is a slow deliberate process by design and that slowness is exactly what keeps it invisible to everyone using the cluster.

---

## 8. Metrics Worth Watching On Every Broker

A broker that looks fine from the outside can already be struggling underneath. A short list of metrics catches almost every real world problem long before it turns into an outage anyone notices.

- UnderReplicatedPartitions should sit at zero almost all the time
- RequestHandlerAvgIdlePercent shows how much headroom the IO thread pool still has left
- ActiveControllerCount should equal exactly one across the entire cluster never zero and never more than one
- BytesInPerSec and BytesOutPerSec show the real traffic a broker is actually pushing
- RequestQueueSize climbing steadily is an early warning that IO threads cannot keep up

A nonzero UnderReplicatedPartitions count lingering for more than a few seconds usually means a broker somewhere is struggling to keep up with replication and deserves attention right away rather than being written off as noise.

A request handler idle percentage that keeps dropping toward zero is a broker quietly running out of IO capacity. By the time producers and consumers actually notice slower responses this number has usually already been dropping for a while.

ActiveControllerCount is a small metric that catches a large problem. Seeing it read zero across every broker at once or seeing it read one on more than a single broker at the same time both point at a controller election gone wrong and deserve immediate attention.

---

## 9. Why More Brokers Usually Beats One Bigger Broker

Buying one enormous machine and running a single broker on it is technically possible and rarely the right call. Kafka was designed from day one around spreading load across many ordinary machines rather than depending on one exceptional one.

A single very large broker still has exactly one network interface exactly one set of disks and exactly one chance to crash and take everything with it. Splitting the same total capacity across three or five ordinary brokers spreads out every one of those limits at once.

This is the same lesson the cluster topic already covered from the outside. Seeing it again from inside a single broker just makes the reasoning land harder. A broker has a ceiling. A cluster raises that ceiling by adding more brokers rather than asking one broker to somehow go past its own limits.

---

## 10. What Actually Slows A Broker Down

In the real world a struggling broker is almost never struggling because Kafka's code is slow. It is struggling because of a small handful of very physical bottlenecks that show up again and again across completely different companies.

Disk throughput is usually the first ceiling a broker hits. Kafka writes fast because it only appends but a disk still has a maximum number of bytes it can absorb per second and a broker asking for more than that simply has to wait its turn.

Too many partitions crammed onto one broker is the second common culprit. Every partition carries a small amount of bookkeeping overhead and enough partitions piled onto one broker starts eating memory and file handles before the actual message volume ever becomes the real problem.

A shrinking page cache is a quieter third cause. If a broker's available memory keeps getting squeezed by other processes on the same machine reads that used to come straight from memory start hitting disk instead and everything downstream slows down together.

Network saturation rounds out the usual list. A broker serving many producers and many consumer groups at once is pushing and pulling a genuinely large amount of traffic and a maxed out network interface will bottleneck a broker no matter how fast its disks are.

---

## 11. Quick Answers To The First Questions

#### 1. Can one broker be the leader for every partition it holds

Yes that is entirely possible on a small or lightly loaded broker. There is no rule requiring a broker to be a mix of leaders and followers. It is simply common in a real cluster because assignment spreads leadership around on purpose.

#### 2. Does a broker need to know what a partition's data actually means

No. A broker treats every partition as an opaque append only log of bytes. It has no idea and no need to know whether that data represents an order a sensor reading or anything else.

#### 3. What happens if a broker's disk fills up completely

The broker can no longer accept new writes for partitions stored on that disk and will start returning errors to producers until space is freed. This is exactly why retention settings and disk monitoring matter well before a disk actually fills.

#### 4. Do all brokers in a cluster need identical hardware

No. Kafka does not require it though many teams keep brokers roughly similar on purpose simply to keep capacity planning predictable and to avoid one weaker machine quietly becoming the cluster's bottleneck.

#### 5. Is advertised.listeners only relevant for cloud or container setups

It matters anywhere a broker's own view of its address differs from what a client outside actually needs to use which includes plenty of on premise setups involving load balancers or multiple network interfaces and not only Docker or the cloud.

#### 6. Can a single broker process also act as a controller

Yes. Modern KRaft clusters can run in combined mode where the same broker process also takes part in the controller quorum. Larger clusters often instead dedicate a small handful of machines purely to the controller role and keep them separate from the brokers serving regular traffic.

#### 7. Does restarting a broker lose the data it was holding

No as long as its log directories sit on persistent disk. A restart only clears out what was sitting in memory such as the page cache. Every message already written to a partition log is still sitting right there on disk waiting for the broker to come back and read it.

Everything in this topic has been about a broker treating a partition as nothing more than an opaque log of bytes. The next topic turns that around and looks at what a topic actually is from the outside and why its configuration shapes so much of how a broker ends up behaving underneath it.

---

**Key Takeaways**

- A broker is an ordinary process identified by a permanent broker id. It is not special hardware and it does not know or care what the data inside its partitions actually means.
- One broker holds a mixed bag of partitions pulled from many unrelated topics and can lead some partitions while simply following others at the same time.
- Listeners are the doors a broker exposes to the network. Mixing up listeners and advertised.listeners is one of the most common early Kafka mistakes.
- A request crosses four stages inside a broker. Light network threads accept it. A queue holds it briefly. Heavier IO threads do the real disk work. A response travels back the same path.
- A broker registers with the controller quorum on startup to learn the cluster's current metadata before it ever marks itself ready to serve real traffic.
- Real world broker slowdowns almost always trace back to disk throughput too many partitions a shrinking page cache or network saturation rather than to Kafka's own code.

