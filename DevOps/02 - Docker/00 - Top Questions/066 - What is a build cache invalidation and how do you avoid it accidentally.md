# What is a build cache invalidation and how do you avoid it accidentally

*Docker › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-is-a-build-cache-invalidation-and-how-do-you-avoid-it-accidentally

#### **Interviewer:**

What is build cache invalidation in Docker and how do you avoid triggering it accidentally?

#### **Himanshu:**

It is when a layer's cache is considered no longer valid forcing Docker to rebuild that layer and every layer after it.

Avoiding accidental invalidation mostly comes down to understanding what makes Docker decide a layer's cache is no longer valid.

#### **Interviewer:**

What triggers cache invalidation for a given layer?

#### **Himanshu:**

- For RUN the instruction's exact command text changing invalidates its cache
- For COPY and ADD a change in the content of the files being copied invalidates the cache not just their names
- Once any single layer is invalidated every subsequent layer is invalidated too regardless of whether those instructions themselves changed

#### **Interviewer:**

What is a common easy to make mistake that accidentally invalidates the cache more often than necessary?

#### **Himanshu:**

Copying the entire project directory in one broad COPY instruction placed early in the Dockerfile is probably the most common one.

Even an unrelated file change like a README edit invalidates that layer's cache and every layer after it too.

#### **Interviewer:**

How would you restructure a Dockerfile to avoid that specific problem?

#### **Himanshu:**

Copy only the specific files each instruction needs as narrowly as possible.

Do it as late as possible in the file for anything that changes frequently.

Copying just a dependency manifest first is the classic version of this pattern.

#### **Interviewer:**

Have you had to restructure a real Dockerfile specifically to fix excessive unnecessary cache invalidation?

#### **Himanshu:**

Yes. A Dockerfile was copying the entire repository including documentation and configuration files unrelated to the actual application code.

Any change anywhere in that repository invalidated the entire build cache from that point forward.

Splitting that broad copy into narrower purpose specific instructions brought typical build times down dramatically.
