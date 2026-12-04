# ErrorHandler

*Kafka A to Z › Error Handling*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-15-error-handling/kafka-a-to-z-errorhandler

ErrorHandler is the original Spring Kafka interface built for exactly the container level handling Exception handling already described. What is worth knowing upfront. It has since been deprecated in favor of CommonErrorHandler so this topic covers it mainly to explain what it was and why a team might still encounter it in older code.

Exception handling already established the general principle of catching locally versus letting an exception propagate to a container level handler. ErrorHandler was the concrete Spring Kafka mechanism built for that second half of the decision.

This is the fourth topic in Module 15. CommonErrorHandler comes right after this one and covers the actual interface a team should reach for today.

---

## 1. Where ErrorHandler Fits In Spring Kafka's History

Spring Kafka's error handling design evolved over several versions and ErrorHandler represents an earlier stage of that evolution rather than the current recommended approach.

![The original ErrorHandler interface design getting deprecated in newer Spring Kafka versions and replaced by CommonErrorHandler as the modern approach](../images/kafka-a-to-z-errorhandler/1790184390871-991539239.png)

*A team working with a recent Spring Kafka version should reach for CommonErrorHandler directly. This topic exists mainly to explain the older interface clearly enough to recognize it in legacy code.*

---

## 2. A Small Naming Note

The interface name ErrorHandler is deliberately generic which made it a natural first choice for Spring Kafka's original design before more specific naming conventions like CommonErrorHandler took over.

---

## 3. What ErrorHandler's handle Method Actually Received

A custom ErrorHandler implementation overrides a handle method that receives the actual exception along with contextual information about where it happened.

![A listener method propagating an exception to the container then the container calling handle on the configured ErrorHandler with the exception and the consumer then custom logic running then control returning to the container afterward](../images/kafka-a-to-z-errorhandler/1790184391336-643227025.png)

*This handle method gave a team a single well defined place to react to any exception a listener method did not catch itself and matches exactly the container level layer Exception handling already described in principle.*

> 💡 **Think**
> 
> A team implements a custom ErrorHandler that simply logs every exception without attempting any recovery. Does the container still commit the offset for that failed record afterward.

It depends on the auto commit configuration already in place. A logging only handler does not itself change ack-mode behavior. It only reacts to the exception without altering how the underlying commit decision actually gets made.

---

## 4. Wiring A Custom ErrorHandler Into A Container

A custom ErrorHandler bean gets attached to a containerFactory and every listener using that factory automatically picks up the same error handling behavior.

![A custom ErrorHandler bean set on the containerFactory applying automatically to every listener using that factory](../images/kafka-a-to-z-errorhandler/1790184391500-905429452.png)

*This wiring pattern matches the exact containerFactory sharing already described back in Consumer configuration where one factory's settings apply consistently across whatever listeners point at it.*

---

## 5. A Brief Historical Note

The interface predates several other conventions this course has already covered such as CommonErrorHandler and reflects Spring Kafka's earlier design philosophy before those newer patterns became standard.

---

## 6. Why Spring Kafka Moved Past This Interface

The original ErrorHandler interface struggled to cleanly express newer capabilities Spring Kafka wanted to support such as distinguishing single record handling from whole batch handling in one consistent design.

CommonErrorHandler's own dedicated topic covers exactly how that newer design solves this limitation with a single unified interface covering both single record and batch scenarios together.

---

## 7. Should A Team Still Use ErrorHandler For New Code

Existing applications already using ErrorHandler generally do not need an urgent rewrite since the deprecated interface still functions correctly in current Spring Kafka versions.

![Writing new code checked against whether it is existing legacy ErrorHandler code with yes meaning it still works with no urgent rewrite needed and no meaning new listeners should use CommonErrorHandler instead](../images/kafka-a-to-z-errorhandler/1790184391595-224930701.png)

*A team starting a brand new listener today has no good reason to reach for the deprecated interface when CommonErrorHandler already covers the exact same use cases with a cleaner design.*

---

## 8. A Word On Framework Deprecation In General

Spring's own deprecation practices tend to give a project ample warning and a clear replacement rather than removing a feature abruptly and ErrorHandler follows exactly this same pattern.

---

## 9. Recognizing ErrorHandler In An Existing Codebase

A class implementing ErrorHandler directly or a bean type declared as ErrorHandler in a configuration class is the clearest sign a codebase is still using this older interface.

A deprecation warning from the compiler or IDE on this exact interface is expected and does not indicate a bug. It only means a newer alternative already exists.

---

## 10. A Realistic Order Event Example

Picking the order event example back up an older version of order-processing-service implements OrderErrorHandler which simply logs a failed order event and lets the container move on to the next record.

![OrderErrorHandler logging the failed record and the container moving on to the next record afterward](../images/kafka-a-to-z-errorhandler/1790184391693-278241348.png)

*A modern rewrite of this same service would implement the equivalent logic through CommonErrorHandler instead and keeps the same observable behavior while using the currently recommended interface.*

---

## 11. A Note On Backward Compatibility

Spring's own strong backward compatibility commitment is exactly why ErrorHandler still functions correctly today despite being deprecated and gives existing applications a genuinely stable migration timeline rather than a sudden breaking change.

---

