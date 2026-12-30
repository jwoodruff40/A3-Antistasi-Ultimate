#include "..\..\script_component.hpp"

params ["_playerX", "_rank"];

_playerX = _playerX getVariable ["owner",_playerX];
_playerX setRank _rank;

[] spawn FUNCMAIN(statistics);
