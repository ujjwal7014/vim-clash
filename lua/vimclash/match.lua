local api = require("vimclash.api")
local auth = require("vimclash.auth")

local M = {}

-- Seed RNG once per session to avoid streaky sequences
math.randomseed(os.time())

local function generate_room_code()
  -- Avoid visually confusing characters
  local chars = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
  local code = ""

  for _ = 1, 6 do
    local rand = math.random(#chars)
    code = code .. chars:sub(rand, rand)
  end

  return code
end

function M.create_match()
  local token = auth.get_token()

  if not token then
    print("You must login first")
    return
  end

  local user_id = auth.get_user_id()

  if not user_id then
    print("Could not determine user id")
    return
  end

  local max_retries = 3
  local attempt = 0

  while attempt < max_retries do
    local room_code = generate_room_code()

    local body = vim.fn.json_encode({
      room_code = room_code,
      status = "waiting",
      host_id = user_id,
    })

    local result = api.request(
      "POST",
      "/rest/v1/matches?select=*",
      body,
      token
    )

    if not result then
      print("Match creation failed")
      return
    end

    -- Success path: PostgREST returns an array of inserted rows
    if result[1] ~= nil then
      print("Match created successfully!")
      print("Room code:", room_code)
      return room_code
    end

    -- Error path: Supabase returns an object with message/details on failure
    local message = result.message or result.error or ""
    local details = result.details or ""
    local combined = (tostring(message) .. " " .. tostring(details)):lower()

    if combined:find("duplicate") then
      attempt = attempt + 1
    else
      print("Match creation failed")
      print(vim.inspect(result))
      return
    end
  end

  print("Failed to generate a unique room code after 3 tries.")
end

function M.join_match(room_code)
  if not room_code or room_code == "" then
    print("Usage: :VimClashJoin <CODE>")
    return
  end

  local token = auth.get_token()

  if not token then
    print("You must login first")
    return
  end

  local user_id = auth.get_user_id()

  if not user_id then
    print("Could not determine user id")
    return
  end

  local body = vim.fn.json_encode({
    guest_id = user_id,
    status = "active",
  })

  local path = "/rest/v1/matches?room_code=eq." .. room_code .. "&select=*"

  local result = api.request("PATCH", path, body, token)

  if not result or result[1] == nil then
    print("Could not join room. Is the code correct?")
    return
  end

  print("Joined Room: " .. room_code .. ". Preparing workspace...")
  if M.setup_battleground then
    M.setup_battleground(room_code)
  end
end

return M