# What is a GitHub Actions matrix build used for

*CI/CD › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-is-a-github-actions-matrix-build-used-for

#### **Interviewer:**

What is a GitHub Actions matrix build used for?

#### **Himanshu:**

Running the exact same job across multiple combinations of variables. Different operating systems or different language versions for example.

It lets you test against many combinations without needing to manually write a separate job definition for each one.

#### **Interviewer:**

What would a concrete matrix definition look like for testing across multiple operating systems and language versions together?

#### **Himanshu:**

- Defining an operating system dimension with several values
- Defining a language version dimension with several values
- GitHub Actions automatically generates a job for every combination of those dimensions

#### **Interviewer:**

Why would a team want to test across every single one of these combinations rather than just testing against one representative environment?

#### **Himanshu:**

Because a compatibility issue might only surface on a specific combination. Something that only fails on an older language version on a specific operating system for example.

Testing broadly across the matrix catches these narrow compatibility issues that testing against just one environment would completely miss.

#### **Interviewer:**

Does a large matrix come with any real tradeoff worth considering?

#### **Himanshu:**

Yes real cost and time tradeoff. Each combination runs as its own separate job consuming real compute time and adding to your overall workflow duration.

Being deliberate about which combinations matter rather than testing every theoretically possible combination keeps that cost reasonable.

#### **Interviewer:**

Have you used a matrix build to catch a compatibility issue that testing against just one environment would have missed?

#### **Himanshu:**

Yes a matrix testing across several language runtime versions caught a compatibility issue that only appeared on one specific older version we still needed to support.

Testing against just our primary development version alone would have completely missed that issue until a user on that older version ran into it in production.

That catch alone justified the added compute cost of running our full matrix on every single pull request rather than only testing against one representative environment.
