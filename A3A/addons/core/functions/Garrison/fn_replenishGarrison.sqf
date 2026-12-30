#include "..\..\script_component.hpp"

params ["_marker"];

//This is the worst way to do this, find a better one
private _units = [_marker, _marker, false, true] call FUNCMAIN(selectReinfUnits);
[_marker, _units] call FUNCMAIN(addGarrison);
