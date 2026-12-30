#include "..\..\script_component.hpp"

/*
    Author: [Håkon]
    Description:
        Generic attachedObjects counter with standardised exceptions

        Exceptions:
        Null
        Source ("#particelSource" etc.)

    Arguments:
    0. <Object> Object to count attached objects off

    Return Value:
    <Int> Number of attached object

    Scope: Any
    Environment: Any
    Public: Yes
    Dependencies:

    Example: [_object] call FUNCMAIN(countAttachedObjects);

    License: MIT License
*/
params [["_object", objNull, [objNull]]];

count ([_object] call FUNCMAIN(attachedObjects));


