# Retry topics

*Kafka A to Z › Retry & Dead Letter Topic*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-16-retry-dead-letter-topic/kafka-a-to-z-retry-topics

Retry topics ties together everything Retry concept and Fixed backoff and Exponential backoff have each introduced into one complete configuration picture. What actually creates all these retry topics behind the scenes.

Nothing in this topic is a new concept on its own. It simply shows where the pieces from the last three topics actually live inside real configuration code.

Spring Kafka itself does this automatically the moment it sees a listener configured for non blocking retry. This topic covers exactly how that automatic creation works and the full range of settings controlling it.

This is the fourth topic in Module 16. Dead Letter Topic and DLT consumer come right after this one and go deep into the final stage every retry chain this topic configures eventually reaches.

---

## 1. Two Ways To Configure

Neither approach is secretly better. The choice mostly reflects how an application is organized and how many listeners actually need this behavior at once.

A team can configure non blocking retry either through the @RetryableTopic annotation placed directly on a listener method or through a RetryTopicConfiguration bean shared across many listeners at once.

![The RetryableTopic annotation configured per listener method versus a RetryTopicConfiguration bean configured once and shared across many listeners](../images/kafka-a-to-z-retry-topics/1791097059931-785805575.png)

*The annotation suits a single listener with its own specific needs while the bean suits an application wanting one consistent retry policy applied uniformly across many different listeners at once.*

A single listener with truly unique retry needs usually fits the annotation style well since every setting lives right next to the method it governs. An application with dozens of listeners sharing one consistent policy usually benefits more from a single bean since updating one setting there applies everywhere at once.

---

## 2. What Gets Created

Seeing the full list spelled out like this is often the moment a team first realizes how much infrastructure one small annotation actually produces behind the scenes.

Once Spring Kafka sees the attempts count and backoff settings it creates every intermediate retry topic plus the dead letter topic and wires a listener endpoint for each one without any manual topic creation.

![Spring Kafka reading an attempts value of four and creating orders-retry-0 and orders-retry-1 and orders-retry-2 and orders.DLT while wiring a listener endpoint for each automatically](../images/kafka-a-to-z-retry-topics/1791097060290-555980143.png)

*This automatic wiring is exactly the built in support Retry concept already previewed. A team never needs to hand write a separate @KafkaListener method for each retry stage.*

> 💡 **Think**
> 
> A listener is configured with attempts set to three. How many retry topic stages actually get created before the dead letter topic.

Two retry topic stages. The first attempt happens on the main topic itself so three total attempts means one original try plus two retries before the dead letter topic.

---

## 3. The Attempts Setting

This single setting quietly controls more than just how many times a record is tried. It also controls how many topics get created and how long the whole chain stays around.

The attempts value covers the entire sequence including the very first try on the main topic and not just the retries that follow it.

![attempts set to four breaking down into one original try plus three retry topic stages before the dead letter topic](../images/kafka-a-to-z-retry-topics/1791097060413-279577375.png)

*Getting this breakdown right matters when planning capacity since the actual number of retry topics created is always one less than the configured attempts value.*

---

## 4. Filtering Exceptions

Skipping the retry chain for a hopeless exception type is not just an optimization. It also keeps the dead letter topic's diagnostic headers honest about what kind of failure actually happened.

The same retryable versus non retryable exception classification from Module 15 extends here through include and exclude filters that decide which exceptions actually enter the retry topic chain at all.

![A thrown exception checked against an exclude list first and skipping straight to the dead letter topic if listed there or otherwise flowing through the retry topic chain](../images/kafka-a-to-z-retry-topics/1791097060499-454412549.png)

*An excluded exception type skips the entire chain and lands directly on the dead letter topic. This saves every retry topic stage for exceptions that actually have a real chance of succeeding on a later attempt.*

Listing a parent exception type excludes every subclass of it too and this is often more practical than listing each specific subclass individually.

---

## 5. Naming And Topic Settings

None of these settings change the retry behavior itself. They control how the resulting infrastructure looks and who gets to manage it day to day.

The default naming pattern appends retry and a stage number to the original topic name though a team can customize this suffix through the same configuration if a different naming convention fits better. Staying consistent across every listener matters more than which exact pattern gets chosen.

Spring Kafka applies sensible defaults for partition count and replication factor when creating these topics though a team can override them when the defaults do not fit a specific environment. A single partition is often enough for a retry topic since volume there is usually far lower than main topic volume.

A team can also control whether Spring Kafka creates these topics automatically or expects them to already exist and this matters in environments where topic creation is managed through a separate infrastructure process. Disabling automatic creation shifts that responsibility onto whatever provisioning process already manages the cluster.

---

## 6. Chain Timeout

Think of this setting as an outer boundary wrapping the whole attempts and backoff math. Whichever limit actually gets hit first is the one that sends a record to the dead letter topic.

Beyond the per stage backoff settings a team can also configure an overall timeout bounding how long a record may spend moving through the entire chain before it gets routed to the dead letter topic regardless of remaining attempts.

This overall timeout acts as a safety net separate from the attempts count itself and catches cases where backoff math alone would otherwise let a record retry for an unexpectedly long total duration.

---

## 7. Recoverer And Monitoring

Neither piece here is new on its own. What matters is remembering both still apply even though the delivery mechanism underneath them looks completely different now.

Recovery's ConsumerRecordRecoverer concept still applies once a record finally reaches the dead letter topic stage and lets a team layer the exact same logging and alerting patterns on top of this entirely different delivery mechanism.

