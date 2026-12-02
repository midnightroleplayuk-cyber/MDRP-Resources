-- Texture replace presets for vanilla map billboards.
-- Each target is { texture dictionary, texture name } from the game files (find them in OpenIV / CodeWalker).
-- width/height is the native texture aspect so designs line up with the original artwork.
Presets = {
    {
        key = 'dt1_22_main',
        label = 'Downtown DT1_22 - main poster',
        width = 1024,
        height = 1024,
        coords = nil,
        targets = {
            { 'dt1_22_bld2x+hi', 'dt1_22_cmk_tp02' },
            { 'dt1_22_bld1x+hi', 'nxg_dt1_22_cmk_tp02' },
            { 'dt1_22_bld1x', 'nxg_dt1_22_cmk_tp02' },
            { 'dt1_22_bldg2_detail2b+hidr', 'nxg_dt1_22_cmk_tp02' },
            { 'dt1_22_bld2x', 'dt1_22_cmk_tp02' },
        },
    },
    {
        key = 'dt1_22_lod',
        label = 'Downtown DT1_22 - distance LOD',
        width = 512,
        height = 1024,
        coords = nil,
        targets = {
            { 'dt1_22_lod', 'dt1_22_bposter_lod' },
        },
    },
}
