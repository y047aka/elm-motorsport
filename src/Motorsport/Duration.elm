module Motorsport.Duration exposing
    ( Duration
    , zero
    , milliseconds, inMilliseconds
    , add, subtract, negate
    , min, max, sum, minimum
    , compare, lessThan, greaterThan, lessThanOrEqualTo
    , toString
    , toStringToSeconds, toStringToTenths
    , fromString
    )

{-| How long something took, a whole number of milliseconds -- what a timing feed counts in.

This is an integer of milliseconds, not a `Float` of seconds: a lap's sectors
sum to its lap time exactly, which a floating-point duration cannot promise.
The spelling this module reads and writes is the one the feeds use.

@docs Duration
@docs zero
@docs milliseconds, inMilliseconds
@docs add, subtract, negate
@docs min, max, sum, minimum
@docs compare, lessThan, greaterThan, lessThanOrEqualTo
@docs toString
@docs toStringToSeconds, toStringToTenths
@docs fromString

-}


{-| Elapsed time. `Duration.milliseconds 4321` is four and a bit seconds.

A duration is held as a count of milliseconds behind a type no caller can
construct or take apart, so no other `Int` -- a lap count, a car number, a
pixel width -- passes for one. `milliseconds` and `inMilliseconds` are the
only way across.

    inMilliseconds zero
    --> 0

-}
type Duration
    = Duration Milliseconds


