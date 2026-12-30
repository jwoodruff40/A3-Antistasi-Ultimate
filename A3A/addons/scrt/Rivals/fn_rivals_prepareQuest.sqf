#include "..\defines.inc"

private _posBase = getMarkerPos respawnTeamPlayer;
private _potentials = [];

private _sites = citiesX select {
    private _markerPos = getMarkerPos _x; 
    sidesX getVariable [_x,sideUnknown] != teamPlayer && {(getMarkerPos _x distance2D getMarkerPos respawnTeamPlayer < distanceMission)}
};

//fallback in case nothing would be found
if (_sites isEqualTo []) then {
    _sites = citiesX;
};

private _missionSite = selectRandom _sites;

Info_1("Using %1 as rivals site",_missionSite);

isRivalsDiscoveryQuestAssigned = true;
publicVariable "isRivalsDiscoveryQuestAssigned";

[[_missionSite],QFUNCMAIN(RIV_ENC_Rivals)] remoteExec [QFUNCMAIN(scheduler),2];
