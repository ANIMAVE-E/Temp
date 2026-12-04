# TypeScript

*skill roadmap* · about 120 hours · Languages / Platforms, Web Development

> Everything you need to learn about TypeScript in 2026

Source: https://roadmap.algorithmxlr8.io/typescript

TypeScript is JavaScript with a static type system. It catches mistakes while you type, makes editors much smarter and keeps large codebases easier to change.
This roadmap goes from basic annotations to generics, utility and conditional types, configuration and real project setups. You should be comfortable with JavaScript before you begin.

## 1. Introduction

### Overview

Understand what TypeScript is and the problems it solves before writing types.

Lesson: https://algorithmxlr8.io/languages/javascript/module-27-typescript/js-types

- *official*: [TypeScript](https://www.typescriptlang.org/)
- *official*: [TypeScript Handbook](https://www.typescriptlang.org/docs/handbook/intro.html)
- *article*: [TypeScript](https://en.wikipedia.org/wiki/TypeScript)

### Why TypeScript

Catch errors early, get better autocomplete and document intent in code.

### Static versus dynamic typing

Types are checked before running instead of at runtime.

Lesson: https://algorithmxlr8.io/languages/javascript/module-27-typescript/js-types

### Type erasure

Types disappear after compilation. They never exist at runtime.

### TypeScript Playground

Experiment in the browser and view the compiled output.

- *tool*: [TS Playground](https://www.typescriptlang.org/play)

### Installing and running

Install with npm and compile with tsc or run directly with a tool like tsx.

### Editor support

VS Code uses the TypeScript language server for hints and refactors.

## 2. Basic Types

### Overview *(rec)*

The simple types you will use in every file.

Lesson: https://algorithmxlr8.io/languages/javascript/module-27-typescript/js-types

- *official*: [Everyday Types](https://www.typescriptlang.org/docs/handbook/2/everyday-types.html)

### Primitives

string, number, boolean, bigint and symbol.

### Arrays and tuples

Typed lists and fixed length arrays with known element types.

### any, unknown and never

Escape hatch, safe unknown and impossible values. Prefer unknown over any.

### null and undefined

Model missing values explicitly with strictNullChecks.

### Type inference

Let the compiler infer types and annotate only where needed.

### Type assertions

Tell the compiler you know better, and use it sparingly.

### Literal types

Exact values like "left" or 42 as types.

## 3. Functions and Objects

### Overview *(rec)*

Describe the shapes of data and the behavior of functions.

- *official*: [Object Types](https://www.typescriptlang.org/docs/handbook/2/objects.html)

### Function types

Parameter and return annotations, optional and default parameters.

### Object types

Describe shapes with required, optional and readonly properties.

Lesson: https://algorithmxlr8.io/languages/javascript/module-27-typescript/js-interfaces

### Interfaces

Named object contracts that can be extended and merged.

Lesson: https://algorithmxlr8.io/languages/javascript/module-27-typescript/js-interfaces

### Type aliases

Name any type, including unions and intersections.

Lesson: https://algorithmxlr8.io/languages/javascript/module-27-typescript/js-type-aliases

### Interface versus type

Know the differences and choose a team convention.

Lesson: https://algorithmxlr8.io/languages/javascript/module-27-typescript/js-type-aliases

### Overloads

Declare several call signatures for one function.

### Index signatures

Types for objects with dynamic keys.

### void and never returns

Types for functions that return nothing or never return.

### More

#### checkpoint

Checkpoint: Typed Basics. You can annotate functions and data shapes and read most compiler errors.

## 4. Unions and Narrowing

### Overview *(rec)*

Model values that can be one of several things and safely work with them.

Lesson: https://algorithmxlr8.io/languages/javascript/module-27-typescript/js-type-narrowing

- *official*: [Narrowing](https://www.typescriptlang.org/docs/handbook/2/narrowing.html)

### Union types

A value that is one of several types.

Lesson: https://algorithmxlr8.io/languages/javascript/module-27-typescript/js-union-types

### Intersection types

Combine several types into one.

Lesson: https://algorithmxlr8.io/languages/javascript/module-27-typescript/js-intersection-types

### Type guards

typeof, instanceof and the in operator narrow types in branches.

Lesson: https://algorithmxlr8.io/languages/javascript/module-27-typescript/js-type-guards

### Discriminated unions

A shared tag field lets the compiler narrow precisely.

Lesson: https://algorithmxlr8.io/languages/javascript/module-27-typescript/js-type-narrowing

### Custom type predicates

Functions that return value is Type.

Lesson: https://algorithmxlr8.io/languages/javascript/module-27-typescript/js-type-guards

### Exhaustiveness checking

Use never so missing cases become errors.

### Assertion functions

Throw unless a condition holds and narrow after.

## 5. Generics

### Overview *(rec)*

Write reusable code that keeps type information.

Lesson: https://algorithmxlr8.io/languages/javascript/module-27-typescript/js-generics

- *official*: [Generics](https://www.typescriptlang.org/docs/handbook/2/generics.html)

### Generic functions

Type parameters tie inputs and outputs together.

Lesson: https://algorithmxlr8.io/languages/javascript/module-27-typescript/js-generics

### Generic types

Interfaces, aliases and classes with type parameters.

Lesson: https://algorithmxlr8.io/languages/javascript/module-27-typescript/js-generics

### Constraints

Limit what a type parameter may be using extends.

Lesson: https://algorithmxlr8.io/languages/javascript/module-27-typescript/js-generics

### Default type parameters

Provide a fallback type.

### Generic inference

Understand how the compiler picks type arguments.

### Variance

Covariant and contravariant positions and why they matter.

### const type parameters

Preserve literal types from arguments.

## 6. Classes

### Overview *(rec)*

Object oriented features with static checking.

Lesson: https://algorithmxlr8.io/languages/javascript/module-9-classes/js-classes

- *official*: [Classes](https://www.typescriptlang.org/docs/handbook/2/classes.html)

### Class members

Properties, methods and constructors with types.

### Access modifiers

public, private and protected, versus true private hash fields.

Lesson: https://algorithmxlr8.io/languages/javascript/module-9-classes/js-private-fields

### Parameter properties

Shorthand for fields set from the constructor.

### Abstract classes

Define base behavior that must be completed by subclasses.

### Implementing interfaces

Make classes follow a contract.

### Decorators

Standard decorators for classes and members, and what frameworks use them for.

### this types

Typing this in methods and callbacks.

## 7. Utility and Mapped Types

### Overview *(rec)*

Build new types from existing ones instead of rewriting them.

Lesson: https://algorithmxlr8.io/languages/javascript/module-27-typescript/js-utility-types

- *official*: [Utility Types](https://www.typescriptlang.org/docs/handbook/utility-types.html)

### Partial, Required and Readonly

Change property modifiers in bulk.

Lesson: https://algorithmxlr8.io/languages/javascript/module-27-typescript/js-utility-types

### Pick and Omit

Select or remove properties.

Lesson: https://algorithmxlr8.io/languages/javascript/module-27-typescript/js-utility-types

### Record

Create an object type from keys and values.

Lesson: https://algorithmxlr8.io/languages/javascript/module-27-typescript/js-utility-types

### keyof and typeof

Read keys and types from values and types.

### Indexed access types

Look up property types with brackets.

- *official*: [Mapped Types](https://www.typescriptlang.org/docs/handbook/2/mapped-types.html)

### Mapped types

Transform every property in a type.

Lesson: https://algorithmxlr8.io/languages/javascript/module-27-typescript/js-advanced-types

### ReturnType and Parameters

Extract function parts.

Lesson: https://algorithmxlr8.io/languages/javascript/module-27-typescript/js-utility-types

### Awaited and NoInfer

Unwrap promises and control inference.

## 8. Advanced Types

### Overview *(rec)*

Tools for library authors and complex domains.

Lesson: https://algorithmxlr8.io/languages/javascript/module-27-typescript/js-advanced-types

- *official*: [Conditional Types](https://www.typescriptlang.org/docs/handbook/2/conditional-types.html)

### Conditional types

Choose a type based on a condition using extends.

Lesson: https://algorithmxlr8.io/languages/javascript/module-27-typescript/js-advanced-types

### infer keyword

Extract types from within other types.

Lesson: https://algorithmxlr8.io/languages/javascript/module-27-typescript/js-advanced-types

### Template literal types

Build string types from parts.

Lesson: https://algorithmxlr8.io/languages/javascript/module-27-typescript/js-advanced-types

- *official*: [Template Literal Types](https://www.typescriptlang.org/docs/handbook/2/template-literal-types.html)

### Recursive types

Types that refer to themselves such as JSON.

### Branded types

Make structurally identical types incompatible.

### satisfies operator

Validate a value against a type while keeping its inferred type.

### Type level programming

Use sparingly. Keep types readable.

### More

#### checkpoint

Checkpoint: Type Craftsperson. You can design generic APIs and derive types instead of duplicating them.

## 9. Modules and Declarations

### Overview *(rec)*

Share code and describe code that has no types.

Lesson: https://algorithmxlr8.io/languages/javascript/module-10-modules/js-es-modules

- *official*: [Modules](https://www.typescriptlang.org/docs/handbook/2/modules.html)

### ES modules

import, export and import type.

Lesson: https://algorithmxlr8.io/languages/javascript/module-10-modules/js-es-modules

### Declaration files

dts files describe the shape of JavaScript code.

### DefinitelyTyped

Community types installed as at types packages.

- *official*: [DefinitelyTyped](https://github.com/DefinitelyTyped/DefinitelyTyped)

### Namespaces and globals

Legacy features you will see in old code.

### Module resolution

How the compiler finds imported files.

### Augmenting modules

Extend third party types safely.

### Publishing types

Ship typings with your own library.

## 10. Configuration

### Overview *(rec)*

The tsconfig file controls how strict and how modern your build is.

- *official*: [TSConfig Reference](https://www.typescriptlang.org/tsconfig/)

### tsconfig.json

Target, module, include and exclude options.

### Strict flags

strict, noImplicitAny and strictNullChecks.

### Extra safety flags

noUncheckedIndexedAccess and exactOptionalPropertyTypes.

### Project references

Split big repos into incremental builds.

### Source maps

Debug TypeScript instead of generated JavaScript.

### Path aliases

Shorter imports using paths.

Lesson: https://algorithmxlr8.io/languages/javascript/module-10-modules/js-import-aliases

### Isolated modules *(opt)*

Needed when other tools handle the transpiling.

## 11. Tooling

### Overview *(rec)*

Compile, lint and run TypeScript quickly.

### tsc

The official compiler and type checker.

### ESLint with typescript-eslint

Lint rules that understand types.

- *official*: [typescript-eslint](https://typescript-eslint.io/)

### Prettier

Consistent formatting.

- *official*: [Prettier](https://prettier.io/)

### Vite and esbuild

Fast bundling and transpiling.

- *official*: [Vite](https://vite.dev/)

### SWC and Babel *(alt)*

Alternative transpilers.

### tsx and ts-node

Run TypeScript directly in Node.js.

### Native Node support

Recent Node versions can strip types for simple files.

## 12. Testing

### Overview *(rec)*

Test typed code with confidence.

Lesson: https://algorithmxlr8.io/languages/javascript/module-24-testing/js-unit-testing

### Vitest and Jest

Unit testing with TypeScript support.

Lesson: https://algorithmxlr8.io/languages/javascript/module-24-testing/js-jest

- *official*: [Vitest](https://vitest.dev/)

### Testing types

Check that types behave as expected with expectTypeOf.

### Mocking with types

Keep mocks in sync with real signatures.

Lesson: https://algorithmxlr8.io/languages/javascript/module-24-testing/js-mocking

### Playwright

Typed end to end tests.

Lesson: https://algorithmxlr8.io/languages/javascript/module-24-testing/js-playwright

- *official*: [Playwright](https://playwright.dev/)

## 13. Runtime Validation

### Overview *(rec)*

Types vanish at runtime, so validate data from the outside world.

Lesson: https://algorithmxlr8.io/languages/javascript/module-26-security/js-input-validation

### Zod

Define a schema once and infer the type.

- *official*: [Zod](https://zod.dev/)

### Valibot and ArkType *(alt)*

Lighter or faster alternatives.

### Parsing API responses

Never trust external JSON.

Lesson: https://algorithmxlr8.io/languages/javascript/module-17-browser-apis/js-fetch-api

### Type safe APIs

Share types between client and server, for example with tRPC.

- *official*: [tRPC](https://trpc.io/)

### OpenAPI codegen

Generate types from API specs.

## 14. Frameworks

### Overview *(rec)*

TypeScript is first class in modern tools.

### React with TypeScript

Type props, state, hooks and events.

- *official*: [React TypeScript Docs](https://react.dev/learn/typescript)

### Node.js with TypeScript

Typed servers with Express, Fastify or NestJS.

Lesson: https://algorithmxlr8.io/languages/javascript/module-23-nodejs/js-nodejs-runtime

- *official*: [NestJS](https://nestjs.com/)

### Angular

Built entirely in TypeScript.

- *official*: [Angular](https://angular.dev/)

### Next.js

Full stack React with strong typing.

- *official*: [Next.js](https://nextjs.org/docs)

### Vue and Svelte *(alt)*

Good TypeScript support too.

### Monorepos

Share types between packages with workspaces.

### More

#### checkpoint

Checkpoint: Production TypeScript. You can set up a strict project, validate external data and ship a typed full stack app.

## FAQ

**Do I need to know JavaScript first?**

Yes. TypeScript compiles to JavaScript and adds types on top, so a solid grasp of functions, objects, async code and modules makes everything easier.

**Is TypeScript slower at runtime?**

No. Types are removed during compilation, so the code that runs is plain JavaScript. The cost is a build step, which modern tools handle quickly.

**Should I turn on strict mode?**

Yes for new projects. Strict mode catches the most bugs. For an old codebase you can adopt it flag by flag and migrate files gradually.

**How long does it take to learn?**

If you already know JavaScript, the basics take about two weeks. Getting comfortable with generics and advanced types usually takes a few months of real use.

## Related roadmaps

- [javascript](javascript.md)
- [react](react.md)
- [nodejs](nodejs.md)

