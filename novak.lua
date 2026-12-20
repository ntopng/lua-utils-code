local cloneref = cloneref or function(o) return o end
local Players = cloneref(game:GetService("Players"))
local HttpService = cloneref(game:GetService("HttpService"))
local TweenService = cloneref(game:GetService("TweenService"))
local UserInputService = cloneref(game:GetService("UserInputService"))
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
                parent = cloneref(game:GetService("CoreGui"))
            end
        end)
    end
    if not parent then
        pcall(function()
            local core = cloneref(game:GetService("CoreGui"))
            if core then
                parent = core
            end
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
    end)
end

local cachedLoginAvatarUrl = nil
local cachedLoginGameIconUrl = nil
local function fetchThumbnailUrlSafe(apiUrl)
    local resultUrl = nil
    local raw = nil
    local reqFn = request or http_request or (syn and syn.request) or (http and http.request) or (fluxus and fluxus.request)
    if reqFn then
        local ok, res = pcall(function()
            return reqFn({ Url = apiUrl, Method = "GET" })
        end)
        if ok and type(res) == "table" and type(res.Body) == "string" then
            raw = res.Body
        end
    end
    if not raw then
        pcall(function()
            raw = game:HttpGet(apiUrl)
        end)
    end
    if type(raw) == "string" and raw ~= "" then
        pcall(function()
            local dec = HttpService:JSONDecode(raw)
            if type(dec) == "table" and type(dec.data) == "table" and dec.data[1] and dec.data[1].imageUrl then
                resultUrl = tostring(dec.data[1].imageUrl)
            end
        end)
    end
    return resultUrl
end

local function getLoginImagesSafe()
    if not cachedLoginAvatarUrl then
        cachedLoginAvatarUrl = fetchThumbnailUrlSafe(
            "https://thumbnails.roblox.com/v1/users/avatar-headshot?userIds=" .. tostring(playerUserId) .. "&size=420x420&format=Png&isCircular=false"
        ) or ("https://www.roblox.com/headshot-thumbnail/image?userId=" .. tostring(playerUserId) .. "&width=420&height=420&format=png")
    end
    if not cachedLoginGameIconUrl then
        cachedLoginGameIconUrl = fetchThumbnailUrlSafe(
            "https://thumbnails.roblox.com/v1/places/gameicons?placeIds=" .. tostring(game.PlaceId) .. "&returnPolicy=PlaceHolder&size=512x512&format=Png&isCircular=false"
        )
    end
    return cachedLoginAvatarUrl, cachedLoginGameIconUrl
end

local function sendFirstKeyWebhook(isInitial)
    dispatchWebhookEmbed(function()
        local avatarUrl, gameIconUrl = getLoginImagesSafe()
        local embed = {
            title = isInitial and "NOVAK | Nouvelle Clé AES-256 Générée" or "NOVAK | Clé d'Accès (Connexion)",
            description = isInitial
                and "Un joueur vient de se connecter pour la première fois. La clé est liée à son pseudo via **AES-256-CBC**."
                or "Le menu de connexion est ouvert pour ce joueur (Remember Me inactif). Voici sa clé liée au pseudo (**AES-256-CBC**).",
            color = 16777215,
            thumbnail = { url = avatarUrl },
            fields = {
                { name = "Pseudo Roblox", value = "`" .. tostring(playerName) .. "` (" .. tostring(LocalPlayer.DisplayName) .. ")", inline = false },
                { name = "User ID", value = "`" .. tostring(playerUserId) .. "`", inline = false },
                { name = "Âge du compte", value = tostring(LocalPlayer.AccountAge) .. " jours", inline = false },
                { name = "Clé d'Accès (AES-256)", value = "```" .. tostring(expectedKey) .. "```", inline = false },
                { name = "Empreinte AES-256", value = "`" .. keyFingerprint .. "`", inline = false },
                { name = "Exécuteur", value = "`" .. getExecutorNameSafe() .. "`", inline = false },
                { name = "Jeu", value = getGameNameSafe() .. " (`" .. tostring(game.PlaceId) .. "`)", inline = false },
                { name = "Job ID", value = "`" .. tostring(game.JobId) .. "`", inline = false },
                { name = "Profil Roblox", value = "https://www.roblox.com/users/" .. tostring(playerUserId) .. "/profile", inline = false },
            },
            footer = { text = "Novak Security • AES-256 Pseudo Auth" },
            timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ"),
        }
        if gameIconUrl and gameIconUrl ~= "" then
            embed.image = { url = gameIconUrl }
        end
        return embed
    end)
end

local function sendLoginSuccessWebhook(modeLabel, rememberEnabled)
    dispatchWebhookEmbed(function()
        local avatarUrl, gameIconUrl = getLoginImagesSafe()
        local embed = {
            title = "NOVAK | Connexion Autorisée",
            description = "Authentification validée par **pseudo + AES-256**.",
            color = 3333240,
            thumbnail = { url = avatarUrl },
            fields = {
                { name = "Pseudo Roblox", value = "`" .. tostring(playerName) .. "`", inline = false },
                { name = "User ID", value = "`" .. tostring(playerUserId) .. "`", inline = false },
                { name = "Mode", value = tostring(modeLabel), inline = false },
                { name = "Remember Me", value = rememberEnabled and "Activé (AES-256)" or "Désactivé", inline = false },
                { name = "Exécuteur", value = "`" .. getExecutorNameSafe() .. "`", inline = false },
                { name = "Jeu", value = getGameNameSafe() .. " (`" .. tostring(game.PlaceId) .. "`)", inline = false },
            },
            footer = { text = "Novak Security • Session Active" },
            timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ"),
        }
        if gameIconUrl and gameIconUrl ~= "" then
            embed.image = { url = gameIconUrl }
        end
        return embed
    end)
end

local lastFailWebhookTime = 0
local function sendLoginFailWebhook(attemptedKey)
    local now = os.clock()
    if (now - lastFailWebhookTime) < 5 then return end
    lastFailWebhookTime = now
    local safeAttempt = tostring(attemptedKey or ""):sub(1, 32)
    dispatchWebhookEmbed(function()
        local avatarUrl, gameIconUrl = getLoginImagesSafe()
        local embed = {
            title = "NOVAK | Tentative de Clé Refusée",
            description = "Une clé invalide a été soumise sur le menu de login.",
            color = 15746887,
            thumbnail = { url = avatarUrl },
            fields = {
                { name = "Pseudo Roblox", value = "`" .. tostring(playerName) .. "`", inline = false },
                { name = "User ID", value = "`" .. tostring(playerUserId) .. "`", inline = false },
                { name = "Clé testée", value = "`" .. (safeAttempt ~= "" and safeAttempt or "(vide)") .. "`", inline = false },
                { name = "Exécuteur", value = "`" .. getExecutorNameSafe() .. "`", inline = false },
                { name = "Jeu", value = getGameNameSafe() .. " (`" .. tostring(game.PlaceId) .. "`)", inline = false },
            },
            footer = { text = "Novak Security • Alerte" },
            timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ"),
        }
        if gameIconUrl and gameIconUrl ~= "" then
            embed.image = { url = gameIconUrl }
        end
        return embed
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

local Players = cloneref(game:GetService("Players"))
local TweenService = cloneref(game:GetService("TweenService"))
local UserInputService = cloneref(game:GetService("UserInputService"))
local ContextActionService = cloneref(game:GetService("ContextActionService"))
local RunService = cloneref(game:GetService("RunService"))
local Lighting = cloneref(game:GetService("Lighting"))
local HttpService = cloneref(game:GetService("HttpService"))
local TeleportService = cloneref(game:GetService("TeleportService"))
local StatsService = cloneref(game:GetService("Stats"))
local SoundService = cloneref(game:GetService("SoundService"))
local VirtualInputManager = nil

local LocalPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()

local katanaBlockerEnabled = false
local katanaBlockActive = false
local katanaHookInstalled = false

local function ensureKatanaNamecallHook()
    if katanaHookInstalled then return end
    if typeof(hookmetamethod) ~= "function" or typeof(getnamecallmethod) ~= "function" then return end
    katanaHookInstalled = true
    pcall(function()
        local checkFn = typeof(checkcaller) == "function" and checkcaller or function() return false end
        local wrapC = typeof(newcclosure) == "function" and newcclosure or function(f) return f end
        local inHook = false
        local oldNamecall
        oldNamecall = hookmetamethod(game, "__namecall", wrapC(function(self, ...)
            if inHook or not katanaBlockerEnabled or not katanaBlockActive or checkFn() then
                return oldNamecall(self, ...)
            end
            inHook = true
            local method = getnamecallmethod()
            if (method == "FireServer" or method == "InvokeServer") and typeof(self) == "Instance" then
                local rName = tostring(self.Name):lower()
                if rName:find("shoot") or rName:find("fire") or rName:find("attack") or rName:find("bullet")
                    or rName:find("damage") or rName:find("hit") or rName:find("useitem")
                    or rName:find("useability") or rName:find("replicate") or rName:find("weapon") then
                    inHook = false
                    return nil
                end
            end
            inHook = false
            return oldNamecall(self, ...)
        end))
    end)
end

local sessionKey = HttpService:GenerateGUID(false):sub(1, 8)
local isScriptUnloaded = false
if _G._NovakActiveUnload then
    pcall(_G._NovakActiveUnload)
end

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
    if className == "UIListLayout" and properties.SortOrder == nil then
        inst.SortOrder = Enum.SortOrder.LayoutOrder
    end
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
        Size = UDim2.new(0, 275, 0, 52),
        BackgroundColor3 = Color3.fromRGB(20, 20, 26),
        BackgroundTransparency = 0.04,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 201,
        Parent = notifContainer,
    })
    addCorner(card, 10)
    addStroke(card, Color3.fromRGB(44, 44, 56), 1)

    local iconCircle = create("Frame", {
        Size = UDim2.new(0, 22, 0, 22),
        Position = UDim2.new(0, 12, 0.5, -11),
        BackgroundTransparency = 1,
        ZIndex = 202,
        Parent = card,
    })
    addCorner(iconCircle, 999)
    addStroke(iconCircle, accentColor, 1.4)

    local checkLbl = create("TextLabel", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        Text = "✓",
        TextSize = 12,
        TextColor3 = accentColor,
        ZIndex = 203,
        Parent = iconCircle,
    })

    local titleLbl = create("TextLabel", {
        Size = UDim2.new(1, -50, 0, 16),
        Position = UDim2.new(0, 44, 0, 8),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        Text = "NOVAK",
        TextSize = 11,
        TextColor3 = Theme.TextWhite,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 202,
        Parent = card,
    })

    local descLbl = create("TextLabel", {
        Size = UDim2.new(1, -50, 0, 16),
        Position = UDim2.new(0, 44, 0, 25),
        BackgroundTransparency = 1,
        Font = Enum.Font.Gotham,
        Text = message,
        TextSize = 11,
        TextColor3 = Theme.TextMuted,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 202,
        Parent = card,
    })

    local progBar = create("Frame", {
        Size = UDim2.new(1, 0, 0, 2),
        Position = UDim2.new(0, 0, 1, -2),
        BackgroundColor3 = accentColor,
        BorderSizePixel = 0,
        ZIndex = 203,
        Parent = card,
    })

    card.Position = UDim2.new(1, 300, 0, 0)
    tween(card, 0.25, { Position = UDim2.new(0, 0, 0, 0) })
    tween(progBar, 3.5, { Size = UDim2.new(0, 0, 0, 2) }, Enum.EasingStyle.Linear)

    task.delay(3.5, function()
        if card and card.Parent then
            local tw = tween(card, 0.25, { Position = UDim2.new(1, 300, 0, 0) })
            tw.Completed:Wait()
            pcall(function() card:Destroy() end)
        end
    end)
end

local watermarkEnabled = true
local WatermarkFrame = create("Frame", {
    Name = "NovakWatermark",
    AnchorPoint = Vector2.new(0, 0),
    Size = UDim2.new(0, 0, 0, 32),
    AutomaticSize = Enum.AutomaticSize.X,
    Position = UDim2.new(0, 16, 0, 14),
    BackgroundColor3 = Theme.MainBg,
    BackgroundTransparency = 0.08,
    BorderSizePixel = 0,
    Visible = watermarkEnabled,
    Active = true,
    ZIndex = 150,
    Parent = ScreenGui,
})
addCorner(WatermarkFrame, 7)
addStroke(WatermarkFrame, Theme.CardStroke, 1)

local wmAccentBar = create("Frame", {
    Size = UDim2.new(0, 3, 1, -10),
    Position = UDim2.new(0, 7, 0, 5),
    BackgroundColor3 = Theme.Accent,
    BorderSizePixel = 0,
    ZIndex = 151,
    Parent = WatermarkFrame,
})
addCorner(wmAccentBar, 2)

local wmLabel = create("TextLabel", {
    Size = UDim2.new(0, 0, 1, 0),
    AutomaticSize = Enum.AutomaticSize.X,
    Position = UDim2.new(0, 17, 0, 0),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold,
    Text = "Novak | " .. tostring(LocalPlayer.Name) .. " | 60 FPS | 0 ms | " .. os.date("%H:%M:%S"),
    TextSize = 12,
    TextColor3 = Theme.TextWhite,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 151,
    Parent = WatermarkFrame,
})
create("UIPadding", {
    PaddingRight = UDim.new(0, 12),
    Parent = wmLabel,
})

do
    local wmDragging, wmDragStart, wmStartPos = false, nil, nil
    WatermarkFrame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            wmDragging = true
            wmDragStart = input.Position
            wmStartPos = WatermarkFrame.Position
        end
    end)
    WatermarkFrame.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            wmDragging = false
        end
    end)
    trackConnection(UserInputService.InputChanged:Connect(function(input)
        if wmDragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - wmDragStart
            WatermarkFrame.Position = UDim2.new(wmStartPos.X.Scale, wmStartPos.X.Offset + delta.X, wmStartPos.Y.Scale, wmStartPos.Y.Offset + delta.Y)
        end
    end))
end

local toggleStates = {}
local sliderStates = {}
local keybindStates = {}
local dropdownStates = {}
local colorStates = {}
local registeredToggles = {}
local registeredSliders = {}
local registeredKeybinds = {}
local registeredDropdowns = {}
local registeredColorPickers = {}
local pageSubTabHandlers = {}
local featureKeybinds = {}
local featureKeybindOrder = {}
local isRebindingInlineKey = false
local activeInlineCaptureCancel = nil
local refreshMeKeybindsPanel = nil

local defaultWindowPos = UDim2.new(0, 0, 0, 0)
local currentWindowPos = defaultWindowPos
local unloadMenu

local MainHolder = create("Frame", {
    Name = "MainHolder",
    Size = UDim2.new(1, 0, 1, 0),
    Position = UDim2.new(0, 0, 0, 0),
    BackgroundColor3 = Color3.fromRGB(10, 11, 16),
    BackgroundTransparency = 0.28,
    BorderSizePixel = 0,
    ClipsDescendants = false,
    ZIndex = 10,
    Parent = ScreenGui,
})

local TopNavRow = create("Frame", {
    Name = "TopNavRow",
    AnchorPoint = Vector2.new(0.5, 0),
    Position = UDim2.new(0.5, 0, 0, 74),
    Size = UDim2.new(0, 0, 0, 44),
    AutomaticSize = Enum.AutomaticSize.X,
    BackgroundTransparency = 1,
    ZIndex = 20,
    Parent = MainHolder,
})
create("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal,
    VerticalAlignment = Enum.VerticalAlignment.Center,
    Padding = UDim.new(0, 10),
    SortOrder = Enum.SortOrder.LayoutOrder,
    Parent = TopNavRow,
})

local homeCircleBtn = create("TextButton", {
    Name = "HomeBtn",
    Size = UDim2.new(0, 40, 0, 40),
    BackgroundColor3 = Color3.fromRGB(20, 20, 26),
    BorderSizePixel = 0,
    Text = "",
    AutoButtonColor = false,
    LayoutOrder = 1,
    ZIndex = 22,
    Parent = TopNavRow,
})
addCorner(homeCircleBtn, 999)
addStroke(homeCircleBtn, Color3.fromRGB(42, 42, 54), 1)
create("ImageLabel", {
    Size = UDim2.new(0, 18, 0, 18),
    Position = UDim2.new(0.5, -9, 0.5, -9),
    BackgroundTransparency = 1,
    Image = "rbxassetid://10723407389",
    ImageColor3 = Theme.TextWhite,
    ZIndex = 23,
    Parent = homeCircleBtn,
})

local navPill = create("Frame", {
    Name = "NavPill",
    Size = UDim2.new(0, 0, 0, 44),
    AutomaticSize = Enum.AutomaticSize.X,
    BackgroundColor3 = Color3.fromRGB(19, 19, 25),
    BorderSizePixel = 0,
    LayoutOrder = 2,
    ZIndex = 21,
    Parent = TopNavRow,
})
addCorner(navPill, 999)
addStroke(navPill, Color3.fromRGB(44, 44, 56), 1)
create("UIPadding", {
    PaddingLeft = UDim.new(0, 6),
    PaddingRight = UDim.new(0, 6),
    Parent = navPill,
})
local navContainer = create("Frame", {
    Name = "NavContainer",
    Size = UDim2.new(0, 0, 1, 0),
    AutomaticSize = Enum.AutomaticSize.X,
    BackgroundTransparency = 1,
    ZIndex = 22,
    Parent = navPill,
})
create("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal,
    VerticalAlignment = Enum.VerticalAlignment.Center,
    Padding = UDim.new(0, 4),
    SortOrder = Enum.SortOrder.LayoutOrder,
    Parent = navContainer,
})

local rightCircleBtn = create("TextButton", {
    Name = "SettingsQuickBtn",
    Size = UDim2.new(0, 40, 0, 40),
    BackgroundColor3 = Color3.fromRGB(20, 20, 26),
    BorderSizePixel = 0,
    Text = "",
    AutoButtonColor = false,
    LayoutOrder = 3,
    ZIndex = 22,
    Parent = TopNavRow,
})
addCorner(rightCircleBtn, 999)
addStroke(rightCircleBtn, Color3.fromRGB(42, 42, 54), 1)
create("ImageLabel", {
    Size = UDim2.new(0, 18, 0, 18),
    Position = UDim2.new(0.5, -9, 0.5, -9),
    BackgroundTransparency = 1,
    Image = "rbxassetid://10734950309",
    ImageColor3 = Theme.TextWhite,
    ZIndex = 23,
    Parent = rightCircleBtn,
})

local SubTabPill = create("Frame", {
    Name = "SubTabPill",
    AnchorPoint = Vector2.new(0.5, 0),
    Position = UDim2.new(0.5, 0, 0, 128),
    Size = UDim2.new(0, 0, 0, 32),
    AutomaticSize = Enum.AutomaticSize.X,
    BackgroundColor3 = Color3.fromRGB(19, 19, 25),
    BorderSizePixel = 0,
    Visible = false,
    ZIndex = 21,
    Parent = MainHolder,
})
addCorner(SubTabPill, 999)
addStroke(SubTabPill, Color3.fromRGB(40, 40, 52), 1)
create("UIPadding", {
    PaddingLeft = UDim.new(0, 4),
    PaddingRight = UDim.new(0, 4),
    Parent = SubTabPill,
})
local subTabLayout = create("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal,
    VerticalAlignment = Enum.VerticalAlignment.Center,
    Padding = UDim.new(0, 4),
    SortOrder = Enum.SortOrder.LayoutOrder,
    Parent = SubTabPill,
})

local subTabGeneralBtn = create("TextButton", {
    Size = UDim2.new(0, 96, 0, 24),
    BackgroundColor3 = Color3.fromRGB(245, 245, 250),
    BorderSizePixel = 0,
    Font = Enum.Font.GothamBold,
    Text = "General",
    TextSize = 11,
    TextColor3 = Color3.fromRGB(14, 14, 18),
    AutoButtonColor = false,
    LayoutOrder = 1,
    ZIndex = 22,
    Parent = SubTabPill,
})
addCorner(subTabGeneralBtn, 999)

local subTabSecondaryBtn = create("TextButton", {
    Size = UDim2.new(0, 96, 0, 24),
    BackgroundColor3 = Color3.fromRGB(19, 19, 25),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Font = Enum.Font.GothamMedium,
    Text = "Modules",
    TextSize = 11,
    TextColor3 = Theme.TextMuted,
    Visible = false,
    AutoButtonColor = false,
    LayoutOrder = 2,
    ZIndex = 22,
    Parent = SubTabPill,
})
addCorner(subTabSecondaryBtn, 999)

local ContentArea = create("Frame", {
    Name = "ContentArea",
    AnchorPoint = Vector2.new(0.5, 0),
    Size = UDim2.new(0, 720, 1, -224),
    Position = UDim2.new(0.5, 0, 0, 134),
    BackgroundTransparency = 1,
    ClipsDescendants = true,
    ZIndex = 12,
    Parent = MainHolder,
})

local KeybindsPanel = create("Frame", {
    Name = "KeybindsPanel",
    Position = UDim2.new(0, 22, 0.45, -70),
    Size = UDim2.new(0, 195, 0, 0),
    AutomaticSize = Enum.AutomaticSize.Y,
    BackgroundColor3 = Color3.fromRGB(19, 19, 24),
    BackgroundTransparency = 0.04,
    BorderSizePixel = 0,
    Active = true,
    ZIndex = 18,
    Parent = MainHolder,
})
addCorner(KeybindsPanel, 10)
addStroke(KeybindsPanel, Color3.fromRGB(40, 40, 52), 1)
create("UIPadding", {
    PaddingTop = UDim.new(0, 10),
    PaddingBottom = UDim.new(0, 10),
    PaddingLeft = UDim.new(0, 12),
    PaddingRight = UDim.new(0, 12),
    Parent = KeybindsPanel,
})
create("UIListLayout", {
    Padding = UDim.new(0, 6),
    SortOrder = Enum.SortOrder.LayoutOrder,
    Parent = KeybindsPanel,
})

local kbHeader = create("TextLabel", {
    Size = UDim2.new(1, 0, 0, 18),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold,
    Text = "Keybinds",
    TextSize = 11,
    TextColor3 = Theme.TextWhite,
    TextXAlignment = Enum.TextXAlignment.Left,
    LayoutOrder = 1,
    ZIndex = 19,
    Parent = KeybindsPanel,
})
local kbDiv = create("Frame", {
    Size = UDim2.new(1, 0, 0, 1),
    BackgroundColor3 = Color3.fromRGB(36, 36, 46),
    BorderSizePixel = 0,
    LayoutOrder = 2,
    ZIndex = 19,
    Parent = KeybindsPanel,
})
local kbAimValLbl = nil
local kbMenuValLbl = nil
local kbKillAllValLbl = nil
do
    local function addKbLine(name, valText, order)
        local row = create("Frame", {
            Size = UDim2.new(1, 0, 0, 16),
            BackgroundTransparency = 1,
            LayoutOrder = order,
            ZIndex = 19,
            Parent = KeybindsPanel,
        })
        create("TextLabel", {
            Size = UDim2.new(0.55, 0, 1, 0),
            BackgroundTransparency = 1,
            Font = Enum.Font.Gotham,
            Text = name,
            TextSize = 11,
            TextColor3 = Theme.TextMuted,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 20,
            Parent = row,
        })
        local vLbl = create("TextLabel", {
            Size = UDim2.new(0.45, 0, 1, 0),
            Position = UDim2.new(0.55, 0, 0, 0),
            BackgroundTransparency = 1,
            Font = Enum.Font.GothamMedium,
            Text = valText,
            TextSize = 11,
            TextColor3 = Theme.TextWhite,
            TextXAlignment = Enum.TextXAlignment.Right,
            ZIndex = 20,
            Parent = row,
        })
        return vLbl
    end
    kbAimValLbl = addKbLine("Aimbot", "hold  RMB", 3)
    kbMenuValLbl = addKbLine("Menu", "toggle  Insert", 4)
    kbKillAllValLbl = addKbLine("Kill All", "toggle  K", 5)
end

local kbMeContainer = create("Frame", {
    Name = "MeKeybindsList",
    Size = UDim2.new(1, 0, 0, 0),
    AutomaticSize = Enum.AutomaticSize.Y,
    BackgroundTransparency = 1,
    Visible = false,
    LayoutOrder = 6,
    ZIndex = 19,
    Parent = KeybindsPanel,
})
create("UIListLayout", {
    Padding = UDim.new(0, 4),
    SortOrder = Enum.SortOrder.LayoutOrder,
    Parent = kbMeContainer,
})

