-- FE Creepy Animation Controller v2
-- Fixed toggle + unique creepy limb movements + mobile drag support

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local currentAnim = "None"
local isActive = false
local connection = nil
local originalC0 = {}

-- Store original motor positions for reset
local function storeOriginalC0(motors)
    for name, motor in pairs(motors) do
        if motor and not originalC0[name] then
            originalC0[name] = motor.C0
        end
    end
end

-- Reset motors to original position
local function resetMotors(motors)
    for name, motor in pairs(motors) do
        if motor and originalC0[name] then
            motor.C0 = originalC0[name]
        end
    end
end

-- Get motors for character
local function getMotors(character, isR15)
    local motors = {}
    
    if isR15 then
        local upperTorso = character:FindFirstChild("UpperTorso")
        if upperTorso then
            motors.Waist = upperTorso:FindFirstChild("Waist")
        end
        local head = character:FindFirstChild("Head")
        if head then
            motors.Neck = head:FindFirstChild("Neck")
        end
        local leftUpperArm = character:FindFirstChild("LeftUpperArm")
        if leftUpperArm then
            motors.LeftShoulder = leftUpperArm:FindFirstChild("LeftShoulder")
        end
        local rightUpperArm = character:FindFirstChild("RightUpperArm")
        if rightUpperArm then
            motors.RightShoulder = rightUpperArm:FindFirstChild("RightShoulder")
        end
        local leftUpperLeg = character:FindFirstChild("LeftUpperLeg")
        if leftUpperLeg then
            motors.LeftHip = leftUpperLeg:FindFirstChild("LeftHip")
        end
        local rightUpperLeg = character:FindFirstChild("RightUpperLeg")
        if rightUpperLeg then
            motors.RightHip = rightUpperLeg:FindFirstChild("RightHip")
        end
    else
        local torso = character:FindFirstChild("Torso")
        if torso then
            motors.Neck = torso:FindFirstChild("Neck")
            motors.LeftShoulder = torso:FindFirstChild("Left Shoulder")
            motors.RightShoulder = torso:FindFirstChild("Right Shoulder")
            motors.LeftHip = torso:FindFirstChild("Left Hip")
            motors.RightHip = torso:FindFirstChild("Right Hip")
        end
    end
    
    storeOriginalC0(motors)
    return motors
end

