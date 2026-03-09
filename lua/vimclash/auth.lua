local api = require("vimclash.api")

local M = {}

local session_path = vim.fn.expand("~/.vimclash/session.json")

local function save_session(data)
  vim.fn.mkdir(vim.fn.expand("~/.vimclash"), "p")
  local file = io.open(session_path, "w")
  file:write(vim.fn.json_encode(data))
  file:close()
end

local function load_session()
  local file = io.open(session_path, "r")
  if not file then return nil end
  local content = file:read("*a")
  file:close()
  return vim.fn.json_decode(content)
end

function M.signup(email, password)
  print("Creating account...")

  local body = vim.fn.json_encode({
    email = email,
    password = password
  })

  local result = api.post("/auth/v1/signup", body)

  if result and result.access_token then
    save_session(result)
    print("Signup successful 🚀")
  else
    print("Signup failed ❌")
    print(vim.inspect(result))
  end
end

function M.login(email, password)
  print("Logging in...")

  local body = vim.fn.json_encode({
    email = email,
    password = password
  })

  local result = api.post("/auth/v1/token?grant_type=password", body)

  if not result then
    print("Result is nil")
    return
  end

  print("Result received")

  if result.access_token then
    save_session(result)
    print("Login successful ✅")
  else
    print("Login failed ❌")
    print(vim.inspect(result))
  end
end

function M.get_token()
  local session = load_session()
  if session then
    return session.access_token
  end
  return nil
end

function M.get_user_id()
  local session = load_session()
  if session and session.user then
    return session.user.id
  end
  return nil
end

return M