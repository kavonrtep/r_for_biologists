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

  local status = pandoc.utils.stringify(meta.status)
  local estimate = pandoc.utils.stringify(meta.minutes)
  local label
  if meta.module then
    local hours = math.floor(tonumber(estimate) / 30 + 0.5) / 2
    if hours == math.floor(hours) then hours = math.floor(hours) end
    label = "Module " .. tonumber(number) .. " · about " .. hours .. " hours in total, including a 90-minute class"
  else
    label = "Lesson " .. tonumber(number) .. " · about " .. estimate .. " min of reading and examples"
  end
  local details = pandoc.Div({pandoc.Para({pandoc.Str(label)})}, pandoc.Attr("", {"lc-time"}))
  local blocks = pandoc.List()
  -- A module illustration in assets/modules/ with the page's own name is shown beside the context.
  local stem = filename:gsub("%.qmd$", "")
  local site = pandoc.path.join({pandoc.path.directory(quarto.doc.input_file), "..", "assets", "modules", stem .. ".svg"})
  local picture = io.open(site, "r")
  if picture then
    picture:close()
    blocks:insert(pandoc.Div({pandoc.Plain({pandoc.Image({}, "../assets/modules/" .. stem .. ".svg", "")})},
      pandoc.Attr("", {"lc-illustration"})))
  end
  blocks:insert(details)
  -- Pages rewritten into the full module contract carry status "review" or "ready".
  if status == "draft" then
    local callout = quarto.Callout({
      type = "note",
      title = "First draft",
      content = pandoc.Blocks({pandoc.Para({
        pandoc.Str("This lesson is being expanded into a full module with a Concepts guide, more practice, and a case study. Its explanations are still short. For more detail on the same topics, read the "),
        pandoc.Link("original course lectures", "../reference/original-lessons.qmd"),
        pandoc.Str(". The "),
        pandoc.Link("course map", "../index.qmd#course-map"),
        pandoc.Str(" shows where this lesson fits in the new module order.")
      })})
    })
    blocks:insert(callout)
  end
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
    blocks:insert(pandoc.Div({pandoc.Para(links)}, pandoc.Attr("", {"lc-prereq"})))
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
