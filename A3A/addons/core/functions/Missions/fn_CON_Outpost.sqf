#include "..\..\script_component.hpp"

params ["_markerX"];

//Mission: Conquer the outpost
if (!isServer and hasInterface) exitWith{};

private _zones = (outposts + seaports + resourcesX + factories);
private _zonesFrontline = [_zones select {[_x] call FUNCMAIN(isFrontlineNoFIA)}];
if (_markerX in _zonesFrontline && !(_markerX in controlsX)) exitWith {
	[[_markerX],QFUNCMAIN(CON_Outpost_Compet)] remoteExec [QFUNCMAIN(scheduler),2];
};

private _difficultX = random 10 < tierWar;
private _positionX = getMarkerPos _markerX;

private _limit = if (_difficultX) then {
	45 call SCRT_fnc_misc_getTimeLimit
} else {
	90 call SCRT_fnc_misc_getTimeLimit
};
_limit params ["_dateLimitNum", "_displayTime"];

private _markerSide = sidesX getVariable [_markerX, sideUnknown];

private _nameDest = [_markerX] call FUNCMAIN(localizar);
private _textX = "";
private _taskName = "";

switch (true) do {
	case (_markerX in resourcesX): {
		_textX = format [localize "STR_CON_Outpost_resources_desc", _nameDest, _displayTime];
		_taskName = localize "STR_CON_Outpost_resources_task";
	};
	case (_markerX in controlsX): {
		_textX = format [localize "STR_CON_Outpost_controls_desc", _nameDest, _displayTime];
		_taskName = localize "STR_CON_Outpost_controls_task";
	};
	default {
		_textX = format [localize "STR_CON_Outpost_outposts_desc", _nameDest, _displayTime];
		_taskName = localize "STR_CON_Outpost_outposts_task";
	};
};

private _taskId = "CON" + str A3A_taskCount;
[[teamPlayer,civilian],_taskId,[_textX,_taskName,_markerX],_positionX,false,0,true,"Target",true] call BIS_fnc_taskCreate;
[_taskId, "CON", "CREATED"] remoteExecCall [QFUNCMAIN(taskUpdate), 2];

waitUntil {sleep 1; dateToNumber date > _dateLimitNum or {sidesX getVariable [_markerX,sideUnknown] == teamPlayer}};

if (dateToNumber date > _dateLimitNum) then {
	[_taskId, "CON", "FAILED"] call FUNCMAIN(taskSetState);
	if (_difficultX) then {
		[20,0,_positionX] remoteExec [QFUNCMAIN(citySupportChange),2];
		[-1200, _markerSide] remoteExec [QFUNCMAIN(timingCA),2];
		[-20,theBoss] call FUNCMAIN(addScorePlayer);
	} else {
		[10,0,_positionX] remoteExec [QFUNCMAIN(citySupportChange),2];
		[-600, _markerSide] remoteExec [QFUNCMAIN(timingCA),2];
		[-10,theBoss] call FUNCMAIN(addScorePlayer);
	};
} else {
	sleep 10;
	[_taskId, "CON", "SUCCEEDED"] call FUNCMAIN(taskSetState);
	if (_difficultX) then {
		[0,800] remoteExec [QFUNCMAIN(resourcesFIA),2];
		[0,20,_positionX] remoteExec [QFUNCMAIN(citySupportChange),2];
		[1800, _markerSide] remoteExec [QFUNCMAIN(timingCA),2];
		{ 
			[450, _x] call FUNCMAIN(addMoneyPlayer);
			[20, _x] call FUNCMAIN(addScorePlayer);
		} forEach (call SCRT_fnc_misc_getRebelPlayers);
		[20, theBoss] call FUNCMAIN(addScorePlayer);
        [200,theBoss, true] call FUNCMAIN(addMoneyPlayer);
	} else {
		[0,600] remoteExec [QFUNCMAIN(resourcesFIA),2];
		[0,10,_positionX] remoteExec [QFUNCMAIN(citySupportChange),2];
		[1200, _markerSide] remoteExec [QFUNCMAIN(timingCA),2];
		{ 
			[250, _x] call FUNCMAIN(addMoneyPlayer);
			[10, _x] call FUNCMAIN(addScorePlayer);
		} forEach (call SCRT_fnc_misc_getRebelPlayers);
		[10, theBoss] call FUNCMAIN(addScorePlayer);
        [100, theBoss, true] call FUNCMAIN(addMoneyPlayer);
	};
};

[_taskId, "CON", 1200] spawn FUNCMAIN(taskDelete);
