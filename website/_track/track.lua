-- The "Track" design. Loaded only by the `track` profile (_quarto-track.yml).
-- Adds the stylesheet and script to every web page and builds the tracks from
-- what the pages already contain:
--   home page      course map, module panels     course.yml + the module pages
--   module page    the week                      course.yml + .module-parts
--   Concepts guide its sections                  headings + [Write]{.level-w} labels
--   practice page  its exercises                 headings + the **Core** mark
-- Class slides are left as they are.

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

local function yaml(name) return pandoc.read("---\n" .. read_file(path.join({site, name})) .. "\n---\n", "markdown").meta end

-- ---- Course data ---------------------------------------------------------

local KIND = {setup = "Setup check", slides = "Slides", practice = "Practice", case = "Case study",
              models = "Mental models", assignment = "Assignment", talk = "Discussion",
              concepts = "Concepts guide", summary = "Summary"}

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

-- Title and parts of a module, in the page's own order, from its overview page.
local function overview(stem)
  local text = read_file(path.join({site, "lessons", stem .. ".qmd"}))
  local parts = {}
  for name, href, rest in text:gmatch("%*%*%d+ · %[([^%]]+)%]%(([^)]+)%)%*%*(.-)\n:::") do
    local target = href:match("^%.%./(.*)$") or ("lessons/" .. href)
    local lead = rest:match("\n%[([^\n]*)%]{%.part%-lead}") or ""
    parts[#parts + 1] = {name = name, href = target:gsub("%.qmd$", ".html"),
                               lead = pandoc.write(pandoc.read(lead, "markdown"), "html"):gsub("</?p>", ""):gsub("\n", " ")}
  end
  assert(#parts > 0, "Track design: no numbered parts in lessons/" .. stem .. ".qmd")
  local title = text:match('\ntitle: "?([^\n"]+)"?')
  return {stem = stem, title = title, parts = parts}
end

local function course()
  local data = yaml("_track/course.yml")
  local modules = {}
  for i, entry in ipairs(data.modules) do
    local stem = str(entry.stem)
    modules[i] = {n = i, stem = stem, short = str(entry.short), question = str(entry.question),
                  class = week(entry.class, 90, stem), after = week(entry.after, 120, stem)}
  end
  return modules, data.groups
end

-- ---- Navigation above the page title -------------------------------------

local function module_strip(modules, current)
  local out = {'<nav class="trk-strip" aria-label="Modules"><div class="trk-scroll"><div class="trk-line">'}
  for _, m in ipairs(modules) do
    out[#out + 1] = string.format('<a href="%slessons/%s.html" aria-label="Module %d, %s"%s>%d</a>',
      root, m.stem, m.n, esc(m.short), m.n == current and ' aria-current="page"' or "", m.n)
  end
  return table.concat(out) .. "</div></div></nav>"
end

local function part_tabs(info, label)
  local out = {string.format('<nav class="trk-tabs" aria-label="Parts of this module"><a class="trk-up" href="%slessons/%s.html">%s</a><span>',
    root, info.stem, esc(label))}
  local page = here:gsub("%.qmd$", ".html")
  for _, part in ipairs(info.parts) do
    local name = part.name:gsub(" guide$", "")
    out[#out + 1] = string.format('<a href="%s%s"%s>%s</a>', root, part.href,
      part.href == page and ' aria-current="page"' or "", esc(name))
  end
  return table.concat(out) .. "</span></nav>"
end

-- ---- Section and exercise tracks -----------------------------------------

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

local function count_words(block)
  local n = 0
  pandoc.walk_block(block, {Str = function() n = n + 1 end, Code = function() n = n + 1 end})
  return n
end

local function sections(doc, classify)
  local out, current = {}, nil
  for i, block in ipairs(doc.blocks) do
    if block.t == "Header" and block.level == 2 then
      local kind = classify(doc.blocks[i + 1])
      current = kind and {id = block.identifier, name = str(block), kind = kind, words = 0} or nil
      if current then out[#out + 1] = current end
    elseif current then
      current.words = current.words + count_words(block)
    end
  end
  return out
end

local function guide_track(doc)
  local list = sections(doc, level_of)
  if #list == 0 then return nil end
  local out = {'<nav class="trk-sections" aria-label="Sections of this guide" data-track="sections"><div class="trk-scroll"><div class="trk-line">'}
  for i, s in ipairs(list) do
    out[#out + 1] = string.format('<a class="is-%s" style="flex-grow:%d" href="#%s" data-name="%d. %s" data-note="%s" aria-label="%d. %s, %s">%d</a>',
      s.kind:lower(), math.max(s.words, 60), s.id, i, esc(s.name), s.kind, i, esc(s.name), s.kind, i)
  end
  out[#out + 1] = '</div></div><p class="trk-note"><span data-here></span><span class="trk-key">Tall: write it yourself. Short: read it. Outlined: know it exists.</span></p></nav>'
  return table.concat(out)
end

local function exercise_kind(block)
  if not (block and block.t == "Para") then return nil end
  local first = block.content[1]
  if first and first.t == "Strong" and str(first) == "Core" then return "core" end
  if first and first.t == "Emph" and str(first):match("^%a+ ·") then return "extra" end
  return nil
end

local function exercise_track(doc)
  local list = sections(doc, exercise_kind)
  if #list == 0 then return nil end
  local core = 0
  local out = {'<nav class="trk-sections trk-exercises" aria-label="Exercises on this page" data-track="exercises"><div class="trk-scroll"><div class="trk-line">'}
  for i, s in ipairs(list) do
    if s.kind == "core" then core = core + 1 end
    out[#out + 1] = string.format('<a class="is-%s" href="#%s" data-name="%d. %s" data-note="%s" aria-label="%d. %s, %s">%d</a>',
      s.kind, s.id, i, esc(s.name), s.kind, i, esc(s.name), s.kind, i)
  end
  out[#out + 1] = string.format('</div></div><p class="trk-note"><span data-here></span><span class="trk-key">Tall: core (%d). Short: extra. Filled: solved in this browser.</span></p></nav>', core)
  return table.concat(out)
end

-- ---- Module page: the week -----------------------------------------------

local function clock(minutes)
  if minutes < 60 then return minutes .. " min" end
  local hours, rest = minutes // 60, minutes % 60
  return rest == 0 and hours .. " h" or hours .. " h " .. rest .. " min"
end

local function week_track(m, card)
  local blocks = {{kind = "concepts", minutes = 60, first = true}}
  for _, b in ipairs(m.class) do blocks[#blocks + 1] = b end
  for _, b in ipairs(m.after) do blocks[#blocks + 1] = b end
  local out = {'<div class="trk-week" data-track="week"><div class="trk-scroll"><div class="trk-wide">',
    '<div class="trk-when"><span style="flex-grow:60"><b>Before class</b> 1 h</span><span style="flex-grow:90"><b>In class</b> 1.5 h</span><span style="flex-grow:120"><b>After class</b> 2 h at most</span></div><div class="trk-line">'}
  for _, b in ipairs(blocks) do
    if b.kind ~= "setup" and b.kind ~= "talk" then
      assert(card[KIND[b.kind]], "course.yml: " .. m.stem .. ".qmd has no part called " .. KIND[b.kind])
      out[#out + 1] = string.format('<a style="flex-grow:%d" href="#trk-part-%d"%s><b>%s</b><span>%s</span></a>',
        b.minutes, card[KIND[b.kind]], b.first and ' aria-current="true"' or "", KIND[b.kind], clock(b.minutes))
    else
      out[#out + 1] = string.format('<i style="flex-grow:%d" title="%s, %d min"></i>', b.minutes, KIND[b.kind], b.minutes)
    end
  end
  out[#out + 1] = '</div><svg class="trk-zoom" viewBox="0 0 1000 40" preserveAspectRatio="none" aria-hidden="true"><polygon points="0,4 220,4 1000,40 0,40"/></svg></div></div></div>'
  return table.concat(out)
end

-- Put the parts of the module, with their week, before the lesson context and
-- turn the cards into one panel. The cards stay in the page as they were.
local function hub(doc, m)
  local at, heading
  for i, block in ipairs(doc.blocks) do
    if block.t == "Div" and block.classes:includes("module-parts") then at = i break end
    if block.t == "Header" and block.level == 2 then heading = i end
  end
  if not at then return end
  local cards, n, card_of = doc.blocks[at], 0, {}
  cards.classes:insert("trk-parts")
  for _, card in ipairs(cards.content) do
    if card.t == "Div" then
      n = n + 1
      card.identifier = "trk-part-" .. n
      local name = str(card.content[1]):gsub("^%d+ · ", "")
      card_of[name] = n
      if n == 1 then card.classes:insert("is-on") end
      local rest = pandoc.List({table.unpack(card.content, 2)})
      card.content = pandoc.List({card.content[1], pandoc.Div(rest, pandoc.Attr("", {"trk-body"}))})
    end
  end
  local moved = pandoc.List()
  for i = heading or at, at do moved:insert(doc.blocks[i]) end
  for _ = heading or at, at do doc.blocks:remove(heading or at) end
  moved:insert(#moved, html(week_track(m, card_of)))
  -- The opening paragraph starts with the module's question in bold. Show the
  -- question alone under the title, and the rest of the paragraph after the panel.
  local first = doc.blocks[1]
  assert(first.t == "Para" and first.content[1].t == "Strong", "Track design: " .. m.stem .. ".qmd must open with its question in bold")
  local rest = pandoc.List({table.unpack(first.content, 2)})
  while rest[1] and (rest[1].t == "Space" or rest[1].t == "SoftBreak") do rest:remove(1) end
  doc.blocks[1] = pandoc.Div({pandoc.Para(first.content[1].content)}, pandoc.Attr("", {"trk-ask"}))
  if #rest > 0 then moved:insert(pandoc.Para(rest)) end
  for i, block in ipairs(moved) do doc.blocks:insert(1 + i, block) end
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
  local modules, groups = course()
  local out = {}
  local function add(text, ...) out[#out + 1] = select("#", ...) > 0 and string.format(text, ...) or text end
  add([[<div class="trk-home"><section class="trk-hero"><p class="trk-title">Turn a biological question into an analysis you can rerun</p><div>
<p>Twelve modules in R, from your first vector to genomic intervals, packages and Shiny. For biology students with little or no programming experience.</p>
<p class="trk-buttons"><a class="trk-button" href="#start-here">Start here</a> <a class="trk-button is-line" href="exercises/growth-vectors.html">Try R in your browser</a></p></div></section>
<section class="trk-map" id="course-map" data-track="course" aria-label="Course map"><div class="trk-scroll"><div class="trk-wide">
<div class="trk-row trk-weeks"><span>Week</span>]])
  for i = 1, 12 do add('<span>%d</span>', i) end
  add('<span>Final</span></div><div class="trk-row trk-groups"><span></span>')
  for _, g in ipairs(groups) do add('<span style="grid-column:span %d">%s</span>', tonumber(str(g.span)), esc(str(g.name))) end
  add('</div><div class="trk-row trk-line trk-modules"><b>Modules</b>')
  for _, m in ipairs(modules) do
    add('<a href="#module-%d"%s><b>%d</b><span>%s</span></a>', m.n, m.n == 1 and ' aria-current="true"' or "", m.n, esc(m.short))
  end
  add('</div><svg class="trk-zoom" viewBox="0 0 1000 40" preserveAspectRatio="none" aria-hidden="true"><polygon points="112,4 175,4 1000,40 0,40"/></svg></div></div><div class="trk-panels">')
  for _, m in ipairs(modules) do
    local info = overview(m.stem)
    local p = {}
    for _, item in ipairs(info.parts) do p[item.name] = item end
    local function part(name) return string.format('<a href="%s">%s</a>', p[name].href, esc(name)) end
    local models = p["Mental models"] and part("Mental models") .. ", then the " or ""
    add('<div class="trk-panel%s" id="module-%d"><div><h2 class="unlisted">Module %d: %s</h2><p class="trk-question">%s</p><p><a class="trk-button" href="lessons/%s.html">Open module %d</a></p></div><dl><dt>Before class</dt><dd>%s, about an hour</dd><dt>In class</dt><dd>%s: %s</dd><dt>After class</dt><dd>%s%s: %s</dd><dt>Any time</dt><dd>%s, %s, %s</dd></dl></div>',
      m.n == 1 and " is-on" or "", m.n, m.n, esc(info.title), esc(m.question), m.stem, m.n,
      part("Concepts guide"), part("Case study"), p["Case study"].lead, models, part("Assignment"), p["Assignment"].lead,
      part("Practice"), part("Summary"), part("Slides"))
  end
  add([[</div><div class="trk-scroll"><div class="trk-wide"><div class="trk-row trk-capstone"><b>Capstone</b><span style="grid-column:span 5"></span><a href="capstone/index.html" style="grid-column:span 8" aria-label="The capstone project, weeks 6 to 12 and the final session"><span>Write the spec</span><span></span><span>Agree the scope</span><span></span><span></span><span>Classmate reruns it</span><span></span><span>Defense</span></a></div></div></div>
<div class="trk-extra" id="extension-modules-for-self-study"><b>Self-study</b>]])
  for _, e in ipairs({{"e1-rna-seq", "DESeq2"}, {"e2-phylogenetics", "Phylogenetic trees"}, {"e3-genomic-visualization", "Genome tracks"},
                      {"e4-git-collaboration", "GitHub collaboration"}, {"e10-single-cell", "Single-cell RNA-seq"}}) do
    add('<a href="lessons/%s.html">%s</a>', e[1], e[2])
  end
  add([[<span>Planned: targets, purrr, how R works, large data, advanced Shiny</span></div></section>
<section class="trk-start" id="start-here"><div><h2>Your first steps</h2><p>Plan about 3 hours of your own work each week, plus 20 hours for the capstone.</p>
<p>All twelve modules are written and checked, and are still being reviewed. The course has not yet been taught in this form. Your instructor will tell you each week which module and assignment to do, and confirms the assessment rules before the course starts.</p></div>
<ol><li>Read <a href="start-here.html">how the course works</a>. Ten minutes.</li><li><a href="setup/index.html#ai-service">Register for the course AI service</a>. Do this early: approval can take several days.</li><li><a href="exercises/growth-vectors.html">Try R in your browser</a>. Nothing to install.</li><li><a href="setup/index.html">Connect Positron to the course server</a>. About 20 minutes.</li><li>Start <a href="lessons/01-r-fundamentals.html">module 1</a>.</li></ol></section>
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

-- "Module 9" or "Extension E1" from a file stem, and the core module's number.
local function label_of(stem)
  local number = tonumber(stem:match("^(%d%d)%-"))
  if number then return "Module " .. number, number end
  return "Extension " .. stem:match("^(e%d+)%-"):upper()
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

  local above = {}
  local stem = here:match("^lessons/([^/]+)%.qmd$")
  local folder = here:match("^lessons/([^/]+)/[^/]+%.qmd$")
  local owner = folder or practice_owner(doc)

  if stem and stem:match("^%d%d%-") then
    local modules = course()
    local _, number = label_of(stem)
    above[1] = module_strip(modules, number)
    assert(modules[number] and modules[number].stem == stem, "course.yml: module " .. number .. " is not " .. stem)
    hub(doc, modules[number])
  elseif owner then
    local info = overview(owner)
    above[1] = part_tabs(info, label_of(owner) .. ": " .. info.title)
    above[2] = folder and here:match("/concepts%.qmd$") and guide_track(doc) or (not folder and exercise_track(doc)) or nil
  end
  if #above > 0 then
    doc.blocks:insert(1, html('<div class="trk-above">' .. table.concat(above) .. "</div>"))
  end
  return doc
end
