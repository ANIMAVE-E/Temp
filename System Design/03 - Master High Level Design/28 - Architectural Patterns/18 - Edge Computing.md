# Edge Computing

*Master High Level Design › Architectural Patterns*

Source: https://algorithmxlr8.io/hld/edge-computing

A steel plant in Rourkela rolls hot steel strips at about 10 metres per second. A crack or a surface scar on a strip can spoil a coil worth lakhs of rupees. So the plant fixed 40 cameras along the line and sent the video to a defect detection model running in a cloud region in Mumbai.

It did not work well. Each camera produces about 8 Mbps so the full feed is 320 Mbps but the plant had only a 100 Mbps leased line. The team lowered the video quality to fit and small cracks became invisible. Even then a decision took about 145 ms to come back. In that time the strip moved almost one and a half metres past the point where the line could react. During the monsoon the leased line dropped several times a month and detection stopped completely.

The team then placed three GPU servers inside the plant. The model now runs a few metres from the cameras and decides in about 20 ms. Only defect clips and summaries travel to Mumbai where the team trains better models and builds reports. When the line to Mumbai fails the plant does not even notice.

![Forty cameras send video to edge servers in the plant that find defects in 12 ms and send a stop signal to the line controller in 20 ms while only defect clips and summaries go to the cloud in Mumbai for training and reports](../images/edge-computing/overview.png)

*Decisions happen in the plant and only the useful data travels to the cloud*

This topic explains **edge computing**. You will learn why moving work closer to users or devices helps and what the different edge tiers are. You will also learn what should run at the edge and what should stay in the cloud and how CDN edge functions work. Finally you will learn how to keep data in sync over a weak link and how to manage thousands of machines you cannot touch.

---

## 1. What Is Edge Computing?

Edge computing means running computation and storing data close to where data is created or used instead of in a distant central data centre. The edge can be a phone or a server in a factory or a small data centre in your city. The central cloud still exists but it no longer handles every request.

The word edge refers to the outer boundary of the network where users and devices connect. A normal cloud design sends everything from the edge to the centre and back. Edge computing does part of the work near the boundary so that fewer requests make the full trip.

> 💡 **Think of a Local Clinic and a Big Hospital**
> 
> A town has a small clinic and the big hospital is six hours away. If every fever patient travelled to the big hospital the road would be jammed and patients would suffer on the way.
> 
> So the clinic handles common cases on the spot. It sends only serious cases to the hospital. Every month it also sends a report of what it saw so that the hospital can plan and train the clinic staff better.
> 
> **The clinic is the edge and the hospital is the cloud. Quick decisions happen nearby and only the hard cases and summaries travel far.**

---

## 2. Why Move Work Out of the Cloud

Five reasons push work toward the edge. A good design usually has at least two of them.

| Reason | Problem in the Cloud | What the Edge Gives |
|---|---|---|
| Latency | Distance adds delay that no code can remove | Answers in single digit milliseconds |
| Bandwidth | Sending raw data is slow and costly | Only useful data travels |
| Reliability | A broken link stops the whole system | Local work continues offline |
| Privacy and law | Raw personal data leaves the site or country | Sensitive data stays local |
| Scale | Millions of devices flood a central system | Load is spread across many small sites |

### 2.1 Physics Sets the Limit

Light in fibre travels about 200 kilometres per millisecond. Rourkela to Mumbai is about 1,400 kilometres in a straight line so a round trip cannot be under about 14 ms even with a perfect cable. Real routes bend and pass through many routers so the true round trip is closer to 45 ms.

A faster server cannot fix that delay. The only answer is to move the computation closer. This is the same reason a **Content Delivery Network** places files near users. Edge computing applies the idea to code and decisions.

---

## 3. The Tiers of the Edge

Edge is not one place. It is a set of tiers between the device and the cloud. Each step closer means lower latency but fewer resources.

![Five tiers from the device under 1 ms to the on site edge at 1 to 5 ms to the telecom edge at 5 to 15 ms to the CDN edge at 10 to 30 ms to a cloud region at 30 to 150 ms](../images/edge-computing/tiers.png)

*Each tier trades closeness for computing power*

| Tier | Where It Runs | Examples |
|---|---|---|
| Device edge | On the phone or camera or car | Face recognition and voice wake words |
| On site edge | Servers inside a factory or shop or hospital | Defect detection and store billing |
| Telecom edge | Inside the mobile network near towers | AWS Wavelength and cloud gaming |
| CDN edge | Small data centres in many cities | Cloudflare Workers and Lambda@Edge |
| Cloud region | Large central data centres | Training models and analytics |

Telecom edge is often called **Multi-access Edge Computing** or MEC. You may also hear **fog computing** which is an older term from Cisco for the layer between devices and the cloud. The tier names vary by vendor but the trade off stays the same.

---

## 4. Deciding What Runs Where

Edge computing is not about moving everything. It is about splitting work sensibly. Ask three questions about each piece of work.

