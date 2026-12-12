# A planted crash, read from its stack trace (R38)

The planted bug lives in [`tool/planted_crash.dart`](../tool/planted_crash.dart):
a `fromJson`-style reader that does `json['price'] as double`, while MockAPI
sends `"price": 3500` — an `int`. Reproduce it at any time:

```
dart run tool/planted_crash.dart
```

## Message

```
Unhandled exception:
type 'int' is not a subtype of type 'double' in type cast
```

## Stack trace

Real output; only the folder in front of `lab2/` is shortened to `…`.

```
#0      badPrice (file:///…/lab2/tool/planted_crash.dart:21:24)
#1      parseBooking (file:///…/lab2/tool/planted_crash.dart:15:17)
#2      main (file:///…/lab2/tool/planted_crash.dart:11:3)
#3      _delayEntrypointInvocation.<anonymous closure> (dart:isolate-patch/isolate_patch.dart:313:19)
#4      _RawReceivePort._handleMessage (dart:isolate-patch/isolate_patch.dart:192:12)
```

## Reading it

- **Message:** what failed — a cast `as double` applied to an `int` value.
- **First own frame (with column):** `#0 badPrice … planted_crash.dart:21:24`.
  Line 21 is `return json['price'] as double;`, column 24 points at `as` —
  exactly the bad cast.
- **Path:** read the frames downwards to see who called whom:
  `main` (11:3) → `parseBooking` (15:17) → `badPrice` (21:24).
  Frames `#3` and `#4` are Dart's own (`dart:isolate-patch`), not ours, so we
  stop reading there.
- **Fix:** never cast JSON numbers. `Booking.fromJson` reads the price with
  `JsonField.number(json, 'price').toDouble()`, which accepts both `3500` and
  `3500.0`, and on a wrong type throws `JsonFieldException('price')`, which
  `HttpBookingsRepository` turns into `BadResponseException` — a screen
  message instead of a crash.
