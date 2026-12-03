# Strangler Fig Pattern

*Master High Level Design › Microservices Patterns*

Source: https://algorithmxlr8.io/hld/strangler-fig-pattern

There is a real plant called the strangler fig. Its seed lands in the crown of a host tree, usually dropped there by a bird. It sends roots down around the trunk, wraps tighter every year, and slowly blocks the host from getting light and water.

Eventually the host tree dies and rots away inside, and the fig is left standing on its own, holding the exact shape of a tree that no longer exists. It is a genuinely strange, slightly eerie thing to see in a rainforest.

![A fig seed grows roots around a host tree until the host dies and the fig stands alone](../images/strangler-fig-pattern/1785396317279-232841391.png)

Software engineers borrowed this image for one of the most useful migration strategies there is: replacing a giant old monolith with new services, gradually, without ever taking the whole system down for a risky rewrite.

---

## 1. Introduction

Every large engineering org eventually inherits a monolith that has grown past the point anyone enjoys working in it. Deploys are scary, the codebase is tangled, and every team wants to move to microservices. The question is never whether to modernize it, it is how to do that without breaking the business while you do.

---

### 1.1 The Strangler Fig Plant

The strangler fig, genus Ficus, does not kill its host quickly or violently. It grows patiently, year after year, adding roots and branches around the host tree while the host keeps standing and keeps functioning, for a while.

By the time the host tree finally gives out and decays, the fig has already built its own independent structure around it. Nothing dramatic happens on the day the host dies, because the fig was never depending on that single moment to survive.

> **Where the name comes from**
> 
> Martin Fowler popularized the term for software around 2004, explicitly naming it after this plant because the migration pattern mirrors it so closely: build alongside, take over gradually, remove the original only once it is truly empty.

---

### 1.2 From Plant To Pattern

In software, the strangler fig pattern means building new services around an existing monolith, one small piece of functionality at a time, and gradually routing traffic away from the monolith and into those new services.

The monolith keeps running the whole time. Nothing about it changes on day one. It just slowly does less and less, until one day it does nothing at all, and you can finally turn it off.

---

## 2. The Core Idea

At the center of this pattern sits a simple decision made on every single request: should this go to the old system, or the new one? Something has to make that call, and that something sits in front of both.

![A routing layer sends most traffic to the old monolith and a smaller slice to a new service](../images/strangler-fig-pattern/1785396317280-397697980.png)

---

### 2.1 Growing The New Service Alongside The Old

You pick one piece of functionality, say the search feature, and you build a brand new, independent service that does just that one thing well. It gets its own codebase, its own deploy pipeline, maybe its own database.

Crucially, the monolith still has its own version of search running too. Both exist at the same time. Nobody has deleted anything yet.

- The new service is small, focused, and easy to reason about, unlike the sprawling monolith it is replacing.
- It can be built with a different language, framework, or data store if that genuinely makes sense for that piece.
- It ships independently, on its own schedule, without waiting on the rest of the monolith's release cycle.

---

### 2.2 The Traffic Slice Grows Over Time

You do not flip every user over to the new service on day one. You start small, maybe five percent of search requests, watch it hold up under real traffic, then grow that slice. Thirty percent, then seventy, then everything.

![The share of traffic sent to the new service grows in stages from five percent to one hundred percent](../images/strangler-fig-pattern/1785396317280-801428029.png)

Each stage is reversible. If the new service falls over at thirty percent, you dial it back to zero and the monolith absorbs the load again, because it never stopped being able to.

---

## 3. Why Not Just Rewrite From Scratch

The obvious alternative is to just stop, freeze the monolith, and spend six months building its replacement from a clean slate. Plenty of teams have tried exactly that. It rarely goes the way anyone hoped.

---

### 3.1 The Big Bang Rewrite Risk

A full rewrite means months, sometimes years, of engineering effort before a single new feature reaches a real user. Meanwhile the business still needs the old system maintained, bugs fixed, compliance changes shipped, so you are effectively paying for two systems and getting value from only one.

![A big bang rewrite builds silently toward one risky cutover, while a strangler migration ships small safe slices continuously](../images/strangler-fig-pattern/1785396317280-990514914.png)

> **The graveyard of rewrites**
> 
> Plenty of famous rewrite projects were quietly cancelled after burning a year or more of engineering time, because priorities shifted, key people left, or the new system simply never quite caught up to everything the old one already did.

