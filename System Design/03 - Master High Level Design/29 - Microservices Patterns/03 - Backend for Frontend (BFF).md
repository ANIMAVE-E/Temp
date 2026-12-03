# Backend for Frontend (BFF)

*Master High Level Design › Microservices Patterns*

Source: https://algorithmxlr8.io/hld/backend-for-frontend

Think about how you explain your job to three different people: your five year old niece, your grandmother on a phone call, and a recruiter in an interview.

You would not read the same paragraph to all three. Your niece gets one line about helping computers talk to each other. Your grandmother gets a patient version with almost no jargon. The recruiter gets specifics, tools, and outcomes.

Same underlying facts. Three completely different shapes of the answer, tailored to whoever is actually listening.

**Backend for Frontend** applies that exact same instinct to APIs. A mobile app, a web app, and a smart TV app are all asking about the same data, but each one needs it shaped very differently.

> A BFF is a dedicated backend built for one client type, or a small group of similar clients, that shapes and aggregates data exactly the way that client needs it. Nothing more, nothing less.

---

## 1. Introduction

This lesson walks through why a single generic API eventually strains under very different clients, what a BFF actually is, how it differs from an API gateway, why teams adopt it, what it costs, and how you would actually build one.

---

### 1.1 The One Size Fits All Problem

Say you run a product with a mobile app, a web app, and a smart TV app. The obvious starting point is one API that all three clients call.

![One generic API sending the same response shape to mobile, web, and TV clients](../images/backend-for-frontend/1785396526045-801065990.png)

That works fine on day one. Then the mobile team complains the payload is too heavy for a spotty connection. The web team wants ten more fields the API does not return. The TV team needs the data grouped completely differently for a ten foot remote control interface.

You end up with one endpoint trying to be everything to everyone. It is either bloated for the simplest client or too sparse for the richest one. Usually both, depending on which team you ask that week.

> **Watch out for this**
> 
> Teams often patch the one size fits all problem by adding query parameters like fields=name,avatar so clients can pick what they need. It works for a while, then the endpoint turns into a maze of optional parameters nobody fully understands anymore.

---

### 1.2 What Different Clients Actually Need

- **Mobile app** small screen, limited bandwidth, battery to protect, wants a lean payload and as few round trips as possible.
- **Web app** bigger screen, usually a stronger connection, can happily render a richer, more complete response.
- **Smart TV app** ten foot interface, different navigation model, often needs the same data grouped in a completely different shape.

None of these clients are wrong to want what they want. The problem is expecting one generic response to satisfy all three at once.

---

## 2. What Is A Backend For Frontend

A Backend for Frontend, usually shortened to BFF, is a backend layer built specifically for one client type instead of one generic API trying to serve everyone.

---

### 2.1 The Core Idea

Instead of one API in the middle, you build a dedicated backend per client type, or per small group of similar clients. Each BFF talks to the same underlying backend services, but shapes and aggregates the response exactly the way its one client needs.

![Mobile, web, and TV clients each talking to their own dedicated BFF, which all call shared backend services](../images/backend-for-frontend/1785396526045-545443409.png)

The mobile BFF returns a lean payload. The web BFF returns a fuller one. The TV BFF groups things by whatever layout the TV app actually renders. Same backend services underneath, three very different front doors.

---

### 2.2 BFF vs API Gateway

It is easy to mix these two up, so it is worth being precise. An API gateway is one shared entry point in front of your services, handling cross cutting concerns like routing, authentication, rate limiting, and TLS termination for every client at once.

A BFF is client specific. It owns the response shaping and aggregation logic for its one client, not generic plumbing for all of them.

![API gateway handling shared routing and auth versus a BFF handling client specific shaping and aggregation](../images/backend-for-frontend/1785396526046-809443538.png)

| Aspect | API Gateway | BFF |
|---|---|---|
| Who it serves | Every client at once | One client type, or a small similar group |
| Owns response shaping | Rarely, mostly pass through | Yes, that is its entire job |
| Typical responsibilities | Routing, auth, rate limiting, TLS | Aggregation, formatting, trimming fields |
| Changes when a client changes | No, stays generic | Yes, it evolves with that client |

> **Common mix up**
> 
> People use gateway and BFF interchangeably in conversation, but they solve different problems. A gateway can absolutely sit in front of your BFFs too. The two are not competitors, they usually work together.

---

## 3. Why Teams Adopt BFFs

The pattern is not adopted for its own sake. It shows up because of two very practical pressures: what different clients need technically, and how frontend teams want to work.

---

### 3.1 Mobile Wants Less, Web Wants More

