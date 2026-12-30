#include "..\script_component.hpp"

isRallyPointPlaced = false;
publicVariable "isRallyPointPlaced";

deleteVehicle rallyProps;
rallyProps = nil;
publicVariable "rallyProps";

deleteVehicle rallyPointRoot;
rallyPointRoot = nil;
publicVariable "rallyPointRoot";

deleteMarker rallyPointMarker;
deleteMarker "RallyPointMarker";
publicVariable "rallyPointMarker";

[petros, "support", localize "STR_comms_mp_RP_ran_out"] remoteExec [QFUNCMAIN(commsMP), 0];
