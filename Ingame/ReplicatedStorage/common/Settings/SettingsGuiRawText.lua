scope:New("ScreenGui")({
	Name = "SettingsGui",
	ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,

	[Children] = {
		scope:New("Frame")({
			Name = "Panel",
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(17, 37, 63),
			BackgroundTransparency = 0.1,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1.2, 0.78),
			SizeConstraint = Enum.SizeConstraint.RelativeYY,

			[Children] = {
				scope:New("UICorner")({
					Name = "UICorner",
					CornerRadius = UDim.new(0.015, 0),
				}),

				scope:New("Frame")({
					Name = "Background",
					BackgroundColor3 = Color3.fromRGB(14, 33, 50),
					BorderColor3 = Color3.fromRGB(27, 42, 53),
					BorderSizePixel = 0,
					Size = UDim2.fromScale(1.538, 1),
					SizeConstraint = Enum.SizeConstraint.RelativeYY,
					Visible = false,
					ZIndex = 0,
				}),

				scope:New("Frame")({
					Name = "Header",
					BackgroundTransparency = 1,
					Size = UDim2.fromScale(1, 0.065),

					[Children] = {
						scope:New("UICorner")({
							Name = "UICorner",
							CornerRadius = UDim.new(0.3, 0),
						}),

						scope:New("TextLabel")({
							Name = "TextLabel",
							AnchorPoint = Vector2.new(1, 0),
							BackgroundTransparency = 1,
							FontFace = Font.new(
								"rbxasset://fonts/families/SourceSansPro.json",
								Enum.FontWeight.Bold,
								Enum.FontStyle.Normal
							),
							Position = UDim2.fromScale(0.99, 0),
							Size = UDim2.fromScale(0.15, 1),
							Text = "SETTINGS",
							TextColor3 = Color3.fromRGB(255, 184, 84),
							TextScaled = true,
						}),

						scope:New("TextButton")({
							Name = "Exit",
							Active = false,
							AnchorPoint = Vector2.new(1, 1),
							BackgroundTransparency = 1,
							LayoutOrder = 1000,
							Position = UDim2.new(1, 5, 0, -10),
							Size = UDim2.fromOffset(35, 35),
							Visible = false,

							[Children] = {
								scope:New("ImageLabel")({
									Name = "WeaponStats",
									AnchorPoint = Vector2.new(0.5, 0.5),
									BackgroundTransparency = 1,
									Image = "rbxassetid://2851926732",
									ImageColor3 = Color3.fromRGB(255, 73, 73),
									LayoutOrder = -1,
									Position = UDim2.fromScale(0.5, 0.5),
									ScaleType = Enum.ScaleType.Slice,
									Selectable = true,
									Size = UDim2.fromScale(1, 1),
									SliceCenter = Rect.new(12, 12, 12, 12),

									[Children] = {
										scope:New("ImageLabel")({
											Name = "Fill",
											AnchorPoint = Vector2.new(0.5, 0.5),
											BackgroundTransparency = 1,
											Image = "rbxassetid://2851928361",
											ImageColor3 = Color3.fromRGB(49, 49, 49),
											Position = UDim2.fromScale(0.5, 0.5),
											ScaleType = Enum.ScaleType.Slice,
											Size = UDim2.new(1, -10, 1, -10),
											SliceCenter = Rect.new(7, 7, 7, 7),
										}),

										scope:New("TextLabel")({
											Name = "Label",
											AnchorPoint = Vector2.new(0.5, 0.5),
											BackgroundTransparency = 1,
											FontFace = Font.new(
												"rbxasset://fonts/families/SourceSansPro.json",
												Enum.FontWeight.Bold,
												Enum.FontStyle.Normal
											),
											Position = UDim2.fromScale(0.525, 0.5),
											Size = UDim2.fromScale(0.85, 0.8),
											Text = "X",
											TextColor3 = Color3.fromRGB(255, 73, 73),
											TextScaled = true,

											[Children] = {
												scope:New("UITextSizeConstraint")({
													Name = "UITextSizeConstraint",
													MaxTextSize = 20,
												}),
											},
										}),
									},
								}),
							},
						}),
					},
				}),

				scope:New("Frame")({
					Name = "Container",
					AnchorPoint = Vector2.new(1, 1),
					BackgroundTransparency = 1,
					Position = UDim2.fromScale(0.995, 1),
					Size = UDim2.fromScale(0.695, 0.945),

					[Children] = {
						scope:New("UICorner")({
							Name = "UICorner",
							CornerRadius = UDim.new(0.016, 0),
						}),
					},
				}),

				scope:New("Frame")({
					Name = "Tabs",
					AnchorPoint = Vector2.new(0, 1),
					BackgroundTransparency = 1,
					Position = UDim2.fromScale(0, 1),
					Size = UDim2.fromScale(0.296, 1),

					[Children] = {
						scope:New("UICorner")({
							Name = "UICorner",
							CornerRadius = UDim.new(0.035, 0),
						}),

						scope:New("ScrollingFrame")({
							Name = "Frame",
							AutomaticCanvasSize = Enum.AutomaticSize.Y,
							BackgroundTransparency = 1,
							CanvasSize = UDim2.new(),
							ScrollBarImageColor3 = Color3.fromRGB(16, 16, 16),
							ScrollBarThickness = 0,
							ScrollingDirection = Enum.ScrollingDirection.Y,
							Selectable = false,
							Size = UDim2.fromScale(1, 1),

							[Children] = {
								scope:New("UIListLayout")({
									Name = "UIListLayout",
									SortOrder = Enum.SortOrder.LayoutOrder,
								}),

								scope:New("TextButton")({
									Name = "Button",
									BackgroundTransparency = 1,
									Size = UDim2.fromScale(1, 0.3),
									SizeConstraint = Enum.SizeConstraint.RelativeXX,
									Visible = false,

									[Children] = {
										scope:New("Frame")({
											Name = "Frame",
											AnchorPoint = Vector2.new(0.5, 0.5),
											BackgroundColor3 = Color3.new(),
											BackgroundTransparency = 0.8,
											Position = UDim2.fromScale(0.5, 0.5),
											Size = UDim2.new(0.95, -8, 0.85, -8),

											[Children] = {
												scope:New("UICorner")({
													Name = "UICorner",
													CornerRadius = UDim.new(0.2, 0),
												}),

												scope:New("UIStroke")({
													Name = "UIStroke",
													Color = Color3.fromRGB(255, 184, 84),
													Thickness = 4,
												}),

												scope:New("TextLabel")({
													Name = "Label",
													AnchorPoint = Vector2.new(0.5, 0.5),
													BackgroundTransparency = 1,
													FontFace = Font.new(
														"rbxasset://fonts/families/SourceSansPro.json",
														Enum.FontWeight.Bold,
														Enum.FontStyle.Normal
													),
													Position = UDim2.fromScale(0.5, 0.5),
													Size = UDim2.fromScale(0.9, 0.85),
													Text = "GRAPHICS",
													TextColor3 = Color3.new(1, 1, 1),
													TextScaled = true,
												}),
											},
										}),
									},
								}),

								scope:New("TextButton")({
									Name = "Exit",
									BackgroundTransparency = 1,
									Size = UDim2.fromScale(1, 0.2),
									SizeConstraint = Enum.SizeConstraint.RelativeXX,
									Visible = false,

									[Children] = {
										scope:New("Frame")({
											Name = "Frame",
											AnchorPoint = Vector2.new(0.5, 0.5),
											BackgroundColor3 = Color3.fromRGB(61, 0, 0),
											BackgroundTransparency = 0.8,
											Position = UDim2.fromScale(0.5, 0.5),
											Size = UDim2.new(0.95, -8, 0.85, -8),

											[Children] = {
												scope:New("UICorner")({
													Name = "UICorner",
													CornerRadius = UDim.new(0.2, 0),
												}),

												scope:New("UIStroke")({
													Name = "UIStroke",
													Color = Color3.fromRGB(255, 73, 73),
													Thickness = 4,
												}),

												scope:New("TextLabel")({
													Name = "Label",
													AnchorPoint = Vector2.new(0.5, 0.5),
													BackgroundTransparency = 1,
													FontFace = Font.new(
														"rbxasset://fonts/families/SourceSansPro.json",
														Enum.FontWeight.Bold,
														Enum.FontStyle.Normal
													),
													Position = UDim2.fromScale(0.5, 0.5),
													Size = UDim2.fromScale(0.9, 0.85),
													Text = "EXIT",
													TextColor3 = Color3.fromRGB(255, 73, 73),
													TextScaled = true,
												}),
											},
										}),
									},
								}),
							},
						}),

						scope:New("Frame")({
							Name = "Background",
							BackgroundTransparency = 1,
							ClipsDescendants = true,
							Size = UDim2.fromScale(1, 1),
							ZIndex = 0,

							[Children] = {
								scope:New("Frame")({
									Name = "CurvedFrame",
									BackgroundColor3 = Color3.new(),
									BackgroundTransparency = 0.9,
									Size = UDim2.fromScale(1.2, 1),

									[Children] = {
										scope:New("UICorner")({
											Name = "UICorner",
											CornerRadius = UDim.new(0.028, 0),
										}),
									},
								}),
							},
						}),
					},
				}),

				scope:New("UIGradient")({
					Name = "UIGradient",
					Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
						ColorSequenceKeypoint.new(1, Color3.fromRGB(95, 95, 95)),
					}),
					Rotation = 90,
				}),
			},
		}),
	},
})