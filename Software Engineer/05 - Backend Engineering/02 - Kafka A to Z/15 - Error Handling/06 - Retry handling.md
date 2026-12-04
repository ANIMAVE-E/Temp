# Retry handling

*Kafka A to Z › Error Handling*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-15-error-handling/kafka-a-to-z-retry-handling

Retry handling is the actual mechanism sitting inside DefaultErrorHandler that CommonErrorHandler's topic already previewed and this topic goes all the way into how attempts get counted and spaced out. What exactly happens between the first failure and a record finally landing in a recoverer.

A short answer is a controlled loop. The listener throws. The container waits. The same record gets handed back for another try and this repeats until either the attempt succeeds or a configured limit runs out.

This is the sixth topic in Module 15. Backoff comes right after this one and zooms further into the delay strategy this topic only sketches at a high level.

---

## 1. The Retry Loop From Failure To Final Outcome

Every retry cycle starts the same way. A listener method throws an exception and DefaultErrorHandler decides whether that specific exception even deserves another attempt.

![A retryable exception looping through wait retry and check attempts while a non retryable exception skips straight to the recoverer](../images/kafka-a-to-z-retry-handling/1790438506773-336922736.png)

*Two exits exist from this loop. Success moves on to the next record normally. Exhausting the attempt limit hands the record to whatever recoverer is configured and Recovery covers that piece in full detail later in this Module.*

---

## 2. Counting Attempts With maxAttempts

DefaultErrorHandler tracks how many times a given record has already been attempted and compares that count against a configured maxAttempts value before deciding to try again.

The default value covers a reasonable number of attempts out of the box though most production teams tune it deliberately once they understand how long their own downstream dependencies typically take to recover.

> 💡 **Think**
> 
> A team sets maxAttempts to one on a listener that talks to a database with frequent brief connection blips. What is the likely consequence.

Records fail permanently on the very first hiccup since no second attempt ever happens. A brief blip that would have resolved itself on a second try instead sends every affected record straight to the recoverer.

---

## 3. What Happens Across A Single Attempt Sequence

Watching the actual message flow between the container and the listener and the error handler makes the timing of each attempt much easier to reason about.

![The container redelivering the same record to the listener three times with DefaultErrorHandler waiting between each failed attempt](../images/kafka-a-to-z-retry-handling/1790438507428-447725685.png)

*Each redelivery is a completely fresh method invocation. The listener method itself has no built in memory of earlier attempts unless a team deliberately tracks that state somewhere outside the method.*

---

## 4. Blocking Retry And Its Effect On A Partition

DefaultErrorHandler's default retry style is blocking. The consumer thread assigned to that partition pauses on the failing record until either it succeeds or attempts run out.

![A stuck record blocking later records on its own partition while a completely separate partition keeps consuming normally](../images/kafka-a-to-z-retry-handling/1790438507620-767561421.png)

*This is exactly the poison pill risk Consumer errors first raised. A single genuinely stuck record can stall its own partition for the full duration of every retry attempt while other partitions handled by other threads keep moving.*

Module 16 covers a non blocking alternative built around a dedicated retry topic and it avoids pausing the original partition entirely by routing failed records elsewhere for their retry attempts.

---

## 5. Retryable Versus Non Retryable Exceptions Revisited

CommonErrorHandler already introduced addRetryableExceptions and addNotRetryableExceptions. This topic looks at how that classification actually shapes the retry loop's behavior in practice.

![An exception type routing either into the backoff loop when transient or straight to the recoverer when permanent](../images/kafka-a-to-z-retry-handling/1790438507743-778337770.png)

*Getting this classification right matters more than tuning maxAttempts itself. A permanent failure retried five times wastes exactly as much time as one retried fifty times since neither attempt was ever going to succeed.*

---

## 6. Resetting The Attempt Count Between Records

Attempt tracking is scoped to a single record and its specific offset. A completely different record failing right afterward starts its own fresh count rather than inheriting anything from the record before it.

This per record scoping matters because a partition with many different records failing intermittently never accumulates some shared global attempt count across them. Each record's history stays entirely its own.

---

## 7. How Retry Handling Differs From A Manual Try Catch Loop

A team could technically write its own loop inside the listener method that catches an exception and retries the operation directly without ever involving DefaultErrorHandler at all.

Doing this loses the container's redelivery semantics and its logging and its metrics entirely. It also risks the listener holding the thread for far longer than the container expects during a poll cycle.

DefaultErrorHandler keeps that retry logic outside the listener method itself so the method stays focused purely on the actual business logic it exists to perform.

---

## 8. Retry Handling And Idempotency

A record retried several times before finally succeeding means the listener's actual processing logic runs more than once for what is really a single logical event.

Manual acknowledgement already stressed idempotency as the real safety net beneath any at least once delivery guarantee and retry handling is exactly where that guarantee actually gets exercised in practice.

> **Note**
> 
> A listener without idempotent processing logic can silently apply the same order twice if an earlier attempt actually succeeded downstream but the acknowledgment never made it back before a retry fired.

---

## 9. Retry Handling And Batch Listeners

Batch consumption already flagged that an exception thrown while processing a batch defaults to failing the entire batch together rather than isolating just one bad record inside it.

Record-level error handling later in this Module covers a way to narrow that blast radius so retry attempts can target just the specific record that actually failed within a batch instead of the whole group.

