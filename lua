    stroke.Thickness = 1.5 stroke.Color = C.yellowDim stroke.Transparency = 0.3

    local dot = Instance.new("Frame", card)
    dot.Size = UDim2.new(0, 10, 0, 10)
    dot.Position = UDim2.new(0, 12, 0.5, -5)
    dot.BackgroundColor3 = C.yellowDim
    dot.BorderSizePixel = 0 dot.ZIndex = 12
    Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)

    local lbl = Instance.new("TextLabel", card)
    lbl.Size = UDim2.new(1, -30, 1, 0)
    lbl.Position = UDim2.new(0, 30, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = "Auto TP2 on Ragdoll"
    lbl.TextColor3 = Color3.fromRGB(210, 180, 230)
    lbl.Font = Enum.Font.GothamBold lbl.TextSize = 15
    lbl.TextXAlignment = Enum.TextXAlignment.Left lbl.ZIndex = 12

    local isOn = false
    local function setVisual(state)
        isOn = state
        TweenService:Create(dot,    TweenInfo.new(0.2), {BackgroundColor3 = state and C.yellow or C.yellowDim}):Play()
        TweenService:Create(stroke, TweenInfo.new(0.2), {Color = state and C.yellow or C.yellowDim, Transparency = state and 0 or 0.3}):Play()
        TweenService:Create(card,   TweenInfo.new(0.2), {BackgroundColor3 = state and C.cardBgOn or C.cardBg}):Play()
    end
    _syncAutoTP2UI = function(state)
        _autoTP2Enabled = state
        setVisual(state)
    end

    local clickBtn = Instance.new("TextButton", card)
    clickBtn.Size = UDim2.new(1, 0, 1, 0)
    clickBtn.BackgroundTransparency = 1 clickBtn.Text = "" clickBtn.ZIndex = 14
    clickBtn.MouseButton1Click:Connect(function()
        isOn = not isOn
        _autoTP2Enabled = isOn
        if isOn then _autoTP1Enabled = false if _syncAutoTP1UI then _syncAutoTP1UI(false) end end
        setVisual(isOn)
    end)
end

-- â”€â”€â”€ Auto TP detection per character â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
local function setupAutoTP(char)
    local hum = char:WaitForChild("Humanoid")
    local lastHealth = hum.Health
    local tpCooldown = false

    hum.HealthChanged:Connect(function(newHp)
        if tpCooldown then return end
        if newHp < lastHealth and newHp > 0 then
            tpCooldown = true
            if _autoTP1Enabled then task.spawn(doTP1)
            elseif _autoTP2Enabled then task.spawn(doTP2) end
            task.delay(1.5, function() tpCooldown = false end)
        end
        lastHealth = newHp
    end)

    hum.StateChanged:Connect(function(_, newState)
        if tpCooldown then return end
        if newState == Enum.HumanoidStateType.Physics
        or newState == Enum.HumanoidStateType.FallingDown then
            tpCooldown = true
            task.wait(0.1)
            if _autoTP1Enabled then task.spawn(doTP1)
            elseif _autoTP2Enabled then task.spawn(doTP2) end
            task.delay(1.5, function() tpCooldown = false end)
        end
    end)
end

if Player.Character then task.spawn(setupAutoTP, Player.Character) end
Player.CharacterAdded:Connect(function(char) task.spawn(setupAutoTP, char) end)

-- â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•
--  PANEL OPEN / CLOSE
-- â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•
local panelOpen = false
local function closePanel()
    local t = TweenService:Create(panel,
        TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.In),
        {Size = UDim2.new(0, PANEL_W, 0, 0)})
    t:Play()
    t.Completed:Connect(function() panel.Visible = false end)
    panelOpen = false
