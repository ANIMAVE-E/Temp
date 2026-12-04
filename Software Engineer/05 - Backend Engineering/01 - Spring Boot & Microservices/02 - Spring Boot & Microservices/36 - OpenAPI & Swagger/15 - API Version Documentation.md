# API Version Documentation

*Spring Boot & Microservices › OpenAPI & Swagger*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-36-openapi-swagger/spring-boot-microservices-a-to-z-api-version-documentation

*API version documentation makes clear which version of an API a consumer is looking at and how it differs from other supported versions.*

![Multiple API versions live with a v1 documentation group showing a deprecated banner and a v2 documentation group highlighted as current](../images/spring-boot-microservices-a-to-z-api-version-documentation/1788501779590-480316654.png)

---

## 1. What is API Version Documentation?

API version documentation describes which version of an API a document represents and highlights differences from other versions.

When multiple versions run simultaneously each one is typically documented as its own separate group or page.

This keeps a consumer from accidentally mixing endpoints across incompatible versions.

> 💡 **Definition**
> 
> API version documentation identifies which version of an API a set of endpoints belongs to and clarifies how versions relate to each other. When several versions coexist each is commonly documented as a separate group with its own page. Deprecated versions are marked clearly to guide consumers toward the current one.

---

## 2. Why API Version Documentation Matters

A consumer who cannot tell which version they are reading might integrate against an old deprecated version by mistake.

Clear version documentation prevents that mistake and gives consumers a clear migration path when a version changes.

### What Clear Version Documentation Prevents

- New integrations accidentally built against a deprecated version
- Confusion about which version's fields and behavior a document describes
- Surprise breakage when a deprecated version is eventually removed
- Wasted effort maintaining an integration nobody warned would change

---

## 3. Analogy: The Software Release Box

A software release prints its version number clearly on the box. A change log lists what is new letting a buyer decide whether to upgrade.

> 💡 **Analogy**
> 
> A software vendor does not sell an unlabeled box and expect the buyer to guess the version inside. The version number is printed clearly and a change log explains what changed letting the buyer decide whether to upgrade. API version documentation gives consumers that same clarity. They know exactly which version they are integrating with and what changed from the last one.

![A software release box with a version number printed clearly and a change log listing what is new letting a buyer decide whether to upgrade](../images/spring-boot-microservices-a-to-z-api-version-documentation/1788501780683-321876839.png)

---

## 4. Core Concepts

APIs signal their version in one of two common ways which changes how documentation groups them.

### 4.1 Version In The URL Path

A path prefix such as v1 or v2 naturally separates endpoints into distinct documentation groups by path pattern.

### 4.2 Version In A Header

A custom version header keeps the URL path stable across versions requiring documentation to describe version selection separately rather than through the path itself.

![Version signaling split between version in the URL path producing a separate documentation group and version in a custom header producing a shared path documented separately](../images/spring-boot-microservices-a-to-z-api-version-documentation/1788501781533-707239105.png)

---

## 5. How It Works

Path based versioning maps naturally onto separate documentation groups through pattern matching.

1. A GroupedOpenApi bean is defined for each supported version
2. Each group's path pattern matches only that version's prefix such as v1 or v2
3. Each version produces its own separate documentation page
4. A version switcher in the UI lets a consumer move between documented versions

![GroupedOpenApi beans matching v1 and v2 path patterns each producing a separate documentation page with a version switcher in the UI](../images/spring-boot-microservices-a-to-z-api-version-documentation/1788501782289-900056005.png)

---

## 6. Architecture & Components

Version documentation relies on grouping and deprecation marking working together.

- GroupedOpenApi beans defining one group per supported version
- Deprecated annotations marking endpoints being phased out
- A migration note or changelog explaining differences between versions
- A version switcher letting the documentation UI move between generated groups

| Versioning Style | Documentation Impact |
|---|---|
| URL path versioning | Naturally separates into distinct groups by path pattern |
| Header based versioning | Requires explicit documentation of the header and its values |

---

## 7. Setup & Configuration

