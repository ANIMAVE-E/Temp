# List topics

*Kafka A to Z › Kafka Installation & Setup*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-3-kafka-installation-setup/kafka-a-to-z-list-topics

This is the simplest command in the entire toolbox, and simple is exactly why it deserves proper attention. A tool this easy to run tends to get used constantly, which means small habits around it compound more than almost anything else in this module.

The installation topic already used this exact command once, purely as a health check. This topic goes back and treats it as a real, everyday tool worth understanding fully rather than a one time verification step.

By the end you should reach for this command instinctively, the same way you would run a plain directory listing command to see what files exist before deciding what to do next.

---

## 1. Anatomy Of The List Command

Listing topics needs almost nothing beyond knowing how to reach the cluster, which is exactly why this is the shortest command in this entire module.

![Running kafka-topics.sh with the list flag and the bootstrap server flag pointing at localhost 9092, getting back orders payments shipments and the internal consumer offsets topic](../images/kafka-a-to-z-list-topics/1788864167527-990939814.png)

*Two flags and you get back every topic name the cluster currently knows about, nothing more and nothing less.*

--bootstrap-server is the only flag this command genuinely needs, exactly the same one covered throughout the CLI topic. There is no --topic flag here at all since the entire point is discovering names rather than already knowing one.

That absence of a topic flag is itself worth noticing. Every other kafka-topics.sh operation covered in this module names a specific topic. Listing is the one exception, existing precisely to answer what names exist before you can name one yourself.

---

## 2. List Versus Describe: Choosing The Right Tool

The very next topic in this module covers describe in full depth, and understanding the boundary between these two commands now avoids reaching for the wrong one out of habit later.

![List returning just topic names quickly and lightly compared to describe returning partitions leader replicas and isr information for each topic](../images/kafka-a-to-z-list-topics/1788864168010-254269574.png)

*List answers what exists. Describe answers how each one is actually configured and currently behaving.*

Reaching for list when you already know a topic's name and actually want its partition count or replication factor is a common early habit worth breaking quickly, since describe is the tool built for exactly that deeper question.

A simple mental rule handles nearly every case correctly. If the question starts with does this topic exist, reach for list. If it starts with how is this topic configured, reach for describe instead.

List genuinely shines specifically when the question is discovery rather than detail. What topics exist at all, is a particular name already taken, or has a topic I expected actually been created yet.

The previous topic's dry run habit of checking for an existing name before creating one is exactly this kind of discovery question, and list is precisely the tool built to answer it quickly.

---

## 3. Internal Topics Show Up Too

The topic module's section on Kafka's own internal topics mentioned the consumer offsets and transaction state topics living alongside ordinary ones. This command is where you actually see that firsthand.

![The list command showing orders payments and the internal consumer offsets and transaction state topics together, compared to the same command with an exclude internal flag showing only orders and payments](../images/kafka-a-to-z-list-topics/1788864168080-66333732.png)

*Internal topics are not hidden by default. A dedicated flag exists specifically for the times you want to see only the topics your own applications actually created.*

Seeing __consumer_offsets or __transaction_state appear in a plain list output the first time can be surprising if you forgot they exist. They are exactly the same internal bookkeeping topics covered back in the topic module, simply visible here like any other topic.

There is nothing wrong or unusual about their presence. They belong there exactly as much as any topic your own application created, simply serving Kafka's own internal bookkeeping instead of your business logic.

Passing --exclude-internal filters these out, which is a genuinely useful default to reach for whenever you specifically want to see only the topics your own team or application actually created.

Some teams build this flag into their own default alias or wrapper script for this command specifically because they almost never actually want to see internal topics during everyday work, only when deliberately investigating them.

---

## 4. Filtering A Long List

A small local cluster with a handful of topics never needs filtering. A busy production cluster with hundreds of topics is a completely different story.

![The list command piped through grep searching for orders returning only topic names containing the word orders](../images/kafka-a-to-z-list-topics/1788864168149-703268993.png)

*This is exactly the CLI topic's advice about piping output through ordinary text tools, applied directly to the single most commonly run command in this whole toolbox.*

Piping the output through a simple text search for a team's naming prefix, exactly the domain dot event convention from the topic module, is the fastest way to find every topic belonging to one team or one part of a large organization.