1. **How fast must it answer?** A stop signal in 20 ms must run on site. A monthly report can run anywhere.
2. **How much data does it need?** Work that needs all history belongs in the cloud. Work that needs only the current frame can run at the edge.
3. **What happens if the link fails?** Anything that must keep working during an outage has to live at the edge.

| Work | Best Place | Reason |
|---|---|---|
| Running a trained model | Edge | Needs an instant answer and raw data is large |
| Training a model | Cloud | Needs huge compute and all the history |
| Filtering and compressing sensor data | Edge | Cuts bandwidth before anything travels |
| Long term storage | Cloud | Cheap and durable at scale |
| Auth token checks | CDN edge | Fast and needs no central data |
| Payment ledger updates | Cloud | Needs one strongly consistent source of truth |

A very common shape is **train in the cloud and infer at the edge**. Another is **filter at the edge and analyse in the cloud**. The Rourkela plant uses both.

---

## 5. Edge Functions on a CDN

For web apps the most common edge is the CDN. Modern CDNs run your code in hundreds of cities. A request runs at the location nearest the user before it ever reaches your origin servers.

| Platform | How It Runs Code | Notes |
|---|---|---|
| Cloudflare Workers | V8 isolates in every location | Starts in a few milliseconds with no cold start pain |
| AWS CloudFront Functions | Very light JavaScript | For small header and URL changes |
| AWS Lambda@Edge | Lambda at regional edge sites | More power and slower starts |
| Fastly Compute | WebAssembly | Fast starts and many languages |

### 5.1 Good Uses

- **Auth checks:** verify a JWT at the edge and reject bad requests before they reach the origin.
- **Redirects and rewrites:** send users to the right language or region.
- **A/B tests:** pick a variant without a trip to the origin.
- **Bot filtering:** block obvious abuse close to its source.
- **Personalised caching:** combine cached pages with small user specific parts.

### 5.2 Limits of Edge Functions

Edge functions have short CPU limits and small memory. They also have a hidden trap. If an edge function in Chennai calls a database in Virginia on every request the user gains nothing. The request becomes slower because it now makes the long trip from the edge. Edge code helps only when the data it needs is also nearby or is not needed at all.

Edge key value stores and replicated databases such as Cloudflare KV and D1 help with reads. Writes usually still go to one place because keeping strong consistency across hundreds of cities is slow. The **Strong vs Eventual Consistency** topic explains why.

---

## 6. Data at the Edge

Moving code is easy compared to moving data. Once data lives in many places you must decide how the copies stay in agreement.

### 6.1 Store and Forward

An edge site must keep working when the link fails. The usual pattern is **store and forward**. The edge saves data on local disk and uploads it when the link returns. The cloud acknowledges what it has saved and only then does the edge delete its copy.

![The camera sends frames to the edge server which sends a defect clip to the cloud then the link goes down in heavy rain and the edge keeps finding defects and buffers clips on SSD until the link returns and it uploads them in order and deletes what the cloud has acknowledged](../images/edge-computing/store-forward.png)

*The edge buffers during an outage and catches up later*

### 6.2 Syncing and Conflicts

- **One way flows:** telemetry goes up and config goes down. Each direction has one writer so conflicts cannot happen.
- **Sequence numbers:** the cloud uses them to detect gaps and ignore repeats after a retry.
- **Last write wins:** simple but can silently lose a change.
- **CRDTs:** data types that merge without conflicts such as counters and sets.
- **Partition by site:** each site owns its own data so two sites never write the same record.

Most systems avoid two way conflicts by design. The plant owns its defect records and the cloud owns model versions. That is much simpler than merging edits made in two places. The **Message Delivery Semantics** and **Idempotency** topics explain why at least once delivery with repeat protection is the usual choice.

---

## 7. Running a Fleet of Edge Sites

A cloud region is one well run building. An edge fleet is hundreds of small sites with no engineer present. Operations is usually the hardest part of edge computing.

| Challenge | Common Answer |
|---|---|
| Deploying to many sites | A control plane in the cloud and agents such as AWS Greengrass or Azure IoT Edge or K3s and KubeEdge |
| Bad updates | Staged rollouts with automatic rollback and two boot partitions |
| No engineer on site | Remote logs and metrics and automatic restart |
| Weak links | Agents pull updates and resume partial downloads |
| Hardware failure | A spare node on site and a simple swap procedure |
| Clock drift | Local time sync because logs across sites must line up |

### 7.1 Security at the Edge

An edge box sits in a shop or a factory where anyone might touch it. Treat it as a machine that can be stolen.

- **Encrypt disks** so a stolen device reveals nothing.
- **Give each device its own identity** using certificates so one stolen key does not open the whole fleet.
- **Use mutual TLS** for every link to the cloud.
- **Sign software images** and refuse anything unsigned.
- **Keep inbound ports closed** and let devices dial out to the control plane.

---

## 8. A Worked Example

Here is the Rourkela plant in numbers.

