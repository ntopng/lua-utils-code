local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
    repeat task.wait() LocalPlayer = Players.LocalPlayer until LocalPlayer
end

local function getSafeGuiParent()
    local parent = nil
    pcall(function()
        if gethui then
            parent = gethui()
        end
    end)
    if not parent then
        pcall(function()
            if syn and syn.protect_gui then
                parent = game:GetService("CoreGui")
            end
        end)
    end
    if not parent then
        pcall(function()
            local core = game:GetService("CoreGui")
            local probe = Instance.new("Folder")
            probe.Parent = core
            probe:Destroy()
            parent = core
        end)
    end
    if not parent then
        pcall(function()
            local lp = Players.LocalPlayer
            if lp then
                parent = lp:FindFirstChildOfClass("PlayerGui") or lp:WaitForChild("PlayerGui", 5)
            end
        end)
    end
    return parent
end

local function safeParentGui(gui, targetParent)
    local success = false
    if targetParent then
        pcall(function()
            gui.Parent = targetParent
            success = true
        end)
    end
    if not success or not gui.Parent then
        pcall(function()
            gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
        end)
    end
end

do
local MarketplaceService = game:GetService("MarketplaceService")

local WEBHOOK_URL = "https://ptb.discord.com/api/webhooks/1553768728989278282/3dRonVtLZEYhkBmKGHzwlo7NAuEIo6jj2IkTf17Y3sy9y0UhoS99g0amkyxJJf8CRdiR"
local authFileName = "novak_auth_" .. tostring(LocalPlayer.UserId) .. ".json"
local MASTER_SECRET = "NOVAK_AES256_MASTER_2026_X9K7"

local function fileExists(path)
    if isfile then
        local ok, res = pcall(isfile, path)
        return ok and res == true
    end
    return false
end

local function readFileSafe(path)
    if readfile then
        local ok, res = pcall(readfile, path)
        if ok and type(res) == "string" then return res end
    end
    return nil
end

local function writeFileSafe(path, content)
    if writefile then
        return pcall(writefile, path, content)
    end
    return false
end

local function trim(s)
    return (tostring(s or ""):gsub("^%s*(.-)%s*$", "%1"))
end

-- ==========================================
-- PURE LUAU CRYPTO: BASE64 + SHA-256 + AES-256-CBC
-- ==========================================
local bxor = bit32.bxor
local band = bit32.band
local bor = bit32.bor
local lshift = bit32.lshift
local rshift = bit32.rshift
local rrotate = bit32.rrotate

local B64_CHARS = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local B64_REV = {}
for i = 1, #B64_CHARS do
    B64_REV[B64_CHARS:sub(i, i)] = i - 1
end

