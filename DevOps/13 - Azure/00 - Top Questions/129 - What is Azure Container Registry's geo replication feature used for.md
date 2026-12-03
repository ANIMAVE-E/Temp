# What is Azure Container Registry's geo replication feature used for

*Azure › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-what-is-azure-container-registrys-geo-replication-feature-used-for

#### **Interviewer:**

What is Azure Container Registry's geo replication feature used for?

#### **Himanshu:**

Geo replication automatically copies container images across multiple regions maintaining a single registry with regional replicas.

It is used to reduce pull latency for deployments in different regions and to provide resilience against a single region outage.

#### **Interviewer:**

Why does reducing pull latency matter so much for deployments happening across multiple geographically distant regions?

#### **Himanshu:**

- Pulling an image from a distant region adds real latency that slows down deployment and scaling operations
- A local regional replica lets deployments pull images quickly regardless of where the primary registry lives
- That speed matters especially for time sensitive scaling events needing new instances to start quickly

#### **Interviewer:**

What resilience benefit does geo replication provide beyond just the latency improvement?

#### **Himanshu:**

If one region's replica becomes unavailable deployments in other regions can continue pulling from their own local unaffected replica.

That resilience means a single region registry outage does not necessarily block deployments happening in unaffected regions.

#### **Interviewer:**

Would you enable geo replication for a registry serving only a single region deployment with no multi region footprint?

#### **Himanshu:**

No geo replication's value is specifically for multi region scenarios so a single region deployment gets little benefit from it.

Enabling it without that real multi region need adds unnecessary cost without a corresponding practical benefit.

#### **Interviewer:**

Have you enabled geo replication for a container registry serving a truly multi region deployment and seen a real improvement?

#### **Himanshu:**

Yes a multi region deployment was experiencing slow image pulls in regions distant from the primary registry location.

Enabling geo replication gave each region a local replica which dramatically reduced pull latency and improved deployment speed everywhere.

That change also gave the team confidence that a single region outage would not block deployments happening in unaffected regions.
