# Design Shopify

*High Level Design Interview Practice › E-commerce & Marketplace*

Difficulty: **Medium** · Asked: **Medium** · Companies: Shopify, Amazon, WooCommerce · Full Access

Source: https://algorithmxlr8.io/hld-problems/design-shopify

## 1. Problem Statement

Design a multi-tenant e-commerce platform like Shopify, where a single underlying system hosts millions of genuinely independent merchant stores, each with its own products, orders, customers, and custom domain. Unlike this category's single, shared marketplace design, where many sellers compete within one catalog, this platform's defining problem is multi-tenancy itself, guaranteeing that one merchant's data and traffic can never leak into, or degrade, another merchant's completely unrelated store, even though they all genuinely share the same physical infrastructure underneath.

![A request at a merchant's own custom domain resolves to exactly that tenant, with every data access automatically scoped to it alone, while a traffic spike on one tenant only ever consumes that tenant's own resource quota](../images/design-shopify/1785230347185-367769799.png)

The two techniques that make this both safe and fair are tenant-scoped data isolation, every single data access is automatically bound to the requesting tenant's exact identity, making cross-tenant visibility structurally impossible rather than merely policy-forbidden, and per-tenant resource isolation, giving every tenant its own independent quota so one store's sudden traffic spike can never starve or slow down any other, unrelated store.

---

## 2. Functional Requirements

A merchant should be able to set up their own store, with its own products, orders, and a custom domain. A customer visiting a merchant's storefront should see only that merchant's own products and never any other merchant's data. A sudden traffic spike on one merchant's store should never degrade performance or availability for any other, unrelated merchant's store. A merchant should be able to customize their storefront's appearance and behavior independently of every other merchant.

---

## 3. Non-Functional Requirements

Five qualities matter here, and the first two are the genuinely hard, defining problems of multi-tenancy at real scale.

![Absolute data isolation between tenants, no noisy-neighbor effects, millions of independent stores on shared infrastructure, per-merchant customization, and fast storefronts regardless of platform scale](../images/design-shopify/1785230349432-580966481.png)

Absolute data isolation means one merchant must never be able to see or affect another merchant's data, even through an application bug, not merely a policy that is supposed to prevent it. No noisy-neighbor effects means one store suddenly going viral must never degrade performance for every other, unrelated store sharing the same underlying platform. Millions of independent stores on shared infrastructure means the same codebase and infrastructure genuinely serves an enormous number of completely unrelated businesses at once. Per-merchant customization means each merchant needs their own storefront look, domain, and behavior, independent of every other merchant's choices. And fast storefronts regardless of platform scale means a single merchant's own storefront should feel just as fast whether the platform hosts a thousand stores or millions.

---

## 4. Clarifying Questions

- Should tenant isolation be enforced at the application query layer, at the database schema level with separate schemas per tenant, or both together?
- What resource quota should a tenant's rate limiter enforce, and should it scale with that merchant's own subscription tier?
- Is an extreme, single-instant demand surge for one specific product, such as a flash sale, in scope here, or handled by a separate, dedicated design for that scenario?
- Should merchant storefront customization support a full plugin or app ecosystem, or a more limited theming system?
- Is payment processing itself in scope, or can this design assume the payment system this project already covers handles it per tenant?

---

## 5. Assumptions & Constraints

This design assumes tenant isolation is enforced at the application's own data-access layer, every query structurally bound to a resolved tenant context, rather than relying solely on separate physical databases per tenant, which would not scale to millions of stores. An extreme, single-instant demand surge for one specific, scarce product is assumed out of scope, treated as this category's own separate, dedicated flash sale design. Payment processing is assumed to reuse the payment system this project already covers, applied per tenant.

---

## 6. Capacity Estimation

A platform at real scale might host millions of independent merchant stores. Traffic across these stores is extremely uneven, a small fraction of especially popular stores generate the large majority of total platform requests, while most stores see comparatively modest, steady traffic. Individual stores routinely experience sudden, large, short-lived traffic spikes, a product going viral on social media, a well-timed marketing campaign, that must be absorbed without affecting any other tenant.

![Millions of independent merchant stores, extremely uneven traffic with a small fraction of stores generating the majority of requests, strict per-request tenant resolution, and individual stores routinely experiencing sudden traffic spikes](../images/design-shopify/1785230351655-318709326.png)

---

## 7. High-Level Architecture