## 12. Estimating Migration Effort

A codebase with only a handful of listeners using ErrorHandler represents a small and low risk migration. A large codebase with dozens of custom implementations scattered across many modules needs a more deliberate phased approach instead.

> 💡 **Think**
> 
> A team has fifteen different ErrorHandler implementations across an application with mostly identical logging logic in each one. What does this pattern suggest about the migration approach worth taking.

It suggests consolidating most of that duplicated logic into one or two shared CommonErrorHandler implementations during the migration rather than translating each legacy class one to one since the duplication itself was likely already a design smell worth fixing.

---

## 13. Documentation Value During A Transition Period

A short comment on each remaining legacy ErrorHandler implementation noting that it is pending migration helps a team track technical debt clearly rather than letting it blend invisibly into the rest of the codebase.

---

## 14. Testing An ErrorHandler Implementation

The embedded broker testing support Spring Kafka introduction described lets a test confirm a custom ErrorHandler actually receives an exception and logs it as expected.

A team maintaining legacy code with this interface should still keep its tests passing even without actively expanding that code further since a passing test suite is what makes an eventual migration to CommonErrorHandler safer later.

---

## 15. Variants Of The Original Interface

Spring Kafka actually offered a small family of related interfaces alongside the base ErrorHandler including variants aware of the consumer object and variants aware of the whole listener container.

All of these variants share the same deprecated status and the same recommended replacement so a team encountering any of them in older code should treat the guidance in this topic as applying equally.

---

## 16. What A Typical Legacy Implementation Looked Like

A typical custom implementation logged the exception and optionally inspected which record actually caused it and then either let the container continue polling normally or triggered some custom recovery step.

> 💡 **Think**
> 
> A legacy ErrorHandler implementation throws its own new exception from inside the handle method instead of returning normally. What happens to the container afterward.

The container itself can end up in a genuinely broken state since a handler is expected to absorb the failure rather than propagate a fresh one. This is exactly the kind of subtle pitfall a well designed interface should make harder to fall into and CommonErrorHandler's own topic addresses it directly.

---

## 17. Reading Legacy Code Confidently

A team inheriting an older Spring Kafka codebase benefits from recognizing this interface on sight rather than treating it as unfamiliar or suspicious just because it predates the current recommended approach.

Understanding what a legacy handler is actually doing is the first step toward eventually replacing it with an equivalent CommonErrorHandler implementation during a planned migration.

---

## 18. A Note On Spring Kafka Version Awareness

Checking which Spring Kafka version a project actually depends on quickly clarifies whether ErrorHandler is still fully supported or already deprecated or has been removed entirely in that specific version.

---

## 19. Common Mistakes With ErrorHandler

Writing brand new listener code against the deprecated interface simply because an older example in the codebase already uses it perpetuates a pattern worth actually retiring.

Assuming ErrorHandler and CommonErrorHandler behave identically in every respect ignores real design differences especially around batch handling that CommonErrorHandler's own topic covers in depth.

Ignoring a deprecation warning entirely without understanding why it appeared misses a useful signal pointing toward the currently recommended approach.

---

## 20. Where This Fits In The Bigger Picture

Exception handling already established the container level handler as one legitimate half of a broader decision. ErrorHandler was simply the concrete tool Spring Kafka originally provided for that half.

CommonErrorHandler now takes that same role forward with a cleaner design and understanding the older interface first makes the improvements the newer one brings much easier to actually appreciate.

---

## 21. A Quick Recap

ErrorHandler was Spring Kafka's original interface for container level exception handling and gave a team one well defined place to react to an uncaught listener exception. It has since been deprecated in favor of CommonErrorHandler and the next topic covers that as the currently recommended approach.

CommonErrorHandler comes up next and covers the modern interface a team should actually reach for in any new Spring Kafka listener.

---

## 22. Common Questions

#### 1. Will ErrorHandler Be Removed Entirely In A Future Spring Kafka Version

Deprecated interfaces in Spring projects typically stay available for a considerable time before eventual removal though relying on a deprecated interface long term is never a good long term strategy.

#### 2. Does ErrorHandler Support Retry Logic On Its Own

Only through custom logic written inside the handle method itself unlike CommonErrorHandler which integrates more directly with Spring Kafka's built in retry mechanisms.

#### 3. Can A Legacy ErrorHandler And A New CommonErrorHandler Coexist In The Same Application

Yes different listeners can use different containerFactory beans configured with either interface though consolidating onto CommonErrorHandler eventually simplifies the codebase.

#### 4. Does Migrating Away From ErrorHandler Require Changing Listener Method Signatures

No the migration happens entirely in the container factory configuration. Listener methods themselves stay unchanged regardless of which error handler interface backs them.

#### 5. Is There A Migration Guide For Moving From ErrorHandler To CommonErrorHandler

Spring Kafka's own official documentation covers this exact migration in detail and is the best place to check for the most current guidance.

#### 6. Does Using ErrorHandler Prevent An Application From Using CommonErrorHandler Elsewhere

No the two can coexist across different listeners within the same application during a gradual migration without any conflict between them.

---

ErrorHandler is worth recognizing in existing code even though it belongs to an earlier design. CommonErrorHandler now covers the interface every new listener should actually use.

