#include "..\..\script_component.hpp"

params [["_unit", player]];

Info("IMS Stealth Kill EH Added");

_unit setVariable ["IMS_EventHandler_StealthKill",{
    params["_unit", "_victim", "_weapon"];

    if (captive _unit) then 
    {
        private _units = [];
        {
            if (alive _x && {_x isNotEqualTo _victim} && {!(isPlayer _x)}) then
            {
                _units pushBack _x;
            };
        } forEach nearestObjects [_unit, ["CAManBase"], 20];
        // hint str _units;
        {
            if ([(side _x), resistance] call BIS_fnc_sideIsEnemy || {(side _x) isEqualTo civilian}) then
            {
                if (side _x isEqualTo civilian && {(round random 3) isEqualTo 1}) then {
                    [_unit] call FUNCMAIN(civilianPanic);
                };
                _unit setCaptive false;
                ["Undercover", "You were detected doing a stealth kill!"] call FUNCMAIN(customHint);
            };
        } forEach _units
    };
},true];
