-- CES Beamer: turns plain Markdown divs into the boxes defined in ces-header.tex.
--
--   ::: {.key}                                  key idea box
--   ::: {.activity minutes="20" title="..."}    "YOUR TURN" header + content
--   ::: {.big}                                  large bold statement
--   ::: {.center}                               centred content
--   ::: {.small}  (also .tiny .footnotesize .large)   smaller / larger text
--   ![caption](missing.jpg)                     grey placeholder until the file exists
--   R chunk charts                              page width minus 0.5cm per side
--
-- Title and closing slides are filled from YAML: author (name, email, affiliations),
-- logo, event, funding, speaker-notes: true (notes on a second screen), closing: {takeaway, message, website, orcid, paper, slides}
-- (or closing: true).

local function raw(s) return pandoc.RawBlock('latex', s) end

-- markdown string (from an attribute) -> LaTeX
local function md2latex(s)
  if not s or s == '' then return '' end
  return (pandoc.write(pandoc.read(s, 'markdown'), 'latex'):gsub('%s+$', ''))
end

local function wrap(before, blocks, after)
  local out = pandoc.List({ raw(before) })
  out:extend(blocks)
  out:insert(raw(after))
  return out
end

local sizes = { tiny = true, scriptsize = true, footnotesize = true, small = true, large = true, Large = true }

function Div(el)
  if not (FORMAT:match('beamer') or FORMAT:match('latex')) then return nil end
  local c = el.classes
  if c:includes('key') then
    return wrap('\\begin{ceskey}', el.content, '\\end{ceskey}')
  elseif c:includes('activity') then
    local head = '\\cesactivityhead{' .. (el.attributes.minutes or '') .. '}{' .. md2latex(el.attributes.title) .. '}'
    return wrap(head, el.content, '')
  elseif c:includes('big') then
    return wrap('\\begin{cesbig}', el.content, '\\end{cesbig}')
  elseif c:includes('center') then
    return wrap('\\begin{center}', el.content, '\\end{center}')
  else
    for _, cls in ipairs(c) do
      if sizes[cls] then
        return wrap('\\begingroup\\' .. cls, el.content, '\\par\\endgroup')
      end
    end
  end
end

local function exists(path)
  local f = io.open(path, 'r')
  if f then f:close() return true end
  return false
end

-- "50%" -> 0.5\linewidth; "4cm" stays; nothing -> 0.6\linewidth
local function latex_width(w)
  if not w then return '0.6\\linewidth' end
  local pct = w:match('^([%d%.]+)%%$')
  if pct then return tostring(tonumber(pct) / 100) .. '\\linewidth' end
  return w
end

function Image(img)
  if not FORMAT:match('beamer') then return nil end
  -- R/knitr charts: wider than the text, page width minus 0.5cm per side
  -- (inside columns, where \linewidth < \textwidth, they just fill the column)
  if img.src:match('_files/figure%-') and not img.attributes.width then
    local inc = '\\includegraphics[width=%s]{' .. img.src .. '}'
    return pandoc.RawInline('latex', '\\ifdim\\linewidth<\\textwidth ' .. inc:format('\\linewidth')
      .. '\\else\\makebox[\\linewidth][c]{' .. inc:format('\\dimexpr\\paperwidth-1cm\\relax') .. '}\\fi')
  end
  if img.src:match('^https?://') or exists(img.src) then return nil end
  return pandoc.RawInline('latex', '\\cesplaceholder{' .. latex_width(img.attributes.width) .. '}{' .. img.src .. '}')
end

-- ---- title page and closing slide -------------------------------

local stringify = pandoc.utils.stringify

local function trim(s) return (s:gsub('%s+$', '')) end

-- metadata value -> LaTeX (keeps Markdown formatting, escapes special characters)
local function to_latex(v)
  local t = pandoc.utils.type(v)
  local blocks
  if t == 'Inlines' then blocks = { pandoc.Plain(v) }
  elseif t == 'Blocks' then blocks = v
  else blocks = { pandoc.Plain(pandoc.Inlines(stringify(v))) } end
  return trim(pandoc.write(pandoc.Pandoc(blocks), 'latex'))
end

local function href(url, label)
  return trim(pandoc.write(pandoc.Pandoc({ pandoc.Plain({ pandoc.Link(label, url) }) }), 'latex'))
end

-- "ces.uw.edu.pl" or "https://..." -> clickable link showing the address without https://
local function weblink(v)
  local s = stringify(v)
  local url = s:match('^%a[%w+.-]*:') and s or ('https://' .. s)
  return href(url, (s:gsub('^https?://', '')))
