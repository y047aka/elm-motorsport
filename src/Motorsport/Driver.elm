module Motorsport.Driver exposing
    ( Driver, fromUppercasedSurname
    , fullName, initialsAndSurname, surnameOnly
    )

{-| A driver, and the ways their name is written.

A driver arrives as the string a timing feed writes the name in — `Kamui KOBAYASHI` — and
[`fromUppercasedSurname`](#fromUppercasedSurname) is the only way in. Every spelling here
uppercases the surname.

Nothing else is exposed. The shape a name has, the rule that reads one, and the way one is
written out are this module's own, so what a caller can depend on is one opaque type and four
functions.

@docs Driver, fromUppercasedSurname
@docs fullName, initialsAndSurname, surnameOnly

-}

import PersonName exposing (PersonName)
import PersonName.Format as Format
import PersonName.Parse as Parse


{-| A driver, identified by the person's name.

Two drivers are the same when their names are, and `==` is the whole of that identity: no
predicate is exported for it. The name is compared **as written**, so one person spelled two
ways is two drivers — the timing files hold both `Antonio FELIX DA COSTA` and
`António FÉLIX DA COSTA` — and namesakes are indistinguishable for the same reason.

    Maybe.map2 (==) (fromUppercasedSurname "Kamui KOBAYASHI") (fromUppercasedSurname "Kamui KOBAYASHI")
    --> Just True

    Maybe.map2 (==) (fromUppercasedSurname "Kamui KOBAYASHI") (fromUppercasedSurname "Nyck DE VRIES")
    --> Just False

    Maybe.map2 (==) (fromUppercasedSurname "Antonio FELIX DA COSTA") (fromUppercasedSurname "António FÉLIX DA COSTA")
    --> Just False

-}
type Driver
    = Driver PersonName


{-| The driver a name spells, when it spells one: the surname uppercased, the way a timing feed
writes it — `Kamui KOBAYASHI`. An empty cell, or a cell of spaces, names no driver.

Case, not word position, marks where the surname begins, so a compound surname and a multi-word
given name both come out right: `Jose Maria LOPEZ` splits after `Maria`, and `Kelvin VAN DER
LINDE` puts three words in the surname. Where case says nothing — no uppercase word (`Kamui
Kobayashi`), or the first word uppercase (`PJ HYETT`) — the last word is the surname.

    Maybe.map fullName (fromUppercasedSurname "Kamui KOBAYASHI")
    --> Just "Kamui KOBAYASHI"

    Maybe.map initialsAndSurname (fromUppercasedSurname "Jose Maria LOPEZ")
    --> Just "J.M.LOPEZ"

    Maybe.map surnameOnly (fromUppercasedSurname "Kelvin VAN DER LINDE")
    --> Just "VAN DER LINDE"

    fromUppercasedSurname ""
    --> Nothing

-}
fromUppercasedSurname : String -> Maybe Driver
fromUppercasedSurname =
    Parse.fromUppercasedSurname >> Maybe.map fromName


{-| The driver named by a person's name.

Not exposed, and cannot be: no caller can hold a `PersonName`, because no module but this one is
public.

-}
fromName : PersonName -> Driver
fromName =
    Driver


{-| The whole name.

    shown : String -> Maybe String
    shown =
        fromUppercasedSurname >> Maybe.map fullName

    shown "Kamui Kobayashi"
    --> Just "Kamui KOBAYASHI"

    shown "Jose Maria LOPEZ"
    --> Just "Jose Maria LOPEZ"

    shown "Kelvin VAN DER LINDE"
    --> Just "Kelvin VAN DER LINDE"

-}
fullName : Driver -> String
fullName (Driver person) =
    Format.format { given = Format.Full, separator = " " } person


{-| Each given name an initial, nothing between them.

    shown : String -> Maybe String
    shown =
        fromUppercasedSurname >> Maybe.map initialsAndSurname

    shown "Kamui Kobayashi"
    --> Just "K.KOBAYASHI"

    shown "Jose Maria LOPEZ"
    --> Just "J.M.LOPEZ"

    shown "Kelvin VAN DER LINDE"
    --> Just "K.VAN DER LINDE"

    shown "Kobayashi"
    --> Just "KOBAYASHI"

-}
initialsAndSurname : Driver -> String
initialsAndSurname (Driver person) =
    Format.format { given = Format.Initials ".", separator = "" } person


{-| Nothing but the surname.

    shown : String -> Maybe String
    shown =
        fromUppercasedSurname >> Maybe.map surnameOnly

    shown "Kamui Kobayashi"
    --> Just "KOBAYASHI"

    shown "Kelvin VAN DER LINDE"
    --> Just "VAN DER LINDE"

-}
surnameOnly : Driver -> String
surnameOnly (Driver person) =
    Format.format { given = Format.Omitted, separator = " " } person
