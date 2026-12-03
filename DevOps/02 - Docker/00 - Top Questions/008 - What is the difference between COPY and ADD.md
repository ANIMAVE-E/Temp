# What is the difference between COPY and ADD

*Docker › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-is-the-difference-between-copy-and-add

#### **Interviewer:**

What is the difference between COPY and ADD in a Dockerfile?

#### **Himanshu:**

COPY does exactly what its name says. It copies files or directories from the build context into the image.

ADD does that too but also has extra behavior. Automatically extracting local tar archives and supporting remote URLs as a source.

#### **Interviewer:**

Given ADD can do more why is COPY generally recommended over it?

#### **Himanshu:**

Because ADD's extra behaviors are often surprising and not what someone intended.

Someone using ADD to copy a tar file expecting a straight file copy might be surprised to find it automatically extracted instead.

COPY has one job and does only that job. That makes a Dockerfile easier to read and reason about.

#### **Interviewer:**

Is downloading a file from a URL using ADD ever a bad idea beyond just readability concerns?

#### **Himanshu:**

Yes. Using ADD to pull a remote file gives you no layer caching benefit tied to whether that remote content changed.

It also gives you no way to verify the downloaded content's integrity.

A RUN instruction using curl or wget combined with an explicit checksum verification step gives you both better visibility and an actual integrity check.

#### **Interviewer:**

So is there ever a legitimate case where ADD is the right choice?

#### **Himanshu:**

The one case where ADD's automatic extraction is useful is unpacking a local tar archive as part of setting up a base filesystem.

Outside of that fairly narrow case COPY is the safer clearer default.

That is what most Dockerfile style guides and linters recommend unless you specifically need ADD's extraction behavior.

#### **Interviewer:**

Have you had to fix a Dockerfile that was using ADD incorrectly?

#### **Himanshu:**

Yes. A Dockerfile used ADD to copy a plain zip file into the image.

It took a teammate a while to realize the file was arriving already extracted rather than as the zip they expected. ADD only auto extracts tar formats not zip.

The unexpected extra behavior was confusing enough on its own that we just switched to COPY everywhere in that Dockerfile.

We also added a lint rule flagging ADD usage without an explicit justification going forward.