{-| The count a duration holds, kept unexposed so that `Duration` is opaque:
a caller can only make one through [`milliseconds`](#milliseconds).
-}
type Milliseconds
    = Milliseconds Int


{-| No time at all: the length of a lap that has not been started.
-}
zero : Duration
zero =
    milliseconds 0


{-| A duration of `ms` milliseconds.
-}
milliseconds : Int -> Duration
milliseconds ms =
    Duration (Milliseconds ms)


{-| How many milliseconds a duration holds.

    inMilliseconds (milliseconds 63000)
    --> 63000

-}
inMilliseconds : Duration -> Int
inMilliseconds (Duration (Milliseconds ms)) =
    ms


{-| The sum of two durations.

    add (milliseconds 1000) (milliseconds 2500)
    --> milliseconds 3500

-}
add : Duration -> Duration -> Duration
add (Duration (Milliseconds a)) (Duration (Milliseconds b)) =
    milliseconds (a + b)


{-| How much longer `a` ran than `b`, negative where it ran less.

    subtract (milliseconds 4321) (milliseconds 1000)
    --> milliseconds 3321

-}
subtract : Duration -> Duration -> Duration
subtract (Duration (Milliseconds a)) (Duration (Milliseconds b)) =
    milliseconds (a - b)


{-| The same span the other way round.
-}
negate : Duration -> Duration
negate (Duration (Milliseconds ms)) =
    milliseconds (Basics.negate ms)


{-| The shorter of two.
-}
min : Duration -> Duration -> Duration
min (Duration (Milliseconds a)) (Duration (Milliseconds b)) =
    milliseconds (Basics.min a b)


{-| The longer of two.
-}
max : Duration -> Duration -> Duration
max (Duration (Milliseconds a)) (Duration (Milliseconds b)) =
    milliseconds (Basics.max a b)


{-| The total length of a list of durations. `zero` for none.

    sum [ milliseconds 1000, milliseconds 2500 ]
    --> milliseconds 3500

-}
sum : List Duration -> Duration
sum =
    List.foldl add zero


{-| The shortest of a list of durations.

    minimum [ milliseconds 2500, milliseconds 1000 ]
    --> Just (milliseconds 1000)

-}
minimum : List Duration -> Maybe Duration
minimum =
    List.map inMilliseconds >> List.minimum >> Maybe.map milliseconds


{-| Which of two durations is the longer.

    Motorsport.Duration.compare (milliseconds 1000) (milliseconds 2500)
    --> LT

-}
compare : Duration -> Duration -> Order
compare (Duration (Milliseconds a)) (Duration (Milliseconds b)) =
    Basics.compare a b


{-| Whether a duration is shorter than the one given first. Its argument order
is made to be piped into: `x |> lessThan y` reads `x < y`.

    milliseconds 1000 |> lessThan (milliseconds 2500)
    --> True

    lessThan (milliseconds 1000) (milliseconds 2500)
    --> False

-}
lessThan : Duration -> Duration -> Bool
lessThan (Duration (Milliseconds y)) (Duration (Milliseconds x)) =
    x < y


{-| Whether a duration is longer than the one given first: `x |> greaterThan y`
reads `x > y`, the order [`lessThan`](#lessThan) takes.

    milliseconds 2500 |> greaterThan (milliseconds 1000)
    --> True

-}
greaterThan : Duration -> Duration -> Bool
greaterThan (Duration (Milliseconds y)) (Duration (Milliseconds x)) =
    x > y


{-| `x |> lessThanOrEqualTo y` reads `x <= y`, the order [`lessThan`](#lessThan)
takes.

    milliseconds 1000 |> lessThanOrEqualTo (milliseconds 1000)
    --> True

-}
lessThanOrEqualTo : Duration -> Duration -> Bool
lessThanOrEqualTo (Duration (Milliseconds y)) (Duration (Milliseconds x)) =
    x <= y


{-|

    toString (milliseconds 0)
    --> "0.000"

    toString (milliseconds 4321)
    --> "4.321"

    toString (milliseconds 28076)
    --> "28.076"

    toString (milliseconds 414321)
    --> "6:54.321"

    toString (milliseconds 25614321)
    --> "7:06:54.321"

A duration can come out negative — a moment measured against a later one — and
carries a single leading sign rather than one per part:

    toString (milliseconds -4321)
    --> "-4.321"

-}
toString : Duration -> String
toString =
    inMilliseconds >> toStringMilliseconds


toStringMilliseconds : Int -> String
toStringMilliseconds ms =
    if ms < 0 then
        "-" ++ toStringNonNegativeMilliseconds (Basics.abs ms)

    else
        toStringNonNegativeMilliseconds ms


toStringNonNegativeMilliseconds : Int -> String
toStringNonNegativeMilliseconds ms =
    if ms < (60 * 1000) then
        toStringInSeconds ms

    else if ms < (60 * 60 * 1000) then
        toStringInMinutes ms

    else
        toStringInHours ms


{-| The same spelling as [`toString`](#toString), stopped at whole seconds.

    toStringToSeconds (milliseconds 4321)
    --> "4"

    toStringToSeconds (milliseconds 65432)
    --> "1:05"

    toStringToSeconds (milliseconds 25614321)
    --> "7:06:54"

-}
toStringToSeconds : Duration -> String
toStringToSeconds =
    inMilliseconds >> toStringSecondsMilliseconds


toStringSecondsMilliseconds : Int -> String
toStringSecondsMilliseconds ms =
    if ms < 0 then
        "-" ++ toStringNonNegativeSeconds (Basics.abs ms)

    else
        toStringNonNegativeSeconds ms


toStringNonNegativeSeconds : Int -> String
toStringNonNegativeSeconds ms =
    let
        seconds =
            ms // 1000
    in
    if seconds < 60 then
        String.fromInt seconds

    else if seconds < 3600 then
        String.join ":"
            [ String.fromInt (seconds // 60)
            , remainderBy 60 seconds
                |> String.fromInt
                |> String.padLeft 2 '0'
            ]

    else
        String.join ":"
            [ seconds // 3600 |> String.fromInt
            , remainderBy 3600 seconds
                // 60
                |> String.fromInt
                |> String.padLeft 2 '0'
            , remainderBy 60 seconds
                |> String.fromInt
                |> String.padLeft 2 '0'
            ]


{-| The same spelling as [`toStringToSeconds`](#toStringToSeconds), carried one
place further. Truncated like it is, so a clock being counted up never shows a
tenth it has yet to reach.

    toStringToTenths (milliseconds 4321)
    --> "4.3"

    toStringToTenths (milliseconds 65432)
    --> "1:05.4"

    toStringToTenths (milliseconds 25614321)
    --> "7:06:54.3"

    toStringToTenths (milliseconds -4321)
    --> "-4.3"

-}
toStringToTenths : Duration -> String
toStringToTenths duration =
    let
        ms =
            inMilliseconds duration

        tenths =
            remainderBy 1000 (Basics.abs ms) // 100 |> String.fromInt
    in
    toStringToSeconds duration ++ "." ++ tenths


toStringInSeconds : Int -> String
toStringInSeconds milliseconds_ =
    let
        s =
            (milliseconds_ // 1000)
                |> String.fromInt

        ms =
            remainderBy 1000 milliseconds_
                |> String.fromInt
                |> String.padLeft 3 '0'
    in
    s ++ "." ++ ms


toStringInMinutes : Int -> String
toStringInMinutes milliseconds_ =
    let
        m =
            (milliseconds_ // (60 * 1000))
                |> String.fromInt

        s =
            (remainderBy (60 * 1000) milliseconds_ // 1000)
                |> String.fromInt
                |> String.padLeft 2 '0'

        ms =
            remainderBy 1000 milliseconds_
                |> String.fromInt
                |> String.padLeft 3 '0'
    in
    String.join ":" [ m, s ++ "." ++ ms ]


toStringInHours : Int -> String
toStringInHours milliseconds_ =
    let
        h =
            (milliseconds_ // (60 * 60 * 1000))
                |> String.fromInt

        m =
            (remainderBy (60 * 60 * 1000) milliseconds_ // (60 * 1000))
                |> String.fromInt
                |> String.padLeft 2 '0'

        s =
            (remainderBy (60 * 1000) milliseconds_ // 1000)
                |> String.fromInt
                |> String.padLeft 2 '0'

        ms =
            remainderBy 1000 milliseconds_
                |> String.fromInt
                |> String.padLeft 3 '0'
    in
    String.join ":" [ h, m, s ++ "." ++ ms ]


{-| Read a duration back off the wire, spelled the way [`toString`](#toString)
writes it. Times arrive with three decimal places, so the fractional part is
already a count of milliseconds.

    fromString "0.000"
    --> Just (milliseconds 0)

    fromString "4.321"
    --> Just (milliseconds 4321)

    fromString "06:54.321"
    --> Just (milliseconds 414321)

    fromString "7:06:54.321"
    --> Just (milliseconds 25614321)

    fromString "-6:54.321"
    --> Just (milliseconds -414321)

-}
fromString : String -> Maybe Duration
fromString str =
    case String.uncons str of
        Just ( '-', rest ) ->
            fromPositiveMilliseconds rest |> Maybe.map (milliseconds >> negate)

        _ ->
            fromPositiveMilliseconds str |> Maybe.map milliseconds


{-| The milliseconds a spelling carries, unsigned.
-}
fromPositiveMilliseconds : String -> Maybe Int
fromPositiveMilliseconds str =
    let
        fromHours h =
            String.toInt h |> Maybe.map ((*) 3600000)

        fromMinutes m =
            String.toInt m |> Maybe.map ((*) 60000)

        -- A fraction shorter than three digits is padded out; a longer one is
        -- not read. Read as digits rather than through `String.toFloat`, which
        -- cannot hold a millisecond exactly.
        fromSeconds s =
            case String.split "." s of
                [ wholeSeconds, fraction ] ->
                    Maybe.map2 (\seconds ms -> (seconds * 1000) + ms)
                        (String.toInt wholeSeconds)
                        (fraction |> String.padRight 3 '0' |> String.left 3 |> String.toInt)

                [ wholeSeconds ] ->
                    String.toInt wholeSeconds |> Maybe.map ((*) 1000)

                _ ->
                    Nothing
    in
    case String.split ":" str of
        [ h, m, s ] ->
            Maybe.map3 (\h_ m_ s_ -> h_ + m_ + s_)
                (fromHours h)
                (fromMinutes m)
                (fromSeconds s)

        [ m, s ] ->
            Maybe.map2 (+)
                (fromMinutes m)
                (fromSeconds s)

        [ s ] ->
            fromSeconds s

        _ ->
            Nothing
