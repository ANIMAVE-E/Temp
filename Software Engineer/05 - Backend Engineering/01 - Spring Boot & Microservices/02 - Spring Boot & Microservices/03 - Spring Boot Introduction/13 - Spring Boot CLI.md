# Spring Boot CLI

*Spring Boot & Microservices › Spring Boot Introduction*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-3-spring-boot-introduction/spring-boot-microservices-a-to-z-spring-boot-cli

*Every earlier topic in this module assumed a real Maven or Gradle project already existed before a single line of Spring Boot code got written. This topic covers a completely different way to get started running a single script directly without any project setup at all.*

![One app.groovy file run through spring run app.groovy producing a working web endpoint with no pom.xml and no build step](../images/spring-boot-microservices-a-to-z-spring-boot-cli/1787201835735-406494159.png)

---

## 1. What is Spring Boot CLI?

Spring Boot CLI is a command line tool that compiles and runs a single Groovy script directly as a working Spring Boot application without needing a Maven or Gradle project at all.

It automatically imports common Spring classes into a Groovy script and resolves whatever dependencies that script needs before running it immediately.

A developer at a hackathon running spring run demo dot groovy to prove a REST endpoint concept in under a minute is a realistic picture of this tool used well.

Nothing about that demo needed a build tool installed beyond the CLI itself and a working internet connection to fetch dependencies.

> 💡 **Definition**
> 
> Spring Boot CLI is a command line tool that compiles and runs a single Groovy script directly as a working Spring Boot application without needing a Maven or Gradle project at all.

---

## 2. Why Do We Need Spring Boot CLI?

Testing a quick idea should not require the same full project setup a real production application eventually needs.

This exact friction is what kept many developers from testing a quick idea before this tool made it trivially fast.

### 2.1 What Spring Boot CLI Makes Possible

- Running a working Spring Boot application from a single file in seconds
- Testing an idea quickly without creating a pom file or a build configuration
- Skipping import statements entirely for common Spring classes inside a script
- Generating a full project skeleton later once an idea is worth building properly

### 2.2 What Would Be Lost Without It

Without this tool even the quickest experiment would need the full ceremony of a real project just to see whether an idea works at all.

| Without Spring Boot CLI | With Spring Boot CLI |
|---|---|
| Even a quick experiment needs a full project setup | A single script runs immediately with one command |
| Every class needs its imports written out explicitly | Common Spring imports get added automatically |
| Testing a small idea takes real setup time | Testing a small idea takes seconds |

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: A Quick Sketch Pad Versus A Fully Framed Canvas**
> 
> An artist testing a rough idea reaches for a small sketch pad rather than stretching a full canvas and mixing paints first. The sketch pad lets that idea get tested in seconds while a serious painting still eventually needs the full canvas setup once the idea is worth committing to properly. Spring Boot CLI plays this exact same sketch pad role for a developer. A single Groovy script lets an idea get tested and run in seconds while a real production application still eventually needs the full Maven or Gradle project setup once that idea is worth building for real.

![A quick sketch pad testing an idea in seconds compared to a fully framed canvas used to build a serious painting later mirroring Spring Boot CLI against a full Maven or Gradle project](../images/spring-boot-microservices-a-to-z-spring-boot-cli/1787201836053-938418426.png)

---

## 4. Core Concepts

A handful of rules explain exactly how this tool behaves once installed.

### 4.1 Installed Through SDKMAN Or Homebrew

The CLI installs through a package manager such as SDKMAN or Homebrew rather than being bundled inside a typical project's own dependencies.

### 4.2 spring run Compiles And Runs On The Fly

The spring run command compiles a Groovy script and starts it as a running application in one single step without any separate build phase.

### 4.3 Common Spring Imports Are Added Automatically

A Groovy script run this way never needs an explicit import for common classes such as RestController since the CLI adds those automatically.

### 4.4 spring init Generates A Project Skeleton

Beyond running scripts the CLI also offers spring init which generates a full Maven or Gradle project skeleton the exact same way Spring Initializr would.

### 4.5 Grab Fetches A Dependency Without Running Anything

The grab command lets a developer fetch a specific dependency jar directly without running any script at all useful for quickly inspecting a library.

![Installed through SDKMAN or Homebrew spring run compiling and running on the fly common Spring imports being added automatically and spring init generating a project skeleton as the core rules](../images/spring-boot-microservices-a-to-z-spring-boot-cli/1787201836106-905721366.png)

---

## 5. How It Works

A short sequence explains exactly what happens the moment a developer runs a script through this tool.

1. A developer writes one Groovy file containing a small Spring Boot application
2. They run spring run followed by that file's name
3. The CLI resolves whatever dependencies the script needs and grabs the matching jars
4. It compiles the script and starts the embedded server immediately

![A developer writing one Groovy file running spring run the CLI resolving dependencies and grabbing needed jars and it compiling the script and starting the embedded server](../images/spring-boot-microservices-a-to-z-spring-boot-cli/1787201836164-166710644.png)

---

## 6. Architecture & Components

