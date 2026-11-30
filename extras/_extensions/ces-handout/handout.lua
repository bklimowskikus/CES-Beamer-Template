-- CES Handout: YAML fields -> title block and footer; Markdown blocks -> LaTeX.
--
--   kicker, subtitle, author, date, footer      (YAML)
--   ::: {.key}         the message of a section, stated first (bold navy)
--   ::: {.aside}       secondary note (small grey)
--   ::: {.checklist}   bullet list with empty boxes
--   ::: {.wide}        spans both columns

local stringify = pandoc.utils.stringify

local function raw(s) return pandoc.RawBlock('latex', s) end

local function to_latex(v)
  local t = pandoc.utils.type(v)
  local blocks
  if t == 'Inlines' then blocks = { pandoc.Plain(v) }
  elseif t == 'Blocks' then blocks = v
  else blocks = { pandoc.Plain(pandoc.Inlines(stringify(v))) } end
  return (pandoc.write(pandoc.Pandoc(blocks), 'latex'):gsub('%s+$', ''))
end

local function wrap(before, blocks, after)
  local out = pandoc.List({ raw(before) })
  out:extend(blocks)
  out:insert(raw(after))
  return out
end

function Div(el)
  if not FORMAT:match('latex') then return nil end
  local c = el.classes
  if c:includes('key') then return wrap('\\begin{ceskey}', el.content, '\\end{ceskey}') end
  if c:includes('aside') then return wrap('\\begin{cesaside}', el.content, '\\end{cesaside}') end
  if c:includes('wide') then return wrap('\\begin{ceswide}', el.content, '\\end{ceswide}') end
  if c:includes('checklist') then
    -- turn the bullet lists inside into checklists
    local out = pandoc.List()
    for _, b in ipairs(el.content) do
      if b.t == 'BulletList' then
        out:insert(raw('\\begin{ceschecklist}'))
        for _, item in ipairs(b.content) do
          local first = item[1]
          if first and (first.t == 'Plain' or first.t == 'Para') then
            first.content:insert(1, pandoc.RawInline('latex', '\\item '))
            out:extend(item)
          else
            out:insert(raw('\\item'))
            out:extend(item)
          end
        end
        out:insert(raw('\\end{ceschecklist}'))
      else
        out:insert(b)
      end
    end
    return out
  end
end

function Pandoc(doc)
  if not FORMAT:match('latex') then return nil end

  -- # headings become labels in the left column, attached to the section's first line
  local blocks = doc.blocks
  local i = 1
  while i <= #blocks do
    local b = blocks[i]
    if b.t == 'Header' and b.level == 1 then
      local label = to_latex(b.content)
      blocks[i] = raw('\\cessectionskip')
      local j, inlist = i + 1, false
      if blocks[j] and blocks[j].t == 'RawBlock' and blocks[j].text:match('^\\begin{ceswide}') then
        blocks:insert(i + 1, raw('\\cesputlabelabove{' .. label .. '}'))   -- wide content: label above it
        goto continue
      end
      if blocks[j] and blocks[j].t == 'Header' then                           -- ## subheading first
        blocks[j].content:insert(1, pandoc.RawInline('latex', '\\protect\\cesputlabel{' .. label .. '}'))
        goto continue
      end
      -- step over the opening lines of our own blocks (key, aside, checklist)
      while blocks[j] and blocks[j].t == 'RawBlock' and
            (blocks[j].text:match('^\\begin{ces') or blocks[j].text == '\\item') do
        if blocks[j].text:match('checklist') or blocks[j].text == '\\item' then inlist = true end
        j = j + 1
      end
      local t = blocks[j] and blocks[j].t
      if t == 'Para' or t == 'Plain' then
        local c = blocks[j].content
        if c[1] and c[1].t == 'RawInline' and c[1].text == '\\item ' then
          c:insert(2, pandoc.RawInline('latex', '\\cesputlabelitem{' .. label .. '}'))   -- checklist item
        else
          c:insert(1, pandoc.RawInline('latex',
            (inlist and '\\cesputlabelitem{' or '\\cesputlabel{') .. label .. '}'))
        end
      elseif (t == 'BulletList' or t == 'OrderedList') and blocks[j].content[1][1]
             and (blocks[j].content[1][1].t == 'Plain' or blocks[j].content[1][1].t == 'Para') then
        blocks[j].content[1][1].content:insert(1, pandoc.RawInline('latex', '\\cesputlabelitem{' .. label .. '}'))
      else
        blocks:insert(i + 1, raw('\\cesputlabelblock{' .. label .. '}'))
      end
    end
    ::continue::
    i = i + 1
  end
  local m = doc.meta
  local defs = {}
  local function set(name, value)
    if value and value ~= '' then
      defs[#defs + 1] = '\\renewcommand*{\\' .. name .. '}{' .. value .. '}'
    end
  end

  if m.kicker then set('ceskicker', to_latex(m.kicker)) end
  if m.footer then set('cesfooter', to_latex(m.footer)) end
  -- consume subtitle so Quarto/pandoc don't place it a second time
  if m.subtitle then set('cessubtitle', to_latex(m.subtitle)); m.subtitle = nil end

  local ba = m['by-author']
  if ba and #ba > 0 then
    local names = {}
    for _, a in ipairs(ba) do
      names[#names + 1] = to_latex(a.name and a.name.literal or a.name or a)
    end
    set('cesauthors', table.concat(names, ', '))
  end

  if #defs > 0 then
    local hi = m['header-includes']
    if hi == nil then hi = pandoc.MetaList({})
    elseif pandoc.utils.type(hi) ~= 'List' then hi = pandoc.MetaList({ hi }) end
    hi:insert(pandoc.MetaBlocks({ raw(table.concat(defs, '\n')) }))
    m['header-includes'] = hi
  end
  doc.meta = m
  return doc
end
