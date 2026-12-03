# What is layer squashing and when would you use it

*Docker › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-is-layer-squashing-and-when-would-you-use-it

#### **Interviewer:**

What is layer squashing and when would you want to use it?

#### **Himanshu:**

It flattens every layer of a built image down into a single combined layer.

Docker build --squash produces an image where all the intermediate layer history is gone.

#### **Interviewer:**

What is the actual benefit of squashing layers down into just one compared to keeping them separate?

#### **Himanshu:**

It can meaningfully reduce final image size when a file is deleted in a later layer but still exists in an earlier one.

It also strips away the entire build history which can be a security benefit too.

#### **Interviewer:**

What is the actual downside or tradeoff of squashing given it sounds purely beneficial at first glance?

#### **Himanshu:**

- You lose all layer level caching benefit for that specific squashed image
- You also lose the ability for multiple images to share common underlying layers
- The build history itself is gone which can make debugging exactly how the image was built considerably harder

#### **Interviewer:**

Given that real tradeoff when would squashing be the right call to make?

#### **Himanshu:**

For a final rarely rebuilt release image squashing can make good sense.

For something rebuilt frequently the loss of caching benefit usually outweighs the size reduction.

#### **Interviewer:**

Have you used image squashing for a real specific purpose in production?

#### **Himanshu:**

Yes. For a final release image specifically distributed to external customers squashing gave us a smaller final image.

For our everyday internal development images we deliberately did not use squashing since caching mattered more there.
