# Environment Variables

*Spring Boot & Microservices › Spring Configuration*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-2-spring-configuration/spring-boot-microservices-a-to-z-environment-variables

*Properties Files and YAML Configuration both live inside a file shipped somewhere near the jar. This topic covers a source that never lives inside a file at all and instead surrounds the running process from the operating system itself.*

![The shell setting DATABASE_URL the JVM process starting Spring reading the environment variable and the value joining the property source stack](../images/spring-boot-microservices-a-to-z-environment-variables/1787198213334-832274714.png)

---

## 1. What is an Environment Variable?

An environment variable is a key value pair set at the operating system level that becomes visible to a process the moment it starts rather than being read from any file the application ships with.

Spring Boot reads every environment variable available to its process and folds each one into the exact same property source stack a properties file or a YAML file would join.

A container started with DATABASE_URL already set before the application process even begins is a realistic picture of this source used well.

Nothing about the application code needs to know or care that the value happened to arrive through the operating system rather than a file.

> 💡 **Definition**
> 
> An environment variable is a key value pair set at the operating system level that becomes visible to a process at startup and joins the same property source stack as any file based configuration.

---

## 2. Why Do We Need It?

A value that needs to travel with a running process rather than a packaged file benefits from a source that lives at the operating system level instead.

This need only grows stronger once a platform manages an application entirely through orchestration rather than through files baked into an image.

A managed platform commonly injects a PORT variable this way expecting the application to bind to whatever value it finds rather than a fixed number.

A build server typically clears a temporary test credential the moment its pipeline finishes reducing how long a sensitive value stays available.

### 2.1 What Environment Variables Make Possible

- Supplying a value to a process without shipping any extra file alongside it
- Setting a value through a deployment platform or a container orchestrator directly
- Keeping a credential completely outside the application's own file system
- Changing a value for one running instance without touching any other instance

### 2.2 What Would Be Lost Without It

Without environment variables every value would need a file sitting somewhere on disk which becomes awkward the moment a platform manages deployment entirely through configuration rather than files.

| Without Environment Variables | With Environment Variables |
|---|---|
| Every value needs a file present on disk | A value can be set directly by the platform at startup |
| A container image needs a mounted file for each value | A container can receive a value through a simple flag |
| Changing one value means changing a file inside the image | Changing one value means changing what the platform passes in |

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: A Shipping Container's Placard Bolted To The Outside**
> 
> A shipping container never carries its routing instructions hidden inside its own cargo. Before it ever leaves the yard the shipping company bolts a placard onto the outside of the container listing exactly where it needs to go next. The container itself never opens up to check this information it simply arrives wherever the bolted placard says and a completely different placard the next trip sends the exact same container somewhere else entirely. An environment variable plays this exact same role for a running process. The value sits bolted onto the outside of the process by the operating system before the process ever starts letting the exact same application read a different value on a different placard for every environment it runs in.

![A shipping yard bolting a placard onto the outside of a container with the container never opening itself and simply reading whatever placard is bolted on that trip](../images/spring-boot-microservices-a-to-z-environment-variables/1787198213708-739014966.png)

---

## 4. Core Concepts

A handful of rules explain exactly how an environment variable behaves once Spring encounters it.

### 4.1 Set At The Operating System Level

An environment variable is set through the shell the container runtime or the deployment platform rather than through any file the application itself contains.

### 4.2 Upper Snake Case Naming Convention

An environment variable is conventionally written in upper snake case such as DATABASE_URL rather than the lower dot separated style a properties file uses.

### 4.3 Relaxed Binding Maps It To A Property Key

Spring automatically maps SPRING_DATASOURCE_URL to the property key spring dot datasource dot url without any manual translation needed.

### 4.4 Inherited By Every Child Process

A process started from within another process automatically inherits every environment variable the parent process already had set.

### 4.5 Precedence Over A File Based Source

An environment variable typically outranks a value from application dot properties letting a deployment override a file based default without editing the file at all.

A short setup script that exports every required variable saves a developer from typing several export commands by hand every single time.

![Set at the operating system level upper snake case naming relaxed binding mapping it to a property key and inheritance by every child process as the core rules of environment variables](../images/spring-boot-microservices-a-to-z-environment-variables/1787198213794-369225527.png)

---

## 5. How It Works

A short sequence explains exactly how an operating system level value ends up resolvable through Value or Environment.

1. The operating system sets the variable before the process starts
2. The JVM process starts inside that already configured environment
3. Spring reads SPRING_DATASOURCE_URL from the process environment
4. Relaxed binding maps that variable to the property key spring dot datasource dot url

![The operating system setting the variable first the JVM process starting inside that environment Spring reading the variable and relaxed binding mapping it to the matching property key](../images/spring-boot-microservices-a-to-z-environment-variables/1787198213931-521633911.png)

