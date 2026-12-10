params ["_name", "_area", "_evidence"];
_area params ["_center", "_radiusA", "_radiusB"];
private _squareMeters = pi * _radiusA * _radiusB;
private _tier = ["minor", "major"] select (_squareMeters >= 100000);
["military_installation", _center, _evidence, [], "", [_name, _area, _squareMeters, _tier, []]]
