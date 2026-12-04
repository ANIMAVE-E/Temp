# API Gateway

*Computer Networks › Networking for System Design*

Source: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/api-gateway

*The reverse-proxy topic covered a server sitting in front of backend infrastructure, hiding and protecting it. An API gateway builds directly on that exact same front facing idea, specifically for applications built from many separate backend services, giving clients one single, consistent entry point.*

Modern applications are very often built from many small, independent services rather than one single large one, and an API gateway is exactly the piece of infrastructure that makes this genuinely manageable from a client point of view.

![api-gateway](../images/api-gateway/1785437998468-646278392.png)

---

## 1. The Real Problem: Too Many Services to Manage Directly

An application built from many separate backend services creates a real, genuine problem if a client had to know and manage every single one of them directly, its own address, its own specific quirks, real complexity that gets messier and more fragile the more services an application actually has.

![The Real Problem: Too Many Services to Manage Directly](../images/api-gateway/1785437998468-511992903.png)

---

## 2. One Single, Consistent Entry Point

An API gateway solves this by giving every client one single address to actually talk to. The client sends its request to the gateway, and the gateway itself handles routing that request internally to whichever specific backend service is actually supposed to handle it, with the client never needing to know or care about that internal structure at all.

![One Single, Consistent Entry Point](../images/api-gateway/1785437998468-507893758.png)

---

## 3. Handling Cross Cutting Concerns Centrally

Beyond simple routing, an API gateway is also the natural, practical place to handle concerns that genuinely apply across every single service at once. Authentication can be checked once, centrally, at the gateway, rather than separately reimplemented in every individual service. Rate limiting can be enforced centrally too. Logging and monitoring can be centralized in one single place, rather than scattered across every service separately.

![Handling Cross Cutting Concerns Centrally](../images/api-gateway/1785437998468-807049371.png)

| Concern | Why centralizing it at the gateway makes sense |
|---|---|
| Authentication | Checked once, consistently, rather than reimplemented separately in every service |
| Rate limiting | Enforced centrally, protecting every backend service uniformly |
| Logging and monitoring | One central place to observe all traffic across the entire application |

---

## 4. Building Directly on the Reverse Proxy Idea

An API gateway is genuinely built on the exact same front facing, protective idea already covered in the reverse-proxy topic, sitting between clients and real backend infrastructure. What an API gateway adds on top is real, meaningful, API specific logic, routing decisions based on the actual request, and the centralized cross cutting concerns covered above.

![Building Directly on the Reverse Proxy Idea](../images/api-gateway/1785437998778-945668548.png)

> **Not a genuinely separate concept from scratch**
> 
> It is worth being honest that an API gateway is not an entirely new idea invented independently, it is a specialized, more capable evolution of the reverse proxy concept, purpose built specifically for applications made of many backend services.

---

## 5. Request Aggregation: Combining Several Services Into One Response

A genuinely powerful capability an API gateway can provide is aggregation. A single client request can trigger the gateway to call several different backend services internally, then combine all of their individual results together into one single, unified response sent back to the client, who never needs to know multiple separate services were actually involved at all.

![Request Aggregation: Combining Several Services Into One Response](../images/api-gateway/1785437998778-224289539.png)

> **A genuinely practical benefit for the client**
> 
> Without aggregation, a client might need to make several separate requests itself and combine the results manually. With it, that entire coordination burden moves to the gateway, and the client simply gets one clean, ready to use response.

---

## 6. A Natural Fit for Microservices Architectures

An application built from many small, independent services, commonly called a microservices architecture, is precisely the situation an API gateway is genuinely, naturally best suited for, giving clients a single, stable, coherent interface despite real, significant complexity and change happening internally behind the scenes.

![A Natural Fit for Microservices Architectures](../images/api-gateway/1785437998778-474602425.png)

| Architecture | API gateway fit |
|---|---|
| A single, monolithic backend | Less necessary, there is only one service to reach anyway |
| Many small, independent microservices | A genuinely natural, common fit |

---

## 7. A Real World Analogy

A visitor to a large company talks only to the front desk, which knows exactly which internal department to actually route that specific visitor to. The visitor never needs to know the company internal organizational structure at all, exactly like a client only ever needing to know the API gateway single address.

![A Real World Analogy](../images/api-gateway/1785437998779-670405855.png)

---

## 8. Common Mistakes and Key Takeaways

- Assuming an API gateway is only a routing mechanism, when centralizing cross cutting concerns like authentication and rate limiting is just as important a real role.
- Treating an API gateway as a genuinely separate concept unrelated to a reverse proxy, when it is really a specialized, more capable evolution built on that exact same front facing idea.
- An API gateway gives clients one single, stable entry point to an application built from many separate backend services.
- Centralizing authentication, rate limiting, and logging at the gateway avoids duplicating that same logic across every individual service.
- It is a genuinely natural, common fit specifically for microservices architectures.

