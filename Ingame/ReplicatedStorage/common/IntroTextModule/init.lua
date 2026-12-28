local IntroTextModule = {}

local IntroText = script:WaitForChild("IntroText")
local Frame = IntroText:WaitForChild("Frame")
local TemplateLabel = Frame:WaitForChild("TemplateLabel")
local random = Random.new(os.time())
local Text = script.Text
local RenderStepped = game:GetService("RunService").RenderStepped
local TweenService = game:GetService("TweenService")

IntroText.Parent = game.Players.LocalPlayer:WaitForChild("PlayerGui")

local _ = {
	{ 0, 591 },
	{ 880, 1327 },
	{ 8352, 8527 },
	{ 8704, 8959 },
}

local list = {
	"!\"#$%&'()*+,-./0123456789:;<=>?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[\\]^_`abcdefghijklmnopqrstuvwxyz{|}~",
	"\194\128\194\129\194\130\194\131\194\132\194\133\194\134\194\135\194\136\194\137\194\138\194\139\194\140\194\141\194\142\194\143\194\144\194\145\194\146\194\147\194\148\194\149\194\150\194\151\194\152\194\153\194\154\194\155\194\156\194\157\194\158\194\159 ¡¢£¤¥¦§¨©ª«¬­®¯°±²³´µ¶·¸¹º»¼½¾¿ÀÁÂÃÄÅÆÇÈÉÊËÌÍÎÏÐÑÒÓÔÕÖ×ØÙÚÛÜÝÞßàáâãäåæçèéêëìíîïðñòóôõö÷øùúûüýþÿĀāĂăĄąĆćĈĉĊċČčĎďĐđĒēĔĕĖėĘęĚěĜĝĞğĠġĢģĤĥĦħĨĩĪīĬĭĮįİıĲĳĴĵĶķĸĹĺĻļĽľĿŀŁłŃńŅņŇňŉŊŋŌōŎŏŐőŒœŔŕŖŗŘřŚśŜŝŞşŠšŢţŤťŦŧŨũŪūŬŭŮůŰűŲųŴŵŶŷŸŹźŻżŽžſƀƁƂƃƄƅƆƇƈƉƊƋƌƍƎƏƐƑƒƓƔƕƖƗƘƙƚƛƜƝƞƟƠơƢƣƤƥƦƧƨƩƪƫƬƭƮƯưƱƲƳƴƵƶƷƸƹƺƻƼƽƾƿǀǁǂǃǄǅǆǇǈǉǊǋǌǍǎǏǐǑǒǓǔǕǖǗǘǙǚǛǜǝǞǟǠǡǢǣǤǥǦǧǨǩǪǫǬǭǮǯǰǱǲǳǴǵǶǷǸǹǺǻǼǽǾǿȀȁȂȃȄȅȆȇȈȉȊȋȌȍȎȏȐȑȒȓȔȕȖȗȘșȚțȜȝȞȟȠȡȢȣȤȥȦȧȨȩȪȫȬȭȮȯȰȱȲȳȴȵȶȷȸȹȺȻȼȽȾȿɀɁɂɃɄɅɆɇɈɉɊɋɌɍɎɏͰͱͲͳʹ͵Ͷͷ͸͹ͺͻͼͽ;Ϳ΀΁΂΃΄΅Ά·ΈΉΊ΋Ό΍ΎΏΐΑΒΓΔΕΖΗΘΙΚΛΜΝΞΟΠΡ΢ΣΤΥΦΧΨΩΪΫάέήίΰαβγδεζηθικλμνξοπρςστυφχψωϊϋόύώϏϐϑϒϓϔϕϖϗϘϙϚϛϜϝϞϟϠϡϢϣϤϥϦϧϨϩϪϫϬϭϮϯϰϱϲϳϴϵ϶ϷϸϹϺϻϼϽϾϿЀЁЂЃЄЅІЇЈЉЊЋЌЍЎЏАБВГДЕЖЗИЙКЛМНОПРСТУФХЦЧШЩЪЫЬЭЮЯабвгдежзийклмнопрстуфхцчшщъыьэюяѐёђѓєѕіїјљњћќѝўџѠѡѢѣѤѥѦѧѨѩѪѫѬѭѮѯѰѱѲѳѴѵѶѷѸѹѺѻѼѽѾѿҀҁ҂҃҄҅҆҇҈҉ҊҋҌҍҎҏҐґҒғҔҕҖҗҘҙҚқҜҝҞҟҠҡҢңҤҥҦҧҨҩҪҫҬҭҮүҰұҲҳҴҵҶҷҸҹҺһҼҽҾҿӀӁӂӃӄӅӆӇӈӉӊӋӌӍӎӏӐӑӒӓӔӕӖӗӘәӚӛӜӝӞӟӠӡӢӣӤӥӦӧӨөӪӫӬӭӮӯӰӱӲӳӴӵӶӷӸӹӺӻӼӽӾӿԀԁԂԃԄԅԆԇԈԉԊԋԌԍԎԏԐԑԒԓԔԕԖԗԘԙԚԛԜԝԞԟԠԡԢԣԤԥԦԧԨԩԪԫԬԭԮԯ",
	"₠₡₢₣₤₥₦₧₨₩₪₫€₭₮₯₰₱₲₳₴₵₶₷₸₹₺₻₼₽₾₿℀℁ℂ℃℄℅℆ℇ℈℉ℊℋℌℍℎℏℐℑℒℓ℔ℕ№℗℘ℙℚℛℜℝ℞℟℠℡™℣ℤ℥Ω℧ℨ℩KÅℬℭ℮ℯℰℱℲℳℴℵℶℷℸ℺℻ℼℽℾℿ⅀⅁⅂⅃⅄ⅅⅆⅇⅈⅉ⅊⅋⅌⅍ⅎ⅏∀∁∂∃∄∅∆∇∈∉∊∋∌∍∎∏∐∑−∓∔∕∖∗∘∙√∛∜∝∞∟∠∡∢∣∤∥∦∧∨∩∪∫∬∭∮∯∰∱∲∳∴∵∶∷∸∹∺∻∼∽∾∿≀≁≂≃≄≅≆≇≈≉≊≋≌≍≎≏≐≑≒≓≔≕≖≗≘≙≚≛≜≝≞≟≠≡≢≣≤≥≦≧≨≩≪≫≬≭≮≯≰≱≲≳≴≵≶≷≸≹≺≻≼≽≾≿⊀⊁⊂⊃⊄⊅⊆⊇⊈⊉⊊⊋⊌⊍⊎⊏⊐⊑⊒⊓⊔⊕⊖⊗⊘⊙⊚⊛⊜⊝⊞⊟⊠⊡⊢⊣⊤⊥⊦⊧⊨⊩⊪⊫⊬⊭⊮⊯⊰⊱⊲⊳⊴⊵⊶⊷⊸⊹⊺⊻⊼⊽⊾⊿⋀⋁⋂⋃⋄⋅⋆⋇⋈⋉⋊⋋⋌⋍⋎⋏⋐⋑⋒⋓⋔⋕⋖⋗⋘⋙⋚⋛⋜⋝⋞⋟⋠⋡⋢⋣⋤⋥⋦⋧⋨⋩⋪⋫⋬⋭⋮⋯⋰⋱⋲⋳⋴⋵⋶⋷⋸⋹⋺⋻⋼⋽⋾⋿",
}

