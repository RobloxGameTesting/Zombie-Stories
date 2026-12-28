local function cue(p: number, p2: string): string -- 5 equivalent calls inferred from this helper
	if p == 0 then
		return "rbxasset://sounds/" .. p2
	end
	return "rbxassetid://" .. p
end
local mp3 = cue(0, "impact_explosion_03.mp3") -- inferred equivalent call
return table.freeze({
	Countdown = cue(0, "volume_slider.ogg"), -- inferred equivalent call
	CountdownFinal = cue(0, "volume_slider.ogg"), -- inferred equivalent call
	AmplifierWarCry = cue(0, "ouch.ogg"), -- inferred equivalent call
	AmplifierCrackle = cue(0, "action_falling.ogg"), -- inferred equivalent call
	AmplifierBlast = mp3,
	PowerBoxBlast = mp3,
})