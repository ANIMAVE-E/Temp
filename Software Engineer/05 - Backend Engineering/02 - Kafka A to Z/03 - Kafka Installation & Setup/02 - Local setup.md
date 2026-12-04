# Local setup

*Kafka A to Z › Kafka Installation & Setup*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-3-kafka-installation-setup/kafka-a-to-z-local-setup

A single broker running on your machine, exactly what the previous topic ended with, is enough to learn the basics of producing and consuming. It is nowhere near enough to actually see replication leader election or ISR behave the way the last two modules described them.

This topic walks through running three brokers on that same one machine, forming a genuine small cluster you can watch and experiment on directly, without needing three separate physical computers.

Everything from here assumes the single broker setup from the previous topic already works on your machine, since this is really just that same process repeated three times with a few small, deliberate differences.

---

## 1. Why Bother Running More Than One Broker Locally

Every concept from replication factor to the in sync replica set to leader election only becomes observable once more than one broker actually exists. A single broker setup can never demonstrate any of it since there is nobody else to replicate to or fail over to.

Running three brokers as separate processes on one machine gives you a real, working multi broker cluster to poke at. You can kill one broker's process and watch leadership move, exactly the scenario the leader and follower topic described, all without touching any other computer.

This is not a toy simulation pretending to be a cluster. It genuinely is one. The controller election the replica assignment and the ISR tracking all run for real, just with all three brokers happening to share the same physical hardware.

This is exactly the same combined controller and broker mode covered at the end of the previous module, running on a small scale purely for learning rather than for any real production traffic.

The only thing this setup cannot teach you is anything related to actual network failures or hardware failures between separate machines, since every broker here shares the exact same disk and network interface underneath.

That single limitation aside, everything else about how the cluster behaves, how it elects leaders, and how it tracks replication is completely real and directly transferable to a genuine multi machine production cluster later.

---

## 2. Three Config Files, One Machine

Running three brokers on one machine means each one needs its own distinct identity, port, and data directory, or they would immediately collide with each other the moment more than one tried to start.

![Three separate property files, server-1 with node id one and port 9092, server-2 with node id two and port 9093, and server-3 with node id three and port 9094, each pointing to its own separate log directory](../images/kafka-a-to-z-local-setup/1788862494279-314209504.png)

*Three copies of the same base configuration file, each with just enough changed to keep the three brokers from stepping on each other.*

The simplest way to get here is copying server.properties from the previous topic three times, naming the copies something like server-1.properties, server-2.properties, and server-3.properties, then editing exactly three lines in each copy.

node.id has to be a different small whole number in each file, exactly matching the broker id concept from the broker topic. listeners needs a different port in each file since three processes cannot all bind to port 9092 on the same machine at once. log.dirs needs a different folder path in each file so the three brokers never write into each other's data.

A convention worth adopting from the very first attempt is matching the last digit of each port to the broker's node id, exactly as the example here does with ports 9092 9093 and 9094 for brokers one two and three, purely to keep everything easy to remember at a glance.

Everything else in the three files can stay identical. There is no need to touch replication settings, retention settings, or anything else covered in earlier modules just to get three brokers talking to each other locally.

---

## 3. Formatting Storage With One Shared Cluster Uuid

The previous topic's storage formatting step returns here with one important difference. All three brokers need to be formatted using the exact same cluster uuid rather than each generating its own.

![One shared cluster uuid being used to format three separate log directories, one for each of the three brokers](../images/kafka-a-to-z-local-setup/1788862496453-621796019.png)

*A shared uuid is what tells all three brokers they belong to the same cluster rather than three unrelated single node clusters that happen to be running nearby.*

Generating the uuid once, saving it somewhere you can paste from, and then running the format command three times, once per log directory, passing that same saved uuid each time is the reliable way to get this right.

Copying and pasting the exact same generated string three times, rather than retyping it from memory, is worth the small extra care since a single mistyped character produces the exact silent mismatch described in the note below.

> **A mismatched uuid produces three lonely brokers, not an error at startup**
> 
> Accidentally generating a fresh uuid for each broker instead of reusing one shared value does not fail loudly. Each broker starts up successfully believing it is the sole member of its own separate single node cluster, and they never discover each other. If your three brokers start fine but never seem to know about one another, a mismatched uuid during formatting is the first thing worth checking.

---

## 4. Starting All Three Brokers

With three properly formatted directories in place, starting the cluster means running the same kafka-server-start.sh script three separate times, each pointed at its own config file.

![Three separate terminal windows each running kafka-server-start.sh against a different server properties file, resulting in three separate running brokers](../images/kafka-a-to-z-local-setup/1788862496706-203540442.png)

