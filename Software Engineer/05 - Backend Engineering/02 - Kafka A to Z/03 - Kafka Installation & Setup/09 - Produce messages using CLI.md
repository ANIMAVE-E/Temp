# Produce messages using CLI

*Kafka A to Z › Kafka Installation & Setup*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-3-kafka-installation-setup/kafka-a-to-z-produce-messages-using-cli

Every topic in this module so far has managed a topic's structure without ever putting a single real message inside one. This is where that finally changes, and the entire producer module's theory becomes something you can actually watch happen.

The next topic mirrors this one from the reading side, so together the two form a complete, self contained loop you can run entirely on your own local cluster without needing any other application at all.

The CLI topic already named kafka-console-producer.sh in passing. This topic sits down with it properly, treating it as a genuine tool for testing and learning rather than a command mentioned once and forgotten.

Following along on your own local cluster while reading is worth doing here more than almost anywhere else in this series, since watching a message you personally typed land on a real broker is a genuinely different kind of understanding than reading about it.

---

## 1. Anatomy Of A Basic Producer Session

Starting this tool drops you into an interactive session that stays open, waiting for you to type, exactly the kind of live back and forth the console consumer topic right after this one will mirror from the reading side.

![Running kafka-console-producer.sh with the topic flag set to orders and bootstrap server localhost 9092, then typing a line and pressing enter which sends that line as one message to orders](../images/kafka-a-to-z-produce-messages-using-cli/1788865661928-139149890.png)

*Every line you type and confirm with enter becomes exactly one message. Nothing is sent until you press that key.*

--topic and --bootstrap-server are the only two flags strictly required to get started, matching the same pattern from every other CLI command covered in this module. The session then simply waits at a blank prompt for your first line.

That blank, waiting prompt is easy to mistake for the tool having frozen the very first time you run it, especially for anyone used to a command that prints something immediately. It is simply waiting patiently for you to start typing.

Each line you type, followed by pressing enter, becomes the value of one separate message sent to that topic. There is no batch mode here in the sense of typing several lines and sending them together. Every enter key press is its own message.

Underneath, the producer topic's own batching and linger.ms behavior still applies exactly as described there. Several quickly typed lines can still end up traveling to the broker together in one network batch even though each one remains a logically separate message.

This distinction, one logical message per line versus how many physically travel together in a network batch, is exactly the same separation of concepts the producer topic drew between an application's view of sending and the network's view of transmitting.

---

## 2. Sending Messages With A Key

A plain typed line only ever becomes a keyless message by default, which the partition topic already explained gets spread across partitions on rotation rather than deterministically. Sending a real key needs one extra pair of flags.

![Setting parse key to true and key separator to a colon, then typing a line reading customer dash 42 colon order placed which becomes a message with key customer-42 and value order placed](../images/kafka-a-to-z-produce-messages-using-cli/1788865662329-486917614.png)

*Two small properties turn a plain typed line into a proper key and value pair, unlocking the same deterministic partitioning covered back in the partition topic.*

Setting parse.key to true tells the tool to look for a separator character in each typed line and split it into a key and a value. key.separator decides exactly what character marks that split point, commonly a colon or a tab.

Choosing a separator character unlikely to appear naturally inside your actual test values, such as a tab rather than a comma, avoids accidentally splitting a line in the wrong place during a longer testing session.

This is genuinely useful for testing key based ordering firsthand. Typing several lines that share the same key and then confirming they all land in the same partition through a describe or a console consumer session makes the partition topic's hashing behavior concrete rather than theoretical.

A missing or mistyped separator character quietly falls back to the entire line becoming the value with no key extracted, which is worth checking first any time keyed messages do not seem to be landing where you expected.

---

## 3. Feeding A File Instead Of Typing Interactively

Typing messages one at a time by hand does not scale past a handful of quick tests. Redirecting a file's contents into the tool is the natural next step once you need more volume.

![The contents of a file called events.txt being piped into kafka-console-producer.sh, with every line in the file becoming its own separate message](../images/kafka-a-to-z-produce-messages-using-cli/1788865662406-328491931.png)

*The tool cannot tell the difference between a human typing and a file's contents arriving through a pipe. Every line, from either source, becomes one message the exact same way.*

This is a genuinely practical way to load a meaningful batch of realistic test data into a topic quickly, whether that data is hand crafted sample records or exported from somewhere else entirely.

Combining this with the key separator flags from the previous section lets one prepared file carry a whole realistic dataset of keyed messages, ready to replay against a topic as many times as a test scenario needs.

Keeping a small library of these prepared test files around for a team's most commonly tested topics saves real setup time compared to hand typing representative sample data fresh every single time.

---

## 4. Configuring Producer Behavior From The Command Line

The console producer is not a toy separate from the real producer client. Underneath it uses the exact same client library covered throughout the producer topic, and --producer-property exposes that same configuration directly.