A mobile client on a shaky connection cares about payload size and round trip count in a way a web client on broadband simply does not. Fewer, smaller requests translate directly into a faster, less battery draining experience.

![Mobile BFF producing a lean payload next to a web BFF producing a richer payload](../images/backend-for-frontend/1785396526046-829639979.png)

A generic API tuned for mobile ends up starving the web client of detail. Tuned for web, it ends up too heavy for mobile. A BFF per client sidesteps the whole argument, each one is tuned for exactly one audience.

---

### 3.2 Frontend Teams Owning Their Own Backend

The second reason is organizational, not technical. When the mobile team owns their own BFF, they are not stuck waiting in a queue behind a shared backend team every time they need a small response tweak.

![Mobile team owning and independently deploying its own mobile BFF](../images/backend-for-frontend/1785396526046-425740655.png)

They can change the shape of their own aggregation layer, ship it, and move on. That kind of autonomy is a big part of why this pattern spread through mobile heavy organizations.

> **Autonomy is not free**
> 
> Owning your own BFF means the mobile team can ship faster, but someone still needs to own the shared backend services underneath. Autonomy at the edge does not remove the need for coordination at the core.

---

## 4. The Cost Of Going This Route

None of this is free. Every BFF is another service that needs to be built, deployed, monitored, and kept alive. What used to be one API is now three or four smaller ones.

![Mobile, web, and TV BFFs each independently reimplementing similar aggregation logic](../images/backend-for-frontend/1785396526047-225412071.png)

The sneakier cost is duplicated logic. If the mobile BFF and the web BFF both compute the same discount total or the same order status mapping, that logic tends to drift apart the moment one team fixes a bug the other never hears about.

| Pros | Cons |
|---|---|
| Each client gets a payload shaped exactly for it | More services to build, deploy, and monitor |
| Frontend teams move faster without waiting on a shared backend team | Aggregation logic can get duplicated across BFFs if you are not careful |
| Backend services stay generic and reusable | Extra network hop between the BFF and downstream services |
| Mobile clients get fewer round trips and smaller payloads | Someone still has to own consistency across all the BFFs |

> **Keep the aggregation logic shared**
> 
> If your mobile BFF and web BFF both compute a discount total the same way, pull that calculation into a shared internal library or a shared service. Otherwise the two will quietly drift apart the first time someone fixes a bug in only one of them.

---

## 5. A Worked Example: Mobile BFF vs Web BFF

> 🧪 **The Scenario**
> 
> An e-commerce app has a Profile Service, an Orders Service, and a Recommendation Service. A mobile BFF and a web BFF both need to build a home screen from the same three services, but the two home screens look nothing alike.

![Mobile BFF calling profile, orders, and recommendation services and combining them into one response](../images/backend-for-frontend/1785396526047-346639520.png)

---

### 5.1 The Mobile BFF Response

The mobile home screen shows a small avatar, the last order status, and a couple of recommended products. So the mobile BFF only pulls exactly that, nothing else.

**json**

```json
{
  "user": { "name": "Priya", "avatar": "https://cdn.example.com/avatar.jpg" },
  "recentOrders": [
    { "id": "ORD123", "status": "delivered", "total": 899 }
  ],
  "recommendations": [
    { "id": "P456", "title": "Wireless Earbuds", "price": 1499 }
  ]
}
```

---

### 5.2 The Web BFF Response

The web home screen has room for a full order history table, invoice links, and reviewer ratings next to each recommendation. The web BFF pulls the same three services, but keeps far more of what they return.

**json**

```json
{
  "user": {
    "name": "Priya",
    "avatar": "https://cdn.example.com/avatar.jpg",
    "email": "priya@example.com",
    "memberSince": "2021-03-14",
    "loyaltyTier": "Gold"
  },
  "recentOrders": [
    {
      "id": "ORD123",
      "status": "delivered",
      "total": 899,
      "items": [{ "sku": "SKU1", "name": "Bluetooth Speaker", "qty": 1, "price": 899 }],
      "invoiceUrl": "https://cdn.example.com/invoice.pdf"
    }
  ],
  "recommendations": [
    { "id": "P456", "title": "Wireless Earbuds", "price": 1499, "rating": 4.5, "reviewsCount": 812 }
  ]
}
```

Same three backend services, two genuinely different shapes. Neither client is compromising for the other.

---

## 6. Building A Mobile BFF Aggregation Handler

Here is roughly what the mobile BFF route for that home screen looks like in practice. It calls all three services in parallel, then shapes the combined result into the lean payload the mobile app expects.

![Mobile app sending a request through the mobile BFF, which fans out to backend services and returns a shaped response](../images/backend-for-frontend/1785396526047-790704569.png)

