#include "..\..\script_component.hpp"

#define AMOUNT 250

private ["_resourcesPlayer","_pointsXJ","_target"];
_resourcesPlayer = player getVariable "moneyX";

private _amount = AMOUNT;
if (_resourcesPlayer <= 0) exitWith {
	[localize "STR_A3A_OrgPlayers_donateMoney_header", format [localize "STR_A3A_OrgPlayers_donateMoney_less250", A3A_faction_civ get "currencySymbol"]] call SCRT_fnc_misc_deniedHint;
};

if (_resourcesPlayer < _amount && {_resourcesPlayer != 0}) then {
	_amount = _resourcesPlayer;
};

if (count _this == 0) exitWith {
	[0,_amount] remoteExec [QFUNCMAIN(resourcesFIA),2];
	_pointsXJ = (player getVariable "score") + 1;
	player setVariable ["score",_pointsXJ,true];
	[-_amount] call FUNCMAIN(resourcesPlayer);
	[localize "STR_A3A_OrgPlayers_donateMoney_header", format [localize "STR_A3A_OrgPlayers_donateMoney_success", A3A_faction_civ get "currencySymbol"]] call FUNCMAIN(customHint);
};

_target = cursorTarget;
if (!isPlayer _target) exitWith {
	[localize "STR_A3A_OrgPlayers_donateMoney_header",localize "STR_A3A_OrgPlayers_donateMoney_no_player"] call SCRT_fnc_misc_deniedHint;
};

[-_amount] call FUNCMAIN(resourcesPlayer);
[_amount] remoteExec [QFUNCMAIN(resourcesPlayer), _target];

[localize "STR_A3A_OrgPlayers_donateMoney_header", format [localize "STR_A3A_OrgPlayers_donateMoney_player", name _target, A3A_faction_civ get "currencySymbol",_amount]] call FUNCMAIN(customHint);
