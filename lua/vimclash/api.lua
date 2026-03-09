local config = require("vimclash.config")

local M = {}

function M.post(path, body, token)
  local url = config.supabase_url .. path

  local cmd = {
    "curl",
    "-sS",                    -- silent but show errors
    "-X", "POST",
    "-H", "apikey: " .. config.anon_key,
    "-H", "Accept: application/json",
    "-H", "Content-Type: application/json",
    "-d", body,
    url
  }

  if token then
    table.insert(cmd, "-H")
    table.insert(cmd, "Authorization: Bearer " .. token)
  end

  -- run curl
  local result = vim.fn.system(cmd)

  -- check curl exit status
  if vim.v.shell_error ~= 0 then
    print("Curl failed with exit code:", vim.v.shell_error)
    print(result)
    return nil
  end

  -- decode JSON
  local ok, decoded = pcall(vim.fn.json_decode, result)
  if not ok then
    print("Failed to decode JSON:")
    print(result)
    return nil
  end

  return decoded
end

function M.request(method, path, body, token)
    local url = config.supabase_url .. path
  
    local cmd = {
      "curl",
      "-sS",
      "-X", method,
      "-H", "apikey: " .. config.anon_key,
      "-H", "Accept: application/json",
      "-H", "Content-Type: application/json",
    }

    -- PostgREST returns empty bodies unless requested
    if method == "POST" or method == "PATCH" or method == "PUT" then
      table.insert(cmd, "-H")
      table.insert(cmd, "Prefer: return=representation")
    end
  
    if token then
      table.insert(cmd, "-H")
      table.insert(cmd, "Authorization: Bearer " .. token)
    end
  
    if body then
      table.insert(cmd, "-d")
      table.insert(cmd, body)
    end
  
    table.insert(cmd, url)
  
    local result = vim.fn.system(cmd)
    local exit_code = vim.v.shell_error
  
    -- Debug output
    print("----- API DEBUG -----")
    print("URL:", url)
    print("Method:", method)
    print("Exit code:", exit_code)
    print("Response:")
    print(result)
    print("---------------------")
  
    if exit_code ~= 0 then
      print("Curl execution failed")
      return nil
    end

    -- Some endpoints (or Prefer behavior) may return empty bodies (e.g. 204)
    if result == nil or tostring(result):match("^%s*$") then
      return {}
    end

    local ok, decoded = pcall(vim.fn.json_decode, result)

    if not ok then
      print("JSON decode failed")
      return nil
    end

    return decoded
  end

return M