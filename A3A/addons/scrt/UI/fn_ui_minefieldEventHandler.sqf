#include "..\script_component.hpp"

params ["_mode"];

if(_mode == "ADD") then {
    [
        "minefieldMap",
        "onMapSingleClick",
        {
            playSound "readoutClick";
            [minefieldType, _pos] spawn FUNCMAIN(mineDialog);
        },
        []
	] call BIS_fnc_addStackedEventHandler;
} else {
    ["minefieldMap", "onMapSingleClick"] call BIS_fnc_removeStackedEventHandler;
};
