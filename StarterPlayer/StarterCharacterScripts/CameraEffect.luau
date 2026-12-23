local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local Player = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local Character = Player.Character or Player.CharacterAdded:Wait()
local Humanoid = Character:WaitForChild("Humanoid")
local RootPart = Character:WaitForChild("HumanoidRootPart")

--------------------------------------------------
-- SETTINGS
--------------------------------------------------

local WALK_BOB_SPEED = 9
local WALK_BOB_AMOUNT = 0.05

local BREATH_SPEED = 1.8
local BREATH_AMOUNT = 0.03

local SWAY_STRENGTH = 0.008
local SWAY_SMOOTHNESS = 10

local TILT_AMOUNT = 0.2

local LAND_SHAKE = 0.35

local NORMAL_FOV = 75
local RUN_FOV = 82

--------------------------------------------------
-- VARIABLES
--------------------------------------------------

local bobOffset = Vector3.zero
local swayOffset = Vector3.zero

local landOffset = Vector3.zero
local velocityOffset = Vector3.zero

local tilt = 0

local mouseDelta = Vector2.zero

local wasInAir = false
local lastYVelocity = 0

--------------------------------------------------
-- SHOW BODY IN FIRST PERSON
--------------------------------------------------

local function setupCharacter()
	for _, part in pairs(Character:GetDescendants()) do
		if part:IsA("BasePart") then
			part.LocalTransparencyModifier = 0
		end
	end
end

setupCharacter()

--------------------------------------------------
-- CAMERA SETUP
--------------------------------------------------

Player.CameraMode = Enum.CameraMode.LockFirstPerson
Camera.FieldOfView = NORMAL_FOV

--------------------------------------------------
-- MAIN LOOP
--------------------------------------------------

RunService.RenderStepped:Connect(function(dt)

	mouseDelta = UIS:GetMouseDelta()

	--------------------------------------------------
	-- SWAY
	--------------------------------------------------

	local targetSway = Vector3.new(
		-mouseDelta.X * SWAY_STRENGTH,
		mouseDelta.Y * SWAY_STRENGTH,
		0
	)

	swayOffset = swayOffset:Lerp(targetSway, dt * SWAY_SMOOTHNESS)

	--------------------------------------------------
	-- MOVEMENT DATA
	--------------------------------------------------

	local velocity = RootPart.AssemblyLinearVelocity
	local horizontalSpeed = Vector3.new(
		velocity.X,
		0,
		velocity.Z
	).Magnitude

	--------------------------------------------------
	-- BREATHING
	--------------------------------------------------

	local breath = Vector3.new(
		0,
		math.sin(time() * BREATH_SPEED) * BREATH_AMOUNT,
		0
	)

	--------------------------------------------------
	-- WALKING BOB
	--------------------------------------------------

	local moveMagnitude = Humanoid.MoveDirection.Magnitude

	if moveMagnitude > 0.1 and Humanoid.FloorMaterial ~= Enum.Material.Air then

		local bobX =
			math.cos(time() * WALK_BOB_SPEED) *
			WALK_BOB_AMOUNT * 0.5

		local bobY =
			math.abs(math.sin(time() * WALK_BOB_SPEED)) *
			WALK_BOB_AMOUNT

		bobOffset = bobOffset:Lerp(
			Vector3.new(bobX, bobY, 0),
			dt * 10
		)

	else

		bobOffset = bobOffset:Lerp(
			Vector3.zero,
			dt * 8
		)

	end

	--------------------------------------------------
	-- STRAFE TILT
	--------------------------------------------------

	local strafe =
		RootPart.CFrame.RightVector:Dot(
			Humanoid.MoveDirection
		)

	local targetTilt = -strafe * TILT_AMOUNT

	tilt += (targetTilt - tilt) * math.min(dt * 8,1)

	--------------------------------------------------
	-- MOVEMENT INERTIA
	--------------------------------------------------

	local relativeVelocity =
		RootPart.CFrame:VectorToObjectSpace(velocity)

	local targetVelocityOffset =
		Vector3.new(
			-relativeVelocity.X * 0.008,
			0,
			0
		)

	velocityOffset = velocityOffset:Lerp(
		targetVelocityOffset,
		dt * 5
	)

	--------------------------------------------------
	-- LANDING SHAKE
	--------------------------------------------------

	if Humanoid.FloorMaterial == Enum.Material.Air then
		wasInAir = true
	end

	if wasInAir
		and Humanoid.FloorMaterial ~= Enum.Material.Air then

		local fallSpeed = math.abs(lastYVelocity)

		if fallSpeed > 25 then

			landOffset = Vector3.new(
				0,
				-math.clamp(
					fallSpeed / 100,
					0,
					LAND_SHAKE
				),
				0
			)
		end

		wasInAir = false
	end

	lastYVelocity = velocity.Y

	landOffset = landOffset:Lerp(
		Vector3.zero,
		dt * 8
	)

	--------------------------------------------------
	-- DYNAMIC FOV
	--------------------------------------------------

	local targetFOV = NORMAL_FOV

	if horizontalSpeed > 18 then
		targetFOV = RUN_FOV
	end

	Camera.FieldOfView +=
		(targetFOV - Camera.FieldOfView)
		* math.min(dt * 5,1)

	--------------------------------------------------
	-- APPLY EFFECTS
	--------------------------------------------------

	local finalPos =
		bobOffset +
		breath +
		swayOffset +
		velocityOffset +
		landOffset

	Camera.CFrame =
		Camera.CFrame
		* CFrame.new(finalPos)
		* CFrame.Angles(
			math.rad(-swayOffset.Y * 25),
			math.rad(-swayOffset.X * 25),
			math.rad(tilt)
		)

end)