**javascript**

```javascript
// mobile-bff/routes/home.js
const express = require('express');
const router = express.Router();

const profileService = require('../clients/profileService');
const ordersService = require('../clients/ordersService');
const recommendationService = require('../clients/recommendationService');

router.get('/home', async (req, res) => {
  const userId = req.user.id;

  const [profileResult, ordersResult, recsResult] = await Promise.allSettled([
    profileService.getProfile(userId),
    ordersService.getRecentOrders(userId, { limit: 3 }),
    recommendationService.getRecommendations(userId, { limit: 5 }),
  ]);

  const profile = profileResult.status === 'fulfilled' ? profileResult.value : null;
  const orders = ordersResult.status === 'fulfilled' ? ordersResult.value : [];
  const recommendations = recsResult.status === 'fulfilled' ? recsResult.value : [];

  res.json({
    user: profile ? { name: profile.name, avatar: profile.avatarUrl } : null,
    recentOrders: orders.map(o => ({ id: o.id, status: o.status, total: o.total })),
    recommendations: recommendations.map(r => ({ id: r.id, title: r.title, price: r.price })),
  });
});

module.exports = router;
```

> **Do not let one slow service block everything**
> 
> Promise.allSettled matters here. If the recommendation service is having a bad day, the mobile home screen should still show the profile and orders, just without recommendations, instead of failing the whole request.

---

### 6.1 What To Watch Out For

- **Partial failures** one downstream service being slow or down should not take down the whole response.
- **Timeout budgets** give every downstream call a deadline so one dependency cannot stall the entire BFF.
- **Versioning** a mobile BFF changes at the pace of app store releases, which is slower than your backend. Plan for it.
- **Over aggregation** do not stuff every possible field into the response just because you can. Keep it scoped to what that screen actually needs.

> **Set a timeout budget**
> 
> Give each downstream call in your BFF an explicit timeout. A BFF that waits forever on one slow dependency turns a fast client experience into a slow one for no reason.

---

## 7. Real World Usage

This is not a theoretical pattern. It grew out of real teams hitting the exact one size fits all wall described earlier.

---

### 7.1 Netflix And The Origin Of BFF

Netflix is usually credited as the origin story. Their streaming app runs on an enormous range of devices, phones, game consoles, smart TVs, set top boxes, each with wildly different screen sizes, input methods, and network conditions.

![Netflix facing hundreds of device types, leading to one BFF per device family and the BFF pattern being named](../images/backend-for-frontend/1785396526047-75751127.png)

One generic API for all of that quickly became unworkable. Netflix engineering moved toward a backend layer per device family, which is essentially the BFF pattern before the term even existed.

---

### 7.2 Who Else Uses This Pattern

- **Netflix** hundreds of device types, from game consoles to smart TVs to phones, each with its own backend layer.
- **SoundCloud** engineers there are often credited with popularizing the term Backend for Frontend.
- **Most mobile heavy consumer apps** any product with separate iOS, Android, and web teams shipping independently tends to land on some version of this pattern eventually.

---

## 8. The Interview Angle

BFF is a strong answer whenever an interviewer asks how you would serve very different client types well without compromising all of them equally.

> I would put a Backend for Frontend in front of each major client type. Mobile gets a lean, aggregated payload built for its constraints, web gets the richer shape it can afford, and neither client is compromising for the other.

- Name the actual problem first: one generic API cannot serve wildly different clients well without compromise.
- Describe the core idea: a dedicated backend per client type that owns shaping and aggregation.
- Be upfront about the cost: more services, more deploys, and a real risk of duplicated logic.
- Mention it is not a replacement for a gateway, the two often coexist.

---

## 9. Summary: When BFF Pays Off

A BFF is not the default choice. It earns its keep specifically when client needs have genuinely diverged, not just because the pattern sounds impressive in a design doc.

![Decision diagram: very different clients lead to a BFF per client, otherwise a shared gateway is enough](../images/backend-for-frontend/1785396526048-319124882.png)

![Overall architecture with mobile and web BFFs both calling shared backend services](../images/backend-for-frontend/1785396526931-521483037.png)

- Clients need meaningfully different response shapes, not just different colors and fonts.
- One frontend team is blocked waiting on a shared backend team for changes only that client needs.
- You can justify the operational cost of another service to run and monitor.

> **Do not reach for this by default**
> 
> If your clients are all reasonably similar, a BFF is extra operational weight for no real benefit. Reach for it when the shape of what mobile, web, and other clients need has genuinely diverged, not just because it sounds like a sophisticated pattern.
