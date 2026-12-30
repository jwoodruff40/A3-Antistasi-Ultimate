#include "..\..\script_component.hpp"

params ["_markerX"];

if (!isServer and hasInterface) exitWith{};

private _difficultX = random 10 < tierWar;
private _positionX = getMarkerPos _markerX;
private _sideX = [Invaders, Occupants] select (sidesX getVariable [_markerX,sideUnknown] == Occupants);
private _faction = Faction(_sideX);
private _limit = if (_difficultX) then {
	30 call SCRT_fnc_misc_getTimeLimit
} else {
	60 call SCRT_fnc_misc_getTimeLimit
};
_limit params ["_dateLimitNum", "_displayTime"];

private _nameDest = [_markerX] call FUNCMAIN(localizar);
private _typeVehX = selectRandom (_faction get "vehiclesAmmoTrucks");
private _size = [_markerX] call FUNCMAIN(sizeMarker);

private _road = [_positionX] call FUNCMAIN(findNearestGoodRoad);
private _pos = position _road;
_pos = _pos findEmptyPosition [1,60,_typeVehX];
if (_pos isEqualTo []) then {_pos = position _road};

private _taskId = "LOG" + str A3A_taskCount;
[[teamPlayer,civilian],_taskId,[format [localize "STR_A3A_Missions_LOG_Ammo_task_desc",_nameDest,_displayTime],localize "STR_A3A_Missions_LOG_Ammo_task_header",_markerX],_pos,false,0,true,"rearm",true] call BIS_fnc_taskCreate;
[_taskId, "LOG", "CREATED"] remoteExecCall [QFUNCMAIN(taskUpdate), 2];

waitUntil {sleep 1;(dateToNumber date > _dateLimitNum) or {(spawner getVariable _markerX != 2 and (sidesX getVariable [_markerX,sideUnknown] != teamPlayer))}};
private _bonus = [1, 2] select (_difficultX);
private _truckX = objNull;
private _groupX = nil;
private _groupX1 = nil;

if ((spawner getVariable _markerX != 2) and (sidesX getVariable [_markerX,sideUnknown] != teamPlayer)) then {
	private _truckX = _typeVehX createVehicle _pos;
	_truckX setDir (getDir _road);
	[_truckX] spawn FUNCMAIN(fillLootCrate);
	[_truckX, _sideX] call FUNCMAIN(AIVEHinit);

	private _mrk = createMarkerLocal [format ["%1patrolarea", floor random 100], _pos];
	_mrk setMarkerShapeLocal "RECTANGLE";
	_mrk setMarkerSizeLocal [20,20];
	_mrk setMarkerTypeLocal "hd_warning";
	_mrk setMarkerColorLocal "ColorRed";
	_mrk setMarkerBrushLocal "DiagGrid";
	if (!debug) then {_mrk setMarkerAlphaLocal 0};
	private _typeGroup = if (_difficultX) then {
		selectRandom ([_faction, "groupsTierSquads"] call SCRT_fnc_unit_flattenTier)
	} else {
		selectRandom ([_faction, "groupsTierSmall"] call SCRT_fnc_unit_flattenTier)
	};
	_groupX = [_pos,_sideX, _typeGroup] call FUNCMAIN(spawnGroup);
	sleep 1;
	if (random 10 < 33) then
		{
		private _dog = [_groupX, "Fin_random_F",_positionX,[],0,"FORM"] call FUNCMAIN(createUnit);
		[_dog] spawn FUNCMAIN(guardDog);
		};

	[_groupX, "Patrol_Area", 25, 50, 100, false, [], false] call FUNCMAIN(patrolLoop);

	_groupX1 = [_pos,_sideX,_typeGroup] call FUNCMAIN(spawnGroup);
	sleep 1;

	[_groupX1, "Patrol_Area", 25, 50, 100, false, [], false] call FUNCMAIN(patrolLoop);

	{[_x,""] call FUNCMAIN(NATOinit)} forEach units _groupX;
	{[_x,""] call FUNCMAIN(NATOinit)} forEach units _groupX1;

	private _fnc_truckReturnedToBase = {
		//DistanceSqr is faster, and we're hard coding it anyway.
		(_truckX distanceSqr posHQ) < 10000;
	};

	waitUntil {sleep 3; (not alive _truckX) or (dateToNumber date > _dateLimitNum) or (call _fnc_truckReturnedToBase)};

	if (dateToNumber date > _dateLimitNum) then {
		[_taskId, "LOG", "FAILED"] call FUNCMAIN(taskSetState);
		[-1200*_bonus, _sideX] remoteExec [QFUNCMAIN(timingCA),2];
		[-10*_bonus,theBoss] call FUNCMAIN(addScorePlayer);
	};
	if (!alive _truckX or {(call _fnc_truckReturnedToBase)}) then {

			[_taskId, "LOG", "SUCCEEDED"] call FUNCMAIN(taskSetState);
			[0,300*_bonus] remoteExec [QFUNCMAIN(resourcesFIA),2];
			[1200*_bonus, _sideX] remoteExec [QFUNCMAIN(timingCA),2];
			{
				[15 * _bonus,_x] call FUNCMAIN(addScorePlayer);
    			[300 * _bonus,_x] call FUNCMAIN(addMoneyPlayer);
			} forEach (call SCRT_fnc_misc_getRebelPlayers);
			[5,theBoss] call FUNCMAIN(addScorePlayer);
			[200,theBoss, true] call FUNCMAIN(addMoneyPlayer);
		};
} else {
	[_taskId, "LOG", "FAILED"] call FUNCMAIN(taskSetState);
	[-1200*_bonus, _sideX] remoteExec [QFUNCMAIN(timingCA),2];
	[-10*_bonus,theBoss] call FUNCMAIN(addScorePlayer);
};

[_taskId, "LOG", 1200] spawn FUNCMAIN(taskDelete);
if (!isNull _truckX) then {
	// TODO: Head off to nearby base
	[_groupX] spawn FUNCMAIN(groupDespawner);
	[_groupX1] spawn FUNCMAIN(groupDespawner);
	[_truckX] spawn FUNCMAIN(vehDespawner);
	// delete truck contents maybe?
};
