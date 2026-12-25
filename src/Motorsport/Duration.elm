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


{-| How two durations compare, in the order they are given: `compare a b`
answers whether `a` is shorter than, equal to, or longer than `b`.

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
lessThan bound value =
    compare value bound == LT


{-| `x |> lessThanOrEqualTo y` reads `x <= y`, the order [`lessThan`](#lessThan)
takes.

    milliseconds 1000 |> lessThanOrEqualTo (milliseconds 1000)
    --> True

-}
lessThanOrEqualTo : Duration -> Duration -> Bool
lessThanOrEqualTo bound value =
    compare value bound /= GT


{-| Whether a duration is longer than the one given first: `x |> greaterThan y`
reads `x > y`, the order [`lessThan`](#lessThan) takes.

    milliseconds 2500 |> greaterThan (milliseconds 1000)
    --> True

-}
greaterThan : Duration -> Duration -> Bool
greaterThan bound value =
    compare value bound == GT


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
toString duration =
    withSign (inMilliseconds duration) fullSpelling


{-| The spelling of a non-negative count of milliseconds, with a single leading
sign where the count was negative.
-}
withSign : Int -> (Int -> String) -> String
withSign ms spelling =
    if ms < 0 then
        "-" ++ spelling (Basics.abs ms)

    else
        spelling ms


{-| The same spelling as [`toString`](#toString), stopped at whole seconds.

    toStringToSeconds (milliseconds 4321)
    --> "4"

    toStringToSeconds (milliseconds 65432)
    --> "1:05"

    toStringToSeconds (milliseconds 25614321)
    --> "7:06:54"

-}
toStringToSeconds : Duration -> String
toStringToSeconds duration =
    withSign (inMilliseconds duration) secondsSpelling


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
        tenths =
            remainderBy 1000 (Basics.abs (inMilliseconds duration))
                // 100
                |> String.fromInt
    in
    toStringToSeconds duration ++ "." ++ tenths


{-| A non-negative count of milliseconds, broken into the parts the spellings
write. Each spelling reads only the parts it shows.
-}
type alias Parts =
    { hours : Int
    , minutes : Int
    , seconds : Int
    , millis : Int
    }


parts : Int -> Parts
parts ms =
    { hours = ms // 3600000
    , minutes = remainderBy 3600000 ms // 60000
    , seconds = remainderBy 60000 ms // 1000
    , millis = remainderBy 1000 ms
    }


{-| The full spelling, milliseconds and all: `s.mmm` under a minute, `m:ss.mmm`
under an hour, `h:mm:ss.mmm` beyond it.
-}
fullSpelling : Int -> String
fullSpelling ms =
    let
        { hours, minutes, seconds, millis } =
            parts ms
    in
    if hours > 0 then
        String.join ":" [ String.fromInt hours, pad2 minutes, pad2 seconds ++ "." ++ pad3 millis ]

    else if minutes > 0 then
        String.join ":" [ String.fromInt minutes, pad2 seconds ++ "." ++ pad3 millis ]

    else
        String.fromInt seconds ++ "." ++ pad3 millis


{-| The spelling stopped at whole seconds, milliseconds dropped.
-}
secondsSpelling : Int -> String
secondsSpelling ms =
    let
        { hours, minutes, seconds } =
            parts ms
    in
    if hours > 0 then
        String.join ":" [ String.fromInt hours, pad2 minutes, pad2 seconds ]

    else if minutes > 0 then
        String.join ":" [ String.fromInt minutes, pad2 seconds ]

    else
        String.fromInt seconds


pad2 : Int -> String
pad2 n =
    String.fromInt n |> String.padLeft 2 '0'


pad3 : Int -> String
pad3 n =
    String.fromInt n |> String.padLeft 3 '0'


{-| Read a duration back off the wire, spelled the way [`toString`](#toString)
writes it. Times arrive with three decimal places, so the fractional part is
already a count of milliseconds.

The minutes and seconds are range-checked, so a spelling `toString` would
never write -- `1:90.000`, say -- is `Nothing` rather than a longer time.
Only the fraction is read leniently: shorter than three digits it is padded
out, longer than three it is cut to three, and a whole number of seconds
reads as milliseconds.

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
        -- Minutes and seconds are range-checked: a component `toString`
        -- would never write is not a duration, however it sums.
        underSixty : String -> Maybe Int
        underSixty component =
            String.toInt component
                |> Maybe.andThen
                    (\n ->
                        if n >= 0 && n < 60 then
                            Just n

                        else
                            Nothing
                    )

        fromHours h =
            String.toInt h
                |> Maybe.andThen
                    (\n ->
                        if n >= 0 then
                            Just (n * 3600000)

                        else
                            Nothing
                    )

        fromMinutes m =
            underSixty m |> Maybe.map ((*) 60000)

        -- A fraction shorter than three digits is padded out; a longer one is
        -- cut to three. Read as digits rather than through `String.toFloat`,
        -- which cannot hold a millisecond exactly.
        fromSeconds s =
            case String.split "." s of
                [ wholeSeconds, fraction ] ->
                    Maybe.map2 (\seconds ms -> (seconds * 1000) + ms)
                        (underSixty wholeSeconds)
                        (if String.isEmpty fraction || not (String.all Char.isDigit fraction) then
                            Nothing

                         else
                            fraction |> String.padRight 3 '0' |> String.left 3 |> String.toInt
                        )

                [ wholeSeconds ] ->
                    underSixty wholeSeconds |> Maybe.map ((*) 1000)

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
