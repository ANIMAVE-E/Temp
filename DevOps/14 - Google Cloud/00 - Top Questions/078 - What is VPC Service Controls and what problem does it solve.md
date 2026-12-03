# What is VPC Service Controls and what problem does it solve

*Google Cloud › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-vpc-service-controls-and-what-problem-does-it-solve

#### **Interviewer:**

What is VPC Service Controls and what problem does it solve?

#### **Himanshu:**

VPC Service Controls creates a security perimeter around GCP resources restricting data movement even for properly authenticated requests.

It solves the problem of data exfiltration where a compromised credential could otherwise move sensitive data outside the organization's boundary.

#### **Interviewer:**

Why would a properly authenticated request still be a risk that VPC Service Controls specifically needs to address?

#### **Himanshu:**

- A stolen or compromised credential still passes normal authentication checks despite being used maliciously
- IAM alone controls who can act but not necessarily where data can move once that access is granted
- VPC Service Controls adds a perimeter boundary stopping data movement regardless of how valid the credential appears

#### **Interviewer:**

What kind of incident would VPC Service Controls specifically prevent that IAM permissions alone would not stop?

#### **Himanshu:**

A compromised service account credential being used to copy sensitive data to an external unauthorized project or location.

IAM might correctly authenticate that request while VPC Service Controls blocks the data from crossing the defined perimeter at all.

#### **Interviewer:**

Would you apply VPC Service Controls uniformly across every project or scope it to specifically sensitive workloads?

#### **Himanshu:**

Scope it deliberately to projects handling truly sensitive data since a blanket perimeter can complicate legitimate cross project workflows.

That targeted scoping balances security benefit against the added complexity a broad perimeter would introduce.

#### **Interviewer:**

Have you implemented VPC Service Controls to protect a specific sensitive workload from a real data exfiltration risk?

#### **Himanshu:**

Yes a project handling regulated customer data needed protection against a compromised credential moving that data externally.

Wrapping that project in a VPC Service Controls perimeter blocked exactly that kind of exfiltration path even with valid credentials.

That implementation directly addressed a specific identified risk rather than being applied as a blanket default everywhere.