end
closeBtn.MouseButton1Click:Connect(closePanel)
menuBtn.MouseButton1Click:Connect(function()
    panelOpen = not panelOpen
    if panelOpen then
        panel.Size = UDim2.new(0, PANEL_W, 0, 0)
        panel.Visible = true
        TweenService:Create(panel,
            TweenInfo.new(0.28, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
            {Size = UDim2.new(0, PANEL_W, 0, PANEL_H)}):Play()
    else closePanel() end
end)

-- â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•
--  KEYBINDS
-- â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•
local guiVisible = true
UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == Enum.KeyCode.U then
        guiVisible = not guiVisible
        menuBtn.Visible = guiVisible
        titleBar.Visible = guiVisible
        if not guiVisible then panel.Visible = false panelOpen = false end
    end
    if input.KeyCode == Enum.KeyCode.V then
        speedBoostEnabled = not speedBoostEnabled
        if speedBoostEnabled then startSpeedBoost() else stopSpeedBoost() end
    end
end)

Player.CharacterAdded:Connect(function()
    task.wait(1)
    if speedBoostEnabled then stopSpeedBoost() task.wait(0.1) startSpeedBoost() end
    if spamBatEnabled then stopSpamBat() task.wait(0.1) startSpamBat() end
    if unwalkEnabled then startUnwalk() end
    if spinBotEnabled then stopSpinBot() task.wait(0.1) startSpinBot() end
    if batAimbotEnabled then stopBatAimbot() task.wait(0.1) startBatAimbot() end
end)

-- â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•
--  AUTO RIGHT / AUTO LEFT PATH LOGIC
-- â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•
local VELOCITY_SPEED     = 59.2
local SECOND_PHASE_SPEED = 29.6
local BASE_STOP          = 1.35
local MIN_STOP           = 0.65
local NEXT_POINT_BIAS    = 0.45
local SMOOTH_FACTOR      = 0.12

local path1 = {
    {pos = Vector3.new(-470.6, -5.9,  34.4)},
    {pos = Vector3.new(-484.2, -3.9,  21.4)},
    {pos = Vector3.new(-475.6, -5.8,  29.3)},
    {pos = Vector3.new(-473.4, -5.9, 111.0)},
}
local path2 = {
    {pos = Vector3.new(-474.7, -5.9,  91.0)},
    {pos = Vector3.new(-483.4, -3.9,  97.3)},
    {pos = Vector3.new(-474.7, -5.9,  91.0)},
    {pos = Vector3.new(-476.1, -5.5,  25.4)},
}

local pathActive    = false
local lastFlatVel   = Vector3.zero
local autoRightOn   = false
local autoLeftOn    = false

local function moveToPoint(hrp, current, nextPoint, speed)
    local conn
    conn = RunService.Heartbeat:Connect(function()
        if not pathActive then conn:Disconnect() hrp.AssemblyLinearVelocity = Vector3.zero return end
        local pos     = hrp.Position
        local target  = Vector3.new(current.X, pos.Y, current.Z)
        local dir     = target - pos
        local dist    = dir.Magnitude
        local stopDist = math.clamp(BASE_STOP - dist * 0.04, MIN_STOP, BASE_STOP)
        if dist <= stopDist then conn:Disconnect() hrp.AssemblyLinearVelocity = Vector3.zero return end
        local moveDir = dir.Unit
        if nextPoint then
            local nextDir = (Vector3.new(nextPoint.X, pos.Y, nextPoint.Z) - pos).Unit
            moveDir = (moveDir + nextDir * NEXT_POINT_BIAS).Unit
        end
        if lastFlatVel.Magnitude > 0.1 then
            moveDir = (moveDir * (1 - SMOOTH_FACTOR) + lastFlatVel.Unit * SMOOTH_FACTOR).Unit
        end
        local vel = Vector3.new(moveDir.X * speed, hrp.AssemblyLinearVelocity.Y, moveDir.Z * speed)
        hrp.AssemblyLinearVelocity = vel
        lastFlatVel = Vector3.new(vel.X, 0, vel.Z)
    end)
    while pathActive and
        (Vector3.new(hrp.Position.X, 0, hrp.Position.Z)
        - Vector3.new(current.X, 0, current.Z)).Magnitude > BASE_STOP do
        RunService.Heartbeat:Wait()
    end
end

