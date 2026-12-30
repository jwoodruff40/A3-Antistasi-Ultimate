#include "..\..\script_component.hpp"
params [
	["_typeVehX", "", [""]]
];

if (_typeVehX isEqualTo "") exitWith {[localize "STR_A3A_addFiaVeh_header", localize "STR_A3AP_error_empty_generic"] call FUNCMAIN(customHint);};
if (!(isNil "HR_GRG_placing") && {HR_GRG_placing}) exitWith {[localize "STR_A3A_addFiaVeh_header", localize "STR_A3AP_error_already_placing_generic"] call FUNCMAIN(customHint);};
if (player != player getVariable ["owner",player]) exitWith {[localize "STR_A3A_addFiaVeh_header", localize "STR_A3AP_error_aicontrol_generic"] call FUNCMAIN(customHint);};
if ([getPosATL player] call FUNCMAIN(enemyNearCheck)) exitWith {[localize "STR_A3A_addFiaVeh_header", localize "STR_A3AP_error_enemynear_generic"] call FUNCMAIN(customHint);};

private _cost = [_typeVehX] call FUNCMAIN(vehiclePrice);
private _resourcesFIA = 0;

if (player != theBoss) then {
	_resourcesFIA = player getVariable "moneyX";
} else {
	private _factionMoney = server getVariable "resourcesFIA";
	if (_cost <= _factionMoney) then {
		_resourcesFIA = _factionMoney;
	} else {
		_resourcesFIA = player getVariable "moneyX";
	};
};

if (_resourcesFIA < _cost) exitWith {
	[localize "STR_A3A_addFiaVeh_header", format [localize "STR_A3AP_error_veh_not_enough_money_generic", _cost, A3A_faction_civ get "currencySymbol"]] call FUNCMAIN(customHint);
};

private _nearestMarker = [markersX select {sidesX getVariable [_x,sideUnknown] == teamPlayer},player] call BIS_fnc_nearestPosition;

private _extraMessage =	format [localize "STR_veh_callback_select_veh_generic", _cost,  A3A_faction_civ get "currencySymbol"];
private _fnc_placed = {
	params ["_vehicle", "_cost"];
	if (isNull _vehicle) exitWith {};
	private _factionMoney = server getVariable "resourcesFIA";

	if (player == theBoss && {_cost <= _factionMoney}) then {
		[0,(-1 * _cost)] remoteExec [QFUNCMAIN(resourcesFIA),2];
	}
	else {
		[-1 * _cost] call FUNCMAIN(resourcesPlayer);
		_vehicle setVariable ["ownerX",getPlayerUID player,true];
		playSound "A3AP_UiSuccess";
	};

	player reveal _vehicle;
	petros directSay "SentGenBaseUnlockVehicle";

	if (!HR_GRG_hasFuelSource) then { 
		_vehicle setFuel random [0.10, 0.25, 0.35];
	}; 

	[_vehicle, teamPlayer] call FUNCMAIN(AIVehInit);

	if (_vehicle isKindOf "StaticWeapon") then {
		[_vehicle] call FUNCMAIN(addToStaticsToSave);
	};
};

[_typeVehX, _fnc_placed, {false}, [_cost], nil, nil, nil, _extraMessage] call HR_GRG_fnc_confirmPlacement;
