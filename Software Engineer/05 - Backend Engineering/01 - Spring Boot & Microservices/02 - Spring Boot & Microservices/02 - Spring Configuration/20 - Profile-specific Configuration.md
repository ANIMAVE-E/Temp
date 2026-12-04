# Profile-specific Configuration

*Spring Boot & Microservices › Spring Configuration*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-2-spring-configuration/spring-boot-microservices-a-to-z-profile-specific-configuration

*Profile and Multiple Profiles both covered the annotation side of choosing which bean registers. This topic covers the file side of the same idea letting a plain properties or YAML file automatically apply only for a matching profile without any annotation at all.*

![application.yml as the base file and application-prod.yml as the profile file both loading together when prod is active with profile specific values overriding matching base values](../images/spring-boot-microservices-a-to-z-profile-specific-configuration/1787198860312-934242728.png)

---

## 1. What is Profile-specific Configuration?

Profile-specific Configuration is Spring Boot's automatic discovery of a file named application dash followed by a profile name loading that file's values on top of the base application file whenever that profile is active.

A file named application dash prod dot yml never needs an explicit PropertySource annotation since Spring Boot already knows to look for it the moment the prod profile becomes active.

An application dash prod dot yml file overriding just the datasource url and the logging level while every other setting quietly inherits from the base file is a realistic picture of this feature used well.

Nothing about the base file needs to change here since the profile specific file simply layers on top of it without requiring any edit at all.

> 💡 **Definition**
> 
> Profile-specific Configuration is Spring Boot's automatic discovery of a file named application dash followed by a profile name loading its values on top of the base file whenever that profile is active.

---

## 2. Why Do We Need It?

A team maintaining one base configuration file benefits from a clean way to override just a handful of values per environment without duplicating the entire file.

This benefit grows clearer the more environments a project ends up supporting since duplicating a large file for each one quickly becomes unmanageable.

This exact override pair of a datasource url and a logging level is one of the most common reasons a team reaches for a profile specific file in the first place.

### 2.1 What Profile-specific Configuration Makes Possible

- Overriding only the handful of values that truly differ for one environment
- Keeping a base file as the single source of truth for shared settings
- Avoiding any annotation entirely since Spring Boot discovers the file automatically
- Reviewing exactly what changes for an environment by reading one small file

### 2.2 What Would Be Lost Without It

Without this automatic discovery a team would need a completely separate full copy of the configuration file for every single environment.

| Without Profile-specific Configuration | With Profile-specific Configuration |
|---|---|
| Every environment needs a full duplicate configuration file | A small file overrides only what differs |
| Discovering the right file needs manual PropertySource wiring | Spring Boot discovers the matching file automatically |
| Reviewing an environment's differences means diffing two large files | Reviewing an environment's differences means reading one small file |

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: A Base Blueprint With A City-Specific Addendum Page**
> 
> An architect draws one base blueprint that applies to a building design everywhere it gets used. For a specific city with its own local building code a separate short addendum page gets attached listing just the handful of details that city requires to be different. A construction crew reads the base blueprint for everything and simply follows the addendum wherever it specifies something different for that city. Profile-specific Configuration works exactly like this addendum page. The base application file plays the role of the blueprint applying everywhere while application dash prod dot yml plays the role of the addendum overriding just the handful of values that truly need to differ for that one environment.

![A base blueprint applying everywhere with a city specific addendum page attached overriding just the details that city requires mirroring a base application file and a profile specific override file](../images/spring-boot-microservices-a-to-z-profile-specific-configuration/1787198860708-54870776.png)

---

## 4. Core Concepts

A handful of rules explain exactly how this automatic file discovery behaves.

### 4.1 The application-profile Naming Convention

A file named application dash followed by the exact profile name and the usual properties or yml extension gets recognized automatically by Spring Boot.

### 4.2 Discovered Automatically Without PropertySource

No explicit PropertySource annotation is ever needed for this file since Spring Boot already knows the naming convention to look for during startup.

### 4.3 Ranks Above The Base File Per Precedence

A value defined in the profile specific file outranks the same key defined in the plain base file exactly as Configuration Precedence already described.

### 4.4 Each Active Profile Contributes Its Own File

When more than one profile is active each one's matching file loads and layers together following the same activation order the profiles themselves were listed in.

### 4.5 The properties Extension Works Exactly The Same Way

Naming a file application dash staging dot properties instead of yml follows this exact same discovery convention without any difference in behaviour.

A developer running two services locally at once often relies on exactly this kind of port override to avoid a collision between them.

![The application dash profile naming convention discovered automatically without PropertySource ranking above the base file per precedence and each active profile contributing its own file](../images/spring-boot-microservices-a-to-z-profile-specific-configuration/1787198860797-242947444.png)

---

## 5. How It Works

A short sequence explains exactly how the container discovers and applies a profile specific file.

1. The container determines every currently active profile
2. It looks for a matching application dash profile file for each one
3. That file loads layered on top of the base application file
4. A conflicting key between the two resolves in favour of the profile specific file

