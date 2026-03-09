local config = require("vimclash.config")

local M = {}

function M.post(path, body, token)
  local url = config.supabase_url .. path

  local cmd = {
    "curl",
    "-sS",                    -- silent but show errors
    "-X", "POST",
    "-H", "apikey: " .. config.anon_key,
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
      "-H", "Content-Type: application/json",
    }
  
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
  
    if vim.v.shell_error ~= 0 then
      print("Curl failed:", result)
      return nil
    end
  
    local ok, decoded = pcall(vim.fn.json_decode, result)
    if ok then
      return decoded
    end
  
    print("JSON decode failed:", result)
    return nil
end

return M