local function runPath(path)
    local char = Player.Character or Player.CharacterAdded:Wait()
    local hrp  = char:WaitForChild("HumanoidRootPart")
    for i, p in ipairs(path) do
        if not pathActive then return end
        local speed = i > 2 and SECOND_PHASE_SPEED or VELOCITY_SPEED
        local nextP = path[i + 1] and path[i + 1].pos
        moveToPoint(hrp, p.pos, nextP, speed)
        task.wait(i == 2 and 0.2 or 0.01)
    end
end

local function startPath(path)
    pathActive = true
    task.spawn(function()
        while pathActive do runPath(path) task.wait(0.1) end
    end)
end

local function stopPath()
    pathActive = false
    local hrp = Player.Character and Player.Character:FindFirstChild("HumanoidRootPart")
    if hrp then hrp.AssemblyLinearVelocity = Vector3.zero end
end

-- â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•
--  FLOATING BUTTON FACTORY
-- â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•
local floatingBtns = {}

local function createFloatingBtn(labelText, xOffset, yOffset, onActivate)
    local btn = Instance.new("Frame", sg)
    btn.Name = "FloatBtn_" .. labelText:gsub("%s+", "_")
    btn.Size = UDim2.new(0, 130, 0, 48)
    btn.Position = UDim2.new(0, xOffset, 0.5, yOffset)
    btn.BackgroundColor3 = Color3.fromRGB(12, 4, 20)
    btn.BorderSizePixel = 0
    btn.Active = true
    btn.ZIndex = 20
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 12)
    table.insert(floatingBtns, btn)

    local btnStroke = Instance.new("UIStroke", btn)
    btnStroke.Thickness = 1.5
    local btnStrokeGrad = Instance.new("UIGradient", btnStroke)
    btnStrokeGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0,   Color3.fromRGB(180, 80, 255)),
        ColorSequenceKeypoint.new(0.3, Color3.fromRGB(60,  20, 100)),
        ColorSequenceKeypoint.new(0.6, Color3.fromRGB(210, 120, 255)),
        ColorSequenceKeypoint.new(1,   Color3.fromRGB(60,  20, 100)),
    })
    task.spawn(function()
        local r = 0
        while btn.Parent do r = (r + 2) % 360 btnStrokeGrad.Rotation = r task.wait(0.02) end
    end)

    local dot = Instance.new("Frame", btn)
    dot.Size = UDim2.new(0, 8, 0, 8)
    dot.Position = UDim2.new(0, 10, 0.5, -4)
    dot.BackgroundColor3 = C.yellowDim
    dot.BorderSizePixel = 0
    dot.ZIndex = 21
    Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)

    local lbl = Instance.new("TextLabel", btn)
    lbl.Size = UDim2.new(1, -24, 1, 0)
    lbl.Position = UDim2.new(0, 22, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = labelText
    lbl.TextColor3 = Color3.fromRGB(190, 140, 230)
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 14
    lbl.TextXAlignment = Enum.TextXAlignment.Center
    lbl.TextYAlignment = Enum.TextYAlignment.Center
    lbl.ZIndex = 21

    local detector = Instance.new("TextButton", btn)
    detector.Size = UDim2.new(1, 0, 1, 0)
    detector.BackgroundTransparency = 1
    detector.Text = ""
    detector.ZIndex = 22

    local isDragging, dStart, fStart, didMove = false, nil, nil, false
    local isOn = false

    local function setActive(state)
        isOn = state
        TweenService:Create(dot,  TweenInfo.new(0.2), {BackgroundColor3 = isOn and C.yellow or C.yellowDim}):Play()
        TweenService:Create(lbl,  TweenInfo.new(0.2), {TextColor3 = isOn and Color3.fromRGB(230,180,255) or Color3.fromRGB(190,140,230)}):Play()
        TweenService:Create(btn,  TweenInfo.new(0.2), {BackgroundColor3 = isOn and Color3.fromRGB(30,8,52) or Color3.fromRGB(12,4,20)}):Play()
        btnStroke.Transparency = isOn and 0 or 0.2
    end

    detector.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            isDragging = true didMove = false
            dStart = input.Position fStart = btn.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if not isDragging then return end
        if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then
            local delta = input.Position - dStart
            if delta.Magnitude > 4 then didMove = true end
            btn.Position = UDim2.new(fStart.X.Scale, fStart.X.Offset + delta.X,
                                     fStart.Y.Scale, fStart.Y.Offset + delta.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            if isDragging and not didMove then
                isOn = not isOn
                setActive(isOn)
                onActivate(isOn, setActive)
            end
            isDragging = false
        end
    end)

    detector.MouseEnter:Connect(function()
        TweenService:Create(lbl, TweenInfo.new(0.15), {TextColor3 = Color3.fromRGB(230,180,255)}):Play()
    end)
    detector.MouseLeave:Connect(function()
        if not isOn then TweenService:Create(lbl, TweenInfo.new(0.15), {TextColor3 = Color3.fromRGB(190,140,230)}):Play() end
    end)

    return btn, setActive
end

-- â”€â”€ Create the 4 floating buttons â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
local setAutoRightActive, setAutoLeftActive, setFloatBtnActive2, setBatAimbotBtnActive

-- AUTO RIGHT (E key)
_, setAutoRightActive = createFloatingBtn("AUTO RIGHT", 24, -130, function(on, setFn)
    autoRightOn = on
    if on then
        autoLeftOn = false
        if setAutoLeftActive then setAutoLeftActive(false) end
        stopPath()
        startPath(path1)
    else
        stopPath()
    end
end)

-- AUTO LEFT (Q key)
_, setAutoLeftActive = createFloatingBtn("AUTO LEFT", 24, -72, function(on, setFn)
    autoLeftOn = on
    if on then
        autoRightOn = false
        if setAutoRightActive then setAutoRightActive(false) end
        stopPath()
        startPath(path2)
    else
        stopPath()
    end
end)

-- BAT AIMBOT
_, setBatAimbotBtnActive = createFloatingBtn("BAT AIMBOT", 24, -14, function(on, setFn)
    batAimbotEnabled = on
    if on then
        autoRightOn = false autoLeftOn = false
        if setAutoRightActive then setAutoRightActive(false) end
        if setAutoLeftActive  then setAutoLeftActive(false)  end
        stopPath()
        startBatAimbot()
    else
        stopBatAimbot()
    end
end)

-- FLOAT
_, setFloatBtnActive2 = createFloatingBtn("FLOAT", 24, 44, function(on, setFn)
    floatEnabled = on
    if on then
        if setFloatCardVisual then setFloatCardVisual(true) end
        startFloat()
    else
        if setFloatCardVisual then setFloatCardVisual(false) end
        stopFloat()
    end
end)

-- Also wire float auto-stop to sync floating button
local _orig_stopFloatVisual = _G_stopFloatVisual
_G_stopFloatVisual = function()
    if _orig_stopFloatVisual then _orig_stopFloatVisual() end
    if setFloatBtnActive2 then setFloatBtnActive2(false) end
end

-- â”€â”€ E / Q keybinds for paths â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == Enum.KeyCode.E then
        autoRightOn = not autoRightOn
        setAutoRightActive(autoRightOn)
        if autoRightOn then
            autoLeftOn = false setAutoLeftActive(false)
            stopPath() startPath(path1)
        else stopPath() end
    elseif input.KeyCode == Enum.KeyCode.Q then
        autoLeftOn = not autoLeftOn
        setAutoLeftActive(autoLeftOn)
        if autoLeftOn then
            autoRightOn = false setAutoRightActive(false)
            stopPath() startPath(path2)
        else stopPath() end
    end
end)

