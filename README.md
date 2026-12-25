# elm-motorsport

A driver, and the ways their name is written; and a duration, and the ways it is timed.

Extracted from [`elm-motorsport-analysis`](https://github.com/y047aka/elm-motorsport-analysis). What came across is the part of `Motorsport.Driver` that the timing data forces, rather than the part a screen picks, and of `Motorsport.Duration` the part whose shape does not depend on a series: an integer of milliseconds, how it is added and compared, and how it is spelled.

```elm
import Motorsport.Driver as Driver exposing (Driver)

Driver.fromString "Kamui KOBAYASHI" |> Maybe.map Driver.initialsAndSurname
--> Just "K.KOBAYASHI"

Driver.fromString "Jose Maria LOPEZ" |> Maybe.map Driver.fullName
--> Just "Jose Maria LOPEZ"

Driver.fromString "Jose Maria LOPEZ" |> Maybe.map Driver.surnameOnly
--> Just "LOPEZ"

Driver.fromString "Kelvin VAN DER LINDE" |> Maybe.map Driver.surnameOnly
--> Just "VAN DER LINDE"

Driver.fromString ""
--> Nothing
```

```elm
import Motorsport.Duration as Duration exposing (Duration)

Duration.toString (Duration.milliseconds 414321)
--> "6:54.321"

Duration.fromString "7:06:54.321" |> Maybe.map Duration.inMilliseconds
--> Just 25614321

Duration.add (Duration.milliseconds 1000) (Duration.milliseconds 2500)
--> Duration.milliseconds 3500
```

## The two things a caller relies on

**A driver is their name as written.** Two drivers are the same when their names are, and `==` is the whole of that identity — no predicate is exported for it. So one person spelled two ways is two drivers: the timing files hold both `Antonio FELIX DA COSTA` and `António FÉLIX DA COSTA`, and nothing here folds them together.

**The name is read by case, not by word position.** `Driver.fromString "Kelvin VAN DER LINDE"` puts three words in the surname and one in the given name, which is what a compound surname needs; `PJ HYETT` has no lowercase word to split on, so the last word becomes the surname. Where no word is uppercase the last word is the surname too, so `Kelvin Van Der Linde` reads as the given names `Kelvin Van Der` and the surname `Linde`: a compound surname survives only when the feed uppercases it. The three spellings then uppercase whatever the surname is, so that name is written `Kelvin Van Der LINDE`, not `Kelvin VAN DER LINDE`.

A part the name does not have takes its separator with it, so a name never starts or ends with one: `surnameOnly` on `Kamui KOBAYASHI` is `KOBAYASHI`, and `initialsAndSurname` on a name with no given name is the surname alone.

## Install

```sh
elm install y047aka/elm-motorsport
```

## What is not here

- **A driver change**: the `handover` spelling (`S.BUEMI → K.KOBAYASHI`) and `changeBetween`
  (the pair, when a driver takes over from someone else). The arrow and the short form are a
  layout's, and a handover is a stint's — it reads the driver on the lap coming in and the
  driver on the lap going out, and a lap is not a name.
- **`Decode.Driver.decoder`**, which reads a driver out of a feed string. A feed is one publisher's file shape, and its reading stays with the app that decodes it.
- **Any name that is not a person's**: teams, manufacturers, car numbers.

`PersonName`, `PersonName.Format`, `PersonName.Parse` and `NonEmpty` are in the repository and exposed to no one: the public modules are `Motorsport.Driver` and `Motorsport.Duration`. A caller cannot hold a `PersonName`, so it cannot depend on the shape a name has — only on whether a string names a driver, and on the three ways that name is written. A `Duration` is likewise held behind a type no caller can construct: `milliseconds` and `inMilliseconds` are the only way across.

That is what keeps the version numbers small. Elm derives a release's magnitude from the diff of the
public API, and the public API here is two opaque types and their functions: a new knob on how a
name is formatted, a new exception in how one is read, a new part of the name — none of them
touches a signature, so none of them is a major change.

`Motorsport.Status` is not here yet. The analysis repository is still reshaping its series support beyond the WEC, so the set of states a car can be in may still move; the duration's shape does not depend on a series, which is why it came first, and only the settled part of it — the representation, the arithmetic, and the spelling — has come so far. The `Float` helpers that leave a duration for a ratio or a scaled span stay upstream until their edges are settled.

## Commands

All commands run through the Nix flake; `nix flake show apps` lists everything.

| Command | Purpose |
| --- | --- |
| `nix run .#test` | generate the doc-example tests from the comments, then run them with the suite |
| `nix run .#format` | `elm-format` over `src/` and the hand-written tests |
| `nix run .#format-check` | the same, validating — what CI gates |
| `nix run .#review` | `elm-review` over `src/`, with the rules in `review/` |
| `nix run .#docs` | compile every exposed module and write its docs |
| `nix run .#publish` | publish to the Elm package manager, after it asks |
