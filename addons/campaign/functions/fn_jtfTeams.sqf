// Existing saves use the original temperate roster unless they recorded a climate.
params ["_state"];
private _arid = (_state getOrDefault ["jtfClimate", "temperate"]) == "arid";
private _bradleySuffix = ["", "_Arid"] select _arid;
[
    ["bradley", "Bradley infantry team", "DCAC_JTF_Army", "DCAC_JTF_Army_BradleyTeam" + _bradleySuffix,
        "DCAC_JTF_Army_Bradley" + _bradleySuffix, 7],
    ["aav", "Marine amphibious infantry team", "DCAC_JTF_Marines", "DCAC_JTF_Marines_AAVTeam", "DCAC_JTF_Marines_AAV", 7]
]
