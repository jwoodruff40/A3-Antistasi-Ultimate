#include "..\..\script_component.hpp"

#pragma hemtt ignore_variables ["_thisScript"]
params ["_veh", ["_checkNonRebel", false]];

if (_veh getVariable ["ownerSide", teamPlayer] == teamPlayer) exitWith {};			// don't use this for rebel vehicles
if (!isNil {_veh getVariable "inDespawner"}) exitWith {};
_veh setVariable ["inDespawner", true, true];
_veh setVariable ["A3A_despawnerHandle", _thisScript];

while {alive _veh} do
{
	sleep 60;
	if !(alive _veh) exitWith {};

	private _despawn = call {
		if (crew _veh findIf { alive _x } != -1) exitWith {false};
		if !(isNull attachedTo _veh) exitWith {false};		// don't despawn attached objects
		if ([distanceSPWN,1,_veh,teamPlayer] call FUNCMAIN(distanceUnits)) exitWith {false};
		if !(_checkNonRebel) exitWith {true};
		if ([distanceSPWN,1,_veh,Occupants] call FUNCMAIN(distanceUnits)) exitWith {false};
		if ([distanceSPWN,1,_veh,Invaders] call FUNCMAIN(distanceUnits)) exitWith {false};
		true;
	};

	if (_despawn) exitWith { deleteVehicle _veh };
};
