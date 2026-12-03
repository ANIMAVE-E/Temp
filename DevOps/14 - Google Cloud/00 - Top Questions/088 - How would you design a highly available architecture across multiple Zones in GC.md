# How would you design a highly available architecture across multiple Zones in GCP

*Google Cloud › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-how-would-you-design-a-highly-available-architecture-across-multiple-zones-in-gcp

#### **Interviewer:**

How would you design a highly available architecture across multiple Zones in GCP?

#### **Himanshu:**

Spread instances of the same service across multiple Zones within a Region behind a load balancer that health checks each instance.

A managed instance group with autohealing and a regional persistent disk setup further reinforces that availability across Zone failures.

#### **Interviewer:**

Why does spreading instances across Zones rather than concentrating them in one Zone matter for real availability guarantees?

#### **Himanshu:**

- A single Zone's power cooling or networking failure could take down every instance concentrated there at once
- Distributing instances across Zones means one Zone's failure only removes a portion of total capacity
- The load balancer then routes traffic away from the failed Zone to the Zones that remain healthy

#### **Interviewer:**

What role does the load balancer's health checking play in this multi Zone design beyond simply distributing traffic?

#### **Himanshu:**

Health checking detects unhealthy instances and stops routing traffic to them well before a user would notice a failed request.

That detection combined with autohealing keeps the overall service available even as individual instances or Zones experience problems.

#### **Interviewer:**

Would you consider a design highly available if it used multiple Zones but only ran a single instance in total?

#### **Himanshu:**

No a single instance regardless of which Zone it runs in still represents a single point of failure for the whole service.

True high availability requires enough redundant capacity across Zones to absorb the loss of any one Zone entirely.

#### **Interviewer:**

Have you designed a real multi Zone architecture that survived an actual Zone level failure in production?

#### **Himanshu:**

Yes a service ran across three Zones behind a regional load balancer with a managed instance group handling autohealing.

A later Zone level issue took down a third of the capacity while the load balancer routed all traffic to the remaining healthy Zones.

Users saw no visible impact which validated the earlier investment in that multi Zone design.
