#include "..\..\script_component.hpp"

params ["_markerX"];

//Mission: Conquer the outpost, with zombies (zombie modset) - we want this to look the exact same as a conquest mission until you get there
if (!isServer and hasInterface) exitWith{};

private _difficultX = random 10 < tierWar;
private _positionX = getMarkerPos _markerX;

private _limit = if (_difficultX) then {
	45 call SCRT_fnc_misc_getTimeLimit
} else {
	90 call SCRT_fnc_misc_getTimeLimit
}; _limit params ["_dateLimitNum", "_displayTime"];

private _civNonHuman = Faction(civilian) getOrDefault ["attributeCivNonHuman", false];
if !(_civNonHuman) exitWith {
	["CON"] remoteExec [QFUNCMAIN(missionRequest),2];
    Info("Current civ faction is not non-human. Rerolling");
};

private _markerSide = sidesX getVariable [_markerX, sideUnknown];

private _nameDest = [_markerX] call FUNCMAIN(localizar);
private _textX = "";
private _taskName = "";

switch (true) do 
{
	case (_markerX in resourcesX): 
	{
		_textX = format [localize "STR_CON_Outpost_resources_desc", _nameDest, _displayTime];
		_taskName = localize "STR_CON_Outpost_resources_task";
	};
	case (_markerX in controlsX): 
	{
		_textX = format [localize "STR_CON_Outpost_controls_desc", _nameDest, _displayTime];
		_taskName = localize "STR_CON_Outpost_controls_task";
	};
	default 
	{
		_textX = format [localize "STR_CON_Outpost_outposts_desc", _nameDest, _displayTime];
		_taskName = localize "STR_CON_Outpost_outposts_task";
	};
};

private _taskId = "CON" + str A3A_taskCount;
[
	[teamPlayer, civilian],
	_taskId,
	[_textX, _taskName, _markerX],
	_positionX,
	false,
	0,
	true,
	"Target",
	true
] call BIS_fnc_taskCreate;
[_taskId, "CON", "CREATED"] remoteExecCall [QFUNCMAIN(taskUpdate), 2];

waitUntil {
	sleep 5;
	((call SCRT_fnc_misc_getRebelPlayers) inAreaArray [_positionX, 200, 200] isNotEqualTo []) || {dateToNumber date > _dateLimitNum}
};

if (dateToNumber date > _dateLimitNum) exitWith {
	[_taskId, "CON", "FAILED", true] call FUNCMAIN(taskSetState);
};

// Handle side change for inv/occ
private _groupSide = Invaders;
if (_markerSide == Invaders) then {
	_groupSide = Occupants;
};

private _groupZombies = createGroup _groupSide;
[3, 3, (random [5,7,9]), _positionX, _groupZombies] spawn A3U_fnc_spawnZombieWaves;

waitUntil {
	sleep 10;
	(sidesX getVariable [_markerX,sideUnknown] == teamPlayer) || {dateToNumber date > _dateLimitNum}
};

if (dateToNumber date > _dateLimitNum) then {
	[_taskId, "CON", "FAILED", true] call FUNCMAIN(taskSetState);
} else {
	[_taskId, "CON", "SUCCEEDED", true] call FUNCMAIN(taskSetState);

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

[_groupZombies] spawn FUNCMAIN(groupDespawner);