Separate GroupedOpenApi beans create one documentation page per supported version.

**java**

```java
@Bean
public GroupedOpenApi orderApiV1() {
    return GroupedOpenApi.builder().group("v1").pathsToMatch("/v1/**").build();
}

@Bean
public GroupedOpenApi orderApiV2() {
    return GroupedOpenApi.builder().group("v2").pathsToMatch("/v2/**").build();
}
```

Swagger UI renders both groups with a dropdown letting a consumer switch between them freely.

---

## 8. Basic Implementation

A deprecated version 1 endpoint is marked clearly while its version 2 replacement is documented as current.

**java**

```java
@Deprecated
@Operation(summary = "Get order by id", description = "Deprecated. Use GET /v2/orders/{id} instead")
@GetMapping("/v1/orders/{id}")
public OrderResponseV1 getOrderV1(@PathVariable Long id) {
    return orderServiceV1.findById(id);
}
```

The description explicitly points consumers to the replacement endpoint rather than leaving them to discover it on their own.

---

## 9. Advanced Concepts

Deprecation marking becomes especially important once a version approaches its planned removal date.

### 9.1 Deprecated Endpoint Rendering

The Deprecated annotation renders an endpoint with a visual strikethrough in Swagger UI immediately signaling its status to anyone browsing.

### 9.2 Sunset Timelines

A documented sunset date for a deprecated version gives consumers a concrete deadline rather than an open ended migration window.

![A deprecated v1 endpoint marked with a strikethrough and a migration note pointing to v2 supporting a smooth migration before removal](../images/spring-boot-microservices-a-to-z-api-version-documentation/1788501783082-720401277.png)

---

## 10. Practical / Real-World Usage

A partner planning a new integration shows version documentation steering them toward the right choice from the start.

- A partner team checks the documentation to see which version is current
- They notice v1 is clearly marked deprecated with a sunset date
- They build their integration directly against v2 instead
- No rework is needed later when v1 is eventually removed

![A partner checking version documentation avoiding deprecated v1 and building directly on v2 needing no rework after v1 removal](../images/spring-boot-microservices-a-to-z-api-version-documentation/1788501783917-241204904.png)

---

## 11. Error Handling & Troubleshooting

Version documentation problems usually mean a group is misconfigured or a deprecation was never marked.

| Problem | Likely Cause | Fix |
|---|---|---|
| Endpoints from two versions mix in one documentation group | The GroupedOpenApi path patterns overlap between versions | Tighten path patterns so each group matches only its own version |
| Consumers integrate against a version about to be removed | The version was never marked deprecated in documentation | Add Deprecated annotations and a clear sunset date |
| No way to compare what changed between versions | No changelog or migration note exists alongside the documentation | Maintain a changelog summarizing differences between versions |
| Version switcher does not appear in the UI | Only one GroupedOpenApi bean is configured despite multiple versions existing | Define a separate group for each actively supported version |

> **Note**
> 
> Marking a version deprecated in documentation does not stop it from working. Real removal still requires an actual code change on a planned timeline separate from the documentation update.

---

## 12. Testing Performance & Security

### Testing

Verify each documentation group only includes endpoints from its intended version as part of a build pipeline check.

### Performance

Serving multiple documentation groups adds negligible overhead since each is generated independently on request.

### Security

Ensure a deprecated version still enforces the same security requirements as the current version until it is fully removed.

---

## 13. Best Practices

- Give every actively supported version its own documentation group
- Mark deprecated endpoints explicitly with a clear replacement reference
- Maintain a changelog summarizing meaningful differences between versions
- Set and communicate a concrete sunset date for deprecated versions
- Keep security requirements consistent across versions until deprecated ones are removed

### Key Takeaway

1. API version documentation clarifies which version a document represents and how versions differ
2. Separate documentation groups per version prevent consumers from mixing incompatible endpoints
3. Deprecation marking and sunset dates guide consumers toward the current version
4. A maintained changelog closes the gap between versions that raw endpoint lists alone cannot

