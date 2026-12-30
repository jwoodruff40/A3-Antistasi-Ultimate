#include "..\..\script_component.hpp"

if(!canSuspend) exitWith
{
  [] spawn FUNCMAIN(convoyDebug);
};

if(isDedicated) exitWith {};

if(!isServer && {(call BIS_fnc_admin <= 0)}) exitWith
{
    ["Convoy Test", "Only server admins can execute the convoy test!"] call FUNCMAIN(customHint);
};

markedPos = [];

["Convoy Test", "Select the spot from which the convoy will start."] call FUNCMAIN(customHint);

if (!visibleMap) then {openMap true};
onMapSingleClick "markedPos = _pos;";

waitUntil {sleep 1; (markedPos isNotEqualTo []) or (!visibleMap)};
onMapSingleClick "";

if (!visibleMap) exitWith {};

private _startPos = markedPos;
markedPos = [];

private _startMarker = createMarkerLocal ["ConvoyStart", _startPos];
_startMarker setMarkerShapeLocal "ICON";
_startMarker setMarkerTypeLocal "hd_destroy";
_startMarker setMarkerColorLocal "ColorRed";
_startMarker setMarkerTextLocal "Convoy Start";

["Convoy Test", "Select the spot to which the convoy will go."] call FUNCMAIN(customHint);

onMapSingleClick "markedPos = _pos;";

waitUntil {sleep 1; (markedPos isNotEqualTo []) or (!visibleMap)};
onMapSingleClick "";

if (!visibleMap) exitWith {deleteMarker _startMarker};

private _endPos = markedPos;
markedPos = [];

private _path = [_startPos, _endPos] call FUNCMAIN(findPath);
deleteMarker _startMarker;

if(_path isEqualTo []) exitWith
{
    ["Convoy Test", "Cannot find a path between the given points!"] call FUNCMAIN(customHint);
};

[_path, 600] call FUNCMAIN(drawPath);

private _vehicles = [["B_MRAP_01_F", ["B_W_Crew_F"], []], ["B_APC_Tracked_01_rcws_F", ["B_W_Crew_F","B_W_Crew_F","B_W_Crew_F"], []]];


[69420, _vehicles, _startPos, _endPos, [], "ATTACK", west] spawn FUNCMAIN(createConvoy);
