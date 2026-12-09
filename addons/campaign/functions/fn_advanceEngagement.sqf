// Called after due arrivals and before the next War Master review.
params ["_state"];
private _formations = _state get "formations";
private _clock = _state get "clock";
if !("engagement" in _state) then {
    private _sides = ["west_reserve", "east_reserve"];
    if ((_sides findIf {
        private _formation = _formations get _x;
        (_formation get "location") != "town" || {(_formation get "activeOrder") != ""} ||
            {(_formation get "personnel") <= 0}
    }) < 0) then {
        private _center = ((_state get "locations") get "town") get "position";
        private _roster = createHashMap;
        {
            _x params ["_formationId", "_class", "_offset", "_facing"];
            private _formation = _formations get _formationId;
            for "_slot" from 1 to (4 min (_formation get "personnel")) do {
                private _id = format ["%1_%2", _formationId, _slot];
                _roster set [_id, createHashMapFromArray [
                    ["formation", _formationId], ["class", _class], ["alive", true],
                    ["damage", 0], ["direction", _facing], ["offset", _offset],
                    ["lane", (_slot - 2.5) * 8]
                ]];
            };
        } forEach [["west_reserve", "B_Soldier_F", -1, 90], ["east_reserve", "O_Soldier_F", 1, 270]];
        {(_formations get _x) set ["engagement", "gravia_1"]} forEach _sides;
        _state set ["engagement", createHashMapFromArray [
            ["id", "gravia_1"], ["center", +_center], ["started", _clock], ["mode", "virtual"],
            ["generation", 0], ["approaching", true], ["formations", _sides], ["roster", _roster]
        ]];
        diag_log format ["[DCAC ENGAGEMENT] gravia_1 virtual at t=%1", _clock];
    };
};
if !("engagement" in _state) exitWith {};
private _engagement = _state get "engagement";
if !(_engagement get "approaching") exitWith {};
(_engagement get "center") params ["_centerX", "_centerY"];
private _progress = ((_clock - (_engagement get "started")) / 45) min 1;
{
    private _xPos = _centerX + (_y get "offset") * (115 - 50 * _progress);
    private _yPos = _centerY + (_y get "lane");
    _y set ["position", [_xPos, _yPos, getTerrainHeightASL [_xPos, _yPos]]];
} forEach (_engagement get "roster");
if (_progress == 1) then {_engagement set ["approaching", false]};
