# Test Coverage

*Spring Boot & Microservices › Testing Spring Boot Applications*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-14-testing-spring-boot-applications/spring-boot-microservices-a-to-z-test-coverage

*Test coverage measures how much source code executes during a test suite but it only shows execution never genuine test quality.*

![A test suite running through JaCoCo which measures execution and produces a coverage report](../images/spring-boot-microservices-a-to-z-test-coverage/1788094340201-746254540.png)

---

## 1. What is Test Coverage?

Test coverage is a metric describing what percentage of source code ran during a test suite's execution.

JaCoCo is the standard Java tool for measuring this by instrumenting code and tracking exactly which lines and branches executed.

A high coverage percentage only proves code ran during testing. It says absolutely nothing about whether the assertions in that test were meaningful.

Understanding this limitation is essential before treating coverage as any kind of genuine quality guarantee.

> 💡 **Definition**
> 
> Test coverage measures the percentage of source code executed during a test suite using a tool like JaCoCo but it never measures whether the resulting assertions were meaningful.

---

## 2. Why Test Coverage Matters

Coverage is a useful signal for finding code that has no tests exercising it at all.

It becomes dangerous the moment a team starts treating a high percentage as proof of good testing rather than what it measures.

### What Test Coverage Provides

- A concrete way to find code with no test exercising it at all
- A useful floor level signal for a codebase's overall testing discipline
- Visibility into which branches of conditional logic remain untested
- A metric that can be tracked and gated automatically in CI

---

## 3. Analogy: An Inspector's Checklist Showing Which Rooms Were Walked Through

Think of test coverage like a building inspector's checklist showing which rooms were walked through without revealing whether anything in each room was checked carefully.

> 💡 **Analogy**
> 
> A checklist confirming an inspector walked through every room says nothing about whether they inspected the wiring in each one carefully or just glanced around. Test coverage measures that exact same kind of surface level presence. It confirms code ran during testing without confirming the test verified anything meaningful.

