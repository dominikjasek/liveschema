# @liveschema/vue

Vue 3 bindings for [`@liveschema/core`](https://www.npmjs.com/package/@liveschema/core). The `useLiveSchema()` composable walks a `liveschema` definition against your form's reactive values and exposes the live reachable-field set — gate templates with a predicate or `v-for` the reachable subset.

## Install

```sh
pnpm add @liveschema/core @liveschema/vue zod
```

## Usage

`values` accepts a `ref`, `computed`, getter, or plain object — `toValue` unwraps it on each recomputation.

```vue
<script setup lang="ts">
import { useForm } from 'vee-validate'
import { toStandardSchema } from '@liveschema/core'
import { useLiveSchema } from '@liveschema/vue'
import { schema } from './schema'

const form = useForm({ validationSchema: toStandardSchema(schema) })
const { fields, isReachableField } = useLiveSchema(schema, () => form.values)
</script>

<template>
  <PaymentRadios
    v-if="isReachableField('paymentMethod')"
    :options="fields.paymentMethod.enumOptions ?? []"
  />
</template>
```

## Return shape

| Property           | Type                                                      | Meaning                                                                    |
| ------------------ | --------------------------------------------------------- | -------------------------------------------------------------------------- |
| `fields`           | `ComputedRef<Record<Key, { isReachable; enumOptions? }>>` | Every declared field, keyed by name, in schema order.                      |
| `reachableFields`  | `ComputedRef<Partial<typeof fields.value>>`               | The currently-reachable subset; unreachable keys are absent.               |
| `isReachableField` | `(key) => boolean`                                        | Predicate readable from templates without `.value`. Use for `v-if` gating. |

Keys are typed via `SchemaKeys<typeof schema>`, so `isReachableField('typo')` is a compile error. `enumOptions` is only present on enum-like fields — accessing it on a `string`/`boolean` field is a compile error rather than `undefined`.

## Examples

- [examples/vue-example](../../examples/vue-example) — Vue 3 + vee-validate (single-page) [![Open in StackBlitz](https://developer.stackblitz.com/img/open_in_stackblitz.svg)](https://stackblitz.com/edit/dominikjasek-liveschema-sks7e1yx?file=src%2Fschemas.ts)
