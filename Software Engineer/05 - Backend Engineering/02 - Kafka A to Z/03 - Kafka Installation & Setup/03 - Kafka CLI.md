# Kafka CLI

*Kafka A to Z › Kafka Installation & Setup*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-3-kafka-installation-setup/kafka-a-to-z-kafka-cli

The last two topics already used a couple of these scripts without slowing down to explain them properly. This topic finally introduces the whole toolbox at once so the next several topics feel like using familiar tools rather than typing unexplained magic commands.

By the end you should be able to look at almost any Kafka command line example anywhere online and recognize what it is doing, even the very first time you see that particular flag.

Every one of these scripts is a thin, ordinary command line wrapper around the exact same client protocol a real application would use. Nothing here is a separate secret path into Kafka. It is the same front door every producer and consumer uses.

Treat this topic as a map rather than a manual to memorize line by line. Knowing which script exists for which job, and knowing you can always ask it for help, matters far more than remembering every flag up front.

---

## 1. Meeting The Toolbox

The bin folder mentioned back in the installation topic holds far more than the one server start script this series has used so far. A small family of purpose built scripts lives there, each doing one focused job well.

![The bin folder containing kafka-topics.sh for managing topics, kafka-console-producer.sh for sending messages, kafka-console-consumer.sh for reading messages, kafka-consumer-groups.sh for inspecting groups and lag, kafka-configs.sh for viewing and changing configuration, and kafka-storage.sh for formatting a broker's storage](../images/kafka-a-to-z-kafka-cli/1788862894319-272324703.png)

*Six scripts cover the overwhelming majority of everyday Kafka command line work. Everything else in bin exists for far more specialized situations.*

Notice the naming pattern. Every script starts with kafka dash and ends describing exactly what it does, which makes guessing a script's name from what you need surprisingly reliable once you have seen a handful of them.

---

## 2. The One Flag Every Tool Shares

Nearly every one of these scripts needs to know how to reach the cluster before it can do anything else, and they all ask for that in exactly the same way.

![Any kafka CLI command passing the bootstrap server flag pointing at localhost port 9092 which reaches the whole cluster through just one broker address](../images/kafka-a-to-z-kafka-cli/1788862894632-430990796.png)

*Learning this one flag once means you already know how to point every other script in this family at your cluster.*

The consumer topic and the broker topic both already explained why one bootstrap address is enough to reach an entire cluster. That same reasoning is exactly why every CLI tool only ever needs this one flag rather than a full list of every broker.

Older Kafka tutorials sometimes show a different flag connecting directly to ZooKeeper instead. That approach belongs entirely to the ZooKeeper dependent era covered in the controller topic and no longer applies to a modern KRaft based cluster.

Spotting that older flag in a tutorial is actually a useful, quick signal that the rest of the material you are reading may be written for an outdated version of Kafka and worth double checking against current documentation.

---

## 3. Discovering What A Script Can Do On Your Own

Memorizing every flag for every script is neither necessary nor realistic, and Kafka's own tooling makes that memorization unnecessary through one consistent shortcut.

![Running kafka-topics.sh with the help flag printing the full list of every flag that specific script accepts](../images/kafka-a-to-z-kafka-cli/1788862894697-80458432.png)

*Every single script in this family answers the exact same help flag with its own complete, current list of options.*

Appending the help flag to literally any of these scripts prints a full, current list of everything that specific tool accepts, which is consistently more reliable than trusting an old blog post or tutorial that may reference a flag from a since changed version.

> **Reaching for --help first is a genuinely good habit**
> 
> New Kafka versions occasionally add rename or deprecate flags on these scripts. Building the habit of checking --help before copying a command from memory or from an old tutorial is a small effort that avoids a surprising number of confusing, version specific mistakes later.

---

## 4. Windows Users Are Not Left Out

Every script this topic covers exists in two forms inside the same download, one for Mac and Linux shells and a matching one for Windows.

![The Mac and Linux kafka-topics.sh script sitting alongside an equivalent kafka-topics.bat script under bin/windows offering the exact same tool with the exact same flags](../images/kafka-a-to-z-kafka-cli/1788862894766-926986169.png)

*The underlying tool and its flags stay identical between platforms. Only the wrapper script format changes to match what each operating system's shell expects.*

A Windows user following any command shown in sh form throughout this series simply swaps the script name for its bat equivalent under bin/windows and keeps every flag exactly the same, since the actual behavior underneath is identical either way.

Many Windows developers instead choose to run everything inside a Linux environment such as WSL, mentioned back in the installation topic, purely to keep every command they type matching exactly what a tutorial or a colleague on Mac or Linux would show.

---

## 5. kafka-topics.sh: The One You Will Use Most

This single script handles creating listing describing and deleting topics, and the next four topics in this module each dedicate themselves to one of those four exact operations in full depth.

For now it is enough to know this one tool is your primary interface to everything the topic module covered conceptually, turning settings like partition count replication factor and cleanup policy into real flags you actually type.

Getting comfortable with this one script before moving on is worth the small extra time, since the four topics right after this one build directly on it rather than reintroducing it from scratch each time.

---

## 6. kafka-console-producer.sh And kafka-console-consumer.sh At A Glance

These two scripts let you send and read messages directly from a terminal without writing a single line of application code, which makes them the fastest way to sanity check that a topic is actually working end to end.

The console producer reads whatever you type, line by line, and sends each line as a separate message the moment you press return. The console consumer does the reverse, printing each message it receives as a new line in your terminal.

Neither script is meant for real production use. They exist purely for quick manual testing and learning, exactly the role they play across the produce and consume topics coming up later in this module.

Both scripts accept a range of extra flags for things like specifying a key alongside each message or choosing a starting offset to read from, most of which get their own dedicated attention in the two topics later in this module built entirely around them.

---

## 7. kafka-consumer-groups.sh: Watching Lag From The Terminal

This is the script that turns the abstract idea of consumer lag from the offset topic into a concrete number you can actually see on demand.

![Running kafka-consumer-groups.sh with the describe and group flags for checkout-service and getting back columns for group topic partition current offset log end offset and lag](../images/kafka-a-to-z-kafka-cli/1788862894831-528718292.png)

*Every column here maps directly onto a concept already covered. Current offset and log end offset are exactly the committed and latest offsets from the offset topic, and lag is simply their difference.*

Running this against any consumer group name shows exactly how far behind each of its partitions currently sits, making it the single fastest way to check consumer health without writing any monitoring code at all.

The same script can also list every consumer group currently known to the cluster, which is a quick way to spot the accidental group id collision problem the consumer group topic warned about earlier in this series.

It additionally supports resetting a group's offsets to a specific point, giving you a command line way to carry out the same kind of deliberate replay the offset topic described, without writing any custom application code to do it.

---

## 8. kafka-configs.sh: Reading And Changing Configuration Live

This script exposes the topic level overrides covered in the topic module directly from the command line, letting you inspect or change a setting like retention or cleanup policy on a topic that already exists.

It can also inspect and adjust broker level configuration, some of which can be changed on a running broker without a restart, which is a meaningfully faster path than editing server.properties and restarting the process for every small tweak.

Using this tool to change a topic's configuration on the fly and then immediately confirming the change with the same tool is a good habit, closing the loop rather than assuming a change applied correctly just because the command didn't error.

This same script is exactly what makes the topic level override note from the topic module practical to enforce day to day, since checking a topic's current effective configuration takes one short command rather than digging through documentation or guessing.

---

## 9. Admin Client Versus Console Tools

Every one of these scripts is really a thin wrapper around Kafka's own admin client library, the same library a real application could use directly to manage topics or inspect groups programmatically.

A real production system automating topic creation or monitoring lag typically calls that admin client library directly from its own code rather than shelling out to these scripts, which exist primarily for humans typing commands rather than for other programs to depend on.

Understanding this relationship helps explain why every flag on these scripts maps so cleanly onto concepts already covered in earlier modules. The scripts are not inventing new behavior. They are exposing exactly the same underlying operations application code would use.

This is genuinely reassuring the first time it clicks. Learning these command line flags is not throwaway trivia specific to a terminal. It is learning the same operations and the same vocabulary that later shows up again inside real application code using the client libraries directly.

---

## 10. Scripting Around The CLI

Because every one of these tools is an ordinary command line program, wrapping them in shell scripts for repeated tasks such as recreating a standard set of test topics is a completely normal and useful habit once you move past one off manual commands.

A small script that creates a handful of topics with your team's standard partition count and replication factor, run once after every fresh local cluster setup, saves retyping the same long commands over and over during routine development.

Checking such scripts into the same repository as the application code that depends on those topics is a good habit, keeping topic setup versioned and reproducible rather than living only in one person's shell history.

---

## 11. A Few Lesser Known Scripts Worth Knowing About

Beyond the six covered so far, a handful of more specialized scripts sit in the same bin folder for situations this series has already touched on conceptually.

- kafka-reassign-partitions.sh carries out the partition reassignment covered in the cluster and partition topics
- kafka-preferred-replica-election.sh triggers the preferred leader election covered in the leader and follower topic on demand
- kafka-log-dirs.sh reports which log directories on a broker are holding which partitions, useful when a broker is configured with multiple disks
- kafka-metadata-shell.sh lets you browse the cluster metadata log from the controller topic directly, mainly for deep troubleshooting

None of these come up in ordinary day to day work the way the earlier six do. Knowing they exist, and roughly which earlier topic each one connects back to, is enough for now. Reaching for their own --help output is the right move the day you actually need one.

Seeing this longer list is also a useful reminder that the CLI tooling was built alongside the actual features of Kafka itself rather than bolted on afterward, which is why nearly every concept from the last two modules has a matching command line tool somewhere in this folder.

---

## 12. Reading CLI Output Without Guessing

Several of these scripts print columnar, plain text output rather than a nicely formatted table, which can look intimidating the first time you run one against a busy cluster with many topics or many consumer groups.

Piping output through ordinary text processing tools already familiar from general command line work, such as filtering for one specific topic name or sorting by the lag column, turns a wall of text into exactly the answer you were looking for.

This is a genuinely transferable skill rather than something Kafka specific. Any comfort you already have with filtering and searching command line output applies directly here with no special Kafka knowledge required beyond knowing which column means what.

A short list of column headers, matched against the concepts each script's own topic in this series already explained, is usually all it takes to read even an unfamiliar script's output confidently on the first try.

---

## 13. Common CLI Mistakes

- Forgetting the bootstrap server flag entirely and getting a confusing connection error
- Copying an old ZooKeeper based command from an outdated tutorial that no longer applies to a modern cluster
- Using the console producer or consumer for anything beyond quick manual testing
- Not checking --help after a Kafka upgrade and hitting an unexpected flag change

Every one of these is a small, mechanical mistake rather than a sign of a deeper misunderstanding, and all four are easy habits to build out of once you have hit each one at least once.

---

## 14. Quick Answers To The First Questions

#### 1. Can these CLI tools connect to a remote cluster, not just localhost

Yes. The bootstrap server flag accepts any reachable broker address and port, local or remote, as long as network access and any required authentication are properly configured.

#### 2. Do I need administrator or root permissions to run these scripts

Not for running the scripts themselves. Whether a specific operation succeeds depends on the permissions configured on the Kafka cluster itself, which is a separate topic from operating system level permissions.

#### 3. Is there a single script that does everything instead of six separate ones

No, and this is a deliberate design choice. Each script stays focused on one job, which keeps its own help output short and its behavior easy to reason about compared to one enormous tool trying to do everything.

#### 4. Can I use these scripts against a cluster running an older Kafka version

Generally yes for common operations, though using a much newer CLI against a much older cluster occasionally hits a feature the older broker does not yet support. Keeping versions reasonably close avoids this entirely.

#### 5. Are there GUI alternatives to typing these commands by hand

Yes, several third party tools provide a visual interface over the same underlying admin client operations these scripts use. They are convenient for browsing but this series focuses on the CLI since it works everywhere with zero extra setup.

#### 6. Can I pass a properties file instead of typing every flag by hand

Yes. Most of these scripts accept a command config flag pointing at a properties file, which is especially useful once a connection needs several extra settings such as authentication details that would be unwieldy to type out every single time.

#### 7. Do these scripts work the same way against a cloud hosted Kafka service

Generally yes for the core commands, as long as the bootstrap server address and any required authentication are pointed at the hosted cluster correctly. The underlying protocol these scripts speak is the same regardless of who operates the brokers.

#### 8. Is output from these scripts safe to parse in an automated script

It works but is somewhat fragile, since plain text output format can shift slightly between versions. For genuine automation, calling the admin client library directly from code is the more stable long term choice over parsing CLI text output.

---

**Key Takeaways**

- A small family of purpose built scripts in the bin folder covers nearly all everyday Kafka command line work, each named clearly after the one job it does.
- Nearly every script shares the same bootstrap server flag to reach the cluster through just one broker address, the same reasoning covered back in the broker and consumer topics.
- Appending --help to any script prints its full, current set of options, which is more reliable than trusting an old tutorial that may reference an outdated or renamed flag.
- kafka-consumer-groups.sh turns the offset topic's committed offset, latest offset, and lag concepts into a real, on demand terminal report.
- Every one of these scripts is a thin wrapper around Kafka's own admin client library, the same interface a real application could call directly rather than shelling out to a script.
- The console producer and consumer scripts exist purely for quick manual testing and learning, not for real production traffic.
- A handful of lesser known scripts handle specialized jobs like partition reassignment and preferred leader election, directly connecting back to concepts covered in earlier modules.
- For genuine automation, calling the admin client library directly from code is more stable than parsing these scripts' plain text output, which can shift slightly between Kafka versions.

