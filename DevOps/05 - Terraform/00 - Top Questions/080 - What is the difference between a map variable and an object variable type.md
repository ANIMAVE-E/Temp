# What is the difference between a map variable and an object variable type

*Terraform › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-is-the-difference-between-a-map-variable-and-an-object-variable-type

#### **Interviewer:**

What is the actual difference between a map variable and an object variable type?

#### **Himanshu:**

A map requires every value to be the exact same type. Every entry must share that one consistent type.

An object allows different named attributes each with their own distinct type. A fixed structure with heterogeneous fields.

#### **Interviewer:**

Can you give a concrete example showing when you would reach for one type over the other?

#### **Himanshu:**

- A map works well for something like a set of tags where every value is a string
- An object works well for something like server configuration with a mix of string numeric and boolean fields
- Choosing the wrong one either forces awkward type coercion or loses useful structure

#### **Interviewer:**

What would go wrong if you tried using a map for data that needed an object's heterogeneous structure?

#### **Himanshu:**

You would be forced to make every value the same type. Often meaning converting numbers and booleans to strings just to satisfy the map's uniform type requirement.

That loses real type safety and makes the variable's actual intended structure much less clear to anyone reading the configuration later.

#### **Interviewer:**

Does Terraform validate that values passed into an object variable match its declared structure?

#### **Himanshu:**

Yes it validates each declared attribute against its specified type and will error clearly if something does not match.

This validation is one of the real benefits of using object types over a looser map when your data has fixed heterogeneous structure.

#### **Interviewer:**

Have you chosen the wrong type between map and object for a real variable and had to refactor it later?

#### **Himanshu:**

Yes we originally modeled server configuration as a map which forced us to represent a numeric port value as a string just to fit the map's uniform type constraint.

Refactoring it to a proper object type with distinct typed attributes for each field cleaned up the configuration significantly and caught a couple of type mismatches we had not noticed while everything was loosely typed as strings.

It was a good lesson that choosing the right variable type upfront based on the actual shape of your data saves real refactoring effort down the line.
