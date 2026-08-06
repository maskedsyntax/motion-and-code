# Calculator AI+

A normal-looking calculator… until you hit `=`.

## The joke

1. Type any expression (try `2 + 2`)
2. Press `=` → a **paywall** asks you to unlock the result for \$4.99/mo
3. Tap **Upgrade Now** → fake Apple-Pay sheet
4. Tap **Pay** → processing → success + confetti
5. The answer unlocks… and it's **wrong** (`2 + 2 = 5`)

Other ops also lie after unlock (correct answer + 1). Classic `2 + 2` always returns `5`.

## Run

```sh
flutter run
```

## Files

- `lib/main.dart` — full app (calculator, paywall, fake payment, confetti)
