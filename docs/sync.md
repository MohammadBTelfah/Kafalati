# Sync

Products are written to the phone first. Sync then makes the phone and the account equal, whenever
there is a connection.

```mermaid
sequenceDiagram
  participant F as Form
  participant D as Phone database
  participant S as Sync
  participant A as API
  F->>D: product + outbox entry (one transaction)
  D-->>S: something is waiting
  S->>A: POST /v1/sync (up to 20 operations)
  A-->>S: one result each, with the product as it is now
  S->>D: remove entries, take over results (one transaction)
  S->>A: GET /v1/sync?cursor=…
  A-->>S: products changed since then
  S->>D: products + new cursor (one transaction)
  S->>A: upload new receipt images
  S->>A: download missing receipt images
```

## Sending

- Every change writes an outbox entry in the same transaction as the product. The app can close at any
  moment without losing one or the other.
- There are four operations: `create`, `update`, `delete` and `restore`. They are sent in the order they
  were made.
- Each has an ID made on the phone. The server stores the ID with the outcome, in the transaction that
  changes the product. When an answer is lost, the phone sends the operation again and gets the same
  outcome. The server remembers IDs for 30 days. This only
  matters for a phone whose answer was lost and that then stayed offline for longer than that. It may see
  a conflict about its own old change.
- Operations are checked one by one. A refused one does not hold back the rest.

## Conflicts

An `update` holds the value before and after for each changed field:

```json
{ "name": { "base": "Fridge", "value": "Kitchen fridge" } }
```

| On the server | Result |
|---|---|
| still equals `base` | Takes the new value. |
| already equals `value` | Nothing to do. Both devices made the same change. |
| anything else | Keeps the server's value, and reports a conflict. |

- Changes to different fields are therefore merged.
- Price and currency count as one field. The price is a number of the currency's smallest unit, so mixing
  one device's price with another's currency would give a wrong amount.
- A deleted product stays deleted when an edit arrives late. This is also reported as a conflict.
- The home screen shows a notice for conflicts. On the review page the user sees both values, and can
  use their own. That is a new change, based on what the server has now.
- `base` is what the form showed when it was opened. A change that arrives while the form is open is
  therefore not undone by saving it.

## Receiving

- Every write takes the user's next `syncSeq`, inside its transaction. The phone's cursor is the last
  number it has read. Clocks are never compared.
- Deleted products stay on the server with `deletedAt`, so other devices learn about them.
- Changes that arrive never overwrite ones that are still waiting. The waiting ones are put back on top
  of the server's product, and the server decides about them when they are sent.

## Receipt images

- Images travel apart from the products, after them. A slow upload never delays a product.
- The phone uploads the file, and then sends the image's key as an ordinary change of the field
  `receiptImageKey`. Conflicts between two images work like those of any field.
- Until then, the product keeps the old key, so other devices show the old image.
- Other devices download the image through a private link that works for 5 minutes.
- The server lists every key it gives out. Once an hour it deletes images that no product has used for a
  week. The week leaves time to undo a deletion or settle a conflict.

## When it runs

When the app opens or returns to the screen, after every change, and when the list is pulled down. After
a failure it tries again after 2 seconds, then 4, up to 5 minutes, with a random part so that many phones
do not return at once. Without a session it stops until the user signs in.

Sync does not run while the app is closed. Changes stay in the outbox until it is opened again.

## Logging out

Sync is stopped first, so nothing is written afterwards. Then the user's products, outbox and images are
deleted from the phone. If something has not been sent yet, the app says so before.