![A building inspector's checklist showing which rooms were walked through without revealing whether anything was checked carefully](../images/spring-boot-microservices-a-to-z-test-coverage/1788094340737-974307813.png)

---

## 4. Core Concepts

Two distinct coverage types measure slightly different things.

### 4.1 Line Coverage

This measures the percentage of individual source lines that executed at least once during the test suite.

### 4.2 Branch Coverage

This measures whether every possible branch of a conditional such as both sides of an if statement was exercised rather than just one.

### 4.3 Coverage As A Floor Not A Goal

Coverage should be treated as a minimum floor catching completely untested code rather than a target number a team chases for its own sake.

![Two coverage types including line coverage and branch coverage](../images/spring-boot-microservices-a-to-z-test-coverage/1788094341270-298997407.png)

---

## 5. How It Works

JaCoCo instruments code during the test run to track exactly what executed.

1. The test suite runs as part of a normal build
2. JaCoCo instruments the code being tested to observe execution
3. Every executed line and branch is tracked during that run
4. A coverage report is generated summarizing the results
5. A configured threshold optionally gates whether the build passes or fails

![A test suite running through JaCoCo instrumentation generating a coverage report checked against a configured threshold](../images/spring-boot-microservices-a-to-z-test-coverage/1788094341837-439727875.png)

---

## 6. Architecture & Components

A few pieces work together to produce and enforce coverage measurements.

- JaCoCo as the standard Java code coverage instrumentation tool
- A Maven or Gradle plugin integrating JaCoCo into the build
- A generated HTML or XML report showing exactly which lines are covered
- An optional CI gate failing the build below a configured threshold

| Coverage Type | What It Measures |
|---|---|
| Line coverage | Percentage of individual source lines executed |
| Branch coverage | Percentage of conditional branches exercised in both directions |

---

## 7. Setup & Configuration

The JaCoCo Maven plugin integrates coverage measurement directly into a normal build.

**xml**

```xml
<plugin> <groupId>org.jacoco</groupId> <artifactId>jacoco-maven-plugin</artifactId> <version>0.8.12</version> <executions> <execution> <goals> <goal>prepare-agent</goal> </goals> </execution> <execution> <id>report</id> <phase>test</phase> <goals> <goal>report</goal> </goals> </execution> </executions>
</plugin>
```

This configuration generates a coverage report automatically every time the test phase runs.

---

## 8. Basic Implementation

A coverage threshold can be enforced directly as part of the build itself.

**xml**

```xml
<execution> <id>check</id> <goals> <goal>check</goal> </goals> <configuration> <rules> <rule> <limits> <limit> <minimum>0.80</minimum> </limit> </limits> </rule> </rules> </configuration>
</execution>
```

This rule fails the build automatically if overall coverage drops below eighty percent.

---

## 9. Advanced Concepts

Coverage gates and mutation testing both extend how a team uses coverage responsibly.

### 9.1 Coverage Gates In CI

A CI pipeline can automatically block a merge when coverage drops below a configured threshold preventing untested code from silently accumulating.

### 9.2 Mutation Testing As A Stronger Signal

Mutation testing deliberately introduces small bugs into the code and checks whether the test suite catches them offering a far stronger signal of genuine test quality than coverage alone ever can.

![A high coverage percentage masking weak assertions and false confidence with mutation testing offering a stronger signal instead](../images/spring-boot-microservices-a-to-z-test-coverage/1788094342416-936284402.png)

---

## 10. Practical / Real-World Usage

A coverage gate in CI shows this metric enforced as a genuine quality floor.

- The CI pipeline runs the full test suite as part of every build
- JaCoCo measures overall coverage against a configured eighty percent gate
- A pull request that drops coverage below that threshold is automatically blocked
- This prevents untested code from silently accumulating over time

![A CI pipeline enforcing a coverage gate that blocks a build when coverage drops below the configured threshold](../images/spring-boot-microservices-a-to-z-test-coverage/1788094342987-88212793.png)

---

## 11. Error Handling & Troubleshooting

Most test coverage problems come from chasing the number itself rather than genuine test quality.

| Problem | Likely Cause | Fix |
|---|---|---|
| A team writes tests with no real assertions just to raise coverage | Coverage was treated as a target number rather than a floor level signal | Refocus on meaningful assertions and consider mutation testing as a check |
| Coverage reports show unexpectedly low numbers | Generated code or configuration classes are being counted unfairly | Exclude generated or trivial code from coverage measurement explicitly |
| A CI coverage gate blocks a legitimate small change | The threshold was set too aggressively for the actual codebase maturity | Reassess whether the configured threshold fits the project |
| High coverage numbers still miss real bugs in production | Coverage measured execution not the quality of the actual assertions | Introduce mutation testing to validate assertion quality more rigorously |

> **Note**
> 
> A high coverage percentage never guarantees good tests. It only confirms code executed. Never let this number substitute for reviewing test quality.

---

## 12. Testing Performance & Security

### Testing

Use coverage to find untested code and pair it with careful review of assertion quality rather than treating the number alone as sufficient.

### Performance

Code instrumentation adds a modest overhead during a coverage measured test run which is generally acceptable for CI but worth disabling for everyday local development.

### Security

A security sensitive code path with high coverage but weak assertions can still hide a genuine vulnerability. Review security critical logic manually regardless of its reported coverage number.

---

## 13. Best Practices

- Treat coverage as a floor catching untested code rather than a target to chase
- Review assertion quality manually rather than trusting the coverage number alone
- Set coverage gates at a level that fits the project's maturity
- Consider mutation testing for a stronger signal on critical code paths
- Never write assertion free tests purely to inflate a coverage percentage

### Key Takeaway

1. Test coverage measures how much code executed during testing using JaCoCo
2. Line and branch coverage measure slightly different aspects of execution
3. A high coverage number never guarantees meaningful assertions
4. Mutation testing offers a stronger signal of real test quality than coverage alone