-- Animation function
local function applyAnimation(character, animType)
    local humanoid = character:FindFirstChild("Humanoid")
    local rootPart = character:FindFirstChild("HumanoidRootPart")
    if not humanoid or not rootPart then return end
    
    local isR15 = humanoid.RigType == Enum.HumanoidRigType.R15
    local time = 0
    local motors = getMotors(character, isR15)
    
    -- Animation loops with UNIQUE limb movements
    if animType == "Twitchy" then
        connection = RunService.Heartbeat:Connect(function(dt)
            time = time + dt
            local glitch = math.random() > 0.85
            local snap = glitch and math.random(-30, 30) / 10 or 0
            
            if motors.Neck then
                motors.Neck.C0 = (isR15 and CFrame.new(0, 0.8, 0) or CFrame.new(0, 1, 0)) * CFrame.Angles(
                    math.sin(time * 15) * 0.5 + snap,
                    math.cos(time * 12) * 0.4 + (glitch and math.random(-1, 1) or 0),
                    math.sin(time * 8) * 0.2
                )
            end
            
            if motors.LeftShoulder then
                local armSnap = glitch and math.pi / 4 or 0
                motors.LeftShoulder.C0 = (isR15 and CFrame.new(-1, 0.5, 0) or CFrame.new(-1, 0.5, 0)) * 
                    CFrame.Angles(math.floor(math.sin(time * 10) * 4) / 4 + armSnap, math.floor(math.cos(time * 7) * 3) / 3, -0.4)
            end
            if motors.RightShoulder then
                local armSnap = glitch and -math.pi / 4 or 0
                motors.RightShoulder.C0 = (isR15 and CFrame.new(1, 0.5, 0) or CFrame.new(1, 0.5, 0)) * 
                    CFrame.Angles(math.floor(-math.sin(time * 10 + 1) * 4) / 4 + armSnap, -math.floor(math.cos(time * 7 + 1) * 3) / 3, 0.4)
            end
            
            if humanoid.MoveDirection.Magnitude > 0 then
                if motors.LeftHip then
                    motors.LeftHip.C0 = (isR15 and CFrame.new(0, -0.5, 0) or CFrame.new(-1, -1, 0)) * 
                        CFrame.Angles(math.sin(time * 8) * 0.7 + (glitch and 0.5 or 0), 0, -0.2)
                end
                if motors.RightHip then
                    motors.RightHip.C0 = (isR15 and CFrame.new(0, -0.5, 0) or CFrame.new(1, -1, 0)) * 
                        CFrame.Angles(-math.sin(time * 8) * 0.7 + (glitch and -0.5 or 0), 0, 0.2)
                end
            end
        end)
        
    elseif animType == "Broken" then
        connection = RunService.Heartbeat:Connect(function(dt)
            time = time + dt
            
            if motors.Neck then
                motors.Neck.C0 = (isR15 and CFrame.new(0, 0.8, 0) or CFrame.new(0, 1, 0)) * 
                    CFrame.Angles(math.pi / 3, math.sin(time * 1.5) * 1.2, math.pi / 4)
            end
            
            if motors.LeftShoulder then
                motors.LeftShoulder.C0 = (isR15 and CFrame.new(-1, 0.5, 0) or CFrame.new(-1, 0.5, 0)) * 
                    CFrame.Angles(math.pi / 2, 0, -math.pi / 2) * CFrame.Angles(0, 0, math.sin(time * 3) * 0.3)
            end
            
            if motors.RightShoulder then
                motors.RightShoulder.C0 = (isR15 and CFrame.new(1, 0.5, 0) or CFrame.new(1, 0.5, 0)) * 
                    CFrame.Angles(math.pi / 6, 0, math.pi / 3) * CFrame.new(0, math.sin(time * 2) * 0.1, 0)
            end
            
            if motors.LeftHip then
                motors.LeftHip.C0 = (isR15 and CFrame.new(0, -0.5, 0) or CFrame.new(-1, -1, 0)) * CFrame.Angles(0.2, 0, -0.5)
            end
            if motors.RightHip then
                motors.RightHip.C0 = (isR15 and CFrame.new(0, -0.5, 0) or CFrame.new(1, -1, 0)) * CFrame.Angles(-0.1, 0, 0.3)
            end
            
            if motors.Waist and isR15 then
                motors.Waist.C0 = CFrame.new(0, 0.2, 0) * CFrame.Angles(0.3, 0, 0.4)
            end
        end)
        
    elseif animType == "Spider" then
        connection = RunService.Heartbeat:Connect(function(dt)
            time = time + dt
            
            if motors.Neck then
                local lookDir = math.floor(time * 3) % 8
                local angles = {{-0.5, -1}, {-0.3, 0}, {-0.5, 1}, {0, 1.2}, {0.5, 1}, {0.3, 0}, {0.5, -1}, {0, -1.2}}
                local ang = angles[lookDir + 1]
                
                motors.Neck.C0 = (isR15 and CFrame.new(0, 0.8, 0) or CFrame.new(0, 1, 0)) * CFrame.Angles(ang[1], ang[2], 0)
            end
            
            if humanoid.MoveDirection.Magnitude > 0 then
                if motors.LeftShoulder then
                    motors.LeftShoulder.C0 = (isR15 and CFrame.new(-1, 0.5, 0) or CFrame.new(-1, 0.5, 0)) * 
                        CFrame.Angles(-math.pi / 3 + math.sin(time * 10) * 0.8, 0, -0.6 + math.cos(time * 10) * 0.4)
                end
                if motors.RightShoulder then
                    motors.RightShoulder.C0 = (isR15 and CFrame.new(1, 0.5, 0) or CFrame.new(1, 0.5, 0)) * 
                        CFrame.Angles(-math.pi / 3 + math.sin(time * 10 + math.pi) * 0.8, 0, 0.6 + math.cos(time * 10 + math.pi) * 0.4)
                end
                
                if motors.LeftHip then
                    motors.LeftHip.C0 = (isR15 and CFrame.new(0, -0.5, 0) or CFrame.new(-1, -1, 0)) * 
                        CFrame.Angles(math.sin(time * 15) * 0.6, 0, -0.3 + math.cos(time * 15) * 0.2)
                end
                if motors.RightHip then
                    motors.RightHip.C0 = (isR15 and CFrame.new(0, -0.5, 0) or CFrame.new(1, -1, 0)) * 
                        CFrame.Angles(-math.sin(time * 15) * 0.6, 0, 0.3 + math.cos(time * 15 + math.pi) * 0.2)
                end
            else
                if motors.LeftShoulder then
                    motors.LeftShoulder.C0 = (isR15 and CFrame.new(-1, 0.5, 0) or CFrame.new(-1, 0.5, 0)) * 
                        CFrame.Angles(math.pi / 4, 0, -0.5) * CFrame.Angles(math.sin(time * 20) * 0.2, 0, 0)
                end
                if motors.RightShoulder then
                    motors.RightShoulder.C0 = (isR15 and CFrame.new(1, 0.5, 0) or CFrame.new(1, 0.5, 0)) * 
                        CFrame.Angles(math.pi / 4, 0, 0.5) * CFrame.Angles(math.sin(time * 20 + 1) * 0.2, 0, 0)
                end
            end
        end)
        
    elseif animType == "Possessed" then
        connection = RunService.Heartbeat:Connect(function(dt)
            time = time + dt
            
            if motors.Neck then
                local convulse = {math.sin(time * 25) * 1.5, math.cos(time * 30) * 1.5, math.sin(time * 28) * 1.2}
                motors.Neck.C0 = (isR15 and CFrame.new(0, 0.8, 0) or CFrame.new(0, 1, 0)) * CFrame.Angles(convulse[1], convulse[2], convulse[3])
            end
            
            if motors.LeftShoulder then
                motors.LeftShoulder.C0 = (isR15 and CFrame.new(-1, 0.5, 0) or CFrame.new(-1, 0.5, 0)) * 
                    CFrame.Angles(math.sin(time * 18) * 2.5, math.cos(time * 22) * 1, math.sin(time * 16) * 1.5)
            end
            if motors.RightShoulder then
                motors.RightShoulder.C0 = (isR15 and CFrame.new(1, 0.5, 0) or CFrame.new(1, 0.5, 0)) * 
                    CFrame.Angles(math.cos(time * 20) * 2.5, -math.sin(time * 19) * 1, math.cos(time * 17) * 1.5)
            end
            
            if motors.LeftHip then
                motors.LeftHip.C0 = (isR15 and CFrame.new(0, -0.5, 0) or CFrame.new(-1, -1, 0)) * 
                    CFrame.Angles(math.sin(time * 25) * 0.8, math.cos(time * 20) * 0.4, math.sin(time * 22) * 0.5)
            end
            if motors.RightHip then
                motors.RightHip.C0 = (isR15 and CFrame.new(0, -0.5, 0) or CFrame.new(1, -1, 0)) * 
                    CFrame.Angles(-math.sin(time * 23) * 0.8, math.cos(time * 21) * 0.4, -math.sin(time * 24) * 0.5)
            end
            
            if motors.Waist and isR15 then
                motors.Waist.C0 = CFrame.new(0, 0.2, 0) * CFrame.Angles(math.sin(time * 26) * 0.5, math.cos(time * 24) * 0.5, math.sin(time * 27) * 0.4)
            end
        end)
        
    elseif animType == "Stalker" then
        connection = RunService.Heartbeat:Connect(function(dt)
            time = time + dt
            
            if motors.Neck then
                motors.Neck.C0 = (isR15 and CFrame.new(0, 0.8, 0) or CFrame.new(0, 1, 0)) * CFrame.Angles(-0.3, math.sin(time * 0.5) * 0.1, 0)
            end
            
            if humanoid.MoveDirection.Magnitude > 0 then
                if motors.LeftShoulder then
                    motors.LeftShoulder.C0 = (isR15 and CFrame.new(-1, 0.5, 0) or CFrame.new(-1, 0.5, 0)) * 
                        CFrame.Angles(math.pi / 6, 0, -0.1 + math.sin(time * 2) * 0.05)
                end
                if motors.RightShoulder then
                    motors.RightShoulder.C0 = (isR15 and CFrame.new(1, 0.5, 0) or CFrame.new(1, 0.5, 0)) * 
                        CFrame.Angles(math.pi / 6, 0, 0.1 + math.sin(time * 2 + 1) * 0.05)
                end
                
                if motors.LeftHip then
                    motors.LeftHip.C0 = (isR15 and CFrame.new(0, -0.5, 0) or CFrame.new(-1, -1, 0)) * 
                        CFrame.Angles(math.sin(time * 1.5) * 0.3, 0, -0.05)
                end
                if motors.RightHip then
                    motors.RightHip.C0 = (isR15 and CFrame.new(0, -0.5, 0) or CFrame.new(1, -1, 0)) * 
                        CFrame.Angles(-math.sin(time * 1.5) * 0.3, 0, 0.05)
                end
            else
                if motors.Waist and isR15 then
                    motors.Waist.C0 = CFrame.new(0, 0.2, 0) * CFrame.Angles(math.sin(time * 1) * 0.02, 0, 0)
                end
            end
        end)
        
    elseif animType == "Contortionist" then
        connection = RunService.Heartbeat:Connect(function(dt)
            time = time + dt
            
            if motors.Neck then
                motors.Neck.C0 = (isR15 and CFrame.new(0, 0.8, 0) or CFrame.new(0, 1, 0)) * 
                    CFrame.Angles(math.sin(time * 0.8) * 0.5, time * 0.5, 0)
            end
            
            if motors.LeftShoulder then
                motors.LeftShoulder.C0 = (isR15 and CFrame.new(-1, 0.5, 0) or CFrame.new(-1, 0.5, 0)) * 
                    CFrame.Angles(math.sin(time * 2) * math.pi, math.cos(time * 1.5) * 0.8, -math.pi / 2 + math.sin(time * 3) * 0.5)
            end
            if motors.RightShoulder then
                motors.RightShoulder.C0 = (isR15 and CFrame.new(1, 0.5, 0) or CFrame.new(1, 0.5, 0)) * 
                    CFrame.Angles(math.cos(time * 2.2) * math.pi, -math.sin(time * 1.7) * 0.8, math.pi / 2 + math.cos(time * 2.8) * 0.5)
            end
            
            if motors.LeftHip then
                motors.LeftHip.C0 = (isR15 and CFrame.new(0, -0.5, 0) or CFrame.new(-1, -1, 0)) * 
                    CFrame.Angles(math.cos(time * 2) * 0.6, math.sin(time * 1.8) * 0.5, -0.3 + math.sin(time * 2.5) * 0.4)
            end
            if motors.RightHip then
                motors.RightHip.C0 = (isR15 and CFrame.new(0, -0.5, 0) or CFrame.new(1, -1, 0)) * 
                    CFrame.Angles(-math.cos(time * 2.1) * 0.6, -math.sin(time * 1.9) * 0.5, 0.3 + math.cos(time * 2.4) * 0.4)
            end
            
            if motors.Waist and isR15 then
                motors.Waist.C0 = CFrame.new(0, 0.2, 0) * CFrame.Angles(math.sin(time * 1.2) * 0.4, math.cos(time * 1.5) * 0.8, math.sin(time * 1.8) * 0.3)
            end
        end)
        
    elseif animType == "Jittery" then
        connection = RunService.Heartbeat:Connect(function()
            local jit = function() return (math.random() - 0.5) * 0.3 end
            
            if motors.Neck then
                motors.Neck.C0 = (isR15 and CFrame.new(0, 0.8, 0) or CFrame.new(0, 1, 0)) * CFrame.Angles(jit(), jit(), jit())
            end
            
            if motors.LeftShoulder then
                motors.LeftShoulder.C0 = (isR15 and CFrame.new(-1, 0.5, 0) or CFrame.new(-1, 0.5, 0)) * CFrame.Angles(jit() * 2, jit(), -0.2 + jit())
            end
            if motors.RightShoulder then
                motors.RightShoulder.C0 = (isR15 and CFrame.new(1, 0.5, 0) or CFrame.new(1, 0.5, 0)) * CFrame.Angles(jit() * 2, -jit(), 0.2 + jit())
            end
            
            if motors.LeftHip then
                motors.LeftHip.C0 = (isR15 and CFrame.new(0, -0.5, 0) or CFrame.new(-1, -1, 0)) * CFrame.Angles(jit(), jit() * 0.5, jit())
            end
            if motors.RightHip then
                motors.RightHip.C0 = (isR15 and CFrame.new(0, -0.5, 0) or CFrame.new(1, -1, 0)) * CFrame.Angles(jit(), jit() * 0.5, jit())
            end
            
            if motors.Waist and isR15 then
                motors.Waist.C0 = CFrame.new(0, 0.2, 0) * CFrame.Angles(jit() * 0.5, jit() * 0.5, jit() * 0.5)
            end
        end)
        
    elseif animType == "SCP-096" then
        connection = RunService.Heartbeat:Connect(function(dt)
            time = time + dt
            
            -- Sitting/crying idle pose OR enraged running when moving
            if humanoid.MoveDirection.Magnitude > 0 then
                -- ENRAGED - Running after target with arms forward
                -- Head forward, mouth open screaming
                if motors.Neck then
                    motors.Neck.C0 = (isR15 and CFrame.new(0, 0.8, 0) or CFrame.new(0, 1, 0)) * 
                        CFrame.Angles(
                            -0.3 + math.sin(time * 35) * 0.15, -- Head slightly down, rapid shaking (screaming)
                            math.sin(time * 40) * 0.1, -- Side to side twitch
                            0
                        )
                end
                
                -- Arms stretched forward reaching/grasping
                if motors.LeftShoulder then
                    motors.LeftShoulder.C0 = (isR15 and CFrame.new(-1, 0.5, 0) or CFrame.new(-1, 0.5, 0)) * 
                        CFrame.Angles(
                            -math.pi / 2.5 + math.sin(time * 8) * 0.3, -- Reaching forward
                            0,
                            -0.4 + math.cos(time * 8) * 0.2
                        )
                end
                if motors.RightShoulder then
                    motors.RightShoulder.C0 = (isR15 and CFrame.new(1, 0.5, 0) or CFrame.new(1, 0.5, 0)) * 
                        CFrame.Angles(
                            -math.pi / 2.5 + math.sin(time * 8 + 1) * 0.3,
                            0,
                            0.4 + math.cos(time * 8 + 1) * 0.2
                        )
                end
                
                -- Legs sprinting frantically
                if motors.LeftHip then
                    motors.LeftHip.C0 = (isR15 and CFrame.new(0, -0.5, 0) or CFrame.new(-1, -1, 0)) * 
                        CFrame.Angles(math.sin(time * 14) * 1.0, 0, -0.15)
                end
                if motors.RightHip then
                    motors.RightHip.C0 = (isR15 and CFrame.new(0, -0.5, 0) or CFrame.new(1, -1, 0)) * 
                        CFrame.Angles(-math.sin(time * 14) * 1.0, 0, 0.15)
                end
                
                -- Body leaning forward aggressively
                if motors.Waist and isR15 then
                    motors.Waist.C0 = CFrame.new(0, 0.2, 0) * CFrame.Angles(
                        0.3 + math.sin(time * 35) * 0.05, -- Slight convulsing from rage
                        0,
                        0
                    )
                end
            else
                -- IDLE - Sitting and crying/sobbing
                -- Head buried in hands
                if motors.Neck then
                    motors.Neck.C0 = (isR15 and CFrame.new(0, 0.8, 0) or CFrame.new(0, 1, 0)) * 
                        CFrame.Angles(
                            1.4 + math.sin(time * 4) * 0.15, -- Looking down deeply, sobbing motion
                            math.sin(time * 3) * 0.1, -- Slight head shake while crying
                            0
                        )
                end
                
                -- Arms covering face, trembling
                if motors.LeftShoulder then
                    motors.LeftShoulder.C0 = (isR15 and CFrame.new(-1, 0.5, 0) or CFrame.new(-1, 0.5, 0)) * 
                        CFrame.Angles(
                            -2.0, -- Arms up to face
                            0,
                            -1.2 + math.sin(time * 5) * 0.15 -- Trembling/sobbing
                        )
                end
                if motors.RightShoulder then
                    motors.RightShoulder.C0 = (isR15 and CFrame.new(1, 0.5, 0) or CFrame.new(1, 0.5, 0)) * 
                        CFrame.Angles(
                            -2.0,
                            0,
                            1.2 + math.sin(time * 5 + 1.5) * 0.15
                        )
                end
                
                -- Legs bent sitting on ground - PROPERLY FIXED
                if motors.LeftHip then
                    if isR15 then
                        motors.LeftHip.C0 = CFrame.new(0, -0.5, 0) * 
                            CFrame.Angles(
                                1.5, -- Knees bent up
                                -0.2,
                                -0.3
                            )
                    else
                        motors.LeftHip.C0 = CFrame.new(-1, -1, 0) * 
                            CFrame.Angles(
                                1.2, -- Knees bent
                                0,
                                -0.5
                            )
                    end
                end
                if motors.RightHip then
                    if isR15 then
                        motors.RightHip.C0 = CFrame.new(0, -0.5, 0) * 
                            CFrame.Angles(
                                1.5, -- Knees bent up
                                0.2,
                                0.3
                            )
                    else
                        motors.RightHip.C0 = CFrame.new(1, -1, 0) * 
                            CFrame.Angles(
                                1.2, -- Knees bent
                                0,
                                0.5
                            )
                    end
                end
                
                -- Body hunched over deeply, rocking slightly
                if motors.Waist and isR15 then
                    motors.Waist.C0 = CFrame.new(0, 0.2, 0) * CFrame.Angles(
                        1.0 + math.sin(time * 4) * 0.1, -- Very hunched, rocking back and forth while sobbing
                        0,
                        math.sin(time * 3) * 0.05
                    )
                end
            end
        end
        
    elseif animType == "Crawler" then
        connection = RunService.Heartbeat:Connect(function(dt)
            time = time + dt
            
            -- Body leaning FORWARD like crawling on all fours
            -- Head looking up from hunched position
            if motors.Neck then
                motors.Neck.C0 = (isR15 and CFrame.new(0, 0.8, 0) or CFrame.new(0, 1, 0)) * 
                    CFrame.Angles(
                        -0.8 + math.sin(time * 4) * 0.2, -- Looking up from low position
                        math.cos(time * 3) * 0.3, -- Scanning left and right
                        0
                    )
            end
            
            if humanoid.MoveDirection.Magnitude > 0 then
                -- Arms reaching forward and pulling back (crawling motion)
                if motors.LeftShoulder then
                    motors.LeftShoulder.C0 = (isR15 and CFrame.new(-1, 0.5, 0) or CFrame.new(-1, 0.5, 0)) * 
                        CFrame.Angles(
                            -math.pi / 2 + math.sin(time * 8) * 0.7, -- Reaching down and forward
                            0,
                            -0.7 + math.cos(time * 8) * 0.3
                        )
                end
                if motors.RightShoulder then
                    motors.RightShoulder.C0 = (isR15 and CFrame.new(1, 0.5, 0) or CFrame.new(1, 0.5, 0)) * 
                        CFrame.Angles(
                            -math.pi / 2 + math.sin(time * 8 + math.pi) * 0.7,
                            0,
                            0.7 + math.cos(time * 8 + math.pi) * 0.3
                        )
                end
                
                -- Legs bent, moving in crawling pattern
                if motors.LeftHip then
                    motors.LeftHip.C0 = (isR15 and CFrame.new(0, -0.5, 0) or CFrame.new(-1, -1, 0)) * 
                        CFrame.Angles(
                            -0.3 + math.sin(time * 8) * 0.5, -- Bent knee crawling
                            0,
                            -0.4
                        )
                end
                if motors.RightHip then
                    motors.RightHip.C0 = (isR15 and CFrame.new(0, -0.5, 0) or CFrame.new(1, -1, 0)) * 
                        CFrame.Angles(
                            -0.3 + math.sin(time * 8 + math.pi) * 0.5,
                            0,
                            0.4
                        )
                end
            else
                -- Idle in crouched position
                if motors.LeftShoulder then
                    motors.LeftShoulder.C0 = (isR15 and CFrame.new(-1, 0.5, 0) or CFrame.new(-1, 0.5, 0)) * 
                        CFrame.Angles(
                            -math.pi / 3, -- Arms down supporting weight
                            0,
                            -0.5 + math.sin(time * 2) * 0.1
                        )
                end
                if motors.RightShoulder then
                    motors.RightShoulder.C0 = (isR15 and CFrame.new(1, 0.5, 0) or CFrame.new(1, 0.5, 0)) * 
                        CFrame.Angles(
                            -math.pi / 3,
                            0,
                            0.5 + math.sin(time * 2 + 1) * 0.1
                        )
                end
                
                if motors.LeftHip then
                    motors.LeftHip.C0 = (isR15 and CFrame.new(0, -0.5, 0) or CFrame.new(-1, -1, 0)) * 
                        CFrame.Angles(-0.4, 0, -0.3)
                end
                if motors.RightHip then
                    motors.RightHip.C0 = (isR15 and CFrame.new(0, -0.5, 0) or CFrame.new(1, -1, 0)) * 
                        CFrame.Angles(-0.4, 0, 0.3)
                end
            end
            
            -- Body hunched forward low
            if motors.Waist and isR15 then
                motors.Waist.C0 = CFrame.new(0, 0.2, 0) * CFrame.Angles(
                    0.7, -- Leaning far forward
                    math.sin(time * 2) * 0.1,
                    0
                )
            end
        end)
        
    elseif animType == "Glitchy" then
        local lastGlitch = 0
        local glitchCooldown = math.random(10, 20) / 10
        
        -- Store original C0 values
        local originals = {}
        for name, motor in pairs(motors) do
            if motor then
                originals[name] = motor.C0
            end
        end
        
        connection = RunService.Heartbeat:Connect(function(dt)
            time = time + dt
            lastGlitch = lastGlitch + dt
            
            -- Check if it's time to glitch
            if lastGlitch >= glitchCooldown then
                -- GLITCH MOMENT - brief twitch
                lastGlitch = 0
                glitchCooldown = math.random(10, 20) / 10
                
                spawn(function()
                    -- Apply glitch
                    for i = 1, 3 do -- 3 quick frames of glitch
                        local gX = (math.random() - 0.5) * 2
                        local gY = (math.random() - 0.5) * 2
                        local gZ = (math.random() - 0.5) * 2
                        
                        if motors.Neck then
                            motors.Neck.C0 = originals.Neck * CFrame.Angles(gX, gY, gZ)
                        end
                        
                        if motors.LeftShoulder then
                            motors.LeftShoulder.C0 = originals.LeftShoulder * CFrame.Angles(gX, gY, gZ)
                        end
                        if motors.RightShoulder then
                            motors.RightShoulder.C0 = originals.RightShoulder * CFrame.Angles(-gX, -gY, gZ)
                        end
                        
                        if motors.LeftHip then
                            motors.LeftHip.C0 = originals.LeftHip * CFrame.Angles(gX * 0.3, gY * 0.3, gZ * 0.3)
                        end
                        if motors.RightHip then
                            motors.RightHip.C0 = originals.RightHip * CFrame.Angles(-gX * 0.3, -gY * 0.3, -gZ * 0.3)
                        end
                        
                        if motors.Waist and isR15 then
                            motors.Waist.C0 = originals.Waist * CFrame.Angles(gX * 0.2, gY * 0.2, gZ * 0.2)
                        end
                        
                        wait(0.03)
                    end
                    
                    -- Reset to original
                    for name, motor in pairs(motors) do
                        if motor and originals[name] then
                            motor.C0 = originals[name]
                        end
                    end
                end)
            end
        end)
    end
end

-- Stop animation and reset
local function stopAnimation(character)
    if connection then
        connection:Disconnect()
        connection = nil
    end
    
    local isR15 = character:FindFirstChild("Humanoid") and character.Humanoid.RigType == Enum.HumanoidRigType.R15
    local motors = getMotors(character, isR15)
    resetMotors(motors)
end

-- Mobile drag functionality
local function makeDraggable(frame, dragArea)
    local dragging = false
    local dragStart = nil
    local startPos = nil
    
    -- Touch start
    dragArea.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = frame.Position
            
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)
    
    -- Touch moved
    dragArea.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            if dragging then
                local delta = input.Position - dragStart
                local newPos = UDim2.new(
                    startPos.X.Scale, 
                    startPos.X.Offset + delta.X,
                    startPos.Y.Scale, 
                    startPos.Y.Offset + delta.Y
                )
                
                -- Clamp to screen edges
                local absX = newPos.X.Offset
                local absY = newPos.Y.Offset
                local frameSize = frame.AbsoluteSize
                local screenSize = workspace.CurrentCamera.ViewportSize
                
                absX = math.max(0, math.min(screenSize.X - frameSize.X, absX))
                absY = math.max(0, math.min(screenSize.Y - frameSize.Y, absY))
                
                frame.Position = UDim2.new(0, absX, 0, absY)
            end
        end
    end)
    
    -- Also handle touch on mobile specifically
    if UserInputService.TouchEnabled then
        dragArea.TouchTap:Connect(function(touch, processed)
            if not processed then
                -- This helps with initial touch on mobile
            end
        end)
    end
