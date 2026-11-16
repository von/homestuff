-- 'hello" handler for my http server
--

local hello = function(myserver, httpMethod, requestPath, requestHeaders, requestBody)
  local IndexPage = {
    {'!DOCTYPE html', false},
    {'html', lang='en-US', {
        {'head', {
            {'meta', charset='utf-8', false},
            {'title', 'Hello World!'}
        }},

        {'body', {
            {'h1', class='any',
                'Hello World'
            },
            {'p', 'Lorem ipsum dolor sit amet, consetetur sadipscing elitr, sed diam nonumy eirmod tempor invidunt ut labore et dolore magna aliquyam erat, sed diam voluptua. At vero eos et accusam et justo duo dolores et ea rebum. Stet clita kasd gubergren, no sea takimata sanctus est Lorem ipsum dolor sit amet.'}
        }},
    }}
  }
  return myserver:translate(IndexPage, indent), 200, {["Content-Type"] = "text/html"}
end

return hello
