-- Wrapper around hs.httpserver that provide dispath of incoming requests.

-- TODO: Handle favicon request for a nicer UI

-- Module module
local MyHTTPServer = {}

-- Set up logger for module
MyHTTPServer.log = hs.logger.new("MyHTTPServer", "info")

function MyHTTPServer:debug(enable)
  if enable then
    self.log.setLogLevel('debug')
    self.log.d("Debugging enabled")
  else
    self.log.d("Disabling debugging")
    self.log.setLogLevel('info')
  end
end

--
-- Provide front for lua_to_html:translate()
-- https://github.com/carlosmpv/lua_to_html
-- Install via luarocks:
-- https://luarocks.org/modules/umfigurante/lua_to_html
MyHTTPServer.lua_to_html = require('lua_to_html')

function MyHTTPServer:translate(table, indent)
  return self.lua_to_html:translate(table, indent)
end

--
-- Utility functions
--

-- Split given path into components
-- E.g. "/foo/bar" -> {"foo", "bar"}
function MyHTTPServer.splitpath(path)
  local components = {}
  -- Convert iterator to array
  for c in string.gmatch(path, "([^/\\\\]+)") do
    table.insert(components, c)
  end
  return components
end

-- Return a 404 Not Found
function MyHTTPServer.notfound()
  return "Not Found", 404, {}
end

-- Return an internal error
function MyHTTPServer.internalError()
  return "Internal Server Error", 500, {}
end

-- Redirect to a new url (302)
function MyHTTPServer.temporaryRedirect(newurl)
  return "Redirection", 302, {["Location"] = newurl}
end


-- Handler functions
-- These are called wrapped by pcall()

-- Return our favicon
function MyHTTPServer:favicon()
  local faviconpath = self.serverPath .. "/favicon.ico"
  local ip = io.open(faviconpath, "rb")
  local data = ip:read("*all")
  return data, 200, {["Content-Type"] = "image/ico"}
end


-- Map first component of path to handler function
-- Key is first component of the requestPath
-- Value is function to handle request. The function will receive the same
-- arguments as serverCallback()
MyHTTPServer.handlers = {
  -- Handle requests for favicon
  ["favicon.ico"] = MyHTTPServer.favicon
}

-- Path to server files
-- Functions with a ".lua" extensions should return a function that will be
-- called in the same manner as a callback.
MyHTTPServer.serverPath = hs.configdir .. "/httpd"

-- Return list of handlers in serverPath
function MyHTTPServer:handlerList()
  local handlers = {}
  for file in hs.fs.dir(self.serverPath) do
    if hs.fs.attributes(file, "mode") == "directory" then
      self.log.df("Skipping directory: %s", file)
    elseif file == "index" or file == "index.lua" then
      self.log.d("Skipping index")
    elseif file:sub(-4, -4) == "." then
      -- File has an extension, if supported strip it and pass on basename
      local ext = file:sub(-3)
      if ext == "lua" then
        -- Strip ".lua" extension
        local basename = file:sub(1,-5)
        self.log.df("Adding lua handler: %s", basename)
        table.insert(handlers, basename)
      else
        -- Unsupported extension, ignore
        self.log.df("Skipping unsupported extension: %s (%s)", file, ext)
      end
    else
      self.log.df("Adding handler: %s", file)
      table.insert(handlers, file)
    end
  end
  return handlers
end

-- Define a callback function to handle incoming requests
-- Returns:
--  - A string containing the body of the response
--  - An integer containing the response code (e.g. 200 for a successful request)
--  - A table containing additional HTTP headers to set
--    (or an empty table, {}, if no extra headers are required)
function MyHTTPServer:serverCallback(httpMethod, requestPath, requestHeaders, requestBody)
  self.log.d("Received request: " .. httpMethod .. " " .. requestPath)

  local components = self.splitpath(requestPath)

  local command = nil
  if #components == 0 then
    -- Access to root is mapped to "index"
    command = "index"
  else
    command = components[1]
  end

  self.log.d("Finding handler for  " .. command)

  local handler = self.handlers[command]
  if handler then
    self.log.d("Found handler function")
  else
    local handlerfile = self.serverPath .. "/" .. command .. ".lua"
    self.log.df("Checking for %s", handlerfile)
    local attr, err = hs.fs.attributes(handlerfile)
    if not attr then
      return self.notfound()
    end
    self.log.df("Loading handler from %s", handlerfile)
    local result, value = xpcall(dofile, debug.traceback, handlerfile)
    if not result then
      self.log.ef("Error parsing %s: %s", handlerfile, value)
      return self.internalError()
    end

    self.log.df("Loaded handler from %s", handlerfile)
    handler = value
  end

  if handler == nil then
    self.log.d("No handler found.")
    return self.notfound()
  end

  local result, body, code, headers = xpcall(
    handler, debug.traceback,
    self, httpMethod, requestPath, requestHeaders, requestBody)
  if not result then
    self.log.ef("Error running handler for %s: %s", command, body)
    return self.internalError()
  end

  self.log.df("Returning code %d", code)
  return body, code, headers
end

MyHTTPServer.server = hs.httpserver.new()

MyHTTPServer.server:setPort(8080)
MyHTTPServer.server:setInterface("localhost")
-- Call callback as method
MyHTTPServer.server:setCallback(hs.fnutils.partial(MyHTTPServer.serverCallback, MyHTTPServer))

-- Add a handler for a given command (initial path component)
-- path should be a string with the componeent
-- handler must be a function that accepts the following arguments:
--  - The MyHTTPServer instance
--  - A string containing the type of request (i.e. GET/POST/DELETE/etc)
--  - A string containing the path element of the request (e.g. /index.html)
--  - A table containing the request headers
--  - A string containing the raw contents of the request body,
--    or the empty string if no body is included in the request.
--
-- The callback must return three values:
--  - A string containing the body of the response
--  - An integer containing the response code (e.g. 200 for a successful request)
--  - A table containing additional HTTP headers to set
--    (or an empty table, {}, if no extra headers are required)
function MyHTTPServer:addHandler(path, handler)
  self.handlers[path] = handler
end

function MyHTTPServer:start()
  self.log.d("Starting server")
  self.server:start()
end

function MyHTTPServer:stop()
  self.log.d("Stopping server")
  self.server:stop()
end

return MyHTTPServer
