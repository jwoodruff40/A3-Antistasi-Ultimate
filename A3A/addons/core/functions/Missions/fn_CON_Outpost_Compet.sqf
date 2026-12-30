#include "..\..\script_component.hpp"

params ["_markerX"];
//Mission: Conquer the outpost, before other faction will do it.
if (!isServer and hasInterface) exitWith{};
private _difficultX = random 10 < tierWar;
private _positionX = getMarkerPos _markerX;
private _limit = if (_difficultX) then {
	45 call SCRT_fnc_misc_getTimeLimit
} else {
	90 call SCRT_fnc_misc_getTimeLimit
};
_limit params ["_dateLimitNum", "_displayTime"];
private _markerSide = sidesX getVariable [_markerX, sideUnknown];
private _oppositeside = objNull;
if (_markerSide == Occupants) then {
	_oppositeside = Invaders;
} else {
	_oppositeside = Occupants;
};
private _nameDest = [_markerX] call FUNCMAIN(localizar);
private _textX = "";
private _taskName = "";
if ((_oppositeside == Occupants && areOccupantsDefeated) || {(_oppositeside == Invaders && areInvadersDefeated)}) exitWith {
	[[_markerX],QFUNCMAIN(CON_Outpost)] remoteExec [QFUNCMAIN(scheduler),2];
};
switch (true) do {
	case (_markerX in resourcesX): {
		_textX = format [localize "STR_CON_Outpost_resources_compet_desc", _nameDest, _displayTime, _oppositeside]; ///add stringtables
		_taskName = localize "STR_CON_Outpost_resources_compet_task";
	};
	case (_markerX in controlsX): {
		_textX = format [localize "STR_CON_Outpost_controls_compet_desc", _nameDest, _displayTime, _oppositeside];
		_taskName = localize "STR_CON_Outpost_controls_compet_task";
	};
	default {
		_textX = format [localize "STR_CON_Outpost_outposts_compet_desc", _nameDest, _displayTime, _oppositeside];
		_taskName = localize "STR_CON_Outpost_outposts_compet_task";
	};
};
private _taskId = "CON" + str A3A_taskCount;
[[teamPlayer,civilian],_taskId,[_textX,_taskName,_markerX],_positionX,false,0,true,"Target",true] call BIS_fnc_taskCreate;
[_taskId, "CON", "CREATED"] remoteExecCall [QFUNCMAIN(taskUpdate), 2];
private _delay = 30 + (round random 20);
private _targPos = markerPos _markerX;
private _airbase = [_oppositeside, markerPos _markerX] call FUNCMAIN(availableBasesAir);

private _vehCount = [2, 4] select (_difficultX);
if (_markerX in (airportsX + milbases)) then {
	_vehCount = 6;
};

[_markerX, _airbase, _vehCount] spawn FUNCMAIN(wavedAttack);
// Prepare despawn conditions
private _endTime = time + 2700;

waitUntil {sleep 1; dateToNumber date > _dateLimitNum or {sidesX getVariable [_markerX,sideUnknown] == teamPlayer}};

// add a check if all players are dead, in the area of a marker
// Or add a check if possible to determite whenver other faction managed to capture marker, or leave it as is
if (dateToNumber date > _dateLimitNum) then { ///here we need to add check if defenders or players in the area are dead or if there are more attackers then defenders
	[_taskId, "CON", "FAILED"] call FUNCMAIN(taskSetState);
	if (_difficultX) then {
		[20,0,_positionX] remoteExec [QFUNCMAIN(citySupportChange),2];
		[-1200, _markerSide] remoteExec [QFUNCMAIN(timingCA),2];
		[-20,theBoss] call FUNCMAIN(addScorePlayer);
		//[_oppositeside, _markerX] spawn FUNCMAIN(markerChange);
	} else {
		[10,0,_positionX] remoteExec [QFUNCMAIN(citySupportChange),2];
		[-600, _markerSide] remoteExec [QFUNCMAIN(timingCA),2];
		[-10,theBoss] call FUNCMAIN(addScorePlayer);
		//[_oppositeside, _markerX] spawn FUNCMAIN(markerChange);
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
			[30, _x] call FUNCMAIN(addScorePlayer);
		} forEach (call SCRT_fnc_misc_getRebelPlayers);
		[30, theBoss] call FUNCMAIN(addScorePlayer);
        [300,theBoss, true] call FUNCMAIN(addMoneyPlayer);
	} else {
		[0,600] remoteExec [QFUNCMAIN(resourcesFIA),2];
		[0,10,_positionX] remoteExec [QFUNCMAIN(citySupportChange),2];
		[1200, _markerSide] remoteExec [QFUNCMAIN(timingCA),2];
		{ 
			[250, _x] call FUNCMAIN(addMoneyPlayer);
			[20, _x] call FUNCMAIN(addScorePlayer);
		} forEach (call SCRT_fnc_misc_getRebelPlayers);
		[20, theBoss] call FUNCMAIN(addScorePlayer);
        [200, theBoss, true] call FUNCMAIN(addMoneyPlayer);
	};
};
[_taskId, "CON", 1200] spawn FUNCMAIN(taskDelete);
