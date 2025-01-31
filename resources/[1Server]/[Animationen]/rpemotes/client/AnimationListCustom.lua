-- Emotes you add in the file will automatically be added to AnimationList.lua
-- If you have multiple custom list files they MUST be added between AnimationList.lua and Emote.lua in fxmanifest.lua!
-- Don't change 'CustomDP' it is local to this file!

--- RPEmotes by TayMcKenzieNZ, Mathu_lmn and MadsL, maintained by TayMcKenzieNZ ---
--- Download OFFICIAL version and updates ONLY at https://www.buymeacoffee.com/taymckenzienz/e/235726 ---

local CustomDP = {}

CustomDP.Expressions = {}
CustomDP.Walks = {}
CustomDP.Shared = {}
CustomDP.Dances = {}
CustomDP.AnimalEmotes = {}
CustomDP.Exits = {}
CustomDP.Emotes = {
    ["holdvest"] = {"tigerle@custom@jobs@vest", "tigerle_custom_holdvest", "Custom | Holdvest", AnimationOptions =
    {
        EmoteLoop = true,
        EmoteMoving = true,
    }},

    ["kneelaimpistol"] = {"tigerle@custom@cop@kneel@aimpistol1", "tigerle_coppose_kneel_aimpistol1", "Custom |  kneelAimpistol1 ", AnimationOptions =
    {
        EmoteLoop = true,
        EmoteMoving = false,
    }},
    ["kneelholdrifle"] = {"tigerle@custom@cop@kneel@holdrifle1", "tigerle_coppose_kneel_holdrifle1", "Custom |  kneelholdrifle1", AnimationOptions =
    {
        EmoteLoop = true,
        EmoteMoving = false,
    }},
    ["kneelholdpistol"] = {"tigerle@custom@cop@kneel@holdpistol1", "tigerle_coppose_kneel_holdpistol1", "Custom |  kneelholdpistol", AnimationOptions =
    {
        EmoteLoop = true,
        EmoteMoving = false,
    }},
    ["kneelholster"] = {"tigerle@custom@cop@kneel@holster1", "tigerle_coppose_kneel_holster1", "Custom |  kneelholster", AnimationOptions =
    {
        EmoteLoop = true,
        EmoteMoving = false,
    }},
    ["holdvest2"] = {"tigerle@custom@jobs@vest2", "tigerle_custom_holdvest2", "Custom |  holdvest2", AnimationOptions =
    {
        EmoteLoop = true,
        EmoteMoving = false,
    }},
    ["fmodel1"] = {"anim@female_model_29", "f_model_29_clip", "Custom |  fmodel1", AnimationOptions =
    {
	EmoteLoop = true,
	EmoteMoving = false,
    }},
    ["fmodel2"] = {"anim@female_model_30", "f_model_30_clip", "Custom |  fmodel2", AnimationOptions =
    {
	EmoteLoop = true,
	EmoteMoving = false,
    }},
    ["fpselfie1"] = {"anim@female_selfie_1st_03", "f_selfie_1st_03_clip", "Custom |  fselfie1", AnimationOptions =
    {
	EmoteLoop = true,
	EmoteMoving = false,
    }},
    ["fselfie2"] = {"anim@female_selfie_10", "f_selfie_10_clip", "Custom |  fselfie2", AnimationOptions =
    {
	EmoteLoop = true,
	EmoteMoving = false,
    }},
    ["fselfie3"] = {"anim@female_selfie_11", "f_selfie_11_clip", "Custom |  fselfie3", AnimationOptions =
    {
	EmoteLoop = true,
	EmoteMoving = false,
    }},
    ["fselfie4"] = {"anim@female_selfie_12", "f_selfie_12_clip", "Custom |  fselfie4", AnimationOptions =
    {
	EmoteLoop = true,
	EmoteMoving = false,
    }},
    ["leancarf"] = {"drx@leancarfemale", "leancarfemale", "Custom |  leancarf4", AnimationOptions =
    {
	EmoteLoop = true,
	EmoteMoving = false,
    }},
    ["standcarf"] = {"drx@standcarfemale1", "standcarfemale1", "Custom | standcarf", AnimationOptions =
    {
        EmoteLoop = true,
        EmoteMoving = false,
    }},
    ["standcarf2"] = {"drx@standcarfemale", "standcarfemale", "Custom | standcarf2", AnimationOptions =
    {
        EmoteLoop = true,
        EmoteMoving = false,
    }},
    ["sitcarf"] = {"drx@sitcarfemale", "sitcarfemale", "Custom | sitcarf", AnimationOptions =
    {
        EmoteLoop = true,
        EmoteMoving = false,
    }},
    ["female1"] = {"mrwitt@anna_female_01", "mrwitt", "Custom | female1", AnimationOptions =
    {
        EmoteLoop = true,
        EmoteMoving = false,
    }},
    ["female2"] = {"mrwitt@anna_female_02", "mrwitt", "Custom | female2", AnimationOptions =
    {
        EmoteLoop = true,
        EmoteMoving = false,
    }},
    ["female3"] = {"mrwitt@anna_female_03", "mrwitt", "Custom | female3", AnimationOptions =
    {
        EmoteLoop = true,
        EmoteMoving = false,
    }},
    ["female4"] = {"mrwitt@anna_female_04", "mrwitt", "Custom | female4", AnimationOptions =
    {
        EmoteLoop = true,
        EmoteMoving = false,
    }},
    ["female5"] = {"mrwitt@anna_female_05", "mrwitt", "Custom | female5", AnimationOptions =
    {
        EmoteLoop = true,
        EmoteMoving = false,
    }},
    ["femalebeach1"] = {"mrwitt@beach_female01", "mrwitt", "Custom | femalebeach1", AnimationOptions =
    {
        EmoteLoop = true,
        EmoteMoving = false,
    }},
    ["femalebeach2"] = {"mrwitt@beach_female02", "mrwitt", "Custom | femalebeach2", AnimationOptions =
    {
        EmoteLoop = true,
        EmoteMoving = false,
    }},
    ["composuref1"] = {"mrwitt@casual_composure_female01", "mrwitt", "Custom | composuref1", AnimationOptions =
    {
        EmoteLoop = true,
        EmoteMoving = false,
    }},
    ["composuref2"] = {"mrwitt@casual_composure_female02", "mrwitt", "Custom | composuref2", AnimationOptions =
    {
        EmoteLoop = true,
        EmoteMoving = false,
    }},
    ["vibesidewalk1"] = {"mrwitt@city_vibe_on_sidewalk", "mrwitt", "Custom | vibesidewalk1", AnimationOptions =
    {
        EmoteLoop = true,
        EmoteMoving = false,
    }},
    ["female6"] = {"mrwitt@femalepose_09", "mrwitt", "Custom | female6", AnimationOptions =
    {
        EmoteLoop = true,
        EmoteMoving = false,
    }},
    ["onstepf"] = {"mrwitt@hidden_emotions_on_step", "mrwitt", "Custom | onstepF", AnimationOptions =
    {
        EmoteLoop = true,
        EmoteMoving = false,
    }},
    ["leanoncarF"] = {"mrwitt@hood_seduction", "mrwitt", "Custom | leanoncarF", AnimationOptions =
    {
        EmoteLoop = true,
        EmoteMoving = false,
    }},
    ["stretchM1"] = {"mrwitt@outstretched_pose_male", "mrwitt", "Custom | stretchM1", AnimationOptions =
    {
        EmoteLoop = true,
        EmoteMoving = false,
    }},
    ["phone_time_on_floor"] = {"mrwitt@phone_time_on_floor", "mrwitt", "Custom | phone_time_on_floor", AnimationOptions =
    {
        EmoteLoop = true,
        EmoteMoving = false,
    }},
    ["rainy_mood_on_board"] = {"mrwitt@rainy_mood_on_board", "mrwitt", "Custom | rainy_mood_on_board", AnimationOptions =
    {
        EmoteLoop = true,
        EmoteMoving = false,
    }},
    ["relaxing_at_poolside"] = {"mrwitt@relaxing_at_poolside", "mrwitt", "Custom | relaxing_at_poolside", AnimationOptions =
    {
        EmoteLoop = true,
        EmoteMoving = false,
    }},
    ["rising_from_pool"] = {"mrwitt@rising_from_pool", "mrwitt", "Custom | rising_from_pool", AnimationOptions =
    {
        EmoteLoop = true,
        EmoteMoving = false,
    }},
    ["femalepose7"] = {"mrwitt@sarvangasana_f", "mrwitt", "Custom | femalepose7", AnimationOptions =
    {
        EmoteLoop = true,
        EmoteMoving = false,
    }},
    ["schoolgirl1"] = {"mrwitt@school_uniform_expression", "mrwitt", "Custom | schoolgirl1", AnimationOptions =
    {
        EmoteLoop = true,
        EmoteMoving = false,
    }},
    ["selfieposechairf"] = {"mrwitt@selfie_scene_with_chair_f", "mrwitt", "Custom | selfieposechairf", AnimationOptions =
    {
        EmoteLoop = true,
        EmoteMoving = false,
    }},
    ["selfieposefenceM1"] = {"mrwitt@social_time_at_fence_m", "mrwitt", "Custom | selfieposefenceM1", AnimationOptions =
    {
        EmoteLoop = true,
        EmoteMoving = false,
    }},
    ["selfieposefenceM2"] = {"mrwitt@social_time_at_fence_m01", "mrwitt", "Custom | selfieposefenceM2", AnimationOptions =
    {
        EmoteLoop = true,
        EmoteMoving = false,
    }},
}
CustomDP.PropEmotes = {}

-----------------------------------------------------------------------------------------
--| I don't think you should change the code below unless you know what you are doing |--
-----------------------------------------------------------------------------------------

-- Add the custom emotes to RPEmotes main array
for arrayName, array in pairs(CustomDP) do
    if RP[arrayName] then
        for emoteName, emoteData in pairs(array) do
            RP[arrayName][emoteName] = emoteData
        end
    end
    -- Free memory
    CustomDP[arrayName] = nil
end
-- Free memory
CustomDP = nil