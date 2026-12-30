#include "..\..\script_component.hpp"
params ["_vehicle"];

[_vehicle, [localize "STR_antistasi_actions_breach_vehicle", FUNCMAIN(startBreachVehicle),nil,4,false,true,"","(isPlayer _this) && (_this == vehicle _this)",5]] remoteExec ["addAction", 0, _vehicle];
