# How would you pass runtime configuration into a container without rebuilding the image

*Docker › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-how-would-you-pass-runtime-configuration-into-a-container-without-rebuilding-the-image

#### **Interviewer:**

How would you pass runtime configuration into a container without needing to rebuild the image itself?

#### **Himanshu:**

Environment variables passed with -e on docker run or through an orchestrator's own configuration are the most common approach.

Mounted configuration files via a volume are another common option particularly useful for complex structured configuration.

#### **Interviewer:**

When would you prefer a mounted config file over plain environment variables for this specific purpose?

#### **Himanshu:**

- When the configuration is complex structured nested data rather than simple flat key value pairs
- When the same configuration format is shared and reused across multiple environments or services
- When the application itself already expects to read a specific config file format natively

#### **Interviewer:**

Are there other mechanisms for delivering runtime configuration into a container beyond environment variables and mounted files?

#### **Himanshu:**

A configuration service fetched by the application itself at startup is another legitimate option.

Particularly useful when configuration needs to change dynamically while the application is already running.

#### **Interviewer:**

How does this general principle connect to the broader idea of building a single image that can run reliably in multiple environments?

#### **Himanshu:**

It is really the same underlying idea seen from a slightly different angle.

The image should contain your application while environment specific values should be supplied entirely at runtime.

#### **Interviewer:**

Have you had to migrate a service away from baking configuration into the image toward proper runtime configuration?

#### **Himanshu:**

Yes. An early service had its API base URL hardcoded directly into the image at build time.

Moving that value to a runtime environment variable meant we could finally build one image and promote that exact same tested image straight to production.