---

## 6. Architecture & Components

A short shell command shows exactly how a variable gets set before an application starts.

**bash**

```bash
export DATABASE_URL=jdbc:postgresql://prod-host:5432/orders
java -jar orders-service.jar
```

Nothing inside the jar itself changes here since the value simply becomes visible to the process the moment it starts running.

**bash**

```bash
echo $DATABASE_URL
```

Printing a variable this way from the same shell confirms exactly what value a process starting from that shell would see.

A container orchestrator often pulls a database URL from a managed secret store keeping it out of any plain configuration file entirely.

---

## 7. Setup & Configuration

Reading a value set this way still works through the exact same Value annotation many topics earlier in this course.

**java**

```java
@Value("${DATABASE_URL}")
private String databaseUrl;
```

Value has no idea whether this key came from an environment variable a properties file or a YAML file since every source resolves down to the same underlying property key.

This consistency is exactly why a team can move a value between an environment variable and a properties file without touching the code that reads it.

---

## 8. Basic Implementation

Reading a raw environment variable directly through the JDK is also possible without going through Spring at all.

**java**

```java
String databaseUrl = System.getenv("DATABASE_URL");
```

Most Spring applications avoid this direct approach in favour of Value or Environment since those two stay consistent no matter which configuration source ultimately supplies the value.

Reaching for System dot getenv directly also loses the fallback default syntax Value already provides for free.

---

## 9. Advanced Concepts

Two limitations are worth understanding clearly before relying heavily on this source.

### 9.1 Every Environment Variable Is A Plain String

A number or a boolean value still arrives as plain text meaning Spring or the application code must parse it into the correct type.

![Every environment variable being a plain string requiring parsing compared to a variable set in one shell session never being visible to a sibling process in another session](../images/spring-boot-microservices-a-to-z-environment-variables/1787198214111-574668203.png)

### 9.2 A Variable Only Lives Inside Its Own Session

A variable exported inside one terminal session or one container never automatically becomes visible to a completely separate session or container.

A developer switching between two separate terminal windows often rediscovers this limitation the first time a variable seems to disappear unexpectedly.

---

## 10. Practical / Real-World Usage

Real deployments reach for environment variables constantly especially once containers enter the picture.

- A container orchestrator injecting a database URL into a running pod
- A continuous integration pipeline supplying a temporary credential for a test run
- A cloud platform setting a port number the application must listen on
- A local developer exporting a personal value before starting the application manually

![A docker run command passing DATABASE_URL through a flag with the container starting with that value already set and Spring reading it without any extra setup](../images/spring-boot-microservices-a-to-z-environment-variables/1787198214195-220629476.png)

---

## 11. Error Handling & Troubleshooting

Environment variable problems usually trace back to a value that was set in the wrong place or never set at all.

| Symptom | What It Usually Means |
|---|---|
| A key never resolves to any value | The variable was never exported in the session the process started from |
| A value works locally but not inside a container | The variable was set on the host but never passed into the container |
| A number typed value fails to parse | The variable arrived as a string that could not convert to the expected type |
| A value differs from what was expected | A separate session or process set a different value for the same variable name |

Checking every place a deployment pipeline sets that same variable name usually reveals which one is the one taking effect.

> **Debugging Tip**
> 
> A value that works locally but breaks inside a container almost always means the variable was set on the host machine but never passed into the container itself at all.

---

## 12. Testing Performance & Security

### 12.1 Testing

A test runner can export its own temporary variables before running a test suite keeping every test isolated from whatever a real environment happens to have set.

This isolation matters most for a value like a credential since a test suite should never risk accidentally reaching a real external service.

### 12.2 Performance

Reading an environment variable is effectively instant since the operating system already holds it in memory for the process to read at startup.

This holds true no matter how many separate variables a process ends up depending on during startup.

### 12.3 Security

A credential passed through an environment variable can still leak through a process listing or a logged startup command so it deserves the same caution as any other sensitive configuration value.

A team that reviews its logging configuration carefully avoids accidentally printing a sensitive variable during a routine startup log line.

---

## 13. Best Practices

- Use upper snake case consistently to match the format Spring expects to map cleanly
- Avoid printing an environment variable that might hold a credential during startup logging
- Prefer a container orchestrator's secret handling over a plain environment variable for the most sensitive values
- Document every environment variable a deployment expects clearly for the next engineer
- Parse a numeric or boolean environment variable carefully rather than assuming its format

### Key Takeaway

1. An environment variable is set at the operating system level rather than inside any file
2. Relaxed binding maps an upper snake case variable to its matching dot separated property key
3. Every environment variable arrives as a plain string regardless of its intended type
4. A variable only lives inside its own session unless it gets explicitly passed elsewhere

