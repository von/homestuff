-- 'index' (/) handler for my http server
--
-- Currently lists all the internal handlers

local function internalHandlerList(myserver)
  local list = {}
  for k,v in pairs(myserver.handlers) do
    table.insert(list,
      {'li', {
        {'a', href=k, k}
      }}
    )
  end
  return list
end

local function handlerList(myserver)
  local list = {}
  for k,v in pairs(myserver:handlerList()) do
    table.insert(list,
      {'li', {
        {'a', href=v, v}
      }}
    )
  end
  if #list == 0 then
    return {{'li', 'No services available'}}
  end
  return list
end

local index = function(myserver, httpMethod, requestPath, requestHeaders, requestBody)
  local page = {
    {'!DOCTYPE html', false},
    {'html', lang='en-US', {
        {'head', {
            {'meta', charset='utf-8', false},
            {'title', 'Hello World!'}
        }},
        {'body', {
            {'h1', "Services"},
            {'ul', handlerList(myserver)}
          }}
        }
    }}

  return myserver:translate(page, true), 200, {["Content-Type"] = "text/html"}
end

return index
