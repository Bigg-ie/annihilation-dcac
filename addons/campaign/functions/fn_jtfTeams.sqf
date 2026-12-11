// Existing saves use the original temperate roster unless they recorded a climate.
params ["_state"];
private _arid = (_state getOrDefault ["jtfClimate", "temperate"]) == "arid";
private _bradleySuffix = ["", "_Arid"] select _arid;
// The first climate release only switched the Bradley. Its saved AAV uses the original class.
private _aavSuffix = ["", "_Arid"] select (_arid && {(_state getOrDefault ["jtfRosterVersion", 1]) >= 2});
[
    ["bradley", "Bradley infantry team", "DCAC_JTF_Army", "DCAC_JTF_Army_BradleyTeam" + _bradleySuffix,
        "DCAC_JTF_Army_Bradley" + _bradleySuffix, 7],
    ["aav", "Marine amphibious infantry team", "DCAC_JTF_Marines", "DCAC_JTF_Marines_AAVTeam" + _aavSuffix,
        "DCAC_JTF_Marines_AAV" + _aavSuffix, 7]
]