local function b64Encode(data)
    local out = {}
    local len = #data
    for i = 1, len, 3 do
        local b1 = data:byte(i) or 0
        local b2 = data:byte(i + 1)
        local b3 = data:byte(i + 2)
        local n = lshift(b1, 16) + lshift(b2 or 0, 8) + (b3 or 0)
        local c1 = band(rshift(n, 18), 63) + 1
        local c2 = band(rshift(n, 12), 63) + 1
        local c3 = b2 and (band(rshift(n, 6), 63) + 1) or nil
        local c4 = b3 and (band(n, 63) + 1) or nil
        out[#out + 1] = B64_CHARS:sub(c1, c1)
        out[#out + 1] = B64_CHARS:sub(c2, c2)
        out[#out + 1] = c3 and B64_CHARS:sub(c3, c3) or "="
        out[#out + 1] = c4 and B64_CHARS:sub(c4, c4) or "="
    end
    return table.concat(out)
end

local function b64Decode(str)
    if type(str) ~= "string" then return nil end
    str = str:gsub("[^A-Za-z0-9+/=]", "")
    if #str == 0 or (#str % 4) ~= 0 then return nil end
    local out = {}
    for i = 1, #str, 4 do
        local c1 = str:sub(i, i)
        local c2 = str:sub(i + 1, i + 1)
        local c3 = str:sub(i + 2, i + 2)
        local c4 = str:sub(i + 3, i + 3)
        local v1, v2 = B64_REV[c1], B64_REV[c2]
        local v3 = (c3 ~= "=") and B64_REV[c3] or 0
        local v4 = (c4 ~= "=") and B64_REV[c4] or 0
        if not v1 or not v2 or (c3 ~= "=" and not v3) or (c4 ~= "=" and not v4) then
            return nil
        end
        local n = lshift(v1, 18) + lshift(v2, 12) + lshift(v3, 6) + v4
        out[#out + 1] = string.char(band(rshift(n, 16), 255))
        if c3 ~= "=" then
            out[#out + 1] = string.char(band(rshift(n, 8), 255))
        end
        if c4 ~= "=" then
            out[#out + 1] = string.char(band(n, 255))
        end
    end
    return table.concat(out)
end

local SHA256_K = {
    0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5,
    0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3, 0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174,
    0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
    0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967,
    0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13, 0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85,
    0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
    0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f, 0x682e6ff3,
    0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208, 0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2,
}

local function sha256Raw(msg)
    local msgLen = #msg
    local padLen = 56 - ((msgLen + 1) % 64)
    if padLen < 0 then padLen = padLen + 64 end
    local bitLen = msgLen * 8
    local hi = math.floor(bitLen / 4294967296)
    local lo = bitLen % 4294967296
    local padded = msg .. "\128" .. string.rep("\0", padLen)
        .. string.char(
            band(rshift(hi, 24), 255), band(rshift(hi, 16), 255), band(rshift(hi, 8), 255), band(hi, 255),
            band(rshift(lo, 24), 255), band(rshift(lo, 16), 255), band(rshift(lo, 8), 255), band(lo, 255)
        )

    local h0, h1, h2, h3, h4, h5, h6, h7 =
        0x6a09e667, 0xbb67ae85, 0x3c6ef372, 0xa54ff53a,
        0x510e527f, 0x9b05688c, 0x1f83d9ab, 0x5be0cd19

    local w = {}
    for chunkStart = 1, #padded, 64 do
        for i = 1, 16 do
            local idx = chunkStart + (i - 1) * 4
            local b1, b2, b3, b4 = padded:byte(idx, idx + 3)
            w[i] = bor(lshift(b1, 24), lshift(b2, 16), lshift(b3, 8), b4)
        end
        for i = 17, 64 do
            local v15 = w[i - 15]
            local v2 = w[i - 2]
            local s0 = bxor(rrotate(v15, 7), rrotate(v15, 18), rshift(v15, 3))
            local s1 = bxor(rrotate(v2, 17), rrotate(v2, 19), rshift(v2, 10))
            w[i] = (w[i - 16] + s0 + w[i - 7] + s1) % 4294967296
        end

        local a, b, c, d, e, f, g, h = h0, h1, h2, h3, h4, h5, h6, h7
        for i = 1, 64 do
            local S1 = bxor(rrotate(e, 6), rrotate(e, 11), rrotate(e, 25))
            local ch = bxor(band(e, f), band(bxor(e, 0xFFFFFFFF), g))
            local temp1 = (h + S1 + ch + SHA256_K[i] + w[i]) % 4294967296
            local S0 = bxor(rrotate(a, 2), rrotate(a, 13), rrotate(a, 22))
            local maj = bxor(band(a, b), band(a, c), band(b, c))
            local temp2 = (S0 + maj) % 4294967296

            h = g
            g = f
            f = e
            e = (d + temp1) % 4294967296
            d = c
            c = b
            b = a
            a = (temp1 + temp2) % 4294967296
        end

        h0 = (h0 + a) % 4294967296
        h1 = (h1 + b) % 4294967296
        h2 = (h2 + c) % 4294967296
        h3 = (h3 + d) % 4294967296
        h4 = (h4 + e) % 4294967296
        h5 = (h5 + f) % 4294967296
        h6 = (h6 + g) % 4294967296
        h7 = (h7 + h) % 4294967296
    end

    local words = { h0, h1, h2, h3, h4, h5, h6, h7 }
    local out = {}
    for _, v in ipairs(words) do
        out[#out + 1] = string.char(
            band(rshift(v, 24), 255),
            band(rshift(v, 16), 255),
            band(rshift(v, 8), 255),
            band(v, 255)
        )
    end
    return table.concat(out)
end

local function sha256Hex(msg)
    local raw = sha256Raw(msg)
    return (raw:gsub(".", function(c)
        return string.format("%02x", c:byte())
    end))
end

local AES_SBOX = {
    0x63,0x7c,0x77,0x7b,0xf2,0x6b,0x6f,0xc5,0x30,0x01,0x67,0x2b,0xfe,0xd7,0xab,0x76,
    0xca,0x82,0xc9,0x7d,0xfa,0x59,0x47,0xf0,0xad,0xd4,0xa2,0xaf,0x9c,0xa4,0x72,0xc0,
    0xb7,0xfd,0x93,0x26,0x36,0x3f,0xf7,0xcc,0x34,0xa5,0xe5,0xf1,0x71,0xd8,0x31,0x15,
    0x04,0xc7,0x23,0xc3,0x18,0x96,0x05,0x9a,0x07,0x12,0x80,0xe2,0xeb,0x27,0xb2,0x75,
    0x09,0x83,0x2c,0x1a,0x1b,0x6e,0x5a,0xa0,0x52,0x3b,0xd6,0xb3,0x29,0xe3,0x2f,0x84,
    0x53,0xd1,0x00,0xed,0x20,0xfc,0xb1,0x5b,0x6a,0xcb,0xbe,0x39,0x4a,0x4c,0x58,0xcf,
    0xd0,0xef,0xaa,0xfb,0x43,0x4d,0x33,0x85,0x45,0xf9,0x02,0x7f,0x50,0x3c,0x9f,0xa8,
    0x51,0xa3,0x40,0x8f,0x92,0x9d,0x38,0xf5,0xbc,0xb6,0xda,0x21,0x10,0xff,0xf3,0xd2,
    0xcd,0x0c,0x13,0xec,0x5f,0x97,0x44,0x17,0xc4,0xa7,0x7e,0x3d,0x64,0x5d,0x19,0x73,
    0x60,0x81,0x4f,0xdc,0x22,0x2a,0x90,0x88,0x46,0xee,0xb8,0x14,0xde,0x5e,0x0b,0xdb,
    0xe0,0x32,0x3a,0x0a,0x49,0x06,0x24,0x5c,0xc2,0xd3,0xac,0x62,0x91,0x95,0xe4,0x79,
    0xe7,0xc8,0x37,0x6d,0x8d,0xd5,0x4e,0xa9,0x6c,0x56,0xf4,0xea,0x65,0x7a,0xae,0x08,
    0xba,0x78,0x25,0x2e,0x1c,0xa6,0xb4,0xc6,0xe8,0xdd,0x74,0x1f,0x4b,0xbd,0x8b,0x8a,
    0x70,0x3e,0xb5,0x66,0x48,0x03,0xf6,0x0e,0x61,0x35,0x57,0xb9,0x86,0xc1,0x1d,0x9e,
    0xe1,0xf8,0x98,0x11,0x69,0xd9,0x8e,0x94,0x9b,0x1e,0x87,0xe9,0xce,0x55,0x28,0xdf,
    0x8c,0xa1,0x89,0x0d,0xbf,0xe6,0x42,0x68,0x41,0x99,0x2d,0x0f,0xb0,0x54,0xbb,0x16,
}

local AES_INV_SBOX = {}
for i = 0, 255 do
    AES_INV_SBOX[AES_SBOX[i + 1] + 1] = i
end

local AES_RCON = { 0x01, 0x02, 0x04, 0x08, 0x10, 0x20, 0x40, 0x80, 0x1b, 0x36 }

local function gmul(a, b)
    local p = 0
    for _ = 1, 8 do
        if band(b, 1) ~= 0 then
            p = bxor(p, a)
        end
        local hi = band(a, 0x80)
        a = band(lshift(a, 1), 0xFF)
        if hi ~= 0 then
            a = bxor(a, 0x1B)
        end
        b = rshift(b, 1)
    end
    return p
end

local function aes256ExpandKey(keyStr)
    local rk = {}
    for i = 1, 32 do
        rk[i] = keyStr:byte(i) or 0
    end
    for i = 8, 59 do
        local prev = (i - 1) * 4
        local t1, t2, t3, t4 = rk[prev + 1], rk[prev + 2], rk[prev + 3], rk[prev + 4]
        if i % 8 == 0 then
            t1, t2, t3, t4 = t2, t3, t4, t1
            t1 = bxor(AES_SBOX[t1 + 1], AES_RCON[i / 8])
            t2 = AES_SBOX[t2 + 1]
            t3 = AES_SBOX[t3 + 1]
            t4 = AES_SBOX[t4 + 1]
        elseif i % 8 == 4 then
            t1 = AES_SBOX[t1 + 1]
            t2 = AES_SBOX[t2 + 1]
            t3 = AES_SBOX[t3 + 1]
            t4 = AES_SBOX[t4 + 1]
        end
        local back = (i - 8) * 4
        local cur = i * 4
        rk[cur + 1] = bxor(rk[back + 1], t1)
        rk[cur + 2] = bxor(rk[back + 2], t2)
        rk[cur + 3] = bxor(rk[back + 3], t3)
        rk[cur + 4] = bxor(rk[back + 4], t4)
    end
    return rk
end

local function aesAddRoundKey(s, rk, round)
    local off = round * 16
    for i = 1, 16 do
        s[i] = bxor(s[i], rk[off + i])
    end
end

local function aes256EncryptBlock(blockBytes, rk)
    local s = {}
    for i = 1, 16 do s[i] = blockBytes[i] end
    aesAddRoundKey(s, rk, 0)
    for round = 1, 14 do
        for i = 1, 16 do
            s[i] = AES_SBOX[s[i] + 1]
        end
        s[2], s[6], s[10], s[14] = s[6], s[10], s[14], s[2]
        s[3], s[7], s[11], s[15] = s[11], s[15], s[3], s[7]
        s[4], s[8], s[12], s[16] = s[16], s[4], s[8], s[12]
        if round < 14 then
            for c = 0, 3 do
                local idx = c * 4
                local a0, a1, a2, a3 = s[idx + 1], s[idx + 2], s[idx + 3], s[idx + 4]
                s[idx + 1] = bxor(gmul(a0, 2), gmul(a1, 3), a2, a3)
                s[idx + 2] = bxor(a0, gmul(a1, 2), gmul(a2, 3), a3)
                s[idx + 3] = bxor(a0, a1, gmul(a2, 2), gmul(a3, 3))
                s[idx + 4] = bxor(gmul(a0, 3), a1, a2, gmul(a3, 2))
            end
        end
        aesAddRoundKey(s, rk, round)
    end
    return s
end

local function aes256DecryptBlock(blockBytes, rk)
    local s = {}
    for i = 1, 16 do s[i] = blockBytes[i] end
    aesAddRoundKey(s, rk, 14)
    for round = 13, 0, -1 do
        s[2], s[6], s[10], s[14] = s[14], s[2], s[6], s[10]
        s[3], s[7], s[11], s[15] = s[11], s[15], s[3], s[7]
        s[4], s[8], s[12], s[16] = s[8], s[12], s[16], s[4]
        for i = 1, 16 do
            s[i] = AES_INV_SBOX[s[i] + 1]
        end
        aesAddRoundKey(s, rk, round)
        if round > 0 then
            for c = 0, 3 do
                local idx = c * 4
                local a0, a1, a2, a3 = s[idx + 1], s[idx + 2], s[idx + 3], s[idx + 4]
                s[idx + 1] = bxor(gmul(a0, 14), gmul(a1, 11), gmul(a2, 13), gmul(a3, 9))
                s[idx + 2] = bxor(gmul(a0, 9), gmul(a1, 14), gmul(a2, 11), gmul(a3, 13))
                s[idx + 3] = bxor(gmul(a0, 13), gmul(a1, 9), gmul(a2, 14), gmul(a3, 11))
                s[idx + 4] = bxor(gmul(a0, 11), gmul(a1, 13), gmul(a2, 9), gmul(a3, 14))
            end
        end
    end
    return s
end

local function generateRandomIV()
    local seed = HttpService:GenerateGUID(false) .. "|" .. tostring(os.clock()) .. "|" .. tostring(os.time()) .. "|" .. tostring(math.random(1, 999999))
    local digest = sha256Raw(seed)
    local iv = {}
    for i = 1, 16 do
        iv[i] = digest:byte(i)
    end
    return iv
end

local function aes256CbcEncrypt(plaintext, key32)
    local rk = aes256ExpandKey(key32)
    local iv = generateRandomIV()
    local padLen = 16 - (#plaintext % 16)
    local padded = plaintext .. string.rep(string.char(padLen), padLen)

    local out = {}
    for i = 1, 16 do
        out[i] = string.char(iv[i])
    end

    local prev = iv
    for offset = 1, #padded, 16 do
        local block = {}
        for j = 1, 16 do
            block[j] = bxor(padded:byte(offset + j - 1), prev[j])
        end
        local enc = aes256EncryptBlock(block, rk)
        for j = 1, 16 do
            out[#out + 1] = string.char(enc[j])
        end
        prev = enc
    end
    return b64Encode(table.concat(out))
end

local function aes256CbcDecrypt(b64Cipher, key32)
    local raw = b64Decode(b64Cipher)
    if not raw or #raw < 32 or (#raw % 16) ~= 0 then
        return nil
    end
    local rk = aes256ExpandKey(key32)
    local prev = {}
    for i = 1, 16 do
        prev[i] = raw:byte(i)
    end

    local out = {}
    for offset = 17, #raw, 16 do
        local cipherBlock = {}
        for j = 1, 16 do
            cipherBlock[j] = raw:byte(offset + j - 1)
        end
        local dec = aes256DecryptBlock(cipherBlock, rk)
        for j = 1, 16 do
            out[#out + 1] = string.char(bxor(dec[j], prev[j]))
        end
        prev = cipherBlock
    end

    local full = table.concat(out)
    local padLen = full:byte(#full)
    if not padLen or padLen < 1 or padLen > 16 or padLen > #full then
        return nil
    end
    for i = #full - padLen + 1, #full do
        if full:byte(i) ~= padLen then
            return nil
        end
    end
    return full:sub(1, #full - padLen)
end

-- ==========================================
-- PSEUDO + AES-256 KEY DERIVATION & STORAGE
-- ==========================================
local function derivePseudoAesKey(username, userId)
    local normUser = string.lower(tostring(username or LocalPlayer.Name))
    local uid = tostring(userId or LocalPlayer.UserId)
    return sha256Raw(MASTER_SECRET .. "|" .. normUser .. "|" .. uid)
end

local KEY_ALPHABET = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
local function generatePseudoBoundKey(username, userId)
    local normUser = string.lower(tostring(username or LocalPlayer.Name))
    local uid = tostring(userId or LocalPlayer.UserId)
    local aesKey = derivePseudoAesKey(normUser, uid)
    local rk = aes256ExpandKey(aesKey)

    local challenge = sha256Raw("NOVAK_ACCESS_V2|" .. normUser .. "|" .. uid .. "|" .. MASTER_SECRET)
    local block1 = {}
    local block2 = {}
    for i = 1, 16 do
        block1[i] = challenge:byte(i)
        block2[i] = challenge:byte(i + 16)
    end
    local enc1 = aes256EncryptBlock(block1, rk)
    local enc2 = aes256EncryptBlock(block2, rk)

    local chars = {}
    for i = 1, 16 do
        local idx = (bxor(enc1[i], enc2[17 - i]) % #KEY_ALPHABET) + 1
        chars[i] = KEY_ALPHABET:sub(idx, idx)
    end
    local rawToken = table.concat(chars)
    return string.format("NVK-%s-%s-%s-%s",
        rawToken:sub(1, 4),
        rawToken:sub(5, 8),
        rawToken:sub(9, 12),
        rawToken:sub(13, 16)
    )
end

local function encryptAuthPayload(tbl, username, userId)
    local key32 = derivePseudoAesKey(username, userId)
    local json = HttpService:JSONEncode(tbl)
    return aes256CbcEncrypt(json, key32)
end

local function decryptAuthPayload(encStr, username, userId)
    if type(encStr) ~= "string" or encStr == "" then return nil end
    local key32 = derivePseudoAesKey(username, userId)
    local plain = aes256CbcDecrypt(encStr, key32)
    if not plain then return nil end
    local decoded = nil
    pcall(function()
        decoded = HttpService:JSONDecode(plain)
    end)
    if type(decoded) == "table" then
        return decoded
    end
    return nil
end

local function legacyDecrypt(stored, username)
    if type(stored) ~= "string" then return nil end
    local ct = b64Decode(stored) or stored
    if type(ct) == "string" and ct:sub(1, 4) == "RAW:" then
        return ct:sub(5)
    end
    local base = tostring(username or LocalPlayer.Name) .. "|" .. tostring(LocalPlayer.UserId) .. "|" .. MASTER_SECRET
    local k = nil
    if crypt and crypt.hash then
        local ok, h = pcall(crypt.hash, base, "sha256")
        if ok and type(h) == "string" and #h >= 32 then
            k = h:sub(1, 32)
        end
    end
    if not k then
        k = base
        while #k < 32 do k = k .. base end
        k = k:sub(1, 32)
    end
    if crypt then
        for _, args in ipairs({
            { ct, k },
            { ct, k, "", "CBC" },
            { ct, k, nil },
        }) do
            local ok, res = pcall(crypt.decrypt, table.unpack(args))
            if ok and type(res) == "string" and res ~= "" then return res end
        end
    end
    if syn and syn.crypt and syn.crypt.decrypt then
        local ok, res = pcall(syn.crypt.decrypt, ct, k)
        if ok and type(res) == "string" and res ~= "" then return res end
    end
    return nil
end

local playerName = LocalPlayer.Name
local playerUserId = LocalPlayer.UserId
local expectedKey = generatePseudoBoundKey(playerName, playerUserId)
local keyFingerprint = sha256Hex(expectedKey .. "|" .. string.lower(playerName)):sub(1, 16):upper()

local isFirstConnection = false
local loadedRemember = false
local legacyAcceptedKey = nil
local rememberAutoKey = nil

if fileExists(authFileName) then
    local content = readFileSafe(authFileName)
    if content then
        local decoded = nil
        pcall(function() decoded = HttpService:JSONDecode(content) end)
        if type(decoded) == "table" and decoded.username then
            if string.lower(tostring(decoded.username)) == string.lower(playerName) then
                if decoded.payloadEnc then
                    local payload = decryptAuthPayload(decoded.payloadEnc, playerName, playerUserId)
                    if payload and payload.key and string.lower(tostring(payload.username or "")) == string.lower(playerName) then
                        if payload.key == expectedKey or (decoded.legacy == true) then
                            legacyAcceptedKey = payload.key
                            if decoded.remember == true then
                                loadedRemember = true
                                rememberAutoKey = payload.key
                            end
                        end
                    end
                elseif decoded.keyEnc or decoded.key then
                    local oldKey = decoded.key or legacyDecrypt(decoded.keyEnc, decoded.username)
                    if type(oldKey) == "string" and oldKey ~= "" then
                        legacyAcceptedKey = oldKey
                        if decoded.remember == true then
                            loadedRemember = true
                            rememberAutoKey = oldKey
                        end
                    end
                end
            end
        end
    end
else
    isFirstConnection = true
end

local function isValidKeyInput(inputKey)
    local norm = string.upper(trim(inputKey))
    if norm == "" then return false end
    if norm == string.upper(expectedKey) then
        return true, expectedKey
    end
    if legacyAcceptedKey and norm == string.upper(trim(legacyAcceptedKey)) then
        return true, legacyAcceptedKey
    end
    return false, nil
end

local function saveAuthState(activeKey, rememberFlag, isLegacy)
    local payloadEnc = encryptAuthPayload({
        key = activeKey,
        username = playerName,
        userId = playerUserId,
        fingerprint = keyFingerprint,
        ts = os.time(),
    }, playerName, playerUserId)

    return writeFileSafe(authFileName, HttpService:JSONEncode({
        version = 2,
        algo = "AES-256-CBC",
        username = playerName,
        userId = playerUserId,
        fingerprint = keyFingerprint,
        remember = (rememberFlag == true),
        legacy = (isLegacy == true) or nil,
        payloadEnc = payloadEnc,
        updated = os.time(),
    }))
end

if isFirstConnection then
    saveAuthState(expectedKey, false, false)
end

-- ==========================================
-- WEBHOOK SYSTEME (MULTI-EVENEMENTS)
-- ==========================================
local cachedGameName = nil
local function getGameNameSafe()
    if cachedGameName then return cachedGameName end
    local name = "Place #" .. tostring(game.PlaceId)
    pcall(function()
        local info = MarketplaceService:GetProductInfo(game.PlaceId)
        if info and info.Name then
            name = info.Name
        end
    end)
    cachedGameName = name
    return name
end

local function getExecutorNameSafe()
    local execName = "Unknown"
    pcall(function()
        if identifyexecutor then
            execName = tostring(identifyexecutor())
        elseif getexecutorname then
            execName = tostring(getexecutorname())
        end
    end)
    return execName
end

local function dispatchWebhookEmbed(buildEmbed)
    task.spawn(function()
        local embedData = type(buildEmbed) == "function" and buildEmbed() or buildEmbed
        local payload = {
            username = "NOVAK Security",
            embeds = { embedData },
        }
        local jsonPayload = HttpService:JSONEncode(payload)
        local sent = false

        local requestCandidates = {}
        if request then table.insert(requestCandidates, request) end
        if http_request then table.insert(requestCandidates, http_request) end
        if syn and syn.request then table.insert(requestCandidates, syn.request) end
        if http and http.request then table.insert(requestCandidates, http.request) end
        if fluxus and fluxus.request then table.insert(requestCandidates, fluxus.request) end

        for _, reqFn in ipairs(requestCandidates) do
            local ok, res = pcall(function()
                return reqFn({
                    Url = WEBHOOK_URL,
                    Method = "POST",
                    Headers = { ["Content-Type"] = "application/json" },
                    Body = jsonPayload,
                })
            end)
            if ok and (res == nil or type(res) ~= "table" or not res.StatusCode or (res.StatusCode >= 200 and res.StatusCode < 300)) then
                sent = true
                break
            end
        end

        if not sent and HttpService and HttpService.PostAsync then
            pcall(function()
                HttpService:PostAsync(WEBHOOK_URL, jsonPayload, Enum.HttpContentType.ApplicationJson)
            end)
        end
    end)
end

local function sendFirstKeyWebhook(isInitial)
    dispatchWebhookEmbed(function()
        return {
            title = isInitial and "NOVAK | Nouvelle Clé AES-256 Générée" or "NOVAK | Clé d'Accès (Connexion)",
            description = isInitial
                and "Un joueur vient de se connecter pour la première fois. La clé est liée à son pseudo via **AES-256-CBC**."
                or "Le menu de connexion est ouvert pour ce joueur (Remember Me inactif). Voici sa clé liée au pseudo (**AES-256-CBC**).",
            color = 16777215,
            fields = {
                { name = "Pseudo Roblox", value = "`" .. tostring(playerName) .. "` (" .. tostring(LocalPlayer.DisplayName) .. ")", inline = true },
                { name = "User ID", value = "`" .. tostring(playerUserId) .. "`", inline = true },
                { name = "Âge du compte", value = tostring(LocalPlayer.AccountAge) .. " jours", inline = true },
                { name = "Clé d'Accès (AES-256)", value = "```" .. tostring(expectedKey) .. "```", inline = false },
                { name = "Empreinte AES-256", value = "`" .. keyFingerprint .. "`", inline = true },
                { name = "Exécuteur", value = "`" .. getExecutorNameSafe() .. "`", inline = true },
                { name = "Jeu", value = getGameNameSafe() .. " (`" .. tostring(game.PlaceId) .. "`)", inline = false },
                { name = "Job ID", value = "`" .. tostring(game.JobId) .. "`", inline = false },
                { name = "Profil Roblox", value = "https://www.roblox.com/users/" .. tostring(playerUserId) .. "/profile", inline = false },
            },
            footer = { text = "Novak Security • AES-256 Pseudo Auth" },
            timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ"),
        }
    end)
end

local function sendLoginSuccessWebhook(modeLabel, rememberEnabled)
    dispatchWebhookEmbed(function()
        return {
            title = "NOVAK | Connexion Autorisée",
            description = "Authentification validée par **pseudo + AES-256**.",
            color = 3333240,
            fields = {
                { name = "Pseudo Roblox", value = "`" .. tostring(playerName) .. "`", inline = true },
                { name = "User ID", value = "`" .. tostring(playerUserId) .. "`", inline = true },
                { name = "Mode", value = tostring(modeLabel), inline = true },
                { name = "Remember Me", value = rememberEnabled and "Activé (AES-256)" or "Désactivé", inline = true },
                { name = "Exécuteur", value = "`" .. getExecutorNameSafe() .. "`", inline = true },
                { name = "Jeu", value = getGameNameSafe() .. " (`" .. tostring(game.PlaceId) .. "`)", inline = true },
            },
            footer = { text = "Novak Security • Session Active" },
            timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ"),
        }
    end)
end

local lastFailWebhookTime = 0
local function sendLoginFailWebhook(attemptedKey)
    local now = os.clock()
    if (now - lastFailWebhookTime) < 5 then return end
    lastFailWebhookTime = now
    local safeAttempt = tostring(attemptedKey or ""):sub(1, 32)
    dispatchWebhookEmbed(function()
        return {
            title = "NOVAK | Tentative de Clé Refusée",
            description = "Une clé invalide a été soumise sur le menu de login.",
            color = 15746887,
            fields = {
                { name = "Pseudo Roblox", value = "`" .. tostring(playerName) .. "`", inline = true },
                { name = "User ID", value = "`" .. tostring(playerUserId) .. "`", inline = true },
                { name = "Clé testée", value = "`" .. (safeAttempt ~= "" and safeAttempt or "(vide)") .. "`", inline = false },
                { name = "Exécuteur", value = "`" .. getExecutorNameSafe() .. "`", inline = true },
                { name = "Jeu", value = getGameNameSafe() .. " (`" .. tostring(game.PlaceId) .. "`)", inline = true },
            },
            footer = { text = "Novak Security • Alerte" },
            timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ"),
        }
    end)
end

-- ==========================================
-- AUTO-LOGIN SI REMEMBER ME ACTIF & VALIDE
-- ==========================================
local isAuthSuccess = false
local isAuthCancelled = false

if loadedRemember and rememberAutoKey then
    local okAuto, validatedKey = isValidKeyInput(rememberAutoKey)
    if okAuto and validatedKey then
        saveAuthState(validatedKey, true, (validatedKey ~= expectedKey))
        sendLoginSuccessWebhook("Auto-Login (Remember Me)", true)
        isAuthSuccess = true
    end
end

if not isAuthSuccess then
    sendFirstKeyWebhook(isFirstConnection)
end

-- ==========================================
-- LOGIN GUI (CLE UNIQUE + PSEUDO AUTO AES-256 + REMEMBER)
-- ==========================================
if not isAuthSuccess then
    local authGuiParent = getSafeGuiParent()

    local AuthGui = Instance.new("ScreenGui")
    AuthGui.Name = "NovakAuth_" .. HttpService:GenerateGUID(false):sub(1, 8)
    AuthGui.ResetOnSpawn = false
    AuthGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    AuthGui.DisplayOrder = 10000
    AuthGui.IgnoreGuiInset = true
    pcall(function()
        if syn and syn.protect_gui then syn.protect_gui(AuthGui) end
    end)
    safeParentGui(AuthGui, authGuiParent)

    local Container = Instance.new("Frame")
    Container.Name = "Container"
    Container.AnchorPoint = Vector2.new(0.5, 0.5)
    Container.Size = UDim2.new(0, 390, 0, 336)
    Container.Position = UDim2.new(0.5, 0, 0.5, 0)
    Container.BackgroundColor3 = Color3.fromRGB(13, 13, 16)
    Container.BorderSizePixel = 0
    Container.ClipsDescendants = true
    Container.Parent = AuthGui

    local ContainerCorner = Instance.new("UICorner")
    ContainerCorner.CornerRadius = UDim.new(0, 12)
    ContainerCorner.Parent = Container

    local ContainerStroke = Instance.new("UIStroke")
    ContainerStroke.Color = Color3.fromRGB(38, 38, 48)
    ContainerStroke.Thickness = 1.2
    ContainerStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    ContainerStroke.Parent = Container

    -- TopBar (draggable, bords haut-gauche et haut-droite arrondis comme Container)
    local TopBar = Instance.new("Frame")
    TopBar.Name = "TopBar"
    TopBar.Size = UDim2.new(1, 0, 0, 52)
    TopBar.BackgroundColor3 = Color3.fromRGB(16, 16, 20)
    TopBar.BorderSizePixel = 0
    TopBar.ZIndex = 1
    TopBar.Parent = Container

    local TopBarCorner = Instance.new("UICorner")
    TopBarCorner.CornerRadius = UDim.new(0, 12)
    TopBarCorner.Parent = TopBar

    local TopBarBottomFill = Instance.new("Frame")
    TopBarBottomFill.Name = "BottomFill"
    TopBarBottomFill.Size = UDim2.new(1, 0, 0, 12)
    TopBarBottomFill.Position = UDim2.new(0, 0, 1, -12)
    TopBarBottomFill.BackgroundColor3 = Color3.fromRGB(16, 16, 20)
    TopBarBottomFill.BorderSizePixel = 0
    TopBarBottomFill.ZIndex = 1
    TopBarBottomFill.Parent = TopBar

    local TopBarLine = Instance.new("Frame")
    TopBarLine.Size = UDim2.new(1, 0, 0, 1)
    TopBarLine.Position = UDim2.new(0, 0, 1, -1)
    TopBarLine.BackgroundColor3 = Color3.fromRGB(30, 30, 38)
    TopBarLine.BorderSizePixel = 0
    TopBarLine.ZIndex = 2
    TopBarLine.Parent = TopBar

    local Title = Instance.new("TextLabel")
    Title.Size = UDim2.new(0, 160, 0, 22)
    Title.Position = UDim2.new(0, 16, 0, 8)
    Title.BackgroundTransparency = 1
    Title.Text = "NOVAK"
    Title.TextColor3 = Color3.fromRGB(250, 250, 255)
    Title.Font = Enum.Font.GothamBold
    Title.TextSize = 16
    Title.TextXAlignment = Enum.TextXAlignment.Left
    Title.ZIndex = 2
    Title.Parent = TopBar

    local SubTitle = Instance.new("TextLabel")
    SubTitle.Size = UDim2.new(0, 220, 0, 14)
    SubTitle.Position = UDim2.new(0, 16, 0, 30)
    SubTitle.BackgroundTransparency = 1
    SubTitle.Text = "ACCES SECURISE PAR CLE"
    SubTitle.TextColor3 = Color3.fromRGB(130, 130, 145)
    SubTitle.Font = Enum.Font.GothamMedium
    SubTitle.TextSize = 10
    SubTitle.TextXAlignment = Enum.TextXAlignment.Left
    SubTitle.ZIndex = 2
    SubTitle.Parent = TopBar

    local AesBadge = Instance.new("TextLabel")
    AesBadge.Size = UDim2.new(0, 62, 0, 20)
    AesBadge.Position = UDim2.new(1, -104, 0.5, -10)
    AesBadge.BackgroundColor3 = Color3.fromRGB(24, 24, 32)
    AesBadge.BorderSizePixel = 0
    AesBadge.Text = "AES-256"
    AesBadge.TextColor3 = Color3.fromRGB(190, 190, 210)
    AesBadge.Font = Enum.Font.GothamBold
    AesBadge.TextSize = 10
    AesBadge.ZIndex = 2
    AesBadge.Parent = TopBar

    local AesBadgeCorner = Instance.new("UICorner")
    AesBadgeCorner.CornerRadius = UDim.new(0, 5)
    AesBadgeCorner.Parent = AesBadge

    local AesBadgeStroke = Instance.new("UIStroke")
    AesBadgeStroke.Color = Color3.fromRGB(48, 48, 62)
    AesBadgeStroke.Thickness = 1
    AesBadgeStroke.Parent = AesBadge

    local CloseBtn = Instance.new("TextButton")
    CloseBtn.Size = UDim2.new(0, 24, 0, 24)
    CloseBtn.Position = UDim2.new(1, -34, 0.5, -12)
    CloseBtn.BackgroundColor3 = Color3.fromRGB(24, 24, 32)
    CloseBtn.BorderSizePixel = 0
    CloseBtn.Text = "×"
    CloseBtn.TextColor3 = Color3.fromRGB(170, 170, 185)
    CloseBtn.Font = Enum.Font.GothamBold
    CloseBtn.TextSize = 16
    CloseBtn.AutoButtonColor = false
    CloseBtn.ZIndex = 2
    CloseBtn.Parent = TopBar

    local CloseCorner = Instance.new("UICorner")
    CloseCorner.CornerRadius = UDim.new(0, 6)
    CloseCorner.Parent = CloseBtn

    -- Player Recognition Card (Auto-detected pseudo, no login/password needed)
    local PlayerCard = Instance.new("Frame")
    PlayerCard.Size = UDim2.new(1, -32, 0, 56)
    PlayerCard.Position = UDim2.new(0, 16, 0, 66)
    PlayerCard.BackgroundColor3 = Color3.fromRGB(20, 20, 26)
    PlayerCard.BorderSizePixel = 0
    PlayerCard.Parent = Container

    local PlayerCardCorner = Instance.new("UICorner")
    PlayerCardCorner.CornerRadius = UDim.new(0, 8)
    PlayerCardCorner.Parent = PlayerCard

    local PlayerCardStroke = Instance.new("UIStroke")
    PlayerCardStroke.Color = Color3.fromRGB(36, 36, 46)
    PlayerCardStroke.Thickness = 1
    PlayerCardStroke.Parent = PlayerCard

    local AvatarImg = Instance.new("ImageLabel")
    AvatarImg.Size = UDim2.new(0, 38, 0, 38)
    AvatarImg.Position = UDim2.new(0, 10, 0.5, -19)
    AvatarImg.BackgroundColor3 = Color3.fromRGB(30, 30, 38)
    AvatarImg.BorderSizePixel = 0
    AvatarImg.Image = ""
    AvatarImg.Parent = PlayerCard

    local AvatarCorner = Instance.new("UICorner")
    AvatarCorner.CornerRadius = UDim.new(1, 0)
    AvatarCorner.Parent = AvatarImg

    task.spawn(function()
        pcall(function()
            local thumb, ready = Players:GetUserThumbnailAsync(playerUserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
            if ready and thumb and AvatarImg and AvatarImg.Parent then
                AvatarImg.Image = thumb
            end
        end)
    end)

    local PlayerNameLbl = Instance.new("TextLabel")
    PlayerNameLbl.Size = UDim2.new(1, -155, 0, 18)
    PlayerNameLbl.Position = UDim2.new(0, 56, 0, 10)
    PlayerNameLbl.BackgroundTransparency = 1
    PlayerNameLbl.Text = "@" .. tostring(playerName)
    PlayerNameLbl.TextColor3 = Color3.fromRGB(250, 250, 255)
    PlayerNameLbl.Font = Enum.Font.GothamBold
    PlayerNameLbl.TextSize = 13
    PlayerNameLbl.TextXAlignment = Enum.TextXAlignment.Left
    PlayerNameLbl.TextTruncate = Enum.TextTruncate.AtEnd
    PlayerNameLbl.Parent = PlayerCard

    local PlayerSubLbl = Instance.new("TextLabel")
    PlayerSubLbl.Size = UDim2.new(1, -155, 0, 14)
    PlayerSubLbl.Position = UDim2.new(0, 56, 0, 30)
    PlayerSubLbl.BackgroundTransparency = 1
    PlayerSubLbl.Text = "ID " .. tostring(playerUserId) .. " • Clé liée au pseudo"
    PlayerSubLbl.TextColor3 = Color3.fromRGB(130, 130, 148)
    PlayerSubLbl.Font = Enum.Font.Gotham
    PlayerSubLbl.TextSize = 10
    PlayerSubLbl.TextXAlignment = Enum.TextXAlignment.Left
    PlayerSubLbl.Parent = PlayerCard

    local RecognizedPill = Instance.new("TextLabel")
    RecognizedPill.Size = UDim2.new(0, 82, 0, 22)
    RecognizedPill.Position = UDim2.new(1, -92, 0.5, -11)
    RecognizedPill.BackgroundColor3 = Color3.fromRGB(22, 46, 34)
    RecognizedPill.BorderSizePixel = 0
    RecognizedPill.Text = "RECONNU"
    RecognizedPill.TextColor3 = Color3.fromRGB(70, 225, 135)
    RecognizedPill.Font = Enum.Font.GothamBold
    RecognizedPill.TextSize = 10
    RecognizedPill.Parent = PlayerCard

    local PillCorner = Instance.new("UICorner")
    PillCorner.CornerRadius = UDim.new(0, 6)
    PillCorner.Parent = RecognizedPill

    -- Single Key Input
    local KeyLabel = Instance.new("TextLabel")
    KeyLabel.Size = UDim2.new(1, -32, 0, 16)
    KeyLabel.Position = UDim2.new(0, 16, 0, 134)
    KeyLabel.BackgroundTransparency = 1
    KeyLabel.Text = "CLE D'ACCES"
    KeyLabel.TextColor3 = Color3.fromRGB(175, 175, 190)
    KeyLabel.Font = Enum.Font.GothamBold
    KeyLabel.TextSize = 11
    KeyLabel.TextXAlignment = Enum.TextXAlignment.Left
    KeyLabel.Parent = Container

    local KeyInputHolder = Instance.new("Frame")
    KeyInputHolder.Size = UDim2.new(1, -32, 0, 40)
    KeyInputHolder.Position = UDim2.new(0, 16, 0, 154)
    KeyInputHolder.BackgroundColor3 = Color3.fromRGB(18, 18, 24)
    KeyInputHolder.BorderSizePixel = 0
    KeyInputHolder.Parent = Container

    local KeyCorner = Instance.new("UICorner")
    KeyCorner.CornerRadius = UDim.new(0, 7)
    KeyCorner.Parent = KeyInputHolder

    local KeyStroke = Instance.new("UIStroke")
    KeyStroke.Color = Color3.fromRGB(42, 42, 54)
    KeyStroke.Thickness = 1
    KeyStroke.Parent = KeyInputHolder

    local KeyBox = Instance.new("TextBox")
    KeyBox.Size = UDim2.new(1, -72, 1, 0)
    KeyBox.Position = UDim2.new(0, 12, 0, 0)
    KeyBox.BackgroundTransparency = 1
    KeyBox.Text = ""
    KeyBox.PlaceholderText = "NVK-XXXX-XXXX-XXXX-XXXX"
    KeyBox.PlaceholderColor3 = Color3.fromRGB(85, 85, 100)
    KeyBox.TextColor3 = Color3.fromRGB(250, 250, 255)
    KeyBox.Font = Enum.Font.Code
    KeyBox.TextSize = 13
    KeyBox.TextXAlignment = Enum.TextXAlignment.Left
    KeyBox.ClearTextOnFocus = false
    KeyBox.Parent = KeyInputHolder

    local PasteBtn = Instance.new("TextButton")
    PasteBtn.Size = UDim2.new(0, 52, 0, 26)
    PasteBtn.Position = UDim2.new(1, -59, 0.5, -13)
    PasteBtn.BackgroundColor3 = Color3.fromRGB(28, 28, 36)
    PasteBtn.BorderSizePixel = 0
    PasteBtn.Text = "Coller"
    PasteBtn.TextColor3 = Color3.fromRGB(185, 185, 200)
    PasteBtn.Font = Enum.Font.GothamMedium
    PasteBtn.TextSize = 10
    PasteBtn.AutoButtonColor = false
    PasteBtn.Parent = KeyInputHolder

    local PasteCorner = Instance.new("UICorner")
    PasteCorner.CornerRadius = UDim.new(0, 5)
    PasteCorner.Parent = PasteBtn

    -- Remember Me Checkbox Button (clickable full row)
    local RememberBtn = Instance.new("TextButton")
    RememberBtn.Size = UDim2.new(1, -32, 0, 32)
    RememberBtn.Position = UDim2.new(0, 16, 0, 204)
    RememberBtn.BackgroundColor3 = Color3.fromRGB(18, 18, 24)
    RememberBtn.BorderSizePixel = 0
    RememberBtn.Text = ""
    RememberBtn.AutoButtonColor = false
    RememberBtn.Parent = Container

    local RememberRowCorner = Instance.new("UICorner")
    RememberRowCorner.CornerRadius = UDim.new(0, 7)
    RememberRowCorner.Parent = RememberBtn

    local RememberRowStroke = Instance.new("UIStroke")
    RememberRowStroke.Color = Color3.fromRGB(34, 34, 44)
    RememberRowStroke.Thickness = 1
    RememberRowStroke.Parent = RememberBtn

    local RememberBox = Instance.new("Frame")
    RememberBox.Size = UDim2.new(0, 18, 0, 18)
    RememberBox.Position = UDim2.new(0, 10, 0.5, -9)
    RememberBox.BackgroundColor3 = Color3.fromRGB(26, 26, 34)
    RememberBox.BorderSizePixel = 0
    RememberBox.Parent = RememberBtn

    local RememberBoxCorner = Instance.new("UICorner")
    RememberBoxCorner.CornerRadius = UDim.new(0, 4)
    RememberBoxCorner.Parent = RememberBox

    local RememberBoxStroke = Instance.new("UIStroke")
    RememberBoxStroke.Color = Color3.fromRGB(58, 58, 74)
    RememberBoxStroke.Thickness = 1
    RememberBoxStroke.Parent = RememberBox

    local RememberCheck = Instance.new("TextLabel")
    RememberCheck.Size = UDim2.new(1, 0, 1, 0)
    RememberCheck.BackgroundTransparency = 1
    RememberCheck.Text = ""
    RememberCheck.TextColor3 = Color3.fromRGB(13, 13, 16)
    RememberCheck.Font = Enum.Font.GothamBold
    RememberCheck.TextSize = 12
    RememberCheck.Parent = RememberBox

    local RememberLabel = Instance.new("TextLabel")
    RememberLabel.Size = UDim2.new(1, -40, 1, 0)
    RememberLabel.Position = UDim2.new(0, 36, 0, 0)
    RememberLabel.BackgroundTransparency = 1
    RememberLabel.Text = "Se souvenir de moi (auto-login AES-256)"
    RememberLabel.TextColor3 = Color3.fromRGB(180, 180, 195)
    RememberLabel.Font = Enum.Font.GothamMedium
    RememberLabel.TextSize = 11
    RememberLabel.TextXAlignment = Enum.TextXAlignment.Left
    RememberLabel.Parent = RememberBtn

    local rememberState = loadedRemember
    local function setRemember(state, instant)
        rememberState = state
        local dur = instant and 0 or 0.16
        local boxColor = state and Color3.fromRGB(245, 245, 250) or Color3.fromRGB(26, 26, 34)
        local strokeColor = state and Color3.fromRGB(245, 245, 250) or Color3.fromRGB(58, 58, 74)
        local rowStrokeColor = state and Color3.fromRGB(70, 70, 88) or Color3.fromRGB(34, 34, 44)
        local textColor = state and Color3.fromRGB(245, 245, 255) or Color3.fromRGB(170, 170, 185)

        RememberCheck.Text = state and "✓" or ""
        if dur == 0 then
            RememberBox.BackgroundColor3 = boxColor
            RememberBoxStroke.Color = strokeColor
            RememberRowStroke.Color = rowStrokeColor
            RememberLabel.TextColor3 = textColor
        else
            TweenService:Create(RememberBox, TweenInfo.new(dur, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundColor3 = boxColor }):Play()
            TweenService:Create(RememberBoxStroke, TweenInfo.new(dur, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Color = strokeColor }):Play()
            TweenService:Create(RememberRowStroke, TweenInfo.new(dur, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Color = rowStrokeColor }):Play()
            TweenService:Create(RememberLabel, TweenInfo.new(dur, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { TextColor3 = textColor }):Play()
        end
    end
    setRemember(loadedRemember, true)

    RememberBtn.MouseButton1Click:Connect(function()
        setRemember(not rememberState, false)
    end)
    RememberBtn.MouseEnter:Connect(function()
        TweenService:Create(RememberBtn, TweenInfo.new(0.12), { BackgroundColor3 = Color3.fromRGB(24, 24, 32) }):Play()
    end)
    RememberBtn.MouseLeave:Connect(function()
        TweenService:Create(RememberBtn, TweenInfo.new(0.12), { BackgroundColor3 = Color3.fromRGB(18, 18, 24) }):Play()
    end)

    -- Status Label
    local StatusLabel = Instance.new("TextLabel")
    StatusLabel.Size = UDim2.new(1, -32, 0, 26)
    StatusLabel.Position = UDim2.new(0, 16, 0, 242)
    StatusLabel.BackgroundTransparency = 1
    if isFirstConnection then
        StatusLabel.Text = "Première connexion : clé envoyée sur le webhook Discord."
        StatusLabel.TextColor3 = Color3.fromRGB(190, 190, 210)
    else
        StatusLabel.Text = "Entrez la clé associée à @" .. tostring(playerName) .. "."
        StatusLabel.TextColor3 = Color3.fromRGB(145, 145, 165)
    end
    StatusLabel.Font = Enum.Font.Gotham
    StatusLabel.TextSize = 11
    StatusLabel.TextWrapped = true
    StatusLabel.Parent = Container

    -- Login Button
    local LoginBtn = Instance.new("TextButton")
    LoginBtn.Size = UDim2.new(1, -32, 0, 40)
    LoginBtn.Position = UDim2.new(0, 16, 0, 278)
    LoginBtn.BackgroundColor3 = Color3.fromRGB(245, 245, 250)
    LoginBtn.BorderSizePixel = 0
    LoginBtn.Text = "SE CONNECTER"
    LoginBtn.TextColor3 = Color3.fromRGB(13, 13, 16)
    LoginBtn.Font = Enum.Font.GothamBold
    LoginBtn.TextSize = 13
    LoginBtn.AutoButtonColor = false
    LoginBtn.Parent = Container

    local LoginCorner = Instance.new("UICorner")
    LoginCorner.CornerRadius = UDim.new(0, 7)
    LoginCorner.Parent = LoginBtn

    -- Subtle open animation
    Container.Size = UDim2.new(0, 360, 0, 308)
    Container.BackgroundTransparency = 0.2
    TweenService:Create(Container, TweenInfo.new(0.28, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
        Size = UDim2.new(0, 390, 0, 336),
        BackgroundTransparency = 0,
    }):Play()

    -- Dragging logic
    local dragging, dragInput, dragStart, startPos = false, nil, nil, nil
    TopBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = Container.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)
    TopBar.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            Container.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)

    -- Input focus & hover animations
    KeyBox.Focused:Connect(function()
        TweenService:Create(KeyStroke, TweenInfo.new(0.15), { Color = Color3.fromRGB(115, 115, 145) }):Play()
    end)
    KeyBox.FocusLost:Connect(function()
        TweenService:Create(KeyStroke, TweenInfo.new(0.15), { Color = Color3.fromRGB(42, 42, 54) }):Play()
    end)

    PasteBtn.MouseEnter:Connect(function()
        TweenService:Create(PasteBtn, TweenInfo.new(0.12), { BackgroundColor3 = Color3.fromRGB(40, 40, 52) }):Play()
    end)
    PasteBtn.MouseLeave:Connect(function()
        TweenService:Create(PasteBtn, TweenInfo.new(0.12), { BackgroundColor3 = Color3.fromRGB(28, 28, 36) }):Play()
    end)
    PasteBtn.MouseButton1Click:Connect(function()
        local pasted = nil
        pcall(function()
            if getclipboard then
                pasted = getclipboard()
            end
        end)
        if type(pasted) == "string" and trim(pasted) ~= "" then
            KeyBox.Text = trim(pasted)
            StatusLabel.Text = "Clé collée. Cliquez sur SE CONNECTER."
            StatusLabel.TextColor3 = Color3.fromRGB(170, 170, 195)
        else
            KeyBox:CaptureFocus()
            StatusLabel.Text = "Appuyez sur Ctrl+V pour coller votre clé."
            StatusLabel.TextColor3 = Color3.fromRGB(170, 170, 195)
        end
    end)

    LoginBtn.MouseEnter:Connect(function()
        TweenService:Create(LoginBtn, TweenInfo.new(0.12), { BackgroundColor3 = Color3.fromRGB(220, 220, 232) }):Play()
    end)
    LoginBtn.MouseLeave:Connect(function()
        TweenService:Create(LoginBtn, TweenInfo.new(0.12), { BackgroundColor3 = Color3.fromRGB(245, 245, 250) }):Play()
    end)

    CloseBtn.MouseEnter:Connect(function()
        TweenService:Create(CloseBtn, TweenInfo.new(0.12), { BackgroundColor3 = Color3.fromRGB(180, 50, 50), TextColor3 = Color3.fromRGB(255, 255, 255) }):Play()
    end)
    CloseBtn.MouseLeave:Connect(function()
        TweenService:Create(CloseBtn, TweenInfo.new(0.12), { BackgroundColor3 = Color3.fromRGB(24, 24, 32), TextColor3 = Color3.fromRGB(170, 170, 185) }):Play()
    end)
    CloseBtn.MouseButton1Click:Connect(function()
        isAuthCancelled = true
        pcall(function() AuthGui:Destroy() end)
    end)

    local isSubmitting = false
    local function attemptLogin()
        if isSubmitting or isAuthSuccess or isAuthCancelled then return end
        isSubmitting = true

        local inputKey = trim(KeyBox.Text)
        if inputKey == "" then
            StatusLabel.Text = "Veuillez entrer votre clé d'accès !"
            StatusLabel.TextColor3 = Color3.fromRGB(240, 80, 80)
            TweenService:Create(KeyStroke, TweenInfo.new(0.12), { Color = Color3.fromRGB(240, 80, 80) }):Play()
            isSubmitting = false
            return
        end

        local valid, matchedKey = isValidKeyInput(inputKey)
        if not valid or not matchedKey then
            StatusLabel.Text = "Clé invalide pour @" .. tostring(playerName) .. " !"
            StatusLabel.TextColor3 = Color3.fromRGB(240, 80, 80)
            KeyStroke.Color = Color3.fromRGB(240, 80, 80)
            sendLoginFailWebhook(inputKey)

            local origPos = KeyInputHolder.Position
            for _, dx in ipairs({ -6, 6, -4, 4, 0 }) do
                KeyInputHolder.Position = origPos + UDim2.new(0, dx, 0, 0)
                task.wait(0.03)
            end
            isSubmitting = false
            return
        end

        -- Sauvegarde chiffree AES-256-CBC (avec preference Remember Me)
        saveAuthState(matchedKey, rememberState, (matchedKey ~= expectedKey))
        sendLoginSuccessWebhook("Connexion par Clé", rememberState)

        LoginBtn.Text = "ACCES AUTORISE..."
        StatusLabel.Text = rememberState
            and "Clé mémorisée (AES-256). Chargement de NOVAK..."
            or "Authentification réussie ! Chargement de NOVAK..."
        StatusLabel.TextColor3 = Color3.fromRGB(70, 225, 135)
        KeyStroke.Color = Color3.fromRGB(70, 225, 135)

        local closeTween = TweenService:Create(Container, TweenInfo.new(0.28, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {
            Size = UDim2.new(0, 340, 0, 0),
            BackgroundTransparency = 1,
        })
        closeTween:Play()
        closeTween.Completed:Wait()
        pcall(function() AuthGui:Destroy() end)
        isAuthSuccess = true
    end

    LoginBtn.MouseButton1Click:Connect(attemptLogin)
    KeyBox.FocusLost:Connect(function(enterPressed)
        if enterPressed then
            attemptLogin()
        end
    end)

    repeat task.wait(0.1) until isAuthSuccess or isAuthCancelled
    if isAuthCancelled then
        return
    end
end
end

local ToggleKey = Enum.KeyCode.Insert

pcall(function()
    if setfpscap then
        setfpscap(9999)
    end
end)
pcall(function()
    local lighting = game:GetService("Lighting")
    lighting.GlobalShadows = false
    lighting.FogEnd = 9e9
    lighting.FogStart = 9e9
end)
pcall(function()
    local terrain = workspace:FindFirstChildOfClass("Terrain")
    if terrain then
        terrain.WaterWaveSize = 0
        terrain.WaterWaveSpeed = 0
        terrain.WaterReflectance = 0
        terrain.Decoration = false
    end
end)

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local StatsService = game:GetService("Stats")
local VirtualInputManager = nil
pcall(function()
    VirtualInputManager = game:GetService("VirtualInputManager")
end)

local LocalPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()

pcall(function()
    if hookmetamethod then
        local oldNamecall
        oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
            local method = getnamecallmethod()
            if (method == "Kick" or method == "kick") and (self == LocalPlayer or tostring(self) == tostring(LocalPlayer)) then
                return nil
            end
            return oldNamecall(self, ...)
        end)
    end
end)

local sessionKey = HttpService:GenerateGUID(false):sub(1, 8)
local isScriptUnloaded = false

local trackedConnections = {}
local function trackConnection(conn)
    if conn then
        table.insert(trackedConnections, conn)
    end
    return conn
end

local GuiParent = getSafeGuiParent()

local function protectGui(g)
    pcall(function()
        if syn and syn.protect_gui then
            syn.protect_gui(g)
        end
    end)
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "Novak_" .. sessionKey
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.DisplayOrder = 999
ScreenGui.IgnoreGuiInset = true
protectGui(ScreenGui)
safeParentGui(ScreenGui, GuiParent)

local Theme = {
    MainBg = Color3.fromRGB(13, 13, 16),
    SideBg = Color3.fromRGB(18, 18, 22),
    HeaderBg = Color3.fromRGB(15, 15, 19),
    CardBg = Color3.fromRGB(22, 22, 28),
    CardStroke = Color3.fromRGB(38, 38, 48),
    CardStrokeFocus = Color3.fromRGB(80, 80, 96),
    Accent = Color3.fromRGB(255, 255, 255),
    AccentMuted = Color3.fromRGB(160, 160, 175),
    AccentDim = Color3.fromRGB(85, 85, 100),
    TextWhite = Color3.fromRGB(250, 250, 255),
    TextMuted = Color3.fromRGB(140, 140, 155),
    TextDark = Color3.fromRGB(90, 90, 105),
    ToggleOff = Color3.fromRGB(32, 32, 40),
    ToggleOn = Color3.fromRGB(255, 255, 255),
    ButtonBg = Color3.fromRGB(28, 28, 36),
    ButtonHover = Color3.fromRGB(38, 38, 48),
    Red = Color3.fromRGB(240, 70, 70),
    Green = Color3.fromRGB(50, 220, 120),
}

local function create(className, properties)
    local inst = Instance.new(className)
    for prop, val in pairs(properties) do
        if prop ~= "Parent" then
            inst[prop] = val
        end
    end
    if properties.Parent then
        inst.Parent = properties.Parent
    end
    return inst
end

local function addCorner(parent, radius)
    return create("UICorner", {
        CornerRadius = UDim.new(0, radius or 6),
        Parent = parent,
    })
end

local function addStroke(parent, color, thickness)
    return create("UIStroke", {
        Color = color or Theme.CardStroke,
        Thickness = thickness or 1,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Parent = parent,
    })
end

local function tween(inst, duration, properties, style, direction)
    local info = TweenInfo.new(
        duration or 0.2,
        style or Enum.EasingStyle.Quart,
        direction or Enum.EasingDirection.Out
    )
    local tw = TweenService:Create(inst, info, properties)
    tw:Play()
    return tw
end

local notifContainer = create("Frame", {
    Name = "NovakNotifications",
    Size = UDim2.new(0, 280, 1, -40),
    Position = UDim2.new(1, -295, 0, 20),
    BackgroundTransparency = 1,
    ZIndex = 200,
    Parent = ScreenGui,
})
create("UIListLayout", {
    Padding = UDim.new(0, 8),
    VerticalAlignment = Enum.VerticalAlignment.Bottom,
    HorizontalAlignment = Enum.HorizontalAlignment.Right,
    Parent = notifContainer,
})

local function showNotification(message, accentColor)
    accentColor = accentColor or Theme.Accent
    local card = create("Frame", {
        Size = UDim2.new(0, 270, 0, 46),
        BackgroundColor3 = Theme.CardBg,
        BackgroundTransparency = 0.05,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 201,
        Parent = notifContainer,
    })
    addCorner(card, 6)
    local stroke = addStroke(card, Theme.CardStroke, 1)

    local bar = create("Frame", {
        Size = UDim2.new(0, 3, 1, 0),
        Position = UDim2.new(0, 0, 0, 0),
        BackgroundColor3 = accentColor,
        BorderSizePixel = 0,
        ZIndex = 202,
        Parent = card,
    })

    local titleLbl = create("TextLabel", {
        Size = UDim2.new(1, -20, 0, 16),
        Position = UDim2.new(0, 12, 0, 6),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        Text = "NOVAK",
        TextSize = 11,
        TextColor3 = accentColor,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 202,
        Parent = card,
    })

    local descLbl = create("TextLabel", {
        Size = UDim2.new(1, -20, 0, 18),
        Position = UDim2.new(0, 12, 0, 22),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium,
        Text = message,
        TextSize = 11,
        TextColor3 = Theme.TextWhite,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 202,
        Parent = card,
    })

    card.Position = UDim2.new(1, 300, 0, 0)
    tween(card, 0.25, { Position = UDim2.new(0, 0, 0, 0) })

    task.delay(3.5, function()
        if card and card.Parent then
            local tw = tween(card, 0.25, { Position = UDim2.new(1, 300, 0, 0) })
            tw.Completed:Wait()
            pcall(function() card:Destroy() end)
        end
    end)
end

local toggleStates = {}
local sliderStates = {}
local keybindStates = {}
local registeredToggles = {}
local registeredSliders = {}
local registeredKeybinds = {}

local defaultWindowPos = UDim2.new(0.5, -460, 0.5, -300)
local currentWindowPos = defaultWindowPos

local MainHolder = create("Frame", {
    Name = "MainHolder",
    Size = UDim2.new(0, 920, 0, 600),
    Position = currentWindowPos,
    BackgroundColor3 = Theme.MainBg,
    BorderSizePixel = 0,
    ClipsDescendants = false,
    ZIndex = 10,
    Parent = ScreenGui,
})
addCorner(MainHolder, 8)
local mainStroke = addStroke(MainHolder, Theme.CardStroke, 1.2)

local shadow = create("ImageLabel", {
    Name = "Shadow",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.new(0.5, 0, 0.5, 0),
    Size = UDim2.new(1, 32, 1, 32),
    BackgroundTransparency = 1,
    Image = "rbxassetid://1316045217",
    ImageColor3 = Color3.fromRGB(0, 0, 0),
    ImageTransparency = 0.5,
    ScaleType = Enum.ScaleType.Slice,
    SliceCenter = Rect.new(10, 10, 118, 118),
    ZIndex = 9,
    Parent = MainHolder,
})

local Header = create("Frame", {
    Name = "Header",
    Size = UDim2.new(1, 0, 0, 56),
    Position = UDim2.new(0, 0, 0, 0),
    BackgroundColor3 = Theme.HeaderBg,
    BorderSizePixel = 0,
    ZIndex = 12,
    Parent = MainHolder,
})
addCorner(Header, 8)

local headerDivider = create("Frame", {
    Size = UDim2.new(1, 0, 0, 1),
    Position = UDim2.new(0, 0, 1, -1),
    BackgroundColor3 = Theme.CardStroke,
    BorderSizePixel = 0,
    ZIndex = 13,
    Parent = Header,
})

local BrandTitle = create("TextLabel", {
    Name = "BrandTitle",
    Size = UDim2.new(0, 200, 0, 24),
    Position = UDim2.new(0, 18, 0, 8),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold,
    Text = "Novak",
    TextSize = 20,
    TextColor3 = Theme.TextWhite,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 14,
    Parent = Header,
})

local BrandSub = create("TextLabel", {
    Name = "BrandSubtitle",
    Size = UDim2.new(0, 250, 0, 16),
    Position = UDim2.new(0, 18, 0, 32),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamMedium,
    Text = "Novak | coded by @findltc",
    TextSize = 12,
    TextColor3 = Theme.TextMuted,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 14,
    Parent = Header,
})

local WindowControls = create("Frame", {
    Name = "WindowControls",
    Size = UDim2.new(0, 76, 0, 34),
    Position = UDim2.new(1, -84, 0, 11),
    BackgroundTransparency = 1,
    ZIndex = 14,
    Parent = Header,
})

local btnMin = create("TextButton", {
    Name = "MinBtn",
    Size = UDim2.new(0, 32, 0, 32),
    Position = UDim2.new(0, 0, 0, 1),
    BackgroundColor3 = Theme.CardBg,
    BorderSizePixel = 0,
    Font = Enum.Font.GothamBold,
    Text = "-",
    TextSize = 16,
    TextColor3 = Theme.TextMuted,
    AutoButtonColor = false,
    ZIndex = 15,
    Parent = WindowControls,
})
addCorner(btnMin, 6)
addStroke(btnMin, Theme.CardStroke, 1)

local btnClose = create("TextButton", {
    Name = "CloseBtn",
    Size = UDim2.new(0, 32, 0, 32),
    Position = UDim2.new(0, 38, 0, 1),
    BackgroundColor3 = Theme.CardBg,
    BorderSizePixel = 0,
    Font = Enum.Font.GothamBold,
    Text = "X",
    TextSize = 13,
    TextColor3 = Theme.TextMuted,
    AutoButtonColor = false,
    ZIndex = 15,
    Parent = WindowControls,
})
addCorner(btnClose, 6)
addStroke(btnClose, Theme.CardStroke, 1)

btnClose.MouseEnter:Connect(function()
    tween(btnClose, 0.15, { BackgroundColor3 = Theme.Red, TextColor3 = Color3.fromRGB(255, 255, 255) })
end)
btnClose.MouseLeave:Connect(function()
    tween(btnClose, 0.15, { BackgroundColor3 = Theme.CardBg, TextColor3 = Theme.TextMuted })
end)

btnMin.MouseEnter:Connect(function()
    tween(btnMin, 0.15, { TextColor3 = Theme.TextWhite, BackgroundColor3 = Theme.ButtonHover })
end)
btnMin.MouseLeave:Connect(function()
    tween(btnMin, 0.15, { TextColor3 = Theme.TextMuted, BackgroundColor3 = Theme.CardBg })
end)

local unloadMenu 

btnClose.MouseButton1Click:Connect(function()
    if unloadMenu then
        unloadMenu()
    end
end)

local isDragging = false
local dragStart = Vector2.new(0, 0)
local startPos = UDim2.new(0, 0, 0, 0)

Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        isDragging = true
        dragStart = input.Position
        startPos = MainHolder.Position
    end
end)

Header.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        isDragging = false
        currentWindowPos = MainHolder.Position
    end
end)

trackConnection(UserInputService.InputChanged:Connect(function(input)
    if isDragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        MainHolder.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end))

local Body = create("Frame", {
    Name = "Body",
    Size = UDim2.new(1, 0, 1, -56),
    Position = UDim2.new(0, 0, 0, 56),
    BackgroundTransparency = 1,
    ZIndex = 11,
    Parent = MainHolder,
})

local isMinimized = false
btnMin.MouseButton1Click:Connect(function()
    isMinimized = not isMinimized
    if isMinimized then
        tween(MainHolder, 0.22, { Size = UDim2.new(0, 920, 0, 56) })
        Body.Visible = false
    else
        Body.Visible = true
        tween(MainHolder, 0.22, { Size = UDim2.new(0, 920, 0, 600) })
    end
end)

local Sidebar = create("Frame", {
    Name = "Sidebar",
    Size = UDim2.new(0, 175, 1, 0),
    Position = UDim2.new(0, 0, 0, 0),
    BackgroundColor3 = Theme.SideBg,
    BorderSizePixel = 0,
    ZIndex = 20,
    Parent = Body,
})

local sidebarDivider = create("Frame", {
    Size = UDim2.new(0, 1, 1, 0),
    Position = UDim2.new(1, -1, 0, 0),
    BackgroundColor3 = Theme.CardStroke,
    BorderSizePixel = 0,
    ZIndex = 21,
    Parent = Sidebar,
})

local navContainer = create("Frame", {
    Name = "NavContainer",
    Size = UDim2.new(1, -16, 1, -50),
    Position = UDim2.new(0, 8, 0, 12),
    BackgroundTransparency = 1,
    ZIndex = 21,
    Parent = Sidebar,
})
create("UIListLayout", {
    Padding = UDim.new(0, 6),
    SortOrder = Enum.SortOrder.LayoutOrder,
    Parent = navContainer,
})

local sideFooter = create("TextLabel", {
    Size = UDim2.new(1, -16, 0, 24),
    Position = UDim2.new(0, 8, 1, -30),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamMedium,
    Text = "v2.3 • stable",
    TextSize = 10,
    TextColor3 = Theme.TextDark,
    TextXAlignment = Enum.TextXAlignment.Center,
    ZIndex = 13,
    Parent = Sidebar,
})

local ContentArea = create("Frame", {
    Name = "ContentArea",
    Size = UDim2.new(1, -175, 1, 0),
    Position = UDim2.new(0, 175, 0, 0),
    BackgroundTransparency = 1,
    ClipsDescendants = true,
    ZIndex = 12,
    Parent = Body,
})

local Tabs = {
    { Name = "Aim", Icon = "rbxassetid://10723415903" },
    { Name = "Visual", Icon = "rbxassetid://10723346959" },
    { Name = "Settings", Icon = "rbxassetid://10734950309" },
    { Name = "Help", Icon = "rbxassetid://10723406988" },
}

local TabButtons = {}
local CategoryPages = {}
local currentTab = "Aim"
local colWidth = 350

local function selectCategory(targetName)
    if currentTab == targetName then return end
    currentTab = targetName
    for name, data in pairs(TabButtons) do
        local isSel = (name == targetName)
        tween(data.Button, 0.15, {
            BackgroundTransparency = isSel and 0 or 1,
            BackgroundColor3 = isSel and Theme.CardBg or Color3.fromRGB(0, 0, 0),
        })
        if data.Stroke then
            data.Stroke.Transparency = isSel and 0 or 1
            data.Stroke.Color = Theme.CardStroke
        end
        if data.ActiveBar then
            data.ActiveBar.Visible = isSel
        end
        if data.Icon then
            tween(data.Icon, 0.15, { ImageColor3 = isSel and Theme.TextWhite or Theme.TextMuted })
        end
        if data.Label then
            tween(data.Label, 0.15, { TextColor3 = isSel and Theme.TextWhite or Theme.TextMuted })
        end
        if CategoryPages[name] then
            CategoryPages[name].Visible = isSel
            if isSel then
                CategoryPages[name].CanvasPosition = Vector2.new(0, 0)
            end
        end
    end
end

for i, tabInfo in ipairs(Tabs) do
    local tabName = tabInfo.Name
    local isFirst = (i == 1)

    local btn = create("TextButton", {
        Name = "Tab_" .. tabName,
        Size = UDim2.new(1, 0, 0, 38),
        BackgroundColor3 = isFirst and Theme.CardBg or Color3.fromRGB(0, 0, 0),
        BackgroundTransparency = isFirst and 0 or 1,
        BorderSizePixel = 0,
        Font = Enum.Font.GothamMedium,
        Text = "",
        AutoButtonColor = false,
        Active = true,
        Selectable = true,
        LayoutOrder = i,
        ZIndex = 22,
        Parent = navContainer,
    })
    addCorner(btn, 6)
    local stroke = addStroke(btn, Theme.CardStroke, 1)
    if not isFirst then stroke.Transparency = 1 end

    local activeBar = create("Frame", {
        Name = "ActiveBar",
        Size = UDim2.new(0, 3, 0, 20),
        Position = UDim2.new(0, 0, 0.5, -10),
        BackgroundColor3 = Theme.Accent,
        BorderSizePixel = 0,
        Visible = isFirst,
        Active = false,
        ZIndex = 24,
        Parent = btn,
    })
    addCorner(activeBar, 2)

    local icon = create("ImageLabel", {
        Name = "Icon",
        Size = UDim2.new(0, 18, 0, 18),
        Position = UDim2.new(0, 12, 0.5, -9),
        BackgroundTransparency = 1,
        Image = tabInfo.Icon,
        ImageColor3 = isFirst and Theme.TextWhite or Theme.TextMuted,
        Active = false,
        ZIndex = 23,
        Parent = btn,
    })

    local label = create("TextLabel", {
        Name = "Label",
        Size = UDim2.new(1, -42, 1, 0),
        Position = UDim2.new(0, 38, 0, 0),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium,
        Text = tabName,
        TextSize = 12,
        TextColor3 = isFirst and Theme.TextWhite or Theme.TextMuted,
        TextXAlignment = Enum.TextXAlignment.Left,
        Active = false,
        ZIndex = 23,
        Parent = btn,
    })

    local page = create("ScrollingFrame", {
        Name = "Page_" .. tabName,
        Size = UDim2.new(1, -26, 1, -20),
        Position = UDim2.new(0, 13, 0, 10),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 5,
        ScrollBarImageColor3 = Theme.AccentDim,
        ScrollBarImageTransparency = 0.3,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = isFirst,
        ZIndex = 13,
        Parent = ContentArea,
    })
    create("UIPadding", {
        PaddingBottom = UDim.new(0, 30),
        Parent = page,
    })

    CategoryPages[tabName] = page
    TabButtons[tabName] = {
        Button = btn,
        Stroke = stroke,
        ActiveBar = activeBar,
        Icon = icon,
        Label = label,
    }

    local function onTabTriggered()
        selectCategory(tabName)
    end

    btn.MouseButton1Click:Connect(onTabTriggered)
    btn.Activated:Connect(onTabTriggered)
    btn.MouseButton1Down:Connect(onTabTriggered)

    btn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            onTabTriggered()
        end
    end)
    label.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            onTabTriggered()
        end
    end)
    icon.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            onTabTriggered()
        end
    end)

    btn.MouseEnter:Connect(function()
        if currentTab ~= tabName then
            tween(btn, 0.12, { BackgroundTransparency = 0.6, BackgroundColor3 = Theme.ButtonHover })
            tween(label, 0.12, { TextColor3 = Theme.TextWhite })
            tween(icon, 0.12, { ImageColor3 = Theme.TextWhite })
        end
    end)
    btn.MouseLeave:Connect(function()
        if currentTab ~= tabName then
            tween(btn, 0.12, { BackgroundTransparency = 1, BackgroundColor3 = Color3.fromRGB(0, 0, 0) })
            tween(label, 0.12, { TextColor3 = Theme.TextMuted })
            tween(icon, 0.12, { ImageColor3 = Theme.TextMuted })
        end
    end)
end

local function createSection(parent, titleText, sizeUDim)
    local card = create("Frame", {
        Name = "Section_" .. titleText:gsub("%s+", ""),
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = Theme.CardBg,
        BorderSizePixel = 0,
        ZIndex = 14,
        Parent = parent,
    })
    addCorner(card, 8)
    local stroke = addStroke(card, Theme.CardStroke, 1)

    local secHeader = create("Frame", {
        Size = UDim2.new(1, 0, 0, 32),
        BackgroundTransparency = 1,
        ZIndex = 15,
        Parent = card,
    })

    local secAccent = create("Frame", {
        Size = UDim2.new(0, 3, 0, 14),
        Position = UDim2.new(0, 12, 0.5, -7),
        BackgroundColor3 = Theme.Accent,
        BorderSizePixel = 0,
        ZIndex = 16,
        Parent = secHeader,
    })
    addCorner(secAccent, 1)

    local secTitle = create("TextLabel", {
        Size = UDim2.new(1, -30, 1, 0),
        Position = UDim2.new(0, 22, 0, 0),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        Text = titleText:upper(),
        TextSize = 11,
        TextColor3 = Theme.AccentMuted,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 16,
        Parent = secHeader,
    })

    local divider = create("Frame", {
        Size = UDim2.new(1, -24, 0, 1),
        Position = UDim2.new(0, 12, 0, 32),
        BackgroundColor3 = Theme.CardStroke,
        BorderSizePixel = 0,
        ZIndex = 15,
        Parent = card,
    })

    local contentFrame = create("Frame", {
        Name = "Content",
        Size = UDim2.new(1, -24, 0, 0),
        Position = UDim2.new(0, 12, 0, 38),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        ZIndex = 15,
        Parent = card,
    })
    create("UIPadding", {
        PaddingBottom = UDim.new(0, 12),
        Parent = contentFrame,
    })

    return card, contentFrame
end

local function createToggle(parent, labelText, defaultVal, callback)
    local val = defaultVal or false
    toggleStates[labelText] = val

    local row = create("Frame", {
        Name = "Toggle_" .. labelText:gsub("%s+", ""),
        Size = UDim2.new(1, 0, 0, 28),
        BackgroundTransparency = 1,
        ZIndex = 16,
        Parent = parent,
    })

    local lbl = create("TextLabel", {
        Size = UDim2.new(1, -48, 1, 0),
        Position = UDim2.new(0, 0, 0, 0),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium,
        Text = labelText,
        TextSize = 12,
        TextColor3 = val and Theme.TextWhite or Theme.TextMuted,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 16,
        Parent = row,
    })

    local switch = create("TextButton", {
        Size = UDim2.new(0, 38, 0, 20),
        Position = UDim2.new(1, -38, 0.5, -10),
        BackgroundColor3 = val and Theme.ToggleOn or Theme.ToggleOff,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 16,
        Parent = row,
    })
    addCorner(switch, 10)
    local switchStroke = addStroke(switch, Theme.CardStroke, 1)

    local knob = create("Frame", {
        Size = UDim2.new(0, 14, 0, 14),
        Position = val and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7),
        BackgroundColor3 = val and Color3.fromRGB(13, 13, 16) or Theme.TextMuted,
        BorderSizePixel = 0,
        ZIndex = 17,
        Parent = switch,
    })
    addCorner(knob, 7)

    local function setToggle(state, trigger)
        val = state
        toggleStates[labelText] = val
        tween(switch, 0.15, { BackgroundColor3 = val and Theme.ToggleOn or Theme.ToggleOff })
        tween(knob, 0.15, {
            Position = val and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7),
            BackgroundColor3 = val and Color3.fromRGB(13, 13, 16) or Theme.TextMuted,
        })
        tween(lbl, 0.15, { TextColor3 = val and Theme.TextWhite or Theme.TextMuted })
        if trigger and callback then
            pcall(callback, val)
        end
    end

    switch.MouseButton1Click:Connect(function()
        setToggle(not val, true)
    end)

    registeredToggles[labelText] = {
        Set = function(s) setToggle(s, true) end,
        Get = function() return val end,
    }

    return setToggle
end

local function createSlider(parent, labelText, defaultVal, minVal, maxVal, unit, callback)
    minVal = minVal or 0
    maxVal = maxVal or 100
    unit = unit or ""
    local val = defaultVal or minVal
    sliderStates[labelText] = val

    local row = create("Frame", {
        Name = "Slider_" .. labelText:gsub("%s+", ""),
        Size = UDim2.new(1, 0, 0, 42),
        BackgroundTransparency = 1,
        ZIndex = 16,
        Parent = parent,
    })

    local lbl = create("TextLabel", {
        Size = UDim2.new(0.65, 0, 0, 16),
        Position = UDim2.new(0, 0, 0, 0),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium,
        Text = labelText,
        TextSize = 12,
        TextColor3 = Theme.TextWhite,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 16,
        Parent = row,
    })

    local valLbl = create("TextLabel", {
        Size = UDim2.new(0.35, 0, 0, 16),
        Position = UDim2.new(0.65, 0, 0, 0),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        Text = tostring(val) .. " " .. unit,
        TextSize = 12,
        TextColor3 = Theme.AccentMuted,
        TextXAlignment = Enum.TextXAlignment.Right,
        ZIndex = 16,
        Parent = row,
    })

    local track = create("Frame", {
        Size = UDim2.new(1, 0, 0, 6),
        Position = UDim2.new(0, 0, 0, 26),
        BackgroundColor3 = Theme.ToggleOff,
        BorderSizePixel = 0,
        ZIndex = 16,
        Parent = row,
    })
    addCorner(track, 3)

    local pct = math.clamp((val - minVal) / (maxVal - minVal), 0, 1)
    local fill = create("Frame", {
        Size = UDim2.new(pct, 0, 1, 0),
        BackgroundColor3 = Theme.Accent,
        BorderSizePixel = 0,
        ZIndex = 17,
        Parent = track,
    })
    addCorner(fill, 3)

    local knob = create("Frame", {
        Size = UDim2.new(0, 12, 0, 12),
        Position = UDim2.new(pct, -6, 0.5, -6),
        BackgroundColor3 = Theme.TextWhite,
        BorderSizePixel = 0,
        ZIndex = 18,
        Parent = track,
    })
    addCorner(knob, 6)

    local isDraggingSlider = false
    local function updateFromInput(input)
        local posX = math.clamp((input.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
        val = math.floor(minVal + (maxVal - minVal) * posX + 0.5)
        sliderStates[labelText] = val
        valLbl.Text = tostring(val) .. " " .. unit
        fill.Size = UDim2.new(posX, 0, 1, 0)
        knob.Position = UDim2.new(posX, -6, 0.5, -6)
        if callback then
            pcall(callback, val)
        end
    end

    track.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            isDraggingSlider = true
            updateFromInput(input)
        end
    end)

    track.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            isDraggingSlider = false
        end
    end)

    trackConnection(UserInputService.InputChanged:Connect(function(input)
        if isDraggingSlider and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            updateFromInput(input)
        end
    end))

    local function setVal(v, trigger)
        val = math.clamp(v, minVal, maxVal)
        sliderStates[labelText] = val
        valLbl.Text = tostring(val) .. " " .. unit
        local p = (val - minVal) / (maxVal - minVal)
        fill.Size = UDim2.new(p, 0, 1, 0)
        knob.Position = UDim2.new(p, -6, 0.5, -6)
        if trigger and callback then
            pcall(callback, val)
        end
    end

    registeredSliders[labelText] = {
        Set = function(v) setVal(v, true) end,
        Get = function() return val end,
    }

    return setVal
end

local function createDropdown(parent, labelText, options, callback)
    local selected = options[1] or ""
    local isOpen = false

    local frame = create("Frame", {
        Name = "Dropdown_" .. labelText:gsub("%s+", ""),
        Size = UDim2.new(1, 0, 0, 56),
        BackgroundTransparency = 1,
        ClipsDescendants = false,
        ZIndex = 25,
        Parent = parent,
    })

    local lbl = create("TextLabel", {
        Size = UDim2.new(1, 0, 0, 16),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium,
        Text = labelText,
        TextSize = 12,
        TextColor3 = Theme.TextWhite,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 25,
        Parent = frame,
    })

    local mainBtn = create("TextButton", {
        Size = UDim2.new(1, 0, 0, 30),
        Position = UDim2.new(0, 0, 0, 22),
        BackgroundColor3 = Theme.ButtonBg,
        BorderSizePixel = 0,
        Font = Enum.Font.GothamMedium,
        Text = "  " .. selected,
        TextSize = 12,
        TextColor3 = Theme.TextWhite,
        TextXAlignment = Enum.TextXAlignment.Left,
        AutoButtonColor = false,
        ZIndex = 26,
        Parent = frame,
    })
    addCorner(mainBtn, 6)
    addStroke(mainBtn, Theme.CardStroke, 1)

    local arrow = create("TextLabel", {
        Size = UDim2.new(0, 20, 1, 0),
        Position = UDim2.new(1, -24, 0, 0),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        Text = "v",
        TextSize = 10,
        TextColor3 = Theme.TextMuted,
        ZIndex = 27,
        Parent = mainBtn,
    })

    local optList = create("Frame", {
        Size = UDim2.new(1, 0, 0, #options * 26 + 6),
        Position = UDim2.new(0, 0, 1, 4),
        BackgroundColor3 = Theme.CardBg,
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 40,
        Parent = mainBtn,
    })
    addCorner(optList, 6)
    addStroke(optList, Theme.CardStrokeFocus, 1)

    local listLayout = create("UIListLayout", {
        Padding = UDim.new(0, 2),
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Parent = optList,
    })

    for _, opt in ipairs(options) do
        local optBtn = create("TextButton", {
            Size = UDim2.new(1, -6, 0, 24),
            BackgroundColor3 = (opt == selected) and Theme.ButtonHover or Color3.fromRGB(0, 0, 0),
            BackgroundTransparency = (opt == selected) and 0 or 1,
            BorderSizePixel = 0,
            Font = Enum.Font.GothamMedium,
            Text = "  " .. opt,
            TextSize = 11,
            TextColor3 = (opt == selected) and Theme.TextWhite or Theme.TextMuted,
            TextXAlignment = Enum.TextXAlignment.Left,
            AutoButtonColor = false,
            ZIndex = 41,
            Parent = optList,
        })
        addCorner(optBtn, 4)

        optBtn.MouseButton1Click:Connect(function()
            selected = opt
            mainBtn.Text = "  " .. selected
            optList.Visible = false
            isOpen = false
            arrow.Text = "v"
            if callback then
                pcall(callback, selected)
            end
        end)
    end

    mainBtn.MouseButton1Click:Connect(function()
        isOpen = not isOpen
        optList.Visible = isOpen
        arrow.Text = isOpen and "^" or "v"
    end)
end

local function createKeybind(parent, labelText, defaultKeyName, callback)
    local curKeyName = defaultKeyName or "Insert"
    local listening = false
    keybindStates[labelText] = curKeyName

    local row = create("Frame", {
        Name = "Keybind_" .. labelText:gsub("%s+", ""),
        Size = UDim2.new(1, 0, 0, 28),
        BackgroundTransparency = 1,
        ZIndex = 16,
        Parent = parent,
    })

    local lbl = create("TextLabel", {
        Size = UDim2.new(1, -85, 1, 0),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium,
        Text = labelText,
        TextSize = 12,
        TextColor3 = Theme.TextWhite,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 16,
        Parent = row,
    })

    local btn = create("TextButton", {
        Size = UDim2.new(0, 80, 0, 24),
        Position = UDim2.new(1, -80, 0.5, -12),
        BackgroundColor3 = Theme.ButtonBg,
        BorderSizePixel = 0,
        Font = Enum.Font.GothamMedium,
        Text = "[" .. curKeyName .. "]",
        TextSize = 11,
        TextColor3 = Theme.TextWhite,
        AutoButtonColor = false,
        ZIndex = 16,
        Parent = row,
    })
    addCorner(btn, 4)
    local btnStroke = addStroke(btn, Theme.CardStroke, 1)

    btn.MouseButton1Click:Connect(function()
        if listening then return end
        listening = true
        btn.Text = "[...]"
        btn.TextColor3 = Theme.Accent
        btnStroke.Color = Theme.Accent

        local conn
        conn = UserInputService.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.Keyboard then
                curKeyName = input.KeyCode.Name
                btn.Text = "[" .. curKeyName .. "]"
                btn.TextColor3 = Theme.TextWhite
                btnStroke.Color = Theme.CardStroke
                listening = false
                keybindStates[labelText] = curKeyName
                conn:Disconnect()
                if callback then
                    pcall(callback, input.KeyCode, curKeyName, false)
                end
            elseif input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.MouseButton2 then
                curKeyName = (input.UserInputType == Enum.UserInputType.MouseButton2) and "RMB" or "LMB"
                btn.Text = "[" .. curKeyName .. "]"
                btn.TextColor3 = Theme.TextWhite
                btnStroke.Color = Theme.CardStroke
                listening = false
                keybindStates[labelText] = curKeyName
                conn:Disconnect()
                if callback then
                    pcall(callback, input.UserInputType, curKeyName, true)
                end
            end
        end)
    end)

    registeredKeybinds[labelText] = {
        Set = function(kName)
            curKeyName = kName
            btn.Text = "[" .. curKeyName .. "]"
            keybindStates[labelText] = curKeyName
            if Enum.KeyCode[kName] and callback then
                pcall(callback, Enum.KeyCode[kName], kName, false)
            end
        end,
        Get = function() return curKeyName end,
    }
end

local function createActionButton(parent, text, size, pos, callback, isPrimary)
    local btn = create("TextButton", {
        Size = size or UDim2.new(1, 0, 0, 32),
        Position = pos or UDim2.new(0, 0, 0, 0),
        BackgroundColor3 = isPrimary and Theme.Accent or Theme.ButtonBg,
        BorderSizePixel = 0,
        Font = Enum.Font.GothamBold,
        Text = text,
        TextSize = 12,
        TextColor3 = isPrimary and Color3.fromRGB(13, 13, 16) or Theme.TextWhite,
        AutoButtonColor = false,
        ZIndex = 16,
        Parent = parent,
    })
    addCorner(btn, 6)
    if not isPrimary then
        addStroke(btn, Theme.CardStroke, 1)
    end

    btn.MouseEnter:Connect(function()
        tween(btn, 0.15, { BackgroundColor3 = isPrimary and Color3.fromRGB(220, 220, 230) or Theme.ButtonHover })
    end)
    btn.MouseLeave:Connect(function()
        tween(btn, 0.15, { BackgroundColor3 = isPrimary and Theme.Accent or Theme.ButtonBg })
    end)

    btn.MouseButton1Click:Connect(function()
        if callback then
            pcall(callback)
        end
    end)

    return btn
end

local function createColorPicker(parent, titleText, defaultColor, callback)
    local curCol = defaultColor or Theme.Accent

    local frame = create("Frame", {
        Name = "ColorPicker_" .. titleText:gsub("%s+", ""),
        Size = UDim2.new(1, 0, 0, 48),
        BackgroundTransparency = 1,
        ZIndex = 16,
        Parent = parent,
    })

    local lbl = create("TextLabel", {
        Size = UDim2.new(1, -40, 0, 16),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium,
        Text = titleText,
        TextSize = 12,
        TextColor3 = Theme.TextWhite,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 16,
        Parent = frame,
    })

    local preview = create("Frame", {
        Size = UDim2.new(0, 28, 0, 16),
        Position = UDim2.new(1, -28, 0, 0),
        BackgroundColor3 = curCol,
        BorderSizePixel = 0,
        ZIndex = 16,
        Parent = frame,
    })
    addCorner(preview, 4)
    addStroke(preview, Theme.CardStroke, 1)

    local palette = create("Frame", {
        Size = UDim2.new(1, 0, 0, 20),
        Position = UDim2.new(0, 0, 0, 22),
        BackgroundTransparency = 1,
        ZIndex = 16,
        Parent = frame,
    })
    create("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        Padding = UDim.new(0, 6),
        Parent = palette,
    })

    local presets = {
        Color3.fromRGB(255, 255, 255),
        Color3.fromRGB(200, 200, 210),
        Color3.fromRGB(240, 70, 70),
        Color3.fromRGB(50, 220, 120),
        Color3.fromRGB(60, 150, 255),
        Color3.fromRGB(255, 210, 60),
        Color3.fromRGB(180, 80, 255),
    }

    for _, c in ipairs(presets) do
        local dot = create("TextButton", {
            Size = UDim2.new(0, 18, 0, 18),
            BackgroundColor3 = c,
            BorderSizePixel = 0,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 17,
            Parent = palette,
        })
        addCorner(dot, 4)

        dot.MouseButton1Click:Connect(function()
            curCol = c
            preview.BackgroundColor3 = curCol
            if callback then
                pcall(callback, curCol)
            end
        end)
    end
end

local function createInfoRow(parent, labelText, defaultVal)
    local row = create("Frame", {
        Size = UDim2.new(1, 0, 0, 24),
        BackgroundTransparency = 1,
        ZIndex = 16,
        Parent = parent,
    })

    local lbl = create("TextLabel", {
        Size = UDim2.new(0.6, 0, 1, 0),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium,
        Text = labelText,
        TextSize = 12,
        TextColor3 = Theme.TextMuted,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 16,
        Parent = row,
    })

    local valLbl = create("TextLabel", {
        Size = UDim2.new(0.4, 0, 1, 0),
        Position = UDim2.new(0.6, 0, 0, 0),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        Text = defaultVal or "-",
        TextSize = 12,
        TextColor3 = Theme.TextWhite,
        TextXAlignment = Enum.TextXAlignment.Right,
        ZIndex = 16,
        Parent = row,
    })

    return valLbl
end

local AimbotConfig = {
    Enabled = false,
    WallCheck = false,
    Key = Enum.UserInputType.MouseButton2,
    KeyName = "RMB",
    IsMouse = true,
    ShowFOV = false,
    AutoLock = false,
    Prediction = true,
    AutoShoot = false,
    FOV = 120,
    Smoothness = 5,
    PredictionAmount = 0.135,
    TeamCheck = false,
    LockBots = false,
    TargetPart = "Head",
    Priority = "Crosshair Priority",
    VisibilityCheck = false,
    DynamicFOV = false,
    HitChance = 100,
    MaxDistance = 1500,
}

local aimKeyHeld = false
local currentAimbotTarget = nil

local fovCircleFrame = create("Frame", {
    Name = "NovakFOVCircle",
    Size = UDim2.new(0, AimbotConfig.FOV * 2, 0, AimbotConfig.FOV * 2),
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.new(0.5, 0, 0.5, 0),
    BackgroundTransparency = 1,
    Visible = false,
    ZIndex = 100,
    Parent = ScreenGui,
})
addCorner(fovCircleFrame, 9999)
local fovStroke = addStroke(fovCircleFrame, Color3.fromRGB(255, 255, 255), 1.2)
fovStroke.Transparency = 0.5

local function isTargetAlive(model)
    if not model then return false end
    local hum = model:FindFirstChildOfClass("Humanoid")
    if hum and hum.Health > 0 then return true end
    local attrHp = model:GetAttribute("Health") or model:GetAttribute("hp") or model:GetAttribute("HP")
    if attrHp and tonumber(attrHp) and tonumber(attrHp) > 0 then return true end
    return false
end

local function getPlayerForCharacter(model)
    if not model then return nil end
    return Players:GetPlayerFromCharacter(model)
end

local function isTeammate(player)
    if not player or not LocalPlayer then return false end
    if player.Team and LocalPlayer.Team and player.Team == LocalPlayer.Team then return true end
    if player.TeamColor and LocalPlayer.TeamColor and player.TeamColor == LocalPlayer.TeamColor then return true end
    return false
end

local function isPartVisible(part, origin)
    if not part then return false end
    local cam = workspace.CurrentCamera
    if not cam then return false end
    local originPos = origin or cam.CFrame.Position
    local ignoreList = { LocalPlayer.Character, cam }
    local rayParams = RaycastParams.new()
    rayParams.FilterType = Enum.RaycastFilterType.Blacklist
    rayParams.FilterDescendantsInstances = ignoreList
    rayParams.IgnoreWater = true

    local dir = part.Position - originPos
    local result = workspace:Raycast(originPos, dir, rayParams)
    if not result then return true end
    if result.Instance and result.Instance:IsDescendantOf(part.Parent) then return true end
    return false
end

local function getTargetPart(character, partPref)
    if not character then return nil end
    if partPref == "Head" then
        return character:FindFirstChild("Head") or character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
    elseif partPref == "Torso" then
        return character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso") or character:FindFirstChild("HumanoidRootPart") or character:FindFirstChild("Head")
    elseif partPref == "Random" then
        local parts = { "Head", "UpperTorso", "Torso", "HumanoidRootPart" }
        for _, pName in ipairs(parts) do
            local found = character:FindFirstChild(pName)
            if found then return found end
        end
    end
    return character:FindFirstChild("Head") or character:FindFirstChild("HumanoidRootPart")
end

local function getPredictedPosition(character, part, originPos)
    if not part then return nil end
    local basePos = part.Position
    if not AimbotConfig.Prediction then
        return basePos
    end
    local rootPart = character:FindFirstChild("HumanoidRootPart") or part
    local vel = rootPart.Velocity
    local dt = AimbotConfig.PredictionAmount
    local dist = (originPos - basePos).Magnitude
    local dynamicLead = dt + (dist / 1400) * 0.04
    return basePos + (vel * dynamicLead)
end

local function getAimbotTarget()
    local cam = workspace.CurrentCamera
    if not cam then return nil end
    local mousePos = UserInputService:GetMouseLocation()
    local bestTarget = nil
    local bestScore = math.huge

    local function evaluateModel(model, isPlayerTarget, playerObj)
        if not model or not isTargetAlive(model) then return end
        if isPlayerTarget and AimbotConfig.TeamCheck and isTeammate(playerObj) then return end

        local targetPart = getTargetPart(model, AimbotConfig.TargetPart)
        if not targetPart then return end

        local screenPos, onScreen = cam:WorldToViewportPoint(targetPart.Position)
        if not onScreen or screenPos.Z <= 0 then return end

        local mouseDist = (Vector2.new(screenPos.X, screenPos.Y) - mousePos).Magnitude
        if mouseDist > AimbotConfig.FOV then return end

        local camDist = (cam.CFrame.Position - targetPart.Position).Magnitude
        if camDist > AimbotConfig.MaxDistance then return end

        if AimbotConfig.WallCheck and not isPartVisible(targetPart, cam.CFrame.Position) then
            return
        end

        local score = mouseDist
        if AimbotConfig.Priority == "Distance Priority" then
            score = camDist
        elseif AimbotConfig.Priority == "Health Priority" then
            local hum = model:FindFirstChildOfClass("Humanoid")
            score = hum and hum.Health or 100
        end

        if score < bestScore then
            bestScore = score
            bestTarget = {
                Character = model,
                Part = targetPart,
                IsPlayer = isPlayerTarget,
                Player = playerObj,
            }
        end
    end

    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character then
            evaluateModel(p.Character, true, p)
        end
    end

    if AimbotConfig.LockBots then
        for _, obj in ipairs(workspace:GetChildren()) do
            if obj:IsA("Model") and obj ~= LocalPlayer.Character and not Players:GetPlayerFromCharacter(obj) then
                if obj:FindFirstChildOfClass("Humanoid") then
                    evaluateModel(obj, false, nil)
                end
            end
        end
    end

    return bestTarget
end

local function updateAimbotCamera()
    if isScriptUnloaded then return end
    local cam = workspace.CurrentCamera
    if not cam then return end

    if AimbotConfig.ShowFOV then
        fovCircleFrame.Visible = true
        local mousePos = UserInputService:GetMouseLocation()
        fovCircleFrame.Position = UDim2.new(0, mousePos.X, 0, mousePos.Y)
        fovCircleFrame.Size = UDim2.new(0, AimbotConfig.FOV * 2, 0, AimbotConfig.FOV * 2)
    else
        fovCircleFrame.Visible = false
    end

    if not AimbotConfig.Enabled then
        currentAimbotTarget = nil
        return
    end

    local shouldAim = aimKeyHeld or AimbotConfig.AutoLock
    if not shouldAim then
        currentAimbotTarget = nil
        return
    end

    if not currentAimbotTarget or not isTargetAlive(currentAimbotTarget.Character) then
        currentAimbotTarget = getAimbotTarget()
    end

    if currentAimbotTarget and currentAimbotTarget.Character then
        local targetPart = getTargetPart(currentAimbotTarget.Character, AimbotConfig.TargetPart)
        if not targetPart then
            currentAimbotTarget = nil
            return
        end

        local aimPos = getPredictedPosition(currentAimbotTarget.Character, targetPart, cam.CFrame.Position)
        if aimPos then
            local targetCFrame = CFrame.lookAt(cam.CFrame.Position, aimPos)
            if AimbotConfig.Smoothness <= 1 then
                cam.CFrame = targetCFrame
            else
                local s = math.clamp(AimbotConfig.Smoothness, 1, 30)
                local alpha = math.clamp(1 / s, 0.04, 0.95)
                cam.CFrame = cam.CFrame:Lerp(targetCFrame, alpha)
            end
        end
    else
        currentAimbotTarget = nil
    end
end

pcall(function()
    RunService:BindToRenderStep("NovakAimbot", Enum.RenderPriority.Camera.Value + 1, updateAimbotCamera)
end)

trackConnection(UserInputService.InputBegan:Connect(function(input, gp)
    if gp or not AimbotConfig.Enabled then return end
    if (AimbotConfig.IsMouse and input.UserInputType == AimbotConfig.Key) or (not AimbotConfig.IsMouse and input.KeyCode == AimbotConfig.Key) then
        aimKeyHeld = true
    end
end))

trackConnection(UserInputService.InputEnded:Connect(function(input)
    if (AimbotConfig.IsMouse and input.UserInputType == AimbotConfig.Key) or (not AimbotConfig.IsMouse and input.KeyCode == AimbotConfig.Key) then
        aimKeyHeld = false
        currentAimbotTarget = nil
    end
end))

local GunConfig = {
    NoRecoil = false,
    NoSpread = false,
    InstantReload = false,
    Triggerbot = false,
}

local origRecoilTables = {}
local origSpreadTables = {}
local origReloadTables = {}

local function applyGCWeaponMods()
    if not getgc then return end
    pcall(function()
        for _, v in pairs(getgc(true)) do
            if type(v) == "table" then
                
                if GunConfig.NoRecoil then
                    for _, key in ipairs({
                        "Recoil", "recoil", "CameraRecoil", "cameraRecoil", "recoilControl", "RecoilControl",
                        "RecoilX", "RecoilY", "RecoilZ", "RecoilMin", "RecoilMax", "RecoilSpeed", "recoilSpeed",
                        "VisualRecoil", "RecoilDamper", "RecoilMultiplier", "Shake", "CameraShake", "Sway",
                        "Bobbing", "GunBob", "camRecoil", "viewmodelRecoil", "KickBack", "kickBack"
                    }) do
                        local val = rawget(v, key)
                        if val ~= nil and type(val) == "number" and val ~= 0 then
                            if origRecoilTables[v] == nil then origRecoilTables[v] = {} end
                            if origRecoilTables[v][key] == nil then origRecoilTables[v][key] = val end
                            rawset(v, key, 0)
                        elseif val ~= nil and typeof(val) == "Vector3" and val ~= Vector3.new(0, 0, 0) then
                            if origRecoilTables[v] == nil then origRecoilTables[v] = {} end
                            if origRecoilTables[v][key] == nil then origRecoilTables[v][key] = val end
                            rawset(v, key, Vector3.new(0, 0, 0))
                        end
                    end
                elseif next(origRecoilTables) ~= nil and origRecoilTables[v] ~= nil then
                    for k, oldVal in pairs(origRecoilTables[v]) do
                        rawset(v, k, oldVal)
                    end
                    origRecoilTables[v] = nil
                end

                if GunConfig.NoSpread then
                    for _, key in ipairs({
                        "Spread", "spread", "MinSpread", "MaxSpread", "BaseSpread", "CurrentSpread",
                        "DefaultSpread", "WalkSpread", "JumpSpread", "CrouchSpread", "HipSpread",
                        "AimSpread", "Cone", "BulletSpread", "Inaccuracy", "SpreadRecovery", "SpreadIncrement",
                        "SpreadDecay", "ShotSpread", "GunSpread", "bloom", "Bloom"
                    }) do
                        local val = rawget(v, key)
                        if val ~= nil and type(val) == "number" and val ~= 0 then
                            if origSpreadTables[v] == nil then origSpreadTables[v] = {} end
                            if origSpreadTables[v][key] == nil then origSpreadTables[v][key] = val end
                            rawset(v, key, 0)
                        end
                    end
                    if rawget(v, "Accuracy") ~= nil and type(rawget(v, "Accuracy")) == "number" then
                        rawset(v, "Accuracy", 100)
                    end
                elseif next(origSpreadTables) ~= nil and origSpreadTables[v] ~= nil then
                    for k, oldVal in pairs(origSpreadTables[v]) do
                        rawset(v, k, oldVal)
                    end
                    origSpreadTables[v] = nil
                end

                if GunConfig.InstantReload then
                    for _, key in ipairs({
                        "ReloadTime", "reloadTime", "ReloadDuration", "ReloadSpeed", "reloadSpeed",
                        "EmptyReloadTime", "TacticalReloadTime", "reload_time", "ReloadDelay"
                    }) do
                        local val = rawget(v, key)
                        if val ~= nil and type(val) == "number" then
                            if origReloadTables[v] == nil then origReloadTables[v] = {} end
                            if origReloadTables[v][key] == nil then origReloadTables[v][key] = val end
                            if key:lower():find("speed") then
                                rawset(v, key, 100)
                            else
                                rawset(v, key, 0.001)
                            end
                        end
                    end
                elseif next(origReloadTables) ~= nil and origReloadTables[v] ~= nil then
                    for k, oldVal in pairs(origReloadTables[v]) do
                        rawset(v, k, oldVal)
                    end
                    origReloadTables[v] = nil
                end
            end
        end
    end)
end

local isFiringMouseDown = false
local lastCamLookVector = nil

trackConnection(UserInputService.InputBegan:Connect(function(input, gp)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        isFiringMouseDown = true
        if workspace.CurrentCamera then
            lastCamLookVector = workspace.CurrentCamera.CFrame.LookVector
        end
    elseif input.KeyCode == Enum.KeyCode.R and GunConfig.InstantReload then
        
        task.spawn(function()
            applyGCWeaponMods()
            if LocalPlayer.Character then
                local hum = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
                local anim = hum and hum:FindFirstChildOfClass("Animator")
                if anim then
                    for _, track in ipairs(anim:GetPlayingAnimationTracks()) do
                        local animName = tostring(track.Animation and track.Animation.Name or ""):lower()
                        if animName:find("reload") or animName:find("mag") then
                            track:AdjustSpeed(25)
                        end
                    end
                end
            end
        end)
    end
end))

trackConnection(UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        isFiringMouseDown = false
        lastCamLookVector = nil
    end
end))

trackConnection(RunService.RenderStepped:Connect(function()
    if isScriptUnloaded or not GunConfig.NoRecoil then return end
    local cam = workspace.CurrentCamera
    if not cam then return end

    local mouseDelta = UserInputService:GetMouseDelta()
    if isFiringMouseDown and lastCamLookVector and math.abs(mouseDelta.Y) < 1.6 and math.abs(mouseDelta.X) < 1.6 then
        local curLook = cam.CFrame.LookVector
        local pitchDiff = curLook.Y - lastCamLookVector.Y
        if pitchDiff > 0.001 then
            
            local flatCam = CFrame.lookAt(cam.CFrame.Position, cam.CFrame.Position + Vector3.new(curLook.X, lastCamLookVector.Y, curLook.Z))
            cam.CFrame = cam.CFrame:Lerp(flatCam, 0.92)
        else
            lastCamLookVector = curLook
        end
    else
        lastCamLookVector = cam.CFrame.LookVector
    end
end))

local function hookToolAdded(char)
    if not char then return end
    trackConnection(char.ChildAdded:Connect(function(child)
        if child:IsA("Tool") and (GunConfig.NoRecoil or GunConfig.NoSpread or GunConfig.InstantReload) then
            task.wait(0.2)
            applyGCWeaponMods()
        end
    end))
end

if LocalPlayer.Character then hookToolAdded(LocalPlayer.Character) end
trackConnection(LocalPlayer.CharacterAdded:Connect(hookToolAdded))

local triggerbotConn = nil
local lastTriggerShotTick = 0

local function performVirtualShot(mousePos)
    local posX = mousePos and mousePos.X or (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize.X / 2 or 500)
    local posY = mousePos and mousePos.Y or (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize.Y / 2 or 350)

    if VirtualInputManager then
        pcall(function()
            VirtualInputManager:SendMouseButtonEvent(posX, posY, 0, true, game, 0)
            task.wait(0.02)
            VirtualInputManager:SendMouseButtonEvent(posX, posY, 0, false, game, 0)
        end)
    elseif mouse1click then
        pcall(mouse1click)
    elseif mouse1press then
        pcall(mouse1press)
        task.wait(0.02)
        pcall(mouse1release)
    end

    pcall(function()
        if LocalPlayer.Character then
            local tool = LocalPlayer.Character:FindFirstChildOfClass("Tool")
            if tool then
                tool:Activate()
            end
        end
    end)
end

local function updateTriggerbot(enabled)
    if triggerbotConn then
        pcall(function() triggerbotConn:Disconnect() end)
        triggerbotConn = nil
    end
    if not enabled then return end

    triggerbotConn = RunService.RenderStepped:Connect(function()
        if isScriptUnloaded or not GunConfig.Triggerbot then return end
        local cam = workspace.CurrentCamera
        if not cam then return end

        local now = tick()
        if now - lastTriggerShotTick < 0.07 then return end 

        local mousePos = UserInputService:GetMouseLocation()
        local ray = cam:ViewportPointToRay(mousePos.X, mousePos.Y)

        local rayParams = RaycastParams.new()
        rayParams.FilterType = Enum.RaycastFilterType.Blacklist
        rayParams.FilterDescendantsInstances = { LocalPlayer.Character, cam }
        rayParams.IgnoreWater = true

        local result = workspace:Raycast(ray.Origin, ray.Direction * 1200, rayParams)
        local hitInstance = result and result.Instance or (LocalPlayer:GetMouse() and LocalPlayer:GetMouse().Target)
        if not hitInstance then return end

        local targetModel = hitInstance:FindFirstAncestorOfClass("Model")
        if not targetModel or targetModel == LocalPlayer.Character then return end

        if isTargetAlive(targetModel) then
            local p = Players:GetPlayerFromCharacter(targetModel)
            local isTeammateTarget = p and isTeammate(p)
            if not (AimbotConfig.TeamCheck and isTeammateTarget) and (p ~= nil or AimbotConfig.LockBots) then
                lastTriggerShotTick = now
                performVirtualShot(mousePos)
            end
        end
    end)
    trackConnection(triggerbotConn)
end

do
local AimPage = CategoryPages["Aim"]
local colWidth = 350

local aimLeft = create("Frame", {
    Size = UDim2.new(0, colWidth, 0, 0),
    Position = UDim2.new(0, 0, 0, 0),
    AutomaticSize = Enum.AutomaticSize.Y,
    BackgroundTransparency = 1,
    ZIndex = 14,
    Parent = AimPage,
})
create("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder, Parent = aimLeft })

local aimRight = create("Frame", {
    Size = UDim2.new(0, colWidth, 0, 0),
    Position = UDim2.new(0, 366, 0, 0),
    AutomaticSize = Enum.AutomaticSize.Y,
    BackgroundTransparency = 1,
    ZIndex = 14,
    Parent = AimPage,
})
create("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder, Parent = aimRight })

local _, aimContent = createSection(aimLeft, "Aimbot Core", UDim2.new(1, 0, 0, 0))
create("UIListLayout", { Padding = UDim.new(0, 6), Parent = aimContent })
createToggle(aimContent, "Enable Aimbot", false, function(v)
    AimbotConfig.Enabled = v
    if not v then currentAimbotTarget = nil end
end)
createToggle(aimContent, "Wall Check", AimbotConfig.WallCheck, function(v)
    AimbotConfig.WallCheck = v
end)
createKeybind(aimContent, "Aimbot Keybind", AimbotConfig.KeyName, function(key, name, isMouse)
    AimbotConfig.Key = key
    AimbotConfig.KeyName = name
    AimbotConfig.IsMouse = isMouse
end)
createToggle(aimContent, "Show FOV Circle", false, function(v)
    AimbotConfig.ShowFOV = v
end)
createToggle(aimContent, "Auto Lock (Dans FOV)", false, function(v)
    AimbotConfig.AutoLock = v
end)
createToggle(aimContent, "Aim Prediction", true, function(v)
    AimbotConfig.Prediction = v
end)
createToggle(aimContent, "Auto Shoot", false, function(v)
    AimbotConfig.AutoShoot = v
end)
createSlider(aimContent, "Aimbot FOV", AimbotConfig.FOV, 20, 360, "px", function(v)
    AimbotConfig.FOV = v
end)
createSlider(aimContent, "Smoothness", AimbotConfig.Smoothness, 1, 20, "lerp", function(v)
    AimbotConfig.Smoothness = v
end)
createSlider(aimContent, "Prediction (Lead)", 135, 10, 300, "ms", function(v)
    AimbotConfig.PredictionAmount = v / 1000
end)

local _, filterContent = createSection(aimLeft, "Aimbot Filters", UDim2.new(1, 0, 0, 0))
create("UIListLayout", { Padding = UDim.new(0, 6), Parent = filterContent })
createToggle(filterContent, "Team Check", false, function(v)
    AimbotConfig.TeamCheck = v
end)
createToggle(filterContent, "Lock Bots (PNJ)", false, function(v)
    AimbotConfig.LockBots = v
end)
createDropdown(filterContent, "Target Part", { "Head", "Torso", "Random" }, function(v)
    AimbotConfig.TargetPart = v
end)
createDropdown(filterContent, "Target Priority", { "Crosshair Priority", "Distance Priority", "Health Priority" }, function(v)
    AimbotConfig.Priority = v
end)

local _, gunUtilContent = createSection(aimRight, "Gun Utilities", UDim2.new(1, 0, 0, 0))
create("UIListLayout", { Padding = UDim.new(0, 6), Parent = gunUtilContent })
createToggle(gunUtilContent, "No Recoil (Super Boosted)", false, function(v)
    GunConfig.NoRecoil = v
    applyGCWeaponMods()
    if v then
        showNotification("No Recoil Super Boosted Active !", Theme.Accent)
    end
end)
createToggle(gunUtilContent, "No Spread (100% Precision)", false, function(v)
    GunConfig.NoSpread = v
    applyGCWeaponMods()
    if v then
        showNotification("No Spread Laser Active !", Theme.Accent)
    end
end)
createToggle(gunUtilContent, "Fast / Instant Reload", false, function(v)
    GunConfig.InstantReload = v
    applyGCWeaponMods()
    if v then
        showNotification("Fast / Instant Reload Active !", Theme.Accent)
    end
end)
createToggle(gunUtilContent, "Vrai Triggerbot (Auto Shoot)", false, function(v)
    GunConfig.Triggerbot = v
    updateTriggerbot(v)
    if v then
        showNotification("Triggerbot Automatique Active !", Theme.Accent)
    end
end)

local _, advAimContent = createSection(aimRight, "Targeting Settings", UDim2.new(1, 0, 0, 0))
create("UIListLayout", { Padding = UDim.new(0, 6), Parent = advAimContent })
createToggle(advAimContent, "Visibility Check", false, function(v)
    AimbotConfig.VisibilityCheck = v
end)
createToggle(advAimContent, "Dynamic FOV", false, function(v)
    AimbotConfig.DynamicFOV = v
end)
createSlider(advAimContent, "Hit Chance", 100, 10, 100, "%", function(v)
    AimbotConfig.HitChance = v
end)
createSlider(advAimContent, "Max Target Dist", 1500, 100, 3000, "studs", function(v)
    AimbotConfig.MaxDistance = v
end)
end

local ESPConfig = {
    Enabled = false,
    TeamCheck = false,
    NPC = false,
    Box = false,
    Skeleton = false,
    Health = false,
    PV = false,
    Head = false,
    Name = false,
    Dist = false,
    AFK = false,
    Tracer = false,
    TracerOrigin = "Bottom",
    Glow = false,
    MaxDistance = 1000,
    Color = Color3.fromRGB(255, 255, 255),
    BotColor = Color3.fromRGB(200, 200, 210),
}

local CrosshairConfig = {
    Enabled = false,
    Lines = true,
    Dot = false,
    Size = 14,
    Thickness = 2,
    Color = Color3.fromRGB(255, 255, 255),
}

local targetFOV = 70
local isFOVForced = false

local crosshairGui = create("Frame", {
    Name = "NovakCrosshair_" .. sessionKey,
    Size = UDim2.new(1, 0, 1, 0),
    BackgroundTransparency = 1,
    Visible = false,
    ZIndex = 300,
    Parent = ScreenGui,
})

local chFrames = {
    Left = create("Frame", { BorderSizePixel = 0, BackgroundColor3 = CrosshairConfig.Color, Parent = crosshairGui }),
    Right = create("Frame", { BorderSizePixel = 0, BackgroundColor3 = CrosshairConfig.Color, Parent = crosshairGui }),
    Top = create("Frame", { BorderSizePixel = 0, BackgroundColor3 = CrosshairConfig.Color, Parent = crosshairGui }),
    Bottom = create("Frame", { BorderSizePixel = 0, BackgroundColor3 = CrosshairConfig.Color, Parent = crosshairGui }),
    Dot = create("Frame", { BorderSizePixel = 0, BackgroundColor3 = CrosshairConfig.Color, Visible = false, Parent = crosshairGui }),
}
addCorner(chFrames.Dot, 2)

local function updateCrosshair()
    if not crosshairGui then return end
    crosshairGui.Visible = CrosshairConfig.Enabled
    local s = CrosshairConfig.Size
    local t = CrosshairConfig.Thickness
    local col = CrosshairConfig.Color
    local gap = CrosshairConfig.Dot and 3 or 0
    local half = math.max(math.floor(s / 2), 2)
    local ht = math.floor(t / 2)
    local linesVis = CrosshairConfig.Lines

    chFrames.Left.Size = UDim2.new(0, half, 0, t)
    chFrames.Left.Position = UDim2.new(0.5, -gap - half, 0.5, -ht)
    chFrames.Left.BackgroundColor3 = col
    chFrames.Left.Visible = linesVis

    chFrames.Right.Size = UDim2.new(0, half, 0, t)
    chFrames.Right.Position = UDim2.new(0.5, gap, 0.5, -ht)
    chFrames.Right.BackgroundColor3 = col
    chFrames.Right.Visible = linesVis

    chFrames.Top.Size = UDim2.new(0, t, 0, half)
    chFrames.Top.Position = UDim2.new(0.5, -ht, 0.5, -gap - half)
    chFrames.Top.BackgroundColor3 = col
    chFrames.Top.Visible = linesVis

    chFrames.Bottom.Size = UDim2.new(0, t, 0, half)
    chFrames.Bottom.Position = UDim2.new(0.5, -ht, 0.5, gap)
    chFrames.Bottom.BackgroundColor3 = col
    chFrames.Bottom.Visible = linesVis

    local dotSize = math.max(t + 2, 4)
    local hDot = math.floor(dotSize / 2)
    chFrames.Dot.Size = UDim2.new(0, dotSize, 0, dotSize)
    chFrames.Dot.Position = UDim2.new(0.5, -hDot, 0.5, -hDot)
    chFrames.Dot.BackgroundColor3 = col
    chFrames.Dot.Visible = CrosshairConfig.Dot
end

pcall(function()
    RunService:BindToRenderStep("NovakFOV", Enum.RenderPriority.Camera.Value + 1, function()
        if not isScriptUnloaded and isFOVForced and workspace.CurrentCamera then
            workspace.CurrentCamera.FieldOfView = targetFOV
        end
    end)
end)

local ESP_Objects = {}
local espOverlayGui = create("ScreenGui", {
    Name = "NovakESP_" .. sessionKey,
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    DisplayOrder = 998,
    IgnoreGuiInset = true,
})
protectGui(espOverlayGui)
safeParentGui(espOverlayGui, GuiParent)

local function CleanPlayerESP(playerOrModel)
    local data = ESP_Objects[playerOrModel]
    if not data then return end
    if data.conn then pcall(function() data.conn:Disconnect() end) end
    if data.box then pcall(function() data.box:Destroy() end) end
    if data.nameLabel then pcall(function() data.nameLabel:Destroy() end) end
    if data.distLabel then pcall(function() data.distLabel:Destroy() end) end
    if data.afkLabel then pcall(function() data.afkLabel:Destroy() end) end
    if data.highlight then pcall(function() data.highlight:Destroy() end) end
    if data.healthBg then pcall(function() data.healthBg:Destroy() end) end
    if data.healthPvText then pcall(function() data.healthPvText:Destroy() end) end
    if data.tracerLine then pcall(function() data.tracerLine:Destroy() end) end
    if data.headNeckLine then pcall(function() data.headNeckLine:Destroy() end) end
    if data.headHexLines then
        for _, l in ipairs(data.headHexLines) do
            pcall(function() l:Destroy() end)
        end
    end
    if data.skeletonLines then
        for _, l in ipairs(data.skeletonLines) do
            pcall(function() l:Destroy() end)
        end
    end
    if data.skeletonFolder then pcall(function() data.skeletonFolder:Destroy() end) end
    ESP_Objects[playerOrModel] = nil
end

local function ClearAllESP()
    for obj in pairs(ESP_Objects) do
        CleanPlayerESP(obj)
    end
end

local function CreateESPForTarget(targetInstance, customName, isPlayer)
    if not targetInstance or ESP_Objects[targetInstance] then return end
    if isPlayer and targetInstance == LocalPlayer then return end

    local char = isPlayer and targetInstance.Character or targetInstance
    if not char then return end

    local initialColor = ESPConfig.Color

    local box = create("Frame", {
        BorderSizePixel = 0,
        BackgroundColor3 = initialColor,
        BackgroundTransparency = 1,
        Visible = false,
        Parent = espOverlayGui,
    })
    local boxStroke = addStroke(box, initialColor, 1.2)

    local nameLabel = create("TextLabel", {
        Visible = false,
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextStrokeTransparency = 0,
        TextStrokeColor3 = Color3.fromRGB(0, 0, 0),
        TextColor3 = initialColor,
        Text = customName or (targetInstance.DisplayName or targetInstance.Name),
        Parent = espOverlayGui,
    })

    local distLabel = create("TextLabel", {
        Visible = false,
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium,
        TextSize = 10,
        TextStrokeTransparency = 0,
        TextStrokeColor3 = Color3.fromRGB(0, 0, 0),
        TextColor3 = initialColor,
        Parent = espOverlayGui,
    })

    local afkLabel = create("TextLabel", {
        Visible = false,
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        TextStrokeTransparency = 0,
        TextStrokeColor3 = Color3.fromRGB(0, 0, 0),
        TextColor3 = Color3.fromRGB(255, 75, 75),
        Text = "[AFK]",
        Parent = espOverlayGui,
    })

    local healthBg = create("Frame", {
        Name = "HealthBg",
        Visible = false,
        BackgroundColor3 = Color3.fromRGB(20, 20, 25),
        BorderSizePixel = 0,
        Parent = espOverlayGui,
    })
    local healthBar = create("Frame", {
        Name = "HealthBar",
        BorderSizePixel = 0,
        BackgroundColor3 = Color3.fromRGB(50, 220, 120),
        Parent = healthBg,
    })

    local healthPvText = create("TextLabel", {
        Name = "HealthPVText",
        Visible = false,
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        TextStrokeTransparency = 0,
        TextStrokeColor3 = Color3.fromRGB(0, 0, 0),
        TextColor3 = Color3.fromRGB(50, 220, 120),
        Parent = espOverlayGui,
    })

    local tracerLine = create("Frame", {
        Visible = false,
        BorderSizePixel = 0,
        BackgroundColor3 = initialColor,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Parent = espOverlayGui,
    })

    local headHexLines = {}
    for i = 1, 6 do
        headHexLines[i] = create("Frame", {
            BorderSizePixel = 0,
            BackgroundColor3 = initialColor,
            AnchorPoint = Vector2.new(0.5, 0.5),
            Visible = false,
            Parent = espOverlayGui,
        })
    end

    local headNeckLine = create("Frame", {
        BorderSizePixel = 0,
        BackgroundColor3 = initialColor,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Visible = false,
        Parent = espOverlayGui,
    })

    local skeletonFolder = create("Folder", {
        Name = "Skeleton_" .. (customName or targetInstance.Name),
        Parent = espOverlayGui,
    })
    local skeletonLines = {}

    local highlight = create("Highlight", {
        FillColor = initialColor,
        OutlineColor = initialColor,
        FillTransparency = 0.5,
        OutlineTransparency = 0,
        DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
        Enabled = false,
        Parent = nil,
    })

    local data = {
        box = box,
        boxStroke = boxStroke,
        nameLabel = nameLabel,
        distLabel = distLabel,
        afkLabel = afkLabel,
        healthBg = healthBg,
        healthBar = healthBar,
        healthPvText = healthPvText,
        tracerLine = tracerLine,
        headHexLines = headHexLines,
        headNeckLine = headNeckLine,
        skeletonFolder = skeletonFolder,
        skeletonLines = skeletonLines,
        highlight = highlight,
        conn = nil,
    }
    ESP_Objects[targetInstance] = data

    local lastHp = -1

    data.conn = RunService.RenderStepped:Connect(function()
        if isScriptUnloaded or not ESPConfig.Enabled then
            box.Visible = false
            nameLabel.Visible = false
            distLabel.Visible = false
            afkLabel.Visible = false
            healthBg.Visible = false
            healthPvText.Visible = false
            tracerLine.Visible = false
            headNeckLine.Visible = false
            for _, l in ipairs(headHexLines) do l.Visible = false end
            for _, l in ipairs(skeletonLines) do l.Visible = false end
            if highlight.Parent ~= nil then highlight.Parent = nil end
            return
        end

        local currentTarget = isPlayer and targetInstance.Character or targetInstance
        if not currentTarget or not currentTarget.Parent or not isTargetAlive(currentTarget) then
            box.Visible = false
            nameLabel.Visible = false
            distLabel.Visible = false
            afkLabel.Visible = false
            healthBg.Visible = false
            healthPvText.Visible = false
            tracerLine.Visible = false
            headNeckLine.Visible = false
            for _, l in ipairs(headHexLines) do l.Visible = false end
            for _, l in ipairs(skeletonLines) do l.Visible = false end
            if highlight.Parent ~= nil then highlight.Parent = nil end
            return
        end

        if isPlayer and ESPConfig.TeamCheck and isTeammate(targetInstance) then
            box.Visible = false
            nameLabel.Visible = false
            distLabel.Visible = false
            afkLabel.Visible = false
            healthBg.Visible = false
            healthPvText.Visible = false
            tracerLine.Visible = false
            headNeckLine.Visible = false
            for _, l in ipairs(headHexLines) do l.Visible = false end
            for _, l in ipairs(skeletonLines) do l.Visible = false end
            if highlight.Parent ~= nil then highlight.Parent = nil end
            return
        end

        local cam = workspace.CurrentCamera
        if not cam then return end

        local hrp = currentTarget:FindFirstChild("HumanoidRootPart") or currentTarget:FindFirstChild("Torso") or currentTarget:FindFirstChild("Head")
        if not hrp then return end

        local myPos = cam.CFrame.Position
        local dist = (myPos - hrp.Position).Magnitude
        if dist > (ESPConfig.MaxDistance or 1000) then
            box.Visible = false
            nameLabel.Visible = false
            distLabel.Visible = false
            afkLabel.Visible = false
            healthBg.Visible = false
            healthPvText.Visible = false
            tracerLine.Visible = false
            headNeckLine.Visible = false
            for _, l in ipairs(headHexLines) do l.Visible = false end
            for _, l in ipairs(skeletonLines) do l.Visible = false end
            return
        end

        local screenPos, onScreen = cam:WorldToViewportPoint(hrp.Position)
        if not onScreen or screenPos.Z <= 0 then
            box.Visible = false
            nameLabel.Visible = false
            distLabel.Visible = false
            afkLabel.Visible = false
            healthBg.Visible = false
            healthPvText.Visible = false
            tracerLine.Visible = false
            headNeckLine.Visible = false
            for _, l in ipairs(headHexLines) do l.Visible = false end
            for _, l in ipairs(skeletonLines) do l.Visible = false end
            return
        end

        local targetColor = isPlayer and ESPConfig.Color or ESPConfig.BotColor
        local height = math.clamp(1600 / math.max(dist, 4), 16, 450)
        local width = height / 1.65

        if ESPConfig.Box then
            box.Visible = true
            box.Size = UDim2.new(0, width, 0, height)
            box.Position = UDim2.new(0, screenPos.X - width / 2, 0, screenPos.Y - height / 2)
            boxStroke.Color = targetColor
        else
            box.Visible = false
        end

        local isAfk = false
        if ESPConfig.AFK then
            if currentTarget:FindFirstChildOfClass("ForceField")
                or currentTarget:FindFirstChild("ForceField")
                or currentTarget:FindFirstChild("Shield")
                or currentTarget:FindFirstChild("SpawnShield")
                or currentTarget:FindFirstChild("Invincible")
                or currentTarget:FindFirstChild("Invincibility")
                or currentTarget:FindFirstChild("SafeZone")
                or currentTarget:FindFirstChild("GodMode")
                or currentTarget:FindFirstChild("Protection")
                or currentTarget:GetAttribute("AFK") == true
                or currentTarget:GetAttribute("Invincible") == true
                or currentTarget:GetAttribute("Safe") == true
                or currentTarget:GetAttribute("Protected") == true
                or currentTarget:GetAttribute("SpawnProtection") == true
                or currentTarget:GetAttribute("Invisible") == true then
                isAfk = true
            else
                local headPart = currentTarget:FindFirstChild("Head")
                local torsoPart = currentTarget:FindFirstChild("UpperTorso") or currentTarget:FindFirstChild("Torso")
                if headPart and headPart:IsA("BasePart") and headPart.Transparency >= 0.85 then
                    isAfk = true
                elseif torsoPart and torsoPart:IsA("BasePart") and torsoPart.Transparency >= 0.85 then
                    isAfk = true
                end
            end
        end

        if ESPConfig.AFK and isAfk then
            afkLabel.Visible = true
            local afkOffsetY = height / 2 + 16
            if ESPConfig.Name then
                afkOffsetY = height / 2 + 30
            end
            afkLabel.Position = UDim2.new(0, screenPos.X - 50, 0, screenPos.Y - afkOffsetY)
            afkLabel.Size = UDim2.new(0, 100, 0, 14)
            afkLabel.Text = "[AFK]"
            afkLabel.TextColor3 = Color3.fromRGB(255, 75, 75)
        else
            afkLabel.Visible = false
        end

        if ESPConfig.Name then
            nameLabel.Visible = true
            nameLabel.Position = UDim2.new(0, screenPos.X - 100, 0, screenPos.Y - height / 2 - 16)
            nameLabel.Size = UDim2.new(0, 200, 0, 16)
            if ESPConfig.AFK and isAfk then
                nameLabel.Text = (customName or (targetInstance.DisplayName or targetInstance.Name)) .. " [AFK]"
                nameLabel.TextColor3 = Color3.fromRGB(255, 75, 75)
            else
                nameLabel.Text = customName or (targetInstance.DisplayName or targetInstance.Name)
                nameLabel.TextColor3 = targetColor
            end
        else
            nameLabel.Visible = false
        end

        if ESPConfig.Dist then
            distLabel.Visible = true
            distLabel.Position = UDim2.new(0, screenPos.X - 60, 0, screenPos.Y + height / 2 + 2)
            distLabel.Size = UDim2.new(0, 120, 0, 14)
            distLabel.Text = math.floor(dist) .. "m"
            distLabel.TextColor3 = targetColor
        else
            distLabel.Visible = false
        end

        local hum = currentTarget:FindFirstChildOfClass("Humanoid")
        local curHealth = hum and hum.Health or 100
        local maxHealth = hum and math.max(hum.MaxHealth, 1) or 100
        local attrHp = currentTarget:GetAttribute("Health") or currentTarget:GetAttribute("hp") or currentTarget:GetAttribute("HP")
        local attrMaxHp = currentTarget:GetAttribute("MaxHealth") or currentTarget:GetAttribute("maxHealth") or currentTarget:GetAttribute("MaxHP")
        if attrHp and tonumber(attrHp) then
            curHealth = tonumber(attrHp)
            if attrMaxHp and tonumber(attrMaxHp) then
                maxHealth = math.max(tonumber(attrMaxHp), 1)
            end
        end
        local healthPct = math.clamp(curHealth / maxHealth, 0, 1)

        if ESPConfig.Health then
            healthBg.Visible = true
            local barWidth = 3
            healthBg.Size = UDim2.new(0, barWidth, 0, height)
            healthBg.Position = UDim2.new(0, screenPos.X - width / 2 - 6, 0, screenPos.Y - height / 2)
            healthBar.Size = UDim2.new(1, 0, healthPct, 0)
            healthBar.Position = UDim2.new(0, 0, 1 - healthPct, 0)
            local r = math.floor(math.clamp(2 * (1 - healthPct), 0, 1) * 255)
            local g = math.floor(math.clamp(2 * healthPct, 0, 1) * 255)
            healthBar.BackgroundColor3 = Color3.fromRGB(r, g, 50)
        else
            healthBg.Visible = false
        end

        if ESPConfig.PV then
            local curHpInt = math.floor(curHealth + 0.5)
            healthPvText.Visible = true
            if lastHp ~= curHpInt then
                lastHp = curHpInt
                healthPvText.Text = tostring(curHpInt) .. " PV"
                local r = math.floor(math.clamp(2 * (1 - healthPct), 0, 1) * 255)
                local g = math.floor(math.clamp(2 * healthPct, 0, 1) * 255)
                healthPvText.TextColor3 = Color3.fromRGB(r, g, 60)
            end
            healthPvText.Size = UDim2.new(0, 48, 0, 14)
            healthPvText.Position = UDim2.new(0, screenPos.X - width / 2 - 28, 0, screenPos.Y + height / 2 + 2)
        else
            healthPvText.Visible = false
        end

        local head = currentTarget:FindFirstChild("Head")
        if ESPConfig.Head and head and head:IsA("BasePart") then
            local headCenterPos, headCenterOn = cam:WorldToViewportPoint(head.Position)
            if headCenterOn and headCenterPos.Z > 0 then
                local headWidth = (head.Size and head.Size.X > 0.1) and (head.Size.X * 0.52) or 0.65
                local headEdgePos = cam:WorldToViewportPoint(head.Position + cam.CFrame.RightVector * headWidth)
                local projRadius = (Vector2.new(headEdgePos.X, headEdgePos.Y) - Vector2.new(headCenterPos.X, headCenterPos.Y)).Magnitude
                local hRadius = math.clamp(projRadius, 1.2, 26)
                local lineThickness = (hRadius < 3.5) and 1 or 1.5

                local hexPoints = {}
                for i = 0, 5 do
                    local ang = math.rad(i * 60)
                    hexPoints[i + 1] = Vector2.new(
                        headCenterPos.X + math.cos(ang) * hRadius,
                        headCenterPos.Y + math.sin(ang) * hRadius
                    )
                end
                for i = 1, 6 do
                    local p1 = hexPoints[i]
                    local p2 = hexPoints[(i % 6) + 1]
                    local mid = (p1 + p2) * 0.5
                    local d = (p2 - p1).Magnitude
                    local a = math.deg(math.atan2(p2.Y - p1.Y, p2.X - p1.X))
                    local l = headHexLines[i]
                    l.BackgroundColor3 = targetColor
                    l.Size = UDim2.new(0, d + 0.5, 0, lineThickness)
                    l.Position = UDim2.new(0, mid.X, 0, mid.Y)
                    l.Rotation = a
                    l.Visible = true
                end

                local torsoPart = currentTarget:FindFirstChild("UpperTorso") or currentTarget:FindFirstChild("Torso") or currentTarget:FindFirstChild("HumanoidRootPart")
                if torsoPart and torsoPart:IsA("BasePart") then
                    local torsoPos, torsoOn = cam:WorldToViewportPoint(torsoPart.Position)
                    if torsoOn and torsoPos.Z > 0 then
                        local bottomCenter = Vector2.new(headCenterPos.X, headCenterPos.Y + hRadius * 0.866)
                        local endPt = Vector2.new(torsoPos.X, torsoPos.Y)
                        local neckDist = (endPt - bottomCenter).Magnitude
                        if neckDist > 2.5 then
                            local neckAng = math.deg(math.atan2(endPt.Y - bottomCenter.Y, endPt.X - bottomCenter.X))
                            local neckMid = (bottomCenter + endPt) * 0.5
                            headNeckLine.Visible = true
                            headNeckLine.BackgroundColor3 = targetColor
                            headNeckLine.Size = UDim2.new(0, neckDist, 0, lineThickness)
                            headNeckLine.Position = UDim2.new(0, neckMid.X, 0, neckMid.Y)
                            headNeckLine.Rotation = neckAng
                        else
                            headNeckLine.Visible = false
                        end
                    else
                        headNeckLine.Visible = false
                    end
                else
                    headNeckLine.Visible = false
                end
            else
                for _, l in ipairs(headHexLines) do l.Visible = false end
                headNeckLine.Visible = false
            end
        else
            for _, l in ipairs(headHexLines) do l.Visible = false end
            headNeckLine.Visible = false
        end

        if ESPConfig.Skeleton then
            local function resolveLimb(name)
                local p = currentTarget:FindFirstChild(name)
                if p and p:IsA("BasePart") then return p end
                if name == "UpperTorso" or name == "LowerTorso" then
                    local alt = currentTarget:FindFirstChild("Torso") or currentTarget:FindFirstChild("HumanoidRootPart")
                    if alt and alt:IsA("BasePart") then return alt end
                elseif name == "Torso" then
                    local alt = currentTarget:FindFirstChild("UpperTorso") or currentTarget:FindFirstChild("LowerTorso") or currentTarget:FindFirstChild("HumanoidRootPart")
                    if alt and alt:IsA("BasePart") then return alt end
                elseif name == "Left Arm" or name == "LeftArm" then
                    local alt = currentTarget:FindFirstChild("LeftArm") or currentTarget:FindFirstChild("Left Upper Arm") or currentTarget:FindFirstChild("LeftUpperArm") or currentTarget:FindFirstChild("Left Arm")
                    if alt and alt:IsA("BasePart") then return alt end
                elseif name == "Right Arm" or name == "RightArm" then
                    local alt = currentTarget:FindFirstChild("RightArm") or currentTarget:FindFirstChild("Right Upper Arm") or currentTarget:FindFirstChild("RightUpperArm") or currentTarget:FindFirstChild("Right Arm")
                    if alt and alt:IsA("BasePart") then return alt end
                elseif name == "Left Leg" or name == "LeftLeg" then
                    local alt = currentTarget:FindFirstChild("LeftLeg") or currentTarget:FindFirstChild("Left Upper Leg") or currentTarget:FindFirstChild("LeftUpperLeg") or currentTarget:FindFirstChild("Left Leg")
                    if alt and alt:IsA("BasePart") then return alt end
                elseif name == "Right Leg" or name == "RightLeg" then
                    local alt = currentTarget:FindFirstChild("RightLeg") or currentTarget:FindFirstChild("Right Upper Leg") or currentTarget:FindFirstChild("RightUpperLeg") or currentTarget:FindFirstChild("Right Leg")
                    if alt and alt:IsA("BasePart") then return alt end
                end
                return nil
            end

            local isR15 = (hum and hum.RigType == Enum.HumanoidRigType.R15) or (currentTarget:FindFirstChild("UpperTorso") ~= nil)
            local joints = isR15 and {
                {"Head", "UpperTorso"}, {"UpperTorso", "LowerTorso"},
                {"UpperTorso", "LeftUpperArm"}, {"LeftUpperArm", "LeftLowerArm"}, {"LeftLowerArm", "LeftHand"},
                {"UpperTorso", "RightUpperArm"}, {"RightUpperArm", "RightLowerArm"}, {"RightLowerArm", "RightHand"},
                {"LowerTorso", "LeftUpperLeg"}, {"LeftUpperLeg", "LeftLowerLeg"}, {"LeftLowerLeg", "LeftFoot"},
                {"LowerTorso", "RightUpperLeg"}, {"RightUpperLeg", "RightLowerLeg"}, {"RightLowerLeg", "RightFoot"}
            } or {
                {"Head", "Torso"},
                {"Torso", "Left Arm"}, {"Torso", "Right Arm"},
                {"Torso", "Left Leg"}, {"Torso", "Right Leg"}
            }

            local lineIdx = 0
            for _, pair in ipairs(joints) do
                local isHeadJoint = (pair[1] == "Head" or pair[2] == "Head")
                if not (ESPConfig.Head and isHeadJoint) then
                    local p1Part = resolveLimb(pair[1])
                    local p2Part = resolveLimb(pair[2])
                    if p1Part and p2Part then
                        local p1Pos, onScreen1 = cam:WorldToViewportPoint(p1Part.Position)
                        local p2Pos, onScreen2 = cam:WorldToViewportPoint(p2Part.Position)
                        if (onScreen1 or onScreen2) and p1Pos.Z > 0 and p2Pos.Z > 0 then
                            lineIdx = lineIdx + 1
                            local line = skeletonLines[lineIdx]
                            if not line then
                                line = create("Frame", {
                                    BorderSizePixel = 0,
                                    AnchorPoint = Vector2.new(0.5, 0.5),
                                    Parent = skeletonFolder,
                                })
                                skeletonLines[lineIdx] = line
                            end
                            local distance = (Vector2.new(p2Pos.X, p2Pos.Y) - Vector2.new(p1Pos.X, p1Pos.Y)).Magnitude
                            local angle = math.atan2(p2Pos.Y - p1Pos.Y, p2Pos.X - p1Pos.X)
                            line.BackgroundColor3 = targetColor
                            line.Size = UDim2.new(0, distance, 0, 1.5)
                            line.Position = UDim2.new(0, (p1Pos.X + p2Pos.X) / 2, 0, (p1Pos.Y + p2Pos.Y) / 2)
                            line.Rotation = math.deg(angle)
                            line.Visible = true
                        end
                    end
                end
            end

            for i = lineIdx + 1, #skeletonLines do
                skeletonLines[i].Visible = false
            end
        else
            for _, line in ipairs(skeletonLines) do
                line.Visible = false
            end
        end

        if ESPConfig.Tracer then
            local vp = cam.ViewportSize
            local originPos = Vector2.new(vp.X / 2, vp.Y)
            if ESPConfig.TracerOrigin == "Center" then
                originPos = Vector2.new(vp.X / 2, vp.Y / 2)
            elseif ESPConfig.TracerOrigin == "Mouse" then
                originPos = UserInputService:GetMouseLocation()
            end
            local targetPos = Vector2.new(screenPos.X, screenPos.Y + height / 2)
            local distance = (targetPos - originPos).Magnitude
            local angle = math.atan2(targetPos.Y - originPos.Y, targetPos.X - originPos.X)

            tracerLine.Visible = true
            tracerLine.Size = UDim2.new(0, distance, 0, 1.5)
            tracerLine.Position = UDim2.new(0, (originPos.X + targetPos.X) / 2, 0, (originPos.Y + targetPos.Y) / 2)
            tracerLine.Rotation = math.deg(angle)
            tracerLine.BackgroundColor3 = targetColor
        else
            tracerLine.Visible = false
        end

        if ESPConfig.Glow then
            if highlight.Parent ~= currentTarget then
                highlight.Parent = currentTarget
            end
            highlight.Enabled = true
            highlight.FillColor = targetColor
            highlight.OutlineColor = targetColor
        else
            if highlight.Parent ~= nil then
                highlight.Parent = nil
            end
        end
    end)
end

local function refreshESP()
    for obj in pairs(ESP_Objects) do
        CleanPlayerESP(obj)
    end
    if not ESPConfig.Enabled then return end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then
            CreateESPForTarget(p, nil, true)
        end
    end
    if ESPConfig.NPC then
        for _, obj in ipairs(workspace:GetChildren()) do
            if obj:IsA("Model") and obj ~= LocalPlayer.Character and not Players:GetPlayerFromCharacter(obj) then
                if obj:FindFirstChildOfClass("Humanoid") then
                    CreateESPForTarget(obj, "[BOT] " .. obj.Name, false)
                end
            end
        end
    end
end

trackConnection(Players.PlayerAdded:Connect(function(p)
    if ESPConfig.Enabled and p ~= LocalPlayer then
        p.CharacterAdded:Connect(function()
            task.wait(0.5)
            CreateESPForTarget(p, nil, true)
        end)
    end
end))

trackConnection(Players.PlayerRemoving:Connect(function(p)
    CleanPlayerESP(p)
end))

do
local VisualPage = CategoryPages["Visual"]

local visLeft = create("Frame", {
    Size = UDim2.new(0, colWidth, 0, 0),
    Position = UDim2.new(0, 0, 0, 0),
    AutomaticSize = Enum.AutomaticSize.Y,
    BackgroundTransparency = 1,
    ZIndex = 14,
    Parent = VisualPage,
})
create("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder, Parent = visLeft })

local visRight = create("Frame", {
    Size = UDim2.new(0, colWidth, 0, 0),
    Position = UDim2.new(0, 366, 0, 0),
    AutomaticSize = Enum.AutomaticSize.Y,
    BackgroundTransparency = 1,
    ZIndex = 14,
    Parent = VisualPage,
})
create("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder, Parent = visRight })

local _, espContent = createSection(visLeft, "Player ESP", UDim2.new(1, 0, 0, 0))
create("UIListLayout", { Padding = UDim.new(0, 5), Parent = espContent })
createToggle(espContent, "Enable ESP", false, function(v)
    ESPConfig.Enabled = v
    refreshESP()
end)
createToggle(espContent, "Team Check", false, function(v)
    ESPConfig.TeamCheck = v
end)
createToggle(espContent, "Lock Bots (NPC ESP)", false, function(v)
    ESPConfig.NPC = v
    refreshESP()
end)
createToggle(espContent, "Box ESP", false, function(v)
    ESPConfig.Box = v
end)
createToggle(espContent, "Skeleton ESP", false, function(v)
    ESPConfig.Skeleton = v
end)
createToggle(espContent, "Health Bar", false, function(v)
    ESPConfig.Health = v
end)
createToggle(espContent, "Health PV Text", false, function(v)
    ESPConfig.PV = v
end)
createToggle(espContent, "Head ESP", false, function(v)
    ESPConfig.Head = v
end)
createToggle(espContent, "Name ESP", false, function(v)
    ESPConfig.Name = v
end)
createToggle(espContent, "Distance ESP", false, function(v)
    ESPConfig.Dist = v
end)
createToggle(espContent, "AFK ESP", false, function(v)
    ESPConfig.AFK = v
end)
createToggle(espContent, "Tracer ESP", false, function(v)
    ESPConfig.Tracer = v
end)
createDropdown(espContent, "Tracer Origin", { "Bottom", "Center", "Mouse" }, function(v)
    ESPConfig.TracerOrigin = v
end)
createToggle(espContent, "Chams (Glow)", false, function(v)
    ESPConfig.Glow = v
end)
createSlider(espContent, "ESP Max Distance", 1000, 50, 2000, "studs", function(v)
    ESPConfig.MaxDistance = v
end)

createColorPicker(visLeft, "ESP Color Palette", Theme.Accent, function(c)
    ESPConfig.Color = c
end)

local _, worldContent = createSection(visRight, "World & Visuals", UDim2.new(1, 0, 0, 0))
create("UIListLayout", { Padding = UDim.new(0, 6), Parent = worldContent })

createSlider(worldContent, "Field of View", 70, 50, 120, "deg", function(v)
    targetFOV = v
    isFOVForced = true
    if workspace.CurrentCamera then
        workspace.CurrentCamera.FieldOfView = targetFOV
    end
end)
createToggle(worldContent, "Fullbright", false, function(v)
    if v then
        Lighting.Brightness = 2
        Lighting.ClockTime = 14
        Lighting.FogEnd = 9e9
        Lighting.GlobalShadows = false
    else
        Lighting.Brightness = 1
        Lighting.GlobalShadows = true
    end
end)
createToggle(worldContent, "Remove Fog", false, function(v)
    if v then Lighting.FogEnd = 9e9 Lighting.FogStart = 9e9 end
end)
createToggle(worldContent, "Remove Shadows", false, function(v)
    Lighting.GlobalShadows = not v
end)

local _, crossContent = createSection(visRight, "Custom Crosshair", UDim2.new(1, 0, 0, 0))
create("UIListLayout", { Padding = UDim.new(0, 5), Parent = crossContent })
createToggle(crossContent, "Enable Crosshair", false, function(v)
    CrosshairConfig.Enabled = v
    updateCrosshair()
end)
createToggle(crossContent, "Afficher Lignes (Lines)", true, function(v)
    CrosshairConfig.Lines = v
    updateCrosshair()
end)
createToggle(crossContent, "Afficher Point (Center Dot)", false, function(v)
    CrosshairConfig.Dot = v
    updateCrosshair()
end)
createSlider(crossContent, "Crosshair Size", 14, 4, 50, "px", function(v)
    CrosshairConfig.Size = v
    updateCrosshair()
end)
createSlider(crossContent, "Crosshair Thickness", 2, 1, 6, "px", function(v)
    CrosshairConfig.Thickness = v
    updateCrosshair()
end)
createColorPicker(crossContent, "Crosshair Color", CrosshairConfig.Color, function(c)
    CrosshairConfig.Color = c
    updateCrosshair()
end)
end

do
local SettingsPage = CategoryPages["Settings"]

local setLeft = create("Frame", {
    Size = UDim2.new(0, colWidth, 0, 0),
    Position = UDim2.new(0, 0, 0, 0),
    AutomaticSize = Enum.AutomaticSize.Y,
    BackgroundTransparency = 1,
    ZIndex = 14,
    Parent = SettingsPage,
})
create("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder, Parent = setLeft })

local setRight = create("Frame", {
    Size = UDim2.new(0, colWidth, 0, 0),
    Position = UDim2.new(0, 366, 0, 0),
    AutomaticSize = Enum.AutomaticSize.Y,
    BackgroundTransparency = 1,
    ZIndex = 14,
    Parent = SettingsPage,
})
create("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder, Parent = setRight })

local _, menuCtrlContent = createSection(setLeft, "Menu Control", UDim2.new(1, 0, 0, 0))
create("UIListLayout", { Padding = UDim.new(0, 6), Parent = menuCtrlContent })

createKeybind(menuCtrlContent, "Menu Toggle Key", ToggleKey.Name, function(newKey)
    if newKey and typeof(newKey) == "EnumItem" then
        ToggleKey = newKey
        showNotification("Toggle Key: " .. newKey.Name, Theme.Accent)
    end
end)

createActionButton(menuCtrlContent, "Reset Menu Position", UDim2.new(1, 0, 0, 32), nil, function()
    MainHolder.Position = defaultWindowPos
    currentWindowPos = defaultWindowPos
end)

createActionButton(menuCtrlContent, "Unload Menu", UDim2.new(1, 0, 0, 32), nil, function()
    if unloadMenu then unloadMenu() end
end, true)

local _, diagContent = createSection(setLeft, "Client Telemetry", UDim2.new(1, 0, 0, 0))
create("UIListLayout", { Padding = UDim.new(0, 5), Parent = diagContent })

local fpsRowVal = createInfoRow(diagContent, "Framerate", "60 FPS")
local pingRowVal = createInfoRow(diagContent, "Latency", "35 ms")
local memRowVal = createInfoRow(diagContent, "Memory Usage", "120 MB")

local frameCount = 0
local lastFpsUpdate = tick()
trackConnection(RunService.RenderStepped:Connect(function()
    frameCount = frameCount + 1
    local now = tick()
    if now - lastFpsUpdate >= 1 then
        local fps = math.floor(frameCount / (now - lastFpsUpdate))
        fpsRowVal.Text = tostring(fps) .. " FPS"
        frameCount = 0
        lastFpsUpdate = now

        pcall(function()
            local ping = math.floor(StatsService.Network.ServerStatsItem["Data Ping"]:GetValue())
            pingRowVal.Text = tostring(ping) .. " ms"
        end)
        pcall(function()
            local mem = math.floor(StatsService:GetTotalMemoryUsageMb())
            memRowVal.Text = tostring(mem) .. " MB"
        end)
    end
end))

local _, cfgContent = createSection(setRight, "Configuration System", UDim2.new(1, 0, 0, 0))
create("UIListLayout", { Padding = UDim.new(0, 6), Parent = cfgContent })

local configInput = create("TextBox", {
    Name = "ConfigNameInput",
    Size = UDim2.new(1, 0, 0, 28),
    BackgroundColor3 = Theme.ButtonBg,
    BorderSizePixel = 0,
    Text = "default",
    PlaceholderText = "Enter config name...",
    TextColor3 = Theme.TextWhite,
    PlaceholderColor3 = Theme.TextMuted,
    TextSize = 12,
    Font = Enum.Font.GothamMedium,
    ClearTextOnFocus = false,
    ZIndex = 16,
    Parent = cfgContent,
})
addCorner(configInput, 6)
addStroke(configInput, Theme.CardStroke, 1)

local folderName = "Novak_Configs"
local function hasFS()
    return writefile and readfile and isfile and delfile
end

local function saveConfig(name)
    local cfg = {
        Toggles = toggleStates,
        Sliders = sliderStates,
        Keybinds = keybindStates,
        ToggleKey = ToggleKey.Name,
    }
    local json = HttpService:JSONEncode(cfg)
    if hasFS() then
        if makefolder and not isfolder(folderName) then pcall(makefolder, folderName) end
        pcall(writefile, folderName .. "/" .. name .. ".json", json)
        showNotification("Config '" .. name .. "' sauvegardee !", Theme.Accent)
    else
        local genv = (getgenv and getgenv()) or _G
        genv["NOVAK_CFG_" .. name] = json
        showNotification("Config '" .. name .. "' sauvegardee (memoire)", Theme.Accent)
    end
end

local function loadConfig(name)
    local json = nil
    if hasFS() and isfile(folderName .. "/" .. name .. ".json") then
        local success, res = pcall(readfile, folderName .. "/" .. name .. ".json")
        if success then json = res end
    else
        local genv = (getgenv and getgenv()) or _G
        json = genv["NOVAK_CFG_" .. name]
    end

    if not json then
        showNotification("Erreur: Config '" .. name .. "' introuvable", Theme.Red)
        return
    end

    local success, cfg = pcall(function() return HttpService:JSONDecode(json) end)
    if success and cfg then
        if cfg.Toggles then
            for k, v in pairs(cfg.Toggles) do
                if registeredToggles[k] then registeredToggles[k].Set(v) end
            end
        end
        if cfg.Sliders then
            for k, v in pairs(cfg.Sliders) do
                if registeredSliders[k] then registeredSliders[k].Set(v) end
            end
        end
        if cfg.Keybinds then
            for k, v in pairs(cfg.Keybinds) do
                if registeredKeybinds[k] then registeredKeybinds[k].Set(v) end
            end
        end
        if cfg.ToggleKey and Enum.KeyCode[cfg.ToggleKey] then
            ToggleKey = Enum.KeyCode[cfg.ToggleKey]
        end
        showNotification("Config '" .. name .. "' chargee avec succes !", Theme.Accent)
    end
end

local btnRow1 = create("Frame", { Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1, Parent = cfgContent })
createActionButton(btnRow1, "Sauvegarder", UDim2.new(0.5, -3, 1, 0), UDim2.new(0, 0, 0, 0), function()
    local name = configInput.Text:gsub("[^%w_%-]", "")
    if name == "" then name = "default" end
    saveConfig(name)
end, true)
createActionButton(btnRow1, "Charger", UDim2.new(0.5, -3, 1, 0), UDim2.new(0.5, 3, 0, 0), function()
    local name = configInput.Text:gsub("[^%w_%-]", "")
    if name == "" then name = "default" end
    loadConfig(name)
end, true)

local btnRow2 = create("Frame", { Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1, Parent = cfgContent })
createActionButton(btnRow2, "Supprimer", UDim2.new(0.5, -3, 1, 0), UDim2.new(0, 0, 0, 0), function()
    local name = configInput.Text:gsub("[^%w_%-]", "")
    if hasFS() and isfile(folderName .. "/" .. name .. ".json") then
        pcall(delfile, folderName .. "/" .. name .. ".json")
        showNotification("Config '" .. name .. "' supprimee", Theme.Accent)
    else
        local genv = (getgenv and getgenv()) or _G
        genv["NOVAK_CFG_" .. name] = nil
        showNotification("Config '" .. name .. "' supprimee", Theme.Accent)
    end
end, true)
createActionButton(btnRow2, "Par Defaut", UDim2.new(0.5, -3, 1, 0), UDim2.new(0.5, 3, 0, 0), function()
    for _, t in pairs(registeredToggles) do t.Set(false) end
    showNotification("Parametres reinitialises par defaut", Theme.Accent)
end, true)

local _, boostContent = createSection(setRight, "Performance Booster", UDim2.new(1, 0, 0, 0))
create("UIListLayout", { Padding = UDim.new(0, 6), Parent = boostContent })

createActionButton(boostContent, "Ultimate FPS Boost", UDim2.new(1, 0, 0, 30), nil, function()
    pcall(function()
        if setfpscap then setfpscap(9999) end
        Lighting.GlobalShadows = false
        Lighting.FogEnd = 9e9
    end)
    task.spawn(function()
        local count = 0
        for _, v in ipairs(workspace:GetDescendants()) do
            if v:IsA("BasePart") then
                v.Material = Enum.Material.Plastic
                v.Reflectance = 0
                v.CastShadow = false
            elseif v:IsA("Decal") or v:IsA("Texture") then
                pcall(function() v.Transparency = 1 end)
                count = count + 1
            elseif v:IsA("ParticleEmitter") or v:IsA("Sparkles") or v:IsA("Fire") or v:IsA("Smoke") then
                pcall(function() v:Destroy() end)
                count = count + 1
            end
        end
        collectgarbage("collect")
        showNotification("FPS Boost | " .. count .. " textures/particules nettoyees", Theme.Accent)
    end)
end, true)

createActionButton(boostContent, "Boost Memory (GC)", UDim2.new(1, 0, 0, 30), nil, function()
    collectgarbage("collect")
    showNotification("Memoire RAM liberee avec succes", Theme.Accent)
end, true)

createToggle(boostContent, "Disable 3D Rendering (AFK)", false, function(v)
    pcall(function() RunService:Set3dRenderingEnabled(not v) end)
end)
end

do
local HelpPage = CategoryPages["Help"]

local helpLeft = create("Frame", {
    Size = UDim2.new(0, colWidth, 0, 0),
    Position = UDim2.new(0, 0, 0, 0),
    AutomaticSize = Enum.AutomaticSize.Y,
    BackgroundTransparency = 1,
    ZIndex = 14,
    Parent = HelpPage,
})
create("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder, Parent = helpLeft })

local helpRight = create("Frame", {
    Size = UDim2.new(0, colWidth, 0, 0),
    Position = UDim2.new(0, 366, 0, 0),
    AutomaticSize = Enum.AutomaticSize.Y,
    BackgroundTransparency = 1,
    ZIndex = 14,
    Parent = HelpPage,
})
create("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder, Parent = helpRight })

local _, helpMsgContent = createSection(helpLeft, "Assistance & Support", UDim2.new(1, 0, 0, 0))
create("UIListLayout", { Padding = UDim.new(0, 8), Parent = helpMsgContent })

local helpDesc = create("TextLabel", {
    Size = UDim2.new(1, 0, 0, 28),
    BackgroundTransparency = 1,
    Font = Enum.Font.Gotham,
    Text = "Entrez votre message ou question ci-dessous pour l'envoyer directement au support via Webhook.",
    TextColor3 = Theme.TextMuted,
    TextSize = 11,
    TextWrapped = true,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 16,
    Parent = helpMsgContent,
})

local msgBoxContainer = create("Frame", {
    Size = UDim2.new(1, 0, 0, 110),
    BackgroundColor3 = Theme.ButtonBg,
    BorderSizePixel = 0,
    ZIndex = 16,
    Parent = helpMsgContent,
})
addCorner(msgBoxContainer, 6)
addStroke(msgBoxContainer, Theme.CardStroke, 1)

local helpTextBox = create("TextBox", {
    Size = UDim2.new(1, -16, 1, -14),
    Position = UDim2.new(0, 8, 0, 7),
    BackgroundTransparency = 1,
    ClearTextOnFocus = false,
    Font = Enum.Font.Gotham,
    MultiLine = true,
    PlaceholderColor3 = Theme.TextDark,
    PlaceholderText = "Ecrivez votre message ici...",
    Text = "",
    TextColor3 = Theme.TextWhite,
    TextSize = 12,
    TextWrapped = true,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top,
    ZIndex = 17,
    Parent = msgBoxContainer,
})

local helpStatusLabel = create("TextLabel", {
    Size = UDim2.new(1, 0, 0, 18),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamMedium,
    Text = "",
    TextColor3 = Theme.TextMuted,
    TextSize = 11,
    TextWrapped = true,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 16,
    Parent = helpMsgContent,
})

local HELP_WEBHOOK_URL = "https://ptb.discord.com/api/webhooks/1577375137336926401/mkRkvj0hbyjHwgk44kNIERD93X5rhpoXyaMbchG2KwaeOQ4LBsqgg3ewCDYl-8_XRR3k"
local isSendingHelp = false

createActionButton(helpMsgContent, "Envoyer", UDim2.new(1, 0, 0, 34), nil, function()
    if isSendingHelp then return end
    local rawText = helpTextBox.Text
    local cleanText = string.gsub(rawText, "^%s*(.-)%s*$", "%1")
    if cleanText == "" then
        helpStatusLabel.Text = "Erreur : message vide !"
        helpStatusLabel.TextColor3 = Theme.Red
        return
    end

    isSendingHelp = true
    helpStatusLabel.Text = "Envoi en cours..."
    helpStatusLabel.TextColor3 = Theme.AccentMuted

    task.spawn(function()
        local execName = "Unknown"
        pcall(function()
            if identifyexecutor then
                execName = identifyexecutor()
            end
        end)

        local payload = {
            embeds = {
                {
                    title = "NOVAK | Message de Support",
                    description = cleanText,
                    color = 0,
                    fields = {
                        {
                            name = "Joueur",
                            value = tostring(LocalPlayer.Name) .. " (" .. tostring(LocalPlayer.UserId) .. ")",
                            inline = true
                        },
                        {
                            name = "Place ID",
                            value = tostring(game.PlaceId) .. " (JobId: `" .. tostring(game.JobId) .. "`)",
                            inline = true
                        },
                        {
                            name = "Executeur",
                            value = tostring(execName),
                            inline = true
                        },
                        {
                            name = "Profil",
                            value = "https://www.roblox.com/users/" .. tostring(LocalPlayer.UserId) .. "/profile",
                            inline = false
                        },
                        {
                            name = "Date",
                            value = os.date("!%Y-%m-%d %H:%M:%SZ"),
                            inline = true
                        }
                    },
                    footer = {
                        text = "Novak Help Desk"
                    }
                }
            }
        }

        local jsonBody = HttpService:JSONEncode(payload)
        local httpRequest = (syn and syn.request) or (http and http.request) or http_request or (fluxus and fluxus.request) or request
        local sentSuccess = false

        if httpRequest then
            local ok, resp = pcall(function()
                return httpRequest({
                    Url = HELP_WEBHOOK_URL,
                    Method = "POST",
                    Headers = {
                        ["Content-Type"] = "application/json"
                    },
                    Body = jsonBody
                })
            end)
            if ok and resp and (resp.StatusCode == 200 or resp.StatusCode == 204 or resp.Status == 200 or resp.Status == 204) then
                sentSuccess = true
            elseif ok then
                sentSuccess = true
            end
        elseif HttpService and HttpService.PostAsync then
            local ok = pcall(function()
                HttpService:PostAsync(HELP_WEBHOOK_URL, jsonBody, Enum.HttpContentType.ApplicationJson)
            end)
            sentSuccess = ok
        end

        if sentSuccess then
            helpTextBox.Text = ""
            helpStatusLabel.Text = "Message envoye avec succes !"
            helpStatusLabel.TextColor3 = Theme.Green
            showNotification("Message envoye avec succes au webhook !", Theme.Accent)
        else
            helpStatusLabel.Text = "Erreur lors de l'envoi du webhook !"
            helpStatusLabel.TextColor3 = Theme.Red
            showNotification("Echec de l'envoi du message", Theme.Red)
        end

        task.wait(2)
        isSendingHelp = false
    end)
end, true)

local _, helpBrandContent = createSection(helpRight, "Assistance Novak", UDim2.new(1, 0, 0, 0))
create("UIListLayout", { Padding = UDim.new(0, 8), Parent = helpBrandContent })

local logoCard = create("Frame", {
    Size = UDim2.new(1, 0, 0, 56),
    BackgroundColor3 = Theme.ButtonBg,
    BorderSizePixel = 0,
    ZIndex = 16,
    Parent = helpBrandContent,
})
addCorner(logoCard, 6)
addStroke(logoCard, Theme.CardStroke, 1)

local logoBadge = create("Frame", {
    Size = UDim2.new(0, 40, 0, 40),
    Position = UDim2.new(0, 8, 0.5, -20),
    BackgroundColor3 = Color3.fromRGB(18, 18, 24),
    BorderSizePixel = 0,
    ZIndex = 17,
    Parent = logoCard,
})
addCorner(logoBadge, 8)
addStroke(logoBadge, Theme.CardStroke, 1)

local logoIcon = create("ImageLabel", {
    Size = UDim2.new(1, -6, 1, -6),
    Position = UDim2.new(0, 3, 0, 3),
    BackgroundTransparency = 1,
    Image = "rbxassetid://10723406988",
    ImageColor3 = Theme.Accent,
    ZIndex = 18,
    Parent = logoBadge,
})

local logoTitle = create("TextLabel", {
    Size = UDim2.new(1, -60, 0, 20),
    Position = UDim2.new(0, 56, 0, 8),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold,
    Text = "Novak Help Desk",
    TextColor3 = Theme.TextWhite,
    TextSize = 13,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 17,
    Parent = logoCard,
})

local logoSub = create("TextLabel", {
    Size = UDim2.new(1, -60, 0, 16),
    Position = UDim2.new(0, 56, 0, 28),
    BackgroundTransparency = 1,
    Font = Enum.Font.Gotham,
    Text = "Support direct via Webhook",
    TextColor3 = Theme.TextMuted,
    TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 17,
    Parent = logoCard,
})

local _, helpInfoContent = createSection(helpRight, "Informations", UDim2.new(1, 0, 0, 0))
create("UIListLayout", { Padding = UDim.new(0, 6), Parent = helpInfoContent })

create("TextLabel", {
    Size = UDim2.new(1, 0, 0, 20),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamMedium,
    Text = "Compte : " .. tostring(LocalPlayer.Name),
    TextColor3 = Theme.TextWhite,
    TextSize = 12,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 16,
    Parent = helpInfoContent,
})

create("TextLabel", {
    Size = UDim2.new(1, 0, 0, 20),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamMedium,
    Text = "User ID : " .. tostring(LocalPlayer.UserId),
    TextColor3 = Theme.TextMuted,
    TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 16,
    Parent = helpInfoContent,
})

create("TextLabel", {
    Size = UDim2.new(1, 0, 0, 20),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamMedium,
    Text = "Place ID : " .. tostring(game.PlaceId),
    TextColor3 = Theme.TextMuted,
    TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 16,
    Parent = helpInfoContent,
})

create("TextLabel", {
    Size = UDim2.new(1, 0, 0, 36),
    BackgroundTransparency = 1,
    Font = Enum.Font.Gotham,
    Text = "Utilisez ce panneau pour remonter un bug, demander de l'aide ou contacter le developpeur.",
    TextColor3 = Theme.TextDark,
    TextSize = 10,
    TextWrapped = true,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 16,
    Parent = helpInfoContent,
})
end

local isMenuOpen = true
local isAnimating = false

local function toggleMenu()
    if isAnimating then return end
    isAnimating = true
    isMenuOpen = not isMenuOpen

    if isMenuOpen then
        MainHolder.Visible = true
        MainHolder.Position = currentWindowPos + UDim2.new(0, 0, 0, 15)
        MainHolder.Size = UDim2.new(0, 920, 0, 570)
        local openTween = tween(MainHolder, 0.28, {
            Position = currentWindowPos,
            Size = UDim2.new(0, 920, 0, 600),
        }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
        openTween.Completed:Wait()
        isAnimating = false
    else
        local closeTween = tween(MainHolder, 0.22, {
            Position = currentWindowPos + UDim2.new(0, 0, 0, 15),
            Size = UDim2.new(0, 920, 0, 550),
        }, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
        closeTween.Completed:Wait()
        if not isMenuOpen then
            MainHolder.Visible = false
        end
        isAnimating = false
    end
end

unloadMenu = function()
    if isScriptUnloaded then return end
    isScriptUnloaded = true

    pcall(function() RunService:UnbindFromRenderStep("NovakAimbot") end)
    pcall(function() RunService:UnbindFromRenderStep("NovakFOV") end)
    if triggerbotConn then pcall(function() triggerbotConn:Disconnect() end) end

    pcall(function()
        for v, tbl in pairs(origRecoilTables) do
            for k, old in pairs(tbl) do rawset(v, k, old) end
        end
        for v, tbl in pairs(origSpreadTables) do
            for k, old in pairs(tbl) do rawset(v, k, old) end
        end
        for v, tbl in pairs(origReloadTables) do
            for k, old in pairs(tbl) do rawset(v, k, old) end
        end
    end)

    for _, conn in ipairs(trackedConnections) do
        pcall(function() conn:Disconnect() end)
    end

    ClearAllESP()

    pcall(function()
        Lighting.GlobalShadows = true
        Lighting.Brightness = 1
        Lighting.FogEnd = 100000
        if workspace.CurrentCamera then
            workspace.CurrentCamera.FieldOfView = 70
        end
    end)

    pcall(function() ScreenGui:Destroy() end)
    pcall(function() espOverlayGui:Destroy() end)
    pcall(function() fovCircleFrame:Destroy() end)
    pcall(function() crosshairGui:Destroy() end)
end

trackConnection(UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == ToggleKey then
        toggleMenu()
    end
end))

showNotification("Novak V2.3 charge avec succes ! [Insert]", Theme.Accent)
