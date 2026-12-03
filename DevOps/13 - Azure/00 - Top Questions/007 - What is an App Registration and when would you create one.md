# What is an App Registration and when would you create one

*Azure › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-what-is-an-app-registration-and-when-would-you-create-one

#### **Interviewer:**

What is an App Registration and when would you create one?

#### **Himanshu:**

An App Registration defines an application's identity within Entra ID including its permissions and authentication configuration.

You would create one when building an application that needs to authenticate users or call APIs secured by Entra ID.

#### **Interviewer:**

Why does an application need this formal registration rather than simply authenticating with a generic set of credentials?

#### **Himanshu:**

- Registration establishes a distinct identity for the application that can be granted specific scoped permissions
- It also enables features like single sign on and consent flows that generic credentials could not support
- That formal registration is foundational to how Entra ID manages application level identity and access

#### **Interviewer:**

What information would a typical App Registration define beyond just the application's basic identity?

#### **Himanshu:**

Redirect URIs API permissions and authentication settings like whether the app supports single or multi tenant scenarios.

Those settings together define exactly how the application integrates with Entra ID's authentication and authorization flows.

#### **Interviewer:**

Would every Azure resource need its own App Registration or is this specific to certain kinds of applications?

#### **Himanshu:**

It is specific to applications needing to authenticate users or call protected APIs rather than every possible Azure resource.

Simple infrastructure resources often use Managed Identity instead without needing a full App Registration at all.

#### **Interviewer:**

Have you set up an App Registration for a real application and configured its permissions to access a protected API?

#### **Himanshu:**

Yes a web application needed to call a protected internal API and required an App Registration defining its specific permission scope.

Configuring that registration carefully with only the exact API permissions needed followed the same least privilege principle as any other identity.

It was a foundational step that had to be done correctly before the application could authenticate and call that API successfully at all.
