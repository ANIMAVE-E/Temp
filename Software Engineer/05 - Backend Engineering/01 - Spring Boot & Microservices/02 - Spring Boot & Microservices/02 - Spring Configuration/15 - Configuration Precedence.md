# Configuration Precedence

*Spring Boot & Microservices › Spring Configuration*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-2-spring-configuration/spring-boot-microservices-a-to-z-configuration-precedence

*Properties Files YAML Configuration Environment Variables and System Properties each explained one source on its own without ever saying what happens when two of them define the exact same key. This topic finally answers that question directly.*

![A command line argument a system property an environment variable and application.yml all feeding into Spring with the highest ranking source that defines the key winning](../images/spring-boot-microservices-a-to-z-configuration-precedence/1787198370268-58881856.png)

---

## 1. What is Configuration Precedence?

Configuration Precedence is the fixed order Spring follows when more than one configuration source defines the same key deciding exactly which value ultimately wins.

A key like server dot port might be set inside application dot yml and also passed as a system property with precedence determining which of those two values the application ends up using.

This exact scenario is one of the most common ways a team first discovers that configuration precedence exists at all.

A platform managed rollout often relies on this exact same pattern to change one value across many running instances without rebuilding anything.

This same underlying idea is what makes a canary style rollout possible where only a small slice of instances receive a new override at first.

A CI pipeline passing a system property that quietly overrides a value a developer expected from application dot yml is a realistic picture of precedence mattering in practice.

Understanding this order well saves a developer from spending an afternoon chasing a value that was never wrong in the file at all.

> 💡 **Definition**
> 
> Configuration Precedence is the fixed order Spring follows when more than one source defines the same key deciding exactly which value ultimately wins.

---

## 2. Why Do We Need It?

A project drawing configuration from several sources at once needs a predictable rule for resolving a conflict rather than leaving the outcome to chance.

This predictability becomes especially valuable the moment a team starts relying on several of the sources covered earlier in this module together.

### 2.1 What Configuration Precedence Makes Possible

- Overriding a file based default temporarily through a command line flag
- Predicting exactly which value an application will use before it even starts
- Debugging a conflicting value by checking sources in a known fixed order
- Layering a base configuration with targeted overrides for a specific launch

### 2.2 What Would Be Lost Without It

Without a fixed precedence order a conflicting key would resolve unpredictably making a running application's behaviour difficult to reason about.

| Without Configuration Precedence | With Configuration Precedence |
|---|---|
| A conflicting key resolves unpredictably | A conflicting key always resolves the exact same way |
| Debugging a wrong value means guessing at random | Debugging a wrong value means checking a known fixed order |
| Overriding a file value requires editing the file | Overriding a file value can happen through a higher ranked source |

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: An Overhead Projector's Stack Of Transparency Sheets**
> 
> An overhead projector can stack several transparency sheets on top of one another at once. The topmost sheet's markings are exactly what the audience sees wherever that sheet has something written but wherever the top sheet is left blank at that exact spot the mark on the sheet underneath shows through instead. Configuration Precedence works exactly like this stack of sheets. A command line argument sits on top followed by a system property an environment variable and finally a file based value at the very bottom with Spring always showing whichever sheet is both highest in the stack and truly has something written for that particular key.

