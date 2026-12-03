# Reading and Drawing Architecture Diagrams

*Master High Level Design › Introduction to System Design*

Source: https://algorithmxlr8.io/hld/reading-and-drawing-architecture-diagrams

Kabir joined a fintech startup in Hyderabad as an intern. On day one his lead shared the architecture diagram of the payments system. It had 34 boxes. Three of them just said service. The lines had no arrowheads. A green box sat in one corner and nobody remembered what it was.

Kabir spent the whole afternoon asking people which box called which. A senior finally drew the main flow on a whiteboard in five minutes. Five boxes and six numbered arrows. Kabir understood more from that sketch than from the big diagram.

Six months later Kabir sat for a placement interview. He was asked to design a bill payment app. He drew twelve boxes in silence and then the interviewer asked which way one arrow went. Kabir realised he had drawn the same kind of diagram that confused him on day one.

![A mobile app calls a payment API inside a cloud region that saves to a database and queues a receipt job while an external gateway charges the card](../images/reading-and-drawing-architecture-diagrams/overview.png)

*The small vocabulary of shapes and arrows in one picture*

**Reading and drawing architecture diagrams** is the skill of turning a system into a few shapes and arrows that anyone can follow. This lesson gives you a small visual vocabulary and the levels of zoom. Then it shows a step by step way to read a diagram and a step by step way to draw one in an interview.

---

## 1. What a Diagram Is For

A high level architecture diagram exists for shared understanding. It is not art. If two engineers look at it and tell the same story about how a request moves then the diagram works. If they tell different stories it has failed no matter how neat it looks.

A good diagram answers three questions fast. What are the main parts? Who talks to whom and in which direction? Where does the data live?

> 💡 **Think of a Metro Map**
> 
> The Delhi Metro map is not drawn to scale. Stations that are far apart look close. Roads and buildings are missing. Yet millions of people use it every day without trouble.
> 
> It works because it shows only stations and lines and interchanges. That is exactly what a traveller needs.
> 
> **An architecture diagram is a metro map for a system.** It shows services and data stores and the paths between them. It leaves out class names and server sizes and config files.

---

## 2. The Small Visual Vocabulary

You do not need special notation. A handful of shapes covers almost every interview. What matters is that you use each shape for one meaning and stay consistent.

| Shape | Means | Example |
|---|---|---|
| Rounded box or stick figure | Client or user | Mobile app or browser |
| Rectangle | A service you run | Payment API or Redirect service |
| Cylinder | A data store | PostgreSQL or Redis or a search index |
| Tube or stacked box | Queue or topic | Receipt queue or OrderPlaced topic |
| Hexagon or different border | External system you do not own | Payment gateway or SMS provider |
| Big frame around boxes | Boundary | A cloud region or a trust zone |

The components themselves are covered in [Building Blocks of System Design](/hld/topic/building-blocks-of-system-design). Here we only care about how to draw them.

### 2.1 Arrows Carry the Meaning

Boxes tell you what exists. Arrows tell you how the system behaves. So every arrow needs a direction and most arrows need a short label.

- **Direction:** point the arrow from the caller to the callee. The reply is implied. A payment API that calls a gateway gets one arrow toward the gateway.
- **Label:** write the action or the data on the arrow. Words like charge card or save payment or SMS receipt tell the story.
- **Solid arrow for sync:** the caller waits for the answer. See [Synchronous Communication](/hld/topic/synchronous-communication).
- **Dashed arrow for async:** the caller drops a message and moves on. See [Asynchronous Communication](/hld/topic/asynchronous-communication).

### 2.2 Boundaries

A boundary is a frame drawn around a group of boxes. It can mean one cloud region or one private network or one trust zone. Everything inside is yours. Anything outside such as a bank or an SMS provider can fail or change without asking you. Crossing a boundary is where you think about security and timeouts and cost.

---

## 3. Levels of Zoom

One diagram cannot show everything. Good teams draw the same system at different zoom levels. The C4 model is a well known approach that names these levels.

| Level | What It Shows | Who Reads It |
|---|---|---|
| Context | Your whole system as one box with users and outside systems around it | Managers and new joiners and other teams |
| Container | The apps and services and data stores inside your system | Engineers and HLD interviewers |
| Component | The main modules inside one service | The team that owns that service |

