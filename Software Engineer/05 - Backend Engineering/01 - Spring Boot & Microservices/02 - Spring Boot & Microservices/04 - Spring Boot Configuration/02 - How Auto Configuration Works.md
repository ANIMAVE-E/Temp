# How Auto Configuration Works

*Spring Boot & Microservices › Spring Boot Configuration*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-4-spring-boot-configuration/spring-boot-microservices-a-to-z-how-auto-configuration-works

*The previous topic covered auto configuration as a general idea inspecting the classpath and configuring beans automatically. This topic opens the mechanism up further and walks through exactly which file lists every candidate and exactly how Spring Boot works through that list at startup.*

![A META-INF imports file listing every candidate class an import selector reading this whole list at startup and every listed candidate then being evaluated one by one](../images/spring-boot-microservices-a-to-z-how-auto-configuration-works/1787202961403-78372724.png)

---

## 1. What Drives Auto Configuration Internally?

A single file bundled inside Spring Boot's own jars lists every candidate auto configuration class by its fully qualified name.

This file lives quietly inside the framework's own jar and most developers never open it directly during ordinary day to day work.

Opening it once out of curiosity is still a worthwhile exercise for any developer wanting to see the full scale of what auto configuration covers.

An import selector reads that entire list at startup and works through every single candidate it names one at a time.

This selector runs as part of the standard Spring context startup sequence rather than as some separate step a developer needs to trigger manually.

This tight integration is exactly why auto configuration feels like a natural part of startup rather than a bolted on extra step.

> 💡 **Definition**
> 
> A single file bundled inside Spring Boot's own jars lists every candidate auto configuration class by its fully qualified name which an import selector reads and works through at startup.

---

## 2. Why Does This Deserve a Closer Look?

Understanding the general idea from the previous topic is enough for everyday use but debugging a subtle ordering issue needs a closer look at the actual mechanism.

Most developers can go months without ever needing this deeper mechanism until one particular ordering bug finally forces the question.

That first encounter with an ordering bug is often the moment a developer's mental model of Spring Boot grows noticeably deeper.

### 2.1 What This Closer Look Provides

- A clear picture of where the full candidate list truly lives
- An understanding of how ordering between candidates gets decided
- The vocabulary needed to read a debug auto configuration report confidently
- A foundation for writing a custom auto configuration class later in this module

### 2.2 What Staying at the Surface Level Would Miss

Staying only at the surface level leaves a developer unable to explain why one auto configuration class evaluates before another when the two interact.

This gap in understanding rarely matters until two candidates truly conflict and a developer needs to reason precisely about their evaluation order.

| Surface Level Understanding | This Deeper Mechanism |
|---|---|
| Auto configuration just works somehow | A specific file and selector drive the whole process |
| Ordering between classes feels arbitrary | Ordering follows explicit annotations a developer can read |
| A missing bean is hard to explain | The debug report traces the exact candidate and condition involved |

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: A Factory Assembly Line Where Each Station Only Switches On If Its Required Part Has Arrived**
> 
> A factory assembly line runs through many stations in a fixed sequence where each station checks whether its required part has arrived before switching itself on. A station with no part waiting simply stays idle while the line moves on to the next one in sequence. This same assembly line structure describes exactly how auto configuration works internally. Every candidate class sits at its own station in a fixed evaluated order checking whether its own required condition has been met before registering any beans at all.

![A factory assembly line where each station checks whether its required part has arrived before switching on with a station only activating once its own part is present mirroring how each auto configuration candidate checks its own condition](../images/spring-boot-microservices-a-to-z-how-auto-configuration-works/1787202961756-365939938.png)

---

## 4. Core Concepts

A handful of pieces explain exactly how Spring Boot turns one long file listing candidates into a working set of beans.

### 4.1 @AutoConfiguration Marks a Candidate Class

The @AutoConfiguration annotation marks a class as one of these candidates letting Spring Boot recognise it as belonging to this mechanism.

Earlier versions of Spring Boot used a slightly different annotation for this same purpose though the underlying idea has stayed consistent.

Reading documentation for an older Spring Boot version can still feel familiar once a developer recognises this same underlying idea beneath a different name.

### 4.2 An Import Selector Loads the Full List

A dedicated import selector loads the full list of candidate class names straight from the classpath during startup.

Every jar contributing to the classpath can add its own entries to this list letting several separate libraries plug into the same mechanism at once.

### 4.3 Ordering Annotations Decide Sequence

Ordering annotations decide which candidate gets evaluated before another whenever the sequence between two of them matters at all.

Most candidates carry no ordering annotation at all since most of them have no real dependency on any other candidate.

