# Starter Dependencies

*Spring Boot & Microservices › Spring Boot Configuration*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-4-spring-boot-configuration/spring-boot-microservices-a-to-z-starter-dependencies

*An earlier module already introduced starters as a general idea a single dependency bundling everything one feature needs. Now that this module has covered auto configuration in depth this topic looks specifically at how a starter dependency connects to that mechanism from the classpath side.*

![A starter dependency declaring no code of its own while it pulls in real library jars onto the classpath with those libraries being exactly what satisfies a waiting condition](../images/spring-boot-microservices-a-to-z-starter-dependencies/1787203103944-764814957.png)

---

## 1. What is a Starter Dependency Really?

A starter dependency is a plain dependency descriptor holding no configuration code of its own that exists purely to pull real libraries onto an application's classpath.

This distinction between a starter and its configuration module rarely matters for everyday development yet becomes valuable the moment a developer needs finer control.

Recognising exactly when this distinction starts to matter is itself a useful skill for any developer working deeply with Spring Boot.

The actual configuration classes those libraries end up triggering live in a completely separate shared module rather than inside the starter itself.

Keeping this separation in mind makes the auto configuration mechanism covered earlier in this module even easier to reason about precisely.

This clarity compounds as a developer moves on to writing their own custom starter later in this module.

> 💡 **Definition**
> 
> A starter dependency is a plain dependency descriptor holding no configuration code of its own that exists purely to pull real libraries onto an application's classpath.

---

## 2. Why Keep Starters Separate From Configuration Code?

Mixing dependency declarations together with configuration logic inside one artifact would make each one harder to reuse and version independently.

Independent versioning matters especially when several different starters all need to share the exact same underlying configuration logic.

A shared module updated once benefits every starter depending on it without needing several separate updates across each one.

### 2.1 What This Separation Provides

- One shared configuration module reused across every starter that needs it
- A starter that stays a lightweight dependency list rather than growing complex
- Freedom to add the shared configuration module alone for finer grained control
- A clear place for a custom starter to plug its own dependencies in

### 2.2 What a Merged Design Would Look Like

Merging dependency declarations and configuration logic together would force every starter to duplicate the same configuration classes across several similar artifacts.

This duplication would also mean a bug fix inside one configuration class would need to be copied manually into every duplicated starter.

Manual copying like this is exactly the kind of error prone maintenance burden the separated design avoids entirely.

| A Merged Starter Design | The Actual Separated Design |
|---|---|
| Configuration logic duplicated across similar starters | One shared module holds the configuration logic once |
| Choosing fine grained control means forking a whole starter | Choosing fine grained control means skipping the starter alone |
| A custom starter must reimplement configuration from scratch | A custom starter can reuse the same shared module pattern |

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: A Grocery Bag That Only Holds The Ingredients While A Recipe Booklet Sits On A Separate Shelf**
> 
> A grocery bag holds only the raw ingredients themselves with nothing else inside it. A recipe booklet sits on a completely separate shelf holding the actual cooking instructions that turn those same ingredients into a finished dish. A starter dependency plays the grocery bag role holding only the raw library ingredients an application needs. The shared configuration module plays the recipe booklet role sitting separately and holding the actual instructions for turning those libraries into working beans.

![A grocery bag holding only the raw ingredients themselves while a recipe booklet sits on a separate shelf holding the actual cooking instructions mirroring how a starter holds only dependencies while configuration logic lives elsewhere](../images/spring-boot-microservices-a-to-z-starter-dependencies/1787203104213-45183618.png)

---

## 4. Core Concepts

A handful of rules explain exactly how a starter connects to the auto configuration mechanism earlier in this module.

### 4.1 A Starter Is Just an Empty Descriptor

A starter itself is just an empty dependency descriptor holding no code and existing purely to declare which real libraries an application needs.

Opening a starter's own build file confirms this directly since it usually contains nothing but a short list of other dependencies.

### 4.2 It Pulls In the Libraries a Feature Needs

Declaring a starter pulls in the real libraries a given feature needs transitively without a developer listing each one individually.

This transitive pulling is exactly what saves a developer from needing to research and list every single supporting library by hand.

### 4.3 The Classpath Satisfies a Waiting Condition

Those libraries landing on the classpath are exactly what satisfies a @ConditionalOnClass check.

Seeing this connection ties starter dependencies directly back to the condition annotations covered just one topic earlier.

![A starter being just an empty dependency descriptor it pulling in the real libraries a feature needs those libraries landing on the classpath satisfying a waiting condition and the actual configuration classes living in a separate shared module](../images/spring-boot-microservices-a-to-z-starter-dependencies/1787203104276-844021328.png)

---

## 5. How It Works

A short sequence explains exactly what happens between declaring one starter and a whole feature becoming ready to use.

1. A developer declares one starter dependency
2. The build tool resolves every transitive library it bundles
3. Those libraries land on the application's classpath
4. Matching auto configuration conditions are now satisfied and their beans register

