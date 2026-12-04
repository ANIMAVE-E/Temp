# YAML Configuration

*Spring Boot & Microservices › Spring Configuration*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-2-spring-configuration/spring-boot-microservices-a-to-z-yaml-configuration

*Properties Files covered the flattest possible configuration format and even flagged a heavily nested key as a sign to consider something else. This topic covers exactly that something else in full detail.*

![application.yml showing spring nested datasource nested url through indentation instead of a repeated dot separated key](../images/spring-boot-microservices-a-to-z-yaml-configuration/1787198134637-290737863.png)

---

## 1. What is YAML Configuration?

YAML Configuration is Spring Boot's support for writing application settings in the YAML format which represents nested structure through indentation instead of a repeated dot separated key.

A file named application dot yml sits alongside or instead of application dot properties and Spring Boot loads either one automatically without any extra setup.

A spring block containing a nested datasource block containing a nested url line is a realistic picture of this format used well.

Anyone scanning this file top to bottom immediately understands which settings belong together purely from how far each line is indented.

A url a username and a password sitting together under one shared parent reads far more clearly than three separate dot prefixed lines.

> 💡 **Definition**
> 
> YAML Configuration is Spring Boot's support for writing application settings in the YAML format which represents nested structure through indentation rather than a repeated dot separated key.

---

## 2. Why Do We Need It?

A project with many related settings quickly benefits from a format that shows structure visually instead of repeating the same prefix on every line.

This benefit grows even larger the moment a project starts managing several profile specific sections inside the exact same file.

Grouping every server related setting this way keeps the block easy to extend as new settings get added over time.

### 2.1 What YAML Configuration Makes Possible

- Grouping every setting under one shared parent through indentation alone
- Reading a deeply related group of settings at a single glance
- Writing a list of values directly without needing an indexed key
- Splitting one file into several profile specific sections

### 2.2 What Would Be Lost Without It

Without YAML a heavily nested configuration would need the same long prefix typed out on every single related line making the file harder to scan.

| Without YAML Configuration | With YAML Configuration |
|---|---|
| Every nested key repeats its full dot separated prefix | Indentation alone shows the nested structure |
| A list of values needs an indexed key on separate lines | A list of values is written directly with a dash |
| Splitting settings by profile needs several separate files | One file can hold several profile specific sections |

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: Nested Folders On A Desktop**
> 
> A well organized desktop never keeps every file loose at the top level. A Config folder holds a Database subfolder which holds a url file and a username file while a separate Server subfolder holds its own port file. Nobody needs to name every file Database Url or Database Username since simply opening the Database folder already shows exactly which group it belongs to. YAML Configuration brings this exact same folder like structure into a configuration file. Indentation plays the role folders play letting a url line sit visually inside a datasource block the same way a url file sits visually inside a Database folder.

![A Config folder containing a Database subfolder with url and username files and a separate Server subfolder with a port file mirroring nested indentation in a YAML file](../images/spring-boot-microservices-a-to-z-yaml-configuration/1787198135021-886898400.png)

---

## 4. Core Concepts

A handful of strict rules define exactly how a YAML file must be written.

### 4.1 Indentation Defines Nesting

A line indented further than the line above it becomes a child of that line with the amount of indentation determining exactly how deep the nesting goes.

### 4.2 A Colon Separates Key From Value

Every key still pairs with its value through a colon just like a properties file pairs a key with its value through an equals sign.

### 4.3 A Dash Represents A List Item

A line beginning with a dash under a parent key becomes one entry in a list belonging to that parent.

### 4.4 Only Spaces Are Allowed Never Tabs

A single tab character anywhere in a YAML file breaks parsing completely since the format only recognizes spaces for indentation.

### 4.5 Consistent Indentation Width Matters

Sticking to the same number of spaces at every level throughout a file keeps the structure predictable and easy to extend later.

A reviewer scanning the file top to bottom can see exactly what changes between the default section and the production section.

![Indentation defining nesting a colon separating key from value a dash representing a list item and only spaces being allowed as the core rules of YAML](../images/spring-boot-microservices-a-to-z-yaml-configuration/1787198135114-438031655.png)

---

## 5. How It Works

A short sequence explains exactly what happens the moment Spring Boot starts up with a YAML file present.

1. The application starts up
2. The YAML file is parsed respecting every level of indentation
3. The nested structure is flattened internally into dot separated keys
4. Those flattened keys join the exact same property source stack a properties file would join

![The application starting up the YAML file being parsed the nested structure being flattened internally and the flattened keys joining the property source stack](../images/spring-boot-microservices-a-to-z-yaml-configuration/1787198135197-83703104.png)

