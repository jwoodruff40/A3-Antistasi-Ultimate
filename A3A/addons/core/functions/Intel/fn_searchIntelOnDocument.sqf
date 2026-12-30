#include "..\..\script_component.hpp"

params ["_intel"];

/*  Handles the retrieving of medium intel
*   Params:
*       _intel : OBJECT : The object which is holding the intel
*
*   Returns:
*       Nothing
*/

//Take intel from desk
private _side = _intel getVariable "side";
[(localize "STR_intel_search_intel_header"), (localize "STR_intel_documents_taken_description")] call FUNCMAIN(customHint);
["Medium", _side] remoteExec [QFUNCMAIN(selectIntel), 2];
{
    [5,_x] call FUNCMAIN(addScorePlayer);
    [100,_x] call FUNCMAIN(addMoneyPlayer);
} forEach ([50,0,_intel,teamPlayer] call FUNCMAIN(distanceUnits));
deleteVehicle _intel;