A monitoring dashboard built for this approach should show every retry topic stage side by side rather than treating each one as an unrelated separate topic since together they represent one logical retry journey for a single listener. A backlog appearing consistently at the same stage across many records is often a strong signal pointing at a configuration issue rather than ordinary transient failures.

---

## 8. Testing It

Writing this test even once early on builds confidence that the whole configuration actually behaves the way the annotation or bean settings suggest it should.

An integration test using an embedded broker can verify the entire chain end to end and confirm both that the correct number of retry topics actually exist and that a persistently failing record eventually lands on the dead letter topic.

This kind of end to end test catches configuration mistakes a unit test focused on just one piece of the chain would likely miss entirely.

---

## 9. Migrating From Blocking Retry

Nothing about this migration needs to happen all at once across an entire application. A team can move one listener at a time and compare behavior directly before touching the rest.

A listener currently using Module 15's DefaultErrorHandler can switch to this approach without changing its core business logic since the method body itself stays untouched.

The real migration work lies in choosing attempts and backoff settings that fit the new mechanism and in updating monitoring to watch the new retry topics rather than watching partition lag on the main topic.

---

## 10. The Order Event Example

This same four-line annotation is the entire configuration needed for the whole chain this example walks through and nothing more was written by hand anywhere.

Picking the order event example back up handleOrderEvent now carries a full @RetryableTopic configuration with attempts set to four and automatically creates its entire retry chain.

![attempts set to four on handleOrderEvent automatically creating orders-retry-0 and orders-retry-1 and orders-retry-2 and orders.DLT while the order succeeds on orders-retry-1](../images/kafka-a-to-z-retry-topics/1791097060636-116643689.png)

*Every piece of infrastructure this order needed came from one single annotation. Nothing here required manually creating a topic or writing a separate listener method for any individual stage.*

---

## 11. Common Mistakes

Treating this entire configuration as a copy paste starting point without actually reading what each setting does leads to behavior nobody on the team fully understands later.

Setting attempts far higher than any real dependency actually needs just stretches out the time a truly unrecoverable record spends bouncing through the chain before anyone reviews it.

Assuming the attempts count equals the number of retry topics created overlooks that the first attempt happens on the main topic itself rather than on a dedicated retry stage.

Leaving every listener's retry configuration undocumented makes future changes risky since nobody can tell at a glance whether an existing value was deliberate or accidental. Recording which configuration style a listener uses and why alongside its attempts and backoff values saves the next engineer real effort.

Forgetting to configure topic creation settings correctly for an environment with a separate provisioning process can lead to a listener failing at startup when it expects to create topics it is not actually allowed to create.

Mixing inconsistent naming patterns across different listeners in the same application makes monitoring noticeably harder than sticking with one consistent convention everywhere.

---

## 12. Where This Fits

Thinking of this Module as a short story helps. The first three topics set up the idea and the delay strategies. This topic is where those ideas finally become something a team actually ships.

Retry concept introduced the idea. Fixed backoff and Exponential backoff covered the delay strategies. Retry topics ties every piece together into the actual working configuration a team deploys.

Whoever owns a listener's retry policy should also own watching its retry topics in production since the two decisions are inseparable once a real incident actually happens. Dead Letter Topic comes next and goes deep into the final stage this whole chain has been building toward.

---

## 13. Quick Recap

One attempts value and one backoff shape is really all it takes to turn Retry concept's idea into a chain of real topics a team can watch and trust.

Spring Kafka automatically creates every retry topic stage and the dead letter topic from a single @RetryableTopic annotation or RetryTopicConfiguration bean and wires a listener endpoint for each one without manual effort.

The attempts setting includes the original try. Include and exclude filters decide which exceptions actually retry and naming consistency across listeners really matters for monitoring.

---

## 14. Common Questions

#### 1. Can a RetryTopicConfiguration bean apply different settings to different listeners

Yes a bean can target specific topics while leaving others to their own separate configuration or to a different bean entirely.

#### 2. Does disabling automatic topic creation break the retry mechanism

No as long as the expected topics already exist through some other provisioning process before the application starts consuming from them.

#### 3. Can a team mix the annotation approach and the bean approach

Yes different listeners can use whichever approach fits them individually though most teams pick one style and stay consistent across the whole application.

#### 4. Does switching from the annotation to a bean require changing the listener method signature

No the method signature stays exactly the same. Only where the retry configuration itself lives actually changes.

#### 5. Does Spring Kafka validate that attempts is set to a sensible value

Yes an invalid value typically fails fast at application startup rather than silently producing unexpected retry behavior at runtime.

#### 6. Can a retry topic chain be reconfigured without downtime

Generally no since the configuration is read at startup. Most changes require a restart to take effect across the whole chain.

#### 7. Does increasing attempts always improve reliability

Not automatically. More attempts only help when the underlying failure is truly transient and each added attempt still costs real time and infrastructure.

#### 8. Can two listeners share the exact same retry topic chain

Not directly since each listener's chain is tied to its own main topic. A shared bean can still apply the same settings to several different chains at once.

#### 9. Does a long retry topic chain slow down the main topic in any way

No the main topic keeps moving at full speed since failed records leave it immediately and the whole retry chain runs entirely on its own separate topics.

---

Retry topics brings every piece from this Module together into one working configuration a team can actually deploy. Dead Letter Topic now covers the final destination that configuration eventually reaches.

Every retry topic stage this topic described exists only as a waypoint. The real question the next two topics answer is what happens once a record truly runs out of waypoints to try.

Keep the two way configuration choice from this topic in mind. It will shape how easy or hard every future change to a listener's retry behavior actually turns out to be.

