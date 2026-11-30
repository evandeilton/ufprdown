--- abnt-ufpr.lua: companion of csl/abnt-ufpr.csl (UFPR manual, 2nd ed., 2024).
---
--- Runs citeproc and then applies what a CSL style cannot express:
---   1. author-in-text citations: "A e B (2020)", "A, B e C (2020)" in place
---      of the ";" used inside parentheses (manual 8.6.2 and 8.6.3), and
---      "Curitiba – Prefeitura Municipal (1996)" for a corporate author with
---      a subordinate unit (8.6.9);
---   2. reference list: the subtitle leaves the bold of the title (9.5.2.1);
---   3. reference list: an entry by title has its first word in capitals
---      (9.5.1.9);
---   4. reference list: a corporate author keeps the case of its acronym in
---      parentheses and of its subordinate units (9.5.1.7);
---   5. reference list: a series name is printed as typed and the default
---      kind of a thesis reads "Tese (Doutorado)" or "Dissertação
---      (Mestrado)" (9.7.6).
--- Citations are resolved here, so a later --citeproc finds nothing to do.

local stringify = pandoc.utils.stringify

-- Articles that drag the next word into capitals in an entry by title.
local ARTICLES = {}
for _, w in ipairs({
  "a", "as", "o", "os", "um", "uma", "uns", "umas",
  "the", "an", "el", "la", "los", "las", "un", "una",
  "le", "les", "une", "der", "die", "das", "ein", "eine", "il", "lo", "gli"
}) do
  ARTICLES[w] = true
end

-- Kinds of document whose bold element is the title of a periodical.
local PERIODICAL = {
  ["article-journal"] = true,
  ["article-magazine"] = true,
  ["article-newspaper"] = true
}

-- Word that joins the last two authors of an author-in-text citation, by
-- language; other languages get the English term, as citeproc does.
local AND = { pt = "e", en = "and", es = "y", fr = "et", de = "und", it = "e" }

-- Default kinds of thesis of the BibTeX reader, in the form of the manual.
local THESIS_KIND = {
  mathesis = "Dissertação (Mestrado)",
  phdthesis = "Tese (Doutorado)"
}

-- Language whose CSL locale has no BibTeX string table in pandoc: read
-- under it, the bibliography keeps every field as typed.
local NEUTRAL_LANG = "la"

--- Primary language subtag of the document; Portuguese when not set, as in
--- the default locale of the style.
local function doc_language(doc)
  local lang = doc.meta.lang and stringify(doc.meta.lang) or ""
  local sub = lang:match("^(%a+)")
  return sub and sub:lower() or "pt"
end

--- TRUE when the document already carries a formatted reference list.
local function has_bibliography(doc)
  local found = false
  doc:walk({
    Div = function(div)
      if div.classes:includes("csl-entry") then found = true end
    end
  })
  return found
end

--- TRUE when the document cites something or asks for uncited entries.
local function has_citations(doc)
  if doc.meta.nocite then return true end
  local found = false
  doc:walk({ Cite = function() found = true end })
  return found
end

--- Number of names behind the author part of a citation.
local function n_names(ref)
  if not ref then return 0 end
  local names = ref.author or ref.editor
  if type(names) ~= "table" then return 0 end
  return #names
end

--- Index of the inline that opens the final parenthesis of a citation.
-- Scans backwards and matches the last ")" so that names with parentheses,
-- such as "Instituto (IBGE) (2020)", are not cut in the wrong place.
local function paren_start(inlines)
  local depth = 0
  for i = #inlines, 1, -1 do
    local s = stringify(inlines[i])
    for j = #s, 1, -1 do
      local ch = s:sub(j, j)
      if ch == ")" then
        depth = depth + 1
      elseif ch == "(" then
        depth = depth - 1
        if depth == 0 then
          -- Only a clean cut, at the start of a top-level string, is safe.
          if j == 1 and inlines[i].t == "Str" then return i end
          return nil
        end
      end
    end
  end
  return nil
end

