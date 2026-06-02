# liveschema

Build a typed, branching schema from any [Standard Schema](https://standardschema.dev) validators (Zod, Valibot, ArkType, …). The inferred value type is a discriminated union over reachable branches; at runtime, get the ordered list of currently-reachable fields.

Works for conditional forms (single-page or multi-step), backend payload validation, and anywhere branching data lives.

## Packages

This monorepo publishes three packages. See each package's README for usage:

| Package                               | npm                 | Purpose                                                                                                        |
| ------------------------------------- | ------------------- | -------------------------------------------------------------------------------------------------------------- |
| [`@liveschema/core`](packages/core)   | `@liveschema/core`  | `defineSchema()` builder + walker (`reachableFields`, `declaredFields`, `validateSchema`, `toStandardSchema`). |
| [`@liveschema/react`](packages/react) | `@liveschema/react` | `useLiveSchema(schema, values)` hook returning `fields`, `reachableFields`, `isReachableField`.                |
| [`@liveschema/vue`](packages/vue)     | `@liveschema/vue`   | Same shape as the React hook, but as a Vue composable returning computed refs.                                 |

Runnable examples live under [`examples/`](examples).

## Releasing

Releases are driven by [Changesets](https://github.com/changesets/changesets) and an automated GitHub Actions workflow using NPM Trusted Publishing ([`.github/workflows/release.yml`](.github/workflows/release.yml)):

1. After landing a PR with a changeset, the workflow opens (or updates) a "Version Packages" PR that bumps versions and updates changelogs.
2. Merging that PR publishes the affected `@liveschema/*` packages to npm and tags the commit.
