#include "..\..\script_component.hpp"

params ["_object", "_time"];

[_object, _time] remoteExecCall [QFUNCMAIN(destroyObject), 0, _object];
