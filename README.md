# elm-motorsport

A driver, the ways their name is written, and where a car stands in the race.

Extracted from [`elm-motorsport-analysis`](https://github.com/y047aka/elm-motorsport-analysis). What came across is the part of `Motorsport.Driver` that the timing data forces, rather than the part a screen picks.

```elm
import Motorsport.Driver as Driver exposing (Driver)

Driver.fromUppercasedSurname "Kamui KOBAYASHI" |> Maybe.map Driver.initialsAndSurname
--> Just "K.KOBAYASHI"

Driver.fromUppercasedSurname "Jose Maria LOPEZ" |> Maybe.map Driver.fullName
--> Just "Jose Maria LOPEZ"

Driver.fromUppercasedSurname "Jose Maria LOPEZ" |> Maybe.map Driver.surnameOnly
--> Just "LOPEZ"

Driver.fromUppercasedSurname "Kelvin VAN DER LINDE" |> Maybe.map Driver.surnameOnly
--> Just "VAN DER LINDE"

Driver.fromUppercasedSurname ""
--> Nothing
```

```elm
import Motorsport.Status as Status exposing (Status)

Status.toString Status.Checkered
--> "Finished"

Status.inPitLane Status.OutLap
--> True

Status.hasStopped Status.Checkered
--> True

Status.hasRetired Status.Checkered
--> False
```

## The two things a caller relies on

**A driver is their name as written.** Two drivers are the same when their names are, and `==` is the whole of that identity — no predicate is exported for it. So one person spelled two ways is two drivers: the timing files hold both `Antonio FELIX DA COSTA` and `António FÉLIX DA COSTA`, and nothing here folds them together.

**The name is read by case, not by word position.** `Driver.fromUppercasedSurname "Kelvin VAN DER LINDE"` puts three words in the surname and one in the given name, which is what a compound surname needs; `PJ HYETT` has no lowercase word to split on, so the last word becomes the surname. The three spellings then uppercase the surname word by word, so `VAN DER LINDE` and `Van Der Linde` are written identically.

A part the name does not have takes its separator with it, so a name never starts or ends with one: `surnameOnly` on `Kamui KOBAYASHI` is `KOBAYASHI`, and `initialsAndSurname` on a name with no given name is the surname alone.

## Where a car stands

A stop is three states rather than one — `Racing` until the car crosses the line in the pit lane,
`InPit` until it drives away, `OutLap` until it crosses the line again — and a race ends for a car
in one of two ways, the flag or the retirement. The library owns that set of six, the three
groupings the sport already has words for (`hasRetired`, `hasStopped`, `inPitLane`), and the word
for each state. `Checkered` names the flag the car took, and the word for the car is its result:
`"Finished"`.

Which of the six a car is in is *not* here. That is read off the laps a car has run, and a lap is
not a status.

## Install

`y047aka/elm-motorsport` is not on the Elm package manager yet. The first release has to be
`1.0.0` — `elm publish` accepts no other first version — and it wants a tag pushed before it
will say anything at all. Until then the checks are `nix run .#test` and `nix run .#docs`.

## What is not here

- **A driver change**: the `handover` spelling (`S.BUEMI → K.KOBAYASHI`) and `changeBetween`
  (the pair, when a driver takes over from someone else). The arrow and the short form are a
  layout's, and a handover is a stint's — it reads the driver on the lap coming in and the
  driver on the lap going out, and a lap is not a name.
- **Which state a car is in.** The six states and their words are here; the reading of a car's
  race out of its laps is the race's, and it needs the lap the car is on and the lap it stopped on
  at once.
- **`Decode.Driver.decoder`**, which reads a driver out of a feed string. A feed is one publisher's file shape, and its reading stays with the app that decodes it.
- **Any name that is not a person's**: teams, manufacturers, car numbers.

`PersonName`, `PersonName.Format`, `PersonName.Parse` and `NonEmpty` are in the repository and exposed to no one; the public modules are `Motorsport.Driver` and `Motorsport.Status`. A caller cannot hold a `PersonName`, so it cannot depend on the shape a name has — only on whether a string names a driver, and on the three ways that name is written.

That is what keeps the version numbers small. Elm derives a release's magnitude from the diff of the
public API, and the public API here is two types and eight functions: a new knob on how a name is
formatted, a new exception in how one is read, a new part of the name — none of them touches a
signature, so none of them is a major change. `Status(..)` is the one deliberately open place: its
constructors are exposed, so a seventh state would break a caller's `case`, and is a major.

## Commands

All commands run through the Nix flake; `nix flake show apps` lists everything.

| Command | Purpose |
| --- | --- |
| `nix run .#test` | generate the doc-example tests from the comments, then run them with the suite |
| `nix run .#format` | `elm-format` over `src/` and the hand-written tests |
| `nix run .#format-check` | the same, validating — what CI gates |
| `nix run .#docs` | compile every exposed module and write its docs |
| `nix run .#publish` | publish to the Elm package manager, after it asks |
