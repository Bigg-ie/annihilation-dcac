// Preview authoring candidates locally. Call from an Eden playtest with the addon loaded.
params ["_candidates"];
if (!hasInterface) exitWith {};
{deleteMarkerLocal _x} forEach (missionNamespace getVariable ["DCAC_surveyMarkers", []]);
DCAC_surveyMarkers = [];
{
    _x params ["_kind", "_position", "_evidence"];
    private _marker = createMarkerLocal [format ["dcac_survey_%1", _forEachIndex], _position];
    _marker setMarkerTypeLocal "mil_dot";
    _marker setMarkerColorLocal "ColorYellow";
    private _label = ["Factory", _kind] select (_kind != "industrial");
    if (_kind == "airfield") then {_label = "Airfield"};
    if (_kind == "civic_landmark") then {_label = "Civic landmark"};
    if (_kind == "military_installation") then {
        private _details = _x select 5;
        private _size = ["Minor", "Major"] select ((_details select 3) == "major");
        _label = format ["%1 (%2 Military Installation)", _details select 0, _size];
        if ("fuel_depot" in (_x select 3)) then {_label = _label + " + fuel"};
    };
    if (_kind == "town") then {
        _label = _x select 5 select 0;
        if ((_x select 4) == "minor") then {_label = _label + " (minor fuel)"};
    };
    if (_kind == "fuel_depot") then {
        _label = ["Minor fuel depot", "Major fuel depot"] select ((_x param [4,"minor"]) == "major");
    };
    if (_kind == "industrial_park") then {
        _label = "Industrial Park";
        _marker setMarkerColorLocal "ColorOrange";
    };
    _marker setMarkerTextLocal format ["Review: %1 (%2)", _label, count _evidence];
    DCAC_surveyMarkers pushBack _marker;
} forEach _candidates;