![@AutoConfiguration marking a class as one of these candidates an import selector loading the full list from the classpath ordering annotations deciding which candidate is evaluated first and each candidate's own conditions then being checked in that order](../images/spring-boot-microservices-a-to-z-how-auto-configuration-works/1787202961814-227288896.png)

---

## 5. How It Works

A short sequence explains exactly what happens between application startup and every matching candidate ending up inside the application context.

1. Application startup begins and an import selector loads every candidate listed on the classpath
2. The full candidate list is sorted by its declared ordering
3. Each candidate is evaluated against its own conditions in turn
4. Every matching candidate is imported into the application context

![Application startup beginning an import selector loading every candidate listed on the classpath the full candidate list being sorted by its declared ordering each candidate being evaluated against its own conditions in turn and every matching candidate being imported into the application context](../images/spring-boot-microservices-a-to-z-how-auto-configuration-works/1787202961874-283376835.png)

---

## 6. Architecture & Components

A minimal candidate class shows the @AutoConfiguration annotation and a single conditional bean working together.

**java**

```java
@AutoConfiguration
@ConditionalOnClass(DataSource.class)
public class SimpleDataSourceAutoConfiguration { @Bean @ConditionalOnMissingBean public DataSource dataSource() { return DataSourceBuilder.create().build(); }
}
```

This class only contributes its DataSource bean when the DataSource class itself is present and no other DataSource bean already exists.

Both of these conditions working together is exactly what keeps this candidate from clashing with a developer's own explicit DataSource bean.

---

## 7. Setup & Configuration

A custom candidate class registers itself inside the same imports file that every built in candidate already uses.

**properties**

```properties
# META-INF/spring/org.springframework.boot.autoconfigure.AutoConfiguration.imports
com.example.SimpleDataSourceAutoConfiguration
```

Adding one line to this file is all it takes to plug a brand new candidate into the exact same mechanism covered throughout this topic.

This simplicity is deliberate letting any library author extend Spring Boot without needing to touch any of the framework's own source code.

---

## 8. Basic Implementation

Ordering annotations let one candidate declare that it must be evaluated before or after another specific candidate.

**java**

```java
@AutoConfiguration
@AutoConfigureAfter(SimpleDataSourceAutoConfiguration.class)
public class SimpleJpaAutoConfiguration {
}
```

This ordering guarantees the DataSource candidate runs first since the JPA candidate here depends on a DataSource bean already existing.

Without this explicit ordering the two candidates could theoretically evaluate in either order producing a confusing failure only under certain conditions.

---

## 9. Advanced Concepts

Two details matter once a project relies on several candidates that interact with each other.

### 9.1 Ordering Solves Cross Candidate Dependencies

A candidate depending on a bean another candidate creates relies entirely on ordering annotations to guarantee the right evaluation sequence.

Skipping this ordering step is a common source of hard to reproduce startup failures in a project with several interacting custom candidates.

![One candidate depending on a bean another one creates relying on ordering annotations to guarantee the right evaluation sequence compared to a single candidate excluded by name turning off just that one piece without touching the rest](../images/spring-boot-microservices-a-to-z-how-auto-configuration-works/1787202961937-152768771.png)

### 9.2 A Single Candidate Can Be Excluded by Name

Excluding a single candidate by name turns off just that one piece of auto configuration without touching any of the others still active.

This fine grained exclusion is far safer than disabling auto configuration broadly since every other unrelated candidate keeps working normally.

---

## 10. Practical / Real-World Usage

Real teams rarely write a brand new candidate every day but understanding this mechanism pays off whenever one needs debugging or extending.

- A team building its own custom starter registering its own class inside the same imports file
- A developer excluding one specific auto configuration class that conflicts with a custom bean
- A developer reading ordering annotations to understand why one bean depends on another existing first
- A platform team documenting a company wide custom starter's own auto configuration candidates

![A team building its own custom starter registering its own class inside the same imports file with that class now plugging into the exact same mechanism as every built in one](../images/spring-boot-microservices-a-to-z-how-auto-configuration-works/1787202962006-376981027.png)

---

## 11. Error Handling & Troubleshooting

Most problems at this deeper level trace back to a missing imports file entry or an ordering annotation pointing at the wrong class.

Checking both of these two possibilities first resolves the overwhelming majority of issues a developer runs into at this deeper level.

| Symptom | What It Usually Means |
|---|---|
| A custom candidate never seems to run at all | Its class name is missing from the imports file entirely |
| Two candidates create beans in the wrong order | An ordering annotation is missing or points at the wrong class |
| An exclusion has no visible effect | The excluded class name does not exactly match the real one |
| A candidate throws an error during evaluation | One of its own required beans was not available yet due to ordering |

> **Debugging Tip**
> 
> A custom candidate that never seems to run at all almost always means its fully qualified class name is missing or misspelled inside the imports file.

---

## 12. Testing Performance & Security

### 12.1 Testing

A test targeting one specific candidate can load just that class directly rather than bootstrapping the entire application context around it.

This narrower approach keeps a focused test fast since it avoids evaluating every other unrelated candidate on the classpath.

### 12.2 Performance

Sorting and evaluating a long candidate list adds a small fixed cost at startup regardless of how many candidates ultimately end up matching.

This fixed cost stays roughly the same whether an application ends up using ten of these candidates or only one.

### 12.3 Security

A custom candidate contributed by a third party dependency deserves the same scrutiny as any other code since it can register beans just like a built in one.

A team pulling in an unfamiliar dependency should check its own imports file entries the same way they would review any other unfamiliar code.

---

## 13. Best Practices

- Use ordering annotations explicitly whenever one candidate truly depends on another
- Keep a custom candidate's conditions narrow so it only activates when truly appropriate
- Register a custom candidate inside the standard imports file rather than any older mechanism
- Read the debug report before assuming a missing bean is a bug rather than an unmet condition
- Document any custom candidate clearly for other developers relying on the same starter

### Key Takeaway

1. A dedicated imports file lists every candidate auto configuration class by name
2. An import selector loads and works through that entire list at startup
3. Ordering annotations decide which candidate is evaluated before another
4. A custom candidate plugs into this same mechanism by adding one line to that file

