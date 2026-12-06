# elm-motorsport

A driver, and the ways their name is written.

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

## The two things a caller relies on

**A driver is their name as written.** Two drivers are the same when their names are, and `==` is the whole of that identity — no predicate is exported for it. So one person spelled two ways is two drivers: the timing files hold both `Antonio FELIX DA COSTA` and `António FÉLIX DA COSTA`, and nothing here folds them together.

**The name is read by case, not by word position.** `Driver.fromUppercasedSurname "Kelvin VAN DER LINDE"` puts three words in the surname and one in the given name, which is what a compound surname needs; `PJ HYETT` has no lowercase word to split on, so the last word becomes the surname. Where no word is uppercase the last word is the surname too, so `Kelvin Van Der Linde` reads as the given names `Kelvin Van Der` and the surname `Linde`: a compound surname survives only when the feed uppercases it. The three spellings then uppercase whatever the surname is, so that name is written `Kelvin Van Der LINDE`, not `Kelvin VAN DER LINDE`.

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

`PersonName`, `PersonName.Format`, `PersonName.Parse` and `NonEmpty` are in the repository and exposed to no one: `Motorsport.Driver` is the package's only public module. A caller cannot hold a `PersonName`, so it cannot depend on the shape a name has — only on whether a string names a driver, and on the three ways that name is written.

That is what keeps the version numbers small. Elm derives a release's magnitude from the diff of the
public API, and the public API here is one opaque type and four functions: a new knob on how a
name is formatted, a new exception in how one is read, a new part of the name — none of them
touches a signature, so none of them is a major change.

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
