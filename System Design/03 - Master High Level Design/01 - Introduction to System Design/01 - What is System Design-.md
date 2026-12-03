# What is System Design?

*Master High Level Design › Introduction to System Design*

Source: https://algorithmxlr8.io/hld/what-is-system-design

Every time you book a cab on Uber, search videos on YouTube, order food on Zomato, or send a message on WhatsApp something extraordinary is happening underneath that simple tap on your screen.

**Millions of users doing the same thing at the same time**. Data flying across servers in different countries. **Payments processing in milliseconds**. Notifications arriving before you even put your phone down.

![](../images/what-is-system-design/1786948662570-742316937.png)

It all feels instant. It all feels magical. But none of it is accidental.

Someone designed it that way. And that is exactly what System Design is all about.

---

## 1. What Is System Design?

System Design is the art of making the right trade-offs before a single line of code is written.

It is about **figuring** out how all the pieces of a system fit together what components are needed, how they communicate, how they handle failure, and how they scale when a thousand users become a million.

It is not about syntax or algorithms. It operates at a higher level balancing what the system needs to do with how well it needs to do it. Fast enough, reliable enough, cheap enough, scalable enough.

![](../images/what-is-system-design/1786948985636-862189534.png)

*Get these decisions right early and everything that follows gets easier. *  
*Get them wrong and no amount of clean code will save you.*

---

## 2. City Planning

Imagine you are a city planner tasked with building a brand new city from scratch.

You do not start by building roads. You start by asking the right questions:

- How many people will live here?
- Where will the hospitals, schools, and markets go?
- How will traffic flow during peak hours?
- What happens if the power grid goes down?

**After gathering requirements**, you create a master plan deciding where things go, how they connect, and how services reach everyone. Every choice affects others, so you must think carefully about trade-offs.

You also plan for growth and failures. The system should handle more users in the future and keep working even when things `break`.

That’s system design. Just like a city planner, you’re thinking through decisions first. In software, these big decisions come before writing a single line of code.

---

## 3. What System Design Covers

**Architecture** How is the whole system structured? Is it one big application or dozens of small independent services? This one decision shapes everything else that follows.

**Components** What are the actual building blocks? You need databases to store data, servers to handle requests, caches to make things fast, and queues to pass messages around. Every piece has a job.

**Communication** How do all these pieces talk to each other? Two services need a common language REST, gRPC, or events. Without clear communication, the whole system falls apart.

**Data** Where does data live, who can access it, and how do you keep it correct when a thousand things are happening at the same time? This is where most systems quietly `break`.

---

## 4. 10 Big Questions of System Design

Every system design problem, no matter how complex, comes down to answering these **10 questions.**

**1. Scalability** What happens when your app goes from 100 users to 10 million? Can it handle the load or will it fall apart?

**2. Latency and Performance** How fast does the system respond? Nobody waits more than a few seconds. Speed is not a luxury, it is a requirement.

**3. Communication** How do different parts of the system talk to each other? Two services that cannot communicate cleanly will cause chaos.

**4. Data Management** Where does data live? How is it stored, retrieved, and kept accurate when thousands of things are happening at once?

**5. Fault Tolerance** What happens when something crashes? Because something always will. A good system survives failure gracefully.

**6. Security** How do you keep bad actors out? Unauthorized access, data breaches, and attacks are real threats that need real answers.

**7. Maintainability** Can your team understand, debug, and extend the system six months from now? Code that nobody can maintain is a ticking time bomb.

**8. Cost Efficiency** Can you build something fast and reliable without burning through your entire budget? Performance and cost always pull in opposite directions.

**9. Observability** When something goes wrong at 3am, can you figure out what happened? Logging, monitoring, and alerts are not optional.

**10. Compliance and Privacy** Are you following the rules? GDPR, HIPAA, and data privacy laws are not suggestions. Getting this wrong has serious consequences.

---

## 5. Key Components of a System

![Key components of a system](../images/what-is-system-design/1786000063268-299672994.png)

**Client / Frontend** This is what the user actually sees and touches. The mobile app, the website, the screen in front of you. It collects your input, displays information, and sends your requests to the backend.

