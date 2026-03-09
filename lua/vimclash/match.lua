local api = require("vimclash.api")
local auth = require("vimclash.auth")

local M = {}

local function generate_room_code()
  local chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
  local code = ""

  for i = 1,6 do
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
  
    local room_code = generate_room_code()
  
    local body = vim.fn.json_encode({
        room_code = room_code,
        status = "waiting",
        host_id = auth.get_user_id()
    })

    local result = api.request(
      "POST",
      "/rest/v1/matches?select=*",
      body,
      token
    )
  
    if not result then
      print("Insert failed")
      return
    end
  
    print("Match created!")
    print("Room code: " .. room_code)
end

function M.join_match(room_code)
    local token = auth.get_token()
  
    if not token then
      print("You must login first")
      return
    end
  
    local path = "/rest/v1/matches?room_code=eq." .. room_code
  
    local match = api.request("GET", path, nil, token)
  
    if not match or #match == 0 then
      print("Room not found")
      return
    end
  
    local match_id = match[1].id
  
    local body = vim.fn.json_encode({
      status = "active"
    })
  
    local update_path = "/rest/v1/matches?id=eq." .. match_id
  
    local result = api.request("PATCH", update_path, body, token)
  
    if result then
      print("Joined match!")
      print("Game starting...")
    else
      print("Failed to join match")
    end
end
return M