C4 also has a fourth code level that shows classes. That belongs to low level design. In an HLD interview you live almost fully at the container level. You may open the context level for ten seconds and zoom into one component only when the interviewer asks.

---

## 4. How to Read an Unfamiliar Diagram

Do not try to understand all the boxes at once. Walk through the diagram in a fixed order.

1. **Find the entry:** locate the clients and the first box they hit. That is where every story starts.
2. **Follow one request:** pick the most common action and trace it arrow by arrow until a reply goes back. This is the same habit as [What Happens When You Type a URL](/hld/topic/what-happens-when-you-type-a-url).
3. **Find the data stores:** note each cylinder and which services write to it. Two services writing the same table is a warning sign.
4. **Find the async paths:** look for queues and dashed arrows. This work happens after the user already got a reply.
5. **Find the single points of failure:** ask what breaks if each box dies. Any box with no copy on the main path is a [Single Point of Failure](/hld/topic/single-point-of-failure).
6. **Write your questions:** unlabeled boxes and arrows with no direction become questions for the owner.

When Kabir later used this order on the 34 box diagram he found the main flow in ten minutes. He also found that the green box was an old fraud check that nobody called any more.

---

## 5. Bad Diagram vs Good Diagram

Here is the same URL shortener drawn twice. First the version many students draw.

![A URL shortener drawn with boxes named service and stuff and every arrow pointing both ways](../images/reading-and-drawing-architecture-diagrams/bad.png)

*A bad diagram of a URL shortener*

You cannot tell which box creates short links and which box redirects. Every arrow points both ways so you cannot tell who calls whom. Nothing says what data moves. The word stuff hides a real component.

![A URL shortener with a shorten API and a redirect service and a cache and a database and an async click queue with numbered labelled arrows](../images/reading-and-drawing-architecture-diagrams/good.png)

*The same system drawn well*

Now the story reads itself. Steps 1 and 2 create a link. Steps 3 and 4 serve a redirect from the cache and read the database only on a miss. Step 5 is dashed so you know click counting never slows a redirect. The blue box marks the hot path.

| Problem in the Bad Diagram | Fix in the Good Diagram |
|---|---|
| Boxes named service | Every box named by its job |
| Arrows with heads on both ends | One direction from caller to callee |
| No labels on arrows | Short action labels with step numbers |
| Sync and async look the same | Dashed arrows for async work |
| Data stores look like services | Cylinders for every store |

---

## 6. Drawing One in an Interview

The full interview flow is in [How to Approach HLD Interviews](/hld/topic/how-to-approach-hld-interviews). This section covers only the drawing part. Start drawing after you have agreed on requirements and scale as shown in [Requirement Clarification and Assumptions](/hld/topic/requirement-clarification-and-assumptions).

1. **Happy path first:** pick one core use case and draw only the boxes it needs. Usually that is a client and one or two services.
2. **Add data stores:** draw where the data for that use case lives and which service owns it.
3. **Then scale and failure:** add load balancers and caches and queues and copies only when a requirement or a number asks for them.
4. **Number the flow:** put 1 and 2 and 3 on the arrows of the main use case so you can walk it in order.
5. **Keep it left to right:** clients on the left and data stores and outside systems on the right. The eye reads a request like a sentence.

### 6.1 Walking the Interviewer Through It

Talk while you draw. Say what each new box does and why it is there before you draw it. When the sketch is ready walk the numbered steps out loud in under a minute. Then ask if the interviewer wants you to go deeper on any box. Interviewers score this clarity directly as you can see in [How System Design is evaluated in interviews](/hld/topic/system-design-interview-evaluation).

---

## 7. Worked Example in Four Passes

Kabir gets a second chance with a hypothetical app called BillBuddy. Users pay electricity bills. Assume 30 lakh payments a month with a peak of about 20 payments a second on the last date. The core use case is pay a bill.

![A mobile app calls a payment API that reads the bill from a billing database and charges an external gateway and saves the payment](../images/reading-and-drawing-architecture-diagrams/pass2.png)

