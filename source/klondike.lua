local pd <const> = playdate
local gfx <const> = pd.graphics
local center <const> = kTextAlignment.center
local right <const> = kTextAlignment.right
local floor <const> = math.floor
local ceil <const> = math.ceil
local min <const> = math.min
local max <const> = math.max
local abs <const> = math.abs
local find <const> = string.find
local format <const> = string.format

class('klondike').extends(gfx.sprite)
function klondike:init(...)
	klondike.super.init(self)
	local args = {...} -- Arguments passed in through the scene management will arrive here

	function pd.gameWillPause()
		local menu = pd.getSystemMenu()
		menu:removeAllMenuItems()
		if not find(vars.handler, 'box') and not vars.redealing then
			menu:addMenuItem(text('slide_titlescreen'), function()
				if vars.reversing_deck then
					vars.qfqadr = true
				else
					if self:playing() then
						self:save_game()
					end
					scenemanager:transitionsceneback(title)
				end
			end)
			menu:addMenuItem(text('slide_replaydeal'), function()
				self:redeal(true)
			end)
			menu:addMenuItem(text('slide_newdeal'), function()
				self:redeal(false)
			end)
		end
	end

	self:initialize(args)
	gfx.sprite.setBackgroundDrawingCallback(function(x, y, width, height)
		self:draw()
	end)

	self:add()
end

-- TODO: guaranteed solvable mode

