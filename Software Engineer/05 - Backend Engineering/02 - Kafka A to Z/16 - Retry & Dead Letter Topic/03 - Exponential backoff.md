# Exponential backoff

*Kafka A to Z › Retry & Dead Letter Topic*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-16-retry-dead-letter-topic/kafka-a-to-z-exponential-backoff

Exponential backoff grows the wait between each stage in the retry topic chain instead of keeping it constant the way Fixed backoff did. Why would a team want a growing delay across separate topics rather than a steady one.

The same reasoning from Module 15's Backoff topic applies here again. A struggling dependency benefits from progressively longer breathing room rather than getting hit at the same steady pace attempt after attempt.

This is the third topic in Module 16. Retry topics comes right after this one and covers the actual configuration mechanics tying together everything Retry concept and Fixed backoff and this topic have introduced.

---

## 1. A Growing Wait

Picture a struggling dependency slowly waking back up. Each successive retry attempt arrives further apart and gives it noticeably more room than it had on the attempt right before.

Exponential backoff for retry topics starts with a short delay on the first stage and multiplies that delay at every stage after it rather than repeating the same number.

![A record moving through orders-retry-0 waiting one second then orders-retry-1 waiting two seconds then orders-retry-2 waiting four seconds before finally landing on orders.DLT](../images/kafka-a-to-z-exponential-backoff/1791097540674-775671662.png)

*This growing spacing gives a struggling dependency more room to recover as the chain progresses rather than hammering it at the exact same interval every single stage.*

---

## 2. The Backoff Annotation

Nothing about this annotation needs a separate bean or extra wiring. It lives right inside the same @RetryableTopic declaration a listener already carries.

Spring Kafka's @RetryableTopic annotation accepts a nested @Backoff configuration exposing three settings that together define the entire growth curve.

![The Backoff annotation with delay setting the first wait and multiplier setting the growth rate and maxDelay capping how large any single wait can grow](../images/kafka-a-to-z-exponential-backoff/1791097540980-929063565.png)

*These three settings mirror ExponentialBackOff's own initialInterval and multiplier and maxInterval from Module 15's Backoff topic almost exactly and simply get expressed through annotation attributes instead of constructor arguments.*

A common starting point sets the initial delay around one second and the multiplier around two and lands on a reasonable total window within just a handful of stages. These are only starting values a team should adjust once real production behavior shows how a specific dependency actually tends to recover.

---

## 3. The Growth Math

Working through the actual numbers once by hand is worth the few minutes it takes. It makes the abstract idea of exponential growth feel concrete rather than theoretical.

Each stage's wait equals the previous stage's wait multiplied by the configured multiplier and this continues until either the chain ends or the wait hits the configured ceiling.

![Stage one waiting one second while stage two multiplies to two seconds and stage three multiplies again to four seconds and stage four is capped at maxDelay](../images/kafka-a-to-z-exponential-backoff/1791097541118-408447774.png)

*A multiplier of two doubling a one second starting delay reaches thirty two seconds by the sixth stage. This is exactly why most configurations set a sensible maxDelay rather than letting growth run unchecked.*

> 💡 **Think**
> 
> A team sets delay to one second and multiplier to three with maxDelay left unset. What does the wait look like by the fourth retry topic stage.

Twenty seven seconds. Tripling a one second starting delay three times climbs quickly and shows exactly why leaving maxDelay unset is rarely a good idea in practice.

The total retry window under exponential growth requires summing every individual stage's wait rather than multiplying one number by the stage count the way fixed backoff's simpler math does. Without a maxDelay ceiling a long retry chain risks pushing later stages into waits measured in minutes.

---

## 4. Exponential Vs Fixed

There is no strictly correct answer here. Both shapes solve the same underlying problem and the right choice depends entirely on the dependency sitting on the other end.

Fixed backoff suits a dependency with a fairly predictable recovery time while exponential backoff suits one whose recovery time is harder to predict ahead of time.

![Predictable quick recovery favoring fixed backoff while uncertain or longer outages favor exponential backoff easing pressure over time](../images/kafka-a-to-z-exponential-backoff/1791097541202-94918086.png)

*This is the exact same decision framework Module 15's Backoff topic already walked through and it simply applies here to a chain of separate retry topics rather than a chain of in place attempts.*

The same retryable versus non retryable exception classification covered earlier still governs these chains either way. A non retryable exception skips the whole chain and heads straight to the dead letter topic regardless of which backoff shape a listener uses.

---