-- â”€â”€ Hide floating buttons with U key â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == Enum.KeyCode.U then
        for _, b in ipairs(floatingBtns) do
            b.Visible = guiVisible
        end
    end
end)

-- â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•
--  SAVE / LOAD CONFIG  (positions + settings)
-- â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•
local function posToTable(pos)
    return {xs=pos.X.Scale, xo=pos.X.Offset, ys=pos.Y.Scale, yo=pos.Y.Offset}
end
local function tableToPos(t)
    return UDim2.new(t.xs, t.xo, t.ys, t.yo)
end

local function saveConfig()
    if not writefile then return end
    local data = {
        positions = {
            menuBtn             = posToTable(menuBtn.Position),
            progressBar         = posToTable(ProgressBarContainer.Position),
        },
        settings = {
            BoostSpeed          = BoostSpeed,
            StealSpeed          = StealSpeed,
            SpinSpeed           = SpinSpeed,
            STEAL_RADIUS        = STEAL_RADIUS,
            STEAL_DURATION      = STEAL_DURATION,
        }
    }
    -- Save each floating button position by name
    for _, b in ipairs(floatingBtns) do
        data.positions[b.Name] = posToTable(b.Position)
    end
    pcall(function()
        writefile(CONFIG_FILE, HttpService:JSONEncode(data))
    end)