![The container determining active profiles looking for a matching application dash profile file that file loading layered on top of the base file and a conflicting key resolving in favour of the profile file](../images/spring-boot-microservices-a-to-z-profile-specific-configuration/1787198861002-388704697.png)

---

## 6. Architecture & Components

Two small files sitting side by side show exactly how this layering looks in practice.

**yaml**

```yaml
# application.yml
server: port: 8080
logging: level: root: INFO
```

**yaml**

```yaml
# application-prod.yml
logging: level: root: WARN
```

When prod is active the server port still comes from the base file while the logging level comes from the profile specific file overriding the base value entirely.

**yaml**

```yaml
# application-dev.yml
server: port: 8081
```

A third file like this one could sit alongside the first two overriding the port for development while leaving logging untouched for that environment.

---

## 7. Setup & Configuration

Activating the matching profile is all that is needed for Spring Boot to discover and apply the file automatically.

**bash**

```bash
java -Dspring.profiles.active=prod -jar orders-service.jar
```

Nothing beyond naming the file correctly and activating the matching profile is required for this layering to take effect.

This simplicity is exactly why so many teams reach for separate profile specific files before ever considering a more complex configuration server.

---

## 8. Basic Implementation

A single YAML file can also hold several profile specific sections using a triple dash separator instead of several physical files.

**yaml**

```yaml
server: port: 8080
---
spring: config: activate: on-profile: prod
logging: level: root: WARN
```

The section marked with on dash profile prod only applies when prod is active while the section above it without any profile marker always applies as the shared base.

A third section further down the same file with its own on dash profile marker could add a staging specific block without needing a separate physical file.

---

## 9. Advanced Concepts

Two details are worth understanding clearly before relying heavily on this feature.

### 9.1 A Single File Can Behave Like Several Files

Using the triple dash separator with on dash profile inside one YAML file achieves the exact same layering several separate application dash profile files would achieve.

![A triple dash inside one YAML file with spring.config.activate.on-profile marking a section letting one file behave like several profile specific files alongside a key only present in the profile file still applying normally](../images/spring-boot-microservices-a-to-z-profile-specific-configuration/1787198861079-777503086.png)

### 9.2 A Key Only Present In The Profile File Still Applies

A key does not need to already exist in the base file for the profile specific file to define it since a brand new key introduced there still applies completely normally.

This flexibility is useful for a setting that only makes sense in one specific environment such as a feature flag unique to a staging rollout.

A smaller project often prefers the single file approach with several on dash profile sections since it keeps every environment visible while scrolling.

---

## 10. Practical / Real-World Usage

Real projects reach for this pattern whenever only a handful of values truly differ between environments.

- A production file overriding just the datasource url and the logging level
- A local development file overriding just the server port to avoid a clash
- A staging file adding an extra property that never existed in the base file at all
- A single YAML file with several on dash profile sections instead of separate files

![application-prod.yml overriding just the datasource URL and the logging level while application.yml as the base file leaves every other setting inheriting unchanged](../images/spring-boot-microservices-a-to-z-profile-specific-configuration/1787198861169-131194534.png)

---

## 11. Error Handling & Troubleshooting

Problems with this feature usually trace back to a naming mistake or an unexpected precedence outcome.

| Symptom | What It Usually Means |
|---|---|
| A profile specific file never seems to apply | The file name does not exactly match the active profile |
| A value from the base file still wins unexpectedly | The profile expected to override that key was never active |
| A multi document YAML section never activates | The on-profile value inside that section does not match the active profile |
| Two profile specific files conflict on the same key | Activation order between the profiles determines which one wins |

Reviewing the exact order profiles were listed in the active profiles setting usually clears up this kind of conflict quickly.

> **Debugging Tip**
> 
> A profile specific file that never seems to apply almost always means its file name does not exactly match the profile that was activated for that run.

---

## 12. Testing Performance & Security

### 12.1 Testing

A dedicated application dash test dot yml file works exactly like any other profile specific file letting a test suite override just what it needs.

This consistency means a developer never needs to learn a separate mechanism just because a file happens to be used for testing.

### 12.2 Performance

Loading an additional small profile specific file adds a negligible cost to startup since it only happens once alongside the base file.

This cost stays negligible even for a project maintaining several profile specific files across many environments.

### 12.3 Security

A production only file is a natural place to tighten a security related setting so this file deserves the same review rigor as any other configuration touching credentials.

A team reviewing a pull request touching this file should treat it with the same care as a change to the base file itself.

---

## 13. Best Practices

- Keep a profile specific file small containing only what truly differs
- Name the file exactly matching the profile to avoid a silent mismatch
- Prefer separate files over multi document sections once a file grows large
- Review a production specific file carefully since it often touches sensitive settings
- Document which values each profile specific file is expected to override

### Key Takeaway

1. Profile-specific Configuration automatically discovers an application dash profile file
2. No PropertySource annotation is needed since Spring Boot already knows this convention
3. A profile specific file's value outranks the same key in the base file
4. A triple dash section with on-profile can achieve the same layering inside one file

