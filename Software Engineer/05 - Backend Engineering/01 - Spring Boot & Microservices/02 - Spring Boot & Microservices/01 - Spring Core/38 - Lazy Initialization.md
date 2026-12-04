# Lazy Initialization

*Spring Boot & Microservices › Spring Core*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-1-spring-core/spring-boot-microservices-a-to-z-lazy-initialization

*The Singleton topic mentioned in passing that a singleton bean is normally constructed eagerly during startup unless lazy initialization is requested explicitly. This topic finally explains exactly what that means letting a bean skip startup entirely and wait until the very first moment something needs it.*

![A bean marked Lazy skipping creation during startup and only being constructed the moment its first actual use occurs then staying cached for every later use](../images/spring-boot-microservices-a-to-z-lazy-initialization/1787169817402-955855903.png)

---

## 1. What is Lazy Initialization?

Lazy initialization is a way of telling Spring to delay creating a bean until the exact moment something first needs it rather than constructing it eagerly during application startup.

This flips the default behaviour covered in the Singleton topic where every ordinary bean is normally constructed the moment the application starts regardless of whether it gets used right away.

Recognising this as a flip rather than a brand new idea makes lazy initialization easier to reason about since every rule already learned about singleton still applies once the bean is finally built.

A rarely used PdfReportEngine that only a handful of admin users ever trigger is exactly the kind of class lazy initialization was designed to help.

Every other user of the application benefits from a slightly faster startup precisely because that particular class never even gets constructed during their session.

> 💡 **Definition**
> 
> Lazy initialization delays the construction of a bean until the first moment it is requested instead of building it eagerly during application startup.

---

## 2. Why Do We Need It?

Constructing every single bean during startup adds up especially once an application contains dozens of heavy classes that many users may never trigger during a given run.

### 2.1 What Lazy Initialization Makes Possible

- Shortening application startup time by skipping rarely used beans
- Avoiding the cost of building an expensive object nobody ends up using
- Letting a heavy resource only get created the moment it is truly needed
- Keeping most of the application snappy to start even as it grows larger

### 2.2 What Would Be Lost Without It

Without lazy initialization every bean no matter how rarely used or how expensive to construct would still be built during every single application startup.

| Without Lazy Initialization | With Lazy Initialization |
|---|---|
| Every bean is built during startup regardless of use | Rarely used beans skip startup entirely |
| Startup time grows with every heavy class added | Startup time stays lighter by deferring rarely used beans |
| Expensive beans built even if never used at all | Expensive beans built only the moment they are needed |

This shift in timing does not remove the cost entirely. It simply moves that cost to a moment when it is far more likely to be worth paying.

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: A Made To Order Kitchen**
> 
> A large buffet restaurant cooks every single dish before the doors even open ready for any guest who might want it. A made to order kitchen works differently. It only starts cooking a specific dish the moment a guest places that order saving effort on dishes nobody ends up wanting that day. Lazy initialization turns a bean into exactly that made to order dish. Instead of building every bean before the application even starts handling traffic a lazy bean waits patiently until the first real request for it arrives and only then does the container start cooking.

Neither the kitchen nor the container wastes effort preparing something that might never be ordered which is the entire point of choosing this deferred approach.

![A buffet with every dish pre cooked before opening compared to a made to order kitchen cooking a dish only once it is ordered mirroring eager bean creation versus lazy initialization](../images/spring-boot-microservices-a-to-z-lazy-initialization/1787169817774-395991621.png)

---

## 4. Core Concepts

A handful of rules explain exactly how lazy initialization changes the timing a bean gets built.

### 4.1 Delays Bean Creation Until First Use

A lazy bean simply does not exist inside the container until the exact moment some other code first asks for it.

This absence is not a bug or an oversight. It is precisely the deferred behaviour the annotation was designed to produce for exactly this kind of class.

### 4.2 Opposite Of The Default Eager Creation

Every ordinary singleton bean is created eagerly during startup unless lazy initialization is explicitly requested for that specific bean.

This default toward eager creation reflects a reasonable assumption that most beans in a typical application truly get used shortly after the application starts anyway.

### 4.3 Can Be Applied Per Bean Or Globally

A developer can mark just one specific bean lazy or flip a single global setting that makes every bean in the entire application lazy at once.

### 4.4 Trades Faster Startup For A First Use Delay

The very first request that touches a lazy bean pays a small extra delay while that bean finally gets constructed on the spot.

### 4.5 A Fair Tradeoff Not A Free Lunch

Lazy initialization never eliminates the cost of building a bean. It only decides exactly when that unavoidable cost gets paid during the life of the application.

![Lazy initialization delaying bean creation until first use as the opposite of default eager creation applicable per bean or globally trading faster startup for a first use delay](../images/spring-boot-microservices-a-to-z-lazy-initialization/1787169817855-38704943.png)

---

## 5. How It Works

The container follows a noticeably different sequence for a lazy bean compared to an ordinary eager one.

1. The application starts and the lazy bean is skipped entirely
2. The application finishes starting up without that bean existing yet
3. The first injection point or lookup finally resolves the bean
4. The instance is created at that moment and cached for every later use

![The application starting up while skipping a lazy bean finishing startup then finally creating that bean the moment its first injection point resolves it and caching it from then on](../images/spring-boot-microservices-a-to-z-lazy-initialization/1787169817943-728103142.png)

---

