# Why does layer order in a Dockerfile matter for caching

*Docker › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-why-does-layer-order-in-a-dockerfile-matter-for-caching

#### **Interviewer:**

Why does the order of instructions in a Dockerfile matter for build caching?

#### **Himanshu:**

Docker's build cache works sequentially from the top of the Dockerfile down.

The moment one instruction's layer changes or is invalidated every single layer after it has to be rebuilt too.

Even if those later instructions themselves have not changed at all.

#### **Interviewer:**

Can you walk through a concrete example of how getting this order wrong hurts build time?

#### **Himanshu:**

Imagine a Dockerfile that copies the entire application source code first then installs dependencies afterward.

Every single code change even a tiny one line fix invalidates that COPY layer's cache.

That then invalidates the dependency install layer right after it too even though the actual dependencies never changed.

That means a full dependency reinstall on every single build purely because of instruction ordering.

#### **Interviewer:**

How would you reorder that Dockerfile to fix it?

#### **Himanshu:**

- Copy just the dependency manifest file first such as package.json or requirements.txt
- Install dependencies based on just that manifest
- Only after that copy the rest of the application source code

Now a code only change invalidates just the final COPY layer and whatever comes after it.

The dependency install layer stays cached since its actual input the manifest file has not changed.

#### **Interviewer:**

Is there a general principle for ordering instructions well beyond just this one dependency install example?

#### **Himanshu:**

Put instructions that change rarely near the top and instructions that change frequently near the bottom.

Base image selection. System package installation. Dependency installation. These tend to change rarely and belong early.

Application source code which changes on nearly every commit belongs as late as possible.

Thinking about the actual change frequency of each instruction is really the whole trick to getting good cache reuse.

#### **Interviewer:**

Have you measured a real build time improvement from reordering a Dockerfile like this?

#### **Himanshu:**

Yes. One service's Dockerfile had dependency installation happening after the full source copy.

CI builds were taking around four minutes for even a one line change since the full dependency reinstall dominated the build time.

Reordering it so dependency installation happened before the source code copy brought that same one line change build down to under thirty seconds.

The cached dependency layer could now be reused.

That single reordering change had a bigger impact on CI pipeline speed than almost anything else we tried on that particular service.
