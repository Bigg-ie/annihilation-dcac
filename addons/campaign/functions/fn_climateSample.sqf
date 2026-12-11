// Classify a land sample using the local ground class and nearby tree models.
params ["_surface", ["_trees", []], ["_clutter", ""]];
private _surfaceId = toLower _surface;
if (_surfaceId select [0, 1] == "#") then {_surfaceId = _surfaceId select [1]};
private _ground = _surfaceId + " " + toLower _clutter;
private _has = {
    params ["_text", "_terms"];
    (_terms findIf {_text find _x >= 0}) >= 0
};
if ([_ground, ["snow", "glacier", "permafrost", "icefield", "cupwinter"]] call _has ||
    {_surfaceId in ["wcgrass1", "wcgrass2", "wcgrassw1", "wcgrassw2", "wcforest1", "wcforest2",
        "wcfield1", "wcfield2", "wcheather", "wcsterk"]}) exitWith {"arctic"};
if ([_ground, ["jungle", "tropical", "rainforest"]] call _has) exitWith {"tropical"};
if ([_ground, ["beach", "shore", "seabed", "asphalt", "concrete"]] call _has) exitWith {""};
if ((_trees findIf {
    private _path = toLower _x;
    [_path, ["\vegetation_f_exp\", "\vegetation_f_vietnam\", "t_banana", "t_cocos", "t_dipterocarp"]] call _has
}) >= 0) exitWith {"tropical"};
if ([_ground, ["drygrass", "grassdry", "dry_grass", "desert", "dune", "scrub", "savanna", "arid"]] call _has) exitWith {"arid"};
// These families are identified by installed surface configs, independent of the world ID.
if (_surfaceId in ["gdtstony", "gdtstonythistle", "gdtthorn", "gdtwildfield", "gdtstratisdirt",
    "gdtstratisrocky", "gdtstratisthistles", "tkhlina", "tkplevel", "tkpole", "tkpolopoust",
    "tkskala", "tkskalnisterk", "tksterknadno", "tkvalouny", "tktrava", "tkforest", "tkmoutain"] ||
    {_surfaceId select [0, 13] == "gbr_es_tierra"} ||
    {[_ground, ["sand"]] call _has}) exitWith {"arid"};
if ((_trees findIf {[(toLower _x), ["t_olea", "t_oleaeuropaea"]] call _has}) >= 0) exitWith {"arid"};
if ([_ground, ["grass", "forest", "meadow", "heath"]] call _has) exitWith {"temperate"};
if ((_trees findIf {
    private _path = toLower _x;
    [_path, ["t_picea", "t_betula", "t_fagus", "t_acer", "t_populus"]] call _has
}) >= 0) exitWith {"temperate"};
""