![Passing producer property flags setting acks to all and compression type to zstd so the console producer behaves like a real configured client](../images/kafka-a-to-z-produce-messages-using-cli/1788865662484-853281611.png)

*Every setting from the producer topic, acks, compression, batching, and more, is available here through the exact same key value mechanism.*

This flag can be repeated as many times as needed, exactly like the --config flag on kafka-topics.sh covered in the create topic topic, letting you set acks compression.type or any other real producer setting for this specific test session.

Every setting works exactly the way the producer topic described it, since this really is the same client code underneath. There is no separate, simplified version of any of these settings specific to the console tool.

Testing how a topic behaves under acks=all specifically, or comparing message sizes with different compression types, becomes a hands on experiment rather than something you only ever reasoned about abstractly back in the producer topic.

This is genuinely one of the more underused features of this tool. Most people never look past the basic topic and bootstrap server flags, missing an easy way to actually observe producer behavior changing in response to real configuration.

Spending a few minutes now trying two or three different settings here is time well spent, turning a page of producer topic theory into something you have genuinely watched behave differently with your own eyes.

---

## 5. Ending A Session Cleanly

This interactive session does not have a dedicated quit command. It relies on a standard terminal signal instead, and understanding what that signal actually does underneath matters for trusting your test data actually arrived.

![Pressing control D to send an end of input signal which causes the producer to flush any buffered messages before exiting cleanly](../images/kafka-a-to-z-produce-messages-using-cli/1788865662561-723053600.png)

*Ctrl+D does not just close the window. It gives the underlying producer client a proper chance to flush anything still buffered first.*

Ctrl+D sends what terminals call an end of input signal, which this tool treats as a request to close cleanly. The underlying producer client, exactly the same one from the producer topic, gets a chance to flush any buffered messages before the process actually exits.

This mirrors the graceful shutdown philosophy covered for brokers in an earlier topic in this module, just applied to a producer client instead of a broker process. A clean signal beats an abrupt kill every time durability actually matters.

> **Forcibly killing the terminal window skips this flush**
> 
> Closing a terminal window forcibly, or using a hard kill on the process, does not give the producer client the same graceful chance to flush pending messages that Ctrl+D does. A handful of very recently typed lines could be lost this way. For any test where every message genuinely matters, always end the session with Ctrl+D rather than simply closing the window.

---

## 6. A Worked Practice Session

Combining everything from this topic into one short, realistic sequence is the best way to actually internalize it rather than reading each piece in isolation.

Start a session against a topic with parse.key and key.separator both set, and acks set to all through --producer-property. Type three lines all sharing the same key, then two more lines with a different key, then press Ctrl+D.

Even this small five message exercise touches almost every idea covered so far in this topic at once. Keys, producer properties, and a clean exit, all in one short, memorable sequence.

Following this immediately with a describe command and the console consumer from the next topic confirms both that every line arrived, using the offset count, and that same key lines landed together in one partition, exactly as the partition topic predicted.

Repeating this exact exercise a few times, changing which key groups get used and comparing the resulting partition assignments, builds a genuinely intuitive feel for hashing behavior that reading about it alone rarely provides.

---

## 7. What The Console Producer Is Not Good For

The producer topic already flagged this tool as existing purely for quick manual testing rather than production use, and it is worth being explicit about exactly why that boundary exists.

There is no delivery callback here the way a real application would use, covered in the producer topic's send patterns section. A failed send during an interactive session is easy to miss entirely since nothing forces you to watch every line's outcome carefully.

Scrolling back through the terminal after a session to check for any error text mixed in among your typed lines is a reasonable manual substitute, though it depends entirely on you actually noticing rather than being reliably alerted.

It also has no meaningful error handling or retry logic beyond whatever the underlying client defaults provide, and it was never designed to run unattended as a long lived service the way a real application producer would.

Treat this tool the same way you would treat any other quick debugging utility. It is excellent for confirming a topic accepts writes and behaves as expected, and it was never meant to be the thing standing between your business and real customer traffic.

---

## 8. Choosing A Serializer For The Console Producer

The producer topic explained that Kafka only ever moves raw bytes and that a serializer decides how application data becomes those bytes. The console producer defaults to the simplest possible choice for exactly this reason.

By default it treats every typed line as a plain string and serializes it that way, which is why the mailroom analogy and every other example throughout this series has stuck to simple text rather than structured formats.

This plain string default is also exactly why the console producer and console consumer pair together so naturally for testing. Both sides agree on the same simple format without either one needing any extra configuration.

A --property flag exists to swap in a different serializer for more advanced testing, such as sending raw bytes read from standard input, though this moves well past ordinary quick testing and into more specialized use.

