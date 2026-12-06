local obs = require("obslua")
local bit = require("bit")
local ffi = require("ffi")

ffi.cdef[[
    unsigned long long init(void);
    void projector_patch_enable(void);
    void projector_patch_disable(void);
    void enable_only_fs_projector(void);
    void disable_only_fs_projector(void);
    void uninit(void);
    unsigned int get_reg_setup_status(void);
    void lua_msgerr(const char*);
]]

local patch = ffi.load(script_path() .. "obs_stretched_projector")

local compatible = true

local setting_enabled = false

local setting_ofsp_enabled = false

local notified
--local full_compatible = false


function script_update(settings) if not compatible then return end

    local enabled = obs.obs_data_get_bool(settings, "ospEnabled")

    --full_compatible = patch.get_reg_setup_status() == 0

    local enabled_ofsp = --[[full_compatible and ]]obs.obs_data_get_bool(settings, "ospOnlyFsProjector")

    if enabled ~= setting_enabled then
        setting_enabled = enabled

        if enabled then
            patch.projector_patch_enable()
        else
            patch.projector_patch_disable()
        end
    end

    if not notified and enabled_ofsp and patch.get_reg_setup_status() == 1 then
        notified = true
        patch.lua_msgerr([["Apply only on Fullscreen Projector" will not working due to incompatible OBS version.]])
    end

    if enabled_ofsp ~= setting_ofsp_enabled then
        setting_ofsp_enabled = enabled_ofsp

        if enabled_ofsp then
            patch.enable_only_fs_projector()
        else
            patch.disable_only_fs_projector()
        end
    end

end


function script_unload() if not compatible then return end
    if setting_enabled then
        patch.projector_patch_disable()
        setting_enabled = false
    end
    patch.uninit()
end


function script_load()
    local pBase = patch.init()
    if pBase == 0 then
        compatible = false
    else
        print(string.format("Located pBase = 0x%x", pBase))
    end

end


function script_description()
    return [[
<h2>Projector Stretch</h2>

<p>
Stretch OBS Projectors to fill the entire output area,
regardless of the canvas aspect ratio.
</p>

<hr>

<p>
<b>Copyright © youmu.site</b>
</p>

<p>
License: MPL-2.0
</p>

<p>
View source code on 
<a href="https://github.com/Wst-04d12/obs-stretched-projector">
GitHub
</a>.
</p>

<hr>]]
end


function script_properties()

    local props = obs.obs_properties_create()

    obs.obs_properties_add_bool(
        props,
        "ospEnabled",
        "Enable Projector Stretching"
    )


    --if full_compatible then

        obs.obs_properties_add_bool(
            props,
            "ospOnlyFsProjector",
            "Apply only on Fullscreen Projector"
        )

    --end

    return props

end
