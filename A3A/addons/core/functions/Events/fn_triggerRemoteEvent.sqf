#include "..\..\script_component.hpp"
/* ----------------------------------------------------------------------------
Function: A3A_fnc_triggerRemoteEvent

Description:
    Wrapper function to CBA_fnc_remoteEvent.

    Raises a CBA event on all machines, except the local one.

Parameters:
    0: _eventName - Type of event to publish <STRING>
    1: _params - Parameters to pass to the event handlers <ANY>

Optional:

Example:
    (begin example)
    ["MyEvent1"] call FUNCMAIN(triggerRemoteEvent);
    ["MyEvent1", "Hello, world"] call FUNCMAIN(triggerRemoteEvent);
    ["MyEvent1", [0, 42, 1337]] call FUNCMAIN(triggerRemoteEvent);
    (end example)

Returns:
    Nothing

Environment:
    Client/Server, Unscheduled

Author:
    UnseenKill/gor3Splatter
---------------------------------------------------------------------------- */
Trace_1(QFUNCMAIN(triggerRemoteEvent),_this);

if !assert(params[
    ["_eventName", nil, [""]]
]) exitWith {};

call CBA_fnc_remoteEvent;

nil;
