# What is Cloud CDN and how does it integrate with a load balancer

*Google Cloud › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-cloud-cdn-and-how-does-it-integrate-with-a-load-balancer

#### **Interviewer:**

What is Cloud CDN and how does it integrate with a load balancer?

#### **Himanshu:**

Cloud CDN caches content at edge locations close to users reducing latency and load on backend origin servers.

It integrates directly with GCP's global HTTP load balancer requiring no separate infrastructure beyond enabling the feature on existing backends.

#### **Interviewer:**

Why does this tight integration with the load balancer matter compared to running a separate standalone CDN service?

#### **Himanshu:**

- Integration means traffic already passing through the load balancer can be cached without any additional routing complexity
- It avoids the operational overhead of managing a separate dedicated CDN service alongside the load balancer
- That combined approach simplifies the overall architecture while still providing real caching benefit

#### **Interviewer:**

What kind of content would be a good candidate for Cloud CDN caching versus content that should never be cached?

#### **Himanshu:**

Static assets like images stylesheets and scripts fit CDN caching well while personalized or frequently changing dynamic content generally should not.

Caching dynamic personalized content risks serving stale or incorrect data to users who should each see their own specific content.

#### **Interviewer:**

Would you enable Cloud CDN for every backend behind a load balancer or only ones serving truly cacheable content?

#### **Himanshu:**

Reserve it for backends serving content that truly benefits from caching rather than enabling it universally without consideration.

Enabling CDN on a backend serving purely dynamic uncacheable content provides no real benefit and adds unnecessary configuration.

#### **Interviewer:**

Have you enabled Cloud CDN for a real workload and seen a measurable improvement in latency or backend load?

#### **Himanshu:**

Yes a website serving heavy static assets saw significantly reduced backend load and faster load times once Cloud CDN was enabled.

That improvement came directly from serving cached content at the edge rather than hitting the origin server for every single request.

It was a clear demonstration of how much value CDN caching adds for truly cacheable static content.