A minimal Groovy script shows exactly how little code this tool needs to produce a working endpoint.

**groovy**

```groovy
@RestController
class DemoApp { @GetMapping("/hello") String hello() { "Hello from Spring Boot CLI" }
}
```

Nothing here imports RestController or GetMapping explicitly since the CLI already recognizes and adds those common Spring classes automatically.

**groovy**

```groovy
@Grab('mysql:mysql-connector-java:8.0.33')
```

Adding a Grab annotation like this one lets a script pull in a dependency the CLI would not have inferred automatically on its own.

This exact use case is where the CLI shines brightest compared to any other way of starting a Spring Boot application.

---

## 7. Setup & Configuration

Running the script above needs only one command once the CLI itself is installed.

**bash**

```bash
spring run demo.groovy
```

This single command compiles the script resolves its dependencies and starts a fully working embedded server all in one step.

Editing the script and running the exact same command again is usually all it takes to see a change reflected immediately.

This command line approach appeals especially to a developer who prefers staying inside a terminal rather than opening a browser.

---

## 8. Basic Implementation

Generating a full project skeleton instead of a quick script shows the CLI's other common use directly.

**bash**

```bash
spring init --dependencies=web orders-service
```

This command produces the exact same kind of project structure Spring Initializr would generate through its own web interface.

This exact overlap is why the next topic in this module covering Spring Initializr feels so familiar once this command is already understood.

An instructor demonstrating one specific annotation's behaviour often reaches for exactly this tool to keep a lesson focused and fast.

---

## 9. Advanced Concepts

Two details are worth understanding clearly before relying on this tool beyond quick experiments.

### 9.1 Real Use Today Is Fast Prototyping Not Production

Most real teams still build and deploy through a full Maven or Gradle project using the Spring Boot build plugin rather than running scripts directly in production.

![Real use today being fast prototyping rather than production with real teams still using a full Maven or Gradle project compared to the auto import magic making a script less portable without adding imports back](../images/spring-boot-microservices-a-to-z-spring-boot-cli/1787201836222-18890832.png)

### 9.2 Auto Import Magic Reduces Portability

Copying a script written this way into a normal project requires adding back every import the CLI was quietly supplying automatically.

Skipping this step is a common source of confusion the first time a developer tries to move a quick script into a real shared codebase.

This quick trial run often saves a developer from committing to an approach that turns out not to fit the real project's needs.

---

## 10. Practical / Real-World Usage

Real developers reach for this tool for a handful of focused quick experimentation needs.

- Testing a REST endpoint idea in seconds during a hackathon or a demo
- Trying out a new Spring Boot feature quickly before adding it to a real project
- Generating a fresh project skeleton through spring init from the command line
- Teaching a Spring Boot concept quickly without the overhead of a full project

![A developer at a hackathon running spring run demo.groovy with a one file REST endpoint proving a concept in under a minute](../images/spring-boot-microservices-a-to-z-spring-boot-cli/1787201836281-639445490.png)

---

## 11. Error Handling & Troubleshooting

Problems with this tool usually trace back to installation or a missing dependency the script needed.

| Symptom | What It Usually Means |
|---|---|
| The spring command is not recognized at all | The CLI was never installed or is not on the system path |
| A script fails with an unresolved class error | The CLI could not automatically infer which dependency that class needs |
| A script copied into a real project fails to compile | Its automatically added imports were never written out explicitly |
| spring run behaves differently across two machines | Each machine has a different CLI version installed |

Comparing the exact CLI version installed on each machine usually explains this kind of inconsistent behaviour quickly.

> **Debugging Tip**
> 
> A script that fails with an unresolved class error almost always means the CLI could not automatically infer which dependency that specific class needs.

---

## 12. Testing Performance & Security

### 12.1 Testing

A quick script is rarely the place for real automated testing since its whole purpose is fast throwaway experimentation rather than a maintained codebase.

Once an idea proves worth keeping moving it into a real project with proper tests is the natural next step.

### 12.2 Performance

The very first run of a script through this tool costs a little longer while dependencies get resolved though later runs benefit from an already cached resolution.

This caching behaviour makes repeated experimentation with the same script noticeably faster after that first run completes.

### 12.3 Security

A quick script pulling in dependencies on the fly should never be the path used for anything touching real credentials or production data.

Keeping this boundary clear avoids a quick experiment accidentally becoming a permanent and unreviewed piece of production infrastructure.

---

## 13. Best Practices

- Reach for this tool for quick experimentation rather than anything meant to reach production
- Convert a promising script into a real project through spring init once an idea proves useful
- Add back every automatically supplied import explicitly when moving code into a real project
- Keep the CLI itself updated to avoid subtle version differences across machines
- Avoid using a quick script anywhere near real credentials or production systems

### Key Takeaway

1. Spring Boot CLI runs a single Groovy script directly as a working application
2. It automatically imports common Spring classes removing the need for explicit imports
3. spring init generates a full project skeleton the same way Spring Initializr would
4. Its real value today is fast prototyping rather than production deployment