end

local function loadConfig()
    if not isfile or not readfile then return end
    pcall(function()
        if not isfile(CONFIG_FILE) then return end
        local data = HttpService:JSONDecode(readfile(CONFIG_FILE))
        if not data then return end
        -- Restore positions
        if data.positions then
            if data.positions.menuBtn then
                menuBtn.Position = tableToPos(data.positions.menuBtn)
            end
            if data.positions.progressBar then
                ProgressBarContainer.Position = tableToPos(data.positions.progressBar)
            end
            for _, b in ipairs(floatingBtns) do
                if data.positions[b.Name] then
                    b.Position = tableToPos(data.positions[b.Name])
                end
            end
        end
        -- Restore settings
        if data.settings then
            if data.settings.BoostSpeed   then BoostSpeed   = data.settings.BoostSpeed   end
            if data.settings.StealSpeed   then StealSpeed   = data.settings.StealSpeed   end
            if data.settings.SpinSpeed    then SpinSpeed    = data.settings.SpinSpeed    end
            if data.settings.STEAL_RADIUS then STEAL_RADIUS = data.settings.STEAL_RADIUS end
            if data.settings.STEAL_DURATION then STEAL_DURATION = data.settings.STEAL_DURATION end
        end
    end)
end

-- Load on startup
loadConfig()
-- Sync progress bar input boxes with loaded/default values
pcall(function()
    radiusBox.Text = tostring(STEAL_RADIUS)
    durationBox.Text = string.format("%.1f", STEAL_DURATION)
end)

-- â”€â”€ Save button inside the panel â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
do
    local saveWrapper = Instance.new("Frame", contentFrame)
    saveWrapper.Size = UDim2.new(1, 0, 0, 0)
    saveWrapper.AutomaticSize = Enum.AutomaticSize.Y
    saveWrapper.BackgroundTransparency = 1
    saveWrapper.LayoutOrder = 9999

    local saveBtn = Instance.new("TextButton", saveWrapper)
    saveBtn.Size = UDim2.new(1, -24, 0, 44)
    saveBtn.Position = UDim2.new(0, 12, 0, 6)
    saveBtn.BackgroundColor3 = C.yellow
    saveBtn.BorderSizePixel = 0
    saveBtn.Text = "ðŸ’¾  Save Layout & Config"
    saveBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    saveBtn.Font = Enum.Font.GothamBold
    saveBtn.TextSize = 15
    saveBtn.ZIndex = 5
    Instance.new("UICorner", saveBtn).CornerRadius = UDim.new(0, 10)

    local saveBtnStroke = Instance.new("UIStroke", saveBtn)
    saveBtnStroke.Thickness = 1.5
    saveBtnStroke.Color = Color3.fromRGB(230, 150, 255)
    saveBtnStroke.Transparency = 0.5

    saveBtn.MouseButton1Click:Connect(function()
        saveConfig()
        saveBtn.Text = "âœ“  Saved!"
        saveBtn.BackgroundColor3 = Color3.fromRGB(34, 197, 94)
        task.delay(1.8, function()
            saveBtn.Text = "ðŸ’¾  Save Layout & Config"
            saveBtn.BackgroundColor3 = C.yellow
        end)
    end)
end
