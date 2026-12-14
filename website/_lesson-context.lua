-- Add the learning context from lesson front matter.
local function lesson_targets()
  local directory = pandoc.path.directory(quarto.doc.input_file)
  local targets = {}
  for _, name in ipairs(pandoc.system.list_directory(directory)) do
    if name:match("^%d%d%-.+%.qmd$") then
      local file = assert(io.open(pandoc.path.join({directory, name}), "r"))
      local header = file:read("*a"):match("^%-%-%-\r?\n(.-)\r?\n%-%-%-")
      file:close()
      local meta = pandoc.read("---\n" .. assert(header, "Missing metadata in " .. name) .. "\n---\n", "markdown").meta
      targets[pandoc.utils.stringify(meta.lesson_id)] = {title = meta.title, href = name}
    end
  end
  return targets
end

function Pandoc(doc)
  local meta = doc.meta
  local filename = pandoc.path.filename(quarto.doc.input_file)
  local number = filename:match("^(%d%d)%-.+%.qmd$")
  if not (number and meta.lesson_id and meta.prerequisites and meta.objectives) then
    return doc
  end

  local status = pandoc.utils.stringify(meta.status):gsub("^%l", string.upper)
  local estimate = pandoc.utils.stringify(meta.minutes)
  local details = pandoc.Para({pandoc.Str(
    "Module " .. tonumber(number) .. " · " .. status .. " · " .. estimate .. " min activity estimate"
  )})
  local blocks = pandoc.List({details})
  if #meta.prerequisites > 0 then
    local targets = lesson_targets()
    local links = pandoc.List({pandoc.Str("Before this lesson, review"), pandoc.Space()})
    for i, prerequisite in ipairs(meta.prerequisites) do
      local id = pandoc.utils.stringify(prerequisite)
      local target = assert(targets[id], "Unknown prerequisite " .. id .. " in " .. filename)
      if i > 1 then links:extend({pandoc.Str(","), pandoc.Space()}) end
      links:insert(pandoc.Link(target.title, target.href))
    end
    links:insert(pandoc.Str("."))
    blocks:insert(pandoc.Para(links))
  end
  blocks:insert(pandoc.Header(2, "Learning objectives", pandoc.Attr("learning-objectives")))
  local objectives = pandoc.List()
  for _, objective in ipairs(meta.objectives) do
    objectives:insert({pandoc.Plain(objective)})
  end
  blocks:insert(pandoc.BulletList(objectives))
  doc.blocks:insert(math.min(2, #doc.blocks + 1), pandoc.Div(blocks, pandoc.Attr("lesson-context")))
  return doc
end