*Three terminal windows kept open side by side is the simplest way to watch all three brokers' startup logs at once during your first attempt.*

Order rarely matters much for three brokers all part of the same pre-formatted cluster. Starting them one after another with a short pause between each, simply to watch each one's log confirm a clean startup, is a reasonable habit while you are still getting comfortable with the process.

If one of the three fails to start while the other two succeed, checking that specific broker's config file for a typo in its port or log directory is almost always the fastest path to a fix.

Once all three have printed their own ready to accept connections message, you have three real broker processes running side by side, each one aware of the other two through the shared metadata log covered in the controller topic.

---

## 5. Understanding The Port Layout

Because all three brokers share one machine's single network interface, ports are the only thing actually distinguishing one broker's address from another's from the outside.

![Three brokers on one machine listening on localhost port 9092, 9093, and 9094 respectively](../images/kafka-a-to-z-local-setup/1788862496956-46542453.png)

*Every client interacting with this cluster only ever needs to know one of these addresses to bootstrap into the whole cluster, exactly as the broker topic's listeners section described.*

A client connecting to any one of these three addresses can discover the other two automatically through the same metadata mechanism covered in earlier topics, which is why you only ever need to point a command at one bootstrap address rather than listing all three every time.

Listing more than one of the three addresses when connecting is still a reasonable habit even so, purely as a safety net in case whichever single broker you pointed at happens to be down at that exact moment.

---

## 6. Creating A Topic And Watching Replication Happen

With three brokers running, creating a topic with a replication factor greater than one finally has somewhere real to put those extra copies, which is exactly the payoff this whole setup has been building toward.

![Describing a topic called test-topic and seeing a leader of broker two with replicas spread across brokers one two and three all sitting in the in sync replica set](../images/kafka-a-to-z-local-setup/1788862496829-353339188.png)

*Seeing replicas genuinely spread across three different broker ids, rather than all sitting on the same single broker, is the real proof this setup is working correctly.*

Creating a topic with three partitions and a replication factor of three, then immediately describing it, is a great first experiment. Seeing partitions with different leaders spread across the three broker ids confirms Kafka is genuinely balancing this small cluster rather than favoring one broker.

From here, killing one broker's terminal process and re-describing the same topic is the natural next experiment, letting you watch leadership move to a surviving broker exactly the way the leader and follower topic described in theory.

The next section walks through exactly that experiment step by step, so keep this topic and its three running brokers open if you want to follow along directly rather than just reading about it.

---

## 7. Watching A Real Failover On Your Own Machine

Reading about leader election is one thing. Watching it happen on your own three brokers in real time is what actually makes the concept stick, and it takes only a few commands to set up.

Start by creating a topic with three partitions and replication factor three, then describe it to note exactly which broker currently leads which partition. Pick one partition and remember its leader's broker id.

Go to whichever terminal is running that leader broker and stop it, either through kafka-server-stop.sh or by closing that terminal window entirely to simulate a harder crash.

Immediately describe the topic again. The partition that lost its leader should now show a different broker id as leader, chosen from among the two remaining brokers, exactly matching the leader election sequence walked through in the leader and follower topic.

Restarting the broker you stopped and describing the topic once more shows it rejoining as a follower rather than automatically reclaiming leadership, which is precisely the preferred leader election behavior covered in that same earlier topic.

> 💡 **This exact experiment is worth repeating until it feels obvious**
> 
> Killing a broker and watching a partition's leader change is such a small, safe experiment on a local three broker setup that there is no real reason to only do it once. Repeating it a few times, killing a different broker each time, is one of the fastest ways to turn the theory from two modules ago into something you genuinely trust and understand rather than just remember.

---

## 8. Telling Three Brokers Apart Once They Are All Running

Once three brokers are running, whether in separate terminals or in the background, keeping track of which log belongs to which broker becomes its own small but real skill worth building early.

Each broker's own startup log clearly states its node id near the very top, which is the fastest way to confirm which broker a given terminal or log file actually belongs to if you ever lose track.

Naming log files or terminal tabs after the broker id from the start, rather than relying on remembering which window you opened first, avoids a surprising amount of confusion once you are several experiments deep into a session.

This small habit matters more than it sounds. A confusing local debugging session almost always turns out to be less about Kafka itself and more about simply losing track of which terminal window corresponds to which broker.

---

## 9. Running It As Background Processes Instead Of Three Terminals

Keeping three terminal windows open forever is fine for a first attempt and gets tedious quickly once you actually want to keep a local cluster running while doing other work.

Adding the standard background process operator to each start command, or wrapping each one in a small script, lets all three brokers keep running after you close or reuse those terminal windows, with their logs redirected to files you can check whenever you actually need to.

