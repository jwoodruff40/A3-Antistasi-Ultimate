#include "..\..\script_component.hpp"

params ["_markerX"];

private _positionX = getMarkerPos _markerX;
private _size = [_markerX] call FUNCMAIN(sizeMarker);
private _buildings = _positionX nearObjects ["house",_size];

{
    private _hitpoints = getAllHitPointsDamage _x;
    if (_hitpoints isEqualTo []) then { continue };
    if (random 100 < 30) then { continue };
    private _building = _x;
    {
        _building setHit [_x, 1];
    } forEach (_hitpoints # 1 select { _x find "dam" == 0 });
} forEach _buildings;

[_markerX,false] spawn FUNCMAIN(blackout);
