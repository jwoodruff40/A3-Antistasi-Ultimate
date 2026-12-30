#include "..\..\script_component.hpp"

params ["_markerX"];

//Mission: Logistic supplies
if (!isServer and hasInterface) exitWith{};

// Prevent spamming multiple supply missions
if (missionNamespace getVariable ["A3A_supplyMissionActive", false]) exitWith {
	[localize "STR_A3A_Missions_SUPP_Supplies_tip_header", localize "STR_A3U_supplies_already_active", true] remoteExec [QFUNCMAIN(customHint), theBoss];
};
missionNamespace setVariable ["A3A_supplyMissionActive", true, true];

private _groups = [];
private _difficultX = random 10 < tierWar;
private _positionX = getMarkerPos _markerX;

private _faction = Faction(Occupants);

private _limit = if (_difficultX) then {
	30 call SCRT_fnc_misc_getTimeLimit
} else {
	60 call SCRT_fnc_misc_getTimeLimit
};
_limit params ["_dateLimitNum", "_displayTime"];

private _nameDest = [_markerX] call FUNCMAIN(localizar);
private _taskId = "SUPP" + str A3A_taskCount;
[[teamPlayer,civilian],_taskId,[format [localize "STR_A3A_Missions_SUPP_Supplies_task_desc",_nameDest,_displayTime],format [localize "STR_A3A_Missions_SUPP_Supplies_task_header", _nameDest],_markerX],_positionX,false,0,true,"Heal",true] call BIS_fnc_taskCreate;
[_taskId, "SUPP", "CREATED"] remoteExecCall [QFUNCMAIN(taskUpdate), 2];

//Creating the box
private _pos = (getMarkerPos respawnTeamPlayer) findEmptyPosition [1,50,"Land_FoodSacks_01_cargo_brown_F"];
private _truckX = "Land_FoodSacks_01_cargo_brown_F" createVehicle _pos;
_truckX enableRopeAttach true;
_truckX allowDamage false;
[_truckX] call A3A_Logistics_fnc_addLoadAction;
_truckX addAction ["Delivery infos",
	{
		private _text = format [localize "STR_A3A_Missions_SUPP_Supplies_tip",(_this select 0) getVariable "destinationX"];
		[localize "STR_A3A_Missions_SUPP_Supplies_tip_header", _text] remoteExecCall [QFUNCMAIN(customHint),_this select 2];
	},
	nil,
	0,
	false,
	true,
	"",
	"(isPlayer _this) and (_this == _this getVariable ['owner',objNull])"
];
[_truckX, teamPlayer] call FUNCMAIN(AIVEHinit);
_truckX setVariable ["destinationX",_nameDest,true];

[_truckX,localize "STR_marker_supply_box"] spawn FUNCMAIN(inmuneConvoy);

waitUntil {sleep 1; dateToNumber date > _dateLimitNum or {spawner getVariable _markerX != 2}};

if ((spawner getVariable _markerX != 2) and {(sidesX getVariable [_markerX,sideUnknown] != teamPlayer)}) then {
	private _typeGroup = [
	_faction get "groupPoliceTeam",
		_faction get "groupPoliceSquad"
	] select _difficultX;

	private _groupX = [_positionX, Occupants, _typeGroup] call FUNCMAIN(spawnGroup);
	[_groupX, "Patrol_Area", 25, 100, 250, true, _positionX, false] call FUNCMAIN(patrolLoop);
	{[_x] call FUNCMAIN(NATOinit)} forEach units _groupX;

	_groups pushBack _groupX;
};

waitUntil {sleep 1; (dateToNumber date > _dateLimitNum) or ((_truckX distance _positionX < 40) and (isNull attachedTo _truckX) and (isNull ropeAttachedTo _truckX)) or (isNull _truckX)};

