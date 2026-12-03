# How would you manage environment specific configuration without rebuilding the artifact

*CI/CD › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-how-would-you-manage-environment-specific-configuration-without-rebuilding-the-artifact

#### **Interviewer:**

How would you manage environment specific configuration without rebuilding the artifact for each environment?

#### **Himanshu:**

Injecting configuration at deploy time or runtime through environment variables config maps or a external configuration service.

The artifact itself stays completely unchanged. Only the configuration supplied to it differs per environment.

#### **Interviewer:**

What are the actual different mechanisms teams commonly use to inject this environment specific configuration?

#### **Himanshu:**

- Environment variables set at deploy time for each specific environment
- A mounted configuration file or config map specific to that environment
- A external configuration service the application queries at startup

#### **Interviewer:**

Why does injecting configuration this way matter for keeping artifact promotion safe and consistent?

#### **Himanshu:**

Because the artifact never needs to know or care which environment it is running in. It simply reads whatever configuration is supplied to it wherever it happens to run.

That clean separation is exactly what makes it safe to promote the same unchanged artifact through every environment without any code level differences between them.

#### **Interviewer:**

What would go wrong if environment specific values were hardcoded directly into the artifact instead of injected this way?

#### **Himanshu:**

You would need a separate build per environment. Defeating the entire purpose of promotion and reintroducing the exact rebuild risk discussed earlier.

Hardcoding environment values is one of the most common root causes teams point to when explaining why they ended up rebuilding separately per environment in the first place.

#### **Interviewer:**

Have you refactored a real application away from hardcoded environment values toward injected configuration?

#### **Himanshu:**

Yes an older application had environment specific values hardcoded directly in its own source code. Requiring a separate build for each environment.

Refactoring it to read that same configuration from environment variables injected at deploy time let us finally adopt proper artifact promotion for that specific application.

That refactor was worth the upfront effort since it eliminated the rebuild per environment risk we had been unknowingly carrying for that application the whole time.
