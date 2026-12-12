-- ============================================================
-- Core/Migrations.lua
-- Versioned migrations for SavedVariables. Each migration runs
-- once and bumps the version. Idempotent by design.
-- ============================================================
local _, GW = ...

local CURRENT_VERSION = 2

GW.Migrations = GW.Migrations or {}

--- Run all pending migrations on the character DB.
function GW.Migrations.Run(db)
    if type(db) ~= "table" then return end

    local v = tonumber(db.version) or 0

    -- v0 -> v1: split old flat GoldWatchDB into GoldWatchCharDB
    -- (handled by WoW: SavedVariablesPerCharacter was introduced in v1)
    if v < 1 then
        db.version = 1
        v = 1
    end

    -- v1 -> v2: ensure new fields exist and drop stale ones
    if v < 2 then
        -- Migrate legacy "hyperspawnAlerts" array into per-alert structure
        if type(db.hyperspawnAlerts) == "table" then
            for i, alert in ipairs(db.hyperspawnAlerts) do
                if type(alert) == "number" then
                    -- legacy: just a percentage number
                    db.hyperspawnAlerts[i] = {
                        time = time(),
                        percentage = alert,
                        gph = 0,
                    }
                end
            end
        end

        -- Ensure goal table exists with all fields
        if type(db.goal) ~= "table" then
            db.goal = { target = 0, progress = 0, startMoney = 0, isActive = false }
        end

        -- Remove deprecated top-level keys that we no longer use
        db.crossVersionData  = nil
        db.globalZoneData    = nil
        db.globalHistoricalGPH = nil
        db._migrated         = nil

        db.version = 2
    end
end

function GW.Migrations.CurrentVersion()
    return CURRENT_VERSION
end