-- 3G Instant Text — experimental Ruby/Sapphire prototype.
--
-- This first implementation uses the engine_internals permission because the
-- Ruby/Sapphire native auto-scroll printer has no public mod hook yet. Keep
-- this isolated to the Experimental branch until tested in the actual game.

return function(mod)
  local okMessage, Message = pcall(require, "src.ui.game3.message")
  if not okMessage or type(Message) ~= "table" then
    mod.log:warn("Could not load the Gen 3 message module: %s", tostring(Message))
    return
  end

  -- Standard Gen 3 text printer: use the engine's own instant-reveal method.
  -- This reveals only the current page; Message.advance() still controls page
  -- changes, and choice prompts remain interactive.
  if type(Message.show) == "function" and type(Message.skipReveal) == "function" then
    local originalShow = Message.show
    Message.show = function(...)
      local result = originalShow(...)
      -- Reveal every glyph immediately, but do not mark the printer as
      -- waiting yet. waitmessage uses isWaiting() to decide when scripts
      -- may continue; skipReveal() sets that flag immediately and can make
      -- NPC scripts overwrite earlier dialogue lines.
      if Message.open and not Message.isRsFieldAutoScroll() then
        Message._revealed = Message._total
        Message._delay = 0
        Message._waiting = false
      end
      return result
    end

    local originalMessageTick = Message.tick
    Message.tick = function(...)
      local result = originalMessageTick(...)
      -- A later page starts typing inside advance()/beginPage(), so finish
      -- that page on its first update too. The RS native printer is handled
      -- separately below and must retain its explicit waits.
      if Message.open and not Message.isRsFieldAutoScroll()
          and not Message._waiting then
        -- Let the engine's next normal tick transition to the waiting state.
        -- This keeps waitmessage synchronized while still revealing text
        -- without a typewriter effect.
        Message._revealed = Message._total
        Message._delay = 0
      end
      return result
    end
  else
    mod.log:warn("The expected Gen 3 message API is unavailable")
    return
  end

  -- Ruby/Sapphire use a separate native field auto-scroll printer. Its state
  -- is the prepared table passed to open(), so retain that same table and
  -- remove only per-character delays. Pause/wait control codes are deliberately
  -- left alone: they continue to consume their normal number of frames.
  local okPrinter, printer = pcall(require,
    "src.ui.game3.rs.field_auto_scroll_message")
  if not okPrinter or type(printer) ~= "table"
      or type(printer.open) ~= "function"
      or type(printer.tick) ~= "function" then
    mod.log:warn("The Ruby/Sapphire native text printer is unavailable: %s",
      tostring(printer))
    return
  end

  local originalOpen = printer.open
  local originalTick = printer.tick
  local originalClose = printer.close
  local activeState

  printer.open = function(prepared)
    local opened = originalOpen(prepared)
    activeState = opened and prepared or nil
    return opened
  end

  printer.close = function(...)
    activeState = nil
    return originalClose(...)
  end

  printer.tick = function(...)
    local state = activeState
    if not state or state.mode ~= printer.AUTO_SCROLL then
      activeState = nil
      return originalTick(...)
    end

    -- Advance the printer's setup once, then consume printable bytes in this
    -- frame until a real pause/wait control is reached.
    originalTick(...)
    local steps = 0
    while activeState == state and state.mode == printer.AUTO_SCROLL
        and steps < 4096 do
      local phase = state.printer
      if phase == "char_delay" then
        state.delay = 0
      elseif phase ~= "begin" and phase ~= "normal"
          and phase ~= "newline" and phase ~= "end" then
        break
      end
      originalTick(...)
      steps = steps + 1
    end

    -- Finishing a message can invoke onPrinted(), which may synchronously
    -- open the next message and replace activeState. Never clear that new state
    -- while cleaning up the message that just finished.
    if activeState == state and state.mode ~= printer.AUTO_SCROLL then
      activeState = nil
    end
  end

  mod.log:info("Instant text enabled for Pokémon Ruby and Sapphire")
end