For the overwhelming majority of learning and testing scenarios, the default plain string behavior is exactly right and matches whatever a matching console consumer session will expect to read back out.

Reaching for a different serializer only really makes sense once you are deliberately testing how a real application's custom serialization format behaves, which is a fairly advanced and uncommon reason to still be using this console tool at all.

---

## 9. Simulating A Realistic Load Test

Beyond sending a handful of manual test lines, this tool can approximate a light load test when combined with ordinary shell scripting, useful for a quick sanity check before reaching for a dedicated load testing tool.

Generating a file of many lines through a simple loop, then piping that entire file into the console producer exactly as covered earlier in this topic, pushes a meaningful volume of test messages through a topic in seconds.

Watching consumer lag climb and then settle back down during a burst like this, using the tooling from the CLI topic, is a good way to build a real feel for how a consumer group actually absorbs a sudden spike in traffic.

> **This is a sanity check, not a real performance benchmark**
> 
> The console producer was never built with raw throughput as a design goal the way a properly tuned application producer using batching and compression settings from the producer topic would be. Treat any numbers from this kind of quick test as a rough sanity check that things work end to end, not as a meaningful measurement of your cluster's real maximum throughput.

---

## 10. Common Console Producer Mistakes

- Forgetting parse.key and sending everything as an unkeyed message when order actually mattered for the test
- Force closing the terminal instead of using Ctrl+D and losing the last few typed messages
- Treating console producer output as proof a real application's producer configuration is correct rather than testing that application directly
- Not setting --producer-property acks=all when specifically trying to test a durability related scenario

Every one of these traces back to forgetting this is a testing tool with its own small quirks, not a lightweight stand in for exactly how your real application behaves.

Keeping that boundary clear in your head, testing behavior versus testing a real integration, avoids most of the confusion this list describes before it ever becomes a real problem.

---

## 11. Quick Answers To The First Questions

#### 1. Can the console producer send binary data instead of plain text

Not conveniently through typed input, since it fundamentally works line by line as text. Sending genuinely binary payloads is a job for a real application using the client library directly rather than this interactive tool.

#### 2. Does the console producer wait for the topic to already exist

It depends on the cluster's auto creation setting covered in the topic module. On a cluster with it disabled, sending to a nonexistent topic fails outright rather than silently creating one.

#### 3. Can I see confirmation that each message was actually written successfully

Not by default in a highly visible way during normal typing. Enabling verbose or debug level output on the underlying client can surface more detail, though the tool intentionally stays quiet during ordinary use.

#### 4. Is there a limit to how large one typed line or message can be

Yes, bounded by the same max.message.bytes setting covered in the producer topic that applies to any producer. An unusually large single line can fail for exactly that reason.

#### 5. Can multiple people run console producer sessions against the same topic at once

Yes, without any conflict. Kafka has no concept of one producer locking a topic. Any number of producers, console based or otherwise, can write to the same topic simultaneously.

#### 6. Does the console producer support sending a message with custom headers

Not through simple typed input by default. Headers, briefly mentioned back in the producer topic as part of a full record, generally require a real application using the client library directly rather than this text focused tool.

#### 7. What happens if I type a line containing the key separator character by accident with parse.key off

Nothing special. Without parse.key enabled, the entire line including that character is simply sent as the plain value with no key, exactly as any other typed line would be.

#### 8. Can I target a specific partition directly instead of relying on a key

Not through ordinary typed input in the common case. The partition topic already noted that manually targeting a specific partition bypasses the partitioner entirely and is an advanced option outside typical console producer use.

#### 9. Does closing my laptop or losing network mid session lose already sent messages

No. Any message the broker already acknowledged before the disruption is safely stored exactly as durably as any other Kafka write. Only messages still sitting unsent in the local buffer at the moment of disruption are at risk.

---

**Key Takeaways**

- Every line typed and confirmed with enter becomes exactly one message. This tool sends immediately per line rather than batching typed input together.
- parse.key and key.separator turn plain typed lines into real key and value pairs, making the partition topic's key based hashing something you can test directly.
- Piping a file's contents into the tool works identically to typing, making it a practical way to load a batch of test data quickly.
- --producer-property exposes the exact same configuration covered throughout the producer topic, letting acks, compression, and other real settings be tested directly from the command line.
- Ending a session with Ctrl+D gives the underlying producer client a proper chance to flush pending messages. Force closing the terminal skips that flush and can lose recent messages.
- This tool is for quick manual testing only. It lacks the delivery callbacks and error handling a real application producer needs and was never meant to run as an unattended service.
- It defaults to treating every typed line as a plain string, matching whatever a console consumer session on the other end expects to read back, and covers the overwhelming majority of ordinary testing needs.
- Piping a generated file of many lines through this tool approximates a light load test, useful as a rough sanity check but not a substitute for a real, properly tuned performance benchmark.

