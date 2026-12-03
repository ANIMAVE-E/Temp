# Edge Locations

*AWS › AWS Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-edge-locations

Kartik was the only DevOps engineer at a D2C ethnic wear brand in Jaipur. The whole shop ran in the Mumbai Region: two EC2 servers behind a load balancer, with nginx serving every product photo straight from disk. Each product page loaded about 30 images of roughly 250 KB each. On a normal day nobody noticed a problem.

Then the Diwali sale went live at 8 PM. Within the first hour 40,000 shoppers arrived, and the two servers spent most of their CPU pushing the same kurta photos again and again. Pages took 6 seconds to load in Jaipur and close to 9 seconds for NRI buyers in Dubai and Singapore. By morning the servers had sent out 1.8 TB of images, and the data transfer line on the AWS bill was around ₹16,500 for a single day. The marketing team asked one question: why is the site slow for people who are ready to pay?

The answer was not more servers in Mumbai. It was edge locations, a part of AWS Kartik had read about once and ignored.

![Map of this topic. A black header node, Edge Locations, points to a dashed group of six parts in two rows. Top row: What an edge is, small AWS sites near users. Edge vs Region, what runs where. Services at the edge, CloudFront, Route 53 and WAF. Bottom row: Seeing it live, curl headers and POP codes. Kartik's Diwali sale, slow images and a big bill. Interview questions, what they really ask.](../images/aws-edge-locations/1796032879070-488862563.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Edge Location Is

> 💡 **In one line**
> 
> An edge location is a small AWS site in a busy city, much closer to users than any Region, where services like CloudFront and Route 53 cache content, answer DNS and filter traffic so requests do not have to travel all the way to your servers.

A **Region** such as `ap-south-1` (Mumbai) is where your EC2 instances, databases and S3 buckets actually live. There are only a few dozen Regions in the world. Edge locations are different. AWS runs hundreds of them, more than 600 by AWS's own count, in cities across every continent. In India alone you will find them in places like Mumbai, New Delhi, Chennai, Hyderabad, Bengaluru and Kolkata.

AWS often calls these sites **Points of Presence**, or POPs. You cannot launch an EC2 instance in an edge location, and you never pick one by hand. Instead, you turn on a service that uses them, and AWS routes each user to the nearest healthy POP automatically.

> Regions are where your application lives. Edge locations are where your users meet it.

---

## 2. Edge Locations, Regional Edge Caches and Regions

Between the small edge locations and your origin there is one more layer. **Regional edge caches** are larger CloudFront caches, about a dozen of them worldwide, that sit between many edge locations and your origin. When a POP does not have a file, it asks its regional edge cache first. Only if that also misses does the request reach your S3 bucket or load balancer.

![Request path in two rows. First row from left to right: a white node, Shopper in Dubai. Then a yellow node, Edge DXB, the nearest POP. Then a white node, Regional cache, bigger and shared. The regional cache leads to the second row: a white node, Origin, S3 in ap-south-1, then a black node, Copy cached, so the next one is a hit.](../images/aws-edge-locations/1796032879829-490356439.png)

*On a miss the request climbs from the POP to the regional cache to the origin, and a copy is stored on the way back.*

| Layer | How many | What it does | Can you run servers there? |
|---|---|---|---|
| Region | A few dozen | Hosts EC2, RDS, S3 buckets, Lambda and almost everything else | Yes |
| Availability Zone | Usually 3 or more per Region | Isolated data centres inside a Region for high availability | Yes |
| Local Zone | Dozens, in large cities such as Delhi and Kolkata | Runs selected services like EC2 close to a city | Yes, a limited set |
| Regional edge cache | About a dozen | Large shared CloudFront cache between POPs and origins | No |
| Edge location (POP) | Hundreds | Caches content, answers DNS, filters traffic near users | No |

> **Note**
> 
> Requests that change data, such as POST, PUT and DELETE, are passed from the POP to your origin without being cached. Edge locations speed those up too, because the long part of the trip runs over the AWS private network instead of the public internet.

---

## 3. Which Services Use Edge Locations

- **Amazon CloudFront:** the content delivery network. It caches images, videos, JavaScript, CSS and even API responses at POPs. This is the service Kartik needed.
- **Amazon Route 53:** the DNS service answers queries from edge locations, so a lookup for your domain is answered close to the user.
- **AWS WAF:** web application firewall rules attached to a CloudFront distribution are checked at the edge, before bad traffic ever reaches your Region.
- **AWS Shield Standard:** basic DDoS protection that is on for every CloudFront distribution and Route 53 hosted zone at no extra cost.
- **CloudFront Functions and Lambda@Edge:** small pieces of code that run close to viewers, for example to rewrite URLs, add security headers or redirect by country.
- **AWS Global Accelerator:** gives you two static anycast IP addresses and carries TCP and UDP traffic from the nearest edge location to your app over the AWS network.

Every one of these services is about the path between the user and your app. None of them replaces your servers in the Region.

---

## 4. How a Cache Hit and a Miss Work

Every object CloudFront stores has a **TTL**, the time to live. While the copy is fresh, the POP answers by itself. When it expires or was never there, the POP fetches it again.

![Decision flow from top to bottom. A white node, Request reaches the edge, GET /images/kurta.webp, leads to a yellow decision node, In cache and fresh? The yes branch goes to a black node, Hit from cloudfront, served in a few milliseconds. The no branch goes to a white node, Miss from cloudfront, ask the regional cache, then the origin. That leads to a white node, Store a copy, kept for the TTL.](../images/aws-edge-locations/1796032880712-460705334.png)

*A hit never touches your servers. A miss costs one trip to the origin, and then the copy serves everyone nearby.*

The TTL comes from two places. The **cache policy** on the distribution sets a minimum, default and maximum TTL. Inside those limits, CloudFront respects the `Cache-Control` header your origin sends. So the cleanest fix is to set that header when you upload files.

```bash
aws s3 cp ./images s3://kartik-shop-assets/images --recursive \
  --cache-control "public, max-age=604800" \
  --content-type image/webp
```

*Uploads the product photos with a 7 day cache lifetime. 604800 is seconds in a week.*

The AWS managed cache policy called **CachingOptimized** is a good default for static files. It uses a default TTL of one day and a maximum of one year, and it can store gzip and Brotli versions of files when compression is turned on for the behaviour.

---

## 5. Seeing the Edge with Your Own Eyes

You do not need the console to check which edge location served you. CloudFront adds headers to every response. Run this from your laptop against any CloudFront URL.

```bash
curl -sI https://d1a2b3c4d5e6f7.cloudfront.net/images/sale/kurta-red.webp
```

*`-s` hides the progress bar and `-I` asks only for the headers.*

From a laptop in Jaipur the output looks like this; your POP code and timings will differ.

```plaintext
HTTP/2 200
content-type: image/webp
content-length: 184213
date: Sat, 28 Nov 2026 06:42:11 GMT
last-modified: Tue, 24 Nov 2026 10:15:02 GMT
cache-control: public, max-age=604800
server: AmazonS3
x-cache: Hit from cloudfront
via: 1.1 3f8a1c2d9e7b6a5f4c3d2e1b0a9f8e7d.cloudfront.net (CloudFront)
x-amz-cf-pop: DEL54-P2
x-amz-cf-id: 9kQ2hX7vT1mLpR4sYc8bN3wZ0aEuJ6dF5gHi2oKqVtW1rYx_AbCdEg==
age: 5120
```

- **x-cache:** *Hit from cloudfront* means the POP served it from cache. *Miss from cloudfront* means it went upstream.
- **x-amz-cf-pop:** the edge location that answered. The first three letters are usually the nearest airport code, so DEL is New Delhi, BOM is Mumbai and DXB is Dubai.
- **age:** how many seconds this copy has been in the cache.

Kartik wrote a tiny script to check several files at once after every deploy.

```bash
#!/usr/bin/env bash
set -euo pipefail

base="https://d1a2b3c4d5e6f7.cloudfront.net"

for path in /images/sale/kurta-red.webp /images/sale/saree-blue.webp /js/app.js; do
  headers=$(curl -sI "${base}${path}" | tr -d '\r')
  cache=$(printf '%s\n' "$headers" | grep -i '^x-cache:' | cut -d' ' -f2-)
  pop=$(printf '%s\n' "$headers" | grep -i '^x-amz-cf-pop:' | cut -d' ' -f2)
  printf '%-32s %-22s %s\n' "$path" "$cache" "$pop"
done
```

*check-edge.sh: prints the cache result and the POP for each path.*

```plaintext
/images/sale/kurta-red.webp      Hit from cloudfront    DEL54-P2
/images/sale/saree-blue.webp     Miss from cloudfront   DEL54-P2
/js/app.js                       Hit from cloudfront    DEL54-P2
```

---

## 6. Invalidations and Price Classes

#### When a cached file is wrong

Long TTLs are great until marketing replaces a banner and the old one keeps showing. You can tell CloudFront to drop cached copies with an invalidation.

```bash
aws cloudfront create-invalidation \
  --distribution-id E2QWRUHAPOMQZL \
  --paths "/images/banners/*"
```

*A wildcard path counts as one path. The first 1,000 paths each month are free.*

```plaintext
{
    "Location": "https://cloudfront.amazonaws.com/2020-05-31/distribution/E2QWRUHAPOMQZL/invalidation/I2J0I21PCUYOIK",
    "Invalidation": {
        "Id": "I2J0I21PCUYOIK",
        "Status": "InProgress",
        "CreateTime": "2026-11-28T06:50:12.412Z",
        "InvalidationBatch": {
            "Paths": {
                "Quantity": 1,
                "Items": [
                    "/images/banners/*"
                ]
            },
            "CallerReference": "cli-1795762212-581234"
        }
    }
}
```

A better habit for files that change often is versioned names, such as `app.3f9c1.js`. A new build gets a new name, so nothing needs invalidating.

#### Choosing where you pay

Price classes decide which edge locations a distribution may use. `PriceClass_100` uses the cheapest areas, mainly North America and Europe. `PriceClass_200` adds most of Asia, including India, plus the Middle East and Africa. `PriceClass_All` uses every edge location. For an Indian audience, PriceClass_100 is a trap: your users would be served from far away POPs.

---

## 7. Kartik's Sale, Fixed Properly

1. **Move images to S3:** sync the product photos to a private bucket in ap-south-1 with a 7 day `Cache-Control` header.
2. **Create a distribution:** S3 as the origin, Origin Access Control so only CloudFront can read the bucket, CachingOptimized policy and PriceClass_200.
3. **Add the domain:** request a certificate for `images.example-shop.in` in ACM in `us-east-1`, attach it, and point the record at CloudFront with a Route 53 alias.
4. **Switch the site:** change image URLs in the templates to the new domain and deploy.
5. **Protect it:** attach a WAF web ACL with a rate based rule so bots cannot scrape every photo.
6. **Verify:** run `check-edge.sh` and watch the cache hit rate graph in the CloudFront console.

> 💡 **What changed for Kartik**
> 
> The next sale weekend had twice the traffic. The cache hit rate settled at 94%, so the two EC2 servers only handled HTML and checkout. Pages loaded in about 1.2 seconds in Jaipur and under 2 seconds in Dubai. Data sent from AWS origins to CloudFront is free, and CloudFront's own transfer cost less than the old EC2 bill, so the daily image cost fell by more than half.

---

## 8. Common Myths

**✅ Pros**

- Reality: edge locations only cache, route and filter. Your EC2, RDS and Lambda still run in a Region.
- Reality: CloudFront helps dynamic sites too, because uncached requests ride the AWS network from the nearest POP.
- Reality: you never choose a POP. AWS routes each user to the best one automatically.
- Reality: Regions and edge locations are different things, and there are many more edge locations.

**❌ Cons**

- Myth: I can deploy my backend into the Delhi edge location.
- Myth: a CDN is only useful for images and video.
- Myth: I have to pick which edge location serves Chennai users.
- Myth: every edge location is a small Region.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using PriceClass_100 for Indian users | Shoppers are served from POPs in Europe or the US | Use PriceClass_200 or PriceClass_All |
| Requesting the CloudFront certificate in ap-south-1 | The certificate does not appear in the distribution settings | Request it in ACM in us-east-1 |
| No Cache-Control header and tiny TTLs | Almost every request is a miss and hits the origin | Set max-age on uploads and use a managed cache policy |
| Invalidating /* after every deploy | Caches empty out and the origin gets a spike | Use versioned file names for JS and CSS |
| Leaving the S3 bucket public | People bypass CloudFront and WAF entirely | Keep the bucket private and use Origin Access Control |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is an edge location? | A POP near users used by CloudFront, Route 53, WAF and Shield; no EC2 there |
| Edge location vs Availability Zone? | AZs run your workloads inside a Region; edges cache, route and filter near users |
| What is a regional edge cache? | A bigger cache layer between POPs and the origin that raises the hit rate |
| How do you know a response came from cache? | x-cache header, x-amz-cf-pop for the POP, age for how long it was cached |
| How do you remove a stale file? | Invalidation, or better, versioned file names |

#### A weak answer and a strong one

> Edge locations are small data centres where AWS stores copies of our website so it loads fast.

> Edge locations are AWS points of presence in hundreds of cities, separate from Regions. CloudFront caches content there, Route 53 answers DNS from them and WAF filters traffic there. A miss goes to a regional edge cache and then the origin. On a sale site I moved product images to S3 behind CloudFront, checked x-cache and x-amz-cf-pop with curl, and the hit rate reached 94%, which took the load off our EC2 servers.

The strong answer names the services, explains the miss path and proves it with a real check and a number.

---

## 11. Try This Today

This costs nothing within the CloudFront free tier of 1 TB out and 10 million requests a month.

- **Step 1:** create a private S3 bucket in ap-south-1 and upload two images with `--cache-control "public, max-age=3600"`.
- **Step 2:** create a CloudFront distribution with the bucket as origin, Origin Access Control and the CachingOptimized policy.
- **Step 3:** run `curl -sI` on one image twice and compare `x-cache` and `age`.
- **Step 4:** note the `x-amz-cf-pop` code and look up which city it is.
- **Step 5:** replace one image, invalidate its path and confirm the new version is served. Then disable and delete the distribution.

---

## 12. Key Takeaways

- Edge locations are AWS points of presence near users, far more numerous than Regions.
- CloudFront, Route 53, WAF, Shield and Global Accelerator use them; your servers do not run there.
- A miss goes POP, then regional edge cache, then origin, and a copy is stored on the way back.
- x-cache, x-amz-cf-pop and age headers tell you exactly what the edge did.
- Use Cache-Control headers, versioned file names and the right price class for Indian users.
- Next up is **AWS Well-Architected Framework**, which gives you six pillars to check whether a design like Kartik's is secure, reliable and cost effective.