## 6. Architecture & Components

Declaring a bean lazy only requires adding one small annotation alongside its usual stereotype.

**java**

```java
@Service
@Lazy
public class PdfReportEngine {
}
```

This single annotation tells the container PdfReportEngine should skip construction during startup and wait until the first real request for it instead.

| Approach | Scope Affected |
|---|---|
| Lazy on one class | Only that specific bean is deferred |
| Global lazy flag | Nearly every bean in the application is deferred |

---

## 7. Setup & Configuration

A global lazy initialization setting can flip every bean in the entire application to this same lazy behaviour at once.

**java**

```java
spring.main.lazy-initialization=true
```

Setting this single property inside application properties makes nearly every bean across the whole application wait until first use rather than building eagerly at startup.

A team experimenting with startup time during local development often finds this global flag a quick way to see how much of their total startup cost comes from bean construction alone.

---

## 8. Basic Implementation

A slightly larger example shows lazy initialization applied specifically to one heavy class rather than globally.

**java**

```java
@Service
@Lazy
public class MachineLearningModelLoader { public MachineLearningModelLoader() { // loads a large model file from disk } public String predict(String input) { return "prediction"; }
}
```

Applications that never call predict during a given run never pay the cost of loading that large model file at all since MachineLearningModelLoader is never constructed.

This is precisely the scenario lazy initialization was built for where a heavy resource sits unused far more often than it is called upon.

---

## 9. Advanced Concepts

Two situations reveal behaviour that goes beyond the simple deferred construction case covered so far.

### 9.1 A Lazy Bean Injected Into An Eager Singleton

Injecting a lazy bean directly into a normal eager singleton forces that lazy bean to still be constructed during startup since the eager singleton needs it right away to finish its own construction.

![A lazy bean injected into an eager singleton still being created during startup anyway compared to a global lazy initialization flag making every bean lazy at once](../images/spring-boot-microservices-a-to-z-lazy-initialization/1787169818028-133988210.png)

### 9.2 The Global Flag Affects Nearly Everything

Turning on the global lazy initialization setting affects almost every bean across the application which can shift startup problems from immediately visible to appearing later during the first real request instead.

A team relying on this global flag in production should test carefully since a startup failure hiding behind a rarely used bean can surface unexpectedly during real traffic.

---

## 10. Practical / Real-World Usage

Real applications reach for lazy initialization for any heavy class that only a small fraction of runs need at all.

- MachineLearningModelLoader skipping a large file load until a prediction is requested
- PdfReportEngine skipping expensive setup until an admin generates a report
- A rarely used integration client only connecting once that specific feature is triggered
- The global lazy flag used during local development for a faster feedback loop

Every one of these examples shares the same underlying goal of paying an unavoidable construction cost only when that cost is truly about to be worthwhile.

![MachineLearningModelLoader loading only when a prediction is requested and PdfReportEngine loading only when an admin generates a report both giving everyone else a faster startup](../images/spring-boot-microservices-a-to-z-lazy-initialization/1787169818114-492529261.png)

---

## 11. Error Handling & Troubleshooting

Lazy initialization related problems usually trace back to a startup error that has simply moved somewhere else rather than disappeared.

| Symptom | What It Usually Means |
|---|---|
| A configuration error appears during the first request instead of startup | The broken bean was marked lazy and its failure was deferred |
| A lazy bean seems to build during startup anyway | It is being injected into an eager singleton forcing early creation |
| First request after startup feels slower than expected | A lazy bean is being constructed for the first time on that request |
| Global lazy flag causes unexpected startup order issues | A bean that truly needed eager creation was accidentally deferred |

> **Debugging Tip**
> 
> When a configuration error only appears on the first real request rather than during startup check whether the failing bean was marked lazy since its construction simply moved to that first request.

---

## 12. Testing Performance & Security

### 12.1 Testing

A test can request a lazy bean directly from the application context and measure whether it constructs correctly on that first access without needing to wait for full application startup.

This direct request bypasses waiting for a real triggering event making it a fast and reliable way to verify a lazy bean constructs without error.

### 12.2 Performance

Lazy initialization directly improves startup time at the cost of a small delay on whichever request first touches that bean making it a genuine tradeoff rather than a pure win.

Measuring both numbers together rather than looking at startup time alone gives a far more honest picture of whether lazy initialization truly helped a specific application.

### 12.3 Security

A lazy bean performing a security relevant check during construction may delay that check until well after startup which is worth considering for anything validating configuration or credentials.

Moving such a check to a predictable startup phase rather than an unpredictable first request is usually the safer choice for anything validating credentials or configuration.

---

## 13. Best Practices

- Reserve lazy initialization for truly expensive or rarely used beans
- Avoid marking a bean lazy if something else depends on it eagerly anyway
- Consider the global lazy flag for faster local development rather than production
- Watch for startup errors quietly moving to the first request instead of disappearing
- Measure actual startup time before assuming lazy initialization is worth the tradeoff

Following these practices keeps lazy initialization a deliberate optimisation rather than a habit applied everywhere without considering its real tradeoffs.

### Key Takeaway

1. Lazy initialization delays a bean's construction until its first real use instead of startup
2. It can be applied to one specific bean or flipped globally across the whole application
3. A lazy bean injected into an eager singleton still gets constructed during startup anyway
4. The tradeoff is faster startup time against a small delay on whichever request uses it first

