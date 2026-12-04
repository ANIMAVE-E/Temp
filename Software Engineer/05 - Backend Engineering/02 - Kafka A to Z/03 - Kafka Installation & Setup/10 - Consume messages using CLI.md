# Consume messages using CLI

*Kafka A to Z › Kafka Installation & Setup*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-3-kafka-installation-setup/kafka-a-to-z-consume-messages-using-cli

The previous topic put messages into a topic from a terminal. This one reads them back out the exact same way, closing a loop that finally lets you watch data flow through a real Kafka cluster from end to end without writing a single line of application code.

kafka-console-consumer.sh is the mirror image of the tool from the last topic, built on the exact same consumer client library covered throughout the consumer and consumer group topics rather than any separate, simplified logic of its own.

This is a genuinely good moment to have a producer session from the previous topic still ready to use, since seeing your own typed messages come back out here is far more convincing than reading about the mechanism secondhand.

This also closes out Module 3 as a whole. Every command covered across this entire module, from installing Kafka for the first time to sending and reading real messages, now sits in your hands as something you have actually done rather than only read about.

---

## 1. Anatomy Of A Basic Consumer Session

Starting this tool immediately begins an open, live session, printing each message as it arrives rather than returning once and exiting the way most of the other CLI commands in this module do.

![Running kafka-console-consumer.sh with the topic flag set to orders and bootstrap server localhost 9092, which waits live and prints each new message as it arrives](../images/kafka-a-to-z-consume-messages-using-cli/1788866134953-667700844.png)

*Unlike almost every other command in this module, this one does not finish and return. It keeps running, printing new lines as new messages arrive, until you tell it to stop.*

--topic and --bootstrap-server remain the only two flags strictly required to get started, keeping this consistent with every other CLI command already covered throughout this module.

By default this session only shows messages produced after it started, exactly mirroring a brand new consumer group with no prior committed offset covered in the offset topic. Anything already sitting in the topic before you started this session stays invisible unless you ask for it.

This default surprises almost everyone the very first time. Running this command against a topic you know already has data in it, and seeing nothing print at first, is not a bug. It is exactly this default behavior working as intended.

---

## 2. New Messages Only Versus The Full History

That default behavior is not the only option, and the flag controlling it directly exercises one of the more powerful ideas from the offset topic, Kafka's ability to replay history on demand.

![The default consumer session showing only new messages from now on compared to the same session with the from beginning flag replaying the entire retained history first](../images/kafka-a-to-z-consume-messages-using-cli/1788866135349-386563498.png)

*This single flag is a direct, hands on demonstration of exactly the replay capability the offset topic argued sets Kafka apart from a traditional queue.*

Adding --from-beginning tells the session to start reading from the earliest offset still retained rather than only from this moment forward, printing every message still sitting in the topic before catching up to live traffic.

This is genuinely one of the best ways to internalize the offset topic's central claim. A traditional queue simply cannot show you this. Kafka can, on demand, with one flag.

Running the exact same command twice in a row with from-beginning both times, once against a completely fresh ephemeral group, reliably reproduces the entire history again identically, a small but genuinely convincing demonstration of durability in action.

---

## 3. Ephemeral Sessions Versus Real Consumer Groups

Every session so far in this topic has quietly been using a throwaway identity behind the scenes. Naming a real group changes that in a way worth understanding clearly.

![A session with no group flag using a throwaway group whose offsets are forgotten after it exits compared to a session with the group flag set to checkout-service using a real group whose offsets are committed and remembered](../images/kafka-a-to-z-consume-messages-using-cli/1788866135411-409902052.png)

*Without a name, this tool politely forgets everything the moment it exits. With a name, it behaves exactly like any other real consumer group covered in the consumer group topic.*

Without --group, the tool generates a random, temporary group id each time it starts, meaning its progress is never meaningfully remembered and restarting the session effectively starts over depending on other flags used.

Passing --group with an actual name makes this session a real, persistent member of that consumer group, exactly the mechanics covered in the consumer group topic, including committing offsets you can later inspect with kafka-consumer-groups.sh from the CLI topic.

A named group also means running the same command twice at once, in two separate terminals, splits the topic's partitions between them exactly as the consumer group topic described, another concept you can watch happen directly rather than only read about.

---

## 4. Printing Keys Alongside Values

By default this tool only prints a message's value, silently dropping the key even when one exists. The producer topic's key based testing only becomes fully visible here with one more property.

![Setting print key to true and key separator to a colon causing a message with key customer-42 and value order placed to print as customer-42 colon order placed](../images/kafka-a-to-z-consume-messages-using-cli/1788866135469-477463298.png)

