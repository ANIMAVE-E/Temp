# acks

*Kafka A to Z › Kafka Configuration*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-10-kafka-configuration/kafka-a-to-z-acks-m10

acks as a configuration setting is what this topic actually digs into. What is left to say after Module 9 already explained what it does. Quite a lot once the question shifts from what it means to how you actually work with it day to day.

acks back in Module 9 covered the full acks=0 versus acks=1 versus acks=all comparison already. This topic picks up from there and covers the practical configuration side instead.

Someone who skipped that earlier topic will still follow along fine here though the deeper reasoning behind each value is worth reading separately.

Producer configuration earlier in this module already listed acks as one of the reliability settings. This topic is where that listing gets its full dedicated treatment.

Reading both topics back to back gives the fullest possible picture of everything acks actually touches.

---

## 1. Setting acks Across Different Client Libraries

Every Kafka client library exposes acks the same way conceptually even though the exact syntax differs slightly from one language to another.

![The same acks all value being set through Java properties Python constructor arguments and Node dot js configuration objects](../images/kafka-a-to-z-acks-m10/1789284158915-253834756.png)

*The underlying wire protocol value is identical no matter which language sends it.*

A Java producer sets it through a Properties object. A Python producer passes it as a keyword argument to the producer constructor. A Node.js producer sets it inside a plain configuration object.

Whichever language a team uses the underlying decision being made is identical regardless of the syntax wrapped around it.

A polyglot organization running producers in several languages still only needs to agree once on the actual value everyone should use.

> **Note**
> 
> acks accepts the string values 0 or 1 or all in every client library. all sometimes still shows up as -1 in older documentation or logs.

---

## 2. How acks Interacts With request.timeout.ms

acks decides how many replicas must confirm a write. request.timeout.ms decides how long a producer waits before giving up on that confirmation entirely.

![A producer sending with acks all while replication happens between the leader and followers but the request timeout firing before every follower confirms](../images/kafka-a-to-z-acks-m10/1789284159284-120381055.png)

*A timeout firing here does not mean the write failed. It just means the producer stopped waiting to find out.*

acks=all naturally needs more time to complete than acks=1 since it waits on more brokers. Setting request.timeout.ms too aggressively for the acks value chosen causes frequent unnecessary timeout errors.

> 💡 **Think**
> 
> A team switches from acks=1 to acks=all but leaves request.timeout.ms completely unchanged. What kind of new error would you expect to start showing up in their producer logs.

Timeout exceptions become far more common. The wait for full ISR confirmation now regularly exceeds a timeout value that was originally tuned for the faster acks=1 behavior.

Reviewing request.timeout.ms right alongside any acks change avoids exactly this kind of surprise appearing right after a deploy.

This pairing is worth writing down explicitly as part of any team's configuration change checklist.

---

## 3. Observing acks Through Metrics

A running producer exposes metrics that make the cost of a given acks value directly visible rather than theoretical.

![acks zero showing the lowest request latency average metric acks one showing moderate latency and acks all showing the highest visible through producer metrics](../images/kafka-a-to-z-acks-m10/1789284159416-379656940.png)

*request-latency-avg is one of the clearest metrics for seeing exactly what a given acks setting is actually costing in practice.*

Most Kafka client libraries expose this metric through JMX in Java or an equivalent metrics API in other languages. That lets a team measure the real tradeoff rather than just assume it.

Dashboards built around this metric make it easy to spot a producer whose latency profile suddenly shifted after a configuration change.

---

## 4. Troubleshooting A Slow Producer

acks should be one of the very first things checked whenever a producer seems slower than expected before assuming something else is broken.

![A slow producer investigation checking acks first then either confirming the latency is expected under acks all or ruling acks out entirely under acks zero or one](../images/kafka-a-to-z-acks-m10/1789284159494-941622801.png)

*Ruling acks in or out early saves real debugging time down a completely wrong path.*

If acks=all explains the latency ISR already covered exactly where to look next: the health and responsiveness of the current in-sync replica set.

A slow or shrinking ISR is often the real culprit behind acks=all latency that suddenly feels worse than usual.

---

## 5. A Common Real-World Mistake

A setting that feels perfectly reasonable during local development can quietly become risky once that same configuration reaches a real production cluster.

![acks one feeling completely safe on a local single broker setup then carrying real data loss risk once copied unchanged into a genuine multi broker production cluster](../images/kafka-a-to-z-acks-m10/1789284159596-592116121.png)

*A single-broker local setup has no followers to lose data to in the first place. That hides a risk that only shows up once real replication enters the picture.*

A configuration review step before any production deployment catches exactly this kind of mismatch. A setting that was never actually dangerous locally turns genuinely risky at scale.

---

## 6. Testing acks Behavior Before Trusting It In Production

The chaos-testing practice Broker failure introduced applies just as well here: kill a broker mid-write in a staging cluster and confirm acks behaves exactly as expected under real failure.

This kind of test catches a misconfigured acks value long before it ever has a chance to matter in front of real users.

