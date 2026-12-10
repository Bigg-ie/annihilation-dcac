// The observer identified this barracks compound north of the airport.
params ["_models", "_terrain"];
if (toLower _terrain != "altis") exitWith {[]};
private _area = [[15278,17428],115,125,0,false];
private _evidence = [];
{
    private _model = _x;
    {
        if (_x inArea _area) then {_evidence pushBack [_model, _x]};
    } forEach (_models getOrDefault [_model, []]);
} forEach [
    "a3\structures_f\mil\barracks\i_barracks_v2_f.p3d",
    "a3\structures_f\mil\offices\miloffices_v1_f.p3d",
    "a3\structures_f\mil\cargo\cargo_hq_v1_f.p3d"
];
if (count _evidence < 3) exitWith {[]};
_evidence sort true;
[["Altis Airport Barracks", _area, _evidence] call DCAC_Survey_fnc_installationSite]
