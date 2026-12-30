#include "\x\a3a\addons\gui\dialogues\ids.inc"
#include "..\script_component.hpp"

params ["_mode"];

switch (_mode) do {
	case ("onLoad"): {
		closeDialog 0;
		createDialog "A3A_SetupDialog_InGame";

		private _display = findDisplay A3A_IDD_SETUPDIALOG;
		private _params = ([missionNamespace, "A3A_saveData", createHashMap] call BIS_fnc_getServerVariable) getOrDefault["params", createHashMap];
		_display setVariable ["savedParams", _params];

		["switchTab", ["params"]] call FUNCMAIN(setupDialog);
		private _paramsTable = _display displayCtrl A3A_IDC_SETUP_PARAMSTABLE;
		waitUntil {sleep 0.1; !isNil {_paramsTable getVariable "allTextCtrls"}};
		["fillParams"] call FUNCMAIN(setupParamsTab);
	};
	case ("ResetParams"): {
		["fillParams"] call FUNCMAIN(setupParamsTab);
	};
	case ("SaveParams"): {
		private _savedParams = ["getParams"] call FUNCMAIN(setupParamsTab);
		[_savedParams] remoteExec[QFUNCMAIN(setGameParameters), 2];

		closeDialog 0;
	};
};
