// Preview authoring candidates locally. Call from an Eden playtest with the addon loaded.
params ["_candidates", ["_parks", []]];
if (!hasInterface) exitWith {};
{deleteMarkerLocal _x} forEach (missionNamespace getVariable ["DCAC_surveyMarkers", []]);
DCAC_surveyMarkers = [];
{
    _x params ["_kind", "_position", "_evidence"];
    private _marker = createMarkerLocal [format ["dcac_survey_%1", _forEachIndex], _position];
    _marker setMarkerTypeLocal "mil_dot";
    _marker setMarkerColorLocal "ColorYellow";
    private _label = ["Factory", _kind] select (_kind != "industrial");
    if (_kind == "fuel_depot") then {
        _label = ["Minor fuel depot", "Major fuel depot"] select ((_x param [4,"minor"]) == "major");
    };
    _marker setMarkerTextLocal format ["Review: %1 (%2)", _label, count _evidence];
    DCAC_surveyMarkers pushBack _marker;
} forEach _candidates;
{
    _x params ["_center", "_halfSize", "_members"];
    private _id = format ["dcac_survey_park_%1", _forEachIndex];
    private _area = createMarkerLocal [_id, _center];
    _area setMarkerShapeLocal "RECTANGLE";
    _area setMarkerSizeLocal _halfSize;
    _area setMarkerColorLocal "ColorOrange";
    _area setMarkerBrushLocal "Border";
    private _caption = createMarkerLocal [_id + "_name", _center];
    _caption setMarkerTypeLocal "mil_dot";
    _caption setMarkerColorLocal "ColorOrange";
    _caption setMarkerTextLocal format ["Review: Industrial Park (%1 sites)", count _members];
    DCAC_surveyMarkers append [_area, _caption];
} forEach _parks;