function klondike:initialize(args)
	last_played_mode = 'klondike'

	assets = {
		cursor = newimage('images/cursors/' .. save.cursor),
		box = newimage('images/box'),
		background = newimage(400, 240, 'white'),
		stack = newimage('images/stack'),
		battery = newimagetable('images/battery'),
	}

	gfx.pushContext(assets.background)
		-- backdrop
		setcolor(0, 0, 0, -(save.backdrop - 1), 'black')
		fillrect(0, 0, 400, 240)

		-- card guides
		for i = 1, 2 do
			if i == 1 then
				setcolor(255, 255, 255, 1, 'white')
			else
				setcolor(0, 0, 0, -(save.card_guide - 1), 'black')
			end
			drawrect(30, 14, 40, 60, 5)
			drawrect(80, 14, 40, 60, 5)

			drawrect(180, 14, 40, 60, 5)
			drawrect(230, 14, 40, 60, 5)
			drawrect(280, 14, 40, 60, 5)
			drawrect(330, 14, 40, 60, 5)

			drawrect(30, 80, 40, 60, 5)
			drawrect(80, 80, 40, 60, 5)
			drawrect(130, 80, 40, 60, 5)
			drawrect(180, 80, 40, 60, 5)
			drawrect(230, 80, 40, 60, 5)
			drawrect(280, 80, 40, 60, 5)
			drawrect(330, 80, 40, 60, 5)
		end

		setcolor(255, 255, 255, 1, 'black')
	gfx.popContext()

	vars = {
		mode = 'klondike', -- immutable. this is the mode!
		deck = args[1] or {}, -- where the reserve cards are. can accept a deck if provided one
		continue = args[2] or false, -- if true, attempt to read status info from save-data
		vegas_cumulative = args[3] or nil, -- if provided, will take the place of the default score in a new game. intended for vegas (cumulative) scoring
		deck_reverse = {}, -- where the cards you pull from the deck wind up
		hand = {}, -- where you hold the cards temporarily
		banks = {
			{},
			{},
			{},
			{}
		}, -- where you're trying to get the cards in the end
		slots = {
			{},
			{},
			{},
			{},
			{},
			{},
			{}
		}, -- where the cards start out
		handler = 'animating', -- playing, slot1 thru slot7, bank1 thru bank4, deck_reverse
		selection = 'slot1', -- slot1 thru slot7; bank1 thru bank4; deck, deck_reverse
		cursor = {x = 37, y = 280, tx = 37, ty = 240}, -- position of the cursor
		cursor2 = {x = 37, y = 280, tx = 37, ty = 240}, -- position of the cursor
		reversing_deck = false, -- if the deck is reversing, you can't attempt to futz with it.
		reversing_deck_undo = false, -- is the deck reversing by way of an undo (deck moving back into deck_reverse)?
		handler_x = 0, -- saving the X of the card last picked up by the hand so it can go back home later

		-- hanging onto important save variables, such that they're preserved from game to game
		deck_draw = save.klondike_deck_draw,
		undo_limit = save.undo_limit,
		deck_passes = save.klondike_deck_passes,
		deck_passes_left = save.klondike_deck_passes, -- number of passes through the deck remaining (0 = infinite)
		scoring = save.klondike_scoring, -- scoring type
		flip = save.klondike_flip,

		left = true, -- last horizontal movement of the D-pad, for slot 3
		undo_history = {},
		time = 0,
		oldtime = 0,
		timer_ticking = false,
		score = 0,
		vegas_score = -52,
		moves = 0,
		box_selection = 1,
		box_moving = true,
		box_hit_edge = false,
		extras_width = 0,
		seen_no_moves_prompt = false,
		seen_autocomplete_prompt = false,
		won = false,

		redealing = false, -- shuffle animation back into the hand before starting a new game
		halt_animation = false, -- for stopping the intro animation if the user wants to re-deal, or go back to the title screen
		qfqadr = false, -- queued for quit after deck reversal. sorry, folks, this one's weird!
		crank_doink_protect = false,
	}

	-- prep timer for dialog box
	newtimer('box', 0, 1, 1)

	if vars.vegas_cumulative ~= nil then
		vars.vegas_score = vars.vegas_cumulative - 52
	end
	self:extras_width()

	-- anim for cursor
	loopingtimer('anim_cursor', 1000, -5, 0, 'outSine')

	set_music_level(1)

	afterdelay('transition_delay', transitiontime + 100, function()
		if (vars.continue == true and save.snapshot ~= nil) then -- continue data found, and we wanna use it. let's plunk it in
			vars.deck = deepcopy(save.snapshot.deck)
			vars.deck_reverse = deepcopy(save.snapshot.deck_reverse)
			vars.reversing_deck = save.snapshot.reversing_deck
			vars.deal = deepcopy(save.snapshot.deal)

			vars.hand = deepcopy(save.snapshot.hand)
			vars.banks = deepcopy(save.snapshot.banks)
			vars.slots = deepcopy(save.snapshot.slots)
			vars.cursor = deepcopy(save.snapshot.cursor)

			local cursor_tx = vars.cursor.tx
			local cursor_ty = vars.cursor.ty

			randomizecardsfx(fan1, fan2, fan3, fan4, fan5)

			for i = 1, #vars.banks do
				for n = 1, #vars.banks[i] do
					local card = vars.banks[i][n]
					card.x = 200
					card.y = 240
				end
			end

			for i = 1, #vars.slots do
				for n = 1, #vars.slots[i] do
					local card = vars.slots[i][n]
					card.x = 200
					card.y = 240
				end
			end

			for i = 1, #vars.deck do
				local card = vars.deck[i]
				card.x = 50
				card.y = -70 - (10 * i)
			end

			for i = 1, #vars.deck_reverse do
				local card = vars.deck_reverse[i]
				card.y = -70 - (10 * i)
			end
			self:sort_card_instant()

			afterdelay('give_input', (700 / (save.anim_speed / 100)), function()
				if not vars.halt_animation then
					vars.handler = save.snapshot.handler
					if vars.handler == 'auto' then
						self:save_game() -- in case the player quits the game during the auto sequence, we can put them back just before it!
						self:auto()
					end
					set_music_level(4)
				end
			end)

			vars.score = save.snapshot.score
			vars.vegas_score = save.snapshot.vegas_score
			vars.seen_no_moves_prompt = save.snapshot.seen_no_moves_prompt
			vars.seen_autocomplete_prompt = save.snapshot.seen_autocomplete_prompt
			vars.won = save.snapshot.won
			vars.oldtime = save.snapshot.oldtime
			vars.undo_limit = save.snapshot.undo_limit
			vars.timer_ticking = save.snapshot.timer_ticking
			vars.deck_passes = save.snapshot.deck_passes
			vars.deck_passes_left = save.snapshot.deck_passes_left
			vars.time = save.snapshot.time
			vars.moves = save.snapshot.moves
			vars.selection = save.snapshot.selection
			vars.scoring = save.snapshot.scoring
			vars.flip = save.snapshot.flip

			self:extras_width()
		else -- start a new game
			save.games_played_klondike += 1

			local deck = {} -- for initial shuffle
			local new_deal = false

			if save.klondike_shuffle == 1 then -- "easy" solve
				-- adding cards into final banks
				for i = 1, 13 do
					if vars.deck[1] == nil then
						new_deal = true
						table.insert(vars.banks[1], {t = 'clubs', i = i, f = 0, x = 50, y = -150, tf = 0, tx = 50, ty = -150})
						table.insert(vars.banks[2], {t = 'diamonds', i = i, f = 0, x = 50, y = -150, tf = 0, tx = 50, ty = -150})
						table.insert(vars.banks[3], {t = 'hearts', i = i, f = 0, x = 50, y = -150, tf = 0, tx = 50, ty = -150})
						table.insert(vars.banks[4], {t = 'spades', i = i, f = 0, x = 50, y = -150, tf = 0, tx = 50, ty = -150})
					end
				end

				if new_deal then
					setRandomSeed(pd.getSecondsSinceEpoch())

					-- sorting the topmost cards from the banks into the slots
					for i = 1, 7 do
						for n = i, 7 do
							local pick_rand = randInt(1, 4)
							local pick_deck = vars.banks[pick_rand]
							table.insert(vars.slots[n], pick_deck[#pick_deck])
							table.remove(pick_deck, #pick_deck)
						end
					end

					-- placing the generated slots back into the deck
					for i = 1, 7 do
						for n = 1, #vars.slots[i] do
							table.insert(deck, vars.slots[i][1])
							table.remove(vars.slots[i], 1)
						end
					end

					-- placing the rest of the banked cards into the deck as well
					local todeck = {}

					for i = 1, 4 do
						for n = 1, #vars.banks[i] do
							table.insert(todeck, vars.banks[i][1])
							table.remove(vars.banks[i], 1)
						end
					end

					local twodeck = self:shuffle(todeck)
					todeck = nil

					for i = 1, #twodeck do
						table.insert(deck, twodeck[1])
						table.remove(twodeck, 1)
					end

					twodeck = nil

					-- shuffling the deck
					vars.deck = deepcopy(deck)
				end
			elseif save.klondike_shuffle == 0 then -- random deck
				for i = 1, 13 do
					-- add cards to deck, starting at position for deck drop anim during initial shuffle
					-- only adding if the deck isn't already positioned, though
					if vars.deck[1] == nil then
						new_deal = true
						table.insert(deck, {t = 'clubs', i = i, f = 0, x = 50, y = -150, tf = 0, tx = 50, ty = -150})
						table.insert(deck, {t = 'diamonds', i = i, f = 0, x = 50, y = -150, tf = 0, tx = 50, ty = -150})
						table.insert(deck, {t = 'hearts', i = i, f = 0, x = 50, y = -150, tf = 0, tx = 50, ty = -150})
						table.insert(deck, {t = 'spades', i = i, f = 0, x = 50, y = -150, tf = 0, tx = 50, ty = -150})
					end
				end

				-- shuffle the deck if it's a brand new draw
				if new_deal then
					vars.deck = self:shuffle(deck) -- shuffle the deck
				end
			end

			vars.deal = deepcopy(vars.deck) -- for "replay (same deal)"
			deck = nil

			local last_card_dealt = false

			-- deal the top-most cards into the slots
			for i = 1, 7 do
				afterdelay('slot_shuffle' .. i, (((i - 1) * (300 - (i * 15))) / (save.anim_speed / 100)), function()
					if not vars.halt_animation then
						for n = i, 7 do
							afterdelay('card_shuffle' .. n, (((n - 1) * 30) / (save.anim_speed / 100)), function()
								if not vars.halt_animation then
									if save.anim_speed > 0 then randomizecardsfx(pick1, pick2, pick3, pick4, pick5) end
									if n == i then vars.deck[1].tf = 1 end
									vars.deck[1].x = 200 + ((n - 4) * 40)
									vars.deck[1].y = 240
									vars.deck[1].tx = 200 + ((n - 4) * 50)
									vars.deck[1].ty = 80 + (#vars.slots[n] * (save.control_bar and 10 or 14))
									table.insert(vars.slots[n], vars.deck[1]) -- insert the card into the appropriate slot
									table.remove(vars.deck, 1) -- remove it from the shuffled deck
									if (i == 7 and n == 7) and not vars.halt_animation then
										last_card_dealt = true
										-- drop in deck
										if save.anim_speed > 0 then randomizecardsfx(fan1, fan2, fan3, fan4, fan5) end
										for i = 1, #vars.deck do
											afterdelay('deck_shuffle' .. i, ((i * 10) / (save.anim_speed / 100)), function()
												vars.deck[i].ty = (15 - (i * 0.2))
											end)
											if i == #vars.deck and not vars.halt_animation then
												afterdelay('give_input', (700 / (save.anim_speed / 100)), function()
													if not vars.halt_animation then
														vars.handler = 'playing'
														set_music_level(4)
													end
												end)
											end
										end
									end
								end
							end)
						end
					end
				end)
			end

			if save.anim_speed == 0 then randomizecardsfx(pick1, pick2, pick3, pick4, pick5) end
		end
	end)
end

function klondike:update()
	if pd.buttonJustPressed('up') then self:keypressed('up') end
	if pd.buttonJustPressed('down') then self:keypressed('down') end
	if pd.buttonJustPressed('left') then self:keypressed('left') end
	if pd.buttonJustPressed('right') then self:keypressed('right') end
	if pd.buttonJustPressed('a') then self:keypressed('a') end
	if pd.buttonJustPressed('b') then self:keypressed('b') end

	if vars.handler ~= '' and vars.handler ~= 'animating' then
		local ticks = pd.getCrankTicks(4)

		if find(vars.handler, 'box') and not vars.box_moving then
			if ticks > 0 then
				local selmax = (vars.handler == 'box_complete' and 3 or vars.handler == 'box_no_moves' and 3 or vars.handler == 'box_autocomplete' and 2)

				vars.box_selection += 1
				if vars.box_selection > selmax then
					vars.box_selection = selmax
					if not vars.box_hit_edge then
						vars.box_hit_edge = true
						playsound(doink)
					end
				else
					playsound(move)
					vars.box_hit_edge = false
				end
			elseif ticks < 0 then
				vars.box_selection -= 1
				if vars.box_selection < 1 then
					vars.box_selection = 1
					if not vars.box_hit_edge then
						vars.box_hit_edge = true
						playsound(doink)
					end
				else
					playsound(move)
					vars.box_hit_edge = false
				end
			end
		else
			if vars.timer_ticking then
				save.gametime_klondike += delta
				vars.time += delta

				-- recalculate extras width after every minute exceeded.
				if vars.oldtime % 60 >= 30 and vars.time % 60 < 30 then
					self:extras_width()
				end

				if vars.oldtime % 10 >= 5 and vars.time % 10 < 5 then
					vars.score -= 2
					if vars.score < 0 then vars.score = 0 end
				end

				vars.oldtime = vars.time
			end

			if (save.crank_direction == 0 and ticks > 0) or (save.crank_direction == 1 and ticks < 0) or (save.crank_direction == 2 and ticks ~= 0) then
				if vars.handler == 'playing' then
					if save.klondike_crank == 1 then
						self:top_level_moves(false)
					elseif save.klondike_crank == 2 then
						self:top_level_moves(true)
					elseif save.klondike_crank == 3 then
						self:stack_level_moves()
					end
				else
					if save.quickpick and vars.selection ~= 'deck' and vars.handler == vars.selection then self:pick_card(true) end
				end
			end
		end
	else
		-- stop the entry animation if something happens to transition out of this scene
		vars.halt_animation = transitioning
		if vars.redealing then vars.halt_animation = true end
	end

	local card
	local multiplier = 0.5 + ((save.anim_speed - 100) / 400)
	local facing_up = 0

	-- update position data of cards
	for i = 1, #vars.deck do
		facing_up += 1
		card = vars.deck[i]
		if save.anim_speed == 0 then
			if card.f ~= card.tf then card.f = card.tf end
			if card.x ~= card.tx then card.x = card.tx end
			if card.y ~= card.ty then card.y = card.ty end
		else
			if card.f ~= card.tf then
				card.f = card.f + (card.tf - card.f) * multiplier
				if (card.f >= card.tf - 0.05) and (card.f <= card.tf + 0.05) then card.f = card.tf end
			end
			if card.x ~= card.tx then
				card.x = card.x + (card.tx - card.x) * multiplier
				if (card.x >= card.tx - 0.5) and (card.x <= card.tx + 0.5) then card.x = card.tx end
			end
			if card.y ~= card.ty then
				card.y = card.y + (card.ty - card.y) * multiplier
				if (card.y >= card.ty - 0.5) and (card.y <= card.ty + 0.5) then card.y = card.ty end
			end
		end
	end
	for i = 1, #vars.deck_reverse do
		card = vars.deck_reverse[i]
		if card.tf == 1 then facing_up += 1 end
		if save.anim_speed == 0 then
			if card.f ~= card.tf then card.f = card.tf end
			if card.x ~= card.tx then card.x = card.tx end
			if card.y ~= card.ty then card.y = card.ty end
		else
			if card.f ~= card.tf then
				card.f = card.f + (card.tf - card.f) * multiplier
				if (card.f >= card.tf - 0.05) and (card.f <= card.tf + 0.05) then card.f = card.tf end
			end
			if card.x ~= card.tx then
				card.x = card.x + (card.tx - card.x) * multiplier
				if (card.x >= card.tx - 0.5) and (card.x <= card.tx + 0.5) then card.x = card.tx end
			end
			if card.y ~= card.ty then
				card.y = card.y + (card.ty - card.y) * multiplier
				if (card.y >= card.ty - 0.5) and (card.y <= card.ty + 0.5) then card.y = card.ty end
			end
		end
	end
	for i = 1, #vars.hand do
		card = vars.hand[i]
		if save.anim_speed == 0 then
			if card.f ~= card.tf then card.f = card.tf end
			if card.x ~= card.tx then card.x = card.tx end
			if card.y ~= card.ty then card.y = card.ty end
		else
			if card.f ~= card.tf then
				card.f = card.f + (card.tf - card.f) * multiplier
				if (card.f >= card.tf - 0.05) and (card.f <= card.tf + 0.05) then card.f = card.tf end
			end
			if card.x ~= card.tx then
				card.x = card.x + (card.tx - card.x) * multiplier
				if (card.x >= card.tx - 0.5) and (card.x <= card.tx + 0.5) then card.x = card.tx end
			end
			if card.y ~= card.ty then
				card.y = card.y + (card.ty - card.y) * multiplier
				if (card.y >= card.ty - 0.5) and (card.y <= card.ty + 0.5) then card.y = card.ty end
			end
		end
	end
	for i = 1, 4 do
		for n = 1, #vars.banks[i] do
			card = vars.banks[i][n]
			if card.tf == 1 then facing_up += 1 end
			if save.anim_speed == 0 then
				if card.f ~= card.tf then card.f = card.tf end
				if card.x ~= card.tx then card.x = card.tx end
				if card.y ~= card.ty then card.y = card.ty end
			else
				if card.f ~= card.tf then
					card.f = card.f + (card.tf - card.f) * multiplier
					if (card.f >= card.tf - 0.05) and (card.f <= card.tf + 0.05) then card.f = card.tf end
				end
				if card.x ~= card.tx then
					card.x = card.x + (card.tx - card.x) * multiplier
					if (card.x >= card.tx - 0.5) and (card.x <= card.tx + 0.5) then card.x = card.tx end
				end
				if card.y ~= card.ty then
					card.y = card.y + (card.ty - card.y) * multiplier
					if (card.y >= card.ty - 0.5) and (card.y <= card.ty + 0.5) then card.y = card.ty end
				end
			end
		end
	end
	for i = 1, 7 do
		for n = 1, #vars.slots[i] do
			card = vars.slots[i][n]
			if card.tf == 1 then facing_up += 1 end
			if save.anim_speed == 0 then
				if card.f ~= card.tf then card.f = card.tf end
				if card.x ~= card.tx then card.x = card.tx end
				if card.y ~= card.ty then card.y = card.ty end
			else
				if card.f ~= card.tf then
					card.f = card.f + (card.tf - card.f) * multiplier
					if (card.f >= card.tf - 0.05) and (card.f <= card.tf + 0.05) then card.f = card.tf end
				end
				if card.x ~= card.tx then
					card.x = card.x + (card.tx - card.x) * multiplier
					if (card.x >= card.tx - 0.5) and (card.x <= card.tx + 0.5) then card.x = card.tx end
				end
				if card.y ~= card.ty then
					card.y = card.y + (card.ty - card.y) * multiplier
					if (card.y >= card.ty - 0.5) and (card.y <= card.ty + 0.5) then card.y = card.ty end
				end
			end
		end
	end

	-- if all the cards are either in the deck or facing upright (and there are no cards in the hand)
	if facing_up == 52 and save.klondike_auto > 0 and (vars.handler ~= '' and vars.handler ~= 'animating' and not find(vars.handler, 'box')) and not vars.seen_autocomplete_prompt then
		vars.seen_autocomplete_prompt = true
		if save.klondike_auto == 1 then -- prompt
			vars.handler = 'box_autocomplete'
			vars.box_selection = 1
			set_music_level(3)
			resettimer('box', 150, value('box'), 0, 'outSine', function()
				vars.box_moving = false
			end)
		elseif save.klondike_auto == 2 then -- auto
			self:save_game() -- in case the player quits the game during the auto sequence, we can put them back just before it!
			self:auto()
		end
	end

	local no_moves = false
	-- TODO: calculate out if there are any immediate moves
	if no_moves and not vars.seen_no_moves_prompt then
		vars.seen_no_moves_prompt = true
		if save.klondike_prompt_on_no_moves then
			vars.handler = 'box_no_moves'
			vars.box_selection = 1
			set_music_level(3)
			resettimer('box', 150, value('box'), 0, 'outSine', function()
				vars.box_moving = false
			end)
		end
	end

	-- cursor logic
	local table, modifier = self:get_table_from_selection(true)

	if vars.handler ~= '' and vars.handler ~= 'animating' and not find(vars.handler, 'box') then
		local table_len = #table
		if table_len == 0 then
			if find(vars.selection, 'bank') then
				vars.cursor.tx = 137 + (modifier * 50)
				vars.cursor.ty = 60
			elseif find(vars.selection, 'slot') then
				vars.cursor.tx = 187 + ((modifier - 4) * 50)
				vars.cursor.ty = 125
			elseif vars.selection == 'deck' then
				vars.cursor.tx = 37
				vars.cursor.ty = 60
			elseif vars.selection == 'deck_reverse' then
				vars.cursor.tx = 87
				vars.cursor.ty = 60
			end
		else
			vars.cursor.tx = table[table_len].tx - 13
			vars.cursor.ty = table[table_len].ty + 45
		end
	end

	if save.anim_speed == 0 then
		vars.cursor.x = vars.cursor.tx
		vars.cursor.y = vars.cursor.ty
		vars.cursor2.x = vars.cursor2.tx
		vars.cursor2.y = vars.cursor2.ty
	else
		vars.cursor.x = vars.cursor.x + (vars.cursor.tx - vars.cursor.x) * multiplier
		vars.cursor.y = vars.cursor.y + (vars.cursor.ty - vars.cursor.y) * multiplier
		vars.cursor2.x = vars.cursor2.x + (vars.cursor2.tx - vars.cursor2.x) * multiplier
		vars.cursor2.y = vars.cursor2.y + (vars.cursor2.ty - vars.cursor2.y) * multiplier
	end
end

function klondike:draw()
	local selection = vars.selection
	local handler = vars.handler
	local hand = vars.hand
	local control_bar = save.control_bar

	drawimage(assets.background, 0, 0)

	-- draw cards in slots
	local slots = vars.slots
	local slotsi

	for i = 1, 7 do
		slotsi = slots[i]
		for n = 1, #slotsi do
			self:draw_card(slotsi[n])
		end
	end

	-- draw cards in deck
	local deck = vars.deck
	local decki
	local deckl
	local to_draw

	-- if stack isn't empty, we need to try to draw it
	if #deck > 0 then
		-- if the first card in the stack is properly positioned, draw the fake stack graphic, for the illusion of height
		if deck[1].f == 1 then
			drawimage(assets.stack, ((deck[1].x - 20) // 2) * 2, ((deck[1].y) // 2) * 2)
		end
		to_draw = {}
		-- seeing which cards we should draw; from top to bottom
		for n = #deck, 1, -1 do
			decki = deck[n]
			-- if this is the first card, add it to the draw queue no matter what.
			if n == #deck then
				to_draw[#to_draw + 1] = n
			else
				-- if the X, flip, and rotation are aligned, and the Y positions are close enough,
				if deckl.x == decki.x and ((deckl.y >= decki.y - 2) and (deckl.y <= decki.y + 2)) and deckl.f == 1 then
					-- bottom of the visible stack! no more cards to draw
					break
				else
					-- this card will be visible. let's add it to the stack
					to_draw[#to_draw + 1] = n
				end
			end
			deckl = decki
		end
		-- now, actually draw the cards! only the ones we know we can see, though — from bottom to top.
		for n = #to_draw, 1, -1 do
			self:draw_card(deck[to_draw[n]])
		end
	end

	-- draw cards in reverse deck
	local deck_reverse = vars.deck_reverse
	local deck_reversei
	local deck_reversel

	-- if stack isn't empty, we need to try to draw it
	if #deck_reverse > 0 then
		-- if the first card in the stack is properly positioned, draw the fake stack graphic, for the illusion of height
		if deck_reverse[1].f == 1 then
			drawimage(assets.stack, ((deck_reverse[1].x - 20) // 2) * 2, ((deck_reverse[1].y) // 2) * 2)
		end
		to_draw = {}
		-- seeing which cards we should draw; from top to bottom
		for n = #deck_reverse, 1, -1 do
			deck_reversei = deck_reverse[n]
			-- if this is the first card, add it to the draw queue no matter what.
			if n == #deck_reverse then
				to_draw[#to_draw + 1] = n
			else
				-- if the X, flip, and rotation are aligned, and the Y positions are close enough,
				if deck_reversel.x == deck_reversei.x and ((deck_reversel.y >= deck_reversei.y - 2) and (deck_reversel.y <= deck_reversei.y + 2)) and deck_reversel.f == 1 then
					-- bottom of the visible stack! no more cards to draw
					break
				else
					-- this card will be visible. let's add it to the stack
					to_draw[#to_draw + 1] = n
				end
			end
			deck_reversel = deck_reversei
		end
		-- now, actually draw the cards! only the ones we know we can see, though — from bottom to top.
		for n = #to_draw, 1, -1 do
			self:draw_card(deck_reverse[to_draw[n]])
		end
	end

	-- draw cards in banks
	local banks = vars.banks
	local banksi
	local banksin
	local banksil

	for i = 1, 4 do
		-- get current stack
		banksi = banks[i]
		-- if stack isn't empty, we need to try to draw it
		if #banksi > 0 then
			-- if the first card in the stack is properly positioned, draw the fake stack graphic, for the illusion of height
			if banksi[1].f == 1 and banksi[1].r == 0 then
				drawimage(assets.stack, ((banksi[1].x - 20) // 2) * 2, ((banksi[1].y) // 2) * 2)
			end
			to_draw = {}
			-- seeing which cards we should draw; from top to bottom
			for n = #banksi, 1, -1 do
				banksin = banksi[n]
				-- if this is the first card, add it to the draw queue no matter what.
				if n == #banksi then
					to_draw[#to_draw + 1] = n
				else
					-- if the X, flip, and rotation are aligned, and the Y positions are close enough,
					if banksil.x == banksin.x and ((banksil.y >= banksin.y - 2) and (banksil.y <= banksin.y + 2)) and banksil.f == 1 and banksil.r == 0 then
						-- bottom of the visible stack! no more cards to draw
						break
					else
						-- this card will be visible. let's add it to the stack
						to_draw[#to_draw + 1] = n
					end
				end
				banksil = banksin
			end
			-- now, actually draw the cards! only the ones we know we can see, though — from bottom to top.
			for n = #to_draw, 1, -1 do
				self:draw_card(banksi[to_draw[n]])
			end
		end
	end

	-- drawing the cursor
	local cursor = vars.cursor
	local cursor2 = vars.cursor2

	drawimage(assets.cursor, (cursor2.x // 2) * 2, ((cursor2.y + value('anim_cursor')) // 2) * 2)
	drawimage(assets.cursor, (cursor.x // 2) * 2, ((cursor.y + value('anim_cursor')) // 2) * 2)

	-- draw cards in hand
	for i = #hand, 1, -1 do self:draw_card(hand[i]) end

	-- draw dialog box, if available
	if value('box') < 1 then
		setcolor(0, 0, 0, (-value('box') + 1) * 0.75, 'black')
		fillrect(0, 0, 400, 240)

		local box_offset = (value('box') * 200) + (control_bar and -10 or 0)

		drawimage(assets.box, 79, 39 + box_offset)

		if vars.handler == 'box_complete' then
			drawtext(pixolde_bold, text('box_complete'), 200, 80 + box_offset, center)
			drawtext(vars.box_selection == 1 and pixolde_bold or pixolde, text('box_newdeal'), 200, 110 + box_offset, center)
			drawtext(vars.box_selection == 2 and pixolde_bold or pixolde, text('box_replaydeal'), 200, 125 + box_offset, center)
			drawtext(vars.box_selection == 3 and pixolde_bold or pixolde, text('box_titlescreen'), 200, 140 + box_offset, center)
		elseif vars.handler == 'box_autocomplete' then
			drawtext(pixolde_bold, text('box_autocomplete'), 200, 65 + box_offset, center)
			drawtext(pixolde, text('box_autocomplete_desc'), 200, 85 + box_offset, center)
			drawtext(vars.box_selection == 1 and pixolde_bold or pixolde, text('box_sure'), 200, 140 + box_offset, center)
			drawtext(vars.box_selection == 2 and pixolde_bold or pixolde, text('box_nothanks'), 200, 155 + box_offset, center)
		elseif vars.handler == 'box_no_moves' then
			drawtext(pixolde_bold, text('box_no_moves'), 200, 65 + box_offset, center)
			drawtext(pixolde, text('box_no_moves_desc'), 200, 80 + box_offset, center)
			drawtext(vars.box_selection == 1 and pixolde_bold or pixolde, text('box_no_moves_new'), 200, 130 + box_offset, center)
			drawtext(vars.box_selection == 2 and pixolde_bold or pixolde, text('box_no_moves_same'), 200, 145 + box_offset, center)
			drawtext(vars.box_selection == 3 and pixolde_bold or pixolde, text('box_no_moves_no'), 200, 160 + box_offset, center)
		end
	end

	-- drawing additional metadata
	local extras = '  '
	local score_str = '  '
	local time_str
	local time_len

	if vars.scoring == 'standard' then
		extras = extras .. '⭐️ ' .. commalize(vars.score) .. '  '
		score_str = score_str .. '⭐️ ' .. commalize(vars.score) .. '  '
	elseif vars.scoring == 'vegas' or vars.scoring == 'vegas_cumulative' then
		extras = extras .. '⭐️ ' .. (vars.vegas_score < 0 and '-$' or '$') .. commalize(abs(vars.vegas_score)) .. '  '
		score_str = score_str ..  '⭐️ ' .. (vars.vegas_score < 0 and '-$' or '$') .. commalize(abs(vars.vegas_score)) .. '  '
	end
	local score_len = textwidth(pixolde_inverted, score_str)

	if save.timer then -- show timer
		local time = vars.time
		extras = extras .. '⏱️ ' .. floor(time / 60) .. ':' .. format('%02d', floor(time % 60)) .. '  '
		time_str = '⏱️ ' .. floor(time / 60) .. ':' .. format('%02d', floor(time % 60)) .. '  '
		time_len = textwidth(pixolde_inverted, time_str)
	end

	if save.move_count then -- show move counter
		extras = extras .. '🔄 ' .. commalize(vars.moves) .. '  '
	end

	if vars.deck_passes > 0 then -- if deck passes are limited, show how many are left
		extras = extras .. '🃏 ' .. commalize(vars.deck_passes_left) .. '  '
	end

	if extras ~= '  ' then -- draw if any metadata is shown
		setcolor(0, 0, 0, 1, 'black')
		fillrect(5, 200 + (save.control_bar and 0 or 20), vars.extras_width, 25, 5)
		setcolor(255, 255, 255, 1, 'black')
		drawtext(pixolde_inverted, extras, 6, 204 + (control_bar and 0 or 20))
		if time_len ~= nil and not vars.timer_ticking then
			setcolor(0, 0, 0, 0.5, 'black')
			fillrect(5 + score_len, 200 + (save.control_bar and 0 or 20), time_len, 25)
			setcolor(255, 255, 255, 1, 'black')
		end
	end

	if control_bar then
		local table = self:get_table_from_selection(true)

		-- drawing control bar
		setcolor(0, 0, 0, 1, 'black')
		fillrect(0, 220, 400, 20)
		setcolor(255, 255, 255, 1, 'black')

		-- parsing controls based on context
		local controls = ''
		if handler == '' or handler == 'animating' then
			controls = controls .. text('control_pleasewait')
		elseif handler == 'auto' then
			controls = controls .. text('control_auto')
		elseif find(handler, 'box') then
			controls = controls .. text('control_move_vert') .. text('control_select')
			if handler == 'box_autocomplete' then
				controls = controls .. text('control_back')
			end
		else
			if handler == 'playing' then
				if selection == 'deck' then
					if (vars.deck_passes_left > 0 or vars.deck_passes == 0) and (not vars.reversing_deck) then
						if #vars.deck > 0 then
							controls = controls .. text('control_draw')
						else
							if #vars.deck_reverse > 0 then
								controls = controls .. text('control_refill')
							end
						end
					end
				elseif selection == 'deck_reverse' then
					if #vars.deck_reverse > 0 and (not vars.reversing_deck) then
						controls = controls .. text('control_pick')
					end
				elseif #table > 0 then
					if table[#table].tf == 1 then
						controls = controls .. text('control_pick')
					else
						controls = controls .. text('control_flip')
					end
				end

				if save.undo and vars.undo_history[1] ~= nil and not vars.reversing_deck then
					controls = controls .. text('control_undo')
				end
			else
				if (handler == selection) and (#table > 0 and table[#table].tf == 1) and (find(handler, 'slot') or #hand == 0) then
					controls = controls .. text('control_pick')
				elseif #hand > 0 and selection ~= handler then
					if find(selection, 'bank') then
						if #table == 0 then
							if hand[#hand].i == 1 then
								controls = controls .. text('control_put')
							end
						else
							if (table[#table].t == hand[#hand].t) and (table[#table].i + 1 == hand[#hand].i) then
								controls = controls .. text('control_put')
							end
						end
					elseif find(selection, 'slot') then
						if #table == 0 then
							if hand[#hand].i == 13 or save.klondike_stack_anywhere then
								controls = controls .. text('control_put')
							end
						else
							if (self:check_stack_validity(hand[#hand], table[#table])) then
								controls = controls .. text('control_put')
							end
						end
					end
				end
				controls = controls .. text('control_put_back')
			end
			controls = controls .. text('control_settings')
		end
		drawtext(pixolde_inverted, controls, 5, 223)

		local time = gettime()
		local hour = time.hour
		local minute = time.minute
		drawtext(pixolde_inverted, (is24hour() and (format("%02d:%02d", hour, minute)) or (format("%01d:%02d", ((hour % 12) == 0 and 12 or (hour % 12)), minute)) .. (hour < 12 and 'a' or 'p')), 373, 223, right)

		local bat_stat = pd.getPowerStatus()
		if bat_stat.charging then
			if bat_stat.screws then
				drawimagetable(assets.battery, 7, 380, 225)
			else
				drawimagetable(assets.battery, 6, 380, 225)
			end
		else
			local battery = pd.getBatteryPercentage()
			drawimagetable(assets.battery, ceil(battery / 20), 380, 225)
		end
	else
		setcolor(255, 255, 255, 1, 'black')
	end
end

function klondike:get_table_from_selection(cursor)
	local table
	local modifier
	if vars.selection == 'deck' and cursor then
		table = vars.deck
	elseif vars.selection == 'deck_reverse' then
		table = vars.deck_reverse
	elseif vars.selection == 'bank1' then
		table = vars.banks[1]
		modifier = 1
	elseif vars.selection == 'bank2' then
		table = vars.banks[2]
		modifier = 2
	elseif vars.selection == 'bank3' then
		table = vars.banks[3]
		modifier = 3
	elseif vars.selection == 'bank4' then
		table = vars.banks[4]
		modifier = 4
	elseif vars.selection == 'slot1' then
		table = vars.slots[1]
		modifier = 1
	elseif vars.selection == 'slot2' then
		table = vars.slots[2]
		modifier = 2
	elseif vars.selection == 'slot3' then
		table = vars.slots[3]
		modifier = 3
	elseif vars.selection == 'slot4' then
		table = vars.slots[4]
		modifier = 4
	elseif vars.selection == 'slot5' then
		table = vars.slots[5]
		modifier = 5
	elseif vars.selection == 'slot6' then
		table = vars.slots[6]
		modifier = 6
	elseif vars.selection == 'slot7' then
		table = vars.slots[7]
		modifier = 7
	end
	return table, cursor and modifier
end

function klondike:get_table_from_handler(cursor)
	local table
	local modifier
	if vars.handler == 'deck_reverse' then
		table = vars.deck_reverse
	elseif vars.handler == 'bank1' then
		table = vars.banks[1]
		modifier = 1
	elseif vars.handler == 'bank2' then
		table = vars.banks[2]
		modifier = 2
	elseif vars.handler == 'bank3' then
		table = vars.banks[3]
		modifier = 3
	elseif vars.handler == 'bank4' then
		table = vars.banks[4]
		modifier = 4
	elseif vars.handler == 'slot1' then
		table = vars.slots[1]
		modifier = 1
	elseif vars.handler == 'slot2' then
		table = vars.slots[2]
		modifier = 2
	elseif vars.handler == 'slot3' then
		table = vars.slots[3]
		modifier = 3
	elseif vars.handler == 'slot4' then
		table = vars.slots[4]
		modifier = 4
	elseif vars.handler == 'slot5' then
		table = vars.slots[5]
		modifier = 5
	elseif vars.handler == 'slot6' then
		table = vars.slots[6]
		modifier = 6
	elseif vars.handler == 'slot7' then
		table = vars.slots[7]
		modifier = 7
	end
	return table, cursor and modifier
end

function klondike:get_handler_from_table(table)
	local handler
	if table == vars.deck_reverse then
		handler = 'deck_reverse'
	elseif table == vars.banks[1] then
		handler = 'bank1'
	elseif table == vars.banks[2] then
		handler = 'bank2'
	elseif table == vars.banks[3] then
		handler = 'bank3'
	elseif table == vars.banks[4] then
		handler = 'bank4'
	elseif table == vars.slots[1] then
		handler = 'slot1'
	elseif table == vars.slots[2] then
		handler = 'slot2'
	elseif table == vars.slots[3] then
		handler = 'slot3'
	elseif table == vars.slots[4] then
		handler = 'slot4'
	elseif table == vars.slots[5] then
		handler = 'slot5'
	elseif table == vars.slots[6] then
		handler = 'slot6'
	elseif table == vars.slots[7] then
		handler = 'slot7'
	end
	return handler
end

-- A button action
function klondike:pick_card(crank)
	local selection_table = self:get_table_from_selection()
	local hand = vars.hand
	if (vars.handler == 'playing' or vars.handler == vars.selection) and (#selection_table > 0) and (find(vars.handler, 'slot') or (not find(vars.handler, 'slot')) and #hand == 0) then
		if (selection_table[#selection_table].tf == 1) then
			if (vars.selection == 'deck_reverse' and not vars.reversing_deck) or (vars.selection ~= 'deck_reverse') then
				-- We're picking up a new card! (and adding it to the stack, if necessary)
				vars.timer_ticking = true
				randomizecardsfx(pick1, pick2, pick3, pick4, pick5)
				vars.handler_x = selection_table[#selection_table].tx
				selection_table[#selection_table].ty = 200
				table.insert(hand, selection_table[#selection_table])
				table.remove(selection_table, #selection_table)
				for i = 1, #hand do
					hand[i].tx = (200 - (((i - 0.5) - (#hand / 2)) * (15))) + (vars.extras_width / 2)
				end
				vars.handler = vars.selection
				if find(vars.handler, 'slot') then
					for i = 1, #selection_table do
						selection_table[i].ty = 80 + ((i - 1) * ((save.control_bar and 75 or 100) / #selection_table))
					end
				end
			end
		elseif (selection_table[#selection_table].tf ~= 1) and not vars.flip and vars.handler == 'playing' then
			-- We're flipping an un-flipped card over!
			randomizecardsfx(put1, put2, put3, put4, put5)
			selection_table[#selection_table].tf = 1
			vars.score += 5
			self:extras_width()
		else
			if not crank or not vars.crank_doink_protect then
				vars.crank_doink_protect = true
				playsound(doink)
			end
		end
	elseif #hand > 0 and vars.selection ~= vars.handler then -- prevent king-starting slots from being put back immediately on one bonus press
		-- We're dropping the entire stack in a new place
		if find(vars.selection, 'bank') and #hand == 1 then
			if #selection_table == 0 then
				if hand[#hand].i == 1 then
					self:put_card_down(selection_table)
				end
			else
				if (selection_table[#selection_table].t == hand[#hand].t) and (selection_table[#selection_table].i + 1 == hand[#hand].i) then
					self:put_card_down(selection_table)
				end
			end
		elseif find(vars.selection, 'slot') then
			if #selection_table == 0 then
				if hand[#hand].i == 13 or save.klondike_stack_anywhere then
					self:put_card_down(selection_table)
				end
			else
				if (self:check_stack_validity(hand[#hand], selection_table[#selection_table])) then
					self:put_card_down(selection_table)
				end
			end
		end
	else -- nothing doing
		if not crank or not vars.crank_doink_protect then
			vars.crank_doink_protect = true
			playsound(doink)
		end
	end
	self:sort_card()
end

-- if match is true, we're putting the card somewhere new (A button action on card match)
-- if match is false, we're putting it back down where it came from (B button action)
function klondike:put_card_down(match, saving)
	local selection_table = self:get_table_from_handler(true)
	local _, modifier = self:get_table_from_selection(true)
	local hand = vars.hand
	if not saving then
		randomizecardsfx(put1, put2, put3, put4, put5)
	end
	vars.crank_doink_protect = false
	if match ~= nil then
		local existingstack = true
		if #selection_table > 0 and selection_table[#selection_table].tf ~= 1 then
			existingstack = false
			if vars.flip then
				selection_table[#selection_table].tf = 1
				vars.score += 5
			end
		end
		if find(vars.handler, 'slot') then
			for i = 1, #selection_table do
				selection_table[i].ty = 80 + ((i - 1) * ((save.control_bar and 75 or 100) / #selection_table))
			end
		end
		selection_table = match

		-- calculating X placement of cards to be put down
		local table_len = #selection_table
		if table_len == 0 then
			if find(vars.selection, 'bank') then
				vars.handler_x = 150 + (modifier * 50)
			elseif find(vars.selection, 'slot') then
				vars.handler_x = 200 + ((modifier - 4) * 50)
			end
		else
			vars.handler_x = selection_table[table_len].tx
		end

		local score_change = 0
		local vegas_score_change = 0

		if vars.handler == 'deck_reverse' and find(vars.selection, 'slot') then
			score_change = 5
		elseif vars.handler == 'deck_reverse' and find(vars.selection, 'bank') then
			score_change = 10
			vegas_score_change = 5
		elseif find(vars.handler, 'slot') and find(vars.selection, 'bank') then
			score_change = 10
			vegas_score_change = 5
		elseif find(vars.handler, 'bank') and find(vars.selection, 'slot') then
			if vars.score < 15 then
				score_change = -vars.score
			else
				score_change = -15
			end
			vegas_score_change = -5
		end

		vars.score += score_change
		vars.vegas_score += vegas_score_change
		if vars.score < 0 then vars.score = 0 end

		vars.moves += 1
		save.total_moves_klondike += 1

		self:extras_width()

		table.insert(vars.undo_history, {type = 'move_card', whereitisnow = selection_table, itsposition = #selection_table + 1, whereitshouldgo = self:get_table_from_handler(true), whereitisnow_existingstack = existingstack, handler = vars.handler, score_change = score_change, vegas_score_change = vegas_score_change})
		-- truncate undo table if it's above the undo limit
		if vars.undo_limit > 0 and #vars.undo_history > vars.undo_limit then table.remove(vars.undo_history, 1) end
	end
	for i = 1, #hand do
		hand[#hand].tx = vars.handler_x
		if find(match ~= nil and vars.selection or vars.handler, 'slot') then
			hand[#hand].ty = 80 + (#selection_table * 10)
		else
			hand[#hand].ty = 15 - (#selection_table * 0.2)
		end
		table.insert(selection_table, hand[#hand])
		table.remove(hand, #hand)
		if #hand == 0 and find(match ~= nil and vars.selection or vars.handler, 'slot') then
			for n = 1, #selection_table do
				selection_table[n].ty = 80 + ((n - 1) * ((save.control_bar and 75 or 100) / #selection_table))
			end
		end
	end
	vars.handler = 'playing'
	self:sort_card()
	self:check_win()
end

-- sorts reverse deck in multi-card play
function klondike:sort_card()
	local deck_reverse = vars.deck_reverse
	-- move other cards into neat stack on far left edge
	for i = 0, #deck_reverse do
		if i ~= 0 then deck_reverse[i].tx = 100 end
	end
	if vars.deck_draw == 3 then
		-- making sure the X alignment is OK regardless of deck size
		if #deck_reverse >= 3 then
			deck_reverse[#deck_reverse - 1].tx = 125
			deck_reverse[#deck_reverse].tx = 150
		elseif #deck_reverse == 2 then
			deck_reverse[#deck_reverse].tx = 125
		end
	elseif vars.deck_draw == 2 then
		-- making sure the X alignment is OK regardless of deck size
		if #deck_reverse >= 2 then
			deck_reverse[#deck_reverse].tx = 125
		end
	end
end

-- same as sort_card, but uses the live X values of the reverse deck, which snaps them into position instantly. used for re-initializing a saved game
function klondike:sort_card_instant()
	local deck_reverse = vars.deck_reverse
	-- move other cards into neat stack on far left edge
	for i = 0, #deck_reverse do
		if i ~= 0 then deck_reverse[i].x = 100 end
	end
	if vars.deck_draw == 3 then
		-- making sure the X alignment is OK regardless of deck size
		if #deck_reverse >= 3 then
			deck_reverse[#deck_reverse - 1].x = 125
			deck_reverse[#deck_reverse].x = 150
		elseif #deck_reverse == 2 then
			deck_reverse[#deck_reverse].x = 125
		end
	elseif vars.deck_draw == 2 then
		-- making sure the X alignment is OK regardless of deck size
		if #deck_reverse >= 2 then
			deck_reverse[#deck_reverse].x = 125
		end
	end
end

-- TODO: figure out a way to stop the crank-to-complete from getting stuck on a given loop of moves
-- check first-level moves for the cards at the top of the stacks on the tableau
function klondike:top_level_moves(slots)
	if #vars.deck_reverse > 0 and not vars.reversing_deck then
		local go = self:first_level_move_banks(vars.deck_reverse[#vars.deck_reverse], false, vars.deck_reverse, #vars.deck_reverse)
		if go then return true end
		if slots then
			go = self:first_level_move_slots(vars.deck_reverse[#vars.deck_reverse], false, vars.deck_reverse, #vars.deck_reverse)
			if go then return true end
		end
	end
	-- check for banks first,
	for i = 1, 7 do
		if #vars.slots[i] > 0 then
			local go = self:first_level_move_banks(vars.slots[i][#vars.slots[i]], false, vars.slots[i], #vars.slots[i])
			if go then return true end
		end
	end
	-- then for slots, if needed.
	if slots then
		for i = 1, 7 do
			if #vars.slots[i] > 0 then
				local go = self:first_level_move_slots(vars.slots[i][#vars.slots[i]], false, vars.slots[i], #vars.slots[i])
				if go then return true end
			end
		end
	end
	return false
end

-- check first-level moves for entire stacks on the tableau, working from the bottom to the top
function klondike:stack_level_moves()
	if #vars.deck_reverse > 0 and not vars.reversing_deck then
		local go = self:first_level_move_banks(vars.deck_reverse[#vars.deck_reverse], false, vars.deck_reverse, #vars.deck_reverse)
		if go then return end
		go = self:first_level_move_slots(vars.deck_reverse[#vars.deck_reverse], false, vars.deck_reverse, #vars.deck_reverse)
		if go then return end
	end
	-- check for banks first,
	for i = 1, 7 do
		if #vars.slots[i] > 0 then
			local face_up_cards = 0
			for n = 1, #vars.slots[i] do
				if vars.slots[i][n].tf == 1 then
					face_up_cards += 1
				end
			end
			for j = #vars.slots[i] - (face_up_cards - 1), #vars.slots[i] do
				local go = self:first_level_move_banks(vars.slots[i][j], true, vars.slots[i], j)
				if go then return end
			end
		end
	end
	-- then for slots.
	for i = 1, 7 do
		if #vars.slots[i] > 0 then
			local face_up_cards = 0
			for n = 1, #vars.slots[i] do
				if vars.slots[i][n].tf == 1 then
					face_up_cards += 1
				end
			end
			for j = #vars.slots[i] - (face_up_cards - 1), #vars.slots[i] do
				local go = self:first_level_move_slots(vars.slots[i][j], true, vars.slots[i], j)
				if go then return end
			end
		end
	end
end

-- analyzing available first-level moves for a single card
-- "first-level move" — given the cards available on-screen right now, what can we do with them?
function klondike:first_level_move_banks(card, is_stack, selection_table, order)
	-- if the card is a stack of multiple, don't attempt to put it in a bank.
	if (not is_stack) or (order == #selection_table) then
		local move_card_into = 0

		-- if card is not an ace, check to see if it can fit into any of the existing tables
		if card.i > 1 then
			for i = 1, 4 do
				if #vars.banks[i] > 0 then
					local compare_card = vars.banks[i][#vars.banks[i]]
					if (card.t == compare_card.t) and (compare_card.i + 1 == card.i) then
						move_card_into = i
						break
					end
				end
			end
		elseif card.i == 1 then
			-- if card is an ace, see if there's a nice empty slot for it to go into, based on the user's setting.
			if save.klondike_ace_order == 0 then -- no order
				-- find the leftmost empty bank, and shove it in there
				for i = 1, 4 do
					if #vars.banks[i] == 0 then
						move_card_into = i
						break
					end
				end
			else -- we should sort the card somehow
				-- getting this card's suit
				local card_suit
				local suit = card.t
				if suit == 'hearts' or suit == 'diamonds' then
					card_suit = 'red'
				elseif suit == 'clubs' or suit == 'spades' then
					card_suit = 'black'
				end

				-- getting info on what's already in the banks
				local banks_filled = 0
				local bank_colors = {'none', 'none', 'none', 'none'}

				for i = 1, 4 do
					if #vars.banks[i] > 0 then
						banks_filled += 1
						local suit = vars.banks[i][1].t
						if suit == 'hearts' or suit == 'diamonds' then
							bank_colors[i] = 'red'
						elseif suit == 'clubs' or suit == 'spades' then
							bank_colors[i] = 'black'
						end
					end
				end

				if banks_filled == 0 then
					-- nothing in the banks at all, just move this card into the leftmost slot
					move_card_into = 1
				elseif banks_filled == 1 or banks_filled == 2 then
					-- compare with the card in the banks already
					for i = 1, 4 do
						if save.klondike_ace_order == 1 then -- match suits (RRBB; BBRR)
							if bank_colors[i] == card_suit then
								-- if the card is the same color, attempt to place this card next to it (without bridging the center).
								if i == 1 and bank_colors[2] == 'none' then
									move_card_into = 2
								elseif i == 2 and bank_colors[1] == 'none' then
									move_card_into = 1
								elseif i == 3 and bank_colors[4] == 'none' then
									move_card_into = 4
								elseif i == 4 and bank_colors[3] == 'none' then
									move_card_into = 3
								end
							elseif bank_colors[i] == ((card_suit == 'red' and 'black') or 'red') then
								-- if the card is an alternating color, attempt to place this card on the opposite side of the center.
								if i == 1 or i == 2 then
									for n = 3, 4 do
										if bank_colors[n] == 'none' then
											move_card_into = n
											break
										end
									end
								elseif i == 3 or i == 4 then
									for n = 1, 2 do
										if bank_colors[n] == 'none' then
											move_card_into = n
											break
										end
									end
								end
							end
						elseif save.klondike_ace_order == 2 then -- alternate suits (RBRB; BRBR)
							if bank_colors[i] == ((card_suit == 'red' and 'black') or 'red') then
								-- if the card is an alternating color, place this card one space away from it.
								if (i - 1 > 0) and (bank_colors[i - 1] == 'none') then
									move_card_into = i - 1
									break
								elseif (i + 1 < 5) and (bank_colors[i + 1] == 'none') then
									move_card_into = i + 1
									break
								end
							elseif bank_colors[i] == card_suit then
								-- if this card is the same color, place this card two spaces away from it.
								if (i - 2 > 0) and (bank_colors[i - 2] == 'none') then
									move_card_into = i - 2
									break
								elseif (i + 2 < 5) and (bank_colors[i + 2] == 'none') then
									move_card_into = i + 2
									break
								end
							end
						end
					end

					-- if it didn't find an eligible match somehow (such as a bunk card state), fall back to default behavior.
					if move_card_into == 0 then
						for i = 1, 4 do
							if bank_colors[i] == 'none' then
								move_card_into = i
								break
							end
						end
					end
				elseif banks_filled == 3 then
					-- move this card into the only remaining bank.
					for i = 1, 4 do
						if bank_colors[i] == 'none' then
							move_card_into = i
							break
						end
					end
				end
			end
		end

		if move_card_into > 0 then
			vars.timer_ticking = true

			local existingstack = true
			if #selection_table > 1 and selection_table[#selection_table - 1].tf ~= 1 then
				existingstack = false
			end

			-- score change for move to banks
			local score_change = 10
			local vegas_score_change = 5

			-- score change if new card is revealed in tableau
			if (order - 1 > 0) and (selection_table[order - 1].tf ~= 1) and vars.flip then
				vars.score += 5
			end

			vars.score += score_change
			vars.vegas_score += vegas_score_change

			-- add undo step
			table.insert(vars.undo_history, {type = 'move_card', whereitisnow = vars.banks[move_card_into], itsposition = #vars.banks[move_card_into] + 1, whereitshouldgo = selection_table, whereitisnow_existingstack = existingstack, handler = self:get_handler_from_table(selection_table), score_change = score_change, vegas_score_change = vegas_score_change})
			-- truncate undo table if it's above the undo limit
			if vars.undo_limit > 0 and #vars.undo_history > vars.undo_limit then table.remove(vars.undo_history, 1) end

			-- move card
			selection_table[#selection_table].tx = 150 + (move_card_into * 50)
			selection_table[#selection_table].ty = 15 - (#vars.banks[move_card_into] * 0.2)
			table.insert(vars.banks[move_card_into], card)
			table.remove(selection_table, #selection_table)

			-- re-fit the table that the card came from
			if #selection_table > 0 and selection_table ~= vars.deck_reverse then
				if vars.flip then
					selection_table[#selection_table].tf = 1
				end
				for i = 1, #selection_table do
					selection_table[i].ty = 80 + ((i - 1) * ((save.control_bar and 75 or 100) / #selection_table))
				end
			end

			randomizecardsfx(put1, put2, put3, put4, put5)

			vars.moves += 1
			save.total_moves_klondike += 1

			self:extras_width()
			self:sort_card()
			self:check_win()
			return true
		end
	end
	return false
end

function klondike:first_level_move_slots(card, is_stack, selection_table, order)
	for i = 1, 7 do
		-- check validity against top card in stack
		-- also allow if the slot is empty and the card is a king
		if (#vars.slots[i] > 0 and self:check_stack_validity(card, vars.slots[i][#vars.slots[i]])) or (#vars.slots[i] == 0 and card.i == 13) then
			vars.timer_ticking = true

			-- calculate if there's an existing stack at the destination, for undo
			local existingstack = true
			if order ~= nil then
				if ((#selection_table > order) or (order > 1)) and (order - 1 > 0) and selection_table[order - 1].tf ~= 1 then
					existingstack = false
				end
			end

			local score_change = 0
			if selection_table == vars.deck_reverse then
				-- add score if card is coming in from deck
				score_change = 5
			elseif (order - 1 > 0) and (selection_table[order - 1].tf ~= 1) and vars.flip then
				-- add score if new card is revealed in tableau
				vars.score += 5
			end
			vars.score += score_change

			-- add undo step
			table.insert(vars.undo_history, {type = 'move_card', whereitisnow = vars.slots[i], itsposition = #vars.slots[i] + 1, whereitshouldgo = selection_table, whereitisnow_existingstack = existingstack, handler = self:get_handler_from_table(selection_table), score_change = score_change})
			-- truncate undo table if it's above the undo limit
			if vars.undo_limit > 0 and #vars.undo_history > vars.undo_limit then table.remove(vars.undo_history, 1) end

			-- move card(s)
			local order_end = #selection_table
			for n = (order ~= nil and order or order_end), order_end do
				selection_table[n].tx = (i * 50)
				selection_table[n].ty = 80 + (#vars.slots[i] * 10)
				table.insert(vars.slots[i], selection_table[n])
			end
			for n = (order ~= nil and order or order_end), order_end do
				table.remove(selection_table, #selection_table)
			end

			-- re-fit the table that the card came from
			if #selection_table > 0 and selection_table ~= vars.deck_reverse then
				if vars.flip then
					selection_table[#selection_table].tf = 1
				end
				for n = 1, #selection_table do
					selection_table[n].ty = 80 + ((n - 1) * ((save.control_bar and 75 or 100) / #selection_table))
				end
			end

			-- re-fit the table that the card is going into
			for n = 1, #vars.slots[i] do
				vars.slots[i][n].ty = 80 + ((n - 1) * ((save.control_bar and 75 or 100) / #vars.slots[i]))
			end

			randomizecardsfx(put1, put2, put3, put4, put5)

			vars.moves += 1
			save.total_moves_klondike += 1

			self:extras_width()
			self:sort_card()
			return true
		end
	end
	return false
end

-- check validity of stack in the tableau. card1 will be stacked on top of card2.
function klondike:check_stack_validity(card1, card2)
	local valid = false
	-- check if the suit is alternating color
	if ((card1.t == 'diamonds' or card1.t == 'hearts') and (card2.t == 'spades' or card2.t == 'clubs')) or ((card1.t == 'spades' or card1.t == 'clubs') and (card2.t == 'diamonds' or card2.t == 'hearts')) then
		-- check if both cards are actually facing up
		if card1.tf == 1 and card2.tf == 1 then
			-- check if the number is sequential
			if card2.i - 1 == card1.i then
				valid = true
			end
		end
	end
	return valid
end

function klondike:playing()
	return vars ~= nil and vars.box_moving ~= nil and vars.redealing ~= nil and ((vars.handler ~= '' and vars.handler ~= 'animating') and (vars.handler ~= 'auto') and not (find(vars.handler, 'box') and not vars.box_moving) and (not vars.redealing))
end

function klondike:save_game()
	-- saving all the variables for later! yummy yummy yummy.
	if self:playing() then
		self:put_card_down(nil, true)
	end
	save.snapshot = deepcopy(vars)
	savegame()
end

function klondike:undo()
	if save.undo and #vars.undo_history > 0 and not vars.reversing_deck then
		local entry = vars.undo_history[#vars.undo_history]
		save.total_undos_klondike += 1
		if entry.type == 'reverse_deck' then
			local deck = vars.deck
			local deck_reverse = vars.deck_reverse
			local score_change = entry.score_change

			randomizecardsfx(fan1, fan2, fan3, fan4, fan5)
			vars.reversing_deck = true
			vars.reversing_deck_undo = true

			vars.score += score_change

			for i = 1, #deck do
				afterdelay('deck_reverse' .. i, (i * 10) / (save.anim_speed / 100), function()
					if not transitioning and not vars.redealing then
						deck[#deck].tf = 1
						deck[#deck].tx = 100
						deck[#deck].ty = (15 - (#deck_reverse * 0.2))
						table.insert(deck_reverse, deck[#deck])
						table.remove(deck, #deck)
						if #deck == 0 then
							if not transitioning and not vars.redealing then
								vars.reversing_deck = false
								vars.reversing_deck_undo = false
								self:sort_card()
								if vars.qfqadr then
									if vars.handler ~= 'auto' and vars.handler ~= '' and vars.handler ~= 'animating' then
										self:save_game()
									end
									scenemanager:transitionsceneback(title)
								end
							end
						end
					end
				end)
			end
		elseif entry.type == 'deck' then
			local deck = vars.deck
			local deck_reverse = vars.deck_reverse
			local cards_flipped = entry.cards_flipped

			randomizecardsfx(put1, put2, put3, put4, put5)

			if vars.deck_passes ~= 0 and #deck == 0 then
				vars.deck_passes_left += 1
				save.total_deck_passes_klondike -= 1
				self:extras_width()
			end
			for i = 1, cards_flipped do
				deck_reverse[#deck_reverse].tf = 0
				deck_reverse[#deck_reverse].tx = 50
				deck_reverse[#deck_reverse].ty = (15 - (#deck * 0.2))
				table.insert(deck, deck_reverse[#deck_reverse])
				table.remove(deck_reverse, #deck_reverse)
			end
			self:sort_card()
		elseif entry.type == 'move_card' then
			randomizecardsfx(put1, put2, put3, put4, put5)

			local now = entry.whereitisnow
			local pos = entry.itsposition
			local go = entry.whereitshouldgo
			local stack = entry.whereitisnow_existingstack
			local handler = entry.handler
			local score_change = entry.score_change
			local vegas_score_change = entry.vegas_score_change

			vars.score -= score_change
			if vars.score < 0 then vars.score = 0 end

			if vegas_score_change ~= nil then
				vars.vegas_score -= vegas_score_change
			end

			-- un-flip card in stack if it was revealed by this move
			if (#go > 0 and not stack) and go[#go].tf == 1 then
				go[#go].tf = 0
				vars.score -= 5
				if vars.score < 0 then vars.score = 0 end
			end

			-- calculate X placement
			local calc_x = 0

			local table_len = #go
			if table_len == 0 then
				if find(handler, 'bank') then
					calc_x = 150 + ((string.sub(handler, -1)) * 50)
				elseif find(handler, 'slot') then
					calc_x = 200 + ((string.sub(handler, -1) - 4) * 50)
				elseif find(handler, 'deck_reverse') then
					calc_x = 100
				end
			else
				calc_x = go[table_len].tx
			end

			local now_len = #now
			for i = pos, now_len do
				now[pos].tx = calc_x
				-- calculate Y placement
				if find(handler, 'slot') then
					now[pos].ty = 80 + (#go * 10)
				else
					now[pos].ty = 15 - (#go * 0.2)
				end
				table.insert(go, now[pos])
				table.remove(now, pos)
				if i == now_len then
					local go_handler = self:get_handler_from_table(go)
					local now_handler = self:get_handler_from_table(now)
					if find(go_handler, 'slot') then
						for n = 1, #go do
							go[n].ty = 80 + ((n - 1) * ((save.control_bar and 75 or 100) / #go))
						end
					end
					if find(now_handler, 'slot') then
						for n = 1, #now do
							now[n].ty = 80 + ((n - 1) * ((save.control_bar and 75 or 100) / #now))
						end
					end
				end
			end
			if find(handler, 'deck_reverse') then
				self:sort_card()
			end
		end
		table.remove(vars.undo_history, #vars.undo_history)
		vars.moves -= 1
		self:extras_width()
	end
end

-- TODO: implement catch for if game gets stuck while doing auto-complete (2- or 3-draw).
function klondike:auto(skip_tableau, timer_delay)
	vars.handler = 'auto'

	timer_delay = timer_delay or 100
	if timer_delay < 5 then timer_delay = 5 end -- baseline minimum timeframe

	afterdelay('auto_step', timer_delay, function()
		if not transitioning and not vars.redealing then -- halt processing if the game is transitioning out
			local do_deck_check = skip_tableau or false
			local move
			local won

			if not skip_tableau then
				move = self:top_level_moves(false)

				if move then
					timer_delay = max(10, timer_delay - 10)
					won = self:check_win()

					if not won then
						self:auto(false, timer_delay)
					end
				else
					do_deck_check = true
				end
			end

			if do_deck_check then
				local deck = vars.deck
				local deck_reverse = vars.deck_reverse
				if #deck == 0 and (vars.deck_passes_left > 0 or vars.deck_passes == 0) and #deck_reverse > 0 then
					randomizecardsfx(fan1, fan2, fan3, fan4, fan5)
					vars.reversing_deck = true

					if vars.deck_draw == 1 then
						if vars.score < 100 then
							vars.score = 0
						else
							vars.score -= 100
						end
					elseif vars.deck_draw == 2 then
						if vars.score < 50 then
							vars.score = 0
						else
							vars.score -= 50
						end
					elseif vars.deck_draw == 3 then
						if vars.score < 20 then
							vars.score = 0
						else
							vars.score -= 20
						end
					end

					for i = 1, #deck_reverse do
						deck_reverse[#deck_reverse].tf = 0
						deck_reverse[#deck_reverse].tx = 50
						deck_reverse[#deck_reverse].ty = (15 - (#deck * 0.2))
						table.insert(deck, deck_reverse[#deck_reverse])
						table.remove(deck_reverse, #deck_reverse)
						if #deck_reverse == 0 then
							vars.reversing_deck = false
						end
					end
				elseif #deck > 0 then
					randomizecardsfx(pick1, pick2, pick3, pick4, pick5)
					local cards_flipped = 1
					if vars.deck_draw == 1 then -- 1-draw game
						deck[#deck].tf = 1
						deck[#deck].tx = 100
						deck[#deck].ty = (15 - (#deck_reverse * 0.2))
						table.insert(deck_reverse, deck[#deck])
						table.remove(deck, #deck)
					else -- 3-draw game
						cards_flipped = min(#deck, vars.deck_draw)
						for i = 1, min(#deck, vars.deck_draw) do
							deck[#deck].tf = 1
							deck[#deck].tx = 100
							deck[#deck].ty = (15 - (#deck_reverse * 0.2))
							table.insert(deck_reverse, deck[#deck])
							table.remove(deck, #deck)
						end
						self:sort_card()
					end
					if vars.deck_passes ~= 0 and #deck == 0 then
						vars.deck_passes_left -= 1
						save.total_deck_passes_klondike += 1
						self:extras_width()
					end
				end
				vars.moves += 1
				save.total_moves_klondike += 1

				self:extras_width()

				self:auto(false, timer_delay)
			end
		end
	end)
end

function klondike:check_win()
	won = true
	for i = 1, 4 do
		if #vars.banks[i] ~= 13 then
			won = false
		end
	end
	if won then
		self:win()
	end
	return won
end

-- TODO: add waterfall on win
function klondike:win()
	if not vars.won then
		vars.won = true

		-- awarding time-based score bonus
		if vars.time >= 30 then
			vars.score += floor(700,000 / vars.time)
			self:extras_width()
		end

		-- adjusting stats
		if vars.score > save.score_klondike then
			save.score_klondike = vars.score
		end
		save.games_won_klondike += 1
		if vars.time < save.best_time_klondike or save.best_time_klondike == 0 then
			save.best_time_klondike = vars.time
		end
		if vars.moves < save.lowest_moves_klondike or save.lowest_moves_klondike == 0 then
			save.lowest_moves_klondike = vars.moves
		end
		if (vars.deck_passes - vars.deck_passes_left) < save.least_deck_passes_klondike or save.least_deck_passes_klondike == 0 then
			save.least_deck_passes_klondike = (vars.deck_passes - vars.deck_passes_left)
		end

		if catalog and save.global then
			queued_score = vars.score
			queued_moves = vars.moves
			queued_time = floor(vars.time)
			pd.scoreboards.addScore('klondikedailyscore', queued_score)
			pd.scoreboards.addScore('klondikescore', queued_score)
			pd.scoreboards.addScore('klondikebesttime', queued_time)
			pd.scoreboards.addScore('klondikelowestmoves', queued_moves)
		end

		vars.handler = ''
		save.snapshot = nil
		vars.cursor.ty = 240
		afterdelay('windelay', 500, function()
			set_music_level(3)
			set_music_volume(0.25)
			playsound(win)
			afterdelay('unduck_volume', 2300, function()
				if vars.handler == 'box_complete' then
					set_music_volume(1, 700)
				end
			end)
			vars.handler = 'box_complete'
			vars.box_selection = 1
			resettimer('box', 150, value('box'), 0, 'outSine', function()
				vars.box_moving = false
			end)
		end)
	end
end

function klondike:redeal(same, won)
	won = won or false
	set_music_level(1)

	vars.handler = ''
	vars.redealing = true
	save.snapshot = nil

	if save.anim_speed > 0 then randomizecardsfx(fan1, fan2, fan3, fan4, fan5) end

	vars.cursor.ty = 240
	vars.handler = ''
	for i = 1, 7 do
		if i <= 4 then
			for n = 1, #vars.banks[i] do
				vars.banks[i][n].tx = 200
				vars.banks[i][n].ty = 240
				vars.banks[i][n].tf = 0
			end
		end
		for n = 1, #vars.slots[i] do
			vars.slots[i][n].tx = 200
			vars.slots[i][n].ty = 240
			vars.slots[i][n].tf = 0
		end
	end
	for i = 1, #vars.deck do
		vars.deck[i].tx = 200
		vars.deck[i].ty = 240
		vars.deck[i].tf = 0
	end
	for i = 1, #vars.deck_reverse do
		vars.deck_reverse[i].tx = 200
		vars.deck_reverse[i].ty = 240
		vars.deck_reverse[i].tf = 0
	end
	for i = 1, #vars.hand do
		vars.hand[i].tx = 200
		vars.hand[i].ty = 240
		vars.hand[i].tf = 0
	end
	afterdelay('redeal', 600 / (save.anim_speed / 100), function()
		scenemanager:switchscene(klondike, same and vars.deal, false, ((vars.scoring == 'vegas_cumulative') and vars.vegas_score or nil))
	end)
end

-- calculate width of 'extras' bar at bottom of t' screen
function klondike:extras_width()
	local extras = '  '
	if vars.scoring == 'standard' then
		extras = extras .. '⭐️ ' .. commalize(vars.score) .. '  '
	elseif vars.scoring == 'vegas' or vars.scoring == 'vegas_cumulative' then
		extras = extras .. '⭐️ ' .. (vars.vegas_score < 0 and '-$' or '$') .. commalize(abs(vars.vegas_score)) .. '  '
	end
	if save.timer then -- show timer
		local time = vars.time
		extras = extras .. '⏱️ ' .. floor(time / 60) .. ':' .. format('%02d', floor(time % 60)) .. '  '
	end
	if save.move_count then -- show move counter
		extras = extras .. '🔄 ' .. commalize(vars.moves) .. '  '
	end
	if vars.deck_passes > 0 then -- if deck passes are limited, show how many are left
		extras = extras .. '🃏 ' .. commalize(vars.deck_passes_left) .. '  '
	end
	if extras ~= '  ' then -- calculate length if any metadata is shown
		vars.extras_width = textwidth(pixolde_inverted, extras)
	end
end

-- ...the visual kind of draw. renders a card with the anchor at its top-middle
function klondike:draw_card(card)
	local f = floor(card.f * 10)
	local x = (card.x // 2) * 2
	local y = (card.y // 2) * 2
	if f == 0 then
		drawimage(card_images['card_back'], x - 20, y)
	elseif f == 1 then
		drawimage(card_images['card_backflip' .. f], x - 16, y)
	elseif f == 2 then
		drawimage(card_images['card_backflip' .. f], x - 12, y)
	elseif f == 3 then
		drawimage(card_images['card_backflip' .. f], x - 8, y)
	elseif f == 4 then
		drawimage(card_images['card_backflip' .. f], x - 4, y)
	elseif f == 6 then
		drawimage(card_images['card_' .. card.t .. card.i .. 'flip' .. f], x - 4, y)
	elseif f == 7 then
		drawimage(card_images['card_' .. card.t .. card.i .. 'flip' .. f], x - 8, y)
	elseif f == 8 then
		drawimage(card_images['card_' .. card.t .. card.i .. 'flip' .. f], x - 12, y)
	elseif f == 9 then
		drawimage(card_images['card_' .. card.t .. card.i .. 'flip' .. f], x - 16, y)
	elseif f == 10 then
		drawimage(card_images['card_' .. card.t .. card.i], x - 20, y)
	end
end

-- Shuffly code from https://gist.github.com/Uradamus/10323382
function klondike:shuffle(tbl)
	setRandomSeed(pd.getSecondsSinceEpoch())
	for i = #tbl, 2, -1 do
		local j = randInt(1, i)
		tbl[i], tbl[j] = tbl[j], tbl[i]
	end
	return tbl
end

function klondike:keypressed(button)
	if vars.handler == 'box_complete' and not vars.box_moving then
		if button == 'up' then
			vars.box_selection -= 1
			if vars.box_selection < 1 then
				vars.box_selection = 1
				playsound(doink)
			else
				playsound(move)
				vars.box_hit_edge = false
			end
		elseif button == 'down' then
			vars.box_selection += 1
			if vars.box_selection > 3 then
				vars.box_selection = 3
				playsound(doink)
			else
				playsound(move)
				vars.box_hit_edge = false
			end
		elseif button == 'a' then
			playsound(accept)
			if vars.box_selection == 1 then
				vars.box_moving = true
				timerendedcallback('box')
				resettimer('box', 150, value('box'), 1, 'inSine')
				self:redeal(false, true)
			elseif vars.box_selection == 2 then
				vars.box_moving = true
				timerendedcallback('box')
				resettimer('box', 150, value('box'), 1, 'inSine')
				self:redeal(true, true)
			elseif vars.box_selection == 3 then
				vars.box_moving = true
				resettimer('box', 150, value('box'), 1, 'inSine', function()
					scenemanager:transitionsceneback(title)
				end)
			end
		end
	elseif vars.handler == 'box_autocomplete' and not vars.box_moving then
		if button == 'up' then
			vars.box_selection -= 1
			if vars.box_selection < 1 then
				vars.box_selection = 1
				playsound(doink)
			else
				playsound(move)
			end
		elseif button == 'down' then
			vars.box_selection += 1
			if vars.box_selection > 2 then
				vars.box_selection = 2
				playsound(doink)
			else
				playsound(move)
			end
		elseif button == 'a' then
			playsound(accept)
			vars.box_moving = true
			if vars.box_selection == 1 then
				timerendedcallback('box')
				set_music_level(4)
				resettimer('box', 150, value('box'), 1, 'inSine')
				self:save_game() -- in case the player quits the game during the auto sequence, we can put them back just before it!
				self:auto()
			elseif vars.box_selection == 2 then
				timerendedcallback('box')
				set_music_level(4)
				resettimer('box', 150, value('box'), 1, 'inSine', function()
					vars.handler = 'playing'
				end)
			end
		elseif button == 'b' then
			playsound(bump)
			timerendedcallback('box')
			set_music_level(4)
			resettimer('box', 150, value('box'), 1, 'inSine', function()
				vars.handler = 'playing'
			end)
		end
	elseif vars.handler == 'box_no_moves' and not vars.box_moving then
		if button == 'up' then
			vars.box_selection -= 1
			if vars.box_selection < 1 then
				vars.box_selection = 1
				playsound(doink)
			else
				playsound(move)
				vars.box_hit_edge = false
			end
		elseif button == 'down' then
			vars.box_selection += 1
			if vars.box_selection > 3 then
				vars.box_selection = 3
				playsound(doink)
			else
				playsound(move)
				vars.box_hit_edge = false
			end
		elseif button == 'a' then
			playsound(accept)
			if vars.box_selection == 1 then
				vars.box_moving = true
				timerendedcallback('box')
				resettimer('box', 150, value('box'), 1, 'inSine')
				self:redeal(false)
			elseif vars.box_selection == 2 then
				vars.box_moving = true
				timerendedcallback('box')
				resettimer('box', 150, value('box'), 1, 'inSine')
				self:redeal(true)
			elseif vars.box_selection == 3 then
				vars.box_moving = true
				resettimer('box', 150, value('box'), 1, 'inSine')
			end
		elseif button == 'b' then
			playsound(bump)
			vars.box_moving = true
			resettimer('box', 150, value('box'), 1, 'inSine')
		end
	elseif vars.handler ~= '' and vars.handler ~= 'auto' and vars.handler ~= 'animating' then
		if button == 'up' then
			local should_bonk = true
			if vars.selection == 'slot1' then
				vars.selection = 'deck'
				should_bonk = false
			elseif vars.selection == 'slot2' then
				if vars.deck_draw == 1 or vars.deck_draw == 2 or (vars.deck_draw == 3 and #vars.deck_reverse < 2) then
					vars.selection = 'deck_reverse'
				elseif vars.deck_draw == 3 then
					if #vars.deck_reverse >= 3 then
						if vars.left then
							vars.selection = 'deck'
						else
							vars.selection = 'deck_reverse'
						end
					elseif #vars.deck_reverse == 2 then
						vars.selection = 'deck_reverse'
					end
				end
				should_bonk = false
			elseif vars.selection == 'slot3' then
				if vars.deck_draw == 1 or vars.deck_draw == 2 or (vars.deck_draw == 3 and #vars.deck_reverse < 2) then
					if vars.left then
						vars.selection = 'deck_reverse'
					else
						vars.selection = 'bank1'
					end
				elseif vars.deck_draw == 3 then
					if #vars.deck_reverse >= 3 then
						vars.selection = 'deck_reverse'
					elseif #vars.deck_reverse == 2 then
						if vars.left then
							vars.selection = 'deck_reverse'
						else
							vars.selection = 'bank1'
						end
					end
				end
				should_bonk = false
			elseif vars.selection == 'slot4' then
				vars.selection = 'bank1'
				should_bonk = false
			elseif vars.selection == 'slot5' then
				vars.selection = 'bank2'
				should_bonk = false
			elseif vars.selection == 'slot6' then
				vars.selection = 'bank3'
				should_bonk = false
			elseif vars.selection == 'slot7' then
				vars.selection = 'bank4'
				should_bonk = false
			end
			if should_bonk then
				playsound(doink)
			else
				playsound(move)
			end
		elseif button == 'down' then
			local should_bonk = true
			if vars.selection == 'deck' then
				vars.selection = 'slot1'
				should_bonk = false
			elseif vars.selection == 'deck_reverse' then
				if vars.deck_draw == 1 or vars.deck_draw == 2 or (vars.deck_draw == 3 and #vars.deck_reverse < 2) then
					vars.selection = 'slot2'
				elseif vars.deck_draw == 3 then
					if #vars.deck_reverse >= 3 then
						vars.selection = 'slot3'
					elseif #vars.deck_reverse == 2 then
						if vars.left then
							vars.selection = 'slot2'
						else
							vars.selection = 'slot3'
						end
					end
				end
				should_bonk = false
			elseif vars.selection == 'bank1' then
				vars.selection = 'slot4'
				should_bonk = false
			elseif vars.selection == 'bank2' then
				vars.selection = 'slot5'
				should_bonk = false
			elseif vars.selection == 'bank3' then
				vars.selection = 'slot6'
				should_bonk = false
			elseif vars.selection == 'bank4' then
				vars.selection = 'slot7'
				should_bonk = false
			end
			if should_bonk then
				playsound(doink)
			else
				playsound(move)
			end
		elseif button == 'left' then
			local should_bonk = true
			vars.left = true
			if vars.selection == 'deck' and save.loop then
				vars.cursor2.x = vars.cursor.x
				vars.cursor2.y = vars.cursor.y
				vars.cursor.x = 480
				vars.selection = 'bank4'
				vars.cursor2.tx = -40
				vars.cursor2.ty = vars.cursor.ty
				should_bonk = false
			elseif vars.selection == 'deck_reverse' then
				vars.selection = 'deck'
				should_bonk = false
			elseif vars.selection == 'bank1' then
				vars.selection = 'deck_reverse'
				should_bonk = false
			elseif vars.selection == 'bank2' then
				vars.selection = 'bank1'
				should_bonk = false
			elseif vars.selection == 'bank3' then
				vars.selection = 'bank2'
				should_bonk = false
			elseif vars.selection == 'bank4' then
				vars.selection = 'bank3'
				should_bonk = false
			elseif vars.selection == 'slot1' and save.loop then
				vars.cursor2.x = vars.cursor.x
				vars.cursor2.y = vars.cursor.y
				vars.cursor.x = 480
				vars.selection = 'slot7'
				vars.cursor2.tx = -40
				vars.cursor2.ty = vars.cursor.ty
				should_bonk = false
			elseif vars.selection == 'slot2' then
				vars.selection = 'slot1'
				should_bonk = false
			elseif vars.selection == 'slot3' then
				vars.selection = 'slot2'
				should_bonk = false
			elseif vars.selection == 'slot4' then
				vars.selection = 'slot3'
				should_bonk = false
			elseif vars.selection == 'slot5' then
				vars.selection = 'slot4'
				should_bonk = false
			elseif vars.selection == 'slot6' then
				vars.selection = 'slot5'
				should_bonk = false
			elseif vars.selection == 'slot7' then
				vars.selection = 'slot6'
				should_bonk = false
			end
			if should_bonk then
				playsound(doink)
			else
				playsound(move)
			end
		elseif button == 'right' then
			local should_bonk = true
			vars.left = false
			if vars.selection == 'deck' then
				vars.selection = 'deck_reverse'
				should_bonk = false
			elseif vars.selection == 'deck_reverse' then
				vars.selection = 'bank1'
				should_bonk = false
			elseif vars.selection == 'bank1' then
				vars.selection = 'bank2'
				should_bonk = false
			elseif vars.selection == 'bank2' then
				vars.selection = 'bank3'
				should_bonk = false
			elseif vars.selection == 'bank3' then
				vars.selection = 'bank4'
				should_bonk = false
			elseif vars.selection == 'bank4' and save.loop then
				vars.cursor2.x = vars.cursor.x
				vars.cursor2.y = vars.cursor.y
				vars.cursor.x = -80
				vars.selection = 'deck'
				vars.cursor2.tx = 440
				vars.cursor2.ty = vars.cursor.ty
				should_bonk = false
			elseif vars.selection == 'slot1' then
				vars.selection = 'slot2'
				should_bonk = false
			elseif vars.selection == 'slot2' then
				vars.selection = 'slot3'
				should_bonk = false
			elseif vars.selection == 'slot3' then
				vars.selection = 'slot4'
				should_bonk = false
			elseif vars.selection == 'slot4' then
				vars.selection = 'slot5'
				should_bonk = false
			elseif vars.selection == 'slot5' then
				vars.selection = 'slot6'
				should_bonk = false
			elseif vars.selection == 'slot6' then
				vars.selection = 'slot7'
				should_bonk = false
			elseif vars.selection == 'slot7' and save.loop then
				vars.cursor2.x = vars.cursor.x
				vars.cursor2.y = vars.cursor.y
				vars.cursor.x = -80
				vars.selection = 'slot1'
				vars.cursor2.tx = 440
				vars.cursor2.ty = vars.cursor.ty
				should_bonk = false
			end
			if should_bonk then
				playsound(doink)
			else
				playsound(move)
			end
		elseif button == 'a' then
			if (vars.selection == 'deck' and not vars.reversing_deck and vars.handler == 'playing') and (vars.deck_passes == 0 or vars.deck_passes_left > 0) then
				vars.timer_ticking = true
				local deck = vars.deck
				local deck_reverse = vars.deck_reverse
				if #deck == 0 and (vars.deck_passes_left > 0 or vars.deck_passes == 0) and #deck_reverse > 0 then
					randomizecardsfx(fan1, fan2, fan3, fan4, fan5)
					vars.reversing_deck = true

					local score_change = 0

					if vars.deck_draw == 1 then
						if vars.score < 100 then
							score_change = vars.score
							vars.score = 0
						else
							score_change = 100
							vars.score -= 100
						end
					elseif vars.deck_draw == 2 then
						if vars.score < 50 then
							score_change = vars.score
							vars.score = 0
						else
							score_change = 50
							vars.score -= 50
						end
					elseif vars.deck_draw == 3 then
						if vars.score < 20 then
							score_change = vars.score
							vars.score = 0
						else
							score_change = 20
							vars.score -= 20
						end
					end

					for i = 1, #deck_reverse do
						afterdelay('deck_reverse' .. i, (i * 10) / (save.anim_speed / 100), function()
							if not transitioning and not vars.redealing then
								deck_reverse[#deck_reverse].tf = 0
								deck_reverse[#deck_reverse].tx = 50
								deck_reverse[#deck_reverse].ty = (15 - (#deck * 0.2))
								table.insert(deck, deck_reverse[#deck_reverse])
								table.remove(deck_reverse, #deck_reverse)
								if #deck_reverse == 0 then
									if not transitioning and not vars.redealing then
										vars.reversing_deck = false
										if vars.qfqadr then
											if vars.handler ~= 'auto' and vars.handler ~= '' and vars.handler ~= 'animating' then
												self:save_game()
											end
											scenemanager:transitionsceneback(title)
										end
									end
								end
							end
						end)
					end
					table.insert(vars.undo_history, {type = 'reverse_deck', score_change = score_change})
					-- truncate undo table if it's above the undo limit
					if vars.undo_limit > 0 and #vars.undo_history > vars.undo_limit then table.remove(vars.undo_history, 1) end
					vars.moves += 1
					save.total_moves_klondike += 1
					self:extras_width()
				elseif #deck > 0 then
					randomizecardsfx(pick1, pick2, pick3, pick4, pick5)
					local cards_flipped = 1
					if vars.deck_draw == 1 then -- 1-draw game
						deck[#deck].tf = 1
						deck[#deck].tx = 100
						deck[#deck].ty = (15 - (#deck_reverse * 0.2))
						table.insert(deck_reverse, deck[#deck])
						table.remove(deck, #deck)
					else -- 3-draw game
						cards_flipped = min(#deck, vars.deck_draw)
						for i = 1, min(#deck, vars.deck_draw) do
							deck[#deck].tf = 1
							deck[#deck].tx = 100
							deck[#deck].ty = (15 - (#deck_reverse * 0.2))
							table.insert(deck_reverse, deck[#deck])
							table.remove(deck, #deck)
						end
						self:sort_card()
					end
					if vars.deck_passes ~= 0 and #deck == 0 then
						vars.deck_passes_left -= 1
						save.total_deck_passes_klondike += 1
						self:extras_width()
					end
					table.insert(vars.undo_history, {type = 'deck', cards_flipped = cards_flipped})
					-- truncate undo table if it's above the undo limit
					if vars.undo_limit > 0 and #vars.undo_history > vars.undo_limit then table.remove(vars.undo_history, 1) end
					vars.moves += 1
					save.total_moves_klondike += 1
					self:extras_width()
				else
					playsound(doink)
				end
			elseif vars.selection ~= 'deck' then
				self:pick_card()
			end
		elseif button == 'b' then
			if vars.handler == 'playing' then
				self:undo()
			else
				self:put_card_down()
			end
		end
	end
end