local function charAt(text, i): string -- 2 equivalent calls inferred from this helper
	return string.sub(text, i, i)
end

local function getSizeChar(integer, integer2): string -- 1 equivalent call inferred from this helper
	return string.sub(list[integer], integer2, integer2 + integer - 1)
end

local frames = {}

for i = 0, 9 do
	local frame = Instance.new("Frame")
	frame.Size = UDim2.new(1, 0, 0.05, 0)
	frame.BorderSizePixel = 0
	frame.BackgroundTransparency = 1
	frame.BackgroundColor3 = Color3.new()
	frame.ZIndex = 2
	frame.Parent = Frame.Back
	frames[i] = frame
end

local startTime = tick()
local step = 1 / #frames
game:GetService("RunService").Heartbeat:connect(function()
	for i, frame in pairs(frames) do
		frame.Position = UDim2.new(0, 0, ((tick() - startTime) * 0.05 + step * i) % 1.1 - 0.05, 0)
	end
end)

function IntroTextModule.Create(_, textSize, texts, textColor, p, value: number?, p2)
	local templateLabelClones = {}
	local bindableEvent = Instance.new("BindableEvent")
	textColor = textColor or Color3.fromRGB(105, 203, 255)
	textSize = math.min(textSize, 100)
	p = p or false

	if p then
		Frame.Position = UDim2.new(0.5, 0, 0.5, 0)
		Frame.AnchorPoint = Vector2.new(0.5, 0.5)
		Frame.Back.Size = UDim2.new(10, 0, 1.2, 0)
	else
		Frame.Position = UDim2.new(0, 50, 1, -50)
		Frame.AnchorPoint = Vector2.new(0, 1)
		Frame.Back.Size = UDim2.new(1, 20, 1, 0)
	end

	TemplateLabel.TextColor3 = textColor
	TemplateLabel.TextSize = textSize

	local foundText
	for name, text in ipairs(texts) do
		local templateLabelClone = TemplateLabel:Clone()
		templateLabelClone.Name = name
		templateLabelClone.Size = UDim2.new(1, 0, 1 / #texts, 0)
		templateLabelClone.Position = UDim2.new(0, 0, 0, (name - 1) * textSize)
		templateLabelClone.Parent = Frame
		table.insert(templateLabelClones, templateLabelClone)

		if not foundText or #foundText < #text then
			foundText = text
		end
	end

	Frame.Size = UDim2.new(
		0,
		game:GetService("TextService"):GetTextSize(foundText, textSize, Enum.Font.Code, Vector2.new(10000, 0)).X,
		0,
		#texts * textSize
	)
	local tween = TweenService:Create(Frame.Back, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Transparency = 0.3,
	})
	tween:Play()

	for _, instance in pairs(frames) do
		local tween2 = TweenService:Create(
			instance,
			TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ Transparency = 0.85 }
		)
		tween2:Play()
	end

	local list2 = {}

	local thread = coroutine.create(function()
		for i, text in ipairs(texts) do
			local templateLabelClone = templateLabelClones[i]
			local len = #text
			for j = 0, len do
				if j ~= 0 and charAt(text, j) ~= " " then -- inferred equivalent call
					table.insert(list2, { i, j })
				end

				local integer = random:NextInteger(1, 3)
				templateLabelClone.Text = string.sub(text, 0, j)
					.. (j < len and getSizeChar(integer, random:NextInteger(1, #list[integer] / integer)) or "") -- inferred equivalent call

				local textClone = Text:Clone()
				textClone.Parent = script
				textClone:Play()
				game.Debris:AddItem(textClone, 0.5)

				local sum = 0
				while sum < 1 / 30 do
					sum += RenderStepped:Wait()
				end
			end
			task.wait(0.5)
		end

		local len = #list2
		task.wait(len * 0.012)

		task.wait(value or 0)

		local duration = p2 or #list2 / 3 * 0.02

		Frame.Size = UDim2.new(
			0,
			game:GetService("TextService"):GetTextSize(foundText, textSize, Enum.Font.Code, Vector2.new(10000, 0)).X,
			0,
			#texts * textSize
		)
		local tween = TweenService:Create(
			Frame.Back,
			TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ Transparency = 1 }
		)
		tween:Play()

		for _, instance in pairs(frames) do
			local tween2 = TweenService:Create(
				instance,
				TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				{ Transparency = 1 }
			)
			tween2:Play()
		end

		local key, v
		while #list2 > 0 do
			for _ = 1, 3 do
				local index = random:NextInteger(1, #list2)
				local entry, entry2 = list2[index][1], list2[index][2]
				local templateLabelClone = templateLabelClones[entry]
				table.remove(list2, index)
				local integer = random:NextInteger(1, #list[1])
				texts[entry] = string.sub(texts[entry], 0, entry2 - 1) .. charAt(list[1], integer) -- inferred equivalent call
					.. string.sub(texts[entry], entry2 + 1, #texts[entry])

				if key then
					texts[key] = string.sub(texts[key], 0, v - 1) .. " " .. string.sub(texts[key], v + 1, #texts[key])
					templateLabelClones[key].Text = texts[key]
				end

				templateLabelClone.Text = texts[entry]
				key = entry
				v = entry2
				if #list2 == 0 then
					break
				end
			end
			for i = 1, #texts do
				templateLabelClones[i].TextTransparency = 1 - #list2 / len
			end

			local textClone = Text:Clone()
			textClone.Parent = script
			textClone:Play()
			game.Debris:AddItem(textClone, 0.5)

			local sum = 0
			while sum < 1 / 60 do
				sum += RenderStepped:Wait()
			end
		end

		if key then
			texts[key] = string.sub(texts[key], 0, v - 1) .. " " .. string.sub(texts[key], v + 1, #texts[key])
			templateLabelClones[key].Text = texts[key]
		end

		for _, templateLabelClone in pairs(templateLabelClones) do
			templateLabelClone:Destroy()
		end

		bindableEvent:Fire()
	end)
	coroutine.resume(thread)

	return bindableEvent
end

return IntroTextModule