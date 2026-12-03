# What is the twelve factor app principle around config and how does it apply to containers

*Docker › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-is-the-twelve-factor-app-principle-around-config-and-how-does-it-apply-to-containers

#### **Interviewer:**

What is the twelve factor app principle around configuration and how does it apply to containers?

#### **Himanshu:**

The methodology says configuration that varies between deployment environments should live entirely in the environment itself not in the code.

For containers this maps very naturally onto runtime environment variables.

#### **Interviewer:**

What counts as config under this principle versus something that belongs in the code itself?

#### **Himanshu:**

- Database connection strings and API keys vary meaningfully between environments
- Feature flags that differ meaningfully by environment
- Anything that would need to change if you deployed the exact same codebase elsewhere

#### **Interviewer:**

Why does strictly separating config from code matter beyond it being a widely followed convention?

#### **Himanshu:**

It directly enables the build once deploy everywhere pattern that makes containers valuable in the first place.

If configuration were baked directly into the image you would need a separate build for every single environment.

#### **Interviewer:**

Does this twelve factor config principle also have anything meaningful to say about secrets specifically?

#### **Himanshu:**

The original methodology treats secrets the same as any other config value delivered through the environment.

In practice most teams go a step further for secrets specifically using a dedicated secrets management system.

#### **Interviewer:**

Have you seen a real service violate this specific config principle and what practical problem did it cause?

#### **Himanshu:**

Yes. An early service had its database connection string hardcoded directly in the code.

Every single environment change required an actual code change and a full redeploy just to update that one value.

Refactoring it to read from an environment variable instead meaningfully reduced the risk of accidentally deploying a staging value into production.
