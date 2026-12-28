scope:New("Folder")({
	Name = "Resources",

	[Children] = {
		scope:New("ImageButton")({
			Name = "Dropdownold",
			AnchorPoint = Vector2.new(1, 1),
			BackgroundTransparency = 1,
			ClipsDescendants = true,
			Image = "rbxassetid://2851928361",
			ImageColor3 = Color3.new(),
			ImageTransparency = 0.25,
			Position = UDim2.fromScale(1, 1),
			ScaleType = Enum.ScaleType.Slice,
			Selectable = false,
			Size = UDim2.fromScale(1, 1),
			SliceCenter = Rect.new(7, 7, 7, 7),
			Visible = false,

			[Children] = {
				scope:New("ScrollingFrame")({
					Name = "Frame",
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					CanvasSize = UDim2.new(),
					ClipsDescendants = false,
					Position = UDim2.fromScale(0.5, 0.5),
					ScrollBarImageColor3 = Color3.fromRGB(16, 16, 16),
					ScrollBarThickness = 0,
					ScrollingDirection = Enum.ScrollingDirection.Y,
					Selectable = false,
					Size = UDim2.new(1, -5, 1, -5),

					[Children] = {
						scope:New("UIGridLayout")({
							Name = "UIGridLayout",
							CellPadding = UDim2.fromOffset(0, -5),
							CellSize = UDim2.new(1, 0, 0, 45),
							FillDirection = Enum.FillDirection.Vertical,
							HorizontalAlignment = Enum.HorizontalAlignment.Center,
							SortOrder = Enum.SortOrder.LayoutOrder,
							VerticalAlignment = Enum.VerticalAlignment.Center,
						}),

						scope:New("TextButton")({
							Name = "Exit",
							Active = false,
							BackgroundTransparency = 1,
							LayoutOrder = 1000,
							Size = UDim2.fromOffset(100, 100),
							Visible = false,

							[Children] = {
								scope:New("ImageLabel")({
									Name = "Frame",
									AnchorPoint = Vector2.new(0.5, 0.5),
									BackgroundTransparency = 1,
									Image = "rbxassetid://2851926732",
									ImageColor3 = Color3.fromRGB(255, 73, 73),
									LayoutOrder = -1,
									Position = UDim2.fromScale(0.5, 0.5),
									ScaleType = Enum.ScaleType.Slice,
									Selectable = true,
									Size = UDim2.new(1, -10, 1, -10),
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
											Position = UDim2.fromScale(0.5, 0.5),
											Size = UDim2.fromScale(0.9, 0.8),
											Text = "EXIT",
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

								scope:New("UISizeConstraint")({
									Name = "UISizeConstraint",
									MaxSize = Vector2.new(300, 0),
								}),
							},
						}),

						scope:New("TextButton")({
							Name = "Button",
							BackgroundTransparency = 1,
							Size = UDim2.fromOffset(100, 100),
							Visible = false,

							[Children] = {
								scope:New("ImageLabel")({
									Name = "Frame",
									Active = true,
									AnchorPoint = Vector2.new(0.5, 0.5),
									BackgroundTransparency = 1,
									Image = "rbxassetid://2851926732",
									ImageColor3 = Color3.fromRGB(34, 34, 34),
									LayoutOrder = -1,
									Position = UDim2.fromScale(0.5, 0.5),
									ScaleType = Enum.ScaleType.Slice,
									Selectable = true,
									Size = UDim2.new(1, -10, 1, -10),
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
											Position = UDim2.fromScale(0.5, 0.5),
											Size = UDim2.fromScale(0.9, 0.8),
											Text = "AUTOMATIC",
											TextColor3 = Color3.fromRGB(216, 216, 216),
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

								scope:New("UISizeConstraint")({
									Name = "UISizeConstraint",
									MaxSize = Vector2.new(300, 0),
								}),
							},
						}),
					},
				}),

				scope:New("TextButton")({
					Name = "Exit",
					AnchorPoint = Vector2.new(1, 0),
					BackgroundTransparency = 1,
					LayoutOrder = 1000,
					Position = UDim2.new(1, -10, 0, 10),
					Size = UDim2.fromOffset(35, 35),
					Text = "X",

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

		scope:New("ScrollingFrame")({
			Name = "ContainerTemplate",
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			BottomImage = "",
			CanvasSize = UDim2.fromOffset(0, 346),
			Position = UDim2.fromScale(0.5, 0.5),
			ScrollBarImageColor3 = Color3.fromRGB(16, 16, 16),
			ScrollBarThickness = 3,
			ScrollingDirection = Enum.ScrollingDirection.Y,
			Selectable = false,
			Size = UDim2.new(1, -5, 1, -5),
			TopImage = "",
			Visible = false,

			[Children] = {
				scope:New("UIListLayout")({
					Name = "UIListLayout",
					SortOrder = Enum.SortOrder.LayoutOrder,
				}),
			},
		}),

		scope:New("Sound")({
			Name = "button",
			SoundId = "rbxassetid://129190194679291",
		}),

		scope:New("Sound")({
			Name = "close",
			SoundId = "rbxassetid://92617871621489",
		}),

		scope:New("Folder")({
			Name = "Templates",

			[Children] = {
				scope:New("Frame")({
					Name = "Toggle",
					BackgroundTransparency = 1,
					LayoutOrder = 1,
					Size = UDim2.fromScale(1, 0.08),
					SizeConstraint = Enum.SizeConstraint.RelativeXX,

					[Children] = {
						scope:New("Frame")({
							Name = "Frame",
							AnchorPoint = Vector2.new(0.5, 0.5),
							BackgroundColor3 = Color3.new(),
							BackgroundTransparency = 0.8,
							Position = UDim2.fromScale(0.5, 0.5),
							Size = UDim2.fromScale(0.99, 0.85),

							[Children] = {
								scope:New("UICorner")({ Name = "UICorner" }),

								scope:New("ImageButton")({
									Name = "Toggle",
									AnchorPoint = Vector2.new(1, 0.5),
									BackgroundTransparency = 1,
									Image = "rbxassetid://2851928361",
									ImageColor3 = Color3.fromRGB(33, 33, 33),
									ImageTransparency = 1,
									Position = UDim2.fromScale(1, 0.5),
									ScaleType = Enum.ScaleType.Slice,
									Size = UDim2.fromScale(0.18, 1),
									SliceCenter = Rect.new(7, 7, 7, 7),

									[Children] = {
										scope:New("Frame")({
											Name = "Back",
											AnchorPoint = Vector2.new(0, 0.5),
											BackgroundColor3 = Color3.new(1, 1, 1),
											BackgroundTransparency = 0.95,
											Position = UDim2.fromScale(0, 0.5),
											Size = UDim2.fromScale(1, 1),

											[Children] = {
												scope:New("UICorner")({
													Name = "UICorner",
													CornerRadius = UDim.new(0.17, 0),
												}),
											},
										}),

										scope:New("Frame")({
											Name = "Fill",
											AnchorPoint = Vector2.new(0, 0.5),
											BackgroundTransparency = 1,
											ClipsDescendants = true,
											Position = UDim2.fromScale(0, 0.5),
											Size = UDim2.fromScale(0.75, 1),
											ZIndex = 2,

											[Children] = {
												scope:New("Frame")({
													Name = "Frame",
													BackgroundColor3 = Color3.fromRGB(255, 184, 84),
													Size = UDim2.fromScale(100, 1),

													[Children] = {
														scope:New("UICorner")({
															Name = "UICorner",
															CornerRadius = UDim.new(0.17, 0),
														}),
													},
												}),
											},
										}),

										scope:New("Frame")({
											Name = "Slide",
											AnchorPoint = Vector2.new(1, 0.5),
											BackgroundColor3 = Color3.new(1, 1, 1),
											Position = UDim2.fromScale(1, 0.5),
											Size = UDim2.fromScale(0.4, 1),
											ZIndex = 3,

											[Children] = {
												scope:New("UICorner")({
													Name = "UICorner",
													CornerRadius = UDim.new(0.2, 0),
												}),
											},
										}),
									},
								}),

								scope:New("TextLabel")({
									Name = "Label",
									BackgroundTransparency = 1,
									FontFace = Font.new(
										"rbxasset://fonts/families/SourceSansPro.json",
										Enum.FontWeight.Bold,
										Enum.FontStyle.Normal
									),
									Position = UDim2.fromScale(0.01, 0),
									Size = UDim2.fromScale(0.8, 0.06),
									SizeConstraint = Enum.SizeConstraint.RelativeXX,
									Text = "ANIMATED SKINS",
									TextColor3 = Color3.new(1, 1, 1),
									TextScaled = true,
									TextXAlignment = Enum.TextXAlignment.Left,
								}),

								scope:New("TextLabel")({
									Name = "DescriptionLabel",
									AnchorPoint = Vector2.new(0, 1),
									BackgroundTransparency = 1,
									FontFace = Font.new(
										"rbxasset://fonts/families/SourceSansPro.json",
										Enum.FontWeight.Bold,
										Enum.FontStyle.Normal
									),
									Position = UDim2.fromScale(0.01, 0.96),
									Size = UDim2.fromScale(0.8, 0.05),
									SizeConstraint = Enum.SizeConstraint.RelativeXX,
									Text = "ANIMATED SKINS",
									TextColor3 = Color3.new(1, 1, 1),
									TextScaled = true,
									TextTransparency = 0.5,
									TextXAlignment = Enum.TextXAlignment.Left,
									Visible = false,
								}),
							},
						}),
					},
				}),

				scope:New("Frame")({
					Name = "NumberSlider",
					BackgroundTransparency = 1,
					Size = UDim2.fromScale(1, 0.11),
					SizeConstraint = Enum.SizeConstraint.RelativeXX,

					[Children] = {
						scope:New("Frame")({
							Name = "Frame",
							AnchorPoint = Vector2.new(0.5, 0.5),
							BackgroundColor3 = Color3.new(),
							BackgroundTransparency = 0.8,
							Position = UDim2.fromScale(0.5, 0.5),
							Size = UDim2.fromScale(0.99, 0.85),

							[Children] = {
								scope:New("UICorner")({ Name = "UICorner" }),

								scope:New("ImageLabel")({
									Name = "Slide",
									AnchorPoint = Vector2.new(0.5, 1),
									BackgroundTransparency = 1,
									Image = "rbxassetid://2851928361",
									ImageColor3 = Color3.fromRGB(33, 33, 33),
									ImageTransparency = 1,
									Position = UDim2.fromScale(0.5, 0.85),
									ScaleType = Enum.ScaleType.Slice,
									Size = UDim2.fromScale(0.97, 0.01),
									SizeConstraint = Enum.SizeConstraint.RelativeXX,
									SliceCenter = Rect.new(7, 7, 7, 7),

									[Children] = {
										scope:New("ImageLabel")({
											Name = "SlidingBase",
											AnchorPoint = Vector2.new(0.5, 0.5),
											BackgroundTransparency = 1,
											Image = "rbxassetid://2851928361",
											ImageColor3 = Color3.fromRGB(33, 33, 33),
											ImageTransparency = 1,
											Position = UDim2.fromScale(0.5, 0.5),
											ScaleType = Enum.ScaleType.Slice,
											Size = UDim2.fromScale(1, 1),
											SliceCenter = Rect.new(7, 7, 7, 7),

											[Children] = {
												scope:New("ImageLabel")({
													Name = "Fill",
													AnchorPoint = Vector2.new(0, 0.5),
													BackgroundTransparency = 1,
													Image = "rbxassetid://2851928361",
													ImageColor3 = Color3.fromRGB(255, 184, 84),
													Position = UDim2.fromScale(0, 0.5),
													ScaleType = Enum.ScaleType.Slice,
													Size = UDim2.fromScale(0.3, 0.75),
													SliceCenter = Rect.new(7, 7, 7, 7),
													SliceScale = 2,
												}),

												scope:New("ImageLabel")({
													Name = "Slide",
													AnchorPoint = Vector2.new(0.5, 0.5),
													BackgroundTransparency = 1,
													Image = "rbxassetid://4175209485",
													Position = UDim2.fromScale(0.3, 0.5),
													Size = UDim2.fromScale(0.016, 0.016),
													SizeConstraint = Enum.SizeConstraint.RelativeXX,
													SliceCenter = Rect.new(7, 7, 7, 7),
													ZIndex = 3,

													[Children] = {
														scope:New("TextButton")({
															Name = "Button",
															BackgroundTransparency = 1,
															FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json"),
															Size = UDim2.fromScale(1, 1),
															Text = "",
															TextColor3 = Color3.new(),
															TextSize = 14,
															TextTransparency = 1,
															ZIndex = 50,
														}),
													},
												}),

												scope:New("Frame")({
													Name = "Back",
													AnchorPoint = Vector2.new(0, 0.5),
													BackgroundColor3 = Color3.new(),
													BackgroundTransparency = 0.8,
													Position = UDim2.fromScale(0, 0.5),
													Size = UDim2.fromScale(1, 0.75),

													[Children] = {
														scope:New("UICorner")({
															Name = "UICorner",
															CornerRadius = UDim.new(1, 0),
														}),
													},
												}),
											},
										}),
									},
								}),

								scope:New("ImageLabel")({
									Name = "TextBox",
									AnchorPoint = Vector2.new(1, 0),
									BackgroundColor3 = Color3.new(1, 1, 1),
									BackgroundTransparency = 0.9,
									Image = "rbxassetid://2851928361",
									ImageColor3 = Color3.fromRGB(33, 33, 33),
									ImageTransparency = 1,
									Position = UDim2.fromScale(1, 0),
									ScaleType = Enum.ScaleType.Slice,
									Size = UDim2.fromScale(0.16, 0.6),
									SliceCenter = Rect.new(7, 7, 7, 7),

									[Children] = {
										scope:New("TextBox")({
											Name = "Label",
											AnchorPoint = Vector2.new(0.5, 0.5),
											BackgroundTransparency = 1,
											FontFace = Font.new(
												"rbxasset://fonts/families/SourceSansPro.json",
												Enum.FontWeight.Bold,
												Enum.FontStyle.Normal
											),
											PlaceholderColor3 = Color3.new(1, 1, 1),
											Position = UDim2.fromScale(0.5, 0.5),
											Size = UDim2.fromScale(1, 0.7),
											Text = "1",
											TextColor3 = Color3.new(1, 1, 1),
											TextScaled = true,
										}),

										scope:New("UICorner")({
											Name = "UICorner",
											CornerRadius = UDim.new(0.2, 0),
										}),
									},
								}),

								scope:New("TextLabel")({
									Name = "Label",
									BackgroundTransparency = 1,
									FontFace = Font.new(
										"rbxasset://fonts/families/SourceSansPro.json",
										Enum.FontWeight.Bold,
										Enum.FontStyle.Normal
									),
									Position = UDim2.fromScale(0.01, 0.04),
									Size = UDim2.fromScale(0.82, 0.06),
									SizeConstraint = Enum.SizeConstraint.RelativeXX,
									Text = "MUSIC VOLUME",
									TextColor3 = Color3.new(1, 1, 1),
									TextScaled = true,
									TextXAlignment = Enum.TextXAlignment.Left,
								}),

								scope:New("TextLabel")({
									Name = "DescriptionLabel",
									AnchorPoint = Vector2.new(0, 1),
									BackgroundTransparency = 1,
									FontFace = Font.new(
										"rbxasset://fonts/families/SourceSansPro.json",
										Enum.FontWeight.Bold,
										Enum.FontStyle.Normal
									),
									Position = UDim2.fromScale(0.01, 0.75),
									Size = UDim2.fromScale(0.82, 0.05),
									SizeConstraint = Enum.SizeConstraint.RelativeXX,
									Text = "ANIMATED SKINS",
									TextColor3 = Color3.new(1, 1, 1),
									TextScaled = true,
									TextTransparency = 0.5,
									TextXAlignment = Enum.TextXAlignment.Left,
									Visible = false,
								}),
							},
						}),
					},
				}),

				scope:New("Frame")({
					Name = "Number",
					BackgroundTransparency = 1,
					Size = UDim2.fromScale(1, 0.08),
					SizeConstraint = Enum.SizeConstraint.RelativeXX,

					[Children] = {
						scope:New("Frame")({
							Name = "Frame",
							AnchorPoint = Vector2.new(0.5, 0.5),
							BackgroundColor3 = Color3.new(),
							BackgroundTransparency = 0.8,
							Position = UDim2.fromScale(0.5, 0.5),
							Size = UDim2.fromScale(0.99, 0.85),

							[Children] = {
								scope:New("ImageLabel")({
									Name = "Toggle",
									AnchorPoint = Vector2.new(1, 0.5),
									BackgroundColor3 = Color3.new(1, 1, 1),
									BackgroundTransparency = 0.9,
									Image = "rbxassetid://2851928361",
									ImageColor3 = Color3.fromRGB(33, 33, 33),
									ImageTransparency = 1,
									Position = UDim2.fromScale(1, 0.5),
									ScaleType = Enum.ScaleType.Slice,
									Size = UDim2.fromScale(0.16, 1),
									SliceCenter = Rect.new(7, 7, 7, 7),

									[Children] = {
										scope:New("TextBox")({
											Name = "Label",
											AnchorPoint = Vector2.new(0.5, 0.5),
											BackgroundTransparency = 1,
											FontFace = Font.new(
												"rbxasset://fonts/families/SourceSansPro.json",
												Enum.FontWeight.Bold,
												Enum.FontStyle.Normal
											),
											PlaceholderColor3 = Color3.new(1, 1, 1),
											Position = UDim2.fromScale(0.5, 0.5),
											Size = UDim2.fromScale(1, 0.7),
											Text = "1",
											TextColor3 = Color3.new(1, 1, 1),
											TextScaled = true,
										}),

										scope:New("UICorner")({
											Name = "UICorner",
											CornerRadius = UDim.new(0.15, 0),
										}),
									},
								}),

								scope:New("TextLabel")({
									Name = "Label",
									BackgroundTransparency = 1,
									FontFace = Font.new(
										"rbxasset://fonts/families/SourceSansPro.json",
										Enum.FontWeight.Bold,
										Enum.FontStyle.Normal
									),
									Position = UDim2.fromScale(0.01, 0),
									Size = UDim2.fromScale(0.82, 0.06),
									SizeConstraint = Enum.SizeConstraint.RelativeXX,
									Text = "MUSIC VOLUME",
									TextColor3 = Color3.new(1, 1, 1),
									TextScaled = true,
									TextXAlignment = Enum.TextXAlignment.Left,
								}),

								scope:New("UICorner")({ Name = "UICorner" }),

								scope:New("TextLabel")({
									Name = "DescriptionLabel",
									AnchorPoint = Vector2.new(0, 1),
									BackgroundTransparency = 1,
									FontFace = Font.new(
										"rbxasset://fonts/families/SourceSansPro.json",
										Enum.FontWeight.Bold,
										Enum.FontStyle.Normal
									),
									Position = UDim2.fromScale(0.01, 0.96),
									Size = UDim2.fromScale(0.82, 0.05),
									SizeConstraint = Enum.SizeConstraint.RelativeXX,
									Text = "ANIMATED SKINS",
									TextColor3 = Color3.new(1, 1, 1),
									TextScaled = true,
									TextTransparency = 0.5,
									TextXAlignment = Enum.TextXAlignment.Left,
									Visible = false,
								}),
							},
						}),
					},
				}),

				scope:New("Frame")({
					Name = "BindsHeader",
					BackgroundTransparency = 1,
					Size = UDim2.fromScale(1, 0.09),
					SizeConstraint = Enum.SizeConstraint.RelativeXX,

					[Children] = {
						scope:New("Frame")({
							Name = "Frame",
							AnchorPoint = Vector2.new(0.5, 0.5),
							BackgroundColor3 = Color3.new(),
							BackgroundTransparency = 0.8,
							Position = UDim2.fromScale(0.5, 0.5),
							Size = UDim2.fromScale(0.99, 0.85),

							[Children] = {
								scope:New("UICorner")({ Name = "UICorner" }),

								scope:New("TextLabel")({
									Name = "Label",
									AnchorPoint = Vector2.new(0, 0.5),
									BackgroundTransparency = 1,
									FontFace = Font.new(
										"rbxasset://fonts/families/SourceSansPro.json",
										Enum.FontWeight.Bold,
										Enum.FontStyle.Normal
									),
									Position = UDim2.fromScale(0.01, 0.5),
									Size = UDim2.fromScale(0.5, 0.9),
									Text = "PRESS TO BIND",
									TextColor3 = Color3.new(1, 1, 1),
									TextScaled = true,
									TextXAlignment = Enum.TextXAlignment.Left,
								}),

								scope:New("ImageLabel")({
									Name = "KeyboardLabel",
									AnchorPoint = Vector2.new(0.5, 0.5),
									BackgroundTransparency = 1,
									Image = "rbxassetid://13693390115",
									ImageColor3 = Color3.fromRGB(255, 184, 84),
									Position = UDim2.new(0.695, -4, 0.5, 0),
									Size = UDim2.fromScale(0.06, 0.06),
									SizeConstraint = Enum.SizeConstraint.RelativeXX,
								}),

								scope:New("ImageLabel")({
									Name = "MouseLabel",
									AnchorPoint = Vector2.new(0.5, 0.5),
									BackgroundTransparency = 1,
									Image = "rbxassetid://13693587767",
									ImageColor3 = Color3.fromRGB(255, 184, 84),
									Position = UDim2.new(0.815, -2, 0.5, 0),
									Size = UDim2.fromScale(0.06, 0.06),
									SizeConstraint = Enum.SizeConstraint.RelativeXX,
								}),

								scope:New("ImageLabel")({
									Name = "GamepadLabel",
									AnchorPoint = Vector2.new(0.5, 0.5),
									BackgroundTransparency = 1,
									Image = "rbxassetid://13693666926",
									ImageColor3 = Color3.fromRGB(255, 184, 84),
									Position = UDim2.fromScale(0.935, 0.5),
									Size = UDim2.fromScale(0.06, 0.06),
									SizeConstraint = Enum.SizeConstraint.RelativeXX,
								}),
							},
						}),
					},
				}),

				scope:New("Frame")({
					Name = "Header",
					BackgroundTransparency = 1,
					Size = UDim2.fromScale(1, 0.09),
					SizeConstraint = Enum.SizeConstraint.RelativeXX,

					[Children] = {
						scope:New("Frame")({
							Name = "Frame",
							AnchorPoint = Vector2.new(0.5, 0.5),
							BackgroundColor3 = Color3.new(),
							BackgroundTransparency = 0.8,
							Position = UDim2.fromScale(0.5, 0.5),
							Size = UDim2.fromScale(0.99, 0.85),

							[Children] = {
								scope:New("UICorner")({ Name = "UICorner" }),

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
									Size = UDim2.fromScale(0.9, 0.9),
									Text = "GRAPHICS",
									TextColor3 = Color3.new(1, 1, 1),
									TextScaled = true,
								}),
							},
						}),
					},
				}),

				scope:New("Frame")({
					Name = "Dropdown",
					BackgroundTransparency = 1,
					Size = UDim2.fromScale(1, 0.08),
					SizeConstraint = Enum.SizeConstraint.RelativeXX,

					[Children] = {
						scope:New("Frame")({
							Name = "Frame",
							AnchorPoint = Vector2.new(0.5, 0.5),
							BackgroundColor3 = Color3.new(),
							BackgroundTransparency = 0.8,
							Position = UDim2.fromScale(0.5, 0.5),
							Size = UDim2.fromScale(0.99, 0.85),

							[Children] = {
								scope:New("UICorner")({ Name = "UICorner" }),

								scope:New("ImageButton")({
									Name = "Toggle",
									AnchorPoint = Vector2.new(1, 0.5),
									BackgroundColor3 = Color3.new(1, 1, 1),
									BackgroundTransparency = 0.9,
									Image = "rbxassetid://2851928361",
									ImageColor3 = Color3.fromRGB(33, 33, 33),
									ImageTransparency = 1,
									Position = UDim2.fromScale(1, 0.5),
									ScaleType = Enum.ScaleType.Slice,
									Size = UDim2.fromScale(0.22, 1),
									SliceCenter = Rect.new(7, 7, 7, 7),

									[Children] = {
										scope:New("TextLabel")({
											Name = "Label",
											AnchorPoint = Vector2.new(0, 0.5),
											BackgroundTransparency = 1,
											FontFace = Font.new(
												"rbxasset://fonts/families/SourceSansPro.json",
												Enum.FontWeight.Bold,
												Enum.FontStyle.Normal
											),
											Position = UDim2.fromScale(0.05, 0.5),
											Size = UDim2.fromScale(0.78, 0.6),
											Text = "AUTOMATIC",
											TextColor3 = Color3.new(1, 1, 1),
											TextScaled = true,
										}),

										scope:New("ImageLabel")({
											Name = "keyboard_arrow_down",
											AnchorPoint = Vector2.new(1, 0.5),
											BackgroundTransparency = 1,
											Image = "rbxassetid://3926305904",
											ImageRectOffset = Vector2.new(404, 284),
											ImageRectSize = Vector2.new(36, 36),
											LayoutOrder = 19,
											Position = UDim2.fromScale(1, 0.5),
											Selectable = true,
											Size = UDim2.fromScale(0.2, 0.2),
											SizeConstraint = Enum.SizeConstraint.RelativeXX,
											ZIndex = 2,
										}),

										scope:New("UICorner")({
											Name = "UICorner",
											CornerRadius = UDim.new(0.15, 0),
										}),
									},
								}),

								scope:New("TextLabel")({
									Name = "Label",
									BackgroundTransparency = 1,
									FontFace = Font.new(
										"rbxasset://fonts/families/SourceSansPro.json",
										Enum.FontWeight.Bold,
										Enum.FontStyle.Normal
									),
									Position = UDim2.fromScale(0.01, 0.04),
									Size = UDim2.fromScale(0.76, 0.06),
									SizeConstraint = Enum.SizeConstraint.RelativeXX,
									Text = "ZOMBIE DETAIL",
									TextColor3 = Color3.new(1, 1, 1),
									TextScaled = true,
									TextXAlignment = Enum.TextXAlignment.Left,
								}),

								scope:New("TextLabel")({
									Name = "DescriptionLabel",
									AnchorPoint = Vector2.new(0, 1),
									BackgroundTransparency = 1,
									FontFace = Font.new(
										"rbxasset://fonts/families/SourceSansPro.json",
										Enum.FontWeight.Bold,
										Enum.FontStyle.Normal
									),
									Position = UDim2.fromScale(0.01, 0.96),
									Size = UDim2.fromScale(0.76, 0.05),
									SizeConstraint = Enum.SizeConstraint.RelativeXX,
									Text = "ANIMATED SKINS",
									TextColor3 = Color3.new(1, 1, 1),
									TextScaled = true,
									TextTransparency = 0.5,
									TextXAlignment = Enum.TextXAlignment.Left,
									Visible = false,
								}),
							},
						}),
					},
				}),

				scope:New("Frame")({
					Name = "Button",
					BackgroundTransparency = 1,
					Size = UDim2.fromScale(1, 0.08),
					SizeConstraint = Enum.SizeConstraint.RelativeXX,

					[Children] = {
						scope:New("Frame")({
							Name = "Frame",
							AnchorPoint = Vector2.new(0.5, 0.5),
							BackgroundColor3 = Color3.new(),
							BackgroundTransparency = 0.8,
							Position = UDim2.fromScale(0.5, 0.5),
							Size = UDim2.fromScale(0.99, 0.85),

							[Children] = {
								scope:New("TextLabel")({
									Name = "Label",
									BackgroundTransparency = 1,
									FontFace = Font.new(
										"rbxasset://fonts/families/SourceSansPro.json",
										Enum.FontWeight.Bold,
										Enum.FontStyle.Normal
									),
									Position = UDim2.fromScale(0.01, 0.04),
									Size = UDim2.fromScale(0.82, 0.06),
									SizeConstraint = Enum.SizeConstraint.RelativeXX,
									Text = "MUSIC VOLUME",
									TextColor3 = Color3.new(1, 1, 1),
									TextScaled = true,
									TextXAlignment = Enum.TextXAlignment.Left,
								}),

								scope:New("UICorner")({ Name = "UICorner" }),

								scope:New("Frame")({
									Name = "Toggle",
									AnchorPoint = Vector2.new(1, 0.5),
									BackgroundColor3 = Color3.new(1, 1, 1),
									BackgroundTransparency = 0.95,
									Position = UDim2.new(1, -3, 0.5, 0),
									Size = UDim2.fromScale(0.15, 1),

									[Children] = {
										scope:New("UICorner")({
											Name = "UICorner",
											CornerRadius = UDim.new(0.18, 0),
										}),

										scope:New("TextButton")({
											Name = "Button",
											BackgroundTransparency = 1,
											Size = UDim2.fromScale(1, 1),
											TextTransparency = 1,

											[Children] = {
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
													Size = UDim2.fromScale(0.9, 0.9),
													Text = "OPEN",
													TextColor3 = Color3.fromRGB(255, 184, 84),
													TextScaled = true,
												}),
											},
										}),

										scope:New("UIStroke")({
											Name = "UIStroke",
											Color = Color3.fromRGB(255, 184, 84),
											Thickness = 3,
										}),
									},
								}),

								scope:New("TextLabel")({
									Name = "DescriptionLabel",
									AnchorPoint = Vector2.new(0, 1),
									BackgroundTransparency = 1,
									FontFace = Font.new(
										"rbxasset://fonts/families/SourceSansPro.json",
										Enum.FontWeight.Bold,
										Enum.FontStyle.Normal
									),
									Position = UDim2.fromScale(0.01, 0.96),
									Size = UDim2.fromScale(0.82, 0.05),
									SizeConstraint = Enum.SizeConstraint.RelativeXX,
									Text = "ANIMATED SKINS",
									TextColor3 = Color3.new(1, 1, 1),
									TextScaled = true,
									TextTransparency = 0.5,
									TextXAlignment = Enum.TextXAlignment.Left,
									Visible = false,
								}),
							},
						}),
					},
				}),

				scope:New("Frame")({
					Name = "Bind",
					BackgroundTransparency = 1,
					LayoutOrder = 1,
					Size = UDim2.fromScale(1, 0.16),
					SizeConstraint = Enum.SizeConstraint.RelativeXX,

					[Children] = {
						scope:New("Frame")({
							Name = "Frame",
							AnchorPoint = Vector2.new(0.5, 0.5),
							BackgroundColor3 = Color3.new(),
							BackgroundTransparency = 0.8,
							Position = UDim2.fromScale(0.5, 0.5),
							Size = UDim2.fromScale(0.99, 0.85),

							[Children] = {
								scope:New("UICorner")({ Name = "UICorner" }),

								scope:New("TextLabel")({
									Name = "Label",
									AnchorPoint = Vector2.new(0, 0.5),
									BackgroundTransparency = 1,
									FontFace = Font.new(
										"rbxasset://fonts/families/SourceSansPro.json",
										Enum.FontWeight.Bold,
										Enum.FontStyle.Normal
									),
									Position = UDim2.fromScale(0.01, 0.5),
									Size = UDim2.fromScale(0.62, 0.07),
									SizeConstraint = Enum.SizeConstraint.RelativeXX,
									Text = "JUMP",
									TextColor3 = Color3.new(1, 1, 1),
									TextScaled = true,
									TextXAlignment = Enum.TextXAlignment.Left,
								}),

								scope:New("TextLabel")({
									Name = "DescriptionLabel",
									AnchorPoint = Vector2.new(0, 1),
									BackgroundTransparency = 1,
									FontFace = Font.new(
										"rbxasset://fonts/families/SourceSansPro.json",
										Enum.FontWeight.Bold,
										Enum.FontStyle.Normal
									),
									Position = UDim2.fromScale(0.01, 0.83),
									Size = UDim2.fromScale(0.8, 0.04),
									SizeConstraint = Enum.SizeConstraint.RelativeXX,
									Text = "ANIMATED SKINS",
									TextColor3 = Color3.new(1, 1, 1),
									TextScaled = true,
									TextTransparency = 0.5,
									TextXAlignment = Enum.TextXAlignment.Left,
									Visible = false,
								}),

								scope:New("ImageButton")({
									Name = "GamepadButton",
									AnchorPoint = Vector2.new(1, 0.5),
									BackgroundColor3 = Color3.fromRGB(107, 107, 107),
									BackgroundTransparency = 0.9,
									Image = "rbxasset://textures/ui/GuiImagePlaceholder.png",
									ImageTransparency = 1,
									Position = UDim2.fromScale(0.99, 0.5),
									Size = UDim2.fromScale(0.11, 0.11),
									SizeConstraint = Enum.SizeConstraint.RelativeXX,

									[Children] = {
										scope:New("UICorner")({
											Name = "UICorner",
											CornerRadius = UDim.new(0.1, 0),
										}),

										scope:New("UIStroke")({
											Name = "UIStroke",
											Color = Color3.fromRGB(255, 184, 84),
										}),
									},
								}),

								scope:New("ImageButton")({
									Name = "MouseButton",
									AnchorPoint = Vector2.new(1, 0.5),
									BackgroundColor3 = Color3.fromRGB(107, 107, 107),
									BackgroundTransparency = 0.9,
									Image = "rbxasset://textures/ui/GuiImagePlaceholder.png",
									ImageTransparency = 1,
									Position = UDim2.new(0.87, -2, 0.5, 0),
									Size = UDim2.fromScale(0.11, 0.11),
									SizeConstraint = Enum.SizeConstraint.RelativeXX,

									[Children] = {
										scope:New("UICorner")({
											Name = "UICorner",
											CornerRadius = UDim.new(0.1, 0),
										}),

										scope:New("UIStroke")({
											Name = "UIStroke",
											Color = Color3.fromRGB(255, 184, 84),
										}),
									},
								}),

								scope:New("ImageButton")({
									Name = "KeyboardButton",
									AnchorPoint = Vector2.new(1, 0.5),
									BackgroundColor3 = Color3.fromRGB(107, 107, 107),
									BackgroundTransparency = 0.9,
									Image = "rbxasset://textures/ui/GuiImagePlaceholder.png",
									ImageTransparency = 1,
									Position = UDim2.new(0.75, -4, 0.5, 0),
									Size = UDim2.fromScale(0.11, 0.11),
									SizeConstraint = Enum.SizeConstraint.RelativeXX,

									[Children] = {
										scope:New("UICorner")({
											Name = "UICorner",
											CornerRadius = UDim.new(0.1, 0),
										}),

										scope:New("UIStroke")({
											Name = "UIStroke",
											Color = Color3.fromRGB(255, 184, 84),
										}),
									},
								}),
							},
						}),
					},
				}),
			},
		}),

		scope:New("ImageButton")({
			Name = "Dropdown",
			AnchorPoint = Vector2.new(1, 1),
			BackgroundTransparency = 1,
			ClipsDescendants = true,
			Image = "rbxassetid://2851928361",
			ImageColor3 = Color3.fromRGB(6, 14, 24),
			ImageTransparency = 0.2,
			Position = UDim2.fromScale(1, 1),
			ScaleType = Enum.ScaleType.Slice,
			Selectable = false,
			Size = UDim2.fromScale(1, 1),
			SliceCenter = Rect.new(7, 7, 7, 7),
			Visible = false,
			ZIndex = 2,

			[Children] = {
				scope:New("ScrollingFrame")({
					Name = "Frame",
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					CanvasSize = UDim2.new(),
					ClipsDescendants = false,
					Position = UDim2.fromScale(0.5, 0.5),
					ScrollBarImageColor3 = Color3.fromRGB(16, 16, 16),
					ScrollBarThickness = 0,
					ScrollingDirection = Enum.ScrollingDirection.Y,
					Selectable = false,
					Size = UDim2.new(1, -5, 1, -5),

					[Children] = {
						scope:New("TextButton")({
							Name = "Exit",
							Active = false,
							BackgroundTransparency = 1,
							LayoutOrder = 1000,
							Size = UDim2.fromOffset(100, 100),
							Visible = false,

							[Children] = {
								scope:New("ImageLabel")({
									Name = "Frame",
									AnchorPoint = Vector2.new(0.5, 0.5),
									BackgroundTransparency = 1,
									Image = "rbxassetid://2851926732",
									ImageColor3 = Color3.fromRGB(255, 73, 73),
									LayoutOrder = -1,
									Position = UDim2.fromScale(0.5, 0.5),
									ScaleType = Enum.ScaleType.Slice,
									Selectable = true,
									Size = UDim2.new(1, -10, 1, -10),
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
											Position = UDim2.fromScale(0.5, 0.5),
											Size = UDim2.fromScale(0.9, 0.8),
											Text = "EXIT",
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

								scope:New("UISizeConstraint")({
									Name = "UISizeConstraint",
									MaxSize = Vector2.new(300, 0),
								}),
							},
						}),

						scope:New("TextButton")({
							Name = "Button",
							BackgroundTransparency = 1,
							Size = UDim2.fromScale(0.5, 0.14),
							SizeConstraint = Enum.SizeConstraint.RelativeXX,
							Visible = false,

							[Children] = {
								scope:New("Frame")({
									Name = "Frame",
									AnchorPoint = Vector2.new(0.5, 0.5),
									BackgroundColor3 = Color3.new(1, 1, 1),
									BackgroundTransparency = 0.95,
									Position = UDim2.fromScale(0.5, 0.5),
									Size = UDim2.new(1, 0, 0.8, -6),

									[Children] = {
										scope:New("UICorner")({
											Name = "UICorner",
											CornerRadius = UDim.new(0.2, 0),
										}),

										scope:New("UIStroke")({
											Name = "UIStroke",
											Color = Color3.fromRGB(255, 184, 84),
											Thickness = 3,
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
											Size = UDim2.fromScale(0.9, 0.8),
											Text = "AUTOMATIC",
											TextColor3 = Color3.fromRGB(255, 184, 84),
											TextScaled = true,
										}),
									},
								}),
							},
						}),

						scope:New("UIListLayout")({
							Name = "UIListLayout",
							HorizontalAlignment = Enum.HorizontalAlignment.Center,
							SortOrder = Enum.SortOrder.LayoutOrder,
							VerticalAlignment = Enum.VerticalAlignment.Center,
						}),
					},
				}),

				scope:New("TextButton")({
					Name = "Exit",
					AnchorPoint = Vector2.new(1, 0),
					BackgroundColor3 = Color3.fromRGB(50, 17, 17),
					BackgroundTransparency = 0.5,
					LayoutOrder = 1000,
					Position = UDim2.fromScale(0.98, 0.02),
					Size = UDim2.fromScale(0.1, 0.1),
					SizeConstraint = Enum.SizeConstraint.RelativeXX,
					Text = "X",
					TextColor3 = Color3.fromRGB(255, 73, 73),
					TextScaled = true,
					TextTransparency = 1,

					[Children] = {
						scope:New("UIStroke")({
							Name = "UIStroke",
							ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
							Color = Color3.fromRGB(255, 73, 73),
							Thickness = 3,
						}),

						scope:New("UICorner")({
							Name = "UICorner",
							CornerRadius = UDim.new(0.2, 0),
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
						}),
					},
				}),
			},
		}),
	},
})