---

## 6. Architecture & Components

A small application dot yml file shows the format in its simplest realistic form.

**yaml**

```yaml
server: port: 8081
spring: datasource: url: jdbc:postgresql://localhost:5432/orders
```

This single file represents exactly the same two settings a properties file would represent using two long dot separated lines.

**yaml**

```yaml
logging: level: root: INFO com.orders: DEBUG
```

Grouping every logging setting under one shared parent this way keeps a growing list of package specific levels easy to scan.

---

## 7. Setup & Configuration

A value written this way still reads through the exact same Value annotation many topics earlier in this course.

**java**

```java
@Value("${spring.datasource.url}")
private String datasourceUrl;
```

Value has no awareness of whether this key came from a YAML file or a properties file since both formats resolve down to the exact same flattened key.

This consistency is exactly why a team can migrate from properties to YAML without touching a single line of application code.

---

## 8. Basic Implementation

A list of values written with a dash under a parent key shows the format handling something a properties file could only manage through an indexed key.

**yaml**

```yaml
app: supported-locales: - en - hi - fr
```

Reading this list through Environment returns exactly the three values written here without needing any indexed key naming convention at all.

This same dash syntax scales cleanly to a much longer list without the file growing any harder to read.

---

## 9. Advanced Concepts

Two points cover a common mistake and a truly useful feature unique to this format.

### 9.1 A Tab Character Breaks Parsing Immediately

Copying indentation from a source that used tabs is one of the most common ways a YAML file ends up failing to parse at all.

![A tab character causing parsing to fail immediately compared to a triple dash separator splitting one file into multiple profile documents](../images/spring-boot-microservices-a-to-z-yaml-configuration/1787198135288-92743331.png)

### 9.2 A Triple Dash Separates Profile Documents

A single YAML file can hold several sections separated by a triple dash line with each section scoped to a specific profile.

This feature lets a small project keep its default settings and its production overrides inside one file rather than managing several separate files.

A list of allowed origins for cross origin requests written with the dash syntax is another common real world use of this format.

---

## 10. Practical / Real-World Usage

Real projects reach for YAML once their configuration grows deep enough that a properties file starts feeling repetitive.

- A datasource block grouping url username and password together
- A server block grouping port and other server level settings together
- A logging block scoping several package specific levels under one parent
- A single file holding a default section plus a separate production section

![A real application.yml file with a nested spring datasource url a nested server port and a nested logging level scoped to a specific package](../images/spring-boot-microservices-a-to-z-yaml-configuration/1787198135379-390286252.png)

---

## 11. Error Handling & Troubleshooting

YAML related problems usually trace back to indentation rather than anything wrong with the values themselves.

| Symptom | What It Usually Means |
|---|---|
| The file fails to parse at startup | A tab character or inconsistent indentation exists somewhere in the file |
| A key never resolves to any value | That line sits at the wrong indentation level relative to its intended parent |
| A list shows up as a single string instead of separate values | A dash was left off one or more list entries |
| The wrong profile section gets applied | The triple dash separators do not line up with the intended profile boundaries |

Counting each triple dash line carefully against the intended profile boundaries usually clears up this kind of confusion quickly.

> **Debugging Tip**
> 
> A YAML file that fails to parse almost always has a tab character or an indentation level that does not line up cleanly with its intended parent.

---

## 12. Testing Performance & Security

### 12.1 Testing

A dedicated test YAML file works exactly like a dedicated test properties file letting a test suite override just the values it needs.

Nothing about the testing setup in the earlier Properties Files topic changes here beyond the file extension itself.

### 12.2 Performance

Parsing a YAML file costs only slightly more than parsing a flat properties file and that small cost only ever happens once during startup.

Even a large project with many nested sections rarely notices this small difference in practice.

### 12.3 Security

A credential written inside a YAML file deserves the exact same care for a plain properties file since nesting a value does not make it any less visible in plain text.

A nested structure can sometimes give a false sense of extra protection which makes this reminder especially worth repeating.

---

## 13. Best Practices

- Configure an editor to insert spaces rather than a tab character automatically
- Reach for YAML once nesting truly improves a file's readability
- Keep indentation consistent throughout the entire file rather than mixing styles
- Use the dash syntax for a list rather than falling back to an indexed key
- Keep a credential out of a YAML file the same way it stays out of source code

### Key Takeaway

1. YAML Configuration represents nested structure through indentation instead of a repeated key
2. A colon still separates a key from its value just like a properties file
3. A dash represents a list item directly without needing an indexed key
4. A tab character anywhere in the file breaks parsing completely