## 5. Jitter And Multiple Instances

Backoff already covered jitter as a way to break synchronized retry waves across many consumer instances and this same idea applies just as well to a retry topic chain's exponential growth.

A small random addition to each stage's computed wait spreads out when many instances actually hit a struggling dependency rather than letting them all converge on the exact same moment. Just like fixed backoff the due time header travels with the record itself so any running instance can honor the exponential delay correctly.

---

## 6. Partitions And Monitoring

Retry topics further down the chain usually see far fewer records than the main topic so a single partition per retry topic is often enough even for a fairly busy main topic. A team seeing unexpected lag on a later stage should check whether that stage is under provisioned before assuming the delay itself is misconfigured.

Since each stage's expected wait differs from every other stage monitoring needs to compare the observed time on each specific stage against that stage's own expected wait rather than a single shared number. A dashboard breaking down time spent per stage makes it much easier to spot whether growth is behaving as configured.

---

## 7. Testing And Documenting

A focused test can trigger repeated failures and record the elapsed time between each retry topic stage then compare that sequence of measured gaps against the expected multiplier driven growth.

This kind of test catches a common configuration mistake where the multiplier value gets typed incorrectly and produces a completely different growth curve than intended. Noting why a specific starting delay and multiplier were chosen right next to the annotation itself saves the next engineer from guessing.

---

## 8. The Order Event Example

Picking the order event example back up handleOrderEvent now uses exponential backoff across its retry topic chain and starts at one second while doubling at each stage.

![handleOrderEvent failing on the main orders topic while orders-retry-0 waits one second and orders-retry-1 waits two seconds and orders-retry-2 waits four seconds before the database recovers and the order saves](../images/kafka-a-to-z-exponential-backoff/1791097541289-480844980.png)

*This growing spacing gives the database progressively more time to recover across the chain and suits a timeout whose actual recovery time was uncertain going in.*

---

## 9. Adjusting After Real Incidents

A team should revisit its starting delay and multiplier after watching how a dependency actually behaves during a real outage rather than treating the first configured values as permanent.

Real incident data consistently beats a guess made before the system has ever seen meaningful production traffic.

---

## 10. Common Mistakes

Leaving maxDelay unset on a long retry chain can let later stages grow into waits far larger than a team actually intended when first setting up the configuration.

Choosing exponential backoff for a dependency with a truly fixed and predictable recovery time adds complexity without buying any real benefit over the simpler fixed approach. Starting simple with fixed backoff unless a specific listener's dependency truly shows unpredictable recovery behavior is usually the better first instinct.

---

## 11. Where This Fits

Fixed backoff kept the retry topic chain's spacing constant. Exponential backoff grows that spacing instead. Retry topics comes next and covers the full configuration mechanics tying both approaches together.

---

## 12. Quick Recap

Exponential backoff grows the wait between retry topic stages using a starting delay and a multiplier and caps that growth with a maxDelay ceiling that prevents runaway growth on longer chains.

The choice between fixed and exponential backoff for a retry topic chain mirrors the exact same decision Module 15's Backoff topic already established for in place retry.

---

## 13. Common Questions

#### 1. Can maxDelay be set lower than the starting delay by mistake

Technically yes though this configuration rarely makes sense since it would cap growth before it ever really starts. Most teams double check this relationship carefully for exactly that reason.

#### 2. Does the multiplier have to be a whole number

No a fractional multiplier above one still produces real growth just at a gentler rate than a whole number multiplier would.

#### 3. Is exponential backoff harder to reason about than fixed backoff

Somewhat since the total retry window requires summing a sequence rather than a single multiplication. The tradeoff often pays for itself with less predictable dependencies though.

#### 4. Can a team switch from fixed to exponential backoff without recreating retry topics

Yes since the topics themselves stay the same and only the delay calculation used when publishing to them actually changes.

#### 5. Does exponential backoff apply differently to different listeners

Yes each listener configures its own @RetryableTopic settings so different listeners can use entirely different exponential growth curves independently.

#### 6. Is there a risk in setting the multiplier too high

Yes a very high multiplier can push later stages past maxDelay almost immediately and that defeats much of the point of gradual growth across several stages.

---

Exponential backoff gives a retry topic chain progressively more breathing room as it moves through its stages and fits dependencies whose recovery time is truly hard to predict. Retry topics now covers the full configuration mechanics behind both delay strategies.

Fixed and exponential backoff both rely on the same due time header mechanism underneath. Only the math feeding that header actually changes between the two approaches.