![A top transparency sheet marked at one spot showing through as the visible result while a blank spot on that same sheet lets the bottom sheet's mark show through instead](../images/spring-boot-microservices-a-to-z-configuration-precedence/1787198370667-241690629.png)

---

## 4. Core Concepts

A simplified but practically accurate order captures the precedence a Spring Boot application follows most often.

### 4.1 The Practical Precedence Order

From highest to lowest a command line argument a JVM system property an OS environment variable a profile specific file the plain application file and finally a default value each rank in that exact order.

### 4.2 Only The Conflicting Key Is Affected

Precedence only decides an outcome for a key that truly appears in more than one source every other key simply comes from whichever single source defines it.

### 4.3 Precedence Applies Per Key Not Per File

One key from a lower ranked source can still win if no higher ranked source happens to define that specific key at all.

A team that documents its precedence expectations clearly avoids this exact kind of confusion during a shared debugging session.

A developer chasing a hard to reproduce bug often reaches for a quick command line override to test a theory before touching any file.

![Command line arguments ranking above JVM system properties above OS environment variables above a profile specific file above the application file above default properties](../images/spring-boot-microservices-a-to-z-configuration-precedence/1787198370749-538329331.png)

---

## 5. How It Works

A short sequence explains exactly how Spring resolves a single requested key.

1. Spring builds an ordered list of every available property source at startup
2. A key gets requested through Value or Environment
3. Each source is queried starting from the highest ranked one
4. The first source that defines the key provides the final resolved value

![Spring building an ordered list of sources a key being requested each source being queried from the highest ranked one and the first source that defines the key winning](../images/spring-boot-microservices-a-to-z-configuration-precedence/1787198370830-466258021.png)

---

## 6. Architecture & Components

A short example shows precedence resolving a real conflict between two sources.

**bash**

```bash
# application.yml sets server.port to 8080
java -Dserver.port=9090 -jar orders-service.jar
```

Even though application dot yml sets the port to 8080 the system property ranks higher meaning the application starts on port 9090 instead.

**bash**

```bash
# Remove the override to fall back to the file based value
java -jar orders-service.jar
```

Removing the dash D flag entirely lets the value fall back down to whatever application dot yml already specifies.

---

## 7. Setup & Configuration

Reading the resolved value works through the exact same Value annotation many topics earlier in this course.

**java**

```java
@Value("${server.port}")
private int port;
```

Value never needs to know which source ultimately won since precedence has already been resolved by the time this field gets populated.

This separation is exactly why a developer can freely move a value between sources without ever needing to touch the class that reads it.

---

## 8. Basic Implementation

Checking Environment directly is a quick way to confirm which value won a precedence conflict.

**java**

```java
@Autowired
private Environment environment; public void logPort() { System.out.println(environment.getProperty("server.port"));
}
```

Printing the resolved value this way during startup confirms exactly what an application ended up using without needing to inspect every source by hand.

A short startup log line like this pays for itself the very first time a precedence related bug shows up in a shared environment.

---

## 9. Advanced Concepts

Two surprising details are worth understanding clearly since both trip up developers who assume the opposite.

### 9.1 A Profile Specific File Outranks The Plain File

A profile specific file like application dash prod dot yml outranks the plain application dot yml even though many developers assume the reverse at first.

![A profile specific file outranking the plain application file even though intuition suggests otherwise alongside a PropertySource loaded key sitting lower than the main application file](../images/spring-boot-microservices-a-to-z-configuration-precedence/1787198370908-889428272.png)

### 9.2 A PropertySource Loaded Key Ranks Below The Main File

A key loaded through PropertySource typically sits lower in precedence than the main application file which surprises developers expecting a custom file to always win.

Keeping this ranking in mind avoids a confusing debugging session where a custom file seems to be silently ignored.

---

## 10. Practical / Real-World Usage

Real teams lean on precedence constantly whenever a value needs a temporary or environment specific override.

- A quick command line override for local testing without touching any file
- A CI pipeline forcing a test specific value regardless of what a file contains
- A profile specific file overriding just a handful of values for one environment
- A container platform injecting an environment variable that overrides a packaged default

![A CI pipeline setting a system property for testing that stays in place afterward causing a developer's expected application.yml value to never apply at all](../images/spring-boot-microservices-a-to-z-configuration-precedence/1787198370989-298902612.png)

---

## 11. Error Handling & Troubleshooting

Precedence related problems usually trace back to a higher ranked source quietly overriding a value someone expected from a file.

| Symptom | What It Usually Means |
|---|---|
| A file value never seems to apply | A higher ranked source such as a system property is overriding it |
| A value works in one environment but not another | A different source is winning the precedence conflict in each environment |
| A leftover CI override affects a later run | A system property set for testing was never cleared afterward |
| A profile specific value does not apply as expected | The wrong profile is active or the file naming does not match the profile |

Confirming which profile is truly active through a quick startup log line usually clears up this kind of confusion fast.

> **Debugging Tip**
> 
> A file value that never seems to apply almost always means a higher ranked source such as a command line argument or a system property is quietly overriding it.

---

## 12. Testing Performance & Security

### 12.1 Testing

A test can rely on precedence deliberately by passing a system property or a command line argument that overrides just the values a specific test needs.

This deliberate use of precedence keeps a test isolated without needing a completely separate configuration file just for that one test.

A CI pipeline forcing a test specific value this way guarantees a run behaves identically no matter what a shared file happens to contain.

This guarantee matters most when several developers share the same repository and each expects a test run to behave predictably.

### 12.2 Performance

Resolving precedence adds a negligible cost since Spring only walks through its ordered list of sources once for each key during startup.

This cost stays roughly the same no matter how many separate sources a project ends up combining.

### 12.3 Security

A higher ranked source accidentally overriding a carefully configured file based security setting is a real risk worth checking for during a security review.

A short review of every active system property and environment variable before a production deployment is a simple way to catch this kind of risk early.

Keeping a profile specific override file small and focused makes it far easier to review exactly what changes for that one environment.

---

## 13. Best Practices

- Learn the practical precedence order well enough to predict a conflict before it happens
- Clear a temporary system property or environment variable once its purpose is done
- Use a profile specific file for environment differences rather than scattered overrides
- Log the resolved value of a critical key during startup to confirm precedence behaved as expected
- Document any command line override a deployment script depends on clearly

### Key Takeaway

1. Configuration Precedence is the fixed order Spring uses to resolve a key defined in more than one source
2. A command line argument ranks above a system property which ranks above an environment variable
3. A profile specific file outranks the plain application file despite common intuition
4. A PropertySource loaded key typically ranks below the main application file

