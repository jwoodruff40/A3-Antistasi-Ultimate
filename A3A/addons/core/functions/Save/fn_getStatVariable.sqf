#include "..\..\script_component.hpp"

private _varName = _this select 0;
private _varValue = [_varName] call FUNCMAIN(returnSavedStat);
if (isNil "_varValue") exitWith {};
[_varName,_varValue] call FUNCMAIN(loadStat);