private _bonus = [1, 2] select (_difficultX);
if ((dateToNumber date > _dateLimitNum) or {isNull _truckX}) then {
	[_taskId, "SUPP", "FAILED"] call FUNCMAIN(taskSetState);
	[5*_bonus,0,_positionX] remoteExec [QFUNCMAIN(citySupportChange),2];
	[-10*_bonus,theBoss] call FUNCMAIN(addScorePlayer);
} else {
	private _countX = [180, 90] select (_difficultX);

	if (_difficultX && {spawner getVariable _markerX != 2 && {(sidesX getVariable [_markerX,sideUnknown] != teamPlayer)}}) then {
		Info("Rebels in area, spawning additional group.");

		private _typeGroup = [
			_faction get "groupPoliceSquad",
			selectRandom ([_faction, "groupsTierSquads", 0] call SCRT_fnc_unit_flattenTier)
		] select _difficultX;

		private _group2Position = [_positionX, 450, 700, 0, 0] call BIS_fnc_findSafePos;
		private _groupX2 = [_group2Position, Occupants, _typeGroup] call FUNCMAIN(spawnGroup);
		{[_x] call FUNCMAIN(NATOinit)} forEach units _groupX2;
		_groups pushBack _groupX2;

		private _groupX2WP = _groupX2 addWaypoint [(position _truckX), 0];
		_groupX2WP setWaypointType "MOVE";
		_groupX2WP setWaypointCombatMode "YELLOW";
		_groupX2WP setWaypointSpeed "FULL";
	};

	{private _friendX = _x;
		if (captive _friendX) then {
			[_friendX,false] remoteExec ["setCaptive",0,_friendX];
			_friendX setCaptive false;
		};
		{
			if (side _x == Occupants and _x distance _positionX < distanceSPWN) then {
				if (_x distance _positionX < 300) then {_x doMove _positionX} else {_x reveal [_friendX,4]};
			};
			if ((side _x == civilian) and (_x distance _positionX < 300) and (isNull objectParent _x)) then {_x doMove position _truckX};
		} forEach allUnits;
	} forEach ([300,0,_truckX,teamPlayer] call FUNCMAIN(distanceUnits));

	while {_countX > 0 and {dateToNumber date < _dateLimitNum and {!isNull _truckX}}} do {
		while {(_countX > 0) and (_truckX distance _positionX < 40) and ({[_x] call FUNCMAIN(canFight)} count ([80,0,_truckX,teamPlayer] call FUNCMAIN(distanceUnits)) == count ([80,0,_truckX,teamPlayer] call FUNCMAIN(distanceUnits))) and (allUnits findIf {(side _x == Occupants) and (_x distance _truckX < 50)} == -1) and (dateToNumber date < _dateLimitNum) and (isNull attachedTo _truckX)} do {
			
			// --- NEW: Custom Hint Loop ---
			private _timerText = format ["<t size='1.25' align='center'>%1:<br/>%2s</t>", localize "STR_A3U_rebuild_time_remaining", _countX];
			{
				if (isPlayer _x) then {
					[
						[localize "STR_A3A_Missions_SUPP_Supplies_tip_header", _timerText],
						{
							params ["_header", "_text"];
							if (isNil "A3A_customHint_MSGs") then { A3A_customHint_MSGs = []; };
							private _topIndex = (count A3A_customHint_MSGs) - 1;
							
							// If the top hint is already our timer, just change the text silently. Otherwise push it.
							if (_topIndex >= 0 && {(A3A_customHint_MSGs select _topIndex) select 0 == _header}) then {
								(A3A_customHint_MSGs select _topIndex) set [1, parseText _text];
								A3A_customHint_UpdateTime = serverTime;
							} else {
								[_header, _text, true] call FUNCMAIN(customHint);
							};
						}
					] remoteExec ["call", _x];
				};
			} forEach ([80,0,_truckX,teamPlayer] call FUNCMAIN(distanceUnits));
			
			sleep 1;
			_countX = _countX - 1;
		};
		if (_countX > 0) then {
			if (((_truckX distance _positionX > 40) or (not([80,1,_truckX,teamPlayer] call FUNCMAIN(distanceUnits))) or (allUnits findIf {(side _x == Occupants) and (_x distance _truckX < 50)} != -1)) and (alive _truckX)) then {
				
				// Clear the timer and push a standard custom hint warning
				{
					if (isPlayer _x) then {
						[true] remoteExec [QFUNCMAIN(customHintDismiss), _x];
						[localize "STR_A3A_Missions_SUPP_Supplies_tip_header", "Stay close to the crate, and clean all BLUFOR presence in the surroundings or count will restart", false] remoteExec [QFUNCMAIN(customHint), _x];
					};
				} forEach ([100,0,_truckX,teamPlayer] call FUNCMAIN(distanceUnits));

			};
			waitUntil {sleep 1; ((_truckX distance _positionX < 40) and ([80,1,_truckX,teamPlayer] call FUNCMAIN(distanceUnits)) and (allUnits findIf {(side _x == Occupants) and (_x distance _truckX < 50)} == -1)) or (dateToNumber date > _dateLimitNum) or (isNull _truckX)};
		};
		if (_countX < 1) exitWith {};
	};

	// Clean up the timer from the hint box when completed
	{
		if (isPlayer _x) then {
			[true] remoteExec [QFUNCMAIN(customHintDismiss), _x];
		};
	} forEach ([100,0,_truckX,teamPlayer] call FUNCMAIN(distanceUnits));

	if ((dateToNumber date < _dateLimitNum) and !(isNull _truckX)) then {
		[localize "STR_A3A_Missions_SUPP_Supplies_tip_header", format [localize "STR_A3A_Missions_SUPP_Supplies_success", _nameDest], false] remoteExec [QFUNCMAIN(customHint),[teamPlayer,civilian]];
		[_taskId, "SUPP", "SUCCEEDED"] call FUNCMAIN(taskSetState);
		{ 
			[15*_bonus,_x] call FUNCMAIN(addScorePlayer);
    		[300*_bonus,_x] call FUNCMAIN(addMoneyPlayer);
		} forEach (call SCRT_fnc_misc_getRebelPlayers);
		[5*_bonus,theBoss] call FUNCMAIN(addScorePlayer);
    	[100*_bonus,theBoss, true] call FUNCMAIN(addMoneyPlayer);
		[0,5*_bonus,_markerX] remoteExec [QFUNCMAIN(citySupportChange),2];
		Debug("aggroEvent | Rebels won a supply mission");
		[Occupants, -10, 60] remoteExec [QFUNCMAIN(addAggression),2];
	} else {
		[_taskId, "SUPP", "FAILED"] call FUNCMAIN(taskSetState);
		[5*_bonus,0,_positionX] remoteExec [QFUNCMAIN(citySupportChange),2];
		[-10*_bonus,theBoss] call FUNCMAIN(addScorePlayer);
	};
};

// Release the lockout flag before deleting the vehicle
missionNamespace setVariable ["A3A_supplyMissionActive", nil, true];

deleteVehicle _truckX;
private _emptybox = "Land_Pallet_F" createVehicle (getPos _truckX);
[_emptybox, true] remoteExec[QFUNCMAIN(despawnQueueEntity), 2];

[_taskId, "SUPP", 900] spawn FUNCMAIN(taskDelete);
