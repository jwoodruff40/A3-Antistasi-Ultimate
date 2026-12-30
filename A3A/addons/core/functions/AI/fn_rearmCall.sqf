#include "..\..\script_component.hpp"

{
	if (isNull objectParent _x) then {[_x] spawn FUNCMAIN(autoRearm)} else {[_x,vehicle _x] spawn FUNCMAIN(autoLoot)};
	sleep (3 + random 5);
} forEach _this;