This is a direct, practical payoff for following that naming convention in the first place. A consistent prefix turns a simple text search into a reliable way to scope down a huge list to exactly what one team actually owns.

---

## 5. Watching A Cluster Grow Over Time

The installation topic showed this exact command returning an empty result on a brand new broker. That emptiness does not last, and watching how it changes tells a real story about a cluster's life.

![A fresh cluster where list returns nothing growing over time as topics get created into a mature cluster where list returns dozens of names](../images/kafka-a-to-z-list-topics/1788864168229-806651880.png)

*The same one command, run on the same cluster at two different points in its life, tells a genuinely different story each time.*

A cluster's topic count over time is itself a small but real signal worth occasionally glancing at. A count climbing steadily as new features ship is healthy. A count climbing rapidly with no clear reason is worth investigating, sometimes tracing back to the exact auto creation problem the topic module warned about.

Even without any special tooling, simply remembering roughly how many topics a cluster had last time you checked is enough of a baseline to notice when something has changed more than expected.

---

## 6. Using List As A Cheap Health Check

Beyond discovery, this command doubles as the simplest possible proof a broker is alive and answering correctly, exactly the role it played back in the installation topic.

A successful response, even an empty one, confirms the broker accepted the connection, resolved the request through its local metadata cache covered in the controller topic, and replied correctly, which is a meaningful amount of confidence from one very short command.

This makes it a genuinely good first command to try during any troubleshooting session, before reaching for anything more specific, since a failure here immediately narrows the problem down to basic connectivity rather than something deeper.

---

## 7. Scripting Against List Output

Because the output is just plain text, one topic name per line, it is trivially easy to feed into a script that needs to check whether a topic exists before doing something else.

A deployment script that checks whether its required topics are already present before starting an application, and fails loudly with a clear message if one is missing, is a genuinely good use of this command inside real automation.

This kind of guard rail catches a missing dependency during a controlled deployment step rather than letting an application fail confusingly later the first time it actually tries to produce or consume from a topic that was never created.

> **For anything beyond a quick check, prefer the admin client library**
> 
> The CLI topic already flagged that parsing plain text CLI output is somewhat fragile across versions. A quick existence check in a shell script is a reasonable use of list output directly. Anything more involved, such as programmatically comparing an entire expected topic set against reality, is better served calling the admin client library directly rather than parsing this text.

---

## 8. Topic Sprawl: When Listing Becomes Uncomfortable

A cluster that has been running for years under several different teams eventually accumulates topics nobody quite remembers the purpose of, and this command is exactly where that discomfort becomes visible.

This is not a flaw in the command itself. It is simply the moment a genuine organizational problem, unclear topic ownership, becomes impossible to ignore because you are now staring directly at its evidence.

Scrolling through hundreds of unfamiliar names with no clear ownership is a genuine operational problem, not just an aesthetic one, since it makes it hard to tell which topics are safe to clean up and which ones something critical still depends on.

Naming conventions from the topic module and a habit of checking this list before creating anything new, covered in the previous topic, are the two cheapest preventive measures against a cluster ever reaching this uncomfortable state in the first place.

Once sprawl has already happened, a periodic review pairing this list command with the consumer groups tooling from the CLI topic, checking which topics genuinely still have active producers or consumers, is the practical way to start identifying real candidates for cleanup.

---

## 9. Permissions For Listing Versus Creating

The previous topic covered create as a permission of its own on a secured cluster. Listing topics is typically a much lighter permission, often granted broadly since simply knowing a topic's name reveals little on its own.

A team member who cannot create or modify anything can often still list every topic on a cluster, which is exactly the kind of read only visibility that helps new engineers get oriented without granting them any power to actually change something.

Some especially sensitive environments do lock down even this level of visibility, treating topic names themselves as information worth protecting, though this is the exception rather than the common case for most Kafka deployments.

---

## 10. Building A Simple Topic Inventory Habit

Beyond one off checks, running this command periodically and saving its output somewhere is a genuinely cheap way for a team to keep a rough historical record of what existed on a cluster and when.

Comparing today's output against a saved copy from a month ago quickly surfaces both new topics nobody remembers approving and old topics that quietly disappeared, either of which is worth a quick conversation.

This does not need to be sophisticated. A scheduled script that saves the list output to a dated file is enough to turn an ad hoc command into a lightweight audit trail nobody has to think about day to day.