An incoming request at a merchant's own custom domain is resolved to its exact tenant identity, and every subsequent data access through the store service is automatically scoped to that one tenant, both for customer-facing storefront traffic and merchant-facing admin operations. A per-tenant rate limiter and resource quota ensures one tenant's traffic spike is contained entirely within its own allotment, never spilling over to affect any other tenant sharing the same infrastructure.

![A request is resolved to its exact tenant by custom domain, with every data access automatically scoped to that tenant alone, and a per-tenant rate limiter containing any one tenant's traffic spike to itself](../images/design-shopify/1785230353385-735269484.png)

### 7.1 Tenant-Scoped Data Isolation

Every data access request carries its resolved tenant identity, and the data store itself is structured so that access is always scoped to that exact tenant, meaning even if two different tenants happen to use an identical key or identifier for something, each one only ever sees its own value, never the other's.

![Every data access is automatically scoped to its requesting tenant; even two tenants sharing an identical key remain fully isolated, each seeing only its own value](../images/design-shopify/1785396018031-886695900.png)

### 7.2 Noisy-Neighbor Isolation

Each tenant has its own independent resource quota and rate limit, so a sudden, large traffic spike on one store consumes only that tenant's own allotment. Every other, unrelated tenant's own quota and performance remain completely unaffected, regardless of how extreme the first tenant's spike actually is.

![A traffic spike on one tenant consumes only that tenant's own resource quota, leaving every other, unrelated tenant's own quota and performance completely unaffected](../images/design-shopify/1785230357806-51567514.png)

### 7.3 Tenant Resolution By Domain

An incoming request's custom domain or subdomain is looked up against a tenant registry, resolving it to the exact merchant whose isolated store should handle it, before any further processing happens.

![An incoming request's custom domain is looked up against the tenant registry, resolving it to the exact merchant's own isolated store](../images/design-shopify/1785230360229-298388999.png)

---

## 8. Core Components

| Component | Responsibility | Why it exists | Scaling consideration |
|---|---|---|---|
| Tenant Resolver | Resolves an incoming request's custom domain to its exact tenant | The very first step that establishes which merchant a request actually belongs to | Scales with request volume, stateless |
| Store Service | Serves storefront and admin operations, always scoped to a resolved tenant | Where a merchant's actual store logic runs, isolated per tenant | Scales with request volume, partitioned by tenant |
| Tenant-Scoped Data Store | Durably holds every tenant's data, structurally isolated from every other tenant's | The core guarantee this entire design depends on | Partitioned by tenant id |
| Per-Tenant Rate Limiter | Enforces an independent resource quota for each individual tenant | Prevents one tenant's traffic spike from ever starving another tenant | One logical quota tracker per tenant |
| Merchant Admin Service | Lets a merchant manage their own store's products, orders, and settings | The entry point for a merchant's own management of their isolated store | Scales with merchant activity, partitioned by tenant |

---

## 9. API Design

| Endpoint | Method | Purpose |
|---|---|---|
| /storefront/products | GET | List products for the tenant resolved from the current request's domain |
| /admin/products | POST | A merchant creates or updates a product, scoped strictly to their own tenant |
| /admin/orders | GET | A merchant views their own store's orders, never another tenant's |

Every one of these endpoints is implicitly tenant-scoped by the resolved request context, there is deliberately no way to pass a different tenant's identifier explicitly, since the tenant is always derived from the request itself, never accepted as an untrusted client-supplied parameter.

---

## 10. Database Design

![Tenant, Product and Order both scoped by tenant id, and RateLimitBucket tracking each tenant's own independent quota](../images/design-shopify/1785230362014-480404882.png)

Every single table that holds tenant-owned data carries its own tenantId foreign key, and every real query against those tables is required to filter by it, making cross-tenant access a structural impossibility rather than something merely avoided by careful application code.

---

## 11. Data Modeling Decisions

Tenant identity is modeled as a mandatory, non-optional column on every tenant-owned table, rather than an implicit assumption enforced only by application logic, since the entire safety guarantee of this design depends on isolation being structurally impossible to bypass, not merely policy-discouraged. Rate limit state is modeled entirely per tenant, with no shared, platform-wide counter at all, so one tenant's consumption can never even theoretically be confused with another's.

---

## 12. High-Level Data Flow

### 12.1 Tenant-Scoped Request Flow

![A request is resolved to its exact tenant, and every subsequent data access is strictly scoped to that one tenant alone](../images/design-shopify/1785230364391-759849424.png)

### 12.2 Noisy-Neighbor Flow

![A sudden burst of requests from one tenant exhausts only that tenant's own quota, while an unrelated tenant's own, separate quota remains untouched](../images/design-shopify/1785230366333-65086086.png)

---

## 13. Detailed Workflows

The happy path is the tenant-scoped request flow above, a request resolved cleanly to its tenant, every downstream data access automatically scoped to it. The workflow worth walking through separately is one tenant's sudden, extreme traffic spike, that tenant's own rate limiter exhausts and begins throttling their requests, exactly as intended, while every other tenant sharing the same underlying infrastructure never sees any change in their own performance at all, since their own quota was never touched by the first tenant's spike in the first place.

---

## 14. Caching Strategy

![A merchant's storefront page is cached under a key that itself includes the tenant id, so a cache hit or miss for one tenant can never accidentally serve a different tenant's cached content](../images/design-shopify/1785230368278-615633882.png)

Including the tenant id directly in every cache key is what keeps caching's own performance benefit from ever becoming a cross-tenant data leak, a cache is exactly the kind of shared infrastructure component where a tenant-scoping mistake would otherwise be easy to introduce.

---

## 15. Message Queues & Async Processing

![A new order for a specific merchant is processed through that tenant's own order-processing partition](../images/design-shopify/1785230370336-139526448.png)

Partitioning order processing by tenant, rather than one shared, platform-wide queue, keeps one merchant's sudden surge of orders from delaying fulfillment processing for every other, unrelated merchant's own orders.

---

## 16. Load Balancing Strategy

![A request is routed to a tenant partition by hashing the tenant id, so every operation for one tenant is handled consistently](../images/design-shopify/1785230373280-247372926.png)

Partitioning by tenant id keeps one merchant's entire workload, storefront traffic, admin operations, and order processing, strictly local to one partition, letting an especially busy tenant be handled without needing coordination across every other tenant on the platform.

---

## 17. Scaling Strategy

![A tenant approaching its own quota, or genuinely growing its legitimate traffic over time, triggers scaling capacity for that specific tenant or deliberately raising its quota](../images/design-shopify/1785396018030-295174936.png)

Because each tenant's resource usage is tracked and isolated independently, scaling decisions can be made per tenant, a genuinely growing merchant gets more capacity or a higher quota deliberately, without needing to over-provision the entire platform uniformly for every tenant at once.

---

## 18. Database Scaling

The tenant-scoped data store is partitioned by tenant id, letting an especially large or busy tenant's data live on dedicated capacity while the overwhelming majority of smaller tenants share more modestly-sized partitions efficiently. Rate limit state is comparatively tiny per tenant and easily replicated widely, regardless of how large the underlying tenant-owned data itself grows.

---

## 19. Consistency & Availability

![A specific tenant's own store data is strongly consistent and strictly isolated, never visible to any other tenant; platform-wide aggregate analytics across every tenant are eventually consistent, computed periodically](../images/design-shopify/1785230377583-367159068.png)

A tenant's own data needs strong, exact isolation with zero tolerance for leakage, while a platform-wide view, such as aggregate analytics used for the business running the platform itself, can comfortably tolerate the ordinary, small delay of periodic computation across every tenant's data.

---

## 20. Reliability & Fault Tolerance

![A failure or severe overload on one tenant's store is contained entirely within that tenant's own isolated resources, leaving every other tenant's store operating completely normally](../images/design-shopify/1785230379426-256512643.png)

This bulkhead-style containment is exactly what keeps one merchant's bad day, a traffic spike, a misconfigured storefront customization, an unusual usage pattern, from ever becoming every other merchant's bad day too, purely because they happen to share the same underlying platform.

---

## 21. Security Considerations

![A data access request is checked against whether its own resolved tenant context exactly matches the tenant being accessed; any mismatch is denied outright, regardless of how the request was formed](../images/design-shopify/1785230381139-627348153.png)

Preventing cross-tenant data leakage is this design's defining security concern, distinct from every other category's angle in this project, since a single scoping bug here would not merely expose one user's data, it could expose an entire merchant's business, their customers, their orders, their revenue, to a completely unrelated party.

---

## 22. Monitoring & Observability

Per-tenant resource usage and rate limit trip rate are the clearest signals of both genuine tenant growth and unusual, potentially problematic traffic patterns worth investigating. Any signal suggesting a query executed without a properly resolved tenant scope deserves the most urgent possible alerting in the entire system, since it points directly at the one class of bug this design absolutely cannot tolerate.

---

## 23. Bottlenecks & Single Points of Failure

![A single merchant's product suddenly going viral and spiking that one tenant's load dramatically, shared infrastructure itself becoming a single point of failure across many tenants if not properly isolated, and a bug in tenant scoping logic risking genuine cross-tenant data exposure](../images/design-shopify/1785230382802-942930110.png)

The second of these is exactly why bulkhead-style isolation and per-tenant partitioning matter so much here, shared infrastructure is efficient, but only if a failure in one part of it is genuinely contained rather than able to cascade across every tenant relying on it.

---

## 24. Trade-Offs

| Approach | Isolation strength | Infrastructure efficiency at scale | Where it breaks down |
|---|---|---|---|
| Shared infrastructure with structural, per-query tenant scoping | Strong, isolation enforced at every single data access | Efficient, millions of tenants share the same underlying platform | Requires disciplined, consistent scoping across the entire codebase |
| A fully separate database per tenant | Very strong, physically separate data | Poor at millions of tenants, enormous per-tenant infrastructure overhead | Does not scale operationally to an enormous number of small tenants |
| A single shared database with no explicit tenant scoping at all | None | Most efficient, in theory | A genuine, severe risk of cross-tenant data exposure from any query mistake |

> Shared infrastructure with structural, per-query tenant scoping is the right default because it is the only approach that scales operationally to millions of small, independent tenants while still making cross-tenant data exposure a structural impossibility rather than something merely hoped for.

---

## 25. Cost Optimization

Sharing infrastructure across millions of tenants, rather than provisioning fully separate infrastructure per merchant, is the largest cost optimization in this entire design, made safe specifically by structural, per-query tenant scoping rather than physical separation. Per-tenant rate limiting itself is also a cost optimization, preventing one tenant's traffic spike from forcing the platform to over-provision capacity for every tenant just to absorb one merchant's occasional surge.

---

## 26. Edge Cases

- Two different tenants happen to use the exact same product identifier or SKU, correctly remaining fully isolated, each tenant seeing only their own product under that identifier.
- One tenant's store experiences a sudden, extreme traffic spike, correctly throttled by that tenant's own rate limiter without affecting any other tenant's performance at all.
- A merchant customizes their storefront theme in a way that would be invalid or broken for another merchant's data model, correctly contained entirely within that one tenant's own store.
- A request arrives with no resolvable custom domain at all, correctly rejected outright rather than falling back to some default, potentially wrong tenant.

---

## 27. Production Considerations

Any change to tenant-scoping logic in the data-access layer demands the most rigorous possible review and testing in the entire system, since a regression here risks the single most severe failure mode this design exists to prevent, genuine cross-tenant data exposure. Per-tenant rate limit and quota changes deserve real caution too, an overly aggressive default quota risks throttling a merchant's entirely legitimate, growing traffic.

---

## 28. Future Improvements

A richer app and plugin ecosystem, letting merchants extend their storefront's behavior with third-party integrations, would need its own careful tenant-scoping discipline extended to cover third-party code running within a tenant's own context. Tiered, subscription-based resource quotas, giving a merchant on a higher plan a larger default allotment before throttling, would let per-tenant isolation also reflect the platform's actual business model.

---

## 29. Follow-Up Questions

- How would you extend tenant-scoping discipline to safely support third-party apps and plugins running within a merchant's own store context?
- How would you design tiered, subscription-based resource quotas that scale a tenant's own allotment with their subscription plan?
- How would you detect a tenant-scoping bug in code review or automated testing before it ever reaches production?

---

## 30. Final Architecture Diagram

![The complete system: a request resolves to its exact tenant by custom domain, every data access is structurally scoped to that tenant alone, and a per-tenant rate limiter contains any one tenant's traffic spike to itself, all watched by monitoring](../images/design-shopify/1785230384562-132887514.png)

---

## Complete Code Implementation

A real, self-contained, directly runnable implementation of tenant-scoped data isolation and per-tenant rate limiting, in Java, Python, and C++, exactly as you would actually copy, compile and run it, demonstrating two tenants using an identical key remaining fully isolated from each other, and one tenant's exhausted rate limit quota having zero effect on a completely different, unrelated tenant.

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        TenantScopedStore store = new TenantScopedStore();

        // Two different tenants store completely different data under the exact same key.
        store.put("store-A", "product-1", "Red Shoes, $50");
        store.put("store-B", "product-1", "Blue Shirt, $30");

        System.out.println("store-A's product-1: " + store.get("store-A", "product-1"));
        System.out.println("store-B's product-1: " + store.get("store-B", "product-1"));
        System.out.println("Isolation holds despite the identical key: " + !store.get("store-A", "product-1").equals(store.get("store-B", "product-1")));

        // Per-tenant rate limiting: tenant A's own bucket holds only 3 tokens.
        TenantRateLimiter limiter = new TenantRateLimiter(3);

        System.out.println("Tenant A request 1: " + limiter.allowRequest("store-A"));
        System.out.println("Tenant A request 2: " + limiter.allowRequest("store-A"));
        System.out.println("Tenant A request 3: " + limiter.allowRequest("store-A"));
        System.out.println("Tenant A request 4 (should be throttled, quota exhausted): " + limiter.allowRequest("store-A"));

        // Tenant B, a completely unrelated tenant, is entirely unaffected by A's exhausted quota.
        System.out.println("Tenant B request, despite A being throttled (should still succeed): " + limiter.allowRequest("store-B"));
    }
}

// A data store whose access is always scoped by tenant id, making two
// different tenants' identical keys fully independent of each other.
class TenantScopedStore {
    private final Map<String, Map<String, String>> dataByTenant = new HashMap<>(); // tenantId -> (key -> value)

    void put(String tenantId, String key, String value) {
        dataByTenant.computeIfAbsent(tenantId, id -> new HashMap<>()).put(key, value);
    }

    String get(String tenantId, String key) {
        Map<String, String> tenantData = dataByTenant.get(tenantId);
        return (tenantData != null) ? tenantData.get(key) : null; // can never see another tenant's data, even for the same key
    }
}

// Enforces an independent request quota per tenant, so one tenant's
// exhausted quota has zero effect on any other, unrelated tenant's own quota.
class TenantRateLimiter {
    private final int capacityPerTenant;
    private final Map<String, Integer> remainingByTenant = new HashMap<>(); // tenantId -> tokens remaining

    TenantRateLimiter(int capacityPerTenant) {
        this.capacityPerTenant = capacityPerTenant;
    }

    boolean allowRequest(String tenantId) {
        int remaining = remainingByTenant.getOrDefault(tenantId, capacityPerTenant); // each tenant starts with its own full quota
        if (remaining <= 0) {
            return false; // this tenant's own quota is exhausted
        }
        remainingByTenant.put(tenantId, remaining - 1);
        return true;
    }
}
```

**python**

```python
class TenantScopedStore:
    # A data store whose access is always scoped by tenant id, making two
    # different tenants' identical keys fully independent of each other.
    def __init__(self):
        self.data_by_tenant = {}  # tenantId -> {key: value}

    def put(self, tenant_id, key, value):
        self.data_by_tenant.setdefault(tenant_id, {})[key] = value

    def get(self, tenant_id, key):
        tenant_data = self.data_by_tenant.get(tenant_id)
        return tenant_data.get(key) if tenant_data is not None else None  # can never see another tenant's data, even for the same key


class TenantRateLimiter:
    # Enforces an independent request quota per tenant, so one tenant's
    # exhausted quota has zero effect on any other, unrelated tenant's own quota.
    def __init__(self, capacity_per_tenant):
        self.capacity_per_tenant = capacity_per_tenant
        self.remaining_by_tenant = {}  # tenantId -> tokens remaining

    def allow_request(self, tenant_id):
        remaining = self.remaining_by_tenant.get(tenant_id, self.capacity_per_tenant)  # each tenant starts with its own full quota
        if remaining <= 0:
            return False  # this tenant's own quota is exhausted
        self.remaining_by_tenant[tenant_id] = remaining - 1
        return True


def main():
    store = TenantScopedStore()

    # Two different tenants store completely different data under the exact same key.
    store.put("store-A", "product-1", "Red Shoes, $50")
    store.put("store-B", "product-1", "Blue Shirt, $30")

    print("store-A's product-1:", store.get("store-A", "product-1"))
    print("store-B's product-1:", store.get("store-B", "product-1"))
    print("Isolation holds despite the identical key:", store.get("store-A", "product-1") != store.get("store-B", "product-1"))

    # Per-tenant rate limiting: tenant A's own bucket holds only 3 tokens.
    limiter = TenantRateLimiter(3)

    print("Tenant A request 1:", limiter.allow_request("store-A"))
    print("Tenant A request 2:", limiter.allow_request("store-A"))
    print("Tenant A request 3:", limiter.allow_request("store-A"))
    print("Tenant A request 4 (should be throttled, quota exhausted):", limiter.allow_request("store-A"))

    # Tenant B, a completely unrelated tenant, is entirely unaffected by A's exhausted quota.
    print("Tenant B request, despite A being throttled (should still succeed):", limiter.allow_request("store-B"))


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <map>
#include <string>
using namespace std;

// A data store whose access is always scoped by tenant id, making two
// different tenants' identical keys fully independent of each other.
class TenantScopedStore {
public:
    void put(const string& tenantId, const string& key, const string& value) {
        dataByTenant[tenantId][key] = value;
    }

    string get(const string& tenantId, const string& key) {
        auto tenantIt = dataByTenant.find(tenantId);
        if (tenantIt == dataByTenant.end()) return ""; // can never see another tenant's data, even for the same key
        auto keyIt = tenantIt->second.find(key);
        return (keyIt != tenantIt->second.end()) ? keyIt->second : "";
    }

private:
    map<string, map<string, string>> dataByTenant; // tenantId -> (key -> value)
};

// Enforces an independent request quota per tenant, so one tenant's
// exhausted quota has zero effect on any other, unrelated tenant's own quota.
class TenantRateLimiter {
public:
    TenantRateLimiter(int capacityPerTenant) : capacityPerTenant(capacityPerTenant) {}

    bool allowRequest(const string& tenantId) {
        if (remainingByTenant.find(tenantId) == remainingByTenant.end()) {
            remainingByTenant[tenantId] = capacityPerTenant; // each tenant starts with its own full quota
        }
        if (remainingByTenant[tenantId] <= 0) {
            return false; // this tenant's own quota is exhausted
        }
        remainingByTenant[tenantId]--;
        return true;
    }

private:
    int capacityPerTenant;
    map<string, int> remainingByTenant; // tenantId -> tokens remaining
};

int main() {
    TenantScopedStore store;

    // Two different tenants store completely different data under the exact same key.
    store.put("store-A", "product-1", "Red Shoes, $50");
    store.put("store-B", "product-1", "Blue Shirt, $30");

    cout << "store-A's product-1: " << store.get("store-A", "product-1") << endl;
    cout << "store-B's product-1: " << store.get("store-B", "product-1") << endl;
    cout << "Isolation holds despite the identical key: " << (store.get("store-A", "product-1") != store.get("store-B", "product-1") ? "true" : "false") << endl;

    // Per-tenant rate limiting: tenant A's own bucket holds only 3 tokens.
    TenantRateLimiter limiter(3);

    cout << "Tenant A request 1: " << (limiter.allowRequest("store-A") ? "true" : "false") << endl;
    cout << "Tenant A request 2: " << (limiter.allowRequest("store-A") ? "true" : "false") << endl;
    cout << "Tenant A request 3: " << (limiter.allowRequest("store-A") ? "true" : "false") << endl;
    cout << "Tenant A request 4 (should be throttled, quota exhausted): " << (limiter.allowRequest("store-A") ? "true" : "false") << endl;

    // Tenant B, a completely unrelated tenant, is entirely unaffected by A's exhausted quota.
    cout << "Tenant B request, despite A being throttled (should still succeed): " << (limiter.allowRequest("store-B") ? "true" : "false") << endl;

    return 0;
}
```

---

## Deliverables Recap

- Architecture: a tenant resolver mapping custom domains to exact tenants, a store service with structurally tenant-scoped data access, and per-tenant rate limiting containing any one tenant's traffic spike to itself.
- Capacity: millions of independent merchant stores, extremely uneven traffic across them, and individual stores routinely experiencing sudden traffic spikes.
- The core techniques: structural, per-query tenant-scoped data isolation and independent per-tenant resource quotas, both worked through with a real, verified implementation in Java, Python, and C++.
- Database: every tenant-owned table carrying a mandatory tenant id, partitioned by tenant for both efficiency and isolation.
- End-to-end workflows: a normal tenant-scoped request flow and a noisy-neighbor isolation flow, both traced as sequence diagrams.
- Consistency: strongly consistent, strictly isolated per-tenant data, paired with eventually consistent, periodically computed platform-wide analytics.
- Trade-offs: shared infrastructure with structural tenant scoping versus a fully separate database per tenant versus no explicit scoping at all, compared directly on isolation strength and infrastructure efficiency at scale.
