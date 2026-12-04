# Configuration Precedence

*Spring Boot & Microservices › Spring Boot Configuration*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-4-spring-boot-configuration/spring-boot-microservices-a-to-z-configuration-precedence-m4

*Application properties environment variables custom properties and secrets have all been covered as separate property sources across this module. This topic finally puts every one of them on a single ranked list and answers the question that comes up the moment two sources disagree.*

![Command line arguments environment variables and a properties file all feeding into one property where the highest ranked source wins](../images/spring-boot-microservices-a-to-z-configuration-precedence-m4/1787206665538-164904961.png)

---

## 1. What is Configuration Precedence?

Configuration precedence is the fixed ranked order Spring Boot uses to decide which property source wins whenever more than one source defines the exact same key.

This order never changes between projects or runs. The same key defined in two places always resolves to the higher ranked source's value with no randomness or ambiguity involved.

> 💡 **Definition**
> 
> Configuration precedence is the fixed ranked order in which Spring Boot checks its property sources so that whenever the same key is defined in more than one place the value from the highest ranked source always wins.

---

## 2. Why Do We Need This?

A real project quickly accumulates several active property sources at once. Base files profile specific files environment variables and command line arguments can all define the exact same key without anyone intending a conflict.

### 2.1 What Predictable Precedence Provides

- A guarantee that the same setup always resolves to the same final value
- A safe way to override one value at deploy time without editing any file
- A clear place to look first when a value seems wrong
- Confidence that a local override cannot accidentally leak into a shared committed file

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: A Stack Of Sticky Notes**
> 
> Several sticky notes stacked on top of each other might carry different instructions but only the note sitting on top is ever visible or followed. The notes underneath still exist. They simply never get read as long as something sits above them. Configuration precedence works the same way. Every property source still technically defines its own value. Only the highest ranked one ever gets used as long as it defines that same key.

![A stack of sticky notes where only the top note is visible mirroring how only the highest ranked property source is used](../images/spring-boot-microservices-a-to-z-configuration-precedence-m4/1787206665948-671061507.png)

---

## 4. Core Concepts

The full official ranking runs to well over a dozen levels but the ones that matter for nearly every real project boil down to a short practical list.

| Rank | Source |
|---|---|
| 1 Highest | Command line arguments |
| 2 | Java system properties |
| 3 | OS environment variables |
| 4 | Profile specific application properties or YAML |
| 5 | Base application properties or YAML |
| 6 | Values from PropertySource on Configuration classes |
| 7 Lowest | Default properties set programmatically |

A handful of specialised sources such as devtools settings and test property sources rank even higher than command line arguments but only apply in their own specific contexts rather than everyday production configuration.

![Command line arguments ranking above environment variables above profile properties above base properties above defaults](../images/spring-boot-microservices-a-to-z-configuration-precedence-m4/1787206666004-464132662.png)

---

## 5. How It Works

1. A lookup for a property key is requested from the Environment
2. Every registered property source is checked starting from the highest ranked one
3. The first source that defines the key wins immediately
4. Every lower ranked source defining the same key is simply never consulted at all

![A property lookup checking sources in rank order where the first match wins and lower sources are ignored](../images/spring-boot-microservices-a-to-z-configuration-precedence-m4/1787206666062-948858879.png)

---

## 6. Architecture & Components

MutablePropertySources is the ordered list backing the Environment that stores every registered PropertySource in exactly the rank order described above.

A property source can be added programmatically at any position in this list which is exactly how a custom source can be inserted with a specific precedence relative to the built in ones.

![MutablePropertySources as an ordered list the Environment queries in order](../images/spring-boot-microservices-a-to-z-configuration-precedence-m4/1787206666120-762887392.png)

---

## 7. Setup & Configuration

**bash**

```bash
# application.properties
server.port=8080 # Overrides the file above without touching it
java -jar app.jar --server.port=9090
```

---

## 8. Basic Implementation

**java**

```java
@RestController
public class PortProbe { @Value("${server.port}") private String port; @GetMapping("/port") public String getPort() { return port; }
}
```

Hitting this endpoint after starting with the override from the previous section returns 9090 confirming the command line argument won over the properties file exactly as the ranking predicts.

---

## 9. Advanced Concepts

### 9.1 Profile Specific Files Rank Above Base Files

A profile specific file always outranks the base file regardless of which one happens to load second which is exactly what lets a profile file override a base value cleanly.

### 9.2 DevTools Global Settings

A DevTools specific properties file stored outside any project ranks above nearly everything else but only ever activates during local development making it invisible in any real deployed environment.

---

## 10. Practical / Real-World Usage

![An unexpected port value traced through every configuration layer until a stray environment variable is found overriding it](../images/spring-boot-microservices-a-to-z-configuration-precedence-m4/1787206666175-775847431.png)

- A CI pipeline overriding one property with a command line argument for a single deployment
- A container platform setting an environment variable that overrides a value baked into the jar
- A profile specific file overriding just the handful of values that differ per environment
- A quick command line override for local debugging without touching any committed file

---

## 11. Error Handling & Troubleshooting

| Symptom | Likely Cause |
|---|---|
| Editing a properties file has no visible effect | A higher ranked source such as an environment variable already defines that same key |
| Value differs between local and CI runs | A CI specific environment variable or command line argument is overriding the file |
| Change only shows up after a full restart | A property was cached in a lower ranked source that a higher ranked one continues to override |
| Two teammates see different values locally | One of them has a stray environment variable set on their own machine |

> **Debugging Tip**
> 
> When a property value looks wrong check the ranked list from the top down rather than the bottom up. The highest ranked source defining that key is always the actual answer regardless of how many lower sources also define it.

---

## 12. Testing Performance & Security

### 12.1 Testing

TestPropertySource ranks above nearly every other source which gives a test a reliable way to force a specific value regardless of whatever else might be active in the surrounding environment.

### 12.2 Performance

Checking a short ordered list of sources during startup costs nothing measurable since resolved values are cached in the Environment rather than re-checked on every single property access.

### 12.3 Security

Understanding precedence matters for secrets specifically since a higher ranked source like a mounted secret file needs to reliably win over any lower ranked placeholder value left behind in a committed file.

---

## 13. Best Practices

- Keep the number of active override layers small so tracing a value stays quick
- Reach for command line arguments or environment variables for anything that changes per deployment
- Document any non obvious override for a teammate who might otherwise assume the properties file is the final answer
- Remember profile specific files always outrank the base file regardless of load order

### Key Takeaway

1. Configuration precedence is a fixed ranked order that never varies between runs
2. Command line arguments and environment variables outrank both properties files and YAML files
3. Profile specific files always outrank the base file for the same key
4. MutablePropertySources is the ordered list backing this whole ranking