end

-- Create GUI
local function createGUI()
    if player.PlayerGui:FindFirstChild("CreepyAnimGUI") then
        player.PlayerGui.CreepyAnimGUI:Destroy()
    end
    
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "CreepyAnimGUI"
    screenGui.ResetOnSpawn = false
    screenGui.Parent = player.PlayerGui
    
    -- IgnoreGuiInset for mobile (prevents overlap with camera controls)
    screenGui.IgnoreGuiInset = true
    
    local mainFrame = Instance.new("Frame")
    mainFrame.Size = UDim2.new(0, 260, 0, 490)
    mainFrame.Position = UDim2.new(1, -280, 0.5, -245)
    mainFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
    mainFrame.BorderSizePixel = 0
    mainFrame.Parent = screenGui
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = mainFrame
    
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -50, 0, 45)
    title.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
    title.BorderSizePixel = 0
    title.Font = Enum.Font.GothamBold
    title.Text = "🕷️ Creepy Animations"
    title.TextColor3 = Color3.fromRGB(255, 255, 255)
    title.TextSize = 18
    title.Parent = mainFrame
    
    -- Make title draggable
    makeDraggable(mainFrame, title)
    
    local titleCorner = Instance.new("UICorner")
    titleCorner.CornerRadius = UDim.new(0, 10)
    titleCorner.Parent = title
    
    -- Close button
    local closeButton = Instance.new("TextButton")
    closeButton.Size = UDim2.new(0, 40, 0, 40)
    closeButton.Position = UDim2.new(1, -42, 0, 2)
    closeButton.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
    closeButton.BorderSizePixel = 0
    closeButton.Font = Enum.Font.GothamBold
    closeButton.Text = "X"
    closeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    closeButton.TextSize = 20
    closeButton.Parent = mainFrame
    
    local closeBtnCorner = Instance.new("UICorner")
    closeBtnCorner.CornerRadius = UDim.new(0, 8)
    closeBtnCorner.Parent = closeButton
    
    -- Minimize/maximize functionality
    local isMinimized = false
    
    closeButton.MouseButton1Click:Connect(function()
        if isMinimized then
            -- Expand
            local tweenInfo = TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
            local goal = {Size = UDim2.new(0, 260, 0, 490)}
            local tween = TweenService:Create(mainFrame, tweenInfo, goal)
            tween:Play()
            container.Visible = true
            closeButton.Text = "X"
            isMinimized = false
        else
            -- Close completely - stop all animations
            if player.Character then
                stopAnimation(player.Character)
            end
            isActive = false
            currentAnim = "None"
            
            -- Destroy GUI
            screenGui:Destroy()
            print("Creepy animations stopped and GUI closed")
        end
    end)
    
    -- Also handle touch for close button
    closeButton.TouchTap:Connect(function()
        if isMinimized then
            -- Expand
            local tweenInfo = TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
            local goal = {Size = UDim2.new(0, 260, 0, 490)}
            local tween = TweenService:Create(mainFrame, tweenInfo, goal)
            tween:Play()
            container.Visible = true
            closeButton.Text = "X"
            isMinimized = false
        else
            -- Close completely - stop all animations
            if player.Character then
                stopAnimation(player.Character)
            end
            isActive = false
            currentAnim = "None"
            
            -- Destroy GUI
            screenGui:Destroy()
            print("Creepy animations stopped and GUI closed")
        end
    end)
    
    closeButton.MouseEnter:Connect(function()
        closeButton.BackgroundColor3 = Color3.fromRGB(220, 70, 70)
    end)
    
    closeButton.MouseLeave:Connect(function()
        closeButton.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
    end)
    
    -- Add minimize button
    local minimizeButton = Instance.new("TextButton")
    minimizeButton.Size = UDim2.new(0, 40, 0, 40)
    minimizeButton.Position = UDim2.new(1, -87, 0, 2)
    minimizeButton.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
    minimizeButton.BorderSizePixel = 0
    minimizeButton.Font = Enum.Font.GothamBold
    minimizeButton.Text = "_"
    minimizeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    minimizeButton.TextSize = 20
    minimizeButton.Parent = mainFrame
    
    local minBtnCorner = Instance.new("UICorner")
    minBtnCorner.CornerRadius = UDim.new(0, 8)
    minBtnCorner.Parent = minimizeButton
    
    minimizeButton.MouseButton1Click:Connect(function()
        if isMinimized then
            -- Expand
            local tweenInfo = TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
            local goal = {Size = UDim2.new(0, 260, 0, 490)}
            local tween = TweenService:Create(mainFrame, tweenInfo, goal)
            tween:Play()
            container.Visible = true
            minimizeButton.Text = "_"
            isMinimized = false
        else
            -- Minimize (animations keep running)
            local tweenInfo = TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
            local goal = {Size = UDim2.new(0, 260, 0, 45)}
            local tween = TweenService:Create(mainFrame, tweenInfo, goal)
            tween:Play()
            container.Visible = false
            minimizeButton.Text = "+"
            isMinimized = true
        end
    end)
    
    -- Also handle touch for minimize button
    minimizeButton.TouchTap:Connect(function()
        if isMinimized then
            -- Expand
            local tweenInfo = TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
            local goal = {Size = UDim2.new(0, 260, 0, 490)}
            local tween = TweenService:Create(mainFrame, tweenInfo, goal)
            tween:Play()
            container.Visible = true
            minimizeButton.Text = "_"
            isMinimized = false
        else
            -- Minimize (animations keep running)
            local tweenInfo = TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
            local goal = {Size = UDim2.new(0, 260, 0, 45)}
            local tween = TweenService:Create(mainFrame, tweenInfo, goal)
            tween:Play()
            container.Visible = false
            minimizeButton.Text = "+"
            isMinimized = true
        end
    end)
    
    minimizeButton.MouseEnter:Connect(function()
        minimizeButton.BackgroundColor3 = Color3.fromRGB(120, 120, 120)
    end)
    
    minimizeButton.MouseLeave:Connect(function()
        minimizeButton.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
    end)
    
    local container = Instance.new("ScrollingFrame")
    container.Size = UDim2.new(1, -20, 1, -65)
    container.Position = UDim2.new(0, 10, 0, 55)
    container.BackgroundTransparency = 1
    container.BorderSizePixel = 0
    container.ScrollBarThickness = 6
    container.CanvasSize = UDim2.new(0, 0, 0, 510)
    container.ScrollBarImageColor3 = Color3.fromRGB(100, 100, 100)
    container.AutomaticCanvasSize = Enum.AutomaticSize.Y
    container.Parent = mainFrame
    
    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 8)
    layout.Parent = container
    
    local animations = {"Twitchy", "Broken", "Spider", "Possessed", "Stalker", "Contortionist", "Jittery", "SCP-096", "Crawler", "Glitchy"}
    
    for _, animName in ipairs(animations) do
        local button = Instance.new("TextButton")
        button.Size = UDim2.new(1, -10, 0, 42)
        button.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
        button.BorderSizePixel = 0
        button.Font = Enum.Font.GothamSemibold
        button.Text = animName
        button.TextColor3 = Color3.fromRGB(255, 255, 255)
        button.TextSize = 15
        button.AutoButtonColor = false
        button.Parent = container
        
        local btnCorner = Instance.new("UICorner")
        btnCorner.CornerRadius = UDim.new(0, 6)
        btnCorner.Parent = button
        
        -- Mouse click
        button.MouseButton1Click:Connect(function()
            if currentAnim == animName and isActive then
                stopAnimation(player.Character)
                isActive = false
                currentAnim = "None"
                button.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
            else
                if player.Character then
                    stopAnimation(player.Character)
                end
                
                currentAnim = animName
                isActive = true
                
                for _, btn in ipairs(container:GetChildren()) do
                    if btn:IsA("TextButton") then
                        btn.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
                    end
                end
                
                button.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
                
                if player.Character then
                    applyAnimation(player.Character, animName)
                end
            end
        end)
        
        -- Touch tap for mobile
        button.TouchTap:Connect(function()
            if currentAnim == animName and isActive then
                stopAnimation(player.Character)
                isActive = false
                currentAnim = "None"
                button.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
            else
                if player.Character then
                    stopAnimation(player.Character)
                end
                
                currentAnim = animName
                isActive = true
                
                for _, btn in ipairs(container:GetChildren()) do
                    if btn:IsA("TextButton") then
                        btn.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
                    end
                end
                
                button.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
                
                if player.Character then
                    applyAnimation(player.Character, animName)
                end
            end
        end)
        
        button.MouseEnter:Connect(function()
            if currentAnim ~= animName or not isActive then
                button.BackgroundColor3 = Color3.fromRGB(65, 65, 65)
            end
        end)
        
        button.MouseLeave:Connect(function()
            if currentAnim ~= animName or not isActive then
                button.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
            elseif isActive and currentAnim == animName then
                button.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
            end
        end)
    end
end

player.CharacterAdded:Connect(function(character)
    wait(1)
    if isActive and currentAnim ~= "None" then
        applyAnimation(character, currentAnim)
    end
end)

createGUI()
print("Creepy Animation Controller v2 loaded with mobile support!")