> 💡 **Dry Run**
> 
> - **Raw video:** 40 cameras at 8 Mbps each make 320 Mbps. Over one day that is about 3.5 TB.
> - **Leased line:** 100 Mbps so full quality video simply cannot fit.
> - **Cloud latency:** about 45 ms network plus 60 ms upload wait plus 40 ms for the model. Total about 145 ms.
> - **Distance lost:** at 10 metres per second the strip travels about 1.45 metres in that time.
> - **Edge latency:** 5 ms to capture and 12 ms for the model and 3 ms to signal the controller. Total about 20 ms or 20 centimetres of strip.
> - **Hardware:** three GPU servers. Two handle the load and one is a spare so a failed server does not stop detection.
> - **Data sent to the cloud:** defect clips and one sample frame per minute. That is about 40 GB a day or an average of about 4 Mbps.
> - **Outage:** a 6 hour link cut produces about 10 GB of waiting uploads. The 2 TB SSD holds weeks of this so nothing is lost.
> - **Model updates:** a new model trained in Mumbai goes to one camera first and then to all 40 after a day of good results.

| Measure | Everything in the Cloud | Edge in the Plant |
|---|---|---|
| Decision time | About 145 ms | About 20 ms |
| Video quality used | Reduced to fit the line | Full quality |
| Data over the link | All of the 100 Mbps line | About 4 Mbps on average |
| During a link failure | Detection stops | Detection continues |
| New cost | Larger leased line | Three servers and fleet tools |

---

## 9. Real World Examples

Edge computing appears in many forms.

| Company or Product | What Runs at the Edge |
|---|---|
| Tesla | Driving models run inside each car and training runs in data centres |
| Apple Face ID | Face matching runs on the phone and the data stays there |
| Chick-fil-A | Small Kubernetes clusters run inside each restaurant |
| Netflix Open Connect | Video appliances sit inside internet providers near viewers |
| Cloudflare Workers | Customer code runs in cities around the world |
| AWS Outposts and Wavelength | Cloud services placed on site and inside telecom networks |

---

## 10. Comparing With Related Ideas

Edge computing overlaps with several familiar ideas.

| Idea | How It Differs From Edge Computing |
|---|---|
| CDN | A CDN mainly caches files while edge computing also runs code and makes decisions |
| Multi-region cloud | A few large regions while the edge means hundreds of small sites |
| Serverless | Serverless is a billing and deployment model that can run at the centre or at the edge |
| Peer-to-peer | Peers work with each other while edge sites still report to a central cloud |
| Fog computing | An older name for the layer between devices and the cloud |

---

## 11. Strengths and Limits

Edge computing solves real problems and creates new ones.

| Strengths | Limits |
|---|---|
| Very low latency near users and machines | Many small sites to run and secure |
| Less bandwidth and lower transfer cost | Limited CPU and memory and storage per site |
| Keeps working during link failures | Data consistency across sites is harder |
| Sensitive data can stay local | Physical theft and tampering are real risks |
| Load spreads across many sites | Debugging a remote box with no engineer is slow |

Use the edge when latency or bandwidth or offline operation or data rules force you to. If a normal cloud region answers fast enough and links are reliable then the cloud is simpler and cheaper.

---

## 12. Common Mistakes

These mistakes turn an edge project into an expensive detour.

- **Edge code calling a far database:** the request gets slower than having no edge at all.
- **No offline plan:** the site stops when the link fails which removes the main benefit.
- **Updating every site at once:** one bad image can brick the whole fleet.
- **No remote observability:** nobody knows a site is failing until a customer calls.
- **Shared secrets across devices:** one stolen box exposes the entire fleet.
- **Moving everything to the edge:** training and long term storage still belong in the cloud.
- **Filling the disk during an outage:** buffers need a size limit and a rule for what to drop first.

---

## 13. Questions Interviewers Ask

Edge computing comes up in designs for IoT and video analytics and global web apps. These answers cover the usual follow ups.

- **What is edge computing?** Running compute and storing data near users or devices instead of only in a central cloud.
- **Why use it?** Lower latency and less bandwidth and offline operation and data privacy.
- **What are the tiers?** Device then on site then telecom then CDN edge and finally the cloud region.
- **What stays in the cloud?** Model training and long term storage and global analytics and strongly consistent ledgers.
- **How does an edge site handle a link failure?** Store and forward with a local buffer and acknowledgements from the cloud.
- **When does an edge function not help?** When it must call a distant database on every request.
- **How do you update thousands of devices safely?** Staged rollouts with signed images and automatic rollback.

> **Golden Rule**
> 
> Decide near the data and learn in the cloud. Send only what matters over the link and design every site to keep working when that link is gone.

---

## 14. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Idea | Run compute and keep data close to users or devices |
| Reasons | Latency and bandwidth and reliability and privacy and scale |
| Physics | Fibre carries light about 200 km per millisecond |
| Tiers | Device then on site then telecom then CDN then cloud |
| Common split | Train in the cloud and infer at the edge |
| Edge functions | Great for auth and redirects and A/B tests |
| Trap | Edge code calling a far database |
| Offline | Store and forward with acknowledgements |
| Conflicts | Avoid them with one writer per record |
| Fleet tools | Greengrass and Azure IoT Edge and K3s |
| Security | Device identity and encrypted disks and signed images |
