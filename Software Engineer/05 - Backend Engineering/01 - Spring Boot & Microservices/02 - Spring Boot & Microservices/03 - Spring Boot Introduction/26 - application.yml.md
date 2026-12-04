# application.yml

*Spring Boot & Microservices › Spring Boot Introduction*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-3-spring-boot-introduction/spring-boot-microservices-a-to-z-application-yml

*The previous topic covered application.properties as a flat line by line configuration file. This topic covers application.yml the nested alternative that groups related settings under indented sections instead of repeating a shared prefix on every line.*

![src/main/resources/application.yml being recognised by Spring Boot as an alternative to application.properties with its nested indentation parsed into the same flat keys that join the exact same Environment as before](../images/spring-boot-microservices-a-to-z-application-yml/1787202685700-76936944.png)

---

## 1. What is application.yml?

application.yml is the nested alternative to application.properties letting a developer group related settings under indented sections rather than repeating a shared dot prefix on every line.

YAML itself is a general purpose data format used well beyond Spring Boot which is why many developers already recognise its syntax from other tools.

Many container orchestration and continuous integration tools also rely on this same YAML syntax making the learning transferable well beyond Spring Boot.

Spring Boot recognises this file at the exact same resources root for application.properties and parses it into the exact same underlying property keys.

This shared destination means a developer working with either file ends up reading and writing to the exact same underlying Environment object.

This shared endpoint is exactly what makes the choice between the two formats a matter of style rather than one of underlying capability.

> 💡 **Definition**
> 
> application.yml is the nested alternative to application.properties letting a developer group related settings under indented sections rather than repeating a shared dot prefix on every line.

---

## 2. Why Use YAML Instead of Properties?

A configuration file with many related settings under one prefix can get repetitive fast when every single line has to restate that same prefix.

A section with a dozen related keys under one long prefix quickly becomes tedious to scan when every line repeats that same prefix.

Grouping those same twelve keys under one indented section instead removes that repetition entirely while keeping every key just as readable.

### 2.1 What YAML Nesting Provides

- Related settings visually grouped together under one shared indented section
- No need to repeat a long shared prefix on every single line
- A configuration shape that mirrors how a developer already thinks about related settings
- Native support for lists without needing the bracket index syntax covered earlier

### 2.2 What Trade Off Comes With It

Nesting through indentation trades the properties file's simplicity for a stricter syntax where whitespace itself carries real structural meaning.

This trade off matters most for a team new to YAML since a small indentation mistake can be harder to spot than a typo in a flat key name.

A short period of familiarisation usually resolves this difficulty as a team gains more everyday experience reading and writing YAML files.

| application.properties | application.yml |
|---|---|
| Every related key repeats its shared prefix | Related keys share one indented section header |
| Whitespace carries no structural meaning | Indentation itself defines the nested structure |
| Lists need bracket index syntax | Lists use a simple leading hyphen per item |

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: A Recipe Card With Indented Steps Versus A Flat Grocery List**
> 
> A recipe card groups its steps under indented sections like ingredients and method letting a cook see the whole structure of the dish at a glance. A flat grocery list instead lists everything on one level with no grouping at all leaving structure entirely up to whoever reads it. application.yml plays the recipe card role among configuration files grouping related settings under clearly indented sections. application.properties from the previous topic plays the flat grocery list role listing every setting on its own line with no nesting at all.

![A recipe card grouping steps under indented sections like ingredients and method compared to a flat grocery list listing everything on one level with no grouping at all mirroring application.yml against application.properties](../images/spring-boot-microservices-a-to-z-application-yml/1787202686033-303673341.png)

---

## 4. Core Concepts

A handful of syntax rules explain exactly how this nested format turns into the same flat property keys covered in earlier topics.

### 4.1 Indentation Represents Nesting

Indentation itself represents nesting in this format replacing the dot notation prefix for application.properties.

Two spaces per indentation level is the most common convention teams settle on though YAML itself only requires consistency rather than any specific count.

### 4.2 A Colon and Space Separates Key From Value

Every key value pair uses a colon followed by a space rather than the equals sign for the flat properties format.

Forgetting the space after the colon is a common early mistake that can cause a line to parse incorrectly.

### 4.3 A Leading Hyphen Marks a List Item

A leading hyphen on its own indented line marks one item inside a list letting several list items sit together without any bracket index syntax.

Adding a third item to a list like this only requires one more hyphenated line at the same indentation level as the others.

![Indentation representing nesting instead of dot notation a colon and space separating every key from its value a leading hyphen marking each item in a list and the same nested structure still flattening into dot path keys underneath](../images/spring-boot-microservices-a-to-z-application-yml/1787202686118-842033927.png)

---

## 5. How It Works

A short sequence explains exactly how Spring Boot turns this nested file into the same flat keys for application.properties.

1. Application startup begins and Spring Boot finds application.yml at the resources root
2. A YAML parser reads the indentation into a nested tree
3. That tree is flattened into ordinary dot path keys
4. Every flattened key is registered as part of the Environment