end

-- authors stacked, numbered by affiliation (first appearance order); email for the first author only
local function author_block(by_author, email_latex)
  local affnum, afflist, lines = {}, {}, {}
  local nums_per_author = {}
  for i, a in ipairs(by_author) do
    local nums = {}
    for _, af in ipairs(a.affiliations or {}) do
      local an = stringify(af.name or af)
      if an ~= '' then
        if not affnum[an] then afflist[#afflist + 1] = an; affnum[an] = #afflist end
        nums[#nums + 1] = tostring(affnum[an])
      end
    end
    nums_per_author[i] = nums
  end
  local numbered = #afflist > 1   -- a single shared affiliation needs no numbers
  for i, a in ipairs(by_author) do
    local name = a.name and a.name.literal or a.name or a
    local line = '\\textbf{' .. to_latex(name) .. '}'
    if numbered and #nums_per_author[i] > 0 then
      line = line .. '\\textsuperscript{' .. table.concat(nums_per_author[i], ',') .. '}'
    end
    if i == 1 and email_latex then line = line .. '\\cesauthoremail{' .. email_latex .. '}' end
    lines[#lines + 1] = line
  end
  local affs = {}
  for k, an in ipairs(afflist) do
    affs[#affs + 1] = (numbered and ('\\textsuperscript{' .. k .. '}\\,') or '') .. to_latex(an)
  end
  return table.concat(lines, '\\\\'), table.concat(affs, '\\\\')
end

function Pandoc(doc)
  if not FORMAT:match('beamer') then return nil end
  local m = doc.meta
  local defs = {}
  local function set(name, value)
    if value and value ~= '' then
      defs[#defs + 1] = '\\renewcommand*{\\' .. name .. '}{' .. value .. '}'
    end
  end

  -- consume `logo` so pandoc's template doesn't also put it on every slide via \logo{}
  if m.logo then set('ceslogo', stringify(m.logo)); m.logo = nil end
  if m.event then set('cesevent', to_latex(m.event)) end
  if m['speaker-notes'] == true then
    defs[#defs + 1] = '\\setbeameroption{show notes on second screen=right}'
    -- xelatex + pgfpages lose the text colour from the 2nd page on (slide text turns white);
    -- re-apply the current colour at the start of every slide body
    defs[#defs + 1] = '\\AddToHook{env/beamer@framepauses/begin}{\\csname set@color\\endcsname}'
  end
  if m.funding then set('cesfunding', to_latex(m.funding)) end

  local ba = m['by-author']
  local email = ba and ba[1] and ba[1].email and stringify(ba[1].email) or (m.email and stringify(m.email))
  local email_latex = email and email ~= '' and href('mailto:' .. email, email) or nil
  set('cesemail', email_latex)
  -- structured authors (name + affiliations) get the stacked layout; plain names keep \insertauthor
  if ba and #ba > 0 and ba[1].affiliations and #ba[1].affiliations > 0 then
    local authors, affs = author_block(ba, email_latex)
    set('cesauthors', authors)
    set('cesaffiliations', affs)
  end

  local c = m.closing
  local want_closing = c ~= nil and c ~= false
  if pandoc.utils.type(c) == 'table' then
    if c.takeaway then set('cestakeaway', to_latex(c.takeaway)) end
    if c.message then set('cesthanks', to_latex(c.message)) end
    if c.website then set('ceswebsite', weblink(c.website)) end
    if c.orcid then local o = stringify(c.orcid); set('cesorcid', href('https://orcid.org/' .. o, o)) end
    if c.paper then set('cespaper', weblink(c.paper)) end
    if c.slides then set('cesslides', weblink(c.slides)) end
  end

  if #defs > 0 then
    local hi = m['header-includes']
    if hi == nil then hi = pandoc.MetaList({})
    elseif pandoc.utils.type(hi) ~= 'List' then hi = pandoc.MetaList({ hi }) end
    hi:insert(pandoc.MetaBlocks({ pandoc.RawBlock('latex', table.concat(defs, '\n')) }))
    m['header-includes'] = hi
  end

  if want_closing then
    local closing = raw('\\cesclosing')
    local placed = false
    for i, b in ipairs(doc.blocks) do
      if b.t == 'Header' and b.classes:includes('closing') then
        b.classes = b.classes:filter(function(x) return x ~= 'closing' end)
        doc.blocks:insert(i + 1, closing)
        placed = true
        break
      end
    end
    if not placed then
      doc.blocks:insert(pandoc.Header(2, {}))
      doc.blocks:insert(closing)
    end
  end

  doc.meta = m
  return doc
end
