#include "..\..\script_component.hpp"
params ["_units"];

private _unit = _units select 0;

if (_unit == Petros) exitWith {[localize "STR_control_unit_hint_header", localize "STR_control_unit_error_petros"] call FUNCMAIN(customHint);};
if (captive player) exitWith {[localize "STR_control_unit_hint_header", localize "STR_control_unit_error_undercover"] call FUNCMAIN(customHint);};
if (player != leader group player) exitWith {[localize "STR_control_unit_hint_header", localize "STR_control_unit_error_no_squad_leader"] call FUNCMAIN(customHint);};
if (isPlayer _unit) exitWith {[localize "STR_control_unit_hint_header", localize "STR_control_unit_error_no_player"] call FUNCMAIN(customHint);};
if (!(alive _unit) or (_unit getVariable ["incapacitated",false]))  exitWith {[localize "STR_control_unit_hint_header", localize "STR_control_unit_error_alive_only"] call FUNCMAIN(customHint);};
if (side _unit != teamPlayer) exitWith {[localize "STR_control_unit_hint_header", format [localize "STR_control_unit_error_rebel_only",A3A_faction_reb get "name"]] call FUNCMAIN(customHint);};
if (!isNil "A3A_FFPun_Jailed" && {(getPlayerUID player) in A3A_FFPun_Jailed}) exitWith {[localize "STR_control_unit_hint_header", localize "STR_control_unit_error_punish"] call FUNCMAIN(customHint);};

private _owner = player getVariable ["owner",player];
if (_owner!=player) exitWith {[localize "STR_control_unit_hint_header", localize "STR_control_unit_error_ai_recursion"] call FUNCMAIN(customHint);};

{
	if (!isNull objectParent _x) then {
	[_x] orderGetIn true;
	};
} forEach units group player;

private _face = face _unit;
private _speaker = speaker _unit;

_unit setVariable ["owner",player,true];
private _eh1 = player addEventHandler ["HandleDamage", {
	params ["_unit"];
	_unit removeEventHandler ["HandleDamage",_thisEventHandler];
	//removeAllActions _unit;
	selectPlayer _unit;
	(units group player) joinSilent group player;
	group player selectLeader player;
	[localize "STR_control_unit_hint_header", localize "STR_control_unit_damage_control_return_player"] call FUNCMAIN(customHint);
	nil;
}];
private _eh2 = _unit addEventHandler ["HandleDamage", {
	private _unit = _this select 0;
	_unit removeEventHandler ["HandleDamage",_thisEventHandler];
	removeAllActions _unit;
	selectPlayer (_unit getVariable "owner");
	(units group player) joinSilent group player;
	group player selectLeader player;
	[localize "STR_control_unit_hint_header",localize "STR_control_unit_damage_control_return_ai"] call FUNCMAIN(customHint);
	nil;
}];
selectPlayer _unit;

//otherwise unit will lose his identity
[_unit, createHashMapFromArray [["face", _face], ["speaker", _speaker]]] call FUNCMAIN(setIdentity);

if (fatigueEnabled isEqualTo false) then {
	_unit enableFatigue false;
};

if (staminaEnabled isEqualTo false) then {
	_unit enableStamina false;
};

private _newWeaponSway = swayEnabled / 100;
_unit setCustomAimCoef _newWeaponSway;

private _timeX = aiControlTime;

_unit addAction [(localize "STR_antistasi_actions_return_control_to_ai"),{selectPlayer leader (group (_this select 0))}];

waitUntil {sleep 1; 
	[localize "STR_control_unit_hint_header", format [localize "STR_control_unit_time_to_return_to_original_body", _timeX]] call FUNCMAIN(customHint); 
	_timeX = _timeX - 1; 

	(_timeX == -1) or (isPlayer (leader group player))
};

removeAllActions _unit;
selectPlayer (_unit getVariable ["owner",_unit]);
(units group player) joinSilent group player;
group player selectLeader player;
_unit removeEventHandler ["HandleDamage",_eh2];
player removeEventHandler ["HandleDamage",_eh1];
[localize "STR_control_unit_hint_header", localize "STR_control_unit_return_to_original_body"] call FUNCMAIN(customHint);
playSound "A3AP_UiSuccess";
