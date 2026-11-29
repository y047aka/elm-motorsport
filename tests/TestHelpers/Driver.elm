module TestHelpers.Driver exposing (driverNamed)

{-|

@docs driverNamed

-}

import Motorsport.Driver as Driver exposing (Driver)


{-| A driver named by a string, the way the source data spells it. Fails the test when the string has no surname in it.
-}
driverNamed : String -> Driver
driverNamed fullName =
    case Driver.fromUppercasedSurname fullName of
        Just driver ->
            driver

        Nothing ->
            Debug.todo ("no driver named " ++ fullName)