**Server / Backend** This is the brain of the system. When you place an order or send a message, the backend receives that request, figures out what to do with it, talks to the database, and sends a response back. All the real work happens here.

**Database / Storage** This is where all the data lives. User profiles, orders, messages, payments everything gets stored here. Some systems use SQL databases, some use NoSQL, some use both depending on what the data looks like.

**Networking Layer** This is the glue that connects everything. Load balancers distribute traffic so no single server gets overwhelmed. APIs define how components talk to each other. Protocols make sure messages arrive correctly and reliably.

**Third Party Services** No system builds everything from scratch. Stripe handles payments, Twilio sends SMS messages, Firebase handles authentication, and AWS stores files. These external services plug into your system and add capabilities without you having to build them yourself.

---

## 6. The Process of System Design

Designing a system is not one-size-fits-all. It’s a step-by-step process:

- **Understand the requirements** Clarify what needs to be built and the constraints.
- **Define high-level architecture**  Identify main components and how they interact.
- **Design core components** Decide databases, APIs, services, and data flow.
- **Consider scalability & reliability** Plan for load, failures, and performance.
- **Finalize the blueprint** Refine the design with trade-offs and optimizations.

> In short: understand → design → refine → scale → finalize.

![The system design process, step by step](../images/what-is-system-design/1785396019236-317990398.png)

---

### Step 1: Requirements Gathering

Every great system starts with a conversation not code or diagrams.

Before choosing technology or drawing architecture, you must clearly understand what you’re building and who it’s `for`. If you skip this step, you might build the wrong thing perfectly.

Think of it like a doctor before prescribing medicine. They ask questions first. They diagnose before they treat. A good engineer does the same thing.

**What does the system actually need to do?** Start with the core features. What are the must haves versus the nice to haves? What workflows will users go through every single day?

**How well does it need to do it?** Speed, availability, consistency these are not afterthoughts. A system that works but crashes under load or loses data is not a working system.

**Who are the users and how many of them are there?** A system built for 500 internal employees looks completely different from one built for 50 million customers worldwide.

**How much data are we talking about?** A few gigabytes or a few petabytes? Traffic that is steady or traffic that spikes massively during evenings and weekends?

**Are there any hard constraints?** Specific technologies the company already uses, budget limits, or legal requirements like GDPR that cannot be ignored?

---

### Step 2: Estimate the Scale

Once you know what you are building, the next question is how big it needs to be.

You do not need exact numbers. Rough estimates are enough to make smart architectural decisions. A system handling 100 requests per second needs a completely different design than one handling 100,000.

**Data Size** How much data will the system store today? And in two years? A few gigabytes is a simple database. A few petabytes needs a completely different storage strategy.

**Queries Per Second** How many requests will hit your system every second at peak? This tells you how many servers you need and whether you need a cache layer in front of your database.

**Bandwidth** How much data is flowing in and out every second? A system serving text is very different from one serving videos or high resolution images.

**Number of Servers** Based on the above, how many servers or instances do you actually need to keep things running smoothly under peak load?

> Think of it like planning a restaurant. Before opening, you estimate how many customers will come, how many tables you need, how much food to stock, and how many chefs to hire. You do not know the exact number but a rough estimate stops you from opening a ten seat restaurant for a thousand hungry customers.

---

### Step 3: Sketch the High Level Design

Now that you know what you are building and how big it needs to be, it is time to visualize the whole thing.

This is where you draw the map. Not the detailed blueprint yet just the bird's eye view of how everything fits together.

**Define the main building blocks** What are the core services and modules? A food delivery app needs an Order Service, a Restaurant Service, a Delivery Service, and a Payment Service. Identify the big pieces first.

**Map the data flow** How does data move through the system? A user places an order, the Order Service talks to the Payment Service, which talks to the bank, which sends a confirmation back. Trace the journey end to end.

**Identify external dependencies** What does your system rely on that it does not own? Google Maps for location, Stripe for payments, AWS S3 for storing images. Know your external touchpoints before you go deeper.

> Think of it like planning a road trip. Before you start driving, you open a map and mark the major cities you will pass through. You are not planning every turn yet just making sure you know the big stops and how they connect.

---

### Step 4: Define the Data and APIs

