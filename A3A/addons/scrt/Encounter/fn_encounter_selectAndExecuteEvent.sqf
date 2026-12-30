/*  Selects random event and then executes it on scheduler. 
    Execution on: Server

    Scope: Internal

    Params:
        <NUMBER> _excludeId - ability to exclude some event (for example - for rerolling event)

    Returns:
        Nothing
*/
#include "Constants.inc"
#include "..\defines.inc"

params [["_excludeId", -1]];


Info("Event condition has been procced, selecting event...");

// Removed CIV_CONVOY 20/07/26, wasted groups
private _events = [
	[CIV_HELI, CIV_PLANE, POLICE, POLICE_SKIRMISH, POLICE_HOSTAGE, VEH_MOVE, VEH_PATROL, VEH_POSTAMBUSH, VEH_POSTAMBUSHCONVOY, VEH_POSTBATTLE, VEH_REPAIR, VEH_MEDEVAC, VEH_SLINGLOADTRANSPORT, SKIRMISH_FRONTLINE, SPECOPS_AIRDROP],
	([CIV_HELI, CIV_PLANE, POLICE, POLICE_SKIRMISH, POLICE_HOSTAGE, VEH_MOVE, VEH_PATROL, VEH_POSTAMBUSH, VEH_POSTAMBUSHCONVOY, VEH_POSTBATTLE, VEH_REPAIR, VEH_MEDEVAC, VEH_SLINGLOADTRANSPORT, SKIRMISH_FRONTLINE, SPECOPS_AIRDROP] select { _x != _excludeId })
] select (_excludeId isNotEqualTo 0);

private _weight = 1 / (count _events); 
private _eventsWithWeights = flatten (_events apply { [_x, _weight] });
private _eventType = selectRandomWeighted _eventsWithWeights;

switch (_eventType) do {
	case (CIV_HELI): {
		[[], "SCRT_fnc_encounter_civHeli"] call FUNCMAIN(scheduler);
	};
	case (CIV_PLANE): {
		[[], "SCRT_fnc_encounter_civPlane"] call FUNCMAIN(scheduler);
	};
	// case (CIV_CONVOY): {
	// 	[[], "SCRT_fnc_encounter_fleeingCivConvoy"] call FUNCMAIN(scheduler);
	// };
	case (POLICE): {
		[[], "SCRT_fnc_encounter_police"] call FUNCMAIN(scheduler);
	};
	case (POLICE_SKIRMISH): {
		[[], "SCRT_fnc_encounter_policeSkirmish"] call FUNCMAIN(scheduler);
	};
	case (POLICE_HOSTAGE): {
		[[], "SCRT_fnc_encounter_policeHostages"] call FUNCMAIN(scheduler);
	};
	case (VEH_MOVE): {
		[[], "SCRT_fnc_encounter_vehicleMove"] call FUNCMAIN(scheduler);
	};
	case (VEH_PATROL): {
		[[], "SCRT_fnc_encounter_vehiclePatrol"] call FUNCMAIN(scheduler);
	};
	case (VEH_POSTAMBUSH): {
		[[], "SCRT_fnc_encounter_postAmbush"] call FUNCMAIN(scheduler);
	};
	case (VEH_POSTAMBUSHCONVOY): {
		[[], "SCRT_fnc_encounter_postAmbushConvoy"] call FUNCMAIN(scheduler);
	};
	case (VEH_POSTBATTLE): {
		[[], "SCRT_fnc_encounter_postBattle"] call FUNCMAIN(scheduler);
	};
	case (VEH_REPAIR): {
		[[], "SCRT_fnc_encounter_repair"] call FUNCMAIN(scheduler);
	};
	case (VEH_MEDEVAC): {
		[[], "SCRT_fnc_encounter_MedEvac"] call FUNCMAIN(scheduler);
	};
	case (VEH_SLINGLOADTRANSPORT): {
		[[], "SCRT_fnc_encounter_HeliSlingloadCargo"] call FUNCMAIN(scheduler);
	};
	case (SKIRMISH_FRONTLINE): {
		[[], "SCRT_fnc_encounter_frontlineSkirmish"] call FUNCMAIN(scheduler);
	};
	case (SPECOPS_AIRDROP): {
		[[], "SCRT_fnc_encounter_SpecOpsAirdrop"] call FUNCMAIN(scheduler);
	};
};