A small habit like this scales down to a single person maintaining one personal cluster just as well as it scales up to a whole platform team responsible for dozens of clusters across an organization.

---

## 11. Comparing List Output Across Environments

Most real organizations run more than one Kafka cluster, commonly separate development staging and production environments, and keeping their topic sets reasonably consistent matters for avoiding surprises during deployment.

Running list against two environments and diffing the results is a fast way to catch a topic that was created in staging during testing but never actually promoted to production, a common and easy to miss gap.

This same comparison also works in the opposite direction, catching a topic quietly created directly in production that never made it back into whatever staging setup or infrastructure code is supposed to mirror it.

Neither environment needs to match perfectly forever, since some topics genuinely belong only in one environment. The value here is simply making any drift visible so it can be a deliberate choice rather than an unnoticed accident.

---

## 12. Common List Topics Mistakes

- Being surprised by internal topics appearing and not knowing about the exclude internal flag
- Reaching for list when describe is actually the right tool for the question being asked
- Never filtering output on a large cluster and scrolling through hundreds of irrelevant names by hand
- Treating a growing topic count as automatically fine without ever asking why it grew

None of these are serious mistakes on their own. They are small frictions that add up, and every one of them disappears once the habits covered in this topic become second nature.

Revisiting this list after using the command a handful of times in real practice tends to make each point land more clearly than reading it cold the very first time through this topic.

---

## 13. Quick Answers To The First Questions

#### 1. Does listing topics show topics that are in the process of being deleted

Behavior here can vary slightly depending on version and timing, but generally a topic marked for deletion may briefly still appear until the deletion covered in the next relevant topic fully completes across every broker.

#### 2. Is there a limit to how many topic names this command can return

No hard limit exists on the command itself. A cluster with an extremely large number of topics simply returns a correspondingly large amount of output, which is exactly the scenario the filtering section addressed.

#### 3. Can I list topics from more than one cluster in a single command

No. Each invocation talks to exactly one cluster through its bootstrap server address. Comparing topics across two separate clusters means running this command twice and comparing the results yourself.

#### 4. Does list show anything about a topic's actual message volume

No. It returns names only. Volume, partition count, and every other detail require the describe command from the next topic or a dedicated monitoring tool.

#### 5. Is running list frequently a performance concern on a busy cluster

No. It reads from a broker's already cached local metadata, covered in the controller topic, rather than scanning actual topic data, making it extremely cheap to run even quite frequently.

#### 6. Does the order topics appear in have any meaning

Generally no. The order is not a guaranteed sort by creation time or any other meaningful property, so relying on output order for anything beyond casual reading is not a safe assumption.

#### 7. Can I list only topics matching a specific replication factor or partition count

Not directly through list itself, since it only returns names. Filtering by a property like replication factor requires combining list with describe, or better, calling the admin client library directly to query that structured information.

#### 8. Does a topic appear in the list the instant it is created

Yes. Because a broker's metadata cache updates as soon as the controller's metadata log propagates the change, covered in the controller topic, a newly created topic appears in list output essentially immediately.

#### 9. Is there a way to see who created each topic from list output

No. Plain list output carries no ownership or audit history. That kind of information needs to come from a separate access log, an infrastructure as code repository, or a dedicated cluster management tool tracking that metadata itself.

---

**Key Takeaways**

- Listing topics needs only the bootstrap server flag, making it the simplest command in the entire CLI toolbox.
- List answers what exists. Describe, covered next, answers how each topic is actually configured and behaving. Reaching for the right one avoids wasted steps.
- Internal topics like consumer offsets and transaction state appear in a plain list by default. The exclude internal flag filters them out when you only want topics your own applications created.
- Piping output through ordinary text filtering tools is the practical way to work with a long topic list on a busy production cluster.
- This command doubles as an extremely cheap, low risk health check, reading only from a broker's already cached metadata rather than touching real topic data.
- A steadily growing topic count is healthy. A rapidly growing one with no clear explanation is worth investigating, often tracing back to accidental auto creation.
- Saving list output periodically turns an ad hoc command into a lightweight historical record, useful for spotting unexpected new or missing topics over time.
- Diffing list output across environments such as staging and production is a fast way to catch a topic that exists in one but was never properly promoted to the other.

