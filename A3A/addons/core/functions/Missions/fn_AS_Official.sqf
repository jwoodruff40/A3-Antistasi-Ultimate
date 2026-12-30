params ["_markerX"];

#include "..\..\script_component.hpp"
//Mission: Assassinate an official
if (!isServer and hasInterface) exitWith{};

private _difficultX = random 10 < tierWar;
private _leave = false;
private _contactX = objNull;
private _groupContact = grpNull;
private _tsk = "";
private _sideX = sidesX getVariable [_markerX,sideUnknown];
private _faction = Faction(_sideX);
private _positionX = getMarkerPos _markerX;

private _limit = if (_difficultX) then {
	30 call SCRT_fnc_misc_getTimeLimit
} else {
	60 call SCRT_fnc_misc_getTimeLimit
};
_limit params ["_dateLimitNum", "_displayTime"];

private _nameDest = [_markerX] call FUNCMAIN(localizar);
private _taskString = format [
	localize "STR_A3A_Missions_AS_Official_task_desc",
	_faction get "name",
	[_markerX] call FUNCMAIN(localizar),
	_displayTime
];

private _taskId = "AS" + str A3A_taskCount;
[[teamPlayer,civilian],_taskId,[_taskString,format [localize "STR_A3A_Missions_AS_Official_task_header", _faction get "name"],_markerX],_positionX,false,0,true,"Kill",true] call BIS_fnc_taskCreate;
[_taskId, "AS", "CREATED"] remoteExecCall [QFUNCMAIN(taskUpdate), 2];

private _grp = createGroup _sideX;
private _officialClass = _faction get "unitOfficial";
private _official = [_grp, _officialClass, _positionX, [], 0, "NONE"] call FUNCMAIN(createUnit);

private _bodyguardClass = [_faction get "unitRifle"] call SCRT_fnc_unit_getTiered;
private _pilot = [_grp, _bodyguardClass, _positionX, [], 0, "NONE"] call FUNCMAIN(createUnit);
if (_difficultX) then {
	for "_i" from 1 to 4 do {
	_pilot = [_grp, _bodyguardClass, _positionX, [], 0, "NONE"] call FUNCMAIN(createUnit);
	};
};

_grp selectLeader _official;
sleep 1;

[_grp, "Patrol_Area", 25, 50, 100, false, [], true] call FUNCMAIN(patrolLoop);

{[_x] call FUNCMAIN(NATOinit); _x allowFleeing 0} forEach units _grp;

waitUntil {sleep 1; (dateToNumber date > _dateLimitNum) or (not alive _official)};

if (!alive _official) then {
	[_taskId, "AS", "SUCCEEDED"] call FUNCMAIN(taskSetState);
	if (_difficultX) then {
		[0,600] remoteExec [QFUNCMAIN(resourcesFIA),2];
		[2400, _sideX] remoteExec [QFUNCMAIN(timingCA),2];
		{
			[45,_x] call FUNCMAIN(addScorePlayer);
    		[800,_x] call FUNCMAIN(addMoneyPlayer);
		} forEach (call SCRT_fnc_misc_getRebelPlayers);
		[10,theBoss] call FUNCMAIN(addScorePlayer);
		[400,theBoss, true] call FUNCMAIN(addMoneyPlayer);
		[_markerX,60] call FUNCMAIN(addTimeForIdle);
	} else {
		[0,300] remoteExec [QFUNCMAIN(resourcesFIA),2];
		[1800, _sideX] remoteExec [QFUNCMAIN(timingCA),2];
		{
			[25,_x] call FUNCMAIN(addScorePlayer);
    		[500,_x] call FUNCMAIN(addMoneyPlayer);
		} forEach (call SCRT_fnc_misc_getRebelPlayers);
		[5,theBoss] call FUNCMAIN(addScorePlayer);
		[200,theBoss, true] call FUNCMAIN(addMoneyPlayer);
		[_markerX,30] call FUNCMAIN(addTimeForIdle);
	};
} else {
	[_taskId, "AS", "FAILED"] call FUNCMAIN(taskSetState);
	if (_difficultX) then {
		[-1200, _sideX] remoteExec [QFUNCMAIN(timingCA),2];
		[-40,theBoss] call FUNCMAIN(addScorePlayer);
		[_markerX,-60] call FUNCMAIN(addTimeForIdle);
	} else {
		[-600, _sideX] remoteExec [QFUNCMAIN(timingCA),2];
		[-20,theBoss] call FUNCMAIN(addScorePlayer);
		[_markerX,-30] call FUNCMAIN(addTimeForIdle);
	};
};

sleep 30;

deleteVehicle units _grp;
deleteGroup _grp;

[_taskId, "AS", 1200] spawn FUNCMAIN(taskDelete);
