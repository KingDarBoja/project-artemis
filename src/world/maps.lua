--- @class MapPreset
--- @field name string Human-readable name of the map.
--- @field flatMode boolean Whether the map renders flat without `oz` height offsets.
--- @field grid integer[][] 2D array of 0-based tile IDs.

--- @class Maps Registry of named isometric map presets.
--- @field presets table<string, MapPreset> Named map presets keyed by identifier.
local Maps = {}

--- Named map presets selectable by key.
--- @type table<string, MapPreset>
Maps.presets = {
    flat_plains = {
        name = "Flat Plains",
        flatMode = true,
        -- stylua: ignore start
        grid = {
            { 1, 1, 1, 1, 1, 1, 1, 1, 1, 1 },
            { 1, 1, 1, 1, 1, 1, 1, 1, 1, 1 },
            { 1, 1, 1, 1, 1, 1, 1, 1, 1, 1 },
            { 1, 1, 1, 1, 1, 1, 1, 1, 1, 1 },
            { 1, 1, 1, 1, 1, 1, 1, 1, 1, 1 },
            { 1, 1, 1, 1, 1, 1, 1, 1, 1, 1 },
            { 1, 1, 1, 1, 1, 1, 1, 1, 1, 1 },
            { 1, 1, 1, 1, 1, 1, 1, 1, 1, 1 },
            { 1, 1, 1, 1, 1, 1, 1, 1, 1, 1 },
            { 1, 1, 1, 1, 1, 1, 1, 1, 1, 1 },
        },
        -- stylua: ignore end
    },
    pikuma_heights = {
        name = "Pikuma Heights",
        flatMode = false,
        -- stylua: ignore start
        grid = {
            { 14, 23, 23, 23, 23, 23, 23, 23, 23, 13 },
            { 21, 32, 33, 33, 28, 33, 28, 33, 31, 20 },
            { 21, 34, 0,  0,  25, 33, 30, 1,  34, 20 },
            { 21, 34, 0,  0,  34, 1,  1,  10, 34, 20 },
            { 21, 25, 33, 33, 24, 33, 33, 33, 27, 20 },
            { 21, 34, 4,  7,  34, 18, 17, 10, 34, 20 },
            { 21, 34, 4,  7,  34, 16, 19, 10, 34, 20 },
            { 21, 34, 6,  8,  34, 10, 10, 10, 34, 20 },
            { 21, 29, 33, 33, 26, 33, 33, 33, 30, 20 },
            { 11, 22, 22, 22, 22, 22, 22, 22, 22, 12 },
        },
        -- stylua: ignore end
    },
}

--- Retrieve a named map preset.
--- @param mapKey string Key in `Maps.presets` (e.g. `"flat_plains"` or `"pikuma_heights"`).
--- @return MapPreset # The matching map preset.
function Maps.get(mapKey)
    local preset = Maps.presets[mapKey]
    assert(preset, string.format("Unknown map preset '%s'", tostring(mapKey)))
    return preset
end

return Maps
