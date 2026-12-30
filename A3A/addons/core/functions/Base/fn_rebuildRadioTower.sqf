// Repairs a radio tower.
// Parameter should be present in antennasDead array
#include "..\..\script_component.hpp"
if (!isServer) exitWith { Error("Server-only function miscalled") };

params ["_antenna"];

if !(_antenna in antennasDead) exitWith { Error("Attempted to rebuild invalid radio tower") };
Info_1("Repairing Antenna %1",str _antenna);

antennasDead = antennasDead - [_antenna]; publicVariable "antennasDead";
[_antenna] call FUNCMAIN(repairRuinedBuilding);
antennas pushBack _antenna; publicVariable "antennas";

{if ([antennas,_x] call BIS_fnc_nearestPosition == _antenna) then {[_x,true] spawn FUNCMAIN(blackout)}} forEach citiesX;

private _mrkFinal = createMarker [format ["Ant%1", mapGridPosition _antenna], getPos _antenna];
_mrkFinal setMarkerShapeLocal "ICON";
_mrkFinal setMarkerTypeLocal "A3AU_radiotower_mrk";
_mrkFinal setMarkerColorLocal "ColorWhite";
_mrkFinal setMarkerText (localize "STR_radiotower");
mrkAntennas pushBack _mrkFinal;
publicVariable "mrkAntennas";

private _mrk = [mrkAntennas, _antenna] call BIS_fnc_nearestPosition;
_mrk setMarkerTypeLocal "A3AU_radiotower_mrk";
_mrk setMarkerColor "ColorWhite";

[_mrk] call FUNCMAIN(mrkUpdate);

_antenna addEventHandler ["Killed", {
    params ["_antenna"];
    _antenna removeAllEventHandlers "Killed";
    {if ([antennas,_x] call BIS_fnc_nearestPosition == _antenna) then {[_x,false] spawn FUNCMAIN(blackout)}} forEach citiesX;
    
    private _mrk = [mrkAntennas, _antenna] call BIS_fnc_nearestPosition;
    antennas = antennas - [_antenna];
    antennasDead pushBack _antenna;

    _mrk setMarkerType "A3AU_radiotower_dead_mrk";
    
    publicVariable "antennas"; 
    publicVariable "antennasDead"; 
    
    // Force UI update to show the "(Destroyed)" suffix again
    [_mrk] call FUNCMAIN(mrkUpdate);
    
    ["TaskSucceeded",["", localize "STR_notifiers_radiotower_destroyed"]] remoteExec ["BIS_fnc_showNotification",teamPlayer];
    ["TaskFailed",["", localize "STR_notifiers_radiotower_destroyed"]] remoteExec ["BIS_fnc_showNotification",Occupants];
}];

