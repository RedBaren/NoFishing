addon.name      = 'nofishing';
addon.author    = 'Redbaren';
addon.version   = '1.2';
addon.desc      = 'Blocks fishing music so zone BGM keeps playing.';

require('common');
local chat = require('chat');

local nofishing = {
    zoneBgm = 0,
    zoneMusic = {},
    injectUntil = 0,
    lastInject = 0,
};

-- Re-inject cadence. Wall-clock based so 30fps, 60fps, and uncapped
-- players all get identical timing.
local INJECT_WINDOW   = 1.0;    -- total duration after cast to keep overriding
local INJECT_INTERVAL = 0.167;  -- seconds between re-injects

local settingsPath = string.format('%s/config/addons/%s/zonemusic.lua',
    AshitaCore:GetInstallPath(), addon.name);

-- Load saved zone BGM data
local function loadSettings()
    local f = io.open(settingsPath, 'r');
    if (f ~= nil) then
        local content = f:read('*all');
        f:close();
        local fn = loadstring('return ' .. content);
        if (fn) then
            nofishing.zoneMusic = fn() or {};
        end
    end
end

-- Save zone BGM data
local function saveSettings()
    local dir = string.format('%s/config/addons/%s',
        AshitaCore:GetInstallPath(), addon.name);
    ashita.fs.create_dir(dir);
    local f = io.open(settingsPath, 'w');
    if (f ~= nil) then
        f:write('{\n');
        for k, v in pairs(nofishing.zoneMusic) do
            f:write(string.format('    [%d] = %d,\n', k, v));
        end
        f:write('}\n');
        f:close();
    end
end

-- Inject a 0x5F music update packet
-- Music type 7 = Fishing channel
local function setFishingMusic(songId)
    local packet = struct.pack('IHH', 0x045F, 7, songId):totable();
    AshitaCore:GetPacketManager():AddIncomingPacket(0x5F, packet);
end

-- Try to apply saved BGM for current zone
local function applySavedBgm()
    local zoneId = AshitaCore:GetMemoryManager():GetParty():GetMemberZone(0);
    if (zoneId > 0 and nofishing.zoneMusic[zoneId]) then
        nofishing.zoneBgm = nofishing.zoneMusic[zoneId];
        setFishingMusic(nofishing.zoneBgm);
        return true;
    end
    return false;
end

-- Capture zone BGM and pre-set fishing music slot
ashita.events.register('packet_in', 'packet_in_cb', function (e)
    if (e.id == 0x0A) then
        nofishing.zoneBgm = struct.unpack('H', e.data, 0x56 + 1);
        if (nofishing.zoneBgm > 0) then
            local zoneId = AshitaCore:GetMemoryManager():GetParty():GetMemberZone(0);
            if (zoneId > 0) then
                nofishing.zoneMusic[zoneId] = nofishing.zoneBgm;
                saveSettings();
            end
            setFishingMusic(nofishing.zoneBgm);
        end
    end
end);

-- On fishing cast, start a short override window
ashita.events.register('packet_out', 'packet_out_cb', function (e)
    if (e.id == 0x110 and nofishing.zoneBgm > 0) then
        setFishingMusic(nofishing.zoneBgm);
        nofishing.lastInject = os.clock();
        nofishing.injectUntil = os.clock() + INJECT_WINDOW;
    end
end);

-- Keep overriding channel 7 for a short window after the cast.
ashita.events.register('d3d_present', 'present_cb', function ()
    local now = os.clock();
    if (now < nofishing.injectUntil and now - nofishing.lastInject >= INJECT_INTERVAL) then
        if (nofishing.zoneBgm > 0) then
            setFishingMusic(nofishing.zoneBgm);
            nofishing.lastInject = now;
        end
    end
end);

-- Commands
ashita.events.register('command', 'command_cb', function (e)
    local args = e.command:args();
    if (#args == 0 or args[1] ~= '/nofishing') then
        return;
    end
    e.blocked = true;

    local zoneId = AshitaCore:GetMemoryManager():GetParty():GetMemberZone(0);
    local zoneName = AshitaCore:GetResourceManager():GetString('zones.names', zoneId) or 'Unknown';
    print(chat.header(addon.name):append(chat.message(string.format('Zone: %s (%d) | BGM: %d', zoneName, zoneId, nofishing.zoneBgm))));
end);

-- On load, apply saved BGM for current zone
loadSettings();
if (applySavedBgm()) then
    print(chat.header(addon.name):append(chat.success(string.format('Loaded. BGM: %d (from saved data)', nofishing.zoneBgm))));
else
    print(chat.header(addon.name):append(chat.success('Loaded. Zone to capture BGM.')));
end
