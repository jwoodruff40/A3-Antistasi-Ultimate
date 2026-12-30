#include "..\..\script_component.hpp"

params["_unit"];

_unit setVariable ["respawning",false];
[_unit] remoteExecCall [QFUNCMAIN(punishment_FF_addEH),_unit,false];
_unit addEventHandler ["HandleDamage", FUNCMAIN(handleDamage)];
