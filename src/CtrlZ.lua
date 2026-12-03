-- CtrlZ: put the car back on the track.
-- The app stays loaded while Assetto Corsa is running (LAZY = NONE), so the
-- per-car storage is created and swapped at runtime instead of once at load.

local DEFAULT_SPEED = 50
local MAX_SPEED = 150
local DEFAULT_GEAR = 1
local MIN_GEAR = -1
local MAX_GEAR = 4
local AUTHOR_URL = 'https://github.com/zeroGrip'

-- CSP uses -1 for reverse, 0 for neutral and positive values for forward gears.
local gearLabels = { [-1] = 'R', [0] = 'N', [1] = '1', [2] = '2', [3] = '3', [4] = '4' }

local recoverBtn = ac.ControlButton('__APP_CTRLZ_RECOVER')

local fallbackCfg = { speed = DEFAULT_SPEED, gear = DEFAULT_GEAR }
local cfg = fallbackCfg
local cfgCarId

-- The teleport resets the gearbox to neutral on the next physics step, so the
-- requested gear is engaged again shortly after the car has been placed.
local pendingGear
local pendingGearTimer = 0

local function clampGear(value)
    value = math.floor(tonumber(value) or DEFAULT_GEAR)
    if value < MIN_GEAR then return MIN_GEAR end
    if value > MAX_GEAR then return MAX_GEAR end
    return value
end

local function clampSpeed(value)
    value = tonumber(value) or DEFAULT_SPEED
    if value < 0 then return 0 end
    if value > MAX_SPEED then return MAX_SPEED end
    return value
end

-- Returns the storage for the current car. `ac.getCarID(0)` is empty in the
-- main menu and changes when the player switches cars.
local function settings()
    local carId = ac.getCarID(0)
    if not carId or carId == '' then
        cfgCarId = nil
        cfg = fallbackCfg
        return cfg
    end

    if carId ~= cfgCarId then
        cfgCarId = carId
        cfg = ac.storage({
            speed = DEFAULT_SPEED,
            gear = DEFAULT_GEAR,
        }, 'car_' .. carId)
        cfg.speed = clampSpeed(cfg.speed)
        cfg.gear = clampGear(cfg.gear)
    end

    return cfg
end

local function recoverCar()
    if not physics.allowed() then
        ac.setSystemMessage('CtrlZ', 'Recovery is not available in this session.')
        return
    end
    if not ac.isCarResetAllowed() then
        ac.setSystemMessage('CtrlZ', 'Car reset is not allowed in this session.')
        return
    end

    local car = ac.getCar(0)
    if not car then
        ac.setSystemMessage('CtrlZ', 'No car to recover.')
        return
    end

    local progress = ac.worldCoordinateToTrackProgress(car.position)
    if progress < 0 then
        ac.setSystemMessage('CtrlZ', 'No AI spline on this track.')
        return
    end

    local pos = ac.trackProgressToWorldCoordinate(progress)
    local nextPos = ac.trackProgressToWorldCoordinate((progress + 0.001) % 1)
    local dir = nextPos - pos
    if dir:length() < 0.001 then
        ac.setSystemMessage('CtrlZ', 'Could not determine the track direction.')
        return
    end
    dir:normalize()

    local cfg = settings()
    local gear = clampGear(cfg.gear)

    -- setCarPosition takes the direction opposite to where the car should look:
    -- passing the travel direction here makes the car spawn rear-first.
    physics.setCarPosition(0, pos, vec3(-dir.x, -dir.y, -dir.z))
    local speed = clampSpeed(cfg.speed) / 3.6
    if gear < 0 then speed = -speed end
    physics.setCarVelocity(0, dir * speed)
    physics.engageGear(0, gear)

    pendingGear = gear
    pendingGearTimer = 0.1
end

function script.update(dt)
    settings()

    if pendingGear then
        pendingGearTimer = pendingGearTimer - (dt or 1 / 60)
        if pendingGearTimer <= 0 then
            if ac.getCar(0) then physics.engageGear(0, pendingGear) end
            pendingGear = nil
        end
    end

    if recoverBtn:pressed() then recoverCar() end
end

function script.windowMain()
    local cfg = settings()

    -- Labels sit to the left of their controls so every widget can stretch to
    -- the right edge of the window instead of being followed by a label.
    ui.alignTextToFramePadding()
    ui.text('Key:')
    ui.sameLine()
    recoverBtn:control(vec2(ui.availableSpaceX(), 22), nil, 'Not set')

    ui.alignTextToFramePadding()
    ui.text('Gear:')
    ui.sameLine()
    ui.setNextItemWidth(ui.availableSpaceX())
    -- `##gear` keeps the combo ID stable without drawing a second label.
    ui.combo('##gear', gearLabels[clampGear(cfg.gear)], function()
        for gear = MIN_GEAR, MAX_GEAR do
            if ui.selectable(gearLabels[gear], clampGear(cfg.gear) == gear) then
                cfg.gear = gear
            end
        end
    end)

    ui.setNextItemWidth(ui.availableSpaceX())
    cfg.speed = ui.slider('##speed', clampSpeed(cfg.speed), 0, MAX_SPEED, 'Speed: %.0f km/h')

    local footer = 'by ZeroGrip'
    local footerSize = ui.measureText(footer)
    -- Leave some air between the link and the bottom edge of the window.
    ui.setCursor(vec2(ui.getCursorX() + ui.availableSpaceX() - footerSize.x, ui.windowHeight() - footerSize.y - 12))
    if ui.textHyperlink(footer) then os.openURL(AUTHOR_URL) end
end