![A developer declaring one starter dependency the build tool resolving every transitive library it bundles those libraries landing on the application's classpath matching auto configuration conditions now being satisfied and the corresponding beans registering into the application context](../images/spring-boot-microservices-a-to-z-starter-dependencies/1787203104330-128046507.png)

---

## 6. Architecture & Components

Declaring a single starter in an earlier module is exactly what triggers this whole classpath driven chain of events.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-data-jpa</artifactId>
</dependency>
```

This one dependency line quietly pulls in a JPA implementation a connection pool and the shared configuration module responsible for wiring them together.

A developer inspecting the resolved dependency tree can see every one of these pulled in libraries listed explicitly.

---

## 7. Setup & Configuration

A project wanting finer grained control can add the shared configuration module directly instead of relying on a starter's broader bundle of libraries.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-autoconfigure</artifactId>
</dependency>
```

Adding this module alone still enables the matching conditional configuration classes as long as a developer supplies the specific libraries those conditions check for.

This approach demands more manual dependency management in exchange for a noticeably smaller and more deliberate classpath.

---

## 8. Basic Implementation

Swapping one data starter for a different one shows exactly how far a single dependency change can reach.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-data-mongodb</artifactId>
</dependency>
```

Replacing the earlier JPA starter with this one swaps an entire persistence stack automatically without touching any application code at all.

This kind of swap works cleanly precisely because both starters were designed around the same underlying separated pattern.

---

## 9. Advanced Concepts

Two details matter once a developer needs finer control over exactly what a starter brings in.

### 9.1 Skipping the Starter for Fine Grained Control

A project wanting fine grained control can add the shared configuration module alone without any starter bundling extra libraries it does not need.

This finer grained option is most valuable for a project with unusually strict constraints around artifact size or startup time.

![A project wanting fine grained control adding the shared configuration module alone without any starter compared to a team building its own custom starter pairing a plain dependency descriptor with its own configuration module](../images/spring-boot-microservices-a-to-z-starter-dependencies/1787203104385-194504593.png)

### 9.2 A Custom Starter Follows the Same Pattern

A team building its own custom starter pairs a plain dependency descriptor with its own configuration module the exact same way every built in starter already does.

Following this exact same pattern is what makes a custom starter feel completely native rather than bolted on awkwardly.

---

## 10. Practical / Real-World Usage

Real teams rely on this separation constantly whether or not they consciously think about starters and configuration modules as two separate pieces.

- A developer swapping one data starter for a different one and getting an entirely different persistence stack auto configured
- A platform team publishing its own internal custom starter across several company services
- A developer adding the shared configuration module alone to avoid an unwanted transitive library
- A team reviewing exactly which libraries a starter pulls in before adopting it broadly

![A developer swapping one data starter for a different one getting an entirely different persistence stack auto configured all from changing one single dependency line](../images/spring-boot-microservices-a-to-z-starter-dependencies/1787203104441-807445750.png)

---

## 11. Error Handling & Troubleshooting

Most starter related confusion traces back to a misunderstanding of exactly which artifact a piece of configuration logic lives inside.

Checking a project's resolved dependency tree is usually the fastest way to resolve this particular kind of confusion.

| Symptom | What It Usually Means |
|---|---|
| A feature works without an obvious starter declared | A different starter already transitively pulled in the same library |
| Removing a starter still leaves old behaviour in place | A leftover transitive dependency from another starter still remains |
| A custom starter's configuration never seems to apply | Its configuration module was never registered inside the imports file covered earlier |
| Two starters conflict over the same feature | Both bundle competing libraries that satisfy the same condition |

> **Debugging Tip**
> 
> A feature that seems to work without an obvious matching starter declared almost always means a different starter already transitively pulled in the exact same library.

---

## 12. Testing Performance & Security

### 12.1 Testing

A narrow test slice can depend on the shared configuration module alone to avoid pulling in every library a broader starter would otherwise bring.

This narrower dependency footprint keeps a focused test suite starting quickly without unnecessary libraries slowing it down.

### 12.2 Performance

A starter bundling more libraries than a project uses in practice adds classpath size and startup evaluation time without any real benefit.

Reviewing a starter's actual footprint occasionally is a worthwhile habit for any team running many services at scale.

### 12.3 Security

Reviewing exactly which transitive libraries a starter pulls in helps a team catch an unexpected or outdated dependency before it becomes a real risk.

A dependency scanning tool run regularly against a resolved dependency tree can automate much of this same review.

---

## 13. Best Practices

- Prefer a starter for everyday development since it covers most common needs directly
- Reach for the shared configuration module alone only when a starter proves too broad
- Review a new starter's transitive dependencies before adopting it across a team
- Follow the same separated pattern when authoring any custom starter
- Remove an unused starter entirely rather than leaving its libraries dangling on the classpath

### Key Takeaway

1. A starter is an empty dependency descriptor with no configuration code of its own
2. It pulls real libraries onto the classpath which satisfies waiting auto configuration conditions
3. The actual configuration classes live in a separate shared configuration module
4. A custom starter can follow this exact same separated pattern for its own dependencies

