-- Configuration for my http server
--
local myserver = require("MyHTTPServer")

local root = function(myserver, httpMethod, requestPath, requestHeaders, requestBody)
  local IndexPage = {
    {'!DOCTYPE html', false},
    {'html', lang='en-US', {
        {'head', {
            {'meta', charset='utf-8', false},
            {'title', 'Root!'}
        }},

        {'body', {
            {'h1', class='any',
                'Root'
            },
            {'p', 'You have reached ROOT'}
        }},
    }}
  }
  return myserver:translate(IndexPage, indent), 200, {["Content-Type"] = "text/html"}
end

myserver:debug(true)
myserver:start()
