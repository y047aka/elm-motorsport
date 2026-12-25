module DurationTest exposing (suite)

import Expect
import Fuzz
import Motorsport.Duration as Duration exposing (Duration)
import Test exposing (Test, describe, fuzz, test)


suite : Test
suite =
    describe "Duration"
        [ describe "round-trip"
            [ fuzz (Fuzz.intRange -99999999 99999999) "toString >> fromString is the identity" <|
                \ms ->
                    let
                        duration =
                            Duration.milliseconds ms

                        durationString =
                            Duration.toString duration
                    in
                    Expect.equal (Just durationString)
                        (Duration.fromString durationString |> Maybe.map Duration.toString)
            , test "1001 should round-trip correctly" <|
                \_ ->
                    Expect.equal (Just "1.001")
                        (Duration.fromString "1.001" |> Maybe.map Duration.toString)
            ]
        , describe "arithmetic"
            [ test "sum of no durations is zero" <|
                \_ -> Expect.equal Duration.zero (Duration.sum [])
            , test "minimum of no durations is Nothing" <|
                \_ -> Expect.equal Nothing (Duration.minimum [])
            , test "subtract can go negative" <|
                \_ ->
                    Expect.equal (Duration.milliseconds -500)
                        (Duration.subtract (Duration.milliseconds 1000) (Duration.milliseconds 1500))
            , test "negate twice is the same duration" <|
                \_ ->
                    Expect.equal (Duration.milliseconds 4321)
                        (Duration.milliseconds 4321 |> Duration.negate |> Duration.negate)
            ]
        , describe "comparison"
            [ test "lessThan and greaterThan read in pipe order" <|
                \_ ->
                    Expect.all
                        [ \_ -> Expect.equal True (Duration.milliseconds 1000 |> Duration.lessThan (Duration.milliseconds 2500))
                        , \_ -> Expect.equal True (Duration.milliseconds 2500 |> Duration.greaterThan (Duration.milliseconds 1000))
                        , \_ -> Expect.equal False (Duration.milliseconds 2500 |> Duration.lessThan (Duration.milliseconds 1000))
                        ]
                        ()
            , test "compare is EQ for equal durations" <|
                \_ ->
                    Expect.equal EQ
                        (Duration.compare (Duration.milliseconds 1000) (Duration.milliseconds 1000))
            ]
        , describe "spelling"
            [ test "a short fraction is padded out, a long one is cut" <|
                \_ ->
                    Expect.all
                        [ \_ -> Expect.equal (Just (Duration.milliseconds 4320)) (Duration.fromString "4.32")
                        , \_ -> Expect.equal (Just (Duration.milliseconds 4321)) (Duration.fromString "4.3219")
                        ]
                        ()
            , test "a whole number of seconds reads as milliseconds" <|
                \_ ->
                    Expect.equal (Just (Duration.milliseconds 4000)) (Duration.fromString "4")
            , test "spellings that are not durations are Nothing" <|
                \_ ->
                    Expect.all
                        [ \_ -> Expect.equal Nothing (Duration.fromString "")
                        , \_ -> Expect.equal Nothing (Duration.fromString "1.2.3")
                        , \_ -> Expect.equal Nothing (Duration.fromString "1:2:3:4")
                        , \_ -> Expect.equal Nothing (Duration.fromString "fast")
                        ]
                        ()
            , test "minutes and seconds past 59 are Nothing, not a longer time" <|
                \_ ->
                    Expect.all
                        [ \_ -> Expect.equal Nothing (Duration.fromString "1:90.000")
                        , \_ -> Expect.equal Nothing (Duration.fromString "90.000")
                        , \_ -> Expect.equal Nothing (Duration.fromString "1:-30.000")
                        ]
                        ()
            , test "toStringToTenths truncates, it does not round" <|
                \_ ->
                    Expect.equal "4.3" (Duration.toStringToTenths (Duration.milliseconds 4399))
            ]
        ]