Running this test once as part of a launch checklist is far cheaper than discovering the gap during an actual production incident.

> **Note**
> 
> A staging environment running with fewer brokers than production can behave differently under acks=all. Testing on a cluster shape close to production gives far more trustworthy results.

---

## 7. Reviewing acks As Part Of Configuration Audits

A periodic review of every topic's producers and their acks values catches configuration drift long before an actual incident forces the question.

#### 1. What A Good Review Checks

Every producer touching genuinely important data should be running acks=all deliberately and not by accident of whatever the client library happened to default to at the time it was written.

A review that finds acks=1 or acks=0 on a critical path is a strong signal worth investigating immediately rather than deferring.

These reviews work best when scheduled regularly rather than only happening reactively after something has already gone wrong.

---

## 8. A Quick Recap

This topic covered acks purely as a practical setting: syntax across client libraries plus its interaction with request.timeout.ms plus how to observe its cost through metrics plus how to troubleshoot and review it before it causes real problems.

retries comes up next and covers the setting most closely tied to acks in practice since a failed acknowledgment is exactly what a retry responds to.

---

## 9. A Simple Way To Picture This Configuration Layer

Think of learning to drive versus learning to actually maintain a car. Module 9 taught what acceleration and braking mean. This topic teaches how to check tire pressure and read the dashboard while driving.

Both skills matter. Knowing what a setting means and knowing how to work with it day to day are simply two different kinds of understanding.

A course that only ever taught one half would leave a real gap between theory and actually running a system confidently.

---

## 10. acks In The Context Of A Larger Application

A real application rarely has just one producer with one fixed acks value. Different code paths inside the same service often use different producers tuned differently.

A checkout service might run one producer with acks=all for order confirmation events and a separate producer with acks=1 for internal analytics events fired from the same request.

Naming producer instances clearly by purpose in code helps a team see at a glance which acks value governs which kind of data.

> 💡 **Think**
> 
> A developer accidentally reuses the analytics producer instance to also send order confirmation events unaware it was configured with acks=1. What real risk does this introduce.

Order confirmations now inherit the weaker acks=1 guarantee without anyone intending that. A lost leader at just the wrong moment could silently drop a confirmed order.

A dedicated producer per purpose that is clearly named and reviewed avoids exactly this kind of accidental inheritance.

This kind of careful separation costs very little upfront compared to the cost of untangling a mixed-purpose producer later.

Teams that establish this discipline early rarely need to revisit it once real traffic starts flowing.

---

## 11. Common Questions

#### 1. Does This Topic Contradict Anything From Module 9

No. Module 9 covered what acks means and why it matters for durability. Configuring and observing and troubleshooting it in a running system is what this topic covers instead.

The two topics complement each other rather than repeating the same ground twice.

#### 2. Is There A Way To See The Current acks Value On A Running Producer

Yes through the client's own configuration inspection API in most languages or simply by checking whatever configuration file or code originally set it.

Some deployment tools also surface effective configuration values directly in their dashboards without needing to touch the code at all.

#### 3. Should request.timeout.ms Always Be Raised When Using acks=all

Not automatically but it is worth checking. A default timeout tuned for acks=1 may genuinely be too aggressive once acks=all adds real replication wait time into every request.

Measuring actual request latency under real load is the most reliable way to decide whether an adjustment is truly needed.

#### 4. Does Every Client Library Name This Setting acks Exactly

Almost universally yes since it maps directly to the same field in Kafka's wire protocol. A handful of very old or unofficial client libraries occasionally use a slightly different name.

#### 5. Can acks Be Set Differently For Two Producer Instances In The Same Process

Yes. Each producer instance carries its own independent configuration entirely. Nothing in Kafka ties two producers in the same application to a shared acks value.

This flexibility is exactly what makes the earlier checkout service example possible in the first place.

#### 6. Is There A Way To Enforce acks=all Across An Entire Organization

Not directly through Kafka itself. Most organizations enforce this through code review standards or shared configuration templates or a wrapper library that sets sane defaults automatically.

A shared internal library wrapping the raw Kafka client is a particularly effective way to bake this discipline in from the start.

New services then inherit sensible defaults automatically instead of every team reinventing the same configuration decisions independently.

This same pattern of shared defaults already showed up conceptually with broker-wide config inheritance covered earlier in this module.

---

## 12. Why Configuration Discipline Matters More Than It Seems

acks is a tiny piece of configuration that is easy to overlook. It single-handedly decides whether a system's core durability promise actually holds up under real failure.

Treating it with real care instead of accepting whatever default happens to ship with a library is a small habit with outsized real consequences.

Consistency at the organizational level and flexibility at the individual producer level can genuinely coexist with the right tooling in place.

retries picks up the very next thread and covers what actually happens once a producer decides an attempt has failed.

That thread ties directly back into everything acks controls and closes the loop this topic opened.

Reading it next while this material is still fresh makes the connection between the two settings much easier to hold in mind.