*Passes one and two give the happy path and the data store*

> 💡 **Dry Run**
> 
> - **Pass 1 happy path:** the mobile app calls the Payment API and the API charges the card through an external payment gateway. Three boxes and two arrows. Kabir says the flow out loud before adding anything.
> - **Pass 2 data stores:** the API reads the bill amount from a Billing DB and saves the payment result there. The steps are now numbered 1 to 4 from left to right.
> - **Pass 3 scale:** 20 payments a second is light but the API should not be one machine. A load balancer spreads requests over three API servers. The SMS receipt is slow and not needed for the reply so it goes to a receipt queue and a worker.
> - **Pass 4 failure:** Kabir asks what dies if each box dies. The database is the risk so he adds a replica that can take over. He draws a frame for the cloud region and keeps the gateway and SMS provider outside because another company runs them.

![The finished BillBuddy diagram with a load balancer and API servers and a database with a replica and a receipt queue inside a region and outside gateway and SMS boxes](../images/reading-and-drawing-architecture-diagrams/final.png)

*Pass four gives the finished diagram with numbered steps*

Notice what Kabir left out. There is no cache and no sharding and no second region. Nothing in the requirements asked for them. He can add them when the interviewer pushes on a new number. [Message Queues](/hld/topic/message-queues) and [Read Replicas](/hld/topic/read-replicas) explain the two pieces he added in depth.

> **Golden Rule**
> 
> A diagram is good when a stranger can follow one request from left to right without asking you a single question. Name every box by its job and give every arrow one direction and a label.

---

## 8. Common Mistakes

These mistakes make a diagram harder to read than no diagram at all. More design level mistakes are in [Common System Design Mistakes](/hld/topic/common-system-design-mistakes).

- **No arrow direction:** plain lines hide who calls whom.
- **Unlabeled boxes:** a box named service or server or backend says nothing.
- **Every arrow two way:** it hides the real caller and makes sync and async look the same.
- **Thirty boxes before requirements:** drawing Kafka and shards before you know the scale wastes time and signals guessing.
- **Mixing zoom levels:** class names next to a CDN box confuse the reader.
- **Drawing in silence:** the interviewer cannot score what they cannot follow.

---

## 9. Questions Interviewers Ask

These questions test whether your diagram can be read and defended.

- **Can you walk me through the main flow?** Follow the numbered arrows from the client to the data store and back in under a minute.
- **Which of these calls are synchronous?** Point to the solid arrows on the request path and the dashed arrows for queued work.
- **What happens if this box goes down?** Say whether it has a copy. If not name it as a single point of failure and add a fix.
- **Where does this data live?** Point to the cylinder and say which service owns writes to it.
- **Why did you add this component?** Name the requirement or number that asked for it. If none did remove it.

---

## 10. Quick Revision

Use this table to revise the lesson in two minutes.

| Point | Remember This |
|---|---|
| Purpose | Shared understanding and not art |
| Three questions | What parts and who talks to whom and where data lives |
| Cylinder | Always a data store |
| Arrow direction | From caller to callee and the reply is implied |
| Solid vs dashed | Solid means the caller waits and dashed means async |
| Boundary | A frame for a region or trust zone |
| C4 levels | Context then container then component |
| Reading order | Entry then one request then stores then async then failure points |
| Drawing order | Happy path then stores then scale then failure |
| Layout | Number the flow and keep it left to right |

---

## 11. Where to Go Next

These lessons connect directly to drawing and defending a design.

- [How to Approach HLD Interviews](/hld/topic/how-to-approach-hld-interviews): the full interview flow around the diagram.
- [Requirement Clarification and Assumptions](/hld/topic/requirement-clarification-and-assumptions): what to agree on before you draw.
- [Single Point of Failure](/hld/topic/single-point-of-failure): how to spot and remove fragile boxes.
- [Synchronous Communication](/hld/topic/synchronous-communication): what a solid arrow really costs.
- [Asynchronous Communication](/hld/topic/asynchronous-communication): when a dashed arrow is the better choice.
- [Common System Design Mistakes](/hld/topic/common-system-design-mistakes): design errors that a clean diagram exposes.
