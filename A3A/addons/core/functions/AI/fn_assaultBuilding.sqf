#include "..\..\script_component.hpp"

params ["_unit", "_nearX", "_building"];

_unit setVariable["maneuvering", true];
_building setVariable["assaulted", true];

private _buildingPos = _building buildingPos -1;

private _targetPos = if (_buildingPos isEqualTo []) then {
	position _nearX;
} else {
	[_buildingPos, _nearX] call BIS_fnc_nearestPosition;
};

_unit doMove _targetPos;

waitUntil[{
	!([_unit] call FUNCMAIN(canFight)) || { !([_nearX] call FUNCMAIN(canFight)) }
}, 60, 5];

_building setVariable["assaulted", false];
_unit setVariable["maneuvering", false];

_unit call FUNCMAIN(recallGroup);