---

## 10. Logging During Retry Attempts

DefaultErrorHandler logs each retry attempt by default and that log line typically carries the partition and the offset and the exception message so an operator watching logs can see a retry cycle unfolding in real time.

A team can adjust this logging level since a busy system with many transient timeouts can generate a fairly high volume of these retry log lines during a rough patch.

---

## 11. Interaction With Manual Acknowledgment

Manual acknowledgement already explained that acknowledge only gets called once the listener method actually finishes without throwing. A record stuck in retry simply never reaches that call until an attempt finally succeeds.

Once every attempt has been exhausted and the recoverer runs the container still moves the consumer position forward past that record so the partition is not permanently stuck waiting on it forever.

---

## 12. Testing Retry Behavior Deliberately

A test can force a listener to throw on its first two invocations and succeed on the third then assert the listener was actually called three separate times before confirming success.

This kind of test catches a surprisingly common mistake where a team assumes retries are happening automatically but a misconfigured maxAttempts of one silently disables them entirely.

---

## 13. A Realistic Order Event Example

Picking the order event example back up a temporary database timeout inside handleOrderEvent now gets a genuine second and third chance before anything is treated as a real failure.

![handleOrderEvent failing twice against a slow database before a third attempt finally succeeds once the database recovers](../images/kafka-a-to-z-retry-handling/1790438507868-654162960.png)

*Without retry handling in place this same timeout would have gone straight to a recoverer on the very first attempt even though the order would have saved successfully just moments later.*

---

## 14. Comparing Retry Handling Across Different Failure Types

A network timeout calling an external service usually resolves within a few seconds so a small number of attempts spaced closely together often works well.

A downstream service undergoing a longer outage needs either many more attempts or a much longer total retry window and neither option is free since the partition stays paused the whole time under blocking retry.

Recognizing which category a given dependency falls into ahead of time makes tuning maxAttempts and the backoff delay far less of a guessing game later on.

---

## 15. Deciding How Many Attempts Actually Make Sense

A good starting point is looking at how long a typical transient failure in a specific dependency lasts and setting attempts and delay so the total retry window comfortably covers that duration.

Too few attempts wastes the whole mechanism on genuinely recoverable failures. Too many attempts on a permanent failure just delays the recoverer without buying anything useful in return.

---

## 16. A Word On Retry Handling And Rolling Deployments

A rolling deployment briefly disconnecting consumers can produce a short burst of connection related retries that look alarming in isolation but usually resolve on their own within seconds.

Recognizing this pattern ahead of time keeps an on call engineer from chasing a false alarm during a perfectly ordinary deployment window.

---

## 17. Common Mistakes With Retry Handling

Leaving maxAttempts at its default without ever checking whether that number actually fits a specific dependency's real recovery time is one of the most common oversights.

Assuming retry handling alone guarantees no data is ever lost ignores that a truly permanent failure still ends up at the recoverer and needs its own separate handling strategy from there.

Forgetting that blocking retry pauses an entire partition can turn a single bad record into a much bigger latency problem than the original failure ever was on its own.

---

## 18. Where This Fits In The Bigger Picture

CommonErrorHandler introduced the interface. Retry handling is the loop living inside DefaultErrorHandler that actually drives repeated attempts. Backoff picks up right where this topic leaves off and covers exactly how the delay between attempts gets shaped.

---

## 19. A Quick Recap

Retry handling repeats a failed attempt up to a configured limit and skips straight to the recoverer for exceptions marked non retryable and for records that exhaust every attempt.

Blocking retry pauses only the affected partition. Batch listeners currently retry the whole batch by default and getting the retryable classification right matters more than the exact attempt count chosen.

---

## 20. Common Questions

#### 1. Does Increasing maxAttempts Also Require Changing The Delay Between Attempts

Not automatically. The two settings are independent though Backoff's topic covers how they typically get tuned together for a coherent overall retry window.

#### 2. Can Different Listeners In The Same Application Use Different maxAttempts Values

Yes since each listener can be wired to its own containerFactory with its own DefaultErrorHandler configured with whatever attempt count fits that specific listener's needs.

#### 3. Does A Retried Record Keep Its Original Offset Across Every Attempt

Yes the offset never changes during retries. The consumer position only advances past that record once it either succeeds or the recoverer finishes handling it.

#### 4. Is There A Way To See How Many Attempts A Specific Record Actually Used

Yes the retry log lines DefaultErrorHandler produces by default typically include the attempt number alongside the partition and offset for that record.

#### 5. Does Retry Handling Apply To Errors Thrown During Deserialization

No a deserialization failure happens before the listener method ever runs and Record consumption already covered why that specific case is treated as non retryable by default.

#### 6. Can A Listener Inspect How Many Attempts A Record Has Already Used

Yes the listener method can accept a header carrying the current delivery attempt count and use that value to adjust its own logic if genuinely needed.

#### 7. Does Restarting The Application Reset Any In Progress Attempt Counts

Yes attempt tracking lives in memory on the running consumer instance so a restart during an active retry cycle effectively starts that record's count over from the beginning.

---

Retry handling is the loop giving a failing record a genuine second chance before anything reaches a recoverer. Backoff now goes deeper into exactly how the wait between those attempts gets configured.

