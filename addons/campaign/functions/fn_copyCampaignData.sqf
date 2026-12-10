// SQF arrays and hash maps are references. A checkpoint must own its nested data.
switch (typeName _this) do {
    case "ARRAY": {_this apply {_x call DCAC_fnc_copyCampaignData}};
    case "HASHMAP": {
        private _copy = createHashMap;
        {_copy set [_x, _y call DCAC_fnc_copyCampaignData]} forEach _this;
        _copy
    };
    default {_this};
}
