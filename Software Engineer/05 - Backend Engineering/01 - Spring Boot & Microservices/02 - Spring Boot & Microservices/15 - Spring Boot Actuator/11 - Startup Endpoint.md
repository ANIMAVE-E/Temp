# Startup Endpoint

*Spring Boot & Microservices › Spring Boot Actuator*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-15-spring-boot-actuator/spring-boot-microservices-a-to-z-startup-endpoint

*The startup endpoint reports detailed timing information for every step the application went through during its own startup sequence.*

![Every startup step recorded and reported through the startup endpoint as a detailed timing breakdown](../images/spring-boot-microservices-a-to-z-startup-endpoint/1788100731625-751079610.png)

---

## 1. What is the Startup Endpoint?

The startup endpoint exposes timing data for individual steps the application performed while starting up such as bean instantiation and initialization phases.

This data only becomes available once the BufferingApplicationStartup implementation is explicitly enabled since Spring does not record this detail by default.

It is one of the more specialized Actuator endpoints reached for specifically when diagnosing a slow application startup.

Unlike most Actuator endpoints this one reports data buffered from the past rather than the application's current live state.

> 💡 **Definition**
> 
> The startup endpoint reports detailed timing data for individual application startup steps buffered through the BufferingApplicationStartup implementation.

---

## 2. Why the Startup Endpoint Matters

A slow application startup directly hurts deployment speed and container orchestration responsiveness during scaling events.

The startup endpoint gives precise data on exactly which step is responsible for that slowness rather than requiring guesswork.

### What the Startup Endpoint Provides

- Precise timing data for each individual startup step
- A direct way to identify the single slowest step in startup
- Insight into bean instantiation and initialization ordering
- A diagnostic path for reducing container cold start latency

---

## 3. Analogy: A Pre Flight Checklist Timer Showing How Long Each Check Took

Think of the startup endpoint like an airplane's pre flight checklist timer showing exactly how long each individual check took to complete.

> 💡 **Analogy**
> 
> A pilot running through a pre flight checklist might notice the overall process took longer than usual. A timer breaking down exactly how long the fuel check the instrument check and the cabin check each took immediately reveals which specific step caused the delay. The startup endpoint gives an application that same detailed step by step timing breakdown.

![A pre flight checklist with the fuel check instrument check and cabin check each individually timed](../images/spring-boot-microservices-a-to-z-startup-endpoint/1788100732179-569003400.png)

---

## 4. Core Concepts

A few pieces cover how the startup endpoint captures and reports this data.

### 4.1 The ApplicationStartup Interface

This Spring interface defines the contract for recording startup step timing information.

### 4.2 BufferingApplicationStartup

This concrete implementation buffers a configurable number of recorded steps in memory for later retrieval through the startup endpoint.

### 4.3 Individual Step Timing Data

Each recorded step includes its name its start time and how long it took to complete.

![Startup endpoint concepts including the ApplicationStartup interface BufferingApplicationStartup and individual step timing data](../images/spring-boot-microservices-a-to-z-startup-endpoint/1788100732744-666458485.png)

---

## 5. How It Works

Startup step data is recorded during the actual startup sequence and only retrieved afterward.

1. The application begins its startup sequence
2. Each individual startup step is timed and recorded into an in memory buffer
3. The application finishes starting and becomes fully available
4. A client later requests the startup endpoint
5. The buffered timing data collected during startup is returned to the caller

![Startup steps recorded into a buffer during application startup and later returned when the startup endpoint is requested](../images/spring-boot-microservices-a-to-z-startup-endpoint/1788100733330-512782421.png)

---

## 6. Architecture & Components

A few pieces cooperate to make this timing data available after the fact.

- The ApplicationStartup interface defining the recording contract
- BufferingApplicationStartup holding a configurable number of recorded steps
- Individual startup step entries each with a name and duration
- The startup endpoint itself exposing this buffered data through HTTP

| Field | Meaning |
|---|---|
| name | The identifying name of this startup step |
| startTime | When this step began during startup |
| duration | How long this specific step took |

---

## 7. Setup & Configuration

BufferingApplicationStartup must be enabled explicitly before this endpoint has any data to report.

**java**

```java
public static void main(String[] args) { SpringApplication app = new SpringApplication(OrderServiceApplication.class); app.setApplicationStartup(new BufferingApplicationStartup(2048)); app.run(args);
}
```

This registers a buffer capable of holding up to two thousand and forty eight recorded startup steps.

---

## 8. Basic Implementation

Once enabled the startup endpoint reports every recorded step.

**bash**

```bash
curl http://localhost:8080/actuator/startup
```

This returns every buffered startup step along with its individual timing information.

---

## 9. Advanced Concepts

Identifying the single slowest step and tuning buffer size matter for using this endpoint effectively.

### 9.1 Identifying The Slowest Startup Step

Sorting the returned steps by duration immediately reveals exactly which bean initialization or configuration step dominates the overall startup time.

### 9.2 Buffer Size Tuning

A very large application may need a larger buffer size to capture every meaningful step without losing early entries once the buffer fills up.

![Every recorded startup step sorted by duration to identify the single slowest bean initialization](../images/spring-boot-microservices-a-to-z-startup-endpoint/1788100733880-430172000.png)

---

## 10. Practical / Real-World Usage

Diagnosing a slow application startup shows the startup endpoint delivering real diagnostic value.

- A team notices the application consistently takes far too long to start
- BufferingApplicationStartup is enabled and the application is restarted
- The startup endpoint is checked and its steps sorted by duration
- One specific bean initialization is found dominating the total startup time

![A team checking the startup endpoint and finding one specific bean initialization dominating startup time](../images/spring-boot-microservices-a-to-z-startup-endpoint/1788100734449-991696604.png)

---

## 11. Error Handling & Troubleshooting

Most startup endpoint problems come from a missing BufferingApplicationStartup registration.

| Problem | Likely Cause | Fix |
|---|---|---|
| The startup endpoint returns an empty response | BufferingApplicationStartup was never registered before the application started | Register BufferingApplicationStartup explicitly in the main method |
| Early startup steps appear missing from the data | The configured buffer size was too small to hold every recorded step | Increase the buffer size to accommodate the application's actual step count |
| The startup endpoint returns 404 | It was never explicitly exposed since it is not exposed by default | Explicitly expose the startup endpoint as covered in the endpoint exposure topic |
| Timing data appears stale after a redeploy | The endpoint reports data buffered from the most recent startup only | Restart the application to capture fresh startup timing data |

> **Note**
> 
> This endpoint reports zero data unless BufferingApplicationStartup was explicitly registered before the application started.

---

## 12. Testing Performance & Security

### Testing

Compare startup timing data before and after an optimization change to confirm it reduced the targeted step's duration.

### Performance

Buffering startup step data itself adds a small amount of overhead during startup which is generally an acceptable tradeoff for the diagnostic value it provides.

### Security

This endpoint can reveal internal bean names and configuration structure and should be secured the same way other sensitive Actuator endpoints are secured.

---

## 13. Best Practices

- Enable BufferingApplicationStartup specifically when investigating slow startup
- Sort recorded steps by duration to quickly find the dominant bottleneck
- Size the buffer appropriately for the application's actual number of startup steps
- Secure this endpoint given the internal detail it can reveal
- Re-measure startup timing after any optimization to confirm real improvement

### Key Takeaway

1. The startup endpoint reports detailed timing data for individual startup steps
2. BufferingApplicationStartup must be explicitly registered for any data to exist
3. Sorting steps by duration quickly reveals the dominant startup bottleneck
4. This endpoint reports buffered historical data rather than current live state

