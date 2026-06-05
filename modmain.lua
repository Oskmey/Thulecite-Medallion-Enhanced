modimport("scripts/aporkalypse_quotes.lua")
modimport("scripts/states.lua")

Assets = 
{
    Asset("IMAGE", "images/porkland/Thulecite_Medallion_Porkland_1.tex"),
    Asset("ATLAS", "images/porkland/Thulecite_Medallion_Porkland_1.xml"),
    Asset("IMAGE", "images/porkland/Thulecite_Medallion_Porkland_2.tex"),
    Asset("ATLAS", "images/porkland/Thulecite_Medallion_Porkland_2.xml"),
    Asset("IMAGE", "images/porkland/Thulecite_Medallion_Porkland_3.tex"),
    Asset("ATLAS", "images/porkland/Thulecite_Medallion_Porkland_3.xml"),
}

local function GetWorldType()
    if GLOBAL.SaveGameIndex ~= nil then
        return GLOBAL.SaveGameIndex:GetCurrentMode()
    end
    return nil
end    

local function GetStatusPorklandOverride(inst)
    local aporkalypse_component = GLOBAL.GetAporkalypse()
    local clock = GLOBAL.GetClock()	
    local days_left = (math.ceil((aporkalypse_component:GetBeginDate() - clock:GetTotalTime()) / GLOBAL.TUNING.TOTAL_DAY_TIME))
    if aporkalypse_component then
        if aporkalypse_component:GetFiestaActive() then
            return "APORKALYPSE_FIESTA"
        elseif aporkalypse_component:IsActive() then
            return "APORKALYPSE_ACTIVE"
        elseif aporkalypse_component:IsNear() then
            if days_left <= 1 then
                return "APORKALYPSE_LOOMING"
            else return "APORKALYPSE_NEAR" end
        elseif days_left < 20 then
            return "APORKALYPSE_DISTANT"
        else return "APORKALYPSE_FAR" end
    end
end


local function ApplyModState(inst, states, get_status)
    local state_name = get_status(inst)
    local state = states[state_name]
    if state then
        inst.AnimState:PlayAnimation(state.ANIMATION)
        inst.components.inventoryitem.atlasname = state.ATLAS
        inst.components.inventoryitem:ChangeImageName(state.IMAGE_NAME)
    end
end


local WORLD_OVERRIDES = 
{
    porkland = 
    {
        STATES = PORKLAND_STATES,
        GETSTATUSFN = GetStatusPorklandOverride,
    },

    shipwrecked = 
    {
        STATES = SHIPWRECKED_STATES,
        GETSTATUSFN = GetStatusShipwreckedOverride,
    }

}

AddPrefabPostInit("nightmare_timepiece", function(inst)
    local current_mode = GetWorldType()
    local override = WORLD_OVERRIDES[current_mode]
    if override == nil then 
        return 
    end
    inst.components.inspectable.getstatus = override.GETSTATUSFN
    ApplyModState(inst, override.STATES, override.GETSTATUSFN)
    inst:DoPeriodicTask(15, function() ApplyModState(inst, override.STATES, override.GETSTATUSFN) end)
end)
