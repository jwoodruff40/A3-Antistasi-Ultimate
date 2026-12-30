#include "..\..\script_component.hpp"

params ["_typeUnit"];

if !(player call FUNCMAIN(isMember)) exitWith {[localize "STR_A3A_reinf_reinfPlayer_header", localize "STR_A3A_reinf_reinfPlayer_only_members"] call FUNCMAIN(customHint);};

if (recruitCooldown > time) exitWith {[localize "STR_A3A_reinf_reinfPlayer_header", format [localize "STR_A3A_reinf_reinfPlayer_cooldown",round (recruitCooldown - time)]] call FUNCMAIN(customHint);};

if (player != player getVariable ["owner",player]) exitWith {[localize "STR_A3A_reinf_reinfPlayer_header", localize "STR_A3A_reinf_reinfPlayer_aicontrol"] call FUNCMAIN(customHint);};

if ([getPosATL player] call FUNCMAIN(enemyNearCheck)) exitWith {[localize "STR_A3A_reinf_reinfPlayer_header", localize "STR_A3A_reinf_reinfPlayer_enemy_near"] call FUNCMAIN(customHint);};

if (player != leader group player) exitWith {[localize "STR_A3A_reinf_reinfPlayer_header", localize "STR_A3A_reinf_reinfPlayer_no_leader"] call FUNCMAIN(customHint);};

private _hr = server getVariable "hr";

if (_hr < 1) exitWith {[localize "STR_A3A_reinf_reinfPlayer_header", localize "STR_A3A_reinf_reinfPlayer_no_hr"] call FUNCMAIN(customHint);};
private _costs = server getVariable _typeUnit;
private _resourcesFIA = player getVariable ["moneyX", 0];

if (_costs > _resourcesFIA) exitWith {[localize "STR_A3A_reinf_reinfPlayer_header", format [localize "STR_A3A_reinf_reinfPlayer_no_money", _costs, A3A_faction_civ get "currencySymbol"]] call FUNCMAIN(customHint);};

if ((count units group player) + (count units stragglers) > 9) exitWith {[localize "STR_A3A_reinf_reinfPlayer_header", localize "STR_A3A_reinf_reinfPlayer_full_squad"] call FUNCMAIN(customHint);};

// private _weaponHM = createHashMapFromArray [
// 	[A3A_faction_reb get "unitSniper", "SniperRifles"],
// 	[A3A_faction_reb get "unitLAT", "RocketLaunchers"],
// 	[A3A_faction_reb get "unitMG", "MachineGuns"],
// 	[A3A_faction_reb get "unitGL", "GrenadeLaunchers"],
// 	[A3A_faction_reb get "unitAA", "MissileLaunchersAA"],
// 	[A3A_faction_reb get "unitAT", "MissileLaunchersAT"]
// ];

// if (A3A_rebelGear getOrDefault [_weaponHM getOrDefault [_typeUnit, ""], false] isEqualTo []) exitWith {
// 	[localize "STR_A3A_reinf_reinfPlayer_header", localize "STR_A3A_reinf_reinfPlayer_no_weapons_equip"] call FUNCMAIN(customHint);
// };

private _unit = [group player, _typeUnit, position player, [], 0, "NONE"] call FUNCMAIN(createUnit);

[-1, 0] remoteExec [QFUNCMAIN(resourcesFIA),2];
[- _costs] call FUNCMAIN(resourcesPlayer);
[localize "STR_A3A_reinf_reinfPlayer_header", localize "STR_A3A_reinf_reinfPlayer_success"] call FUNCMAIN(customHint);

[_unit] spawn FUNCMAIN(FIAinit);
_unit disableAI "AUTOCOMBAT";
sleep 1;
petros directSay "SentGenReinforcementsArrived";
