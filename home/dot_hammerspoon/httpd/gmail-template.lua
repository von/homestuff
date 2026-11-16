-- email-template.lua
--
-- Display list of email templates and allow opening each in Gmail.

local email = hs.loadSpoon("Email")
local gmail = email.GMail()

-- Return a unordered list of links to email templates
-- Links will open in a new tab (target="_blank")
local function templateList(myserver, requestPath)
  local list = {}
  for k,v in pairs(gmail:templateList()) do
    table.insert(list,
      {'li', {
          {'a', href=requestPath .. "/" .. v.text, target="_blank", v.text}
      }}
    )
  end
  return list
end

local index = function(myserver, httpMethod, requestPath, requestHeaders, requestBody)
  local components = myserver.splitpath(requestPath)

  local page

  if #components == 1 then
    -- No template given, provide list of templates
    page = {
      {'!DOCTYPE html', false},
      {'html', lang='en-US', {
          {'head', {
              {'meta', charset='utf-8', false},
              {'title', 'GMail Templates'}
          }},
          {'body', {
              {'h1', "Templates"},
              {'ul', templateList(myserver, requestPath)}
            }}
          }
      }}
    return myserver:translate(page, true), 200, {["Content-Type"] = "text/html"}
  else
    -- Template given, compose given template
    local template = components[2]
    myserver.log.df("Mail template: %s", template)
    -- Security check for any fishy characters in template name
    if template:find("[/\\]") then
      myserver.log.ef(
        "Fishy character detected in template name: %s",
        template)
      return myserver.internalError()
    end
    local templateFile = gmail:templateToPath(template)
    if not templateFile then
      -- XXX Something more graceful here
      return myserver:internalError()
    end
    local msg = email.Message.fromFile(templateFile)
    local url = gmail:msgToUrl(msg)
    return myserver.temporaryRedirect(url)
  end
end

return index