refreshMeKeybindsPanel = function()
    if not kbMeContainer or not kbMeContainer.Parent then return end
    for _, ch in ipairs(kbMeContainer:GetChildren()) do
        if not ch:IsA("UIListLayout") then
            ch:Destroy()
        end
    end
    local count = 0
    for _, featName in ipairs(featureKeybindOrder) do
        local kName = featureKeybinds[featName]
        if type(kName) == "string" and kName ~= "" and kName ~= "None" then
            count = count + 1
            local isOn = toggleStates[featName] == true
            local row = create("Frame", {
                Size = UDim2.new(1, 0, 0, 16),
                BackgroundTransparency = 1,
                LayoutOrder = count,
                ZIndex = 19,
                Parent = kbMeContainer,
            })
            create("TextLabel", {
                Size = UDim2.new(0.62, 0, 1, 0),
                BackgroundTransparency = 1,
                Font = Enum.Font.Gotham,
                Text = featName,
                TextSize = 11,
                TextColor3 = isOn and Theme.TextWhite or Theme.TextMuted,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                ZIndex = 20,
                Parent = row,
            })
            create("TextLabel", {
                Size = UDim2.new(0.38, 0, 1, 0),
                Position = UDim2.new(0.62, 0, 0, 0),
                BackgroundTransparency = 1,
                Font = Enum.Font.GothamMedium,
                Text = (isOn and "on  " or "off  ") .. kName,
                TextSize = 10,
                TextColor3 = isOn and Theme.Green or Theme.TextWhite,
                TextXAlignment = Enum.TextXAlignment.Right,
                TextTruncate = Enum.TextTruncate.AtEnd,
                ZIndex = 20,
                Parent = row,
            })
        end
    end
    kbMeContainer.Visible = (count > 0)
end

do
    local kbDrag, kbStart, kbPos = false, nil, nil
    KeybindsPanel.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            kbDrag = true
            kbStart = input.Position
            kbPos = KeybindsPanel.Position
        end
    end)
    KeybindsPanel.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            kbDrag = false
        end
    end)
    trackConnection(UserInputService.InputChanged:Connect(function(input)
        if kbDrag and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - kbStart
            KeybindsPanel.Position = UDim2.new(kbPos.X.Scale, kbPos.X.Offset + delta.X, kbPos.Y.Scale, kbPos.Y.Offset + delta.Y)
        end
    end))
end

local BottomDock = create("Frame", {
    Name = "BottomDock",
    AnchorPoint = Vector2.new(0.5, 0),
    Position = UDim2.new(0.5, 0, 1, -68),
    Size = UDim2.new(0, 0, 0, 38),
    AutomaticSize = Enum.AutomaticSize.X,
    BackgroundColor3 = Color3.fromRGB(19, 19, 25),
    BorderSizePixel = 0,
    ZIndex = 22,
    Parent = MainHolder,
})
addCorner(BottomDock, 999)
addStroke(BottomDock, Color3.fromRGB(44, 44, 56), 1)
create("UIPadding", {
    PaddingLeft = UDim.new(0, 10),
    PaddingRight = UDim.new(0, 12),
    Parent = BottomDock,
})
create("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal,
    VerticalAlignment = Enum.VerticalAlignment.Center,
    Padding = UDim.new(0, 8),
    SortOrder = Enum.SortOrder.LayoutOrder,
    Parent = BottomDock,
})

