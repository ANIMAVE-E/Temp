# Points of Presence & Network Edge

*Google Cloud › GCP Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-points-of-presence-network-edge

Pari was the only DevOps engineer at an ethnic wear brand in Jaipur that sold online across India and to NRI customers in the Gulf. The site ran in Google Cloud's Mumbai region: eight VMs behind a regional load balancer, serving pages and about 40,000 product photos straight from the app servers. In Mumbai it felt fine. In Guwahati and Dubai, product pages took over 6 seconds to show the main photo, and the marketing team had screenshots of shoppers complaining on Instagram.

Then came the Diwali sale. Traffic jumped seven times, the VMs sat at 90% CPU mostly copying JPEG files, and Pari spent the first evening adding servers by hand. After the sale the CTO asked a fair question: "We already picked the right region. Why is the site still slow far from Mumbai, and why do we need so many servers to send the same photos again and again?" The answer was not in the region at all. It was at the **network edge**.

![Map of this topic. At the top is Points of Presence and Network Edge. Below it are six parts: what a PoP is, where traffic enters. Premium versus Standard, the network service tiers. Edge services, GFE, CDN and Cloud Armor. Cloud CDN setup, cache modes and TTLs. Measuring the edge, curl and cache hits. And interview questions, what they really ask.](../images/gcp-points-of-presence-network-edge/1796026522983-501527338.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Point of Presence Actually Is

> 💡 **In one line**
> 
> A point of presence (PoP) is a Google network location, usually in a big internet exchange city, where Google's private network connects to ISPs and where user traffic enters Google's network long before it reaches any region.

Regions are where your code and data live. PoPs are where your users' packets meet Google. There are far more PoPs than regions: Google runs well over 100 network edge locations around the world, including several Indian cities such as Mumbai, Delhi and Chennai, plus cache nodes placed inside many ISP networks.

You never deploy a VM into a PoP and you never pick one. Google advertises your load balancer's IP address from many edge locations at once, a technique called **anycast**, so each user is routed to a nearby PoP automatically. From there the request rides Google's own fibre to your region.

| Layer | What runs there | Do you choose it? |
|---|---|---|
| Region | Your VMs, databases, buckets, Cloud Run services | Yes, for every regional resource |
| Zone | One failure domain inside a region | Yes, for zonal resources |
| Point of presence | Google Front Ends, Cloud CDN caches, Cloud Armor checks | No, routing picks the nearest one |
| ISP cache node | Cached content inside an ISP's own network | No, Google places these |

---

## 2. What Happens at the Edge

When a user hits a global external Application Load Balancer, several things happen at the PoP before your region sees anything.

- **Google Front End (GFE):** accepts the connection and ends the TLS handshake close to the user, so the slow back and forth of setting up HTTPS happens over a short distance.
- **Cloud Armor:** can apply security policies, such as blocking countries, rate limiting or WAF rules, at the edge, so bad traffic never reaches your VMs.
- **Cloud CDN:** checks whether the response is already cached at that location. A hit is answered right there.
- **Backbone:** on a miss, the request travels Google's private network to the backend in your region, avoiding most public internet hops.

![Path of one request through the edge, in two rows. First row: a shopper in Dubai opens a product page. The request reaches the nearest Google PoP, where the front end ends TLS. Then the Cloud CDN cache, highlighted in yellow, answers right there on a hit. Second row, on a miss: the request crosses the Google backbone to Mumbai, the origin in asia-south1, shown in grey, where a bucket or VMs answer, and finally a copy is kept at the PoP, shown in black, so the next shopper gets a hit.](../images/gcp-points-of-presence-network-edge/1796026523920-678906762.png)

*A cache hit never leaves the PoP. A miss still benefits from the private backbone.*

> **Note**
> 
> Media CDN is a separate product on the same edge network, built for large video and live streaming. For a website's images, scripts and styles, Cloud CDN is the usual choice.

---

## 3. Premium and Standard Network Tiers

Google Cloud lets you choose how much of the journey happens on Google's network. This choice is called the **network service tier**.

![Two paths compared, each in its own dashed box. Top box: Premium tier, highlighted in yellow, where traffic enters at a nearby PoP, then travels the Google backbone over private fibre, then reaches the region asia-south1. Bottom box: Standard tier, where traffic crosses public internet hops, enters Google near the region late on the path, then reaches the region asia-south1.](../images/gcp-points-of-presence-network-edge/1796026524701-956886035.png)

*Premium carries traffic on Google's network for most of the trip. Standard uses the public internet for most of it.*

|  | Premium tier | Standard tier |
|---|---|---|
| Where traffic enters Google | PoP nearest the user | Near the region hosting the resource |
| Path for most of the trip | Google's private backbone | Public internet and ISP transit |
| Global load balancing and anycast IP | Supported | Not supported; regional only |
| Cloud CDN with a global load balancer | Yes | No |
| Price per GB of egress | Higher | Lower |
| Default for new projects | Yes | No, you opt in per resource or project |

```bash
gcloud compute project-info describe --format="value(defaultNetworkTier)"
gcloud compute addresses create shop-ip --global --ip-version=IPV4
gcloud compute addresses describe shop-ip --global --format="value(address,networkTier)"
```

*Check the project default, then reserve a global anycast IP. Global addresses are always Premium.*

```plaintext
PREMIUM
Created [https://www.googleapis.com/compute/v1/projects/rangrez-prod/global/addresses/shop-ip].
34.120.88.17	PREMIUM
```

Output from Cloud Shell in late 2026; your IP will differ. Standard tier makes sense for cost sensitive, single region traffic such as batch downloads where a few extra milliseconds do not matter. It is regional only and not offered in every region.

---

## 4. Turning On Cloud CDN

Pari moved product photos out of the VMs into a Cloud Storage bucket in asia-south1 and put that bucket behind the global load balancer as a **backend bucket** with Cloud CDN enabled.

```bash
gcloud compute backend-buckets create product-images-bb \
  --gcs-bucket-name=rangrez-product-images \
  --enable-cdn \
  --cache-mode=CACHE_ALL_STATIC \
  --default-ttl=86400 \
  --max-ttl=604800

gcloud compute backend-services update shop-web-bs \
  --global \
  --enable-cdn \
  --cache-mode=USE_ORIGIN_HEADERS
```

*Images are cached for a day by default. HTML from the app servers is cached only when the app says so with Cache-Control headers.*

| Cache mode | What gets cached | Good for |
|---|---|---|
| CACHE_ALL_STATIC | Static types such as images, CSS and JS, plus anything the origin marks cacheable | Asset buckets and most websites |
| USE_ORIGIN_HEADERS | Only responses with valid caching headers from the origin | Apps that control caching precisely |
| FORCE_CACHE_ALL | Every successful response, ignoring private headers | Fully public content only; risky for logged in pages |

Then the URL map sends `/images/*` to the backend bucket and everything else to the VMs. When a photo changes, Pari uploads it under a new file name, or clears the old copy everywhere:

```bash
gcloud compute url-maps invalidate-cdn-cache shop-url-map --path="/images/kurta-1042.jpg"
```

---

## 5. Measuring the Edge Yourself

Never trust a CDN until you see the numbers. Two quick checks tell you whether the edge is doing its job.

#### Is this response coming from the cache?

```bash
curl -sI https://www.rangrez.in/images/kurta-1042.jpg | grep -iE "^(age|cache-control|via):"
```

```plaintext
cache-control: public, max-age=86400
via: 1.1 google
age: 1874
```

An `age` header means the response came from the CDN cache, and the number is how many seconds it has been stored. No `age` header on repeated requests usually means the object is not being cached. Check the cache mode and the origin's Cache-Control.

#### Where does the time go?

```bash
curl -o /dev/null -s -w "connect=%{time_connect}s tls=%{time_appconnect}s ttfb=%{time_starttransfer}s total=%{time_total}s\n" https://www.rangrez.in/images/kurta-1042.jpg
```

```plaintext
connect=0.009s tls=0.031s ttfb=0.044s total=0.118s
```

This sample was run from a laptop in Dubai after the change. A connect time under 10 ms tells you the TCP connection ended at a nearby PoP, not in Mumbai. Your numbers will vary with your ISP.

#### What is the hit ratio?

```bash
gcloud logging read 'resource.type="http_load_balancer" AND httpRequest.cacheHit=true' --freshness=1h --limit=5 --format="value(httpRequest.requestUrl)"
```

Cloud Monitoring also charts the cache hit ratio for each backend, which is the number to watch week to week.

---

## 6. Pari's Edge Setup, Step by Step

1. **Separate the assets:** copy product photos to a Cloud Storage bucket in asia-south1 with `gcloud storage rsync`.
2. **Reserve an anycast IP:** create a global address in Premium tier.
3. **Build the global load balancer:** a backend service for the VMs and a backend bucket for `/images/*`.
4. **Enable Cloud CDN:** CACHE_ALL_STATIC on the bucket, origin headers on the app.
5. **Add Cloud Armor:** a rate limit rule at the edge for the checkout path.
6. **Switch DNS:** point `www.rangrez.in` at the new IP with a low TTL, then watch errors and hit ratio.

Two weeks later the numbers spoke for themselves. The cache hit ratio for images settled at 94%. The main product photo appeared in about 2.1 seconds in Dubai and Guwahati instead of 6. The app tier dropped from eight VMs to three, because it no longer spent its day sending JPEG files. On the next sale day, traffic rose six times and nobody added a server by hand.

> 💡 **What changed**
> 
> The region stayed the same, and so did the app. What changed was where the work happened: TLS and repeat content moved to PoPs near each shopper, and only real misses and dynamic pages travelled to Mumbai.

---

## 7. Common Myths

**✅ Pros**

- Reality: a far away user can feel fast if the request enters Google nearby and repeat content is cached at the edge.
- Reality: you never choose a PoP; anycast routing sends users to a nearby one automatically.
- Reality: a cache miss still gains from the private backbone in Premium tier.
- Reality: CDN is safe for logged in sites when you cache only static or explicitly public responses.

**❌ Cons**

- Myth: the only way to be fast in Dubai is to deploy a second region there.
- Myth: you need to pick which edge location serves which country.
- Myth: if content is not cached, the edge gives no benefit at all.
- Myth: CDNs are only for static sites and break dynamic apps.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Serving images from app VMs | CPU goes to copying files and pages slow down | Use a bucket behind Cloud CDN |
| FORCE_CACHE_ALL on a logged in app | One user's page may be served to another | Use CACHE_ALL_STATIC or origin headers |
| Overwriting files with the same name | Users see the old photo for hours | Version file names or invalidate the path |
| Choosing Standard tier to save money everywhere | No global load balancer or CDN, slower far users | Keep Premium for user facing traffic |
| Never checking the hit ratio | CDN is on but almost nothing is cached | Watch the age header and hit ratio charts |

---

## 9. Interview Questions on This Topic

Edge questions test whether you understand the full path of a request, not just where the servers are.

| Question | What a strong answer includes |
|---|---|
| What is a point of presence? | Where Google's network meets ISPs and user traffic enters; many more than regions |
| Region vs PoP? | Regions run your workloads; PoPs run front ends, caching and edge security |
| Premium vs Standard tier? | Entry point, backbone vs internet, global LB support, price |
| How does Cloud CDN decide what to cache? | Cache modes, Cache-Control headers, TTLs, invalidation |
| How do you prove the CDN works? | age header, connect timings, cache hit ratio in logs and monitoring |

#### A weak answer and a strong one

> A point of presence is a small data centre where Google keeps copies of websites to make them faster.

> A PoP is an edge location where Google's network peers with ISPs. With Premium tier and a global load balancer, users hit an anycast IP, TLS ends at a nearby Google Front End, Cloud Armor and Cloud CDN act right there, and misses ride the backbone to the region. For an ecommerce site in asia-south1, I moved product images to a backend bucket with CACHE_ALL_STATIC, reached a 94% hit ratio and cut the app tier from eight VMs to three.

The strong answer traces the request hop by hop and ends with a measured outcome.

---

## 10. Try This Today

This takes about 30 minutes. The curl checks are free, and the CDN part fits in the free trial credit if you delete it afterwards.

- **Probe a real edge:** run the curl timing command against any large site served through a CDN and note the connect time.
- **Check the tier:** in Cloud Shell run `gcloud compute project-info describe --format="value(defaultNetworkTier)"`.
- **Build a mini CDN:** make a public bucket with one image, create a backend bucket with `--enable-cdn`, and put it behind a global external Application Load Balancer.
- **Watch the cache:** request the image three times with `curl -sI` and watch the `age` header appear and grow.
- **Clean up:** delete the forwarding rule, proxy, URL map, backend bucket and address, then the bucket.

---

## 11. Key Takeaways

- PoPs are where user traffic enters Google's network; there are far more of them than regions.
- Anycast IPs send each user to a nearby PoP automatically; you never pick one.
- At the edge, Google Front Ends end TLS, Cloud Armor filters and Cloud CDN serves cached content.
- Premium tier keeps traffic on Google's backbone and is needed for global load balancing and Cloud CDN.
- Prove the edge works with the age header, curl timings and the cache hit ratio.
- Next up is **Google Cloud Architecture Framework**, which turns regions, zones and the edge into design principles for reliable, secure and cost aware systems.