This convenience is exactly the same tradeoff any long running background service makes. It is easier to forget it is running, so keeping track of what you have started and being deliberate about stopping it later matters more once it is out of sight.

Redirecting each broker's output to its own clearly named log file rather than letting all three interleave into one place keeps this convenience from turning into a debugging headache the first time something actually goes wrong.

---

## 10. Stopping A Local Cluster Cleanly

kafka-server-stop.sh exists specifically for this and is worth using instead of forcefully killing broker processes, since a clean shutdown lets a broker leave the cluster gracefully exactly as the leader and follower topic described.

Stopping all three brokers and later wanting a genuinely fresh start means clearing out all three log directories and reformatting with a new shared uuid, exactly reversing the setup steps this topic just walked through.

Simply leaving old data directories around between experiments is usually fine and even convenient, letting you stop and restart the exact same cluster later and pick up right where you left off, topics and all.

Deciding upfront whether a given local cluster is meant to be a long lived personal sandbox or a quick disposable experiment saves you from second guessing later whether it is safe to delete its data directories.

---

## 11. Common Local Setup Mistakes

- Forgetting to change the port in one of the three config files, causing a startup collision
- Generating three separate uuids instead of reusing one shared value across all three formats
- Pointing two brokers at the same log.dirs by copy paste mistake
- Forgetting which terminal or background process belongs to which broker once several are running at once

Keeping the three config files clearly named and diffing them against each other whenever something feels off is a fast way to catch most of these before they cost real debugging time.

A quick side by side diff of all three config files against each other, checking that exactly the three intended lines differ and nothing else, is a genuinely fast sanity check worth running whenever a new broker refuses to join cleanly.

---

## 12. Quick Answers To The First Questions

#### 1. Can I run more than three brokers locally the same way

Yes. The exact same pattern extends to four, five, or more brokers, each simply needing its own config file with a unique node id port and log directory, all formatted with the same shared cluster uuid.

#### 2. Does running three brokers on one machine actually use three times the resources

Roughly, yes, since each is a genuinely separate Java process with its own memory footprint. This is rarely a problem for a modern development machine but is worth remembering if you try to run many more brokers locally at once.

#### 3. Do I need to reformat storage every time I restart my local cluster

No. Formatting is the one time step from the previous topic. Restarting an already formatted cluster is simply running kafka-server-start.sh again against the same already formatted directories.

#### 4. Can I mix this local multi broker setup with Docker instead of raw processes

Yes, and many people prefer exactly that, running three containers each configured the same way this topic describes. The underlying configuration ideas, unique node ids ports and log directories, stay identical either way.

#### 5. What happens if I only format one of the three directories by mistake

The two unformatted brokers fail to start with a clear error rather than silently joining incorrectly, since KRaft requires every broker's storage to be properly formatted before it will start serving at all.

#### 6. Can all three of my local brokers also serve as the controller quorum

Yes, this is exactly the combined mode described in the controller topic, and it is the natural default for a small local setup like this one where dedicating separate machines purely to controller duty would be unnecessary overhead.

#### 7. Will my local three broker cluster survive a full computer restart

Yes, as long as the log directories are not deleted. Starting the three kafka-server-start.sh commands again after a reboot resumes the same cluster with all its previous topics and data intact.

#### 8. Is there a faster way to script starting and stopping all three brokers at once

Yes. Wrapping the three start commands and the three stop commands into simple shell scripts is a common convenience once you are past the first few manual attempts and just want a quick, repeatable local cluster.

#### 9. Do I need three separate copies of the Kafka software itself, one per broker

No. All three brokers can run from the exact same single extracted Kafka folder. Only the configuration files, log directories, and running processes need to be separate, not the underlying installed software.

---

**Key Takeaways**

- Running three brokers on one machine is a genuine, real cluster, not a simulation, and it is the only practical way to see replication and leader election in action without multiple physical machines.
- Each broker needs its own node id, port, and log directory. Everything else can stay identical across the three config files.
- All three brokers must be formatted using the exact same shared cluster uuid or they will start successfully as three separate, lonely single node clusters instead of one real cluster.
- Creating a topic with a replication factor greater than one and describing it is the clearest proof this setup is actually working, showing replicas genuinely spread across different broker ids.
- kafka-server-stop.sh gives a clean, graceful shutdown consistent with how the leader and follower topic described a broker leaving a cluster on purpose.
- This same three broker pattern extends cleanly to more brokers or to Docker containers, since the underlying configuration idea never actually changes.
- Deliberately killing a leader broker and watching a partition's leadership move to a survivor, then watching it not automatically move back, is the single most valuable hands on experiment this setup enables.
- All three brokers can share one single installed copy of the Kafka software. Only configuration, data directories, and running processes actually need to stay separate.

