# A planted crash, read from its stack trace (R38)

> TODO: this needs a real run. Steps:
> 1. In `lib/features/bookings/booking.dart`, in `fromJson`, temporarily replace
>    `JsonField.number(json, 'price').toDouble()` with `json['price'] as double`.
> 2. In MockAPI create a booking with `"price": 3500` (an int), open "Мои брони".
> 3. Copy the red stack trace from the terminal below, then undo the change.

## Message

```
(paste: the first line, e.g. type 'int' is not a subtype of type 'double' in type cast)
```

## Stack trace

```
(paste the trace)
```

## Reading it

- **Message:** what failed — the cast `as double` on an `int` value.
- **First own frame (with column):** the first line that starts with
  `package:afisha/...`, e.g. `package:afisha/features/bookings/booking.dart 31:27`
  — file, line, column of the bad cast.
- **Path:** the frames below it, read upwards: `HttpBookingsRepository._parse`
  → `BookingsNotifier._fetch` → the screen. This is why `fromJson` uses
  `JsonField.number(...).toDouble()` and never `as double`.
