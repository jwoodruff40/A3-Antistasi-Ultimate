#include "..\..\script_component.hpp"
params [
	["_typeVehX", "", [""]],
	["_addToGarage", false]
];

if (_typeVehX isEqualTo "") exitWith {[localize "STR_A3A_addFiaVeh_header", localize "STR_A3AP_error_empty_generic"] call FUNCMAIN(customHint);};
if (!(isNil "HR_GRG_placing") && {HR_GRG_placing}) exitWith {[localize "STR_A3A_addFiaVeh_header", localize "STR_A3AP_error_already_placing_generic"] call FUNCMAIN(customHint);};
if (player != player getVariable ["owner",player]) exitWith {[localize "STR_A3A_addFiaVeh_header", localize "STR_A3AP_error_aicontrol_generic"] call FUNCMAIN(customHint);};
if ([getPosATL player] call FUNCMAIN(enemyNearCheck)) exitWith {[localize "STR_A3A_addFiaVeh_header", localize "STR_A3AP_error_enemynear_generic"] call FUNCMAIN(customHint);};

private _cost = [_typeVehX] call A3U_fnc_blackMarketVehiclePrice;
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

if (player distance2D traderX > 50) exitWith {
	[localize "STR_A3A_addFiaVeh_header", localize "STR_veh_callback_arms_dealer_close"] call FUNCMAIN(customHint);
};

private _extraMessage =	format [localize "STR_veh_callback_select_veh_generic", _cost,  A3A_faction_civ get "currencySymbol"];
private _fnc_placed = {
	params ["_vehicle", "_cost", "_fnc_buyVehicle"];
	if (isNull _vehicle) exitWith {};

	[_vehicle, _cost] call _fnc_buyVehicle;
	[_vehicle, teamPlayer] call FUNCMAIN(AIVehInit);
	[_vehicle, teamPlayer] call SCRT_fnc_misc_tryInitVehicle;

	player reveal _vehicle;
};
private _fnc_buyVehicle = {
	params ["_vehicle", "_cost"];

	private _factionMoney = server getVariable "resourcesFIA";

	if (player == theBoss && {_cost <= _factionMoney}) then {
		[0,(-1 * _cost)] remoteExec [QFUNCMAIN(resourcesFIA),2];
	}
	else {
		[-1 * _cost] call FUNCMAIN(resourcesPlayer);
		if !(_vehicle isEqualType "") then { _vehicle setVariable ["ownerX",getPlayerUID player,true] };
		playSound "A3AP_UiSuccess";
	};
};
private _fnc_check = {
	[(player distance2D traderX > 50), localize "STR_veh_callback_arms_dealer_close"];
};

if (_addToGarage) then {
	[_typeVehX, _cost] call _fnc_buyVehicle;
	//[[_typeVehX], getPlayerUID player] remoteExecCall ["HR_GRG_fnc_addVehiclesByClass", 2]; // if we want to lock the vehicle when garaging
	[[_typeVehX], ""] remoteExecCall ["HR_GRG_fnc_addVehiclesByClass", 2];
} else {
	[_typeVehX, _fnc_placed, _fnc_check, [_cost, _fnc_buyVehicle], nil, nil, nil, _extraMessage] call HR_GRG_fnc_confirmPlacement;
};
