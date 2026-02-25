local config = require("vimclash.config")

local M = {}

function M.post(path, body, token)
  local url = config.supabase_url .. path

  local cmd = {
    "curl",
    "-s",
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

  local result = vim.fn.system(cmd)

  local ok, decoded = pcall(vim.fn.json_decode, result)
  if ok then
    return decoded
  else
    return nil
  end
end

return M