---

### 3.2 Strangling Versus Rewriting

The strangler approach trades a single huge bet for a series of small, cheap ones. Every slice you cut over is a real, shippable unit of value, and every slice you have not started yet is still running safely on the monolith.

| Pros | Cons |
|---|---|
| Ships incremental value the whole way through | Takes real calendar time, there is no shortcut to done |
| Each slice is small enough to test and roll back safely | Requires two systems to coexist and stay correct together |
| The business never has to freeze the old system | Needs a routing layer that adds its own moving parts |
| Failure is contained to one slice, not the whole project | Easy to lose momentum and stall halfway through |

---

## 4. The Mechanics: A Routing Layer

None of this works without something sitting in front of both systems, deciding on every request whether it goes to the old monolith or the new service. That something is usually a proxy, or the API gateway you already have.

![A routing layer checks a rule for each incoming request and forwards it to either the new service or the old monolith](../images/strangler-fig-pattern/1785396317282-775654431.png)

---

### 4.1 Feature Flags And Routing Rules

The routing decision is usually driven by a rule, and the simplest kind of rule is the URL path itself. Requests to slash search go to the new service, everything else still goes to the monolith. That alone gets you a long way.

For finer control, teams reach for feature flags. A flag can route by user id, by account tier, or by a random percentage bucket, which is exactly how you get that gradual five percent, thirty percent, seventy percent rollout.

![A feature flag check decides per request whether traffic goes to the new service or the old monolith](../images/strangler-fig-pattern/1785396317282-609682995.png)

---

### 4.2 Implementation: A Simple Router

You do not need anything fancy to start. Here is a small routing layer that decides, per request, whether to forward to the monolith or the new service, based on a path prefix and a rollout percentage.

**javascript**

```javascript
function routeRequest(req) {
  const routingRules = {
    '/api/search': { target: 'new-search-service', rolloutPercent: 30 },
    '/api/checkout': { target: 'new-checkout-service', rolloutPercent: 100 }
  };

  for (const prefix of Object.keys(routingRules)) {
    if (req.path.startsWith(prefix)) {
      const rule = routingRules[prefix];
      const bucket = hashToPercent(req.userId);
      if (bucket < rule.rolloutPercent) {
        return forwardTo(rule.target, req);
      }
      break;
    }
  }
  return forwardTo('legacy-monolith', req);
}

function hashToPercent(userId) {
  let hash = 0;
  for (const char of String(userId)) hash = (hash * 31 + char.charCodeAt(0)) % 100;
  return hash;
}
```

**java**

```java
import java.util.LinkedHashMap;
import java.util.Map;

class RoutingRule {
    String target;
    int rolloutPercent;

    RoutingRule(String target, int rolloutPercent) {
        this.target = target;
        this.rolloutPercent = rolloutPercent;
    }
}

class Router {
    private final Map<String, RoutingRule> routingRules = new LinkedHashMap<>();

    Router() {
        routingRules.put("/api/search", new RoutingRule("new-search-service", 30));
        routingRules.put("/api/checkout", new RoutingRule("new-checkout-service", 100));
    }

    String routeRequest(String path, String userId) {
        for (Map.Entry<String, RoutingRule> entry : routingRules.entrySet()) {
            String prefix = entry.getKey();
            if (path.startsWith(prefix)) {
                RoutingRule rule = entry.getValue();
                int bucket = hashToPercent(userId);
                if (bucket < rule.rolloutPercent) {
                    return forwardTo(rule.target, path);
                }
                break;
            }
        }
        return forwardTo("legacy-monolith", path);
    }

    private int hashToPercent(String userId) {
        int hash = 0;
        for (char c : userId.toCharArray()) {
            hash = (hash * 31 + c) % 100;
        }
        return hash;
    }

    private String forwardTo(String target, String path) {
        return "Forwarded " + path + " -> " + target;
    }
}

public class Main {
    public static void main(String[] args) {
        Router router = new Router();
        System.out.println(router.routeRequest("/api/search", "user-42"));
        System.out.println(router.routeRequest("/api/checkout", "user-42"));
        System.out.println(router.routeRequest("/api/legacy-report", "user-42"));
    }
}
```

**python**

```python
class RoutingRule:
    def __init__(self, target, rollout_percent):
        self.target = target
        self.rollout_percent = rollout_percent


class Router:
    def __init__(self):
        self.routing_rules = {
            "/api/search": RoutingRule("new-search-service", 30),
            "/api/checkout": RoutingRule("new-checkout-service", 100),
        }

    def route_request(self, path, user_id):
        for prefix, rule in self.routing_rules.items():
            if path.startswith(prefix):
                bucket = self._hash_to_percent(user_id)
                if bucket < rule.rollout_percent:
                    return self._forward_to(rule.target, path)
                break
        return self._forward_to("legacy-monolith", path)

    @staticmethod
    def _hash_to_percent(user_id):
        hash_value = 0
        for char in str(user_id):
            hash_value = (hash_value * 31 + ord(char)) % 100
        return hash_value

    @staticmethod
    def _forward_to(target, path):
        return f"Forwarded {path} -> {target}"


if __name__ == "__main__":
    router = Router()
    print(router.route_request("/api/search", "user-42"))
    print(router.route_request("/api/checkout", "user-42"))
    print(router.route_request("/api/legacy-report", "user-42"))
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <map>

class RoutingRule {
public:
    std::string target;
    int rolloutPercent;

    RoutingRule() : rolloutPercent(0) {}
    RoutingRule(std::string target, int rolloutPercent)
        : target(std::move(target)), rolloutPercent(rolloutPercent) {}
};

class Router {
private:
    std::map<std::string, RoutingRule> routingRules;

    static int hashToPercent(const std::string& userId) {
        int hash = 0;
        for (char c : userId) {
            hash = (hash * 31 + static_cast<int>(c)) % 100;
        }
        return hash;
    }

    static std::string forwardTo(const std::string& target, const std::string& path) {
        return "Forwarded " + path + " -> " + target;
    }

public:
    Router() {
        routingRules["/api/search"] = RoutingRule("new-search-service", 30);
        routingRules["/api/checkout"] = RoutingRule("new-checkout-service", 100);
    }

    std::string routeRequest(const std::string& path, const std::string& userId) {
        for (const auto& entry : routingRules) {
            const std::string& prefix = entry.first;
            if (path.compare(0, prefix.size(), prefix) == 0) {
                int bucket = hashToPercent(userId);
                if (bucket < entry.second.rolloutPercent) {
                    return forwardTo(entry.second.target, path);
                }
                break;
            }
        }
        return forwardTo("legacy-monolith", path);
    }
};

int main() {
    Router router;
    std::cout << router.routeRequest("/api/search", "user-42") << std::endl;
    std::cout << router.routeRequest("/api/checkout", "user-42") << std::endl;
    std::cout << router.routeRequest("/api/legacy-report", "user-42") << std::endl;
    return 0;
}
```

> **Keep the router dumb**
> 
> The routing layer should only make forwarding decisions, never business logic. The moment it starts transforming data or making decisions about the request itself, you have built a second monolith by accident.

---

## 5. Worked Example: Migrating An E-commerce Monolith

Picture a mid sized online store, one big monolith handling catalog browsing, checkout, and order history, all sharing the same codebase and the same database for years. It works, but every deploy touches all of it, and every team is scared to change anything.

---

### 5.1 Step One: Checkout Goes First

The team picks checkout to migrate first, since it is the most business critical and the most painful part of the monolith to change safely. A new checkout service is built independently, with its own database for orders in progress.

![Checkout traffic goes to a new service while catalog and orders still run on the old monolith](../images/strangler-fig-pattern/1785396317283-420974158.png)

The routing layer sends checkout traffic to the new service, starting small and growing over a few weeks, while catalog and order history keep running entirely on the monolith, untouched.

---

### 5.2 Step Two: Catalog Follows

Once checkout is fully cut over and stable, the team moves on to catalog. It gets its own service too, with product data replicated or migrated into a store built for fast reads.

![Catalog is migrated next and joins checkout on the new services, while orders remains on the monolith](../images/strangler-fig-pattern/1785396317283-193922970.png)

Two slices are now off the monolith. Orders is the only piece still living in the original codebase, and the monolith's job has already shrunk by two thirds.

---

### 5.3 Step Three: Orders, Then The Rest

Orders gets the same treatment: a new service, a gradual traffic shift, careful validation against the old behavior before fully cutting over. There is nothing special about it being last, it is simply the last remaining piece.

---

### 5.4 Decommissioning The Monolith

Once every feature the monolith used to serve is fully handled by a new service, and one hundred percent of traffic has been routed away for a comfortable amount of time, the monolith is finally, genuinely safe to turn off.

![Once checkout, catalog, and orders all run as new services, the original monolith is decommissioned](../images/strangler-fig-pattern/1785396320443-950835068.png)

> The host tree does not get chopped down. By the time you remove it, it was already dead inside.

---

## 6. The Real Challenges

None of this is free. Running two systems side by side for months, sometimes years, brings its own real problems, and pretending otherwise is how migrations quietly stall.

---

### 6.1 Keeping Data In Sync

While checkout is split between old and new, an order placed through the new service still needs to show up in the monolith's order history, and vice versa, at least until every consumer of that data has also moved.

![A sync job keeps the old monolith database and the new service database consistent during the transition](../images/strangler-fig-pattern/1785396320445-182638874.png)

> **Dual writes are risky**
> 
> Writing to both databases at once sounds simple but introduces its own failure mode: what happens when one write succeeds and the other fails. Many teams use a sync job or change data capture instead of writing to both places directly from the request path.

---

### 6.2 Routing Logic Complexity

Every new rule, every new percentage rollout, every new exception for a specific customer segment adds a bit more complexity to the routing layer. Left unmanaged, the router itself can slowly turn into a tangled mess nobody fully understands, the exact problem you were trying to escape.

Keeping routing rules simple, well tested, and reviewed like real code, not scattered configuration nobody owns, keeps this from getting out of hand.

---

### 6.3 The Half Strangled Trap

The most common way these migrations fail is not a technical failure at all. It is momentum. Checkout and catalog get migrated, everyone feels good about the progress, and then orders sits at forty percent traffic for two years because nobody prioritizes finishing it.

> **Half strangled forever**
> 
> A monolith that is seventy percent replaced still needs to be fully maintained, monitored, and understood, because that remaining thirty percent still runs production traffic. You get none of the simplicity benefits until the very last piece is actually gone.

---

## 7. Real World Usage

This is not a theoretical pattern. It is one of the most common ways real companies actually get off an aging monolith, precisely because it lets the business keep shipping while engineering modernizes underneath it.

- Large e-commerce and fintech platforms use it to peel critical flows like payments and checkout off a legacy core, one flow at a time.
- Companies migrating between cloud providers or data centers often strangle traffic over gradually rather than cutting over all at once.
- It shows up constantly in "monolith to microservices" migration writeups from engineering teams at established companies, precisely because the big bang alternative kept failing them.

---

## 8. The Interview Angle

If an interviewer asks how you would safely migrate a large legacy system to a new architecture, reaching for a full rewrite is usually the wrong answer, and reaching for the strangler fig pattern is usually a strong one.

---

### 8.1 How To Frame The Answer

Name the pattern, explain the routing layer that decides old versus new per request, and walk through picking one low risk slice first, growing traffic to it gradually, and only decommissioning the old system once nothing depends on it anymore.

> 🧪 **A strong interview answer**
> 
> I would not rewrite the whole system at once, that is a high risk bet with no incremental payoff. Instead I would put a routing layer in front of the monolith, pick one well isolated piece of functionality to rebuild as a new service, and shift traffic to it gradually using a feature flag, watching error rates the whole way. Once that slice is fully migrated and stable, I would repeat it for the next piece, and only remove the monolith once every piece of functionality has a home elsewhere.

---

### 8.2 The Full Migration Timeline

Zooming out, the whole migration looks like a steady march: start fully on the monolith, strangle one slice at a time, and end with the monolith gone entirely.

![The full migration timeline moves from all monolith through each strangled slice to the monolith being decommissioned](../images/strangler-fig-pattern/1785396320446-115066618.png)

---

## 9. Key Takeaways

- The pattern is named after a real plant that grows around a host tree and slowly replaces it, exactly the shape of this migration.
- A routing layer decides per request whether traffic goes to the old monolith or a new service, usually driven by path rules or feature flags.
- Traffic to the new service grows gradually, in reversible stages, instead of one risky cutover.
- It beats a big bang rewrite because every slice ships real value and every failure is contained to one small piece.
- The two hardest parts are keeping data in sync across both systems, and actually finishing instead of stalling half migrated.
- It is a genuinely common real world strategy, and a strong, concrete answer to "how would you migrate this legacy system safely" in an interview.