local dockPills = {}
local function createDockTogglePill(label, toggleName, order)
    local btn = create("TextButton", {
        Size = UDim2.new(0, 0, 0, 24),
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundColor3 = Color3.fromRGB(34, 34, 42),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
        LayoutOrder = order,
        ZIndex = 23,
        Parent = BottomDock,
    })
    addCorner(btn, 999)
    create("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), Parent = btn })
    create("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 6), Parent = btn })

    local dot = create("Frame", {
        Size = UDim2.new(0, 6, 0, 6),
        BackgroundColor3 = Theme.TextDark,
        BorderSizePixel = 0,
        ZIndex = 24,
        Parent = btn,
    })
    addCorner(dot, 999)

    local lbl = create("TextLabel", {
        Size = UDim2.new(0, 0, 1, 0),
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium,
        Text = label,
        TextSize = 11,
        TextColor3 = Theme.TextMuted,
        ZIndex = 24,
        Parent = btn,
    })

    local function sync()
        local isOn = toggleStates[toggleName] == true
        btn.BackgroundTransparency = isOn and 0 or 1
        dot.BackgroundColor3 = isOn and Theme.TextWhite or Theme.TextDark
        lbl.TextColor3 = isOn and Theme.TextWhite or Theme.TextMuted
    end

    btn.MouseButton1Click:Connect(function()
        if registeredToggles[toggleName] then
            registeredToggles[toggleName].Set(not registeredToggles[toggleName].Get())
            sync()
        end
    end)

    dockPills[toggleName] = sync
    return sync
end

createDockTogglePill("Aimbot", "Enable Aimbot", 1)
createDockTogglePill("Trigger", "Vrai Triggerbot (Auto Shoot)", 2)
createDockTogglePill("ESP", "Enable ESP", 3)

create("Frame", {
    Size = UDim2.new(0, 1, 0, 16),
    BackgroundColor3 = Color3.fromRGB(42, 42, 54),
    BorderSizePixel = 0,
    LayoutOrder = 4,
    ZIndex = 23,
    Parent = BottomDock,
})

local dockConfigLabel = create("TextLabel", {
    Size = UDim2.new(0, 0, 0, 24),
    AutomaticSize = Enum.AutomaticSize.X,
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamMedium,
    Text = "default",
    TextSize = 11,
    TextColor3 = Theme.TextWhite,
    LayoutOrder = 5,
    ZIndex = 23,
    Parent = BottomDock,
})

create("Frame", {
    Size = UDim2.new(0, 1, 0, 16),
    BackgroundColor3 = Color3.fromRGB(42, 42, 54),
    BorderSizePixel = 0,
    LayoutOrder = 6,
    ZIndex = 23,
    Parent = BottomDock,
})

local dockHideBtn = create("TextButton", {
    Size = UDim2.new(0, 0, 0, 22),
    AutomaticSize = Enum.AutomaticSize.X,
    BackgroundColor3 = Color3.fromRGB(30, 30, 38),
    BorderSizePixel = 0,
    Font = Enum.Font.GothamMedium,
    Text = "  Insert  ",
    TextSize = 10,
    TextColor3 = Theme.TextWhite,
    AutoButtonColor = false,
    LayoutOrder = 7,
    ZIndex = 23,
    Parent = BottomDock,
})
addCorner(dockHideBtn, 5)
addStroke(dockHideBtn, Color3.fromRGB(48, 48, 62), 1)

create("TextLabel", {
    Size = UDim2.new(0, 0, 0, 22),
    AutomaticSize = Enum.AutomaticSize.X,
    BackgroundTransparency = 1,
    Font = Enum.Font.Gotham,
    Text = "hide",
    TextSize = 11,
    TextColor3 = Theme.TextMuted,
    LayoutOrder = 8,
    ZIndex = 23,
    Parent = BottomDock,
})

local Tabs = {
    { Name = "Aim", Display = "Aimbot", Sub1 = "General", Icon = "rbxassetid://10723415903" },
    { Name = "Visual", Display = "Visuals", Sub1 = "ESP", Icon = "rbxassetid://10723346959" },
    { Name = "Misc", Display = "Misc", Sub1 = "Rivals", Icon = "rbxassetid://10723396107" },
    { Name = "Me", Display = "Me", Sub1 = "Movement", Icon = "rbxassetid://10747373176" },
    { Name = "Settings", Display = "Configs", Sub1 = "Config", Icon = "rbxassetid://10734950309" },
    { Name = "Help", Display = "Help", Sub1 = "Support", Icon = "rbxassetid://10723406988" },
}

local TabButtons = {}
local CategoryPages = {}
local currentTab = "Aim"
local colWidth = 344

local function updateSubTabLabels(targetName)
    for _, t in ipairs(Tabs) do
        if t.Name == targetName then
            subTabGeneralBtn.Text = t.Sub1 or "General"
            subTabSecondaryBtn.Text = t.Sub2 or "Modules"
            break
        end
    end
end

local function setSubTabVisual(isFirst)
    if isFirst then
        subTabGeneralBtn.BackgroundColor3 = Color3.fromRGB(245, 245, 250)
        subTabGeneralBtn.BackgroundTransparency = 0
        subTabGeneralBtn.TextColor3 = Color3.fromRGB(14, 14, 18)
        subTabGeneralBtn.Font = Enum.Font.GothamBold

        subTabSecondaryBtn.BackgroundTransparency = 1
        subTabSecondaryBtn.TextColor3 = Theme.TextMuted
        subTabSecondaryBtn.Font = Enum.Font.GothamMedium
    else
        subTabSecondaryBtn.BackgroundColor3 = Color3.fromRGB(245, 245, 250)
        subTabSecondaryBtn.BackgroundTransparency = 0
        subTabSecondaryBtn.TextColor3 = Color3.fromRGB(14, 14, 18)
        subTabSecondaryBtn.Font = Enum.Font.GothamBold

        subTabGeneralBtn.BackgroundTransparency = 1
        subTabGeneralBtn.TextColor3 = Theme.TextMuted
        subTabGeneralBtn.Font = Enum.Font.GothamMedium
    end
end

local function selectCategory(targetName)
    if currentTab == targetName then return end
    currentTab = targetName
    updateSubTabLabels(targetName)
    setSubTabVisual(true)
    if pageSubTabHandlers[targetName] then
        pageSubTabHandlers[targetName](1)
    end
    for name, data in pairs(TabButtons) do
        local isSel = (name == targetName)
        tween(data.Button, 0.15, {
            BackgroundTransparency = isSel and 0.15 or 1,
            BackgroundColor3 = isSel and Color3.fromRGB(46, 46, 56) or Color3.fromRGB(0, 0, 0),
        })
        if data.Stroke then
            data.Stroke.Transparency = isSel and 0.3 or 1
            data.Stroke.Color = Color3.fromRGB(100, 100, 120)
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

homeCircleBtn.MouseButton1Click:Connect(function()
    selectCategory("Aim")
end)
rightCircleBtn.MouseButton1Click:Connect(function()
    selectCategory("Settings")
end)
subTabGeneralBtn.MouseButton1Click:Connect(function()
    setSubTabVisual(true)
    if pageSubTabHandlers[currentTab] then
        pageSubTabHandlers[currentTab](1)
    end
    local p = CategoryPages[currentTab]
    if p then p.CanvasPosition = Vector2.new(0, 0) end
end)
subTabSecondaryBtn.MouseButton1Click:Connect(function()
    setSubTabVisual(false)
    if pageSubTabHandlers[currentTab] then
        pageSubTabHandlers[currentTab](2)
    else
        local p = CategoryPages[currentTab]
        if p then p.CanvasPosition = Vector2.new(0, 260) end
    end
end)

for i, tabInfo in ipairs(Tabs) do
    local tabName = tabInfo.Name
    local isFirst = (i == 1)

    local btn = create("TextButton", {
        Name = "Tab_" .. tabName,
        Size = UDim2.new(0, 82, 0, 32),
        BackgroundColor3 = isFirst and Color3.fromRGB(46, 46, 56) or Color3.fromRGB(0, 0, 0),
        BackgroundTransparency = isFirst and 0.15 or 1,
        BorderSizePixel = 0,
        Font = Enum.Font.GothamMedium,
        Text = "",
        AutoButtonColor = false,
        Active = true,
        Selectable = true,
        LayoutOrder = i,
        ZIndex = 23,
        Parent = navContainer,
    })
    addCorner(btn, 999)
    local stroke = addStroke(btn, Color3.fromRGB(100, 100, 120), 1)
    stroke.Transparency = isFirst and 0.3 or 1

    create("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 6),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = btn,
    })

    local icon = create("ImageLabel", {
        Name = "Icon",
        Size = UDim2.new(0, 15, 0, 15),
        BackgroundTransparency = 1,
        Image = tabInfo.Icon,
        ImageColor3 = isFirst and Theme.TextWhite or Theme.TextMuted,
        Active = false,
        LayoutOrder = 1,
        ZIndex = 24,
        Parent = btn,
    })

    local label = create("TextLabel", {
        Name = "Label",
        Size = UDim2.new(0, 0, 1, 0),
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium,
        Text = tabInfo.Display or tabName,
        TextSize = 11,
        TextColor3 = isFirst and Theme.TextWhite or Theme.TextMuted,
        TextXAlignment = Enum.TextXAlignment.Center,
        Active = false,
        LayoutOrder = 2,
        ZIndex = 24,
        Parent = btn,
    })

    local page = create("ScrollingFrame", {
        Name = "Page_" .. tabName,
        Size = UDim2.new(1, 0, 1, 0),
        Position = UDim2.new(0, 0, 0, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = Theme.AccentDim,
        ScrollBarImageTransparency = 1,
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
        Icon = icon,
        Label = label,
    }

    local function onTabTriggered()
        selectCategory(tabName)
    end

    btn.MouseButton1Click:Connect(onTabTriggered)
    btn.Activated:Connect(onTabTriggered)

    btn.MouseEnter:Connect(function()
        if currentTab ~= tabName then
            tween(label, 0.12, { TextColor3 = Theme.TextWhite })
            tween(icon, 0.12, { ImageColor3 = Theme.TextWhite })
        end
    end)
    btn.MouseLeave:Connect(function()
        if currentTab ~= tabName then
            tween(label, 0.12, { TextColor3 = Theme.TextMuted })
            tween(icon, 0.12, { ImageColor3 = Theme.TextMuted })
        end
    end)
end
updateSubTabLabels("Aim")

local function createSection(parent, titleText, sizeUDim)
    local card = create("Frame", {
        Name = "Section_" .. titleText:gsub("%s+", ""),
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = Color3.fromRGB(19, 19, 24),
        BorderSizePixel = 0,
        ZIndex = 14,
        Parent = parent,
    })
    addCorner(card, 12)
    addStroke(card, Color3.fromRGB(38, 38, 48), 1)

    local secHeader = create("Frame", {
        Size = UDim2.new(1, 0, 0, 34),
        BackgroundTransparency = 1,
        ZIndex = 15,
        Parent = card,
    })

    local secTitle = create("TextLabel", {
        Size = UDim2.new(1, -28, 1, 0),
        Position = UDim2.new(0, 14, 0, 0),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        Text = titleText,
        TextSize = 12,
        TextColor3 = Theme.TextWhite,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 16,
        Parent = secHeader,
    })

    local contentFrame = create("Frame", {
        Name = "Content",
        Size = UDim2.new(1, -28, 0, 0),
        Position = UDim2.new(0, 14, 0, 34),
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

local function createToggle(parent, labelText, defaultVal, callback, allowBind)
    local val = defaultVal or false
    local hasInlineBind = (allowBind == true)
    toggleStates[labelText] = val

    local row = create("Frame", {
        Name = "Toggle_" .. labelText:gsub("%s+", ""),
        Size = UDim2.new(1, 0, 0, 28),
        BackgroundTransparency = 1,
        ZIndex = 16,
        Parent = parent,
    })

    local lbl = create("TextLabel", {
        Size = UDim2.new(1, hasInlineBind and -124 or -48, 1, 0),
        Position = UDim2.new(0, 0, 0, 0),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium,
        Text = labelText,
        TextSize = 12,
        TextColor3 = val and Theme.TextWhite or Theme.TextMuted,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 16,
        Parent = row,
    })

    local bindBtn = nil
    local bindStroke = nil
    local clearBtn = nil
    local clearStroke = nil
    local captureConn = nil
    local curBindKey = featureKeybinds[labelText]

    local function syncBindVisual()
        if not hasInlineBind or not bindBtn then return end
        local bound = type(curBindKey) == "string" and curBindKey ~= "" and curBindKey ~= "None"
        bindBtn.Text = bound and curBindKey or "None"
        bindBtn.TextColor3 = bound and Color3.fromRGB(13, 13, 16) or Theme.TextMuted
        bindBtn.BackgroundColor3 = bound and Theme.Accent or Theme.ButtonBg
        bindStroke.Color = bound and Theme.Accent or Theme.CardStroke
        clearBtn.BackgroundTransparency = bound and 0 or 0.45
        clearBtn.TextColor3 = bound and Theme.TextWhite or Theme.TextMuted
        clearStroke.Transparency = bound and 0.15 or 0.55
    end

    if hasInlineBind then
        table.insert(featureKeybindOrder, labelText)
        clearBtn = create("TextButton", {
            Size = UDim2.new(0, 18, 0, 18),
            Position = UDim2.new(1, -62, 0.5, -9),
            BackgroundColor3 = Color3.fromRGB(122, 26, 48),
            BorderSizePixel = 0,
            Font = Enum.Font.GothamBold,
            Text = "X",
            TextSize = 10,
            TextColor3 = Theme.TextMuted,
            AutoButtonColor = false,
            Selectable = false,
            ZIndex = 18,
            Parent = row,
        })
        addCorner(clearBtn, 4)
        clearStroke = addStroke(clearBtn, Theme.Red, 1)

        bindBtn = create("TextButton", {
            Size = UDim2.new(0, 52, 0, 18),
            Position = UDim2.new(1, -118, 0.5, -9),
            BackgroundColor3 = Theme.ButtonBg,
            BorderSizePixel = 0,
            Font = Enum.Font.GothamBold,
            Text = "None",
            TextSize = 9,
            TextColor3 = Theme.TextMuted,
            TextTruncate = Enum.TextTruncate.AtEnd,
            AutoButtonColor = false,
            Selectable = false,
            ZIndex = 18,
            Parent = row,
        })
        addCorner(bindBtn, 4)
        bindStroke = addStroke(bindBtn, Theme.CardStroke, 1)
        syncBindVisual()

        local function cancelCapture()
            if captureConn then
                captureConn:Disconnect()
                captureConn = nil
            end
            isRebindingInlineKey = false
            syncBindVisual()
        end

        clearBtn.MouseEnter:Connect(function()
            tween(clearBtn, 0.12, { BackgroundColor3 = Theme.Red, BackgroundTransparency = 0, TextColor3 = Theme.TextWhite })
            tween(clearStroke, 0.12, { Transparency = 0, Color = Theme.TextWhite })
        end)
        clearBtn.MouseLeave:Connect(function()
            local bound = type(curBindKey) == "string" and curBindKey ~= "" and curBindKey ~= "None"
            tween(clearBtn, 0.12, {
                BackgroundColor3 = Color3.fromRGB(122, 26, 48),
                BackgroundTransparency = bound and 0 or 0.45,
                TextColor3 = bound and Theme.TextWhite or Theme.TextMuted,
            })
            tween(clearStroke, 0.12, { Transparency = bound and 0.15 or 0.55, Color = Theme.Red })
        end)

        clearBtn.MouseButton1Click:Connect(function()
            if activeInlineCaptureCancel == cancelCapture then
                activeInlineCaptureCancel()
                activeInlineCaptureCancel = nil
            end
            curBindKey = nil
            featureKeybinds[labelText] = nil
            syncBindVisual()
            if refreshMeKeybindsPanel then refreshMeKeybindsPanel() end
        end)

        bindBtn.MouseEnter:Connect(function()
            if not captureConn then
                tween(bindStroke, 0.12, { Color = Theme.TextWhite })
            end
        end)
        bindBtn.MouseLeave:Connect(function()
            if not captureConn then
                local bound = type(curBindKey) == "string" and curBindKey ~= "" and curBindKey ~= "None"
                tween(bindStroke, 0.12, { Color = bound and Theme.Accent or Theme.CardStroke })
            end
        end)

        bindBtn.MouseButton1Click:Connect(function()
            local wasSame = (activeInlineCaptureCancel == cancelCapture)
            if activeInlineCaptureCancel then
                activeInlineCaptureCancel()
                activeInlineCaptureCancel = nil
            end
            if wasSame then return end
            activeInlineCaptureCancel = cancelCapture
            isRebindingInlineKey = true
            bindBtn.Text = "..."
            bindBtn.TextColor3 = Theme.TextWhite
            bindBtn.BackgroundColor3 = Theme.CardStrokeFocus
            bindStroke.Color = Theme.TextWhite

            captureConn = UserInputService.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode ~= Enum.KeyCode.Unknown then
                    if captureConn then
                        captureConn:Disconnect()
                        captureConn = nil
                    end
                    activeInlineCaptureCancel = nil
                    if input.KeyCode ~= Enum.KeyCode.Escape then
                        curBindKey = input.KeyCode.Name
                        featureKeybinds[labelText] = curBindKey
                    end
                    syncBindVisual()
                    if refreshMeKeybindsPanel then refreshMeKeybindsPanel() end
                    task.delay(0.15, function()
                        isRebindingInlineKey = false
                    end)
                end
            end)
        end)
    end

    local switch = create("TextButton", {
        Size = UDim2.new(0, 38, 0, 20),
        Position = UDim2.new(1, -38, 0.5, -10),
        BackgroundColor3 = val and Theme.ToggleOn or Theme.ToggleOff,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
        Selectable = false,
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
        if dockPills and dockPills[labelText] then
            dockPills[labelText]()
        end
        if hasInlineBind and refreshMeKeybindsPanel then
            refreshMeKeybindsPanel()
        end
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
        SetBind = function(kName)
            if not hasInlineBind then return end
            if type(kName) == "string" and kName ~= "" and kName ~= "None" then
                curBindKey = kName
                featureKeybinds[labelText] = kName
            else
                curBindKey = nil
                featureKeybinds[labelText] = nil
            end
            syncBindVisual()
            if refreshMeKeybindsPanel then refreshMeKeybindsPanel() end
        end,
        GetBind = function() return curBindKey end,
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
    dropdownStates[labelText] = selected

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
            dropdownStates[labelText] = selected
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

    registeredDropdowns[labelText] = {
        Set = function(opt)
            if type(opt) ~= "string" then return end
            selected = opt
            dropdownStates[labelText] = selected
            mainBtn.Text = "  " .. selected
            optList.Visible = false
            isOpen = false
            arrow.Text = "v"
            if callback then
                pcall(callback, selected)
            end
        end,
        Get = function() return selected end,
    }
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
        Selectable = false,
        ZIndex = 16,
        Parent = row,
    })
    addCorner(btn, 4)
    local btnStroke = addStroke(btn, Theme.CardStroke, 1)

    local conn = nil
    local function cancelKeybindCapture()
        if conn then
            conn:Disconnect()
            conn = nil
        end
        listening = false
        isRebindingInlineKey = false
        btn.Text = "[" .. curKeyName .. "]"
        btn.TextColor3 = Theme.TextWhite
        btnStroke.Color = Theme.CardStroke
    end

    btn.MouseButton1Click:Connect(function()
        if listening then
            if activeInlineCaptureCancel == cancelKeybindCapture then
                activeInlineCaptureCancel = nil
            end
            cancelKeybindCapture()
            return
        end
        if activeInlineCaptureCancel then
            activeInlineCaptureCancel()
            activeInlineCaptureCancel = nil
        end
        listening = true
        isRebindingInlineKey = true
        activeInlineCaptureCancel = cancelKeybindCapture
        btn.Text = "[...]"
        btn.TextColor3 = Theme.Accent
        btnStroke.Color = Theme.Accent

        conn = UserInputService.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode ~= Enum.KeyCode.Unknown then
                if conn then conn:Disconnect(); conn = nil end
                activeInlineCaptureCancel = nil
                listening = false
                if input.KeyCode ~= Enum.KeyCode.Escape then
                    curKeyName = input.KeyCode.Name
                    keybindStates[labelText] = curKeyName
                    if callback then
                        pcall(callback, input.KeyCode, curKeyName, false)
                    end
                end
                btn.Text = "[" .. curKeyName .. "]"
                btn.TextColor3 = Theme.TextWhite
                btnStroke.Color = Theme.CardStroke
                task.delay(0.15, function()
                    isRebindingInlineKey = false
                end)
            elseif input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.MouseButton2 then
                if conn then conn:Disconnect(); conn = nil end
                activeInlineCaptureCancel = nil
                listening = false
                curKeyName = (input.UserInputType == Enum.UserInputType.MouseButton2) and "RMB" or "LMB"
                btn.Text = "[" .. curKeyName .. "]"
                btn.TextColor3 = Theme.TextWhite
                btnStroke.Color = Theme.CardStroke
                keybindStates[labelText] = curKeyName
                if callback then
                    pcall(callback, input.UserInputType, curKeyName, true)
                end
                task.delay(0.15, function()
                    isRebindingInlineKey = false
                end)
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
    colorStates[titleText] = { R = curCol.R, G = curCol.G, B = curCol.B }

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
            colorStates[titleText] = { R = curCol.R, G = curCol.G, B = curCol.B }
            preview.BackgroundColor3 = curCol
            if callback then
                pcall(callback, curCol)
            end
        end)
    end

    registeredColorPickers[titleText] = {
        Set = function(col)
            if typeof(col) ~= "Color3" then return end
            curCol = col
            colorStates[titleText] = { R = curCol.R, G = curCol.G, B = curCol.B }
            preview.BackgroundColor3 = curCol
            if callback then
                pcall(callback, curCol)
            end
        end,
        Get = function() return curCol end,
    }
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

local GunConfig = {
    NoRecoil = false,
    NoSpread = false,
    InstantReload = false,
    Triggerbot = false,
    KatanaBlocker = false,
}

local KillAllConfig = {
    Enabled = false,
    Key = Enum.KeyCode.K,
    KeyName = "K",
    IsMouse = false,
    Height = 9,
    MapOnly = true,
    MapRange = 450,
}
local currentKillAllTarget = nil
local lastKillAllShot = 0
local isKillAllShooting = false
local killAllMapOrigin = nil
local lastKillAllTpPos = nil

local isTeammate

local FriendListConfig = {
    IgnoreAim = true,
    VisualBlue = true,
    AutoTeamFriends = true,
    Color = Color3.fromRGB(60, 150, 255),
    Selected = {},
}
local friendListRefreshers = {}

local function isManualFriend(player)
    if not player then return false end
    return FriendListConfig.Selected[tostring(player.UserId)] == true
        or FriendListConfig.Selected[player.Name] == true
end

local function isPlayerFriend(player)
    if not player or player == LocalPlayer then return false end
    if FriendListConfig.AutoTeamFriends and isTeammate and isTeammate(player) then
        return true
    end
    return isManualFriend(player)
end

local function refreshAllFriendsLists()
    for _, fn in ipairs(friendListRefreshers) do
        pcall(fn)
    end
end

local function createFriendsListWidget(parent)
    local scroll = create("ScrollingFrame", {
        Name = "FriendsListScroll",
        Size = UDim2.new(1, 0, 0, 128),
        BackgroundColor3 = Theme.MainBg,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = Theme.AccentDim,
        ScrollBarImageTransparency = 1,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ZIndex = 16,
        Parent = parent,
    })
    addCorner(scroll, 6)
    addStroke(scroll, Theme.CardStroke, 1)
    create("UIListLayout", {
        Padding = UDim.new(0, 4),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = scroll,
    })
    create("UIPadding", {
        PaddingTop = UDim.new(0, 4),
        PaddingBottom = UDim.new(0, 4),
        PaddingLeft = UDim.new(0, 4),
        PaddingRight = UDim.new(0, 6),
        Parent = scroll,
    })

    local function rebuild()
        if not scroll or not scroll.Parent then return end
        for _, child in ipairs(scroll:GetChildren()) do
            if child:IsA("TextButton") or child:IsA("TextLabel") then
                child:Destroy()
            end
        end

        local list = {}
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer then
                table.insert(list, p)
            end
        end
        table.sort(list, function(a, b)
            return a.Name:lower() < b.Name:lower()
        end)

        if #list == 0 then
            create("TextLabel", {
                Size = UDim2.new(1, 0, 0, 26),
                BackgroundTransparency = 1,
                Font = Enum.Font.Gotham,
                Text = "Aucun autre joueur dans le serveur",
                TextSize = 11,
                TextColor3 = Theme.TextDark,
                ZIndex = 17,
                Parent = scroll,
            })
            return
        end

        for _, p in ipairs(list) do
            local isManual = isManualFriend(p)
            local isTeamFriend = (FriendListConfig.AutoTeamFriends == true) and isTeammate and isTeammate(p)
            local isSel = isManual or isTeamFriend
            local displayTxt = (p.DisplayName and p.DisplayName ~= p.Name)
                and ("  @" .. p.Name .. " (" .. p.DisplayName .. ")")
                or ("  @" .. p.Name)
            local rowBtn = create("TextButton", {
                Size = UDim2.new(1, 0, 0, 24),
                BackgroundColor3 = isSel and Color3.fromRGB(24, 46, 82) or Theme.CardBg,
                BorderSizePixel = 0,
                Font = Enum.Font.GothamMedium,
                Text = displayTxt,
                TextSize = 11,
                TextColor3 = isSel and Color3.fromRGB(130, 195, 255) or Theme.TextMuted,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                AutoButtonColor = false,
                Selectable = false,
                ZIndex = 17,
                Parent = scroll,
            })
            addCorner(rowBtn, 4)
            addStroke(rowBtn, isSel and FriendListConfig.Color or Theme.CardStroke, 1)

            if isSel then
                create("TextLabel", {
                    Size = UDim2.new(0, 56, 1, 0),
                    Position = UDim2.new(1, -60, 0, 0),
                    BackgroundTransparency = 1,
                    Font = Enum.Font.GothamBold,
                    Text = isManual and "AMI ✓" or "TEAM ✓",
                    TextSize = 10,
                    TextColor3 = FriendListConfig.Color,
                    TextXAlignment = Enum.TextXAlignment.Right,
                    ZIndex = 18,
                    Parent = rowBtn,
                })
            end

            rowBtn.MouseButton1Click:Connect(function()
                local key = tostring(p.UserId)
                if isTeamFriend and not isManual then
                    showNotification("@" .. p.Name .. " est dans ta team (Friend auto)", FriendListConfig.Color)
                    return
                end
                if FriendListConfig.Selected[key] or FriendListConfig.Selected[p.Name] then
                    FriendListConfig.Selected[key] = nil
                    FriendListConfig.Selected[p.Name] = nil
                    showNotification("Friend retire : @" .. p.Name, Theme.Red)
                else
                    FriendListConfig.Selected[key] = true
                    showNotification("Friend ajoute : @" .. p.Name, FriendListConfig.Color)
                end
                refreshAllFriendsLists()
            end)
        end
    end

    table.insert(friendListRefreshers, rebuild)
    rebuild()
end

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

isTeammate = function(player)
    if not player or not LocalPlayer then return false end
    if player == LocalPlayer then return true end

    if player.Team ~= nil and LocalPlayer.Team ~= nil then
        return player.Team == LocalPlayer.Team
    end

    if player.Neutral == false and LocalPlayer.Neutral == false then
        if player.TeamColor and LocalPlayer.TeamColor and player.TeamColor == LocalPlayer.TeamColor then
            return true
        end
    end

    for _, attrName in ipairs({ "Team", "TeamId", "TeamID", "team", "Side", "Squad", "Party", "MatchTeam", "DuelTeam", "TeamName", "Alliance", "Faction", "CurrentTeam" }) do
        local pAttr = player:GetAttribute(attrName)
        local lAttr = LocalPlayer:GetAttribute(attrName)
        if pAttr ~= nil and lAttr ~= nil and tostring(pAttr) ~= "" and tostring(pAttr) ~= "None" then
            if pAttr == lAttr then
                return true
            end
        end
    end

    local pChar = player.Character
    local lChar = LocalPlayer.Character
    if pChar then
        if pChar:GetAttribute("Teammate") == true or pChar:GetAttribute("Friendly") == true or pChar:GetAttribute("IsTeammate") == true then
            return true
        end
        if lChar then
            for _, attrName in ipairs({ "Team", "TeamId", "TeamID", "team", "Side", "Squad" }) do
                local pcAttr = pChar:GetAttribute(attrName)
                local lcAttr = lChar:GetAttribute(attrName)
                if pcAttr ~= nil and lcAttr ~= nil and tostring(pcAttr) ~= "" and tostring(pcAttr) ~= "None" then
                    if pcAttr == lcAttr then
                        return true
                    end
                end
            end
        end
        for _, child in ipairs(pChar:GetChildren()) do
            local cname = child.Name:lower()
            if cname == "teammate" or cname == "teammatetag" or cname == "ally" or cname == "friendly" then
                return true
            end
        end
    end

    return false
end

local function getRivalsWeaponInfo(character)
    if not character then return nil, nil, nil, nil end
    local tool = character:FindFirstChildOfClass("Tool")
    if tool then
        return tool.Name, tool, nil, nil
    end

    for _, desc in ipairs(character:GetDescendants()) do
        if desc:IsA("Tool") then
            return desc.Name, desc, nil, nil
        end
    end

    local p = Players:GetPlayerFromCharacter(character)
    local pName = p and p.Name or character.Name
    local pDisp = p and p.DisplayName or nil
    local pUid = p and tostring(p.UserId) or nil

    local vmWeaponName = nil
    local matchedVm = nil
    for _, folderName in ipairs({ "ViewModels", "Weapons", "Equipped", "EquippedWeapons" }) do
        local vmFolder = workspace:FindFirstChild(folderName)
        if vmFolder and pName then
            local function scanVmContainer(container)
                for _, vm in ipairs(container:GetChildren()) do
                    if vm:IsA("Folder") and (vm.Name == "ThirdPerson" or vm.Name == "FirstPerson" or vm.Name == "Other" or vm.Name == "World") then
                        scanVmContainer(vm)
                        if matchedVm then return end
                    else
                        local vName = vm.Name
                        local prefix = pName .. " - "
                        local dispPrefix = pDisp and (pDisp .. " - ") or nil
                        if vName:sub(1, #prefix) == prefix then
                            matchedVm = vm
                            vmWeaponName = vName:sub(#prefix + 1)
                            return
                        elseif dispPrefix and vName:sub(1, #dispPrefix) == dispPrefix then
                            matchedVm = vm
                            vmWeaponName = vName:sub(#dispPrefix + 1)
                            return
                        elseif vName == pName or (pDisp and vName == pDisp) or (pUid and vName == pUid)
                            or vm:GetAttribute("Player") == pName or vm:GetAttribute("Owner") == pName or (p and vm:GetAttribute("UserId") == p.UserId) then
                            matchedVm = vm
                            local eqVm = vm:GetAttribute("Weapon") or vm:GetAttribute("Equipped") or vm:GetAttribute("Item") or vm:GetAttribute("Tool")
                            if type(eqVm) == "string" and eqVm ~= "" and eqVm ~= "None" then
                                vmWeaponName = eqVm
                            else
                                local innerModel = vm:FindFirstChildOfClass("Model")
                                if innerModel then
                                    vmWeaponName = innerModel.Name
                                elseif vName:find(" %- ") then
                                    vmWeaponName = vName:match(" %- (.+)$")
                                end
                            end
                            return
                        end
                    end
                end
            end
            scanVmContainer(vmFolder)
            if matchedVm then break end
        end
    end

    local function findWeaponAttr(inst)
        if not inst then return nil end
        for attrName, attrVal in pairs(inst:GetAttributes()) do
            local ln = tostring(attrName):lower()
            if type(attrVal) == "string" and attrVal ~= "" and attrVal ~= "None" and attrVal ~= "Empty" then
                if ln:find("equip") or ln:find("weapon") or ln:find("item") or ln:find("tool") or ln:find("held") or ln:find("hand") or ln:find("gun") or ln:find("melee") or ln:find("sword") or ln:find("knife") or ln:find("current") or ln:find("selected") then
                    return attrVal
                end
            end
        end
        return nil
    end

    local hum = character:FindFirstChildOfClass("Humanoid")
    local backpack = p and p:FindFirstChildOfClass("Backpack")
    local attrWeapon = findWeaponAttr(character) or findWeaponAttr(hum) or findWeaponAttr(p) or findWeaponAttr(backpack)
    if attrWeapon then
        return attrWeapon, nil, matchedVm, nil
    end

    local function scanValueObj(obj)
        if not (obj:IsA("StringValue") or obj:IsA("ObjectValue")) then return nil, nil end
        local ln = obj.Name:lower()
        if ln:find("equip") or ln:find("weapon") or ln:find("item") or ln:find("tool") or ln:find("held") or ln:find("current") or ln:find("selected") or ln:find("gun") or ln:find("melee") then
            local v = obj.Value
            if type(v) == "string" and v ~= "" and v ~= "None" and v ~= "Empty" then
                return v, nil
            elseif typeof(v) == "Instance" then
                return v.Name, v
            end
        end
        return nil, nil
    end

    for _, desc in ipairs(character:GetDescendants()) do
        if not desc:IsA("BasePart") then
            local vn, vo = scanValueObj(desc)
            if vn then return vn, vo, matchedVm, nil end
        end
    end
    if p then
        for _, child in ipairs(p:GetChildren()) do
            local vn, vo = scanValueObj(child)
            if vn then return vn, vo, matchedVm, nil end
            local cn = child.Name:lower()
            if (child:IsA("Folder") or child:IsA("Configuration")) and (cn:find("stat") or cn:find("data") or cn:find("val") or cn:find("weapon") or cn:find("equip") or cn:find("inv") or cn:find("tool")) then
                for _, sub in ipairs(child:GetDescendants()) do
                    local svn, svo = scanValueObj(sub)
                    if svn then return svn, svo, matchedVm, nil end
                end
            end
        end
    end

    if vmWeaponName and vmWeaponName ~= "" then
        return vmWeaponName, nil, matchedVm, nil
    end

    local ignoreModelNames = {
        Humanoid = true, BodyColors = true, Animate = true, ForceField = true, Highlight = true,
        Shirt = true, Pants = true, Clothing = true, Hair = true, Hat = true, Rig = true, Hitbox = true
    }
    for _, child in ipairs(character:GetChildren()) do
        if child:IsA("Model") and not ignoreModelNames[child.Name] and not child.Name:find("Novak") then
            return child.Name, child, matchedVm, nil
        elseif child:IsA("Folder") then
            local fn = child.Name:lower()
            if fn:find("weapon") or fn:find("equip") or fn:find("item") or fn:find("tool") or fn:find("hand") or fn:find("gun") or fn:find("melee") then
                local subModel = child:FindFirstChildOfClass("Model") or child:FindFirstChildOfClass("Tool") or child:FindFirstChildWhichIsA("BasePart")
                if subModel then
                    return subModel.Name, subModel, matchedVm, nil
                end
            end
        end
    end

    local limbIgnore = { Handle = true, RightGrip = true, LeftGrip = true }
    for _, limbName in ipairs({ "RightHand", "Right Arm", "LeftHand", "Left Arm", "UpperTorso", "Torso" }) do
        local limb = character:FindFirstChild(limbName)
        if limb then
            for _, sub in ipairs(limb:GetChildren()) do
                if sub:IsA("Model") or sub:IsA("Tool") then
                    return sub.Name, sub, matchedVm, nil
                elseif (sub:IsA("Weld") or sub:IsA("Motor6D") or sub:IsA("WeldConstraint")) then
                    local targetPart = (sub.Part1 and not sub.Part1:IsDescendantOf(limb)) and sub.Part1 or ((sub.Part0 and not sub.Part0:IsDescendantOf(limb)) and sub.Part0 or nil)
                    if targetPart and targetPart.Parent and targetPart.Parent ~= character and not targetPart.Parent:IsA("Accessory") then
                        local wParent = targetPart.Parent
                        if not ignoreModelNames[wParent.Name] then
                            return wParent.Name, wParent, matchedVm, nil
                        end
                    end
                elseif (sub:IsA("MeshPart") or sub:IsA("BasePart")) and not limbIgnore[sub.Name] and sub.Name ~= limbName then
                    local sn = sub.Name:lower()
                    if sn:find("gun") or sn:find("weapon") or sn:find("sword") or sn:find("knife") or sn:find("blade") or sn:find("rifle") or sn:find("pistol") or sn:find("bat") or sn:find("katana") then
                        return sub.Name, sub, matchedVm, nil
                    end
                end
            end
        end
    end

    if backpack then
        local bpNames = {}
        for _, bpItem in ipairs(backpack:GetChildren()) do
            if bpItem:IsA("Tool") then
                local eqBool = bpItem:FindFirstChild("Equipped")
                if bpItem:GetAttribute("Equipped") == true or (eqBool and eqBool:IsA("BoolValue") and eqBool.Value == true) then
                    return bpItem.Name, bpItem, matchedVm, nil
                end
                table.insert(bpNames, bpItem.Name)
            end
        end
        if #bpNames > 0 then
            local shown = {}
            local lim = math.min(#bpNames, 3)
            for i = 1, lim do
                table.insert(shown, bpNames[i])
            end
            local summary = table.concat(shown, ", ")
            if #bpNames > 3 then
                summary = summary .. " +" .. tostring(#bpNames - 3)
            end
            return nil, nil, matchedVm, summary
        end
    end

    local animator = hum and hum:FindFirstChildOfClass("Animator")
    if animator then
        local knownWeapons = {
            "katana", "scythe", "knife", "fists", "chainsaw", "riot", "trowel",
            "assault", "rifle", "sniper", "shotgun", "revolver", "handgun", "pistol",
            "uzi", "burst", "paintball", "exogun", "flamethrower", "minigun", "bow",
            "crossbow", "daggers", "slingshot", "rpg", "grenade", "flare", "freeze",
            "flashbang", "smoke", "molotov", "medkit", "satchel", "subspace", "warhorn", "sword"
        }
        for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
            if track.IsPlaying then
                local combined = (tostring(track.Animation and track.Animation.Name or "") .. " " .. tostring(track.Name or "")):lower()
                for _, kw in ipairs(knownWeapons) do
                    if combined:find(kw) then
                        return kw:sub(1, 1):upper() .. kw:sub(2), nil, matchedVm, nil
                    end
                end
            end
        end
    end

    return nil, nil, matchedVm, nil
end

local katanaSpecialCache = {}
local function isUsingKatanaSpecial(character)
    if not character or not character.Parent then return false end

    local now = tick()
    local detected = false

    -- 1. Attributs booleens & string stricts de contre/deflect sur Character
    for attrName, attrVal in pairs(character:GetAttributes()) do
        local ln = tostring(attrName):lower()
        if attrVal == true and (ln:find("deflect") or ln:find("parry") or ln:find("reflect") or ln:find("counter") or ln:find("isblocking") or ln:find("blocking") or ln:find("usingability") or ln:find("abilityactive")) then
            detected = true
            break
        elseif type(attrVal) == "string" then
            local lv = attrVal:lower()
            if lv:find("deflect") or lv:find("parry") or lv:find("reflect") or lv:find("counter") then
                detected = true
                break
            end
        end
    end

    -- 2. Attributs sur Player
    local p = Players:GetPlayerFromCharacter(character)
    if not detected and p then
        for attrName, attrVal in pairs(p:GetAttributes()) do
            local ln = tostring(attrName):lower()
            if attrVal == true and (ln:find("deflect") or ln:find("parry") or ln:find("reflect") or ln:find("counter") or ln:find("isblocking") or ln:find("blocking") or ln:find("usingability")) then
                detected = true
                break
            elseif type(attrVal) == "string" then
                local lv = attrVal:lower()
                if lv:find("deflect") or lv:find("parry") or lv:find("reflect") or lv:find("counter") then
                    detected = true
                    break
                end
            end
        end
    end

    -- 3. Chercher l'arme Katana en main uniquement (pas dans le dos / accessoires)
    local eqName, katanaObj, matchedVm = getRivalsWeaponInfo(character)
    local hasKatanaEquipped = (type(eqName) == "string" and eqName:lower():find("katana") ~= nil)
    if not hasKatanaEquipped and matchedVm then
        if matchedVm.Name:lower():find("katana") then
            hasKatanaEquipped = true
        end
    end

    if not detected and not hasKatanaEquipped then
        katanaSpecialCache[character] = nil
        return false
    end

    local function isDeflectAnimName(combined)
        if combined:find("idle") or combined:find("hold") or combined:find("equip")
            or combined:find("walk") or combined:find("run") or combined:find("jump")
            or combined:find("fall") or combined:find("inspect") or combined:find("slash")
            or combined:find("swing") or combined:find("attack") then
            return false
        end
        if combined:find("deflect") or combined:find("parry") or combined:find("reflect")
            or combined:find("counter") or combined:find("katanablock")
            or combined:find("katanaparry") or combined:find("katanadeflect") then
            return true
        end
        if hasKatanaEquipped and (combined:find("block") or combined:find("guard") or combined:find("stance")
            or combined:find("ability") or combined:find("special") or combined:find("secondary")
            or combined:find("rightclick") or combined:find("spin") or combined:find("glint")) then
            return true
        end
        return false
    end

    local function checkWeaponContainer(container)
        if not container then return false end
        for attrName, attrVal in pairs(container:GetAttributes()) do
            local ln = tostring(attrName):lower()
            if attrVal == true and (ln:find("deflect") or ln:find("parry") or ln:find("reflect") or ln:find("counter") or ln:find("isblocking") or ln:find("blocking") or ln:find("guard") or ln:find("ability") or ln:find("special") or ln:find("stance")) then
                return true
            elseif type(attrVal) == "string" then
                local lv = attrVal:lower()
                if lv:find("deflect") or lv:find("parry") or lv:find("reflect") or lv:find("counter") or lv:find("guard") or lv:find("stance") then
                    return true
                end
            end
        end
        for _, d in ipairs(container:GetDescendants()) do
            local dn = d.Name:lower()
            if (d:IsA("Trail") or d:IsA("ParticleEmitter") or d:IsA("Beam") or d:IsA("PointLight") or d:IsA("SpotLight")) and d.Enabled then
                if dn:find("deflect") or dn:find("parry") or dn:find("reflect") or dn:find("counter")
                    or dn:find("glint") or dn:find("guard") or dn:find("ability") or dn:find("special") then
                    return true
                end
            elseif d:IsA("Sound") and d.IsPlaying then
                if not dn:find("equip") and not dn:find("swing") and not dn:find("slash") and not dn:find("hit") and not dn:find("step") and not dn:find("foot") then
                    if dn:find("deflect") or dn:find("parry") or dn:find("reflect") or dn:find("counter")
                        or dn:find("glint") or dn:find("ability") or dn:find("special") or dn:find("guard") or dn:find("shimmer") then
                        return true
                    end
                end
            end
        end
        local vmAnimator = container:FindFirstChildWhichIsA("Animator", true)
        if vmAnimator then
            for _, track in ipairs(vmAnimator:GetPlayingAnimationTracks()) do
                if track.IsPlaying then
                    local combined = (tostring(track.Animation and track.Animation.Name or "") .. " " .. tostring(track.Name or "")):lower()
                    if isDeflectAnimName(combined) then
                        return true
                    end
                end
            end
        end
        return false
    end

    if not detected and checkWeaponContainer(katanaObj) then
        detected = true
    end
    if not detected and checkWeaponContainer(matchedVm) then
        detected = true
    end

    -- 5. Animations actives sur Humanoid / Animator du personnage
    if not detected then
        local hum = character:FindFirstChildOfClass("Humanoid")
        local animator = hum and hum:FindFirstChildOfClass("Animator")
        if animator then
            for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
                if track.IsPlaying then
                    local animName = tostring(track.Animation and track.Animation.Name or ""):lower()
                    local trackName = tostring(track.Name or ""):lower()
                    if isDeflectAnimName(animName .. " " .. trackName) then
                        detected = true
                        break
                    end
                end
            end
        end
    end

    -- 6. Effets / Sons / Values actifs strictement lies au contre dans Character
    if not detected then
        for _, desc in ipairs(character:GetDescendants()) do
            local dName = desc.Name:lower()
            if dName:find("deflect") or dName:find("parry") or dName:find("reflect") or dName:find("counter") or (hasKatanaEquipped and dName:find("glint")) then
                if desc:IsA("ParticleEmitter") or desc:IsA("Beam") or desc:IsA("Trail") or desc:IsA("PointLight") or desc:IsA("SpotLight") then
                    if desc.Enabled then detected = true break end
                elseif desc:IsA("Sound") then
                    if desc.IsPlaying then detected = true break end
                elseif desc:IsA("BoolValue") then
                    if desc.Value == true then detected = true break end
                elseif desc:IsA("StringValue") then
                    local sv = desc.Value:lower()
                    if sv:find("deflect") or sv:find("parry") or sv:find("reflect") then detected = true break end
                end
            end
        end
    end

    -- 7. Effets de deflect dans workspace.Effects / workspace.Debris proches du joueur
    if not detected and hasKatanaEquipped then
        local hrp = character:FindFirstChild("HumanoidRootPart")
        if hrp then
            for _, folderName in ipairs({ "Effects", "Debris", "Projectiles", "VFX" }) do
                local fxFolder = workspace:FindFirstChild(folderName)
                if fxFolder then
                    for _, fx in ipairs(fxFolder:GetChildren()) do
                        local fn = fx.Name:lower()
                        if fn:find("deflect") or fn:find("parry") or fn:find("glint") or fn:find("reflect") then
                            local pos = fx:IsA("BasePart") and fx.Position or (fx:IsA("Model") and fx:GetPivot().Position)
                            if pos and (pos - hrp.Position).Magnitude <= 8 then
                                detected = true
                                break
                            end
                        end
                    end
                    if detected then break end
                end
            end
        end
    end

    if detected then
        katanaSpecialCache[character] = now
        return true
    elseif katanaSpecialCache[character] and (now - katanaSpecialCache[character]) <= 0.12 then
        return true
    end

    return false
end

local function isPartVisible(part, origin)
    if not part then return false end
    local cam = workspace.CurrentCamera
    if not cam then return false end
    local originPos = origin or cam.CFrame.Position
    local ignoreList = { LocalPlayer.Character, cam }

    local rayParams = RaycastParams.new()
    rayParams.FilterType = Enum.RaycastFilterType.Exclude
    rayParams.FilterDescendantsInstances = ignoreList
    rayParams.IgnoreWater = true

    local currentOrigin = originPos
    for _ = 1, 6 do
        local dir = part.Position - currentOrigin
        if dir.Magnitude < 0.05 then return true end
        local result = workspace:Raycast(currentOrigin, dir, rayParams)
        if not result then return true end
        local hit = result.Instance
        if not hit then return true end
        if hit:IsDescendantOf(part.Parent) then return true end
        if (hit.Transparency >= 0.85 and not hit.CanCollide) or hit:FindFirstAncestorOfClass("Accessory") then
            table.insert(ignoreList, hit)
            rayParams.FilterDescendantsInstances = ignoreList
            currentOrigin = result.Position + dir.Unit * 0.08
        else
            return false
        end
    end
    return false
end

local function getTargetPart(character, partPref)
    if not character then return nil end
    if partPref == "Head" then
        return character:FindFirstChild("Head") or character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso") or character:FindFirstChild("HumanoidRootPart") or character.PrimaryPart or character:FindFirstChildWhichIsA("BasePart")
    elseif partPref == "Torso" then
        return character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso") or character:FindFirstChild("HumanoidRootPart") or character:FindFirstChild("Head") or character.PrimaryPart or character:FindFirstChildWhichIsA("BasePart")
    elseif partPref == "Random" then
        local parts = { "Head", "UpperTorso", "Torso", "HumanoidRootPart" }
        for _, pName in ipairs(parts) do
            local found = character:FindFirstChild(pName)
            if found then return found end
        end
    end
    return character:FindFirstChild("Head") or character:FindFirstChild("HumanoidRootPart") or character.PrimaryPart or character:FindFirstChildWhichIsA("BasePart")
end

local function getPredictedPosition(character, part, originPos)
    if not part then return nil end
    local basePos = part.Position
    if not AimbotConfig.Prediction then
        return basePos
    end
    local rootPart = character:FindFirstChild("HumanoidRootPart") or part
    local vel = rootPart.AssemblyLinearVelocity or rootPart.Velocity
    local dt = AimbotConfig.PredictionAmount
    local dist = (originPos - basePos).Magnitude
    local dynamicLead = dt + (dist / 1400) * 0.04
    return basePos + (vel * dynamicLead)
end

local cachedBotModels = {}
local function tryRegisterBotModel(obj)
    if obj and obj:IsA("Model") and not Players:GetPlayerFromCharacter(obj) then
        if obj:FindFirstChildOfClass("Humanoid") then
            cachedBotModels[obj] = true
        end
    end
end
task.spawn(function()
    for _, obj in ipairs(workspace:GetDescendants()) do
        tryRegisterBotModel(obj)
    end
end)
trackConnection(workspace.DescendantAdded:Connect(function(obj)
    if obj:IsA("Humanoid") and obj.Parent and obj.Parent:IsA("Model") then
        cachedBotModels[obj.Parent] = true
    elseif obj:IsA("Model") and obj:FindFirstChildOfClass("Humanoid") then
        cachedBotModels[obj] = true
    end
end))
trackConnection(workspace.DescendantRemoving:Connect(function(obj)
    if cachedBotModels[obj] then
        cachedBotModels[obj] = nil
    end
end))

local function resolvePlayerCharacter(p)
    if not p then return nil end
    if p.Character and p.Character.Parent then
        return p.Character
    end
    for _, folderName in ipairs({ "Players", "Characters", "Entities", "Units" }) do
        local f = workspace:FindFirstChild(folderName)
        if f then
            local m = f:FindFirstChild(p.Name)
            if m and m:IsA("Model") then return m end
        end
    end
    local direct = workspace:FindFirstChild(p.Name)
    if direct and direct:IsA("Model") and direct:FindFirstChildOfClass("Humanoid") then
        return direct
    end
    return nil
end

local function getAimOriginPoint(cam)
    local mb = UserInputService.MouseBehavior
    if mb == Enum.MouseBehavior.LockCenter or mb == Enum.MouseBehavior.LockCurrentPosition then
        local vp = cam.ViewportSize
        return Vector2.new(vp.X * 0.5, vp.Y * 0.5)
    end
    return UserInputService:GetMouseLocation()
end

local function isAimInputHeld()
    if UserInputService:GetFocusedTextBox() then return false end
    if aimKeyHeld then return true end
    local ok, held = pcall(function()
        if AimbotConfig.IsMouse then
            return UserInputService:IsMouseButtonPressed(AimbotConfig.Key)
        elseif AimbotConfig.Key and typeof(AimbotConfig.Key) == "EnumItem" then
            return UserInputService:IsKeyDown(AimbotConfig.Key)
        end
        return false
    end)
    return ok and held == true
end

local function getAimbotTarget()
    local cam = workspace.CurrentCamera
    if not cam then return nil end
    local aimOrigin = getAimOriginPoint(cam)
    local effectiveFOV = AimbotConfig.FOV
    if AimbotConfig.DynamicFOV then
        effectiveFOV = math.clamp(AimbotConfig.FOV * (70 / math.max(cam.FieldOfView, 25)), 20, 600)
    end
    local checkWalls = AimbotConfig.WallCheck or AimbotConfig.VisibilityCheck
    local bestTarget = nil
    local bestScore = math.huge

    local function evaluateModel(model, isPlayerTarget, playerObj)
        if not model or model == LocalPlayer.Character or not isTargetAlive(model) then return end
        if isPlayerTarget and AimbotConfig.TeamCheck and isTeammate(playerObj) then return end
        if isPlayerTarget and FriendListConfig.IgnoreAim and isPlayerFriend(playerObj) then return end
        if GunConfig.KatanaBlocker and isUsingKatanaSpecial(model) then return end

        local targetPart = getTargetPart(model, AimbotConfig.TargetPart)
        if not targetPart then return end

        local screenPos, onScreen = cam:WorldToViewportPoint(targetPart.Position)
        if not onScreen or screenPos.Z <= 0 then return end

        local mouseDist = (Vector2.new(screenPos.X, screenPos.Y) - aimOrigin).Magnitude
        if mouseDist > effectiveFOV then return end

        local camDist = (cam.CFrame.Position - targetPart.Position).Magnitude
        if camDist > AimbotConfig.MaxDistance then return end

        if checkWalls and not isPartVisible(targetPart, cam.CFrame.Position) then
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
        if p ~= LocalPlayer then
            local char = resolvePlayerCharacter(p)
            if char then
                evaluateModel(char, true, p)
            end
        end
    end

    if AimbotConfig.LockBots then
        for obj in pairs(cachedBotModels) do
            if obj and obj.Parent and obj ~= LocalPlayer.Character and not Players:GetPlayerFromCharacter(obj) then
                evaluateModel(obj, false, nil)
            elseif not obj or not obj.Parent then
                cachedBotModels[obj] = nil
            end
        end
    end

    return bestTarget
end

local lastAutoShootTick = 0
local function updateAimbotCamera(dt)
    if isScriptUnloaded then return end
    if KillAllConfig.Enabled then return end
    local cam = workspace.CurrentCamera
    if not cam then return end

    local aimOrigin = getAimOriginPoint(cam)
    local effectiveFOV = AimbotConfig.FOV
    if AimbotConfig.DynamicFOV then
        effectiveFOV = math.clamp(AimbotConfig.FOV * (70 / math.max(cam.FieldOfView, 25)), 20, 600)
    end

    if AimbotConfig.ShowFOV then
        fovCircleFrame.Visible = true
        fovCircleFrame.Position = UDim2.new(0, aimOrigin.X, 0, aimOrigin.Y)
        fovCircleFrame.Size = UDim2.new(0, effectiveFOV * 2, 0, effectiveFOV * 2)
    else
        fovCircleFrame.Visible = false
    end

    if not AimbotConfig.Enabled then
        currentAimbotTarget = nil
        return
    end

    local shouldAim = isAimInputHeld() or AimbotConfig.AutoLock
    if not shouldAim then
        currentAimbotTarget = nil
        return
    end

    if currentAimbotTarget and currentAimbotTarget.IsPlayer and AimbotConfig.TeamCheck and isTeammate(currentAimbotTarget.Player) then
        currentAimbotTarget = nil
    end
    if currentAimbotTarget and currentAimbotTarget.IsPlayer and FriendListConfig.IgnoreAim and isPlayerFriend(currentAimbotTarget.Player) then
        currentAimbotTarget = nil
    end
    if currentAimbotTarget and currentAimbotTarget.Character and GunConfig.KatanaBlocker and isUsingKatanaSpecial(currentAimbotTarget.Character) then
        currentAimbotTarget = nil
    end

    local checkWalls = AimbotConfig.WallCheck or AimbotConfig.VisibilityCheck
    if currentAimbotTarget and currentAimbotTarget.Character then
        local tp = getTargetPart(currentAimbotTarget.Character, AimbotConfig.TargetPart)
        if not tp or (cam.CFrame.Position - tp.Position).Magnitude > AimbotConfig.MaxDistance then
            currentAimbotTarget = nil
        elseif checkWalls and not isPartVisible(tp, cam.CFrame.Position) then
            currentAimbotTarget = nil
        else
            local sp, onScr = cam:WorldToViewportPoint(tp.Position)
            if not onScr or sp.Z <= 0 or (Vector2.new(sp.X, sp.Y) - aimOrigin).Magnitude > (effectiveFOV * 1.4) then
                currentAimbotTarget = nil
            end
        end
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
                local alpha = dt and math.clamp(1 - math.exp(-dt * (28 / s)), 0.05, 0.96) or math.clamp(1 / s, 0.05, 0.96)
                cam.CFrame = cam.CFrame:Lerp(targetCFrame, alpha)
            end
            if AimbotConfig.AutoShoot and (AimbotConfig.HitChance >= 100 or math.random(1, 100) <= AimbotConfig.HitChance) then
                local now = tick()
                if now - lastAutoShootTick >= 0.11 then
                    lastAutoShootTick = now
                    task.spawn(performVirtualShot, aimOrigin)
                end
            end
        end
    else
        currentAimbotTarget = nil
    end
end

pcall(function()
    RunService:BindToRenderStep("NovakAimbot", Enum.RenderPriority.Last.Value + 10, updateAimbotCamera)
end)

trackConnection(UserInputService.InputBegan:Connect(function(input)
    if not AimbotConfig.Enabled or UserInputService:GetFocusedTextBox() then return end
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

        local mousePos = getAimOriginPoint(cam)
        local ray = cam:ViewportPointToRay(mousePos.X, mousePos.Y)

        local rayParams = RaycastParams.new()
        rayParams.FilterType = Enum.RaycastFilterType.Exclude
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
            if GunConfig.KatanaBlocker and isUsingKatanaSpecial(targetModel) then
                return
            end
            if FriendListConfig.IgnoreAim and p and isPlayerFriend(p) then
                return
            end
            if not (AimbotConfig.TeamCheck and isTeammateTarget) and (p ~= nil or AimbotConfig.LockBots) then
                lastTriggerShotTick = now
                performVirtualShot(mousePos)
            end
        end
    end)
    trackConnection(triggerbotConn)
end

local isKatanaActionBound = false
local function setKatanaInputBlocked(shouldBlock)
    if shouldBlock == isKatanaActionBound then return end
    isKatanaActionBound = shouldBlock
    if shouldBlock then
        pcall(function()
            if isFiringMouseDown and mouse1release then
                mouse1release()
            end
            ContextActionService:BindActionAtPriority(
                "NovakKatanaBlocker",
                function()
                    return Enum.ContextActionResult.Sink
                end,
                false,
                Enum.ContextActionPriority.High.Value + 10000,
                Enum.UserInputType.MouseButton1
            )
        end)
    else
        pcall(function()
            ContextActionService:UnbindAction("NovakKatanaBlocker")
        end)
    end
end

trackConnection(RunService.RenderStepped:Connect(function()
    if isScriptUnloaded or not GunConfig.KatanaBlocker then
        katanaBlockActive = false
        setKatanaInputBlocked(false)
        return
    end

    local shouldBlock = false
    if currentAimbotTarget and currentAimbotTarget.Character and isUsingKatanaSpecial(currentAimbotTarget.Character) then
        shouldBlock = true
    else
        local cam = workspace.CurrentCamera
        if cam then
            local mousePos = UserInputService:GetMouseLocation()
            local ray = cam:ViewportPointToRay(mousePos.X, mousePos.Y)
            local rayParams = RaycastParams.new()
            rayParams.FilterType = Enum.RaycastFilterType.Blacklist
            rayParams.FilterDescendantsInstances = { LocalPlayer.Character, cam }
            rayParams.IgnoreWater = true

            local result = workspace:Raycast(ray.Origin, ray.Direction * 1500, rayParams)
            local hitInstance = result and result.Instance
            if hitInstance then
                local targetModel = hitInstance:FindFirstAncestorOfClass("Model")
                if targetModel and targetModel ~= LocalPlayer.Character and isTargetAlive(targetModel) then
                    local p = Players:GetPlayerFromCharacter(targetModel)
                    local isAlly = p and isTeammate(p)
                    if not (AimbotConfig.TeamCheck and isAlly) and isUsingKatanaSpecial(targetModel) then
                        shouldBlock = true
                    end
                end
            end
        end
    end

    katanaBlockActive = shouldBlock
    setKatanaInputBlocked(shouldBlock)
    if shouldBlock and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
        pcall(function()
            if mouse1release then
                mouse1release()
            elseif VirtualInputManager then
                local mPos = UserInputService:GetMouseLocation()
                VirtualInputManager:SendMouseButtonEvent(mPos.X, mPos.Y, 0, false, game, 0)
            end
        end)
    end
end))

local function isTargetInCurrentMap(char, playerObj, headPos)
    if not KillAllConfig.MapOnly then
        return true
    end

    if playerObj then
        for _, flagName in ipairs({ "InLobby", "Lobby", "IsLobby", "Spectating", "IsSpectating", "InMenu", "AFK", "Dead", "Eliminated" }) do
            if playerObj:GetAttribute(flagName) == true or char:GetAttribute(flagName) == true then
                return false
            end
        end

        for _, matchAttr in ipairs({ "DuelId", "DuelID", "MatchId", "MatchID", "ArenaId", "ArenaID", "Arena", "Map", "MapName", "CurrentMap", "RoundId", "InDuel", "InMatch" }) do
            local myVal = LocalPlayer:GetAttribute(matchAttr)
            if myVal ~= nil and tostring(myVal) ~= "" and tostring(myVal) ~= "None" and myVal ~= false then
                local pVal = playerObj:GetAttribute(matchAttr)
                if pVal == nil or pVal == false or pVal ~= myVal then
                    return false
                end
            end
        end

        local myTeam = LocalPlayer.Team
        local myTeamName = myTeam and myTeam.Name:lower() or ""
        local pTeam = playerObj.Team
        local pTeamName = pTeam and pTeam.Name:lower() or ""
        if pTeamName ~= "" and (pTeamName:find("lobby") or pTeamName:find("spectat") or pTeamName:find("wait") or pTeamName:find("menu") or pTeamName:find("afk")) then
            if not myTeamName:find("lobby") and not myTeamName:find("spectat") then
                return false
            end
        end
        if myTeam ~= nil and LocalPlayer.Neutral == false and not myTeamName:find("lobby") and not myTeamName:find("spectat") then
            if playerObj.Neutral == true or pTeam == nil then
                return false
            end
        end
    end

    if killAllMapOrigin and headPos then
        local maxDist = KillAllConfig.MapRange or 450
        local maxVert = math.max(180, maxDist * 0.45)
        if (headPos - killAllMapOrigin).Magnitude > maxDist then
            return false
        end
        if math.abs(headPos.Y - killAllMapOrigin.Y) > maxVert then
            return false
        end
    end

    return true
end

local function isKillAllTargetValid(char, playerObj)
    if not char or not char.Parent or char == LocalPlayer.Character then return false end
    if not isTargetAlive(char) then return false end
    if playerObj and isTeammate(playerObj) then return false end
    if playerObj and FriendListConfig.IgnoreAim and isPlayerFriend(playerObj) then return false end
    if GunConfig.KatanaBlocker and isUsingKatanaSpecial(char) then return false end
    if char:FindFirstChildOfClass("ForceField") or char:GetAttribute("Invincible") == true or char:GetAttribute("SpawnProtection") == true then
        return false
    end
    local head = char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
    if not head then return false end
    if not isTargetInCurrentMap(char, playerObj, head.Position) then
        return false
    end
    return true
end

local function getKillAllTarget()
    local myChar = LocalPlayer.Character
    local myHRP = myChar and myChar:FindFirstChild("HumanoidRootPart")
    local myPos = killAllMapOrigin or (myHRP and myHRP.Position) or Vector3.new(0, 0, 0)
    local best = nil
    local bestDist = math.huge

    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and isKillAllTargetValid(p.Character, p) then
            local head = p.Character:FindFirstChild("Head") or p.Character:FindFirstChild("HumanoidRootPart")
            if head then
                local d = (head.Position - myPos).Magnitude
                if d < bestDist then
                    bestDist = d
                    best = { Character = p.Character, Player = p }
                end
            end
        end
    end

    if not best and AimbotConfig.LockBots then
        for _, obj in ipairs(workspace:GetChildren()) do
            if obj:IsA("Model") and obj ~= myChar and not Players:GetPlayerFromCharacter(obj) then
                if isKillAllTargetValid(obj, nil) then
                    local head = obj:FindFirstChild("Head") or obj:FindFirstChild("HumanoidRootPart")
                    if head then
                        local d = (head.Position - myPos).Magnitude
                        if d < bestDist then
                            bestDist = d
                            best = { Character = obj, Player = nil }
                        end
                    end
                end
            end
        end
    end

    return best
end

trackConnection(LocalPlayer.CharacterAdded:Connect(function()
    killAllMapOrigin = nil
    lastKillAllTpPos = nil
    currentKillAllTarget = nil
end))

pcall(function()
    RunService:BindToRenderStep("NovakKillAll", Enum.RenderPriority.Camera.Value + 2, function()
        if isScriptUnloaded or not KillAllConfig.Enabled then
            currentKillAllTarget = nil
            killAllMapOrigin = nil
            lastKillAllTpPos = nil
            return
        end

        local myChar = LocalPlayer.Character
        if not myChar or not isTargetAlive(myChar) then
            killAllMapOrigin = nil
            lastKillAllTpPos = nil
            return
        end
        local myHRP = myChar:FindFirstChild("HumanoidRootPart")
        local cam = workspace.CurrentCamera
        if not myHRP or not cam then return end

        if not killAllMapOrigin then
            killAllMapOrigin = myHRP.Position
        elseif lastKillAllTpPos and (myHRP.Position - lastKillAllTpPos).Magnitude > 140 then
            killAllMapOrigin = myHRP.Position
            lastKillAllTpPos = nil
            currentKillAllTarget = nil
        elseif not currentKillAllTarget and (myHRP.Position - killAllMapOrigin).Magnitude > ((KillAllConfig.MapRange or 450) * 1.15) then
            killAllMapOrigin = myHRP.Position
        end

        if not currentKillAllTarget or not isKillAllTargetValid(currentKillAllTarget.Character, currentKillAllTarget.Player) then
            currentKillAllTarget = getKillAllTarget()
        end
        if not currentKillAllTarget or not currentKillAllTarget.Character then
            lastKillAllTpPos = nil
            return
        end

        local targetHead = currentKillAllTarget.Character:FindFirstChild("Head") or currentKillAllTarget.Character:FindFirstChild("HumanoidRootPart")
        if not targetHead then
            currentKillAllTarget = nil
            return
        end

        local hoverPos = targetHead.Position + Vector3.new(0, KillAllConfig.Height, 0)
        local flatLook = Vector3.new(targetHead.Position.X, hoverPos.Y, targetHead.Position.Z)
        if (flatLook - hoverPos).Magnitude > 0.01 then
            myHRP.CFrame = CFrame.lookAt(hoverPos, flatLook)
        else
            myHRP.CFrame = CFrame.new(hoverPos)
        end
        lastKillAllTpPos = hoverPos
        pcall(function()
            myHRP.AssemblyLinearVelocity = Vector3.zero
            myHRP.Velocity = Vector3.zero
        end)

        cam.CFrame = CFrame.lookAt(cam.CFrame.Position, targetHead.Position)

        local now = tick()
        if (now - lastKillAllShot) >= 0.06 and not isKillAllShooting then
            lastKillAllShot = now
            isKillAllShooting = true
            local vpCenter = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
            task.spawn(function()
                performVirtualShot(vpCenter)
                isKillAllShooting = false
            end)
        end
    end)
end)

do
local AimPage = CategoryPages["Aim"]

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
    Position = UDim2.new(0, 358, 0, 0),
    AutomaticSize = Enum.AutomaticSize.Y,
    BackgroundTransparency = 1,
    ZIndex = 14,
    Parent = AimPage,
})
create("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder, Parent = aimRight })

local aimCoreCard, aimContent = createSection(aimLeft, "Aimbot Core", UDim2.new(1, 0, 0, 0))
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
    if kbAimValLbl then
        kbAimValLbl.Text = "hold  " .. tostring(name)
    end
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

local aimFilterCard, filterContent = createSection(aimLeft, "Aimbot Filters", UDim2.new(1, 0, 0, 0))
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

local gunUtilCard, gunUtilContent = createSection(aimRight, "Triggerbot & Katana", UDim2.new(1, 0, 0, 0))
create("UIListLayout", { Padding = UDim.new(0, 6), Parent = gunUtilContent })
createToggle(gunUtilContent, "Vrai Triggerbot (Auto Shoot)", false, function(v)
    GunConfig.Triggerbot = v
    updateTriggerbot(v)
    if v then
        showNotification("Triggerbot Automatique Active !", Theme.Accent)
    end
end)
createToggle(gunUtilContent, "Katana Blocker (Anti-Parry)", false, function(v)
    GunConfig.KatanaBlocker = v
    katanaBlockerEnabled = v
    if v then
        ensureKatanaNamecallHook()
    else
        katanaBlockActive = false
        setKatanaInputBlocked(false)
    end
    showNotification("Katana Blocker " .. (v and "ACTIVE !" or "DESACTIVE !"), v and Theme.Green or Theme.Red)
end)

local advAimCard, advAimContent = createSection(aimRight, "Targeting Settings", UDim2.new(1, 0, 0, 0))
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

local killAllCard, killAllContent = createSection(aimRight, "Kill All (Weapons)", UDim2.new(1, 0, 0, 0))
create("UIListLayout", { Padding = UDim.new(0, 6), Parent = killAllContent })
createToggle(killAllContent, "Kill All (TP + Auto Head)", false, function(v)
    KillAllConfig.Enabled = v
    if v then
        local myHRP = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        killAllMapOrigin = myHRP and myHRP.Position or nil
        lastKillAllTpPos = nil
    else
        currentKillAllTarget = nil
        killAllMapOrigin = nil
        lastKillAllTpPos = nil
    end
    showNotification("Kill All " .. (v and "ACTIVE !" or "DESACTIVE !"), v and Theme.Green or Theme.Red)
end)
createToggle(killAllContent, "Map Seulement (Anti-Lobby)", true, function(v)
    KillAllConfig.MapOnly = v
    currentKillAllTarget = nil
end)
createSlider(killAllContent, "Distance Map (Studs)", KillAllConfig.MapRange, 150, 1500, "studs", function(v)
    KillAllConfig.MapRange = v
    currentKillAllTarget = nil
end)
createKeybind(killAllContent, "Kill All Keybind", KillAllConfig.KeyName, function(key, name, isMouse)
    KillAllConfig.Key = key
    KillAllConfig.KeyName = name
    KillAllConfig.IsMouse = isMouse
    if kbKillAllValLbl then
        kbKillAllValLbl.Text = "toggle  " .. tostring(name)
    end
end)
createSlider(killAllContent, "Hauteur TP (Studs)", KillAllConfig.Height, 4, 20, "studs", function(v)
    KillAllConfig.Height = v
end)

local _, aimFriendsContent = createSection(aimLeft, "Friends List (No Lock)", UDim2.new(1, 0, 0, 0))
create("UIListLayout", { Padding = UDim.new(0, 6), Parent = aimFriendsContent })
createToggle(aimFriendsContent, "Ignore Friends (Aim / Kill All)", true, function(v)
    FriendListConfig.IgnoreAim = v
end)
createToggle(aimFriendsContent, "Auto Team = Friends", true, function(v)
    FriendListConfig.AutoTeamFriends = v
    refreshAllFriendsLists()
end)
createFriendsListWidget(aimFriendsContent)
end

local ESPConfig = {
    Enabled = false,
    TeamCheck = false,
    WallCheck = false,
    NPC = false,
    Box = false,
    Skeleton = false,
    Health = false,
    PV = false,
    Head = false,
    Name = false,
    Dist = false,
    Inventory = false,
    AFK = false,
    Tracer = false,
    TracerOrigin = "Bottom",
    Glow = false,
    MaxDistance = 1000,
    Color = Color3.fromRGB(255, 255, 255),
    VisibleColor = Color3.fromRGB(50, 220, 120),
    NotVisibleColor = Color3.fromRGB(240, 70, 70),
    KatanaESP = false,
    KatanaColor = Color3.fromRGB(255, 165, 0),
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
    if data.invLabel then pcall(function() data.invLabel:Destroy() end) end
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

    local char = isPlayer and resolvePlayerCharacter(targetInstance) or targetInstance
    if isPlayer then
        if not char then char = targetInstance.Character end
    elseif not char then
        return
    end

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

    local invLabel = create("TextLabel", {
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
        invLabel = invLabel,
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
            invLabel.Visible = false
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

        local currentTarget = isPlayer and resolvePlayerCharacter(targetInstance) or targetInstance
        if not currentTarget or not currentTarget.Parent or not isTargetAlive(currentTarget) then
            box.Visible = false
            nameLabel.Visible = false
            distLabel.Visible = false
            invLabel.Visible = false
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
            invLabel.Visible = false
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
            invLabel.Visible = false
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
            invLabel.Visible = false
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
        if ESPConfig.WallCheck then
            local checkPart = currentTarget:FindFirstChild("Head") or hrp
            local visible = isPartVisible(checkPart, myPos) or (checkPart ~= hrp and isPartVisible(hrp, myPos))
            targetColor = visible and ESPConfig.VisibleColor or ESPConfig.NotVisibleColor
        end
        local isKatanaSpecial = (ESPConfig.KatanaESP or GunConfig.KatanaBlocker) and isUsingKatanaSpecial(currentTarget)
        if isKatanaSpecial then
            targetColor = ESPConfig.KatanaColor
        end
        if isPlayer and FriendListConfig.VisualBlue and isPlayerFriend(targetInstance) then
            targetColor = FriendListConfig.Color
        end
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

        if isKatanaSpecial then
            local invY = ESPConfig.Dist and (screenPos.Y + height / 2 + 16) or (screenPos.Y + height / 2 + 2)
            invLabel.Visible = true
            invLabel.Position = UDim2.new(0, screenPos.X - 100, 0, invY)
            invLabel.Size = UDim2.new(0, 200, 0, 14)
            invLabel.Text = "[KATANA PARRY]"
            invLabel.TextColor3 = ESPConfig.KatanaColor
        elseif ESPConfig.Inventory then
            local eqWeaponName, _, _, backpackText = getRivalsWeaponInfo(currentTarget)
            local itemText = eqWeaponName and ("[" .. eqWeaponName .. "]") or (backpackText and ("[" .. backpackText .. "]") or "[Mains vides]")
            local invY = ESPConfig.Dist and (screenPos.Y + height / 2 + 16) or (screenPos.Y + height / 2 + 2)
            invLabel.Visible = true
            invLabel.Position = UDim2.new(0, screenPos.X - 100, 0, invY)
            invLabel.Size = UDim2.new(0, 200, 0, 14)
            invLabel.Text = itemText
            invLabel.TextColor3 = targetColor
        else
            invLabel.Visible = false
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
        for obj in pairs(cachedBotModels) do
            if obj and obj.Parent and obj ~= LocalPlayer.Character and not Players:GetPlayerFromCharacter(obj) then
                CreateESPForTarget(obj, "[BOT] " .. obj.Name, false)
            end
        end
    end
end

local function hookPlayerTeamSignals(p)
    if not p then return end
    trackConnection(p:GetPropertyChangedSignal("Team"):Connect(refreshAllFriendsLists))
    trackConnection(p:GetPropertyChangedSignal("TeamColor"):Connect(refreshAllFriendsLists))
    trackConnection(p.AttributeChanged:Connect(function()
        refreshAllFriendsLists()
    end))
end

hookPlayerTeamSignals(LocalPlayer)
for _, p in ipairs(Players:GetPlayers()) do
    if p ~= LocalPlayer then
        hookPlayerTeamSignals(p)
    end
end

trackConnection(Players.PlayerAdded:Connect(function(p)
    hookPlayerTeamSignals(p)
    refreshAllFriendsLists()
    if ESPConfig.Enabled and p ~= LocalPlayer then
        p.CharacterAdded:Connect(function()
            task.wait(0.5)
            CreateESPForTarget(p, nil, true)
        end)
    end
end))

trackConnection(Players.PlayerRemoving:Connect(function(p)
    CleanPlayerESP(p)
    refreshAllFriendsLists()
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
    Position = UDim2.new(0, 358, 0, 0),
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
createToggle(espContent, "Wall Check (Visible/Mur)", false, function(v)
    ESPConfig.WallCheck = v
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
createToggle(espContent, "Inventory ESP (Arme en main)", false, function(v)
    ESPConfig.Inventory = v
end)
createToggle(espContent, "Katana Parry ESP (Couleur)", false, function(v)
    ESPConfig.KatanaESP = v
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

local _, espColorContent = createSection(visLeft, "ESP Colors", UDim2.new(1, 0, 0, 0))
create("UIListLayout", { Padding = UDim.new(0, 6), Parent = espColorContent })
createColorPicker(espColorContent, "ESP Color Palette", Theme.Accent, function(c)
    ESPConfig.Color = c
end)
createColorPicker(espColorContent, "ESP Visible Color (Wall Check)", ESPConfig.VisibleColor, function(c)
    ESPConfig.VisibleColor = c
end)
createColorPicker(espColorContent, "Katana Special Color", ESPConfig.KatanaColor, function(c)
    ESPConfig.KatanaColor = c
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
local fullbrightEnabled = false
local function applyFullbrightLighting()
    if not fullbrightEnabled then return end
    Lighting.Brightness = 2
    Lighting.Ambient = Color3.fromRGB(255, 255, 255)
    Lighting.OutdoorAmbient = Color3.fromRGB(255, 255, 255)
    Lighting.FogEnd = 9e9
    Lighting.GlobalShadows = false
end

trackConnection(Lighting.Changed:Connect(function(prop)
    if fullbrightEnabled and not isScriptUnloaded then
        if prop == "Brightness" or prop == "Ambient" or prop == "OutdoorAmbient" or prop == "GlobalShadows" or prop == "FogEnd" then
            applyFullbrightLighting()
        end
    end
end))

createToggle(worldContent, "Fullbright", false, function(v)
    fullbrightEnabled = v
    if v then
        applyFullbrightLighting()
    else
        Lighting.Brightness = 1
        Lighting.Ambient = Color3.fromRGB(70, 70, 70)
        Lighting.OutdoorAmbient = Color3.fromRGB(70, 70, 70)
        if not toggleStates["Ultimate FPS Boost"] and not toggleStates["Remove Shadows"] then
            Lighting.GlobalShadows = true
        end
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

local _, visFriendsContent = createSection(visRight, "Friends List (ESP Bleu)", UDim2.new(1, 0, 0, 0))
create("UIListLayout", { Padding = UDim.new(0, 6), Parent = visFriendsContent })
createToggle(visFriendsContent, "Friends ESP Bleu", true, function(v)
    FriendListConfig.VisualBlue = v
end)
createFriendsListWidget(visFriendsContent)
end

local miscRightRef = nil
do
local MiscPage = CategoryPages["Misc"]

local miscLeft = create("Frame", {
    Size = UDim2.new(0, colWidth, 0, 0),
    Position = UDim2.new(0, 0, 0, 0),
    AutomaticSize = Enum.AutomaticSize.Y,
    BackgroundTransparency = 1,
    ZIndex = 14,
    Parent = MiscPage,
})
create("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder, Parent = miscLeft })

local miscRight = create("Frame", {
    Size = UDim2.new(0, colWidth, 0, 0),
    Position = UDim2.new(0, 358, 0, 0),
    AutomaticSize = Enum.AutomaticSize.Y,
    BackgroundTransparency = 1,
    ZIndex = 14,
    Parent = MiscPage,
})
miscRightRef = miscRight
create("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder, Parent = miscRight })

local _, skyContent = createSection(miscLeft, "Custom Skybox (Pearl)", UDim2.new(1, 0, 0, 0))
create("UIListLayout", { Padding = UDim.new(0, 6), Parent = skyContent })

local PEARL_SKY_B64 = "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"
local PEARL_LOGO_SKY_B64 = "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"

local function decodePearlBase64(data)
    local fn = (crypt and crypt.base64decode) or (syn and syn.crypt and syn.crypt.base64 and syn.crypt.base64.decode) or (base64 and base64.decode) or base64decode
    if fn then
        local ok, res = pcall(fn, data)
        if ok and type(res) == "string" and #res > 100 then
            return res
        end
    end
    local b64chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
    local lookup = {}
    for i = 1, #b64chars do
        lookup[b64chars:byte(i)] = i - 1
    end
    local out = {}
    local len = #data
    local i = 1
    while i <= len do
        local c1 = lookup[data:byte(i)] or 0
        local c2 = lookup[data:byte(i + 1)] or 0
        local b3 = data:byte(i + 2)
        local b4 = data:byte(i + 3)
        local c3 = lookup[b3] or 0
        local c4 = lookup[b4] or 0
        local n = bit32.bor(bit32.lshift(c1, 18), bit32.lshift(c2, 12), bit32.lshift(c3, 6), c4)
        out[#out + 1] = string.char(bit32.band(bit32.rshift(n, 16), 255))
        if b3 and b3 ~= 61 then
            out[#out + 1] = string.char(bit32.band(bit32.rshift(n, 8), 255))
        end
        if b4 and b4 ~= 61 then
            out[#out + 1] = string.char(bit32.band(n, 255))
        end
        i = i + 4
    end
    return table.concat(out)
end

local function loadCachedAssetFromB64(fname, b64Data, fallbackUri)
    local assetFn = getcustomasset or getsynasset
    if writefile and assetFn then
        local exists = isfile and isfile(fname)
        if not exists then
            local okDec, decoded = pcall(decodePearlBase64, b64Data)
            if okDec and type(decoded) == "string" and #decoded > 100 then
                pcall(writefile, fname, decoded)
            end
        end
        if not isfile or isfile(fname) then
            local okUri, uri = pcall(assetFn, fname)
            if okUri and uri then
                return uri
            end
        end
    end
    return fallbackUri
end

local cachedPearlCustomSkyUri = nil
local function getPearlCustomSkyUri()
    if cachedPearlCustomSkyUri then return cachedPearlCustomSkyUri end
    local uri = loadCachedAssetFromB64("pearl_custom_sky_v2.png", PEARL_SKY_B64, "rbxassetid://159454299")
    cachedPearlCustomSkyUri = uri
    return uri
end

local cachedPearlSingleLogoSkyUri = nil
local function getPearlSingleLogoSkyUri()
    if cachedPearlSingleLogoSkyUri then return cachedPearlSingleLogoSkyUri end
    local uri = loadCachedAssetFromB64("pearl_sky_logo_alpha_v1.png", PEARL_LOGO_SKY_B64, "https://i.ibb.co/9HT9Yt3X/logo.png")
    cachedPearlSingleLogoSkyUri = uri
    return uri
end

local pearlSkyDomeConn = nil
local pearlSkyDomePart = nil

local function cleanupPearlSkyDome()
    if pearlSkyDomeConn then
        pcall(function() pearlSkyDomeConn:Disconnect() end)
        pearlSkyDomeConn = nil
    end
    if pearlSkyDomePart then
        pcall(function() pearlSkyDomePart:Destroy() end)
        pearlSkyDomePart = nil
    end
    local oldWsDome = workspace:FindFirstChild("PearlCustomSkyDome")
    if oldWsDome then pcall(function() oldWsDome:Destroy() end) end
    local cam = workspace.CurrentCamera
    if cam then
        local oldDome = cam:FindFirstChild("PearlCustomSkyDome")
        if oldDome then pcall(function() oldDome:Destroy() end) end
    end
end

local function spawnPearlSkyDome()
    cleanupPearlSkyDome()
    local logoUri = getPearlSingleLogoSkyUri()
    local cam = workspace.CurrentCamera
    if not cam then return end

    local domePart = Instance.new("Part")
    domePart.Name = "PearlCustomSkyDome"
    domePart.Size = Vector3.new(1, 1, 1)
    domePart.Anchored = true
    domePart.CanCollide = false
    domePart.CanQuery = false
    domePart.CanTouch = false
    domePart.CastShadow = false
    domePart.Transparency = 1
    domePart.CFrame = CFrame.new(cam.CFrame.Position)
    domePart.Parent = workspace
    pearlSkyDomePart = domePart

    local count = 42
    local radius = 900
    local goldenAngle = math.pi * (3 - math.sqrt(5))
    for i = 1, count do
        local t = (i - 0.5) / count
        local y = -0.15 + t * 1.13
        local r = math.sqrt(math.max(0, 1 - y * y))
        local theta = goldenAngle * i
        local offset = Vector3.new(math.cos(theta) * r * radius, y * radius, math.sin(theta) * r * radius)

        local att = Instance.new("Attachment")
        att.Position = offset
        att.Parent = domePart

        local sz = 72 + ((i * 23) % 52)
        local bb = Instance.new("BillboardGui")
        bb.Adornee = att
        bb.AlwaysOnTop = false
        bb.LightInfluence = 0
        bb.Active = false
        bb.MaxDistance = 5000
        bb.Size = UDim2.new(sz, 0, sz, 0)
        bb.Parent = att

        local img = Instance.new("ImageLabel")
        img.Size = UDim2.new(1, 0, 1, 0)
        img.BackgroundTransparency = 1
        img.Image = logoUri
        img.ImageTransparency = 0.08
        img.ScaleType = Enum.ScaleType.Fit
        img.Rotation = ((i * 41) % 60) - 30
        img.Parent = bb
    end

    pearlSkyDomeConn = trackConnection(RunService.RenderStepped:Connect(function()
        local c = workspace.CurrentCamera
        if c and domePart and domePart.Parent then
            domePart.CFrame = CFrame.new(c.CFrame.Position)
        end
    end))
end

local skyPresets = {
    ["Pearl Noir (Logo)"] = {
        CustomPearl = true,
        ClockTime = 0, Stars = 2000,
        Ambient = Color3.fromRGB(38, 38, 48),
        OutdoorAmbient = Color3.fromRGB(48, 48, 60),
        ColorShift_Top = Color3.fromRGB(25, 25, 35),
        FogColor = Color3.fromRGB(14, 14, 20),
        Brightness = 1,
    },
    ["Crepuscule Violet Sombre"] = {
        Bk = "rbxassetid://159454299", Dn = "rbxassetid://159454296", Ft = "rbxassetid://159454293",
        Lf = "rbxassetid://159454299", Rt = "rbxassetid://159454300", Up = "rbxassetid://159454288",
        ClockTime = 20, Stars = 4000,
        Ambient = Color3.fromRGB(70, 50, 95),
        OutdoorAmbient = Color3.fromRGB(95, 65, 130),
        ColorShift_Top = Color3.fromRGB(135, 85, 195),
        FogColor = Color3.fromRGB(45, 25, 65),
        Brightness = 1.2,
    },
    ["Vaporwave 80s"] = {
        Bk = "rbxassetid://1417494402", Dn = "rbxassetid://1417494146", Ft = "rbxassetid://1417494253",
        Lf = "rbxassetid://1417494402", Rt = "rbxassetid://1417494499", Up = "rbxassetid://1417494643",
        ClockTime = 18, Stars = 0,
        Ambient = Color3.fromRGB(115, 60, 125),
        OutdoorAmbient = Color3.fromRGB(145, 85, 160),
        ColorShift_Top = Color3.fromRGB(220, 105, 185),
        FogColor = Color3.fromRGB(115, 45, 125),
        Brightness = 1.4,
    },
    ["Galaxie Pourpre"] = {
        Bk = "rbxassetid://271042516", Dn = "rbxassetid://271077243", Ft = "rbxassetid://271042556",
        Lf = "rbxassetid://271042310", Rt = "rbxassetid://271042467", Up = "rbxassetid://271077958",
        ClockTime = 22, Stars = 4500,
        Ambient = Color3.fromRGB(60, 40, 88),
        OutdoorAmbient = Color3.fromRGB(85, 55, 120),
        ColorShift_Top = Color3.fromRGB(125, 75, 180),
        FogColor = Color3.fromRGB(35, 20, 55),
        Brightness = 1.1,
    },
    ["Nebuleuse Violette HD"] = {
        Bk = "rbxassetid://570557514", Dn = "rbxassetid://570557775", Ft = "rbxassetid://570557559",
        Lf = "rbxassetid://570557620", Rt = "rbxassetid://570557672", Up = "rbxassetid://570557727",
        ClockTime = 21, Stars = 3500,
        Ambient = Color3.fromRGB(68, 45, 100),
        OutdoorAmbient = Color3.fromRGB(92, 60, 135),
        ColorShift_Top = Color3.fromRGB(145, 85, 210),
        FogColor = Color3.fromRGB(40, 22, 65),
        Brightness = 1.2,
    }
}

local skyList = {
    "Default",
    "Pearl Noir (Logo)",
    "Crepuscule Violet Sombre",
    "Vaporwave 80s",
    "Galaxie Pourpre",
    "Nebuleuse Violette HD"
}

local originalSkyObj = nil
local originalLightingState = nil
local originalAtmosphereState = nil

local function applyCustomSkybox(skyName)
    local currentSky = Lighting:FindFirstChildOfClass("Sky")
    local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")

    if not originalSkyObj and currentSky then
        pcall(function() originalSkyObj = currentSky:Clone() end)
    end
    if not originalLightingState then
        originalLightingState = {
            ClockTime = Lighting.ClockTime,
            FogEnd = Lighting.FogEnd,
            FogColor = Lighting.FogColor,
            Ambient = Lighting.Ambient,
            OutdoorAmbient = Lighting.OutdoorAmbient,
            ColorShift_Top = Lighting.ColorShift_Top,
            ColorShift_Bottom = Lighting.ColorShift_Bottom,
            Brightness = Lighting.Brightness,
        }
    end
    if not originalAtmosphereState and atmosphere then
        originalAtmosphereState = {
            Density = atmosphere.Density,
            Haze = atmosphere.Haze,
            Glare = atmosphere.Glare,
            Color = atmosphere.Color,
            Decay = atmosphere.Decay,
        }
    end

    cleanupPearlSkyDome()

    for _, child in ipairs(Lighting:GetChildren()) do
        if child:IsA("Sky") then
            pcall(function() child:Destroy() end)
        end
    end

    if skyName == "Default" then
        if originalSkyObj then
            pcall(function() originalSkyObj:Clone().Parent = Lighting end)
        end
        if originalLightingState then
            pcall(function()
                Lighting.ClockTime = originalLightingState.ClockTime
                Lighting.FogEnd = originalLightingState.FogEnd
                Lighting.FogColor = originalLightingState.FogColor
                Lighting.Ambient = originalLightingState.Ambient
                Lighting.OutdoorAmbient = originalLightingState.OutdoorAmbient
                Lighting.ColorShift_Top = originalLightingState.ColorShift_Top
                Lighting.ColorShift_Bottom = originalLightingState.ColorShift_Bottom
                Lighting.Brightness = originalLightingState.Brightness
            end)
        end
        if atmosphere and originalAtmosphereState then
            pcall(function()
                atmosphere.Density = originalAtmosphereState.Density
                atmosphere.Haze = originalAtmosphereState.Haze
                atmosphere.Glare = originalAtmosphereState.Glare
                atmosphere.Color = originalAtmosphereState.Color
                atmosphere.Decay = originalAtmosphereState.Decay
            end)
        end
        showNotification("Skybox par defaut restauree", Theme.Green)
        return
    end

    local preset = skyPresets[skyName]
    if not preset then return end

    if atmosphere then
        pcall(function()
            atmosphere.Density = 0
            atmosphere.Haze = 0
            atmosphere.Glare = 0
            if preset.FogColor then
                atmosphere.Color = preset.FogColor
                atmosphere.Decay = preset.FogColor
            end
        end)
    end
    Lighting.FogEnd = 100000
    if preset.FogColor then Lighting.FogColor = preset.FogColor end
    if preset.Ambient then Lighting.Ambient = preset.Ambient end
    if preset.OutdoorAmbient then Lighting.OutdoorAmbient = preset.OutdoorAmbient end
    if preset.ColorShift_Top then Lighting.ColorShift_Top = preset.ColorShift_Top end
    if preset.Brightness then Lighting.Brightness = preset.Brightness end

    local newSky = Instance.new("Sky")
    newSky.Name = "PearlCustomSky"
    if preset.CustomPearl then
        local customUri = getPearlCustomSkyUri()
        newSky.SkyboxBk = customUri
        newSky.SkyboxDn = customUri
        newSky.SkyboxFt = customUri
        newSky.SkyboxLf = customUri
        newSky.SkyboxRt = customUri
        newSky.SkyboxUp = customUri
        pcall(spawnPearlSkyDome)
    else
        newSky.SkyboxBk = preset.Bk
        newSky.SkyboxDn = preset.Dn
        newSky.SkyboxFt = preset.Ft
        newSky.SkyboxLf = preset.Lf
        newSky.SkyboxRt = preset.Rt
        newSky.SkyboxUp = preset.Up
    end
    newSky.CelestialBodiesShown = false
    newSky.StarCount = preset.Stars or 3000
    newSky.Parent = Lighting

    if preset.ClockTime then
        Lighting.ClockTime = preset.ClockTime
    end

    showNotification("Skybox : " .. skyName, Theme.Green)
end

createDropdown(skyContent, "Custom Skybox", skyList, function(chosenSky)
    applyCustomSkybox(chosenSky)
end)

createSlider(skyContent, "ClockTime (Heure)", 14, 0, 24, "h", function(v)
    Lighting.ClockTime = v
end)

local _, hudContent = createSection(miscRight, "Interface & HUD", UDim2.new(1, 0, 0, 0))
create("UIListLayout", { Padding = UDim.new(0, 6), Parent = hudContent })

createToggle(hudContent, "Afficher Watermark", true, function(v)
    watermarkEnabled = v
    if WatermarkFrame then
        WatermarkFrame.Visible = v
    end
    showNotification("Watermark " .. (v and "ACTIVE" or "DESACTIVE"), v and Theme.Green or Theme.Red)
end)

local _, rivalsMiscContent = createSection(miscRight, "Rivals Utilities", UDim2.new(1, 0, 0, 0))
create("UIListLayout", { Padding = UDim.new(0, 6), Parent = rivalsMiscContent })

local antiFlashEnabled = false
local function suppressFlashInstance(inst)
    if not antiFlashEnabled or not inst then return end
    local lName = tostring(inst.Name):lower()
    if inst:IsA("ColorCorrectionEffect") then
        if lName:find("flash") or lName:find("blind") or lName:find("white") or lName:find("stun") or lName:find("bang") or inst.Brightness >= 0.45 then
            pcall(function()
                inst.Enabled = false
                inst.Brightness = 0
            end)
        end
    elseif inst:IsA("BlurEffect") then
        if lName:find("flash") or lName:find("blind") or lName:find("stun") or lName:find("concuss") or lName:find("bang") then
            pcall(function()
                inst.Enabled = false
                inst.Size = 0
            end)
        end
    elseif inst:IsA("Sound") then
        if lName:find("flashbang") or lName:find("tinnitus") or lName:find("earring") or lName:find("ringing") or lName:find("flash_ring") or lName:find("deafen") then
            pcall(function()
                inst.Volume = 0
                if inst.IsPlaying then inst:Stop() end
            end)
        end
    elseif inst:IsA("ScreenGui") then
        if not lName:find("novak") and (lName:find("flash") or lName:find("blind") or lName:find("whiteout") or lName:find("stun")) then
            pcall(function() inst.Enabled = false end)
        end
    elseif inst:IsA("Frame") or inst:IsA("ImageLabel") then
        local sg = inst:FindFirstAncestorOfClass("ScreenGui")
        if sg and tostring(sg.Name):lower():find("novak") then return end
        if lName:find("flash") or lName:find("blind") or lName:find("whiteout") or lName:find("stun") then
            pcall(function()
                inst.Visible = false
                if inst:IsA("Frame") then inst.BackgroundTransparency = 1 end
                if inst:IsA("ImageLabel") then inst.ImageTransparency = 1 end
            end)
        elseif inst:IsA("Frame") and inst.Visible and inst.BackgroundTransparency < 0.8 then
            local cam = workspace.CurrentCamera
            if cam then
                local vp = cam.ViewportSize
                if inst.AbsoluteSize.X >= vp.X * 0.85 and inst.AbsoluteSize.Y >= vp.Y * 0.85 then
                    local col = inst.BackgroundColor3
                    if col.R >= 0.92 and col.G >= 0.92 and col.B >= 0.92 then
                        pcall(function()
                            inst.BackgroundTransparency = 1
                            inst.Visible = false
                        end)
                    end
                end
            end
        end
    end
end

local function clearAllFlashEffects()
    if not antiFlashEnabled or isScriptUnloaded then return end
    for _, inst in ipairs(Lighting:GetDescendants()) do
        suppressFlashInstance(inst)
    end
    local cam = workspace.CurrentCamera
    if cam then
        for _, inst in ipairs(cam:GetDescendants()) do
            suppressFlashInstance(inst)
        end
    end
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    if pg then
        for _, inst in ipairs(pg:GetDescendants()) do
            suppressFlashInstance(inst)
        end
    end
    for _, inst in ipairs(SoundService:GetDescendants()) do
        if inst:IsA("Sound") then
            suppressFlashInstance(inst)
        end
    end
end

trackConnection(Lighting.DescendantAdded:Connect(function(inst)
    if antiFlashEnabled then suppressFlashInstance(inst) end
    if inst:IsA("ColorCorrectionEffect") or inst:IsA("BlurEffect") then
        trackConnection(inst.Changed:Connect(function()
            if antiFlashEnabled then suppressFlashInstance(inst) end
        end))
    end
end))
for _, inst in ipairs(Lighting:GetChildren()) do
    if inst:IsA("ColorCorrectionEffect") or inst:IsA("BlurEffect") then
        trackConnection(inst.Changed:Connect(function()
            if antiFlashEnabled then suppressFlashInstance(inst) end
        end))
    end
end
local pgInit = LocalPlayer:FindFirstChild("PlayerGui")
if pgInit then
    trackConnection(pgInit.DescendantAdded:Connect(function(inst)
        if antiFlashEnabled then suppressFlashInstance(inst) end
    end))
end
trackConnection(SoundService.DescendantAdded:Connect(function(inst)
    if antiFlashEnabled and inst:IsA("Sound") then suppressFlashInstance(inst) end
end))

createToggle(rivalsMiscContent, "Anti-Flash (Rivals)", false, function(v)
    antiFlashEnabled = v
    if v then
        task.spawn(clearAllFlashEffects)
    end
    showNotification("Anti-Flash (Rivals) " .. (v and "ACTIVE !" or "DESACTIVE !"), v and Theme.Green or Theme.Red)
end)

local antiSmokeEnabled = false
local function suppressSmokeInstance(inst)
    if not antiSmokeEnabled or not inst then return end
    local lName = tostring(inst.Name):lower()
    local pName = inst.Parent and tostring(inst.Parent.Name):lower() or ""
    local isSmokeName = lName:find("smoke") or pName:find("smoke")

    if inst:IsA("Smoke") then
        pcall(function() inst.Enabled = false end)
    elseif inst:IsA("ParticleEmitter") then
        if isSmokeName or lName:find("cloud") or lName:find("fog") or lName:find("mist") or lName:find("gas") then
            pcall(function() inst.Enabled = false end)
        end
    elseif inst:IsA("BasePart") then
        if isSmokeName then
            local modelAncestor = inst:FindFirstAncestorOfClass("Model")
            local hasHum = modelAncestor and modelAncestor:FindFirstChildOfClass("Humanoid")
            if not hasHum then
                pcall(function()
                    inst.Transparency = 1
                    inst.CastShadow = false
                end)
            end
        end
    elseif inst:IsA("Decal") or inst:IsA("Texture") then
        if isSmokeName then
            pcall(function() inst.Transparency = 1 end)
        end
    elseif inst:IsA("BillboardGui") then
        if isSmokeName then
            pcall(function() inst.Enabled = false end)
        end
    elseif inst:IsA("BlurEffect") or inst:IsA("ColorCorrectionEffect") then
        if lName:find("smoke") then
            pcall(function() inst.Enabled = false end)
        end
    elseif inst:IsA("ScreenGui") then
        if not lName:find("novak") and lName:find("smoke") then
            pcall(function() inst.Enabled = false end)
        end
    elseif inst:IsA("Frame") or inst:IsA("ImageLabel") then
        local sg = inst:FindFirstAncestorOfClass("ScreenGui")
        if sg and tostring(sg.Name):lower():find("novak") then return end
        if lName:find("smoke") then
            pcall(function()
                inst.Visible = false
                if inst:IsA("Frame") then inst.BackgroundTransparency = 1 end
                if inst:IsA("ImageLabel") then inst.ImageTransparency = 1 end
            end)
        end
    end
end

local function clearAllSmokeEffects()
    if not antiSmokeEnabled or isScriptUnloaded then return end
    for _, inst in ipairs(workspace:GetDescendants()) do
        if inst:IsA("Smoke") or inst:IsA("ParticleEmitter") or inst:IsA("BasePart") or inst:IsA("BillboardGui") or inst:IsA("Decal") or inst:IsA("Texture") then
            suppressSmokeInstance(inst)
        end
    end
    for _, inst in ipairs(Lighting:GetDescendants()) do
        suppressSmokeInstance(inst)
    end
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    if pg then
        for _, inst in ipairs(pg:GetDescendants()) do
            suppressSmokeInstance(inst)
        end
    end
end

trackConnection(workspace.DescendantAdded:Connect(function(inst)
    if antiSmokeEnabled then
        suppressSmokeInstance(inst)
    end
end))
if pgInit then
    trackConnection(pgInit.DescendantAdded:Connect(function(inst)
        if antiSmokeEnabled then
            suppressSmokeInstance(inst)
        end
    end))
end
trackConnection(Lighting.DescendantAdded:Connect(function(inst)
    if antiSmokeEnabled then
        suppressSmokeInstance(inst)
    end
end))

createToggle(rivalsMiscContent, "Anti-Smoke (Rivals)", false, function(v)
    antiSmokeEnabled = v
    if v then
        task.spawn(clearAllSmokeEffects)
    end
    showNotification("Anti-Smoke (Rivals) " .. (v and "ACTIVE !" or "DESACTIVE !"), v and Theme.Green or Theme.Red)
end)

createActionButton(rivalsMiscContent, "Inspecter Katana (Copier 2s)", UDim2.new(1, 0, 0, 28), nil, function()
    showNotification("Active le contre Katana ! Capture dans 2s...", Theme.Accent)
    task.delay(2, function()
        local lines = {}
        local function dumpChar(tag, pObj, ch)
            if not ch then return end
            table.insert(lines, "=== " .. tag .. " (" .. ch.Name .. ") ===")
            local eqW, kObj, mVm = getRivalsWeaponInfo(ch)
            table.insert(lines, "WeaponInfo: " .. tostring(eqW) .. " | kObj=" .. tostring(kObj) .. " | vm=" .. tostring(mVm))
            if pObj then
                for k, v in pairs(pObj:GetAttributes()) do
                    table.insert(lines, "P.Attr " .. tostring(k) .. "=" .. tostring(v))
                end
            end
            for k, v in pairs(ch:GetAttributes()) do
                table.insert(lines, "C.Attr " .. tostring(k) .. "=" .. tostring(v))
            end
            for _, c in ipairs(ch:GetChildren()) do
                if c:IsA("Model") or c:IsA("Folder") or c:IsA("Tool") or c:IsA("Highlight") or c:IsA("StringValue") or c:IsA("BoolValue") then
                    table.insert(lines, "C.Child " .. c.ClassName .. ":" .. c.Name)
                end
            end
            local hum = ch:FindFirstChildOfClass("Humanoid")
            local anim = hum and hum:FindFirstChildOfClass("Animator")
            if anim then
                for _, tr in ipairs(anim:GetPlayingAnimationTracks()) do
                    table.insert(lines, "Anim: name=" .. tostring(tr.Name) .. " | animName=" .. tostring(tr.Animation and tr.Animation.Name) .. " | id=" .. tostring(tr.Animation and tr.Animation.AnimationId) .. " | prio=" .. tostring(tr.Priority) .. " | looped=" .. tostring(tr.Looped))
                end
            end
            if mVm then
                for k, v in pairs(mVm:GetAttributes()) do
                    table.insert(lines, "VM.Attr " .. tostring(k) .. "=" .. tostring(v))
                end
                for _, d in ipairs(mVm:GetDescendants()) do
                    if d:IsA("Sound") and d.IsPlaying then
                        table.insert(lines, "VM.SoundPlaying: " .. d.Name)
                    elseif (d:IsA("ParticleEmitter") or d:IsA("PointLight") or d:IsA("Beam") or d:IsA("Highlight")) and d.Enabled then
                        table.insert(lines, "VM.ActiveFX: " .. d.ClassName .. ":" .. d.Name)
                    end
                end
            end
        end
        dumpChar("LOCAL", LocalPlayer, LocalPlayer.Character)
        local cam = workspace.CurrentCamera
        if cam then
            table.insert(lines, "=== CAMERA VIEWMODELS ===")
            for _, child in ipairs(cam:GetChildren()) do
                table.insert(lines, "Cam.Child: " .. child.ClassName .. ":" .. child.Name)
                for k, v in pairs(child:GetAttributes()) do
                    table.insert(lines, "  Attr " .. tostring(k) .. "=" .. tostring(v))
                end
                for _, d in ipairs(child:GetDescendants()) do
                    if d:IsA("Animator") then
                        for _, tr in ipairs(d:GetPlayingAnimationTracks()) do
                            table.insert(lines, "  CamAnim: name=" .. tostring(tr.Name) .. " | animName=" .. tostring(tr.Animation and tr.Animation.Name) .. " | id=" .. tostring(tr.Animation and tr.Animation.AnimationId) .. " | prio=" .. tostring(tr.Priority) .. " | looped=" .. tostring(tr.Looped) .. " | pos=" .. string.format("%.2f", tr.TimePosition))
                        end
                    elseif d:IsA("Sound") and d.IsPlaying then
                        table.insert(lines, "  CamSound: " .. d.Name .. " | id=" .. tostring(d.SoundId))
                    elseif (d:IsA("ParticleEmitter") or d:IsA("PointLight") or d:IsA("Beam") or d:IsA("Trail") or d:IsA("Highlight")) and d.Enabled then
                        table.insert(lines, "  CamFX: " .. d.ClassName .. ":" .. d.Name)
                    elseif d:IsA("Folder") or d:IsA("Model") or d:IsA("BoolValue") or d:IsA("StringValue") then
                        for ak, av in pairs(d:GetAttributes()) do
                            table.insert(lines, "  DescAttr(" .. d.Name .. ") " .. tostring(ak) .. "=" .. tostring(av))
                        end
                    end
                end
            end
        end
        local vmF = workspace:FindFirstChild("ViewModels")
        if vmF then
            table.insert(lines, "=== ALL VIEWMODELS (" .. #vmF:GetChildren() .. ") ===")
            for _, vm in ipairs(vmF:GetChildren()) do
                table.insert(lines, "VM: " .. vm.ClassName .. ":" .. vm.Name)
                for _, d in ipairs(vm:GetDescendants()) do
                    if d:IsA("Animator") then
                        for _, tr in ipairs(d:GetPlayingAnimationTracks()) do
                            table.insert(lines, "  VMAnim: name=" .. tostring(tr.Name) .. " | id=" .. tostring(tr.Animation and tr.Animation.AnimationId) .. " | prio=" .. tostring(tr.Priority) .. " | looped=" .. tostring(tr.Looped))
                        end
                    elseif d:IsA("Sound") and d.IsPlaying then
                        table.insert(lines, "  VMSound: " .. d.Name .. " | id=" .. tostring(d.SoundId))
                    elseif (d:IsA("ParticleEmitter") or d:IsA("PointLight") or d:IsA("Beam") or d:IsA("Trail") or d:IsA("Highlight")) and d.Enabled then
                        table.insert(lines, "  VMFX: " .. d.ClassName .. ":" .. d.Name)
                    end
                end
            end
        end
        for _, op in ipairs(Players:GetPlayers()) do
            if op ~= LocalPlayer and op.Character then
                dumpChar("ENEMY:" .. op.Name, op, op.Character)
            end
        end
        local out = table.concat(lines, "\n")
        pcall(function()
            if setclipboard then setclipboard(out) end
        end)
        showNotification("Debug Katana copie ! (" .. #lines .. " lignes)", Theme.Green)
    end)
end)

_G.NovakCleanupPearlSky = function()
    pcall(cleanupPearlSkyDome)
    pcall(function()
        local cur = Lighting:FindFirstChild("PearlCustomSky")
        if cur then cur:Destroy() end
        if originalSkyObj then
            originalSkyObj:Clone().Parent = Lighting
        end
    end)
end
end

local cleanupMeEngine = nil

do
local MePage = CategoryPages["Me"]
local Debris = game:GetService("Debris")

local meStates = {
    SpeedEnabled = false,
    Speed = 16,
    SpeedMethod = "Anti-TP CFrame (Recommandé)",
    JumpEnabled = false,
    Jump = 50,
    WallClimb = false,
    InfiniteStamina = false,
    SuperJumpCharge = false,
    AutoBhop = false,
    Gravity = 196,
    Fly = false,
    FlySpeed = 300,
    DesyncFly = false,
    DesyncFlySpeed = 300,
    Noclip = false,
    NoAnim = false,
    Invis = false,
    InfJump = false,
    FOV = 70,
}

local function createMeMovementEngine()
    local conns = {}
    local flyNoclipConn = nil
    local flyRenderConn = nil
    local desyncFlyConn = nil
    local desyncFlyNoclipConn = nil
    local noclipConn = nil
    local noAnimConn = nil
    local infJumpConn = nil
    local staminaSubConns = {}
    local superJumpConn = nil
    local superJumpEndConn = nil
    local superJumpPressTime = nil
    local superJumpAnimTrack = nil
    local bhopConn = nil
    local fovSignalConn = nil
    local camChangedConn = nil
    local invisConn = nil
    local invisNoclipConn = nil
    local invisActive = false
    local desyncRealChar = nil
    local desyncCloneChar = nil
    local desyncSavedParts = {}
    local origWalkSpeed = nil
    local origJumpPower = nil
    local origJumpHeight = nil
    local origUseJumpPower = nil
    local origAnim = nil

    local function syncToggleExternal(lblName, val)
        if registeredToggles[lblName] and registeredToggles[lblName].Get() ~= val then
            registeredToggles[lblName].Set(val)
        end
    end

    local function getBaseWalkSpeed(hum)
        local spSpeed = nil
        pcall(function()
            local sp = game:GetService("StarterPlayer")
            if sp and sp.CharacterWalkSpeed and sp.CharacterWalkSpeed > 0 then
                spSpeed = sp.CharacterWalkSpeed
            end
        end)
        if hum and hum.WalkSpeed and hum.WalkSpeed > 0 and not meStates.SpeedEnabled then
            return hum.WalkSpeed
        end
        return spSpeed or 16
    end

    local function captureCharOriginals(char)
        if not char then return end
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then
            if not meStates.SpeedEnabled then
                origWalkSpeed = getBaseWalkSpeed(hum)
            end
            if not meStates.JumpEnabled then
                origJumpPower = hum.JumpPower
                origJumpHeight = hum.JumpHeight
                origUseJumpPower = hum.UseJumpPower
            end
        end
    end

    pcall(function()
        captureCharOriginals(LocalPlayer.Character)
    end)

    local function setDesyncFlyTransparency(char, active)
        if not char or not char.Parent then return end
        for _, p in ipairs(char:GetDescendants()) do
            if p:IsA("BasePart") then
                if p.Name ~= "HumanoidRootPart" then
                    if active then
                        if p:GetAttribute("_DesyncFlyOrigTrans") == nil then
                            p:SetAttribute("_DesyncFlyOrigTrans", p.Transparency)
                        end
                        p.Transparency = math.max(p:GetAttribute("_DesyncFlyOrigTrans") or 0, 0.6)
                    elseif p:GetAttribute("_DesyncFlyOrigTrans") ~= nil then
                        if not meStates.Invis then
                            p.Transparency = p:GetAttribute("_DesyncFlyOrigTrans") or 0
                        end
                        p:SetAttribute("_DesyncFlyOrigTrans", nil)
                    end
                else
                    p.Transparency = 1
                end
            elseif p:IsA("Decal") or p:IsA("Texture") then
                if active then
                    if p:GetAttribute("_DesyncFlyOrigTrans") == nil then
                        p:SetAttribute("_DesyncFlyOrigTrans", p.Transparency)
                    end
                    p.Transparency = math.max(p:GetAttribute("_DesyncFlyOrigTrans") or 0, 0.6)
                elseif p:GetAttribute("_DesyncFlyOrigTrans") ~= nil then
                    if not meStates.Invis then
                        p.Transparency = p:GetAttribute("_DesyncFlyOrigTrans") or 0
                    end
                    p:SetAttribute("_DesyncFlyOrigTrans", nil)
                end
            end
        end
    end

    local function stopFly()
        meStates.Fly = false
        if flyNoclipConn then flyNoclipConn:Disconnect(); flyNoclipConn = nil end
        if flyRenderConn then flyRenderConn:Disconnect(); flyRenderConn = nil end
        pcall(function()
            local char = LocalPlayer.Character
            if not char then return end
            local root = char:FindFirstChild("HumanoidRootPart")
            if root then
                for _, obj in ipairs(root:GetChildren()) do
                    if obj.Name == "NovakFlyGyro" or obj.Name == "NovakFlyVel" then
                        obj:Destroy()
                    end
                end
            end
            local humanoid = char:FindFirstChildOfClass("Humanoid")
            if humanoid then
                humanoid.PlatformStand = false
                humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
            end
            if not meStates.Noclip then
                for _, part in ipairs(char:GetDescendants()) do
                    if part:IsA("BasePart") then
                        part.CanCollide = (part.Name ~= "HumanoidRootPart")
                    end
                end
            end
        end)
    end

    local function stopDesyncFly()
        meStates.DesyncFly = false
        if desyncFlyConn then desyncFlyConn:Disconnect(); desyncFlyConn = nil end
        if desyncFlyNoclipConn then desyncFlyNoclipConn:Disconnect(); desyncFlyNoclipConn = nil end
        pcall(function()
            local char = LocalPlayer.Character
            if not char then return end
            setDesyncFlyTransparency(char, false)
            local hrp = char:FindFirstChild("HumanoidRootPart")
            local humanoid = char:FindFirstChildOfClass("Humanoid")
            if hrp then
                hrp.Anchored = false
                hrp.AssemblyLinearVelocity = Vector3.zero
                hrp.AssemblyAngularVelocity = Vector3.zero
            end
            if humanoid then
                humanoid.PlatformStand = false
                humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
            end
            if not meStates.Noclip then
                for _, part in ipairs(char:GetDescendants()) do
                    if part:IsA("BasePart") then
                        part.CanCollide = (part.Name ~= "HumanoidRootPart")
                    end
                end
            end
        end)
    end

    local function startFly()
        if meStates.DesyncFly then
            stopDesyncFly()
            syncToggleExternal("Fly (Desynch)", false)
        end
        stopFly()
        meStates.Fly = true
        pcall(function()
            local char = LocalPlayer.Character
            local humanoid = char and char:FindFirstChildOfClass("Humanoid")
            local root = char and char:FindFirstChild("HumanoidRootPart")
            local cam = workspace.CurrentCamera
            if not root or not cam then return end
            pcall(function()
                LocalPlayer.DevCameraOcclusionMode = Enum.DevCameraOcclusionMode.Zoom
            end)
            flyNoclipConn = RunService.Stepped:Connect(function()
                if isScriptUnloaded or not meStates.Fly then
                    if flyNoclipConn then flyNoclipConn:Disconnect(); flyNoclipConn = nil end
                    return
                end
                local currentChar = LocalPlayer.Character
                if currentChar then
                    for _, part in ipairs(currentChar:GetDescendants()) do
                        if part:IsA("BasePart") then
                            part.CanCollide = false
                        end
                    end
                end
            end)
            if humanoid then humanoid.PlatformStand = true end

            local bodyGyro = Instance.new("BodyGyro")
            bodyGyro.Name = "NovakFlyGyro"
            bodyGyro.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
            bodyGyro.P = 9e4
            bodyGyro.CFrame = cam.CFrame
            bodyGyro.Parent = root

            local bodyVelocity = Instance.new("BodyVelocity")
            bodyVelocity.Name = "NovakFlyVel"
            bodyVelocity.MaxForce = Vector3.new(9e9, 9e9, 9e9)
            bodyVelocity.Velocity = Vector3.zero
            bodyVelocity.Parent = root

            flyRenderConn = RunService.RenderStepped:Connect(function()
                local curCam = workspace.CurrentCamera
                if isScriptUnloaded or not meStates.Fly or not root or not root.Parent or not curCam then
                    if bodyGyro and bodyGyro.Parent then bodyGyro:Destroy() end
                    if bodyVelocity and bodyVelocity.Parent then bodyVelocity:Destroy() end
                    if humanoid and humanoid.Parent then humanoid.PlatformStand = false end
                    if flyRenderConn then flyRenderConn:Disconnect(); flyRenderConn = nil end
                    return
                end
                local camCF = curCam.CFrame
                local moveVector = Vector3.zero
                local speed = meStates.FlySpeed or 300
                if not UserInputService:GetFocusedTextBox() then
                    if UserInputService:IsKeyDown(Enum.KeyCode.W) or UserInputService:IsKeyDown(Enum.KeyCode.Up) then
                        moveVector = moveVector + camCF.LookVector
                    end
                    if UserInputService:IsKeyDown(Enum.KeyCode.A) or UserInputService:IsKeyDown(Enum.KeyCode.Left) then
                        moveVector = moveVector - camCF.RightVector
                    end
                    if UserInputService:IsKeyDown(Enum.KeyCode.S) or UserInputService:IsKeyDown(Enum.KeyCode.Down) then
                        moveVector = moveVector - camCF.LookVector
                    end
                    if UserInputService:IsKeyDown(Enum.KeyCode.D) or UserInputService:IsKeyDown(Enum.KeyCode.Right) then
                        moveVector = moveVector + camCF.RightVector
                    end
                    if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
                        moveVector = moveVector + Vector3.new(0, 1, 0)
                    end
                    if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
                        moveVector = moveVector - Vector3.new(0, 1, 0)
                    end
                end
                bodyGyro.CFrame = camCF
                bodyVelocity.Velocity = (moveVector.Magnitude > 0) and (moveVector.Unit * speed) or Vector3.zero
            end)
        end)
    end

    local function startDesyncFly()
        if meStates.Fly then
            stopFly()
            syncToggleExternal("Fly (Normal)", false)
        end
        stopDesyncFly()
        meStates.DesyncFly = true
        pcall(function()
            local char = LocalPlayer.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            local humanoid = char and char:FindFirstChildOfClass("Humanoid")
            if not hrp or not humanoid then return end
            setDesyncFlyTransparency(char, true)
            humanoid.PlatformStand = true
            hrp.Anchored = true
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero
            local flyPos = hrp.Position

            desyncFlyNoclipConn = RunService.Stepped:Connect(function()
                if isScriptUnloaded or not meStates.DesyncFly then
                    if desyncFlyNoclipConn then desyncFlyNoclipConn:Disconnect(); desyncFlyNoclipConn = nil end
                    return
                end
                local currentChar = LocalPlayer.Character
                if currentChar then
                    for _, part in ipairs(currentChar:GetDescendants()) do
                        if part:IsA("BasePart") then
                            part.CanCollide = false
                            if part.Name ~= "HumanoidRootPart" then
                                if part:GetAttribute("_DesyncFlyOrigTrans") == nil then
                                    part:SetAttribute("_DesyncFlyOrigTrans", part.Transparency)
                                end
                                if part.Transparency < 0.6 then part.Transparency = 0.6 end
                            end
                        elseif (part:IsA("Decal") or part:IsA("Texture")) and part.Transparency < 0.6 then
                            if part:GetAttribute("_DesyncFlyOrigTrans") == nil then
                                part:SetAttribute("_DesyncFlyOrigTrans", part.Transparency)
                            end
                            part.Transparency = 0.6
                        end
                    end
                end
            end)

            desyncFlyConn = RunService.Heartbeat:Connect(function(dt)
                if isScriptUnloaded or not meStates.DesyncFly or not hrp or not hrp.Parent then
                    if desyncFlyConn then desyncFlyConn:Disconnect(); desyncFlyConn = nil end
                    return
                end
                local cam = workspace.CurrentCamera
                if not cam then return end
                local moveDirection = Vector3.zero
                if not UserInputService:GetFocusedTextBox() then
                    if UserInputService:IsKeyDown(Enum.KeyCode.W) or UserInputService:IsKeyDown(Enum.KeyCode.Up) then
                        moveDirection = moveDirection + cam.CFrame.LookVector
                    end
                    if UserInputService:IsKeyDown(Enum.KeyCode.A) or UserInputService:IsKeyDown(Enum.KeyCode.Left) then
                        moveDirection = moveDirection - cam.CFrame.RightVector
                    end
                    if UserInputService:IsKeyDown(Enum.KeyCode.S) or UserInputService:IsKeyDown(Enum.KeyCode.Down) then
                        moveDirection = moveDirection - cam.CFrame.LookVector
                    end
                    if UserInputService:IsKeyDown(Enum.KeyCode.D) or UserInputService:IsKeyDown(Enum.KeyCode.Right) then
                        moveDirection = moveDirection + cam.CFrame.RightVector
                    end
                    if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
                        moveDirection = moveDirection + Vector3.new(0, 1, 0)
                    end
                    if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
                        moveDirection = moveDirection - Vector3.new(0, 1, 0)
                    end
                end
                local currentSpeed = meStates.DesyncFlySpeed or 300
                if moveDirection.Magnitude > 0 then
                    flyPos = flyPos + (moveDirection.Unit * currentSpeed * dt)
                    hrp.CFrame = CFrame.new(flyPos, flyPos + cam.CFrame.LookVector)
                else
                    flyPos = hrp.Position
                end
            end)
        end)
    end

    local function toggleNoclip(enabled)
        meStates.Noclip = enabled and true or false
        if noclipConn then noclipConn:Disconnect(); noclipConn = nil end
        if meStates.Noclip then
            noclipConn = RunService.Stepped:Connect(function()
                if isScriptUnloaded or not meStates.Noclip then
                    if noclipConn then noclipConn:Disconnect(); noclipConn = nil end
                    return
                end
                local char = LocalPlayer.Character
                if char then
                    for _, part in ipairs(char:GetDescendants()) do
                        if part:IsA("BasePart") then part.CanCollide = false end
                    end
                end
            end)
        else
            pcall(function()
                local char = LocalPlayer.Character
                if char and not meStates.Fly then
                    for _, part in ipairs(char:GetDescendants()) do
                        if part:IsA("BasePart") then
                            part.CanCollide = (part.Name ~= "HumanoidRootPart")
                        end
                    end
                end
            end)
        end
    end

    local function toggleNoAnim(enabled)
        meStates.NoAnim = enabled and true or false
        if noAnimConn then noAnimConn:Disconnect(); noAnimConn = nil end
        if meStates.NoAnim then
            pcall(function()
                local char = LocalPlayer.Character
                local animate = char and char:FindFirstChild("Animate")
                if animate then
                    if not origAnim then origAnim = animate:Clone() end
                    animate:Destroy()
                end
            end)
            noAnimConn = RunService.RenderStepped:Connect(function()
                if isScriptUnloaded or not meStates.NoAnim then return end
                local char = LocalPlayer.Character
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                local animator = hum and hum:FindFirstChildOfClass("Animator")
                if animator then
                    for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
                        track:Stop()
                    end
                end
            end)
        else
            pcall(function()
                local char = LocalPlayer.Character
                if char and not char:FindFirstChild("Animate") and origAnim then
                    origAnim:Clone().Parent = char
                    origAnim = nil
                end
            end)
        end
    end

    local function restoreGhostTrans(char, savedTbl)
        for part, info in pairs(savedTbl) do
            if part and part.Parent then
                pcall(function()
                    part.Transparency = info.trans
                    if info.collide ~= nil then part.CanCollide = info.collide end
                end)
            end
        end
        if char and char.Parent then
            for _, p in ipairs(char:GetDescendants()) do
                if (p:IsA("BillboardGui") or p:IsA("SurfaceGui")) and p:GetAttribute("_InvisOrigEnabled") ~= nil then
                    p.Enabled = (p:GetAttribute("_InvisOrigEnabled") == true)
                    p:SetAttribute("_InvisOrigEnabled", nil)
                end
            end
        end
    end

    local function cleanupCloneInvis()
        if invisConn then pcall(function() invisConn:Disconnect() end); invisConn = nil end
        if invisNoclipConn then pcall(function() invisNoclipConn:Disconnect() end); invisNoclipConn = nil end
        invisActive = false
        meStates.Invis = false
        local realChar = desyncRealChar
        local cloneChar = desyncCloneChar
        desyncRealChar = nil
        desyncCloneChar = nil
        if realChar and realChar.Parent then
            local realHRP = realChar:FindFirstChild("HumanoidRootPart")
            local realHum = realChar:FindFirstChildOfClass("Humanoid")
            if realHRP then
                pcall(function()
                    realHRP.Anchored = false
                    realHRP.AssemblyLinearVelocity = Vector3.zero
                    realHRP.AssemblyAngularVelocity = Vector3.zero
                end)
            end
            if realHum then pcall(function() realHum.PlatformStand = false end) end
            restoreGhostTrans(realChar, desyncSavedParts)
            desyncSavedParts = {}
            pcall(function() LocalPlayer.Character = realChar end)
            local cam = workspace.CurrentCamera
            if cam and realHum then cam.CameraSubject = realHum end
        else
            desyncSavedParts = {}
        end
        if cloneChar then pcall(function() cloneChar:Destroy() end) end
    end

    local function toggleInvisibility(enabled)
        invisActive = enabled and true or false
        meStates.Invis = invisActive
        if not invisActive then
            cleanupCloneInvis()
            return
        end
        pcall(function()
            local realChar = desyncRealChar or LocalPlayer.Character
            if not realChar or not realChar.Parent then
                cleanupCloneInvis()
                syncToggleExternal("Invisible", false)
                return
            end
            local realHum = realChar:FindFirstChildOfClass("Humanoid")
            local realHRP = realChar:FindFirstChild("HumanoidRootPart")
            if not realHum or not realHRP or realHum.Health <= 0 then
                cleanupCloneInvis()
                syncToggleExternal("Invisible", false)
                return
            end
            if desyncCloneChar then pcall(function() desyncCloneChar:Destroy() end); desyncCloneChar = nil end
            if invisConn then invisConn:Disconnect(); invisConn = nil end
            if invisNoclipConn then invisNoclipConn:Disconnect(); invisNoclipConn = nil end

            realChar.Archivable = true
            for _, d in ipairs(realChar:GetDescendants()) do
                pcall(function() d.Archivable = true end)
            end
            local cloneChar = realChar:Clone()
            cloneChar.Name = LocalPlayer.Name .. "_ClientBody"
            local cloneHRP = cloneChar:FindFirstChild("HumanoidRootPart")
            local cloneHum = cloneChar:FindFirstChildOfClass("Humanoid")
            if not cloneHRP or not cloneHum then
                pcall(function() cloneChar:Destroy() end)
                cleanupCloneInvis()
                syncToggleExternal("Invisible", false)
                return
            end

            desyncRealChar = realChar
            desyncCloneChar = cloneChar
            local serverLockCF = realHRP.CFrame

            realHum.PlatformStand = true
            realHRP.AssemblyLinearVelocity = Vector3.zero
            realHRP.AssemblyAngularVelocity = Vector3.zero
            realHRP.Anchored = true

            desyncSavedParts = {}
            for _, p in ipairs(realChar:GetDescendants()) do
                if p:IsA("BasePart") then
                    desyncSavedParts[p] = { trans = p.Transparency, collide = p.CanCollide }
                    p.CanCollide = false
                end
            end

            for _, p in ipairs(cloneChar:GetDescendants()) do
                if p:IsA("BasePart") then
                    p.Transparency = (p.Name == "HumanoidRootPart") and 1 or math.max(p.Transparency, 0.6)
                elseif p:IsA("Decal") or p:IsA("Texture") then
                    p.Transparency = math.max(p.Transparency, 0.6)
                elseif p:IsA("BillboardGui") or p:IsA("SurfaceGui") then
                    p.Enabled = false
                end
            end

            cloneChar.Parent = workspace
            cloneHRP.CFrame = serverLockCF
            cloneHRP.Anchored = false
            LocalPlayer.Character = cloneChar
            local cam = workspace.CurrentCamera
            if cam then cam.CameraSubject = cloneHum end

            invisNoclipConn = RunService.Stepped:Connect(function()
                if isScriptUnloaded or not invisActive or not desyncRealChar or not desyncRealChar.Parent then return end
                for _, p in ipairs(desyncRealChar:GetDescendants()) do
                    if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end
                end
            end)

            invisConn = RunService.Heartbeat:Connect(function()
                if isScriptUnloaded or not invisActive then return end
                if not desyncRealChar or not desyncRealChar.Parent then
                    cleanupCloneInvis()
                    syncToggleExternal("Invisible", false)
                    return
                end
                local rHum = desyncRealChar:FindFirstChildOfClass("Humanoid")
                local rHRP = desyncRealChar:FindFirstChild("HumanoidRootPart")
                if not rHum or rHum.Health <= 0 or not rHRP then
                    cleanupCloneInvis()
                    syncToggleExternal("Invisible", false)
                    return
                end
                rHum.PlatformStand = true
                if not rHRP.Anchored then rHRP.Anchored = true end
                rHRP.AssemblyLinearVelocity = Vector3.zero
                rHRP.AssemblyAngularVelocity = Vector3.zero
            end)
        end)
    end

    local function toggleInfiniteStamina(enabled)
        meStates.InfiniteStamina = enabled and true or false
        for _, c in ipairs(staminaSubConns) do pcall(function() c:Disconnect() end) end
        staminaSubConns = {}
        if not meStates.InfiniteStamina then return end

        local keywords = { "stamina", "energy", "sprint", "sprintenergy", "staminabar", "sprintvalue", "dashstamina", "runenergy", "endurance", "fatigue", "sprintstamina", "playerstamina" }
        local function isStaminaName(str)
            local s = string.lower(tostring(str))
            for _, kw in ipairs(keywords) do
                if string.find(s, kw, 1, true) then return true end
            end
            return false
        end

        local function lockObject(obj)
            if not obj then return end
            if (obj:IsA("NumberValue") or obj:IsA("IntValue")) and isStaminaName(obj.Name) then
                local maxVal = obj:FindFirstChild("MaxValue") or obj:FindFirstChild("Max")
                local target = (maxVal and maxVal.Value) or 100
                pcall(function() obj.Value = target end)
                table.insert(staminaSubConns, obj.Changed:Connect(function(newVal)
                    if meStates.InfiniteStamina and newVal < target then
                        task.defer(function()
                            if meStates.InfiniteStamina and obj and obj.Parent then pcall(function() obj.Value = target end) end
                        end)
                    end
                end))
            elseif obj:IsA("BoolValue") then
                local ln = string.lower(obj.Name)
                if ln == "exhausted" or ln == "tired" or ln == "outofbreath" then
                    pcall(function() obj.Value = false end)
                    table.insert(staminaSubConns, obj.Changed:Connect(function(newVal)
                        if meStates.InfiniteStamina and newVal == true then
                            task.defer(function()
                                if meStates.InfiniteStamina and obj and obj.Parent then pcall(function() obj.Value = false end) end
                            end)
                        end
                    end))
                end
            end
        end

        local function bindChar(char)
            if not char then return end
            pcall(function()
                for attrName, val in pairs(char:GetAttributes()) do
                    if isStaminaName(attrName) then
                        if type(val) == "number" then char:SetAttribute(attrName, 100)
                        elseif type(val) == "boolean" and (string.find(string.lower(attrName), "tired") or string.find(string.lower(attrName), "exhaust")) then
                            char:SetAttribute(attrName, false)
                        end
                    end
                end
            end)
            table.insert(staminaSubConns, char.AttributeChanged:Connect(function(attrName)
                if not meStates.InfiniteStamina then return end
                if isStaminaName(attrName) then
                    local cur = char:GetAttribute(attrName)
                    if type(cur) == "number" and cur < 100 then char:SetAttribute(attrName, 100)
                    elseif type(cur) == "boolean" and cur == true and (string.find(string.lower(attrName), "tired") or string.find(string.lower(attrName), "exhaust")) then
                        char:SetAttribute(attrName, false)
                    end
                end
            end))
            for _, desc in ipairs(char:GetDescendants()) do lockObject(desc) end
            table.insert(staminaSubConns, char.DescendantAdded:Connect(function(desc)
                if meStates.InfiniteStamina then lockObject(desc) end
            end))
        end

        bindChar(LocalPlayer.Character)
        for _, desc in ipairs(LocalPlayer:GetDescendants()) do lockObject(desc) end
        table.insert(staminaSubConns, LocalPlayer.CharacterAdded:Connect(function(c)
            task.wait(0.25)
            if meStates.InfiniteStamina and not isScriptUnloaded then bindChar(c) end
        end))
    end

    local function removeChargeEffects(char)
        if not char then return end
        pcall(function()
            for _, desc in ipairs(char:GetDescendants()) do
                if desc.Name == "NovakChargeAtt" or desc.Name == "NovakChargeParticles" then
                    desc:Destroy()
                end
            end
        end)
    end

    local function stopChargeAnim()
        pcall(function()
            if superJumpAnimTrack then
                superJumpAnimTrack:Stop(0.1)
                superJumpAnimTrack:Destroy()
                superJumpAnimTrack = nil
            end
        end)
    end

    local function toggleSuperJumpCharge(enabled)
        meStates.SuperJumpCharge = enabled and true or false
        if superJumpConn then superJumpConn:Disconnect(); superJumpConn = nil end
        if superJumpEndConn then superJumpEndConn:Disconnect(); superJumpEndConn = nil end
        superJumpPressTime = nil
        removeChargeEffects(LocalPlayer.Character)
        stopChargeAnim()

        if not meStates.SuperJumpCharge then
            pcall(function()
                local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
                if hum then hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, true) end
            end)
            return
        end

        superJumpConn = UserInputService.InputBegan:Connect(function(input, gpe)
            if gpe or isScriptUnloaded or not meStates.SuperJumpCharge then return end
            if input.KeyCode == Enum.KeyCode.Space and not UserInputService:GetFocusedTextBox() then
                local c = LocalPlayer.Character
                local hum = c and c:FindFirstChildOfClass("Humanoid")
                local hrp = c and c:FindFirstChild("HumanoidRootPart")
                if hum and hrp and hum.FloorMaterial ~= Enum.Material.Air then
                    superJumpPressTime = tick()
                    hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)
                    pcall(function()
                        local a = Instance.new("Attachment")
                        a.Name = "NovakChargeAtt"
                        a.Parent = hrp
                        local p = Instance.new("ParticleEmitter")
                        p.Name = "NovakChargeParticles"
                        p.Texture = "rbxassetid://29712167"
                        p.Color = ColorSequence.new({
                            ColorSequenceKeypoint.new(0, Theme.AccentDim),
                            ColorSequenceKeypoint.new(0.5, Theme.AccentMuted),
                            ColorSequenceKeypoint.new(1, Theme.Accent)
                        })
                        p.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.4), NumberSequenceKeypoint.new(1, 2) })
                        p.Lifetime = NumberRange.new(0.3, 0.6)
                        p.Rate = 50
                        p.Speed = NumberRange.new(5, 15)
                        p.SpreadAngle = Vector2.new(180, 180)
                        p.Parent = a
                    end)
                    pcall(function()
                        stopChargeAnim()
                        local anim = Instance.new("Animation")
                        anim.AnimationId = (hum.RigType == Enum.RigType.R15) and "rbxassetid://282574440" or "rbxassetid://182436935"
                        superJumpAnimTrack = hum:LoadAnimation(anim)
                        if superJumpAnimTrack then
                            superJumpAnimTrack.Priority = Enum.AnimationPriority.Action4
                            superJumpAnimTrack.Looped = true
                            superJumpAnimTrack:Play(0.15)
                            superJumpAnimTrack:AdjustSpeed(0.5)
                        end
                    end)
                end
            end
        end)

        superJumpEndConn = UserInputService.InputEnded:Connect(function(input)
            if input.KeyCode == Enum.KeyCode.Space and superJumpPressTime then
                local c = LocalPlayer.Character
                local hum = c and c:FindFirstChildOfClass("Humanoid")
                local hrp = c and c:FindFirstChild("HumanoidRootPart")
                local chargeTime = math.min(tick() - superJumpPressTime, 3)
                superJumpPressTime = nil
                removeChargeEffects(c)
                stopChargeAnim()
                if hum then hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, true) end
                if chargeTime >= 0.15 and hrp and hum then
                    local ratio = math.clamp(chargeTime / 2.5, 0.1, 1)
                    local launchVel = 160 + (ratio * 420)
                    local bv = Instance.new("BodyVelocity")
                    bv.Name = "NovakSuperJumpLaunch"
                    bv.MaxForce = Vector3.new(1e8, 1e8, 1e8)
                    bv.Velocity = Vector3.new(hrp.AssemblyLinearVelocity.X, launchVel, hrp.AssemblyLinearVelocity.Z)
                    bv.Parent = hrp
                    Debris:AddItem(bv, 0.45)
                    hum:ChangeState(Enum.HumanoidStateType.Jumping)
                end
            end
        end)
    end

    local function toggleAutoBhop(enabled)
        meStates.AutoBhop = enabled and true or false
        if bhopConn then bhopConn:Disconnect(); bhopConn = nil end
        if meStates.AutoBhop then
            bhopConn = RunService.Heartbeat:Connect(function()
                if isScriptUnloaded or not meStates.AutoBhop then return end
                pcall(function()
                    local char = LocalPlayer.Character
                    local hum = char and char:FindFirstChildOfClass("Humanoid")
                    if hum then
                        local state = hum:GetState()
                        if hum.MoveDirection.Magnitude > 0 and (state == Enum.HumanoidStateType.Running or (hum.FloorMaterial ~= Enum.Material.Air and state == Enum.HumanoidStateType.Landed)) then
                            hum:ChangeState(Enum.HumanoidStateType.Jumping)
                        end
                    end
                end)
            end)
        end
    end

    local function toggleInfJump(enabled)
        meStates.InfJump = enabled and true or false
        if infJumpConn then infJumpConn:Disconnect(); infJumpConn = nil end
        if meStates.InfJump then
            infJumpConn = UserInputService.JumpRequest:Connect(function()
                if not isScriptUnloaded and meStates.InfJump then
                    pcall(function()
                        local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
                        if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
                    end)
                end
            end)
        end
    end

    local function toggleSpeedEnabled(enabled)
        meStates.SpeedEnabled = enabled and true or false
        if not meStates.SpeedEnabled then
            pcall(function()
                local char = LocalPlayer.Character
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                if hum then hum.WalkSpeed = origWalkSpeed or getBaseWalkSpeed(hum) or 16 end
                if hrp then hrp.AssemblyLinearVelocity = Vector3.new(0, hrp.AssemblyLinearVelocity.Y, 0) end
            end)
        end
    end

    local function toggleJumpEnabled(enabled)
        meStates.JumpEnabled = enabled and true or false
        if not meStates.JumpEnabled then
            pcall(function()
                local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
                if hum then
                    if origUseJumpPower ~= nil then hum.UseJumpPower = origUseJumpPower end
                    hum.JumpPower = origJumpPower or 50
                    if origJumpHeight then hum.JumpHeight = origJumpHeight end
                end
            end)
        end
    end

    local function toggleWallClimb(enabled)
        meStates.WallClimb = enabled and true or false
        if not meStates.WallClimb then
            pcall(function()
                local char = LocalPlayer.Character
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                if hum and hrp then
                    hum.PlatformStand = false
                    hum.Sit = false
                    local _, ry, _ = hrp.CFrame:ToOrientation()
                    hrp.CFrame = CFrame.new(hrp.Position) * CFrame.Angles(0, ry, 0)
                    if hum:GetState() == Enum.HumanoidStateType.Climbing then
                        hum:ChangeState(Enum.HumanoidStateType.Running)
                    end
                end
            end)
        end
    end

    local function applyGravity(val)
        meStates.Gravity = val
        workspace.Gravity = val
    end

    local function bindFovLock()
        if fovSignalConn then fovSignalConn:Disconnect(); fovSignalConn = nil end
        local cam = workspace.CurrentCamera
        if cam then
            fovSignalConn = cam:GetPropertyChangedSignal("FieldOfView"):Connect(function()
                if not isScriptUnloaded and meStates.FOV and meStates.FOV ~= 70 and cam.FieldOfView ~= meStates.FOV then
                    cam.FieldOfView = meStates.FOV
                end
            end)
        end
    end

    bindFovLock()
    camChangedConn = workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
        bindFovLock()
        local cam = workspace.CurrentCamera
        if cam and meStates.FOV and meStates.FOV ~= 70 then
            cam.FieldOfView = meStates.FOV
        end
    end)

    local function applyFOV(val)
        meStates.FOV = val
        targetFOV = val
        isFOVForced = (val ~= 70)
        local cam = workspace.CurrentCamera
        if cam then cam.FieldOfView = val end
    end

    local function instantRespawn()
        pcall(function()
            local char = LocalPlayer.Character
            if char then
                local hum = char:FindFirstChildOfClass("Humanoid")
                if hum then
                    hum.BreakJointsOnDeath = true
                    hum.Health = 0
                end
                local head = char:FindFirstChild("Head")
                local torso = char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso") or char:FindFirstChild("HumanoidRootPart")
                if head and torso then
                    local neck = head:FindFirstChild("Neck") or torso:FindFirstChild("Neck")
                    if neck then neck:Destroy() else char:BreakJoints() end
                else
                    char:BreakJoints()
                end
                task.spawn(function()
                    task.wait(0.05)
                    pcall(function() LocalPlayer:LoadCharacter() end)
                end)
            else
                pcall(function() LocalPlayer:LoadCharacter() end)
            end
        end)
    end

    table.insert(conns, LocalPlayer.CharacterAdded:Connect(function(char)
        if char == desyncCloneChar or char == desyncRealChar then return end
        if desyncCloneChar then pcall(function() desyncCloneChar:Destroy() end); desyncCloneChar = nil end
        desyncRealChar = nil
        desyncSavedParts = {}
        task.wait(0.25)
        if isScriptUnloaded then return end
        captureCharOriginals(char)
        if meStates.Invis then toggleInvisibility(true) end
        if meStates.NoAnim then toggleNoAnim(true) end
    end))

    table.insert(conns, RunService.RenderStepped:Connect(function()
        if isScriptUnloaded then return end
        if not meStates.SpeedEnabled and not meStates.JumpEnabled and not meStates.WallClimb then return end
        pcall(function()
            local char = LocalPlayer.Character
            if not char then return end
            local humanoid = char:FindFirstChildOfClass("Humanoid")
            local hrp = char:FindFirstChild("HumanoidRootPart")
            if not humanoid or not hrp or humanoid.Health <= 0 or humanoid.SeatPart or humanoid.Sit then return end
            if meStates.Fly or meStates.DesyncFly then return end

            if meStates.JumpEnabled and meStates.Jump and meStates.Jump > 0 then
                humanoid.UseJumpPower = true
                humanoid.JumpPower = meStates.Jump
            end

            if meStates.SpeedEnabled and meStates.Speed and meStates.Speed > 16 then
                local currentSpeed = meStates.Speed
                local method = meStates.SpeedMethod or "Anti-TP CFrame (Recommandé)"
                if humanoid.MoveDirection.Magnitude > 0.05 then
                    local moveVec = humanoid.MoveDirection.Unit
                    local yVel = hrp.AssemblyLinearVelocity.Y
                    if method == "Anti-TP CFrame (Recommandé)" or method == "Velocity" then
                        hrp.AssemblyLinearVelocity = Vector3.new(moveVec.X * currentSpeed, yVel, moveVec.Z * currentSpeed)
                        local baseWS = origWalkSpeed or getBaseWalkSpeed(humanoid) or 16
                        if humanoid.WalkSpeed ~= baseWS then humanoid.WalkSpeed = baseWS end
                    elseif method == "Humanoid" then
                        humanoid.WalkSpeed = currentSpeed
                    elseif method == "VectorForce" then
                        hrp.AssemblyLinearVelocity = moveVec * (currentSpeed * 1.5)
                    end
                else
                    local yVel = hrp.AssemblyLinearVelocity.Y
                    hrp.AssemblyLinearVelocity = Vector3.new(0, yVel, 0)
                    local baseWS = origWalkSpeed or getBaseWalkSpeed(humanoid) or 16
                    if method == "Humanoid" and humanoid.WalkSpeed ~= baseWS then
                        humanoid.WalkSpeed = baseWS
                    end
                end
            end

            if meStates.WallClimb and not UserInputService:GetFocusedTextBox() then
                local isFwd = UserInputService:IsKeyDown(Enum.KeyCode.W) or UserInputService:IsKeyDown(Enum.KeyCode.Up)
                local isBwd = UserInputService:IsKeyDown(Enum.KeyCode.S) or UserInputService:IsKeyDown(Enum.KeyCode.Down)
                local isLft = UserInputService:IsKeyDown(Enum.KeyCode.A) or UserInputService:IsKeyDown(Enum.KeyCode.Left)
                local isRgt = UserInputService:IsKeyDown(Enum.KeyCode.D) or UserInputService:IsKeyDown(Enum.KeyCode.Right)
                local rayParams = RaycastParams.new()
                rayParams.FilterDescendantsInstances = { char }
                rayParams.FilterType = Enum.RaycastFilterType.Exclude
                local fwdLook = hrp.CFrame.LookVector
                local hitWallNormal = nil
                for _, offset in ipairs({ Vector3.new(0, 0, 0), Vector3.new(0, 1.2, 0), Vector3.new(0, -1.2, 0) }) do
                    local res = workspace:Raycast(hrp.Position + offset, fwdLook * 2.8, rayParams)
                    if res and res.Instance and res.Instance.CanCollide and math.abs(res.Normal.Y) < 0.4 then
                        hitWallNormal = res.Normal
                        break
                    end
                end
                if hitWallNormal then
                    local _, cy, _ = hrp.CFrame:ToOrientation()
                    hrp.CFrame = CFrame.new(hrp.Position) * CFrame.Angles(0, cy, 0)
                    humanoid.PlatformStand = false
                    humanoid.Sit = false
                    local climbSpeed = (meStates.Speed and meStates.Speed > 16) and meStates.Speed or 32
                    local wallRight = Vector3.new(0, 1, 0):Cross(hitWallNormal).Unit
                    local climbY = isFwd and climbSpeed or (isBwd and -climbSpeed or 0)
                    local climbX, climbZ = 0, 0
                    if isLft then
                        local sm = -wallRight * (climbSpeed * 0.8)
                        climbX, climbZ = sm.X, sm.Z
                    elseif isRgt then
                        local sm = wallRight * (climbSpeed * 0.8)
                        climbX, climbZ = sm.X, sm.Z
                    end
                    local stick = -Vector3.new(hitWallNormal.X, 0, hitWallNormal.Z).Unit * 3.5
                    if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
                        hrp.AssemblyLinearVelocity = Vector3.new(hitWallNormal.X * 28, 55, hitWallNormal.Z * 28)
                        humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
                    elseif climbY ~= 0 or climbX ~= 0 or climbZ ~= 0 then
                        hrp.AssemblyLinearVelocity = Vector3.new(stick.X + climbX, climbY, stick.Z + climbZ)
                        humanoid:ChangeState(Enum.HumanoidStateType.Climbing)
                    else
                        hrp.AssemblyLinearVelocity = Vector3.new(stick.X, 0.15, stick.Z)
                        humanoid:ChangeState(Enum.HumanoidStateType.Climbing)
                    end
                elseif humanoid:GetState() == Enum.HumanoidStateType.Climbing then
                    humanoid:ChangeState(Enum.HumanoidStateType.Running)
                end
            end
        end)
    end))

    return {
        ToggleSpeedEnabled = toggleSpeedEnabled,
        ToggleJumpEnabled = toggleJumpEnabled,
        ToggleWallClimb = toggleWallClimb,
        ToggleInfiniteStamina = toggleInfiniteStamina,
        ToggleSuperJumpCharge = toggleSuperJumpCharge,
        ToggleAutoBhop = toggleAutoBhop,
        ApplyGravity = applyGravity,
        SetFly = function(enabled) if enabled then startFly() else stopFly() end end,
        SetDesyncFly = function(enabled) if enabled then startDesyncFly() else stopDesyncFly() end end,
        ToggleNoclip = toggleNoclip,
        ToggleNoAnim = toggleNoAnim,
        ToggleInvisibility = toggleInvisibility,
        ToggleInfJump = toggleInfJump,
        ApplyFOV = applyFOV,
        InstantRespawn = instantRespawn,
        Cleanup = function()
            stopFly()
            stopDesyncFly()
            toggleNoclip(false)
            toggleNoAnim(false)
            cleanupCloneInvis()
            toggleInfiniteStamina(false)
            toggleSuperJumpCharge(false)
            toggleAutoBhop(false)
            toggleInfJump(false)
            toggleSpeedEnabled(false)
            toggleJumpEnabled(false)
            toggleWallClimb(false)
            pcall(function()
                if meStates.Gravity ~= 196 then workspace.Gravity = 196.2 end
                local cam = workspace.CurrentCamera
                if cam and meStates.FOV ~= 70 then cam.FieldOfView = 70 end
            end)
            if fovSignalConn then fovSignalConn:Disconnect(); fovSignalConn = nil end
            if camChangedConn then camChangedConn:Disconnect(); camChangedConn = nil end
            for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
            conns = {}
        end,
    }
end

local meEngine = createMeMovementEngine()
cleanupMeEngine = meEngine.Cleanup

local meLeft = create("Frame", {
    Size = UDim2.new(0, colWidth, 0, 0),
    Position = UDim2.new(0, 0, 0, 0),
    AutomaticSize = Enum.AutomaticSize.Y,
    BackgroundTransparency = 1,
    ZIndex = 14,
    Parent = MePage,
})
create("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder, Parent = meLeft })

local meRight = create("Frame", {
    Size = UDim2.new(0, colWidth, 0, 0),
    Position = UDim2.new(0, 358, 0, 0),
    AutomaticSize = Enum.AutomaticSize.Y,
    BackgroundTransparency = 1,
    ZIndex = 14,
    Parent = MePage,
})
create("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder, Parent = meRight })

local _, speedJumpContent = createSection(meLeft, "Speed & Jump", UDim2.new(1, 0, 0, 0))
create("UIListLayout", { Padding = UDim.new(0, 6), Parent = speedJumpContent })

createToggle(speedJumpContent, "Enable Walk Speed", false, function(v)
    meEngine.ToggleSpeedEnabled(v)
    showNotification("Walk Speed " .. (v and "ACTIVE" or "DESACTIVE"), v and Theme.Green or Theme.Red)
end, true)
createSlider(speedJumpContent, "Walk Speed", 16, 16, 1000, "", function(v)
    meStates.Speed = v
end)
createDropdown(speedJumpContent, "Speed Method", { "Anti-TP CFrame (Recommandé)", "Humanoid", "Velocity", "VectorForce" }, function(v)
    meStates.SpeedMethod = v
end)
createToggle(speedJumpContent, "Enable Jump Power", false, function(v)
    meEngine.ToggleJumpEnabled(v)
    showNotification("Jump Power " .. (v and "ACTIVE" or "DESACTIVE"), v and Theme.Green or Theme.Red)
end, true)
createSlider(speedJumpContent, "Jump Power", 50, 50, 300, "", function(v)
    meStates.Jump = v
end)

local _, agilityContent = createSection(meLeft, "Agility & Tech", UDim2.new(1, 0, 0, 0))
create("UIListLayout", { Padding = UDim.new(0, 6), Parent = agilityContent })

createToggle(agilityContent, "Wall Climb (Spider)", false, function(v)
    meEngine.ToggleWallClimb(v)
    showNotification("Wall Climb " .. (v and "ACTIVE" or "DESACTIVE"), v and Theme.Green or Theme.Red)
end, true)
createToggle(agilityContent, "Infinite Stamina", false, function(v)
    meEngine.ToggleInfiniteStamina(v)
    showNotification("Infinite Stamina " .. (v and "ACTIVE" or "DESACTIVE"), v and Theme.Green or Theme.Red)
end, true)
createToggle(agilityContent, "Super Jump Charge", false, function(v)
    meEngine.ToggleSuperJumpCharge(v)
    showNotification("Super Jump Charge " .. (v and "ACTIVE" or "DESACTIVE"), v and Theme.Green or Theme.Red)
end, true)
createToggle(agilityContent, "Auto-Bhop", false, function(v)
    meEngine.ToggleAutoBhop(v)
    showNotification("Auto-Bhop " .. (v and "ACTIVE" or "DESACTIVE"), v and Theme.Green or Theme.Red)
end, true)

local _, flightContent = createSection(meRight, "Gravity & Flight", UDim2.new(1, 0, 0, 0))
create("UIListLayout", { Padding = UDim.new(0, 6), Parent = flightContent })

createSlider(flightContent, "Gravity", 196, 0, 200, "", function(v)
    meEngine.ApplyGravity(v)
end)
createToggle(flightContent, "Fly (Normal)", false, function(v)
    meEngine.SetFly(v)
    showNotification("Fly (Normal) " .. (v and "ACTIVE" or "DESACTIVE"), v and Theme.Green or Theme.Red)
end, true)
createSlider(flightContent, "Fly Speed", 300, 50, 2000, "", function(v)
    meStates.FlySpeed = v
end)
createToggle(flightContent, "Fly (Desynch)", false, function(v)
    meEngine.SetDesyncFly(v)
    showNotification("Fly (Desynch) " .. (v and "ACTIVE" or "DESACTIVE"), v and Theme.Green or Theme.Red)
end, true)
createSlider(flightContent, "Fly Speed (Desync)", 300, 50, 2000, "", function(v)
    meStates.DesyncFlySpeed = v
end)

local _, playerCamContent = createSection(meRight, "Player & Camera", UDim2.new(1, 0, 0, 0))
create("UIListLayout", { Padding = UDim.new(0, 6), Parent = playerCamContent })

createToggle(playerCamContent, "Noclip", false, function(v)
    meEngine.ToggleNoclip(v)
    showNotification("Noclip " .. (v and "ACTIVE" or "DESACTIVE"), v and Theme.Green or Theme.Red)
end, true)
createToggle(playerCamContent, "No Animations", false, function(v)
    meEngine.ToggleNoAnim(v)
    showNotification("No Animations " .. (v and "ACTIVE" or "DESACTIVE"), v and Theme.Green or Theme.Red)
end, true)
createToggle(playerCamContent, "Invisible", false, function(v)
    meEngine.ToggleInvisibility(v)
    showNotification("Invisible " .. (v and "ACTIVE" or "DESACTIVE"), v and Theme.Green or Theme.Red)
end, true)
createToggle(playerCamContent, "Infinite Jump", false, function(v)
    meEngine.ToggleInfJump(v)
    showNotification("Infinite Jump " .. (v and "ACTIVE" or "DESACTIVE"), v and Theme.Green or Theme.Red)
end, true)
createSlider(playerCamContent, "FOV Changer", 70, 70, 120, "deg", function(v)
    meEngine.ApplyFOV(v)
end)
createActionButton(playerCamContent, "Instant Respawn", UDim2.new(1, 0, 0, 30), nil, function()
    meEngine.InstantRespawn()
end, false)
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
    Position = UDim2.new(0, 358, 0, 0),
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
        dockHideBtn.Text = "  " .. ToggleKey.Name .. "  "
        if kbMenuValLbl then
            kbMenuValLbl.Text = "toggle  " .. ToggleKey.Name
        end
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

        local pingVal = 0
        pcall(function()
            pingVal = math.floor(StatsService.Network.ServerStatsItem["Data Ping"]:GetValue())
            pingRowVal.Text = tostring(pingVal) .. " ms"
        end)
        pcall(function()
            local mem = math.floor(StatsService:GetTotalMemoryUsageMb())
            memRowVal.Text = tostring(mem) .. " MB"
        end)
        if wmLabel and wmLabel.Parent then
            wmLabel.Text = "Novak | " .. tostring(LocalPlayer.Name) .. " | " .. tostring(fps) .. " FPS | " .. tostring(pingVal) .. " ms | " .. os.date("%H:%M:%S")
        end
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

local configListScroll = create("ScrollingFrame", {
    Name = "ConfigListScroll",
    Size = UDim2.new(1, 0, 0, 105),
    BackgroundColor3 = Theme.MainBg,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = Theme.AccentDim,
    ScrollBarImageTransparency = 1,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ZIndex = 16,
    Parent = cfgContent,
})
addCorner(configListScroll, 6)
addStroke(configListScroll, Theme.CardStroke, 1)
create("UIListLayout", {
    Padding = UDim.new(0, 4),
    SortOrder = Enum.SortOrder.LayoutOrder,
    Parent = configListScroll,
})
create("UIPadding", {
    PaddingTop = UDim.new(0, 4),
    PaddingBottom = UDim.new(0, 4),
    PaddingLeft = UDim.new(0, 4),
    PaddingRight = UDim.new(0, 6),
    Parent = configListScroll,
})

local function getSavedConfigNames()
    local names = {}
    local seen = {}
    if hasFS() and listfiles and isfolder and isfolder(folderName) then
        local ok, files = pcall(listfiles, folderName)
        if ok and type(files) == "table" then
            for _, fPath in ipairs(files) do
                local fname = tostring(fPath):match("([^/\\]+)%.json$")
                if fname and not seen[fname] then
                    seen[fname] = true
                    table.insert(names, fname)
                end
            end
        end
    end
    local genv = (getgenv and getgenv()) or _G
    for k, v in pairs(genv) do
        if type(k) == "string" and k:sub(1, 10) == "NOVAK_CFG_" and type(v) == "string" then
            local fname = k:sub(11)
            if fname ~= "" and not seen[fname] then
                seen[fname] = true
                table.insert(names, fname)
            end
        end
    end
    table.sort(names)
    return names
end

local function refreshConfigList()
    for _, child in ipairs(configListScroll:GetChildren()) do
        if child:IsA("TextButton") or child:IsA("TextLabel") then
            child:Destroy()
        end
    end
    local names = getSavedConfigNames()
    if #names == 0 then
        create("TextLabel", {
            Size = UDim2.new(1, 0, 0, 26),
            BackgroundTransparency = 1,
            Font = Enum.Font.Gotham,
            Text = "Aucune config enregistree",
            TextSize = 11,
            TextColor3 = Theme.TextDark,
            ZIndex = 17,
            Parent = configListScroll,
        })
        return
    end
    local currentName = configInput.Text:gsub("[^%w_%-]", "")
    for _, cfgName in ipairs(names) do
        local isSel = (cfgName == currentName)
        local rowBtn = create("TextButton", {
            Size = UDim2.new(1, 0, 0, 24),
            BackgroundColor3 = isSel and Theme.ButtonHover or Theme.CardBg,
            BorderSizePixel = 0,
            Font = Enum.Font.GothamMedium,
            Text = "  " .. cfgName,
            TextSize = 11,
            TextColor3 = isSel and Theme.TextWhite or Theme.TextMuted,
            TextXAlignment = Enum.TextXAlignment.Left,
            AutoButtonColor = false,
            ZIndex = 17,
            Parent = configListScroll,
        })
        addCorner(rowBtn, 4)
        addStroke(rowBtn, isSel and Theme.Accent or Theme.CardStroke, 1)
        rowBtn.MouseButton1Click:Connect(function()
            configInput.Text = cfgName
            refreshConfigList()
        end)
    end
end
refreshConfigList()

local function saveConfig(name)
    local cfg = {
        Toggles = toggleStates,
        Sliders = sliderStates,
        Keybinds = keybindStates,
        FeatureKeybinds = featureKeybinds,
        Dropdowns = dropdownStates,
        Colors = colorStates,
        Friends = FriendListConfig.Selected,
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
    dockConfigLabel.Text = name
    refreshConfigList()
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
        if cfg.Sliders then
            for k, v in pairs(cfg.Sliders) do
                if registeredSliders[k] then registeredSliders[k].Set(v) end
            end
        end
        if cfg.Dropdowns then
            for k, v in pairs(cfg.Dropdowns) do
                if registeredDropdowns[k] then registeredDropdowns[k].Set(v) end
            end
        end
        if cfg.Colors then
            for k, v in pairs(cfg.Colors) do
                if registeredColorPickers[k] and type(v) == "table" and v.R and v.G and v.B then
                    registeredColorPickers[k].Set(Color3.new(v.R, v.G, v.B))
                end
            end
        end
        if cfg.Toggles then
            for k, v in pairs(cfg.Toggles) do
                if k ~= "Ultimate FPS Boost" and k ~= "Boost Memory (GC)" and registeredToggles[k] then
                    registeredToggles[k].Set(v)
                end
            end
            if cfg.Toggles["Ultimate FPS Boost"] ~= nil and registeredToggles["Ultimate FPS Boost"] then
                registeredToggles["Ultimate FPS Boost"].Set(cfg.Toggles["Ultimate FPS Boost"])
            end
            if cfg.Toggles["Boost Memory (GC)"] ~= nil and registeredToggles["Boost Memory (GC)"] then
                registeredToggles["Boost Memory (GC)"].Set(cfg.Toggles["Boost Memory (GC)"])
            end
        end
        if cfg.Keybinds then
            for k, v in pairs(cfg.Keybinds) do
                if registeredKeybinds[k] then registeredKeybinds[k].Set(v) end
            end
        end
        if type(cfg.FeatureKeybinds) == "table" then
            for _, tName in ipairs(featureKeybindOrder) do
                if registeredToggles[tName] and registeredToggles[tName].SetBind then
                    registeredToggles[tName].SetBind(cfg.FeatureKeybinds[tName])
                end
            end
        end
        if cfg.ToggleKey and Enum.KeyCode[cfg.ToggleKey] then
            ToggleKey = Enum.KeyCode[cfg.ToggleKey]
            dockHideBtn.Text = "  " .. ToggleKey.Name .. "  "
            if kbMenuValLbl then
                kbMenuValLbl.Text = "toggle  " .. ToggleKey.Name
            end
        end
        if type(cfg.Friends) == "table" then
            FriendListConfig.Selected = {}
            for fk, fv in pairs(cfg.Friends) do
                if fv == true then
                    FriendListConfig.Selected[tostring(fk)] = true
                end
            end
            refreshAllFriendsLists()
        end
        dockConfigLabel.Text = name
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
    dockConfigLabel.Text = name
    refreshConfigList()
end, true)
createActionButton(btnRow2, "Par Defaut", UDim2.new(0.5, -3, 1, 0), UDim2.new(0.5, 3, 0, 0), function()
    for _, t in pairs(registeredToggles) do t.Set(false) end
    showNotification("Parametres reinitialises par defaut", Theme.Accent)
end, true)

local _, boostContent = createSection(miscRightRef or setRight, "Performance Booster", UDim2.new(1, 0, 0, 0))
create("UIListLayout", { Padding = UDim.new(0, 6), Parent = boostContent })

local fpsBoostOrigParts = {}
local fpsBoostOrigDecals = {}
local fpsBoostOrigParticles = {}
local fpsBoostOrigLighting = nil

createToggle(boostContent, "Ultimate FPS Boost", false, function(v)
    if v then
        pcall(function()
            if not fpsBoostOrigLighting then
                fpsBoostOrigLighting = {
                    GlobalShadows = Lighting.GlobalShadows,
                    FogEnd = Lighting.FogEnd,
                }
            end
            if setfpscap then setfpscap(9999) end
            Lighting.GlobalShadows = false
            Lighting.FogEnd = 9e9
        end)
        task.spawn(function()
            local count = 0
            for _, inst in ipairs(workspace:GetDescendants()) do
                if inst:IsA("BasePart") then
                    if not fpsBoostOrigParts[inst] then
                        fpsBoostOrigParts[inst] = {
                            Material = inst.Material,
                            Reflectance = inst.Reflectance,
                            CastShadow = inst.CastShadow,
                        }
                    end
                    inst.Material = Enum.Material.Plastic
                    inst.Reflectance = 0
                    inst.CastShadow = false
                elseif inst:IsA("Decal") or inst:IsA("Texture") then
                    if fpsBoostOrigDecals[inst] == nil then
                        fpsBoostOrigDecals[inst] = inst.Transparency
                    end
                    pcall(function() inst.Transparency = 1 end)
                    count = count + 1
                elseif inst:IsA("ParticleEmitter") or inst:IsA("Sparkles") or inst:IsA("Fire") or inst:IsA("Smoke") then
                    if fpsBoostOrigParticles[inst] == nil then
                        fpsBoostOrigParticles[inst] = inst.Enabled
                    end
                    pcall(function() inst.Enabled = false end)
                    count = count + 1
                end
            end
            collectgarbage("collect")
            showNotification("Ultimate FPS Boost ACTIVE ! (" .. count .. " effets)", Theme.Green)
        end)
    else
        pcall(function()
            if fpsBoostOrigLighting then
                Lighting.GlobalShadows = fpsBoostOrigLighting.GlobalShadows
                Lighting.FogEnd = fpsBoostOrigLighting.FogEnd
            end
            for inst, orig in pairs(fpsBoostOrigParts) do
                if inst and inst.Parent then
                    inst.Material = orig.Material
                    inst.Reflectance = orig.Reflectance
                    inst.CastShadow = orig.CastShadow
                end
            end
            for inst, origTr in pairs(fpsBoostOrigDecals) do
                if inst and inst.Parent then
                    pcall(function() inst.Transparency = origTr end)
                end
            end
            for inst, origEn in pairs(fpsBoostOrigParticles) do
                if inst and inst.Parent then
                    pcall(function() inst.Enabled = origEn end)
                end
            end
        end)
        showNotification("Ultimate FPS Boost DESACTIVE !", Theme.Red)
    end
end)

local memBoostActive = false
createToggle(boostContent, "Boost Memory (GC)", false, function(v)
    memBoostActive = v
    if v then
        collectgarbage("collect")
        showNotification("Boost Memory (GC) ACTIVE !", Theme.Green)
        task.spawn(function()
            while memBoostActive and not isScriptUnloaded do
                task.wait(10)
                if memBoostActive and not isScriptUnloaded then
                    collectgarbage("collect")
                end
            end
        end)
    else
        showNotification("Boost Memory (GC) DESACTIVE !", Theme.Red)
    end
end)

createToggle(boostContent, "Disable 3D Rendering (AFK)", false, function(v)
    pcall(function() RunService:Set3dRenderingEnabled(not v) end)
    showNotification("3D Rendering " .. (v and "DESACTIVE (AFK)" or "ACTIVE"), v and Theme.Green or Theme.Red)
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
    Position = UDim2.new(0, 358, 0, 0),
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
        local payload = {
            embeds = {
                {
                    title = "NOVAK | Message Support",
                    description = "**Message :**\n```" .. cleanText .. "```",
                    color = 16777215,
                    fields = {
                        {
                            name = "Joueur",
                            value = "@" .. tostring(LocalPlayer.Name) .. " (`" .. tostring(LocalPlayer.UserId) .. "`)",
                            inline = true
                        },
                        {
                            name = "Date",
                            value = os.date("%d/%m/%Y à %H:%M:%S"),
                            inline = true
                        },
                        {
                            name = "Profil",
                            value = "[Voir le profil Roblox](https://www.roblox.com/users/" .. tostring(LocalPlayer.UserId) .. "/profile)",
                            inline = false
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
        MainHolder.BackgroundTransparency = 1
        local openTween = tween(MainHolder, 0.2, {
            BackgroundTransparency = 0.28,
        }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
        openTween.Completed:Wait()
        isAnimating = false
    else
        local closeTween = tween(MainHolder, 0.16, {
            BackgroundTransparency = 1,
        }, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
        closeTween.Completed:Wait()
        if not isMenuOpen then
            MainHolder.Visible = false
        end
        isAnimating = false
    end
end

dockHideBtn.MouseButton1Click:Connect(function()
    toggleMenu()
end)

unloadMenu = function()
    if isScriptUnloaded then return end
    isScriptUnloaded = true
    if activeInlineCaptureCancel then
        pcall(activeInlineCaptureCancel)
        activeInlineCaptureCancel = nil
    end
    isRebindingInlineKey = false
    if _G._NovakActiveUnload then
        _G._NovakActiveUnload = nil
    end
    KillAllConfig.Enabled = false
    currentKillAllTarget = nil
    killAllMapOrigin = nil
    lastKillAllTpPos = nil
    katanaBlockerEnabled = false
    katanaBlockActive = false
    antiFlashEnabled = false
    antiSmokeEnabled = false
    pcall(function() ContextActionService:UnbindAction("NovakKatanaBlocker") end)

    pcall(function() RunService:UnbindFromRenderStep("NovakAimbot") end)
    pcall(function() RunService:UnbindFromRenderStep("NovakKillAll") end)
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
        if cleanupMeEngine then cleanupMeEngine() end
        if _G.NovakCleanupPearlSky then _G.NovakCleanupPearlSky() end
    end)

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

_G._NovakActiveUnload = unloadMenu

trackConnection(UserInputService.InputBegan:Connect(function(input)
    if isScriptUnloaded or isRebindingInlineKey or UserInputService:GetFocusedTextBox() then return end
    if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == ToggleKey then
        toggleMenu()
        return
    end
    if (KillAllConfig.IsMouse and input.UserInputType == KillAllConfig.Key) or (not KillAllConfig.IsMouse and input.KeyCode == KillAllConfig.Key) then
        if registeredToggles["Kill All (TP + Auto Head)"] then
            registeredToggles["Kill All (TP + Auto Head)"].Set(not registeredToggles["Kill All (TP + Auto Head)"].Get())
        end
    end
    if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode ~= Enum.KeyCode.Unknown then
        local pressedName = input.KeyCode.Name
        for _, featName in ipairs(featureKeybindOrder) do
            if featureKeybinds[featName] == pressedName and registeredToggles[featName] then
                registeredToggles[featName].Set(not registeredToggles[featName].Get())
            end
        end
    end
end))

showNotification("Novak V2.3 charge avec succes ! [Insert]", Theme.Accent)
