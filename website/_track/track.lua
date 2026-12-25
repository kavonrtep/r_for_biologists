-- The "Track" design. Loaded only by the `track` profile (_quarto-track.yml).
-- Adds the stylesheet and script to every web page and builds the navigation
-- from what the pages already contain:
--   every module page    module strip, part tabs, compact bar, previous/next
--                        course.yml + the numbered part cards of the module page
--   module overview      the week as linked blocks, the parts grouped by when
--   long part pages      "Section 3 of 18" and a Sections menu, from ## headings
--                        (Concepts: [Write]{.level-w} labels; Practice: **Core**)
--   home page            course map whose tiles open the modules
--   project, reference   a breadcrumb to the menu page
-- Class slides are left as they are. Every piece of navigation is an ordinary
-- link; track.js only adds the reading position and the solved marks.

local path = pandoc.path
local str = pandoc.utils.stringify

local function read_file(name)
  local file = assert(io.open(name, "r"), "Track design: cannot read " .. name)
  local text = file:read("*a")
  file:close()
  return (text:gsub("\r\n", "\n"))
end

local function esc(text)
  return (text:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"):gsub('"', "&quot;"))
end

local function html(text) return pandoc.RawBlock("html", text) end

local site = quarto.project.directory
local here = path.make_relative(quarto.doc.input_file, site):gsub("\\", "/")
local root = here:gsub("[^/]+$", ""):gsub("[^/]+/", "../")
local page = here:gsub("%.qmd$", ".html")

local function yaml(name) return pandoc.read("---\n" .. read_file(path.join({site, name})) .. "\n---\n", "markdown").meta end

-- ---- Course data ---------------------------------------------------------

local KIND = {setup = "Setup check", slides = "Slides", practice = "Practice", case = "Case study",
              models = "Mental models", assignment = "Assignment", talk = "Discussion",
              concepts = "Concepts", summary = "Summary"}

local function week(text, total, stem)
  local blocks, sum = {}, 0
  for kind, minutes in str(text):gmatch("(%a+) (%d+)") do
    assert(KIND[kind], "course.yml: unknown kind " .. kind .. " in " .. stem)
    blocks[#blocks + 1] = {kind = kind, minutes = tonumber(minutes)}
    sum = sum + tonumber(minutes)
  end
  assert(sum == total, "course.yml: " .. stem .. " adds up to " .. sum .. " minutes, not " .. total)
  return blocks
end

local function inline_html(markdown)
  return (pandoc.write(pandoc.read(markdown, "markdown"), "html"):gsub("</?p>", ""):gsub("\n", " "))
end

-- Title and parts of a module, in the page's own order, from its overview page.
local overviews = {}
local function overview(stem)
  if overviews[stem] then return overviews[stem] end
  local text = read_file(path.join({site, "lessons", stem .. ".qmd"}))
  local parts = {}
  for name, href, rest in text:gmatch("%*%*%d+ · %[([^%]]+)%]%(([^)]+)%)%*%*(.-)\n:::") do
    local target = href:match("^%.%./(.*)$") or ("lessons/" .. href)
    local lead = rest:match("\n%[([^\n]*)%]{%.part%-lead}") or ""
    parts[#parts + 1] = {name = name, href = target:gsub("%.qmd$", ".html"), lead = inline_html(lead)}
  end
  assert(#parts > 0, "Track design: no numbered parts in lessons/" .. stem .. ".qmd")
  local title = text:match('\ntitle: "?([^\n"]+)"?')
  overviews[stem] = {stem = stem, title = title, parts = parts}
  return overviews[stem]
end

local course_data
local function course()
  if course_data then return table.unpack(course_data) end
  local data = yaml("_track/course.yml")
  local modules, extensions = {}, {}
  for i, entry in ipairs(data.modules) do
    local stem = str(entry.stem)
    modules[i] = {n = i, stem = stem, tile = tostring(i), label = "Module " .. i, short = str(entry.short),
                  question = str(entry.question), class = week(entry.class, 90, stem), after = week(entry.after, 120, stem)}
  end
  for i, entry in ipairs(data.extensions) do
    local tile = str(entry.tile)
    extensions[i] = {stem = str(entry.stem), tile = tile, label = tile, short = str(entry.short), extension = true}
  end
  course_data = {modules, data.groups, extensions}
  return modules, data.groups, extensions
end

-- "Module 1 · R, objects and vectors" or "E1 · Differential expression with DESeq2".
local function full_name(m) return m.label .. " · " .. overview(m.stem).title end

local function hub_href(m) return root .. "lessons/" .. m.stem .. ".html" end

-- The module (core or extension) that a file stem belongs to.
local function module_of(stem)
  local modules, _, extensions = course()
  for _, m in ipairs(modules) do if m.stem == stem then return m end end
  for _, m in ipairs(extensions) do if m.stem == stem then return m end end
end

-- ---- The shared header -----------------------------------------------------

local CAPSTONE = {
  {name = "Overview", href = "capstone/index.html"},
  {name = "Capstone briefs", href = "projects/capstones.html"},
}

-- Twelve module tiles, then the extensions and the capstone after a gap.
local function module_strip(current)
  local modules, _, extensions = course()
  local out = {'<nav class="trk-strip" aria-label="Modules"><div class="trk-scroll"><div class="trk-line">'}
  local function tile(m, class)
    local name = full_name(m) .. (m.extension and " (self-study)" or "")
    out[#out + 1] = string.format('<a class="%s" href="%s" aria-label="%s" title="%s"%s>%s</a>', class, hub_href(m),
      esc(name), esc(name), m == current and ' aria-current="page"' or "", esc(m.tile))
  end
  for _, m in ipairs(modules) do tile(m, "is-core") end
  out[#out + 1] = '<span class="trk-gap" aria-hidden="true">Self-study</span>'
  for _, m in ipairs(extensions) do tile(m, "is-ext") end
  out[#out + 1] = string.format('<a class="is-cap" href="%scapstone/index.html" title="The capstone project"%s>Capstone</a>',
    root, current == "capstone" and ' aria-current="page"' or "")
  return table.concat(out) .. "</div></div></nav>"
end

-- The tabs of one module: Overview, then its parts in the page's order.
local function tabs_of(m)
  local list = {{name = "Overview", href = "lessons/" .. m.stem .. ".html"}}
  for _, part in ipairs(overview(m.stem).parts) do list[#list + 1] = {name = part.name, href = part.href} end
  return list
end

local function tab_links(list)
  local out = {}
  for _, t in ipairs(list) do
    out[#out + 1] = string.format('<a href="%s%s"%s>%s</a>', root, t.href, t.href == page and ' aria-current="page"' or "", esc(t.name))
  end
  return table.concat(out)
end

-- "All modules": every module with its parts, so that a student can go from
-- module 4 Practice to module 2 Concepts in one step. The current module is open.
local function all_modules(current)
  local modules, _, extensions = course()
  local out = {}
  local function block(name, list, open)
    out[#out + 1] = string.format('<details class="trk-mod"%s><summary>%s</summary><div>%s</div></details>',
      open and " open" or "", esc(name), tab_links(list))
  end
  out[#out + 1] = '<div class="trk-all-group"><b>Modules</b>'
  for _, m in ipairs(modules) do block(m.n .. " · " .. overview(m.stem).title, tabs_of(m), m == current) end
  out[#out + 1] = '</div><div class="trk-all-group"><b>Self-study</b>'
  for _, m in ipairs(extensions) do block(m.tile .. " · " .. overview(m.stem).title, tabs_of(m), m == current) end
  out[#out + 1] = '</div><div class="trk-all-group"><b>Capstone</b>'
  block("The capstone project", CAPSTONE, current == "capstone")
  out[#out + 1] = string.format('<a class="trk-all-index" href="%slessons/index.html">Table of all modules</a></div>', root)
  return table.concat(out)
end

local function current_name(list)
  for _, t in ipairs(list) do if t.href == page then return t.name end end
end

-- ---- Sections of long pages --------------------------------------------------

local LEVEL = {["level-w"] = "Write", ["level-r"] = "Read", ["level-a"] = "Aware"}

local function level_of(block)
  local found
  if block and (block.t == "Para" or block.t == "Plain") then
    pandoc.walk_block(block, {Span = function(span)
      for class, name in pairs(LEVEL) do if span.classes:includes(class) then found = found or name end end
    end})
  end
  return found
end

local function exercise_kind(block)
  if not (block and block.t == "Para") then return nil end
  local first = block.content[1]
  if first and first.t == "Strong" and str(first) == "Core" then return "Core" end
  if first and first.t == "Emph" then
    local label = str(first)
    if label:match("^Investigate") or label:match("graded") or label:match("Ungraded") then return "Investigate" end
    if label:match("^%a+ ·") then return "Extra" end
  end
  return nil
end

local function sections(doc, classify)
  local out = {}
  for i, block in ipairs(doc.blocks) do
    if block.t == "Header" and block.level == 2 and block.identifier ~= "" then
      local kind = classify(doc.blocks[i + 1])
      if kind then out[#out + 1] = {id = block.identifier, name = str(block), kind = kind ~= true and kind or nil} end
    end
  end
  return out
end

-- The header row that stays on screen while reading: the module and its part
-- tabs, on long pages "Section 3 of 18: name" with a progress line and a
-- Sections menu (for screens without "On this page"), and "All modules".
-- On narrow screens the tabs become two menus: the module and the part.
local function header_row(o)
  local doc, list, noun, track = o.doc
  if o.overview_page then
    list = {}
  elseif o.practice then
    list, noun, track = sections(doc, exercise_kind), "Exercise", "exercises"
  elseif here:match("/concepts%.qmd$") then
    list, noun, track = sections(doc, level_of), "Section", "sections"
  else
    list, noun, track = sections(doc, function() return true end), "Section", "sections"
    if #list < 4 then list = {} end
  end
  local part = current_name(o.tabs) or "Overview"
  local out = {string.format('<div class="trk-compact%s" data-page="%s" data-label="%s"><div class="trk-compact-line">',
    #list > 0 and " has-sections" or "", page, esc(o.label .. " · " .. part))}
  out[#out + 1] = string.format('<nav class="trk-tabs" aria-label="Parts of %s"><a class="trk-up" href="%s" title="%s" aria-label="%s">%s</a><div class="trk-scroll"><span>%s</span></div></nav>',
    esc(o.label), o.up, esc(o.label), esc(o.label), esc(o.short), tab_links(o.tabs))
  out[#out + 1] = string.format('<details class="trk-pop trk-all"><summary aria-label="All modules (now %s)"><span class="trk-wide-only">All modules</span><span class="trk-narrow-only">%s</span></summary><div class="trk-panel">%s</div></details>',
    esc(o.label), esc(o.short), all_modules(o.current))
  out[#out + 1] = string.format('<details class="trk-pop trk-partmenu"><summary aria-label="Parts of %s (now %s)">%s</summary><div class="trk-panel">%s</div></details>',
    esc(o.label), esc(part), esc(part), tab_links(o.tabs))
  if #list > 0 then
    local core, open = 0, 0
    for _, s in ipairs(list) do
      if s.kind == "Core" then core = core + 1 elseif s.kind == "Investigate" then open = open + 1 end
    end
    local graded = #list - open
    local count = graded .. " " .. noun:lower() .. (graded == 1 and "" or "s") .. (core > 0 and (", " .. core .. " of them core") or "") ..
      (open == 1 and ", and an investigation" or open > 1 and (", and " .. open .. " investigations") or "")
    out[#out + 1] = string.format('<span class="trk-here" data-noun="%s" data-count="%d" data-track="%s" aria-live="polite">%s</span>',
      noun, #list, track, esc(count))
    out[#out + 1] = string.format('<details class="trk-pop trk-menu"><summary>%ss</summary><ol class="trk-panel">', noun)
    for _, s in ipairs(list) do
      local tag = s.kind and string.format(' <span class="trk-tag is-%s">%s</span>', s.kind:lower(), s.kind) or ""
      out[#out + 1] = string.format('<li><a href="#%s"%s>%s</a>%s</li>', s.id,
        s.kind and (' data-kind="' .. s.kind:lower() .. '"') or "", esc(s.name), tag)
    end
    out[#out + 1] = "</ol></details>"
  end
  out[#out + 1] = "</div>"
  if #list > 0 then out[#out + 1] = '<div class="trk-bar" aria-hidden="true"><i></i></div>' end
  return table.concat(out) .. "</div>"
end

-- ---- Capstone milestones -----------------------------------------------------

local milestone_data
local function milestones()
  if milestone_data then return table.unpack(milestone_data) end
  local data = yaml("_track/course.yml")
  local list, total = {}, 0
  for _, e in ipairs(data.capstone) do
    local w = {week = tonumber(str(e.week)), hours = tonumber(str(e.hours)), evidence = e.evidence, who = e.who, remind = e.remind}
    assert(w.week and w.hours and e.evidence and e.who and e.remind, "course.yml: incomplete capstone milestone")
    total = total + w.hours
    list[#list + 1] = w
  end
  assert(total == 20, "course.yml: the capstone milestones add up to " .. total .. " hours, not 20")
  milestone_data = {list, data.capstone_final}
  return list, data.capstone_final
end

-- Inline Markdown from course.yml as HTML, with links written from the site root.
local function meta_html(inlines)
  local span = pandoc.walk_inline(pandoc.Span(inlines), {Link = function(link)
    if not link.target:match("^%a+:") and not link.target:match("^#") then
      link.target = root .. (link.target:gsub("%.qmd", ".html"))
    end
    return link
  end})
  return (pandoc.write(pandoc.Pandoc({pandoc.Plain({span})}), "html"):gsub("\n", " "))
end

local function milestone_table()
  local list, final = milestones()
  local out = {'<table class="table trk-milestones"><thead><tr><th scope="col">Week</th><th scope="col">Hours</th>' ..
    '<th scope="col">Evidence pushed before the next class</th><th scope="col">Who looks at it</th></tr></thead><tbody>'}
  for _, w in ipairs(list) do
    out[#out + 1] = string.format('<tr id="week-%d"><th scope="row">%d</th><td>%d</td><td>%s</td><td>%s</td></tr>',
      w.week, w.week, w.hours, meta_html(w.evidence), meta_html(w.who))
  end
  out[#out + 1] = string.format('<tr id="final-session"><th scope="row">Final session</th><td></td><td>%s</td><td>%s</td></tr></tbody></table>',
    meta_html(final.evidence), meta_html(final.who))
  return table.concat(out)
end

-- "Capstone this week" on the module page and the summary of modules 6-12.
local function capstone_box(m)
  if not m or m.extension or not m.n then return nil end
  for _, w in ipairs((milestones())) do
    if w.week == m.n then
      return string.format('<div class="trk-capstone-week" role="note" aria-label="Capstone this week"><p><b>Capstone this week</b> · %d h, on top of the module</p><p>%s</p>' ..
        '<p><a href="%scapstone/index.html#week-%d">Week %d milestone in detail</a></p></div>',
        w.hours, meta_html(w.remind), root, w.week, w.week)
    end
  end
end

-- ---- Class and after-class links ----------------------------------------------
-- "Next" follows the reading order without the slides. The class and after-class
-- order of the week differs; these lines above the pager point to it.

local function part_href(m, name)
  for _, t in ipairs(tabs_of(m)) do if t.name == name then return root .. t.href end end
end

local function minutes_of(blocks, kind)
  for _, b in ipairs(blocks or {}) do if b.kind == kind then return b.minutes end end
end

local function context_line(m)
  if not m or m.extension then return nil end
  local week_plan = string.format('<a href="%slessons/%s.html#your-week">week plan</a>', root, m.stem)
  local slides, practice, models = part_href(m, "Slides"), part_href(m, "Practice"), part_href(m, "Mental models")
  if here:match("/concepts%.qmd$") and slides then
    return string.format('<p class="trk-context"><b>In class</b> you work through the <a href="%s">slides</a> of this module, which are also good for revision. The order of the class is in the %s.</p>', slides, week_plan)
  end
  local after = minutes_of(m.after, "practice")
  if here:match("/case%-study%.qmd$") and practice and after then
    return string.format('<p class="trk-context"><b>After class</b>, first <a href="%s">finish the core practice</a> (%d min), then go on to Mental models.</p>', practice, after)
  end
  if here:match("^exercises/") and models and after then
    return string.format('<p class="trk-context"><b>Finished the core exercises after class?</b> Go on to <a href="%s">Mental models</a>. The order of the week is in the %s.</p>', models, week_plan)
  end
  if here:match("/summary%.qmd$") then
    return string.format('<p class="trk-context">Done with this module? Check the <a href="%slessons/%s.html#week-checklist">checklist for the week</a>.</p>', root, m.stem)
  end
end

-- ---- Checklist for the week ---------------------------------------------------
-- The rows of the week from course.yml, with stable ids (module/phase/kind, a
-- number added when a kind repeats in a phase). track.js adds the checkboxes;
-- without it the list is the plain linked plan.

local PHASE = {before = "Before class", class = "In class", after = "After class", revision = "For revision"}

local function week_rows(m)
  local plan = string.format("%slessons/%s.html#your-week", root, m.stem)
  local function target(kind)
    if kind == "setup" or kind == "talk" then return plan end
    return part_href(m, KIND[kind]) or plan
  end
  local rows = {{id = "before/concepts", phase = "before", kind = "concepts", minutes = 60, href = part_href(m, "Concepts")}}
  for _, phase in ipairs({"class", "after"}) do
    local seen = {}
    for _, b in ipairs(m[phase]) do
      seen[b.kind] = (seen[b.kind] or 0) + 1
      local id = phase .. "/" .. b.kind .. (seen[b.kind] > 1 and ("-" .. seen[b.kind]) or "")
      rows[#rows + 1] = {id = id, phase = phase, kind = b.kind, minutes = b.minutes, href = target(b.kind)}
    end
  end
  rows[#rows + 1] = {id = "revision/summary", phase = "revision", kind = "summary", href = part_href(m, "Summary")}
  return rows
end

local function checklist(m)
  local out = {string.format('<details class="trk-checklist" id="week-checklist" data-module="%s"><summary>Checklist for the week <span class="trk-check-count"></span></summary><ol>', m.stem)}
  for _, r in ipairs(week_rows(m)) do
    local name = KIND[r.kind]
    if r.kind == "practice" and r.phase == "after" then name = "Finish the core practice"
    elseif r.kind == "practice" then name = "Start the core practice"
    elseif r.kind == "assignment" and r.phase == "class" then name = "Start the assignment"
    elseif r.kind == "talk" then name = "Closing discussion" end
    out[#out + 1] = string.format('<li data-task="%s/%s"%s><span class="trk-phase">%s</span> <a href="%s">%s</a>%s</li>',
      m.stem, r.id, r.minutes and "" or ' data-optional="true"', PHASE[r.phase], r.href, esc(name),
      r.minutes and string.format(' <span class="trk-min">%d min</span>', r.minutes) or "")
  end
  return table.concat(out) .. "</ol></details>"
end

-- Pages that "Continue reading" may return to, with their names, as JSON.
local function reading_pages()
  local modules, _, extensions = course()
  local items = {}
  local function add_module(m)
    for _, t in ipairs(tabs_of(m)) do
      if t.name ~= "Slides" then
        items[#items + 1] = string.format('"%s":{"label":"%s","module":"%s"}', t.href,
          ((full_name(m) .. " · " .. t.name):gsub('\\', '\\\\'):gsub('"', '\\"')), "lessons/" .. m.stem .. ".html")
      end
    end
  end
  for _, m in ipairs(modules) do add_module(m) end
  for _, m in ipairs(extensions) do add_module(m) end
  return "{" .. table.concat(items, ",") .. "}"
end

-- ---- Previous and next -------------------------------------------------------

-- The reading order of a module: Overview and its parts, without the slides,
-- which are a reveal.js page with no links of their own.
local function chain_of(m)
  local out = {}
  for _, t in ipairs(tabs_of(m)) do if t.name ~= "Slides" then out[#out + 1] = t end end
  return out
end

local function pager(prev, next)
  if not prev and not next then return nil end
  local function link(t, rel, word)
    if not t then return "<span></span>" end
    return string.format('<a class="trk-%s" href="%s%s" rel="%s"><span class="trk-dir">%s</span> <span class="trk-target">%s</span></a>',
      rel, root, t.href, rel, word, esc(t.name))
  end
  return html('<nav class="trk-pager" aria-label="Previous and next page">' .. link(prev, "prev", "Previous") ..
    link(next, "next", "Next") .. "</nav>")
end

local function module_pager(m)
  local modules = course()
  local chain = chain_of(m)
  local at
  for i, t in ipairs(chain) do if t.href == page then at = i end end
  if not at then return nil end
  local prev, next = chain[at - 1], chain[at + 1]
  if not m.extension then
    if at == 1 then
      local before = modules[m.n - 1]
      if before then
        local last = chain_of(before)
        prev = {href = last[#last].href, name = before.label .. " · " .. last[#last].name}
      else
        prev = {href = "start-here.html", name = "Start here"}
      end
    end
    if at == #chain then
      local after = modules[m.n + 1]
      next = after and {href = "lessons/" .. after.stem .. ".html", name = full_name(after)}
        or {href = "capstone/index.html", name = "The capstone project"}
    end
  end
  return pager(prev, next)
end

-- ---- Module overview: the week and the parts ---------------------------------

local function clock(minutes)
  if minutes < 60 then return minutes .. " min" end
  local hours, rest = minutes // 60, minutes % 60
  return rest == 0 and hours .. " h" or hours .. " h " .. rest .. " min"
end

local WHEN = {before = "Before class", ["in"] = "In class", after = "After class"}

local function week_track(m, href_of)
  local blocks = {{kind = "concepts", minutes = 60, when = "before"}}
  for _, b in ipairs(m.class) do blocks[#blocks + 1] = {kind = b.kind, minutes = b.minutes, when = "in"} end
  for _, b in ipairs(m.after) do blocks[#blocks + 1] = {kind = b.kind, minutes = b.minutes, when = "after"} end
  local out = {'<div class="trk-week"><div class="trk-scroll"><div class="trk-wide">',
    '<div class="trk-when"><span style="flex-grow:60"><b>Before class</b> 1 h</span><span style="flex-grow:90"><b>In class</b> 1.5 h</span><span style="flex-grow:120"><b>After class</b> 2 h at most</span></div><div class="trk-line">'}
  for _, b in ipairs(blocks) do
    if b.kind ~= "setup" and b.kind ~= "talk" then
      local href = assert(href_of[KIND[b.kind]], "course.yml: " .. m.stem .. ".qmd has no part called " .. KIND[b.kind])
      out[#out + 1] = string.format('<a style="flex-grow:%d" href="%s%s" aria-label="%s, %s, %s"><b>%s</b><span>%s</span></a>',
        b.minutes, root, href, KIND[b.kind], WHEN[b.when]:lower(), clock(b.minutes), KIND[b.kind], clock(b.minutes))
    else
      out[#out + 1] = string.format('<i style="flex-grow:%d" title="%s, %d min"></i>', b.minutes, KIND[b.kind], b.minutes)
    end
  end
  out[#out + 1] = "</div></div></div></div>"
  return table.concat(out)
end

-- Which group of the part list a card belongs to, from its first [tag]{.part-tag}.
local GROUPS = {"Before class", "In class", "After class", "Self-study", "Optional", "For revision"}
local function group_of(card)
  local tag
  pandoc.walk_block(pandoc.Div(card.content), {Span = function(span)
    if not tag and span.classes:includes("part-tag") then tag = str(span) end
  end})
  tag = tag or ""
  if tag:match("^Before") then return "Before class" end
  if tag:match("^In class") then return "In class" end
  if tag:match("^After") or tag:match("^Starts in class") then return "After class" end
  if tag:match("^Self") then return "Self-study" end
  if tag:match("^Optional") then return "Optional" end
  return "For revision"
end

-- Turn the numbered cards into one list of parts, grouped by when they are
-- done, under the week; fold the "Your week" table into "Week plan in detail".
local function hub(doc, m)
  local at, heading
  for i, block in ipairs(doc.blocks) do
    if block.t == "Div" and block.classes:includes("module-parts") then at = i break end
    if block.t == "Header" and block.level == 2 then heading = i end
  end
  if not at then return end
  local cards, href_of, groups = doc.blocks[at], {}, {}
  for _, part in ipairs(overview(m.stem).parts) do href_of[part.name] = part.href end
  for _, card in ipairs(cards.content) do
    if card.t == "Div" then
      local name = group_of(card)
      groups[name] = groups[name] or pandoc.List()
      -- Drop the "1 · " before the title: the list is in order already.
      local first = card.content[1]
      if first.t == "Para" or first.t == "Plain" then
        local inl = first.content[1] and first.content[1].t == "Strong" and first.content[1].content
        if inl and inl[1] and inl[1].t == "Str" and inl[1].text:match("^%d+$") then
          for _ = 1, 4 do if inl[1] and inl[1].t ~= "Link" then inl:remove(1) end end
        end
      end
      -- The group title says "Before class": keep only what the tag adds to it.
      local done = false
      card = pandoc.walk_block(card, {Inlines = function(inl)
        for i, x in ipairs(inl) do
          if not done and x.t == "Span" and x.classes:includes("part-tag") then
            done = true
            if str(x) == name then
              inl:remove(i)
              if inl[i] and (inl[i].t == "Space" or inl[i].t == "SoftBreak") then inl:remove(i) end
            end
            return inl
          end
        end
      end})
      card.content = card.content:filter(function(b)
        return not ((b.t == "Para" or b.t == "Plain") and #b.content == 0)
      end)
      card.classes:insert("trk-card")
      groups[name]:insert(card)
    end
  end
  local list = pandoc.List()
  for _, name in ipairs(GROUPS) do
    if groups[name] then
      list:insert(pandoc.Div({pandoc.Div({pandoc.Plain({pandoc.Str(name)})}, pandoc.Attr("", {"trk-group-name"})),
        pandoc.Div(groups[name], pandoc.Attr("", {"trk-group-cards"}))}, pandoc.Attr("", {"trk-group"})))
    end
  end
  doc.blocks[at] = pandoc.Div(list, pandoc.Attr("", {"module-parts", "trk-parts"}))

  local moved = pandoc.List()
  for i = heading or at, at do moved:insert(doc.blocks[i]) end
  for _ = heading or at, at do doc.blocks:remove(heading or at) end
  if not m.extension then
    moved:insert(#moved, html(week_track(m, href_of)))
    moved:insert(#moved, html(checklist(m)))
    local cap = capstone_box(m)
    if cap then moved:insert(#moved, html(cap)) end
  end
  -- The opening paragraph starts with the module's question in bold. Show the
  -- question alone under the title, and the rest of the paragraph after the parts.
  local first = doc.blocks[1]
  assert(first.t == "Para" and first.content[1].t == "Strong", "Track design: " .. m.stem .. ".qmd must open with its question in bold")
  local rest = pandoc.List({table.unpack(first.content, 2)})
  while rest[1] and (rest[1].t == "Space" or rest[1].t == "SoftBreak") do rest:remove(1) end
  doc.blocks[1] = pandoc.Div({pandoc.Para(first.content[1].content)}, pandoc.Attr("", {"trk-ask"}))
  if #rest > 0 then moved:insert(pandoc.Para(rest)) end
  for i, block in ipairs(moved) do doc.blocks:insert(1 + i, block) end

  -- "Your week" has instructions found nowhere else: keep it, folded.
  for i, block in ipairs(doc.blocks) do
    if block.t == "Header" and block.level == 2 and block.identifier == "your-week" then
      local j = i + 1
      while doc.blocks[j] and not (doc.blocks[j].t == "Header" and doc.blocks[j].level <= 2) do j = j + 1 end
      local inner = pandoc.List()
      for _ = i + 1, j - 1 do inner:insert(table.remove(doc.blocks, i + 1)) end
      doc.blocks[i] = html('<details class="trk-plan" id="your-week"><summary>Week plan in detail</summary>')
      for k, b in ipairs(inner) do table.insert(doc.blocks, i + k, b) end
      table.insert(doc.blocks, i + #inner + 1, html("</details>"))
      break
    end
  end
end

-- ---- Home page -----------------------------------------------------------

local function skew_figure()
  local points, x, y, last = {}, {}, {}, 0
  for line in read_file(path.join({site, "..", "data-raw", "front-page", "data", "ecoli_gc_skew.csv"})):gmatch("[^\n]+") do
    local px, py = line:match("^(%d+),([-%d.e]+)$")
    if px then x[#x + 1], y[#y + 1] = tonumber(px), tonumber(py) end
  end
  last = x[#x]
  local low, high = 1, 1
  for i = 1, #x do
    if y[i] < y[low] then low = i end
    if y[i] > y[high] then high = i end
  end
  local span = y[high] - y[low]
  local function X(i) return x[i] / last * 1168 end
  local function Y(v) return 24 + (y[high] - v) / span * 156 end
  for i = 1, #x do points[i] = string.format("%.1f,%.1f", X(i), Y(y[i])) end
  local function mark(i, label, anchor, dx, dy)
    return string.format('<circle cx="%.1f" cy="%.1f" r="8"/><text x="%.1f" y="%.1f" text-anchor="%s">%s, %.2f Mb</text>',
      X(i), Y(y[i]), X(i) + dx, Y(y[i]) + dy, anchor, label, x[i] / 1e6)
  end
  return string.format('<svg class="trk-skew" viewBox="0 0 1168 214" role="img" aria-label="Cumulative GC skew along the E. coli chromosome; its turning points mark the terminus and the origin of replication"><line x1="0" x2="1168" y1="%.1f" y2="%.1f"/><polyline points="%s"/>%s%s</svg>',
    Y(0), Y(0), table.concat(points, " "), mark(high, "terminus", "start", 18, 0), mark(low, "origin of replication", "end", -18, 26))
end

local function home(doc)
  local modules, groups, extensions = course()
  local out = {}
  local function add(text, ...) out[#out + 1] = select("#", ...) > 0 and string.format(text, ...) or text end
  add([[<div class="trk-home"><section class="trk-hero"><p class="trk-title">Turn a biological question into an analysis you can rerun</p><div>
<p>Twelve modules in R, from your first vector to genomic intervals, packages and Shiny. For biology students with little or no programming experience.</p>
<p class="trk-buttons"><a class="trk-button" href="#start-here">First steps</a> <a class="trk-button is-line" href="exercises/growth-vectors.html">Try R in your browser</a></p></div></section>
]])
  add('%s', '<section class="trk-resume" hidden aria-label="Continue reading" data-pages="' .. esc(reading_pages()) .. '"></section>')
  add([[<section class="trk-map" id="course-map" aria-label="Course map"><div class="trk-scroll"><div class="trk-wide">
<div class="trk-row trk-weeks"><span>Week</span>]])
  for i = 1, 12 do add('<span>%d</span>', i) end
  add('<span>Final</span></div><div class="trk-row trk-groups"><span></span>')
  for _, g in ipairs(groups) do add('<span style="grid-column:span %d">%s</span>', tonumber(str(g.span)), esc(str(g.name))) end
  add('</div><div class="trk-row trk-line trk-modules"><b>Modules</b>')
  for _, m in ipairs(modules) do
    add('<a href="lessons/%s.html" aria-label="%s" title="%s"><b>%d</b><span>%s</span></a>',
      m.stem, esc(full_name(m)), esc(full_name(m) .. ": " .. m.question), m.n, esc(m.short))
  end
  add([[</div></div></div><div class="trk-scroll"><div class="trk-wide is-cap"><div class="trk-row trk-capstone"><b>Capstone <small>weeks 6–12</small></b><span style="grid-column:span 5"></span><a href="capstone/index.html" style="grid-column:span 8" aria-label="The capstone project, weeks 6 to 12 and the final session"><span>Write the spec</span><span></span><span>Agree the scope</span><span></span><span></span><span>Classmate reruns it</span><span></span><span>Defense</span></a></div></div></div>
<div class="trk-extra" id="extension-modules-for-self-study"><b>Self-study</b>]])
  for _, e in ipairs(extensions) do
    add('<a href="lessons/%s.html" aria-label="%s (self-study)"><b>%s</b> %s</a>', e.stem, esc(full_name(e)), e.tile, esc(e.short))
  end
  add([[<span>E5–E9 are planned and not yet available: targets, purrr, how R works, large data, advanced Shiny. The extensions keep the numbers of the plan, so E10 follows E4.</span></div></section>
<section class="trk-start" id="start-here"><div><h2>Your first steps</h2><p>Plan about 3 hours of your own work each week, plus 20 hours for the capstone.</p>
<p>All twelve modules are written and checked, and are still being reviewed. The course has not yet been taught in this form. Your instructor will tell you each week which module and assignment to do, and confirms the assessment rules before the course starts.</p></div>
<ol><li>Read <a href="start-here.html">how the course works</a>. Ten minutes.</li><li><a href="exercises/growth-vectors.html">Try R in your browser</a>. Nothing to install, no account.</li><li><a href="setup/index.html#ai-service">Register for the course AI service</a>. Do this early: approval can take several days.</li><li>At the first class you get a server key: <a href="setup/index.html">connect Positron to the course server</a>. About 20 minutes. Your assignment folders are already there.</li><li>Start <a href="lessons/01-r-fundamentals.html">module 1</a>.</li></ol></section>
<section class="trk-figure"><h2>Count two letters, find where a genome starts copying</h2><p>Cumulative GC skew along the <i>E. coli</i> chromosome. Its turning points fall on the terminus and origin of replication, with no annotation at all.</p>]])
  add("%s", skew_figure())
  add('<pre>ggplot(skew, aes(position_bp / 1e6, cumulative_skew)) +\n  geom_line()</pre></section></div>')
  -- Keep the figure gallery and the projects section of index.qmd as they are.
  local kept, keep = pandoc.List({html(table.concat(out, "\n"))}), false
  for _, block in ipairs(doc.blocks) do
    if block.t == "Header" and block.level == 2 then
      keep = block.identifier == "why-r" or block.identifier == "projects-you-will-build"
    end
    if keep then kept:insert(block) end
  end
  assert(#kept > 3, "Track design: index.qmd lost its #why-r or #projects-you-will-build section")
  doc.blocks = kept
end

-- ---- One entry point -----------------------------------------------------

local function practice_owner(doc)
  local id = doc.meta.exercise_id and doc.meta.lesson_id and str(doc.meta.lesson_id)
  if not id then return nil end
  for _, name in ipairs(pandoc.system.list_directory(path.join({site, "lessons"}))) do
    local stem = name:match("^(.+)%.qmd$")
    if stem and stem ~= "index" and read_file(path.join({site, "lessons", name})):match("\nlesson_id: ([%w-]+)") == id then
      return stem
    end
  end
end

-- Pages under a menu item that are in no sidebar: a breadcrumb to the menu page.
local MENU = {projects = "Project library", reference = "Reference", setup = "Setup", assessment = "Assessment"}

local function crumbs(doc)
  local folder, name = here:match("^([%w-]+)/([%w-]+)%.qmd$")
  if not folder or not MENU[folder] or name == "index" then return nil end
  return html(string.format('<nav class="trk-crumbs" aria-label="Breadcrumb" data-menu="%s/index.html"><a href="%s%s/index.html">%s</a> <span aria-hidden="true">›</span> <span aria-current="page">%s</span></nav>',
    folder, root, folder, MENU[folder], esc(str(doc.meta.title or name))))
end

-- Course assignments whose starter is projects/<name>.qmd (named in the table at
-- the top of the assignment page), so that a downloaded starter leads back to them.
local function assignments_using(name)
  local modules, _, extensions = course()
  local out, list = {}, {}
  for _, m in ipairs(modules) do list[#list + 1] = m end
  for _, m in ipairs(extensions) do list[#list + 1] = m end
  for _, m in ipairs(list) do
    local file = io.open(path.join({site, "lessons", m.stem, "assignment.qmd"}), "r")
    if file then
      local text = file:read("*a")
      file:close()
      local head = text:match("^(.-)\n## ") or text
      if head:find("projects/" .. name .. ".qmd", 1, true) then
        out[#out + 1] = {m = m, repo = head:match("repository `([%w%-]+)`")}
      end
    end
  end
  return out
end

local function course_use(name)
  local uses = assignments_using(name)
  if #uses == 0 then return nil end
  local items = {}
  for _, u in ipairs(uses) do
    local where = u.repo and string.format(": your copy is already on the course server as <code>~/%s</code>. Work there and hand in with <code>git push</code>", u.repo) or ""
    items[#items + 1] = string.format('the <a href="%slessons/%s/assignment.html">%s assignment</a>%s', root, u.m.stem, esc(u.m.label), where)
  end
  return html('<div class="trk-course-use"><p><b>Taking the course?</b> This starter is ' .. table.concat(items, "; it is also ") ..
    '.</p><p><b>Practising on your own?</b> Download the ZIP below and open the extracted folder on your computer. That copy is for practice and has no hand-in.</p></div>')
end

function Pandoc(doc)
  if not quarto.doc.is_format("html:js") or quarto.doc.is_format("revealjs") then return nil end
  -- course.css is the last stylesheet in the head, so track.css is linked at
  -- the start of the body, where its equal rules win without !important.
  quarto.doc.add_html_dependency({name = "track-design", version = "1.0.0",
    resources = {{name = "track.css", path = "track.css"}}, scripts = {{path = "track.js", afterBody = true}}})
  quarto.doc.include_text("before-body",
    '<link rel="stylesheet" href="' .. root .. 'site_libs/quarto-contrib/track-design-1.0.0/track.css">')

  if here == "index.qmd" then home(doc) return doc end

  local stem = here:match("^lessons/([^/]+)%.qmd$")
  local folder = here:match("^lessons/([^/]+)/[^/]+%.qmd$")
  local practice = not folder and practice_owner(doc)
  local m = module_of(stem or folder or practice or "")
  local above, below

  if m then
    local list = tabs_of(m)
    local name = full_name(m)
    above = module_strip(m) .. header_row({label = name, short = m.tile .. " · " .. m.short, up = hub_href(m), tabs = list,
      current = m, doc = doc, practice = practice, overview_page = stem ~= nil})
    if stem then
      hub(doc, m)
      doc.meta.title = pandoc.Inlines(name)
    end
    below = module_pager(m)
    local context = context_line(m)
    if context then below = html(context .. (below and below.text or "")) end
    if here:match("/summary%.qmd$") then
      local cap = capstone_box(m)
      if cap then below = html(cap .. (below and below.text or "")) end
    end
  elseif here == "lessons/index.qmd" then
    above = module_strip(nil)
  elseif here == "capstone/index.qmd" or here == "projects/capstones.qmd" then
    if here == "capstone/index.qmd" then
      doc.blocks = doc.blocks:walk({Div = function(div)
        if div.identifier == "milestone-table" then return html(milestone_table()) end
      end})
    end
    above = module_strip("capstone") .. header_row({label = "Capstone", short = "Capstone", up = root .. "capstone/index.html",
      tabs = CAPSTONE, current = "capstone", doc = doc})
    local first = here == "capstone/index.qmd"
    below = pager(not first and {href = CAPSTONE[1].href, name = "The capstone project"} or nil, first and CAPSTONE[2] or nil)
  else
    local crumb = crumbs(doc)
    local project = here:match("^projects/([%w-]+)%.qmd$")
    local use = project and project ~= "index" and course_use(project)
    if use then doc.blocks:insert(1, use) end
    if crumb then doc.blocks:insert(1, crumb) end
  end
  if above then doc.blocks:insert(1, html('<div class="trk-above">' .. above .. "</div>")) end
  if below then doc.blocks:insert(below) end
  return doc
end