--- Writes "Jurisdiction – Unit" for the corporate authors of an
--- author-in-text citation (manual 8.6.9); in parentheses the full stop stays.
-- Only the first full stop of each name is a division, as in the reference
-- list. Each word is checked against the bibliography data and nothing
-- changes when the citation does not match.
local function fix_corporate_narrative(cite, refs)
  local first = cite.citations[1]
  if not first or first.mode ~= "AuthorInText" then return end
  local ref = refs[first.id]
  local names = ref and ref.author
  if type(names) ~= "table" or #names == 0 then return end
  -- Expected words; 'cut' marks the one that ends the jurisdiction.
  local wanted = {}
  for _, name in ipairs(names) do
    if type(name) ~= "table" or not name.literal then return end
    local seen_cut, start = false, #wanted
    for word in stringify(name.literal):gmatch("%S+") do
      wanted[#wanted + 1] = { text = word }
      -- An abbreviation with inner full stops, "U.S.", is not a division.
      if not seen_cut and word:match("^[^.]+%.$") then
        wanted[#wanted].cut = true
        seen_cut = true
      end
    end
    if #wanted == start then return end
    -- A full stop that closes the name divides nothing.
    wanted[#wanted].cut = nil
    wanted[#wanted].last = true
  end

  local inlines = cite.content
  local stop = paren_start(inlines)
  if not stop then return end
  local cuts, w = {}, 0
  for i = 1, stop - 1 do
    local el = inlines[i]
    if el.t == "Str" then
      w = w + 1
      local want = wanted[w]
      if not want then return end
      local ok = el.text == want.text or (want.last and el.text == want.text .. ";")
      if not ok then return end
      if want.cut then cuts[#cuts + 1] = i end
    elseif el.t ~= "Space" and el.t ~= "SoftBreak" then
      return
    end
  end
  if w ~= #wanted then return end
  for k = #cuts, 1, -1 do
    local i = cuts[k]
    inlines[i] = pandoc.Str(inlines[i].text:sub(1, -2))
    inlines:insert(i + 1, pandoc.Space())
    inlines:insert(i + 2, pandoc.Str("–"))
  end
  cite.content = inlines
end

--- Rewrites the separators between authors of an author-in-text citation.
local function fix_narrative(cite, refs, and_word)
  local first = cite.citations[1]
  if not first or first.mode ~= "AuthorInText" then return end
  local n = n_names(refs[first.id])
  -- One author has no separator; four or more are cut to "et al.".
  if n < 2 then return end
  local inlines = cite.content
  local stop = paren_start(inlines)
  if not stop then return end

  -- Top-level strings of the author part that end in ";".
  local marks = {}
  for i = 1, stop - 1 do
    local el = inlines[i]
    if el.t == "Str" and el.text:sub(-1) == ";" then marks[#marks + 1] = i end
  end
  -- Touch only the expected pattern: one ";" between consecutive names.
  if #marks == 0 or #marks ~= n - 1 then return end

  for k = #marks, 1, -1 do
    local i = marks[k]
    local word = inlines[i].text:sub(1, -2)
    if k == #marks then
      -- Last separator: "A; B" becomes "A e B" ("A and B" in English).
      inlines[i] = pandoc.Str(word)
      inlines:insert(i + 1, pandoc.Space())
      inlines:insert(i + 2, pandoc.Str(and_word))
    else
      inlines[i] = pandoc.Str(word .. ",")
    end
  end
  cite.content = inlines
end

--- Splits the first bold run of an entry at the colon that opens the subtitle.
local function unbold_subtitle(inlines)
  for i, el in ipairs(inlines) do
    if el.t == "Strong" then
      local inner = el.content
      for j, x in ipairs(inner) do
        -- The colon may stand alone after a protected word, as in "{R}:".
        local is_colon = x.t == "Str" and x.text:sub(-1) == ":" and (#x.text > 1 or j > 1)
        if is_colon and inner[j + 1] and inner[j + 1].t == "Space" then
          local head, tail = pandoc.List(), pandoc.List()
          for k = 1, j - 1 do head:insert(inner[k]) end
          if #x.text > 1 then head:insert(pandoc.Str(x.text:sub(1, -2))) end
          tail:insert(pandoc.Str(":"))
          for k = j + 1, #inner do tail:insert(inner[k]) end
          local out = pandoc.List()
          for k = 1, i - 1 do out:insert(inlines[k]) end
          out:insert(pandoc.Strong(head))
          out:extend(tail)
          for k = i + 1, #inlines do out:insert(inlines[k]) end
          return out
        end
      end
      return inlines
    end
  end
  return inlines
end

--- Puts the first word of an entry by title in capitals, article included.
local function upper_first_word(inlines)
  local done = 0
  for _, el in ipairs(inlines) do
    if el.t == "Str" then
      local was_article = ARTICLES[pandoc.text.lower(el.text)]
      el.text = pandoc.text.upper(el.text)
      done = done + 1
      if not (done == 1 and was_article) then break end
    elseif el.t ~= "Space" then
      break
    end
  end
  return inlines
end

--- Entry form of a corporate author: "BRASIL. Ministério da Saúde",
--- "EMPRESA BRASILEIRA DE PESQUISA AGROPECUÁRIA (Embrapa)".
-- Capitals up to the first full stop; text in parentheses and subordinate
-- units stay as written in the bibliography file.
local function corporate_form(name)
  local head, tail = name, ""
  local dot = name:find("%. ")
  if dot then head, tail = name:sub(1, dot), name:sub(dot + 1) end
  local out, depth = {}, 0
  -- Walks whole UTF-8 characters, so accented letters are not split.
  for ch in head:gmatch("[%z\1-\127\194-\244][\128-\191]*") do
    if ch == "(" then depth = depth + 1 end
    out[#out + 1] = depth > 0 and ch or pandoc.text.upper(ch)
    if ch == ")" then depth = math.max(depth - 1, 0) end
  end
  return table.concat(out) .. tail
end

--- Rewrites the corporate authors that open an entry of the reference list.
-- The style prints them in capitals; each word is checked against the
-- expected text and nothing changes when the entry does not match.
local function fix_corporate(inlines, ref)
  local names = ref and ref.author
  if type(names) ~= "table" or #names == 0 then return inlines end
  local wanted = {}
  for _, name in ipairs(names) do
    if type(name) ~= "table" or not name.literal then return inlines end
    for word in stringify(name.literal):gmatch("%S+") do wanted[#wanted + 1] = word end
    wanted[#wanted] = { last = wanted[#wanted] }
  end
  -- Words as they must be printed, in the same positions.
  local printed, k = {}, 0
  for _, name in ipairs(names) do
    for word in corporate_form(stringify(name.literal)):gmatch("%S+") do
      k = k + 1
      printed[k] = word
    end
  end

  local out, w = inlines:clone(), 0
  for i, el in ipairs(out) do
    if el.t == "Str" then
      w = w + 1
      local raw = wanted[w]
      local is_last = type(raw) == "table"
      if is_last then raw = raw.last end
      local upper = pandoc.text.upper(raw)
      local tail = ""
      if el.text ~= upper then
        -- The last word of a name carries ";" or the final ".".
        tail = el.text:sub(#upper + 1)
        local ok = is_last and el.text:sub(1, #upper) == upper and (tail == ";" or tail == ".")
        if not ok then return inlines end
      end
      out[i] = pandoc.Str(printed[w] .. tail)
      if w == #wanted then return out end
    elseif el.t ~= "Space" then
      return inlines
    end
  end
  return inlines
end

--- References of the document read with every field as typed, by id.
local function plain_references(doc)
  local copy = doc:clone()
  copy.meta.lang = NEUTRAL_LANG
  local ok, list = pcall(pandoc.utils.references, copy)
  local out = {}
  if ok then
    for _, ref in ipairs(list) do out[ref.id] = ref end
  end
  return out
end

--- TRUE when a field holds more than a single word, that is, a text typed
--- by the author and not a key of the BibTeX string table.
local function is_phrase(value)
  return value ~= nil and stringify(value):find("%S%s+%S") ~= nil
end

--- Replaces the last run of top-level words equal to `from` by `to`.
-- The first word may carry an opening parenthesis and the last one closing
-- punctuation, both kept. Nothing changes when the run is not found.
local function replace_run(inlines, from, to)
  local words = {}
  for word in stringify(from):gmatch("%S+") do words[#words + 1] = word end
  if #words == 0 then return inlines end

  local first, last, lead, trail
  for i = 1, #inlines do
    local k, j, pre, post = 1, i, nil, nil
    while k <= #words do
      local el = inlines[j]
      if not el or el.t ~= "Str" then break end
      local text = el.text
      if k == 1 then
        pre = text:sub(1, 1) == "(" and words[1]:sub(1, 1) ~= "(" and "(" or ""
        text = text:sub(#pre + 1)
      end
      if k == #words then
        if text:sub(1, #words[k]) ~= words[k] then break end
        post = text:sub(#words[k] + 1)
        if not post:match("^[%).,;:]*$") then break end
      elseif text ~= words[k] then
        break
      else
        local gap = inlines[j + 1]
        if not gap or (gap.t ~= "Space" and gap.t ~= "SoftBreak") then break end
        j = j + 1
      end
      k, j = k + 1, j + 1
    end
    if k > #words then first, last, lead, trail = i, j - 1, pre, post end
  end
  if not first then return inlines end

  local out = pandoc.List()
  for i = 1, first - 1 do out:insert(inlines[i]) end
  out:insert(pandoc.Str(lead))
  out:extend(pandoc.Inlines(to))
  out:insert(pandoc.Str(trail))
  for i = last + 1, #inlines do out:insert(inlines[i]) end
  -- Joins the punctuation to the neighboring words again.
  return pandoc.Inlines(out)
end

--- Restores what the BibTeX reader rewrites under a document language.
-- pandoc translates "in" and "and" inside a series name and prints the
-- default kind of a thesis as a key or in a form other than the manual's.
-- `raw` is the same reference read under NEUTRAL_LANG.
local function restore_typed(inlines, ref, raw, language)
  if not (ref and raw) then return inlines end
  local series, shown = raw["collection-title"], ref["collection-title"]
  if shown and is_phrase(series) and stringify(series) ~= stringify(shown) then
    inlines = replace_run(inlines, shown, series)
  end
  local kind = raw.genre and THESIS_KIND[stringify(raw.genre)]
  if kind and ref.genre and language == "pt" and ref.type == "thesis" then
    inlines = replace_run(inlines, ref.genre, kind)
  end
  return inlines
end

--- Applies the reference-list rules to one entry.
local function fix_entry(div, refs, plain, language)
  if not div.classes:includes("csl-entry") then return nil end
  local id = div.identifier:gsub("^ref%-", "")
  local ref = refs[id]
  local block = div.content[1]
  if not block or not block.content then return nil end
  local inlines = restore_typed(block.content, ref, plain[id], language)
  if ref and n_names(ref) == 0 then
    inlines = upper_first_word(inlines)
  else
    inlines = fix_corporate(inlines, ref)
  end
  if not (ref and PERIODICAL[ref.type]) then
    inlines = unbold_subtitle(inlines)
  end
  block.content = inlines
  return div
end

--- TRUE when the output is LaTeX, where citation links use \citeproc.
local function is_latex()
  return FORMAT:match("latex") ~= nil or FORMAT:match("beamer") ~= nil
end

--- Renders inlines as a LaTeX string.
local function to_latex(inlines)
  local tex = pandoc.write(pandoc.Pandoc({ pandoc.Plain(inlines) }), "latex")
  return (tex:gsub("%s+$", ""))
end

--- Label that pandoc's LaTeX writer gives to an identifier.
-- ASCII letters, digits and "_-+=:;." are kept; any other character becomes
-- "ux" and its code in hexadecimal, as in the \bibitem of the entry.
local function latex_label(id)
  local out = {}
  for _, code in utf8.codes(id) do
    local ch = utf8.char(code)
    if code < 128 and ch:match("[%w_%-+=:;.]") then
      out[#out + 1] = ch
    else
      out[#out + 1] = string.format("ux%x", code)
    end
  end
  return table.concat(out)
end

--- Replaces a resolved citation by its content, out of reach of citeproc.
-- A second citeproc run would render the citation again and undo the
-- changes. The links to the reference list keep the markup the writers give
-- them inside a citation: \citeproc in LaTeX, a "citation" span elsewhere.
local function release_cite(cite)
  local latex = is_latex()
  local content = cite.content:walk({
    Link = function(link)
      local id = link.target:match("^#(ref%-.+)$")
      if not id then return nil end
      if latex then
        return pandoc.RawInline(
          "latex",
          "\\citeproc{" .. latex_label(id) .. "}{" .. to_latex(link.content) .. "}"
        )
      end
      link.attributes["role"] = "doc-biblioref"
      return link
    end
  })
  if latex then return content end
  local keys = {}
  for _, c in ipairs(cite.citations) do keys[#keys + 1] = c.id end
  return pandoc.Span(
    content,
    pandoc.Attr("", { "citation" }, { ["data-cites"] = table.concat(keys, " ") })
  )
end

function Pandoc(doc)
  -- Nothing to do when citeproc is switched off in the document.
  if doc.meta.citeproc == false then return doc end
  if not has_citations(doc) then return doc end

  -- Citation data must be read before the reference list is built.
  local language = doc_language(doc)
  local refs = {}
  for _, ref in ipairs(pandoc.utils.references(doc)) do
    refs[ref.id] = ref
  end
  local plain = plain_references(doc)

  if not has_bibliography(doc) then
    doc = pandoc.utils.citeproc(doc)
  end

  local and_word = AND[language] or AND.en
  doc = doc:walk({
    Cite = function(cite)
      fix_corporate_narrative(cite, refs)
      fix_narrative(cite, refs, and_word)
      return release_cite(cite)
    end,
    Div = function(div) return fix_entry(div, refs, plain, language) end
  })

  -- The list is final: keep a later citeproc run from rebuilding it.
  doc.meta["suppress-bibliography"] = true
  doc.meta.nocite = nil
  return doc
end
