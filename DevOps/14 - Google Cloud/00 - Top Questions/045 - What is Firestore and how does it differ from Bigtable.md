# What is Firestore and how does it differ from Bigtable

*Google Cloud › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-firestore-and-how-does-it-differ-from-bigtable

#### **Interviewer:**

What is Firestore and how does it differ from Bigtable?

#### **Himanshu:**

Firestore is a fully managed document database optimized for mobile and web application development with real time synchronization.

Bigtable is a wide column NoSQL database built for massive scale analytical and high throughput workloads rather than typical application data.

#### **Interviewer:**

Why would an application choose Firestore's document model over Bigtable's wide column approach for typical application development?

#### **Himanshu:**

- Firestore's document model maps naturally to how application developers typically think about structured data
- Its real time synchronization feature directly supports building responsive interactive applications
- Bigtable's wide column model is optimized for a fundamentally different kind of massive scale analytical workload

#### **Interviewer:**

What kind of workload would clearly favor Bigtable's architecture over Firestore's application friendly document model?

#### **Himanshu:**

A massive scale time series or analytical workload processing billions of rows fits Bigtable's wide column architecture far better.

Firestore was never designed to handle that kind of raw analytical throughput at Bigtable's scale.

#### **Interviewer:**

Would you ever use both Firestore and Bigtable together within the same overall application architecture?

#### **Himanshu:**

Yes some architectures use Firestore for application facing data while Bigtable handles a separate high volume analytical pipeline.

That combination lets each database optimize for the specific kind of workload it was originally designed to handle best.

#### **Interviewer:**

Have you chosen between Firestore and Bigtable for a real workload based on its actual data model and scale requirements?

#### **Himanshu:**

Yes a mobile application's user facing data used Firestore given how naturally its document model matched the application's data structure.

A separate high volume telemetry pipeline on the same team needed Bigtable given its massive scale analytical throughput requirement.

Both choices reflected matching the database to the real workload characteristics rather than defaulting to one option for everything.