![Application startup beginning Spring Boot finding application.yml at the resources root a YAML parser reading the indentation into a nested tree that tree being flattened into ordinary dot path keys and every flattened key being registered as part of the Environment](../images/spring-boot-microservices-a-to-z-application-yml/1787202686197-532196530.png)

---

## 6. Architecture & Components

A small realistic example shows the same server settings from an earlier topic rewritten in this nested indented style.

**yaml**

```yaml
server: port: 8081 address: 0.0.0.0 spring: application: name: order-service
```

Each indented line here flattens into the exact same dot path keys such as server.port that the properties file version already produced.

This equivalence means a developer can read documentation written for either format and translate it mentally into the other without much effort.

---

## 7. Setup & Configuration

A list of values in this nested format uses a leading hyphen per item rather than the bracket index syntax for application.properties.

**yaml**

```yaml
app: allowed-origins: - https://example.com - https://admin.example.com
```

Spring Boot flattens these two hyphenated lines into the exact same app.allowed-origins list property covered in the previous topic.

Code reading this list through @Value or @ConfigurationProperties never needs to know whether the original file used hyphens or bracket indexes.

---

## 8. Basic Implementation

Reading one of these nested values back into code still works through the exact same @Value annotation for application.properties.

**java**

```java
@Value("${spring.application.name}")
private String applicationName;
```

This same flattened dot path key resolves identically regardless of whether the underlying file happened to be written as properties or as YAML.

This identical resolution is exactly why a team can migrate from one format to the other without touching a single line of application code.

---

## 9. Advanced Concepts

Two details deserve extra care once a project starts relying on this nested indentation heavily.

### 9.1 A Stray Tab Character Breaks Structure

A tab character mixed into an indented line can silently break the whole nested structure sitting underneath it since YAML expects consistent spaces.

Most modern code editors can be configured to convert every tab keystroke into spaces automatically which prevents this problem before it starts.

![A tab character mixed into an indented line silently breaking the whole nested structure below it compared to both application.properties and application.yml being present at once deserving care since both are read and merged together](../images/spring-boot-microservices-a-to-z-application-yml/1787202686326-818539924.png)

### 9.2 Both Files Can Coexist

Having both application.properties and application.yml present at once deserves care since both files are read and merged together into the same Environment.

A team choosing to keep both files active at once should document clearly which categories of setting belong in which file.

---

## 10. Practical / Real-World Usage

Real teams often prefer this nested format once a project's configuration grows large enough that grouping starts paying off in practice.

- A real project's application.yml file grouping server spring and logging settings under their own indented sections
- A team migrating an older flat properties file into this nested format for readability
- A developer scanning one file to understand a whole application's configuration shape at a glance
- A platform team standardising on one format across every service to avoid mixing the two

![A real project's application.yml file grouping server spring and logging settings under their own indented sections letting a new teammate see the whole configuration shape at a glance](../images/spring-boot-microservices-a-to-z-application-yml/1787202686414-270889296.png)

---

## 11. Error Handling & Troubleshooting

Most problems tied to this file trace back to inconsistent indentation or a tab character hiding among ordinary spaces.

Enabling whitespace visibility in a code editor is a quick way to spot a stray tab character before it causes a confusing startup failure.

| Symptom | What It Usually Means |
|---|---|
| A whole section fails to parse at startup | Indentation inside that section is inconsistent between lines |
| A property silently resolves to the wrong nested value | Two keys under different sections happen to flatten to the same dot path |
| The file fails to load with a tab related error | A tab character was used where YAML expects a space |
| A list only shows part of its expected values | One hyphenated line is indented at a different level than the others |

> **Debugging Tip**
> 
> A whole section failing to parse at startup almost always means the indentation inside that section is inconsistent between two or more of its lines.

---

## 12. Testing Performance & Security

### 12.1 Testing

A dedicated test YAML file can override just the handful of nested values a test suite needs without touching the main application.yml file at all.

This same isolation for application.properties applies identically once a project switches to this nested YAML format.

### 12.2 Performance

Parsing this nested file happens once during startup so its indentation based structure adds no measurable overhead once the application is already running.

Even a large nested file with many sections parses quickly enough that no developer needs to worry about this cost during normal development.

### 12.3 Security

A secret value accidentally committed inside this file stays visible in version control history the same way it would inside a plain properties file.

The file format itself makes no difference here since version control tracks every committed change regardless of how the file happens to be structured.

---

## 13. Best Practices

- Use consistent spaces for indentation and never mix in a tab character
- Group related settings under one clearly named indented section
- Pick one format across a whole team rather than mixing properties and YAML freely
- Keep secret values out of this file entirely in favour of environment variables
- Validate a large file's syntax with an editor plugin before committing a change

### Key Takeaway

1. application.yml nests related settings under indented sections instead of a repeated prefix
2. Indentation replaces dot notation while a colon and space replaces the equals sign
3. A leading hyphen represents a list item instead of bracket index syntax
4. Both files flatten into the exact same underlying property keys inside the Environment