*This is the exact mirror image of the console producer's parse.key property, letting you see on the way out exactly what you sent in on the way in.*

print.key set to true, alongside the same key.separator property from the console producer topic, prints both the key and the value together for every message, using whatever separator character you choose to divide them.

Using the exact same separator character on both the producer and consumer sides keeps a full round trip test looking identical on the way in and the way back out, making any unexpected difference immediately obvious.

---

## 5. Stopping A Session And What Happens To Its Progress

This session has no natural end the way a create or describe command does. Stopping it deliberately, and understanding what that stop actually means for its progress, matters more than it might first appear.

![Pressing control C to stop the consumer, with a named group's offset already committed as it read along the way](../images/kafka-a-to-z-consume-messages-using-cli/1788866135533-19681584.png)

*A named group does not lose its place when you stop it. It committed its progress continuously while it ran, exactly the way any real consumer group does.*

Ctrl+C is the standard way to stop this session. For a session running under a real named group, its committed offset already reflects everything it processed, and starting the same command again later resumes from that exact point rather than starting over.

> **An ephemeral session has nothing meaningful to resume**
> 
> A session run without --group generates a fresh random group id every single time it starts, so there is no meaningful prior offset to resume from even if one happened to be committed. Each run of an ephemeral session is its own independent pass through the topic, starting fresh according to whatever from-beginning setting was used that time.

---

## 6. Configuring Consumer Behavior From The Command Line

Exactly like the console producer, this tool exposes real consumer client settings directly through a dedicated flag rather than hiding them behind its own separate, simplified behavior.

--consumer-property works exactly like --producer-property from the previous topic, letting you set real settings from the consumer topic such as max.poll.records or fetch.min.bytes for this specific test session.

As with the producer side, this flag can be repeated as many times as a test scenario needs, with every setting behaving exactly as the consumer topic described since it truly is the same underlying client configuration.

This turns abstract settings from the consumer topic into something you can actually observe changing behavior, such as watching a smaller max.poll.records value visibly slow down how quickly a large backlog gets printed to the screen.

Trying this alongside the from-beginning flag against a topic already holding a meaningful amount of test data is a genuinely satisfying way to see the exact tradeoff the consumer topic described play out directly in your own terminal.

---

## 7. Using This Tool To Debug A Real Application's Consumer

Beyond pure learning, this tool earns its keep constantly during real debugging, letting you look directly at what a topic actually contains without touching or restarting whatever real application is supposed to be consuming it.

Running a quick ephemeral session with --from-beginning against a topic a struggling application claims is empty or malformed is often the fastest way to confirm whether the problem is really in the data itself or somewhere in that application's own code instead.

This kind of quick, ephemeral peek causes zero disruption to any real consumer group already reading that topic, since Kafka's publish subscribe model from the very first module of this series means one more independent reader never gets in anyone else's way.

---

## 8. A Worked Practice Session Completing The Loop

Picking up exactly where the previous topic's worked example left off turns two separate lessons into one complete, satisfying exercise.

Start a session against that same topic with --from-beginning, --group set to a real name, and both print.key and key.separator set to match what the producer session used. Watch every line you typed earlier print back out, keys included.

Stopping this session and running kafka-consumer-groups.sh from the CLI topic against that same group name afterward confirms its committed offset landed exactly where expected, closing the entire loop from typed input through storage, replication, and back out again as readable output.

This complete loop, produce, store, replicate, consume, confirm, is genuinely the entire Kafka A to Z model this whole series has been building toward, now something you have run yourself from a single terminal rather than only read about.

---

## 9. What The Console Consumer Is Not Good For

The same boundary the previous topic drew for the console producer applies here with equal force. This is a debugging and learning tool, not a production consumer implementation.

It has no real error handling, no meaningful way to process messages beyond printing them to a screen, and was never intended to run unattended as a genuine part of a production data pipeline the way a real application consumer would.

Keeping this boundary in mind is what lets you use the tool confidently and often without ever mistaking a passing manual check here for genuine confidence in a real application's own consumer logic elsewhere.

---

## 10. Formatting Output For Easier Reading

Plain printed values are readable for simple text but quickly become hard to scan once messages carry structured data such as JSON, and a couple of small techniques make a real difference here.

Piping this tool's output through a dedicated text formatting utility for structured data is a common and effective habit, turning a dense single line JSON message into something genuinely easy to read at a glance in the terminal.

Combining --property print.timestamp=true with print.key gives each printed line enough context, key, timestamp, and value together, to functionally recreate a simplified version of the describe topic's partition row for individual messages rather than whole partitions.

Building a personal habit of always enabling both of these properties by default during any real debugging session, rather than only the bare minimum flags, saves you from having to restart a session just to add context you realize partway through that you actually need.

---

## 11. Reading Multiple Topics At Once

This tool is normally pointed at exactly one topic name, but a whitelist style pattern flag exists for the less common case of wanting to watch several related topics in a single session.

This is a niche but genuinely useful option when debugging a small cluster of closely related topics that a naming convention groups together, letting one session show activity across all of them interleaved rather than needing several separate terminal windows.

This directly connects back to the naming convention discussion in the topic module, since a well chosen prefix pattern is exactly what makes this whitelist style matching actually useful rather than accidentally sweeping in unrelated topics.

> **Interleaved output from multiple topics loses easy attribution**
> 
> Watching several topics in one session makes it harder to tell at a glance which printed line came from which topic unless you also enable printing the topic name alongside each message. For focused debugging of one specific topic, a single topic session remains the clearer, simpler default.

---

## 12. Common Console Consumer Mistakes

- Expecting to see old messages without remembering to pass --from-beginning
- Forgetting print.key and assuming a topic has no keyed messages when it actually does
- Running repeated ephemeral sessions and being confused why progress never seems to persist
- Treating this tool's simple printed output as proof a real application's more complex consumer logic is correct

Every one of these traces back to the same root cause as the producer topic's own mistakes list. Forgetting this tool has its own small, deliberate quirks rather than perfectly mirroring a real application.

Working through both this list and the producer topic's equivalent list once, side by side, is a good way to notice how closely the two tools mirror each other in both capability and in the kinds of mistakes people make with them.

---

## 13. Quick Answers To The First Questions

#### 1. Can this tool read from a specific partition only, rather than the whole topic

Yes, through a partition flag that bypasses normal consumer group assignment entirely, useful for narrowly inspecting one specific partition rather than the whole topic at once.

#### 2. Does this tool show messages from internal topics like consumer offsets

Technically yes if you point it directly at that internal topic name, though the raw serialized format of internal topics is not meant for casual human reading the way an ordinary topic's plain text messages are.

#### 3. Can I combine from-beginning with a real named group

Yes, though from-beginning only actually takes effect the very first time that group connects with no prior committed offset, exactly the same rule the offset topic described for auto.offset.reset more generally.

#### 4. Does this tool automatically stop once it reaches the end of a topic's current data

No, by default it keeps the session open waiting for new messages indefinitely, exactly like a real application consumer would. A separate timeout flag exists for scripts that specifically need it to exit automatically after a period of inactivity.

#### 5. Is output printed in the same order the messages were originally produced

Within one partition, yes, exactly the strict ordering guarantee covered in the partition topic. Across multiple partitions being read at once, no particular interleaving order is guaranteed.

#### 6. Can I limit this session to only print a specific number of messages and then stop

Yes, through a max messages flag that automatically exits the session once that count is reached, which is genuinely useful for a quick peek at a topic without needing to manually stop a live, indefinitely running session.

#### 7. Does this tool support reading messages produced with compression enabled

Yes, transparently. Decompression happens automatically as part of the same client library covered in the producer topic, with no special flag or extra step required on the reading side.

#### 8. Can this tool consume from a topic secured with authentication

Yes, through the same command config properties file approach the CLI topic mentioned for passing authentication details, though a plain local learning cluster with no security configured never needs this at all.

#### 9. What happens if I run this against a topic that does not exist

It returns a clear error rather than hanging silently, consistent with how describe behaves toward a nonexistent topic, giving you an immediate, unambiguous answer rather than an unexplained wait.

---

**Key Takeaways**

- This tool stays open and live by default, printing new messages as they arrive, unlike most other CLI commands in this module which run once and return.
- --from-beginning is a direct, hands on demonstration of Kafka's replay capability, one of the clearest ways to see the offset topic's central claim in action.
- Running without --group uses a fresh throwaway identity every time with nothing meaningful to resume. Naming a real group makes this session a genuine, persistent consumer group member.
- print.key mirrors the console producer's parse.key, letting you see exactly what key and value combination actually arrived for each message.
- --consumer-property exposes the same real settings covered throughout the consumer topic, turning abstract configuration into something you can directly observe changing behavior.
- This tool is for learning and debugging, not production use. It lacks the error handling and real processing logic a genuine application consumer needs.
- A max messages flag limits a session to a fixed count and exits automatically, a genuinely useful quick peek option compared to an indefinitely running live session.
- Decompression happens transparently through the same client library covered in the producer topic, requiring no special handling on the reading side regardless of what compression type a producer used.

