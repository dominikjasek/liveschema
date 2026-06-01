# @liveschema/react

React bindings for [`@liveschema/core`](https://www.npmjs.com/package/@liveschema/core). The `useLiveSchema()` hook walks a `liveschema` definition against your form's current values on every render and exposes the live reachable-field set — gate JSX with a predicate or iterate the reachable subset.

## Install

```sh
pnpm add @liveschema/core @liveschema/react zod
```

## Usage

```tsx
import { useForm, useWatch } from 'react-hook-form'
import { standardSchemaResolver } from '@hookform/resolvers/standard-schema'
import { toStandardSchema } from '@liveschema/core'
import { useLiveSchema } from '@liveschema/react'
import { schema } from './schema'

export function MyForm() {
  const { control } = useForm({ resolver: standardSchemaResolver(toStandardSchema(schema)) })
  const values = useWatch({ control })
  const { fields, isReachableField } = useLiveSchema(schema, values)

  return (
    <form>
      {isReachableField('paymentMethod') && (
        <PaymentRadios options={fields.paymentMethod.enumOptions ?? []} />
      )}
      {/* ... */}
    </form>
  )
}
```

## Return shape

| Property           | Type                                         | Meaning                                                               |
| ------------------ | -------------------------------------------- | --------------------------------------------------------------------- |
| `fields`           | `Record<Key, { isReachable; enumOptions? }>` | Every declared field, keyed by name, in schema order.                 |
| `reachableFields`  | `Partial<typeof fields>`                     | The currently-reachable subset; unreachable keys are absent.          |
| `isReachableField` | `(key) => boolean`                           | Predicate equivalent to `key in reachableFields`. Use for JSX gating. |

Keys are typed via `SchemaKeys<typeof schema>`, so `isReachableField('typo')` is a compile error. `enumOptions` is only present on enum-like fields — accessing it on a `string`/`boolean` field is a compile error rather than `undefined`.

If you need the underlying validators (e.g. for per-field "Next"-button validation in a wizard), reach for `reachableFields(schema, values)` from `@liveschema/core` alongside the hook.

## Examples

- [examples/tanstack-form-example](../../examples/tanstack-form-example) — React + TanStack Form (single-page) [![Open in StackBlitz](https://developer.stackblitz.com/img/open_in_stackblitz.svg)](https://stackblitz.com/edit/liveschema-react-tanstack?file=src%2Fschema.ts)