Once the big picture is clear, it is time to zoom in on two things how data is stored and how services talk to each other.

**Choose the right database** Not every problem needs the same database. User profiles and transactions need a relational SQL database. Product catalogs and social feeds work better with NoSQL. Metrics and logs need a time series database. Picking the wrong one early is an expensive mistake to fix later.

**Define the schema** What does the data actually look like? What tables exist, what columns do they have, and how do they relate to each other? A well thought out schema makes every query faster and every feature easier to build.

**Design the APIs** How do services communicate with each other and with the client? Every interaction needs a clear contract. What endpoint does the client call? What does it send? What does it get back?

> Think of it like designing a restaurant kitchen. The database is your storage room you need the right shelves for the right ingredients. The schema is how everything is organised inside. The APIs are the order tickets a clear, standard format that every chef understands without confusion.

---

### Step 5: Deep Dive Into Each Component

Now you go from the big picture to the fine details. This is where you figure out not just what each component does but exactly how it does it under real world pressure.

**Internal Logic** How does each service actually work inside? Where does caching fit in to avoid hitting the database every time? How does the system handle multiple requests coming in simultaneously without breaking?

**Scaling Strategies** When traffic grows, how does the system grow with it? Do you scale vertically by making one server more powerful, or horizontally by adding more servers? Most modern systems prefer horizontal scaling because there is no ceiling.

**Replication and Partitioning** How is data spread across multiple servers so no single machine holds everything? What happens when one database goes down is there a replica ready to take over instantly?

**Fault Tolerance** What is the plan when things break? Because they will. Circuit breakers, retries, fallbacks every critical path needs a safety net.

> Think of it like building a highway. The high level design told you where the highway goes. This step figures out how many lanes it needs, where the emergency exits are, how traffic is managed during peak hours, and what happens when one lane is blocked.

---

### Step 6: Identify Bottlenecks and Trade offs

No system is perfect. Every design decision comes with a cost. The best engineers do not pretend otherwise they find the weak spots early and make their trade offs deliberately.

**Where could it break under pressure?** Every system has a breaking point. Find it before your users `do`. Is it the database that gets overwhelmed during peak traffic? Is it a single service that everything else depends on?

**What are the single points of failure?** If one component goes down and takes the entire system with it that is a single point of failure. Every critical path needs a backup plan.

**Can caching or replication help?** Before adding more servers, ask if smarter use of caching or replication can solve the problem cheaper and faster. Sometimes the bottleneck is not capacity it is unnecessary repetition.

**Consistency vs Availability** You often cannot have both at the same time. Is it okay if two users see slightly different data for a few seconds? If yes, eventual consistency buys you much higher availability. If no, you need stronger guarantees and you pay for them in complexity.

> Think of it like a fire drill. You do not wait for the building to actually catch fire to figure out where the exits are. You identify the risks early, plan for them, and make sure everyone knows what to do when things go wrong.

---

### Step 7: Review and Refine

You have designed the system. Now step back and look at the whole thing with fresh eyes.

**Explain your decisions clearly** Why did you choose this database over that one? Why microservices instead of a monolith? A design you cannot explain is a design you do not fully understand. Clarity of thought and clarity of communication go hand in hand.

**Be honest about weak spots** Every design has them. Pointing them out yourself shows maturity and self awareness. Hiding them and hoping nobody notices is how systems fail in production.

**Welcome feedback and iterate** No design survives first contact with reality unchanged. New constraints surface, requirements shift, and better approaches emerge. The ability to adapt and refine is more valuable than getting it perfect the first time.

**Revisit the requirements** Circle back to where you started. Does the design actually solve the original problem? Does it meet the non functional requirements around speed, reliability, and scale? If not, now is the time to fix it.

> Think of it like editing a piece of writing. The first draft gets the ideas out. The real work happens in the revision cutting what does not belong, strengthening what is weak, and making sure the whole thing holds together.

---

## 7. Final

System design is one of the most important skills for building software that’s **reliable, scalable, and maintainable**.

Whether you’re designing a small web app or a massive distributed platform, understanding system design principles helps you make **better architectural decisions**, choose the right technologies, and optimize performance with confidence.
