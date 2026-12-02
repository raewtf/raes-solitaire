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

class('spiderette').extends(gfx.sprite)
function spiderette:init(...)
	spiderette.super.init(self)
	local args = {...} -- Arguments passed in through the scene management will arrive here

	function pd.gameWillPause()
		local menu = pd.getSystemMenu()
		menu:removeAllMenuItems()
		if not find(vars.handler, 'box') and not vars.redealing then
			menu:addMenuItem(text('slide_titlescreen'), function()
				if self:playing() then
					self:save_game()
				end
				scenemanager:transitionsceneback(title)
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

function spiderette:initialize(args)
	last_played_mode = 'spiderette'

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
		mode = 'spiderette', -- immutable. this is the mode!
		deck = args[1] or {}, -- where the reserve cards are. can accept a deck if provided one
		continue = args[2] or false, -- if true, attempt to read status info from save-data
		hand = {}, -- where you hold the cards temporarily
		slots = {
			{},
			{},
			{},
			{},
			{},
			{},
			{}
		}, -- the main tableau
		banks = {
			{},
			{},
			{},
			{}
		}, -- where you're trying to get the cards in the end
		handler = 'animating', -- playing, slot1 thru slot7; bank1 thru bank4
		selection = 'slot1', -- slot1 thru slot7; bank1 thru bank4; deck
		cursor = {x = 37, y = 280, tx = 37, ty = 240}, -- position of the cursor
		cursor2 = {x = 37, y = 280, tx = 37, ty = 240}, -- position of the cursor
		handler_x = 0, -- saving the X of the card last picked up by the hand so it can go back home later

		-- hanging onto important save variables, such that they're preserved from game to game
		will_o_the_wisp = save.spiderette_will_o_the_wisp,
		undo_limit = save.undo_limit,
		flip = save.spiderette_flip,
		scoring = save.spiderette_scoring,

		undo_history = {},
		time = 0,
		score = 0,
		oldtime = 0,
		timer_ticking = false,
		moves = 0,
		box_selection = 1,
		box_moving = true,
		box_hit_edge = false,
		extras_width = 0,
		seen_no_moves_prompt = false,
		won = false,

		redealing = false, -- shuffle animation back into the hand before starting a new game
		halt_animation = false, -- for stopping the intro animation if the user wants to re-deal, or go back to the title screen
		crank_doink_protect = false,
	}

	-- prep timer for dialog box
	newtimer('box', 0, 1, 1)

	self:extras_width()

	-- anim for cursor
	loopingtimer('anim_cursor', 1000, -5, 0, 'outSine')

	set_music_level(1)

	afterdelay('transition_delay', transitiontime + 100, function()
		if (vars.continue == true and save.snapshot ~= nil) then -- continue data found, and we wanna use it. let's plunk it in
			vars.deck = deepcopy(save.snapshot.deck)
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

			afterdelay('give_input', (700 / (save.anim_speed / 100)), function()
				if not vars.halt_animation then
					vars.handler = save.snapshot.handler
					if vars.handler == 'auto' then
						self:auto()
					end
					set_music_level(4)
				end
			end)

			vars.will_o_the_wisp = save.snapshot.will_o_the_wisp
			vars.scoring = save.snapshot.scoring
			vars.flip = save.snapshot.flip

			vars.score = save.snapshot.score
			vars.undo_limit = save.snapshot.undo_limit
			vars.time = save.snapshot.time
			vars.moves = save.snapshot.moves
			vars.selection = save.snapshot.selection

			self:extras_width()
		else -- start a new game
			save.games_played_spiderette += 1

			local deck = {} -- for initial shuffle
			local new_deal = false

			for i = 1, 13 do
				-- add cards to deck, starting at position for deck drop anim during initial shuffle
				-- only adding if the deck isn't already positioned, though
				if vars.deck[1] == nil then
					new_deal = true
					if save.spiderette_suits == 4 then
						table.insert(deck, {t = 'clubs', i = i, f = 0, x = 50, y = -150, tf = 0, tx = 50, ty = -150})
						table.insert(deck, {t = 'diamonds', i = i, f = 0, x = 50, y = -150, tf = 0, tx = 50, ty = -150})
						table.insert(deck, {t = 'hearts', i = i, f = 0, x = 50, y = -150, tf = 0, tx = 50, ty = -150})
						table.insert(deck, {t = 'spades', i = i, f = 0, x = 50, y = -150, tf = 0, tx = 50, ty = -150})
					elseif save.spiderette_suits == 2 then
						table.insert(deck, {t = 'hearts', i = i, f = 0, x = 50, y = -150, tf = 0, tx = 50, ty = -150})
						table.insert(deck, {t = 'spades', i = i, f = 0, x = 50, y = -150, tf = 0, tx = 50, ty = -150})
						table.insert(deck, {t = 'hearts', i = i, f = 0, x = 50, y = -150, tf = 0, tx = 50, ty = -150})
						table.insert(deck, {t = 'spades', i = i, f = 0, x = 50, y = -150, tf = 0, tx = 50, ty = -150})
					elseif save.spiderette_suits == 1 then
						table.insert(deck, {t = 'spades', i = i, f = 0, x = 50, y = -150, tf = 0, tx = 50, ty = -150})
						table.insert(deck, {t = 'spades', i = i, f = 0, x = 50, y = -150, tf = 0, tx = 50, ty = -150})
						table.insert(deck, {t = 'spades', i = i, f = 0, x = 50, y = -150, tf = 0, tx = 50, ty = -150})
						table.insert(deck, {t = 'spades', i = i, f = 0, x = 50, y = -150, tf = 0, tx = 50, ty = -150})
					end
				end
			end

			-- shuffle the deck if it's a brand new draw
			if new_deal then
				vars.deck = self:shuffle(deck)
			end

			vars.deal = deepcopy(vars.deck) -- for "replay (same deal)"
			deck = nil

			local last_card_dealt = false

			-- deal the top-most cards into the slots
			if vars.will_o_the_wisp then
				for i = 1, 3 do
					afterdelay('slot_shuffle' .. i, (((i - 1) * (300 - (i * 15))) / (save.anim_speed / 100)), function()
						if not vars.halt_animation then
							for n = 1, 7 do
								afterdelay('card_shuffle' .. n, (((n - 1) * 30) / (save.anim_speed / 100)), function()
									if not vars.halt_animation then
										if save.anim_speed > 0 then randomizecardsfx(pick1, pick2, pick3, pick4, pick5) end
										if i == 3 then vars.deck[1].tf = 1 end
										vars.deck[1].x = 200 + ((n - 4) * 40)
										vars.deck[1].y = 240
										vars.deck[1].tx = 200 + ((n - 4) * 50)
										vars.deck[1].ty = 80 + (#vars.slots[n] * (save.control_bar and 10 or 14))
										table.insert(vars.slots[n], vars.deck[1]) -- insert the card into the appropriate slot
										table.remove(vars.deck, 1) -- remove it from the shuffled deck
										if (i == 3 and n == 7) and not vars.halt_animation then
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
			else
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
			end

			if save.anim_speed == 0 then randomizecardsfx(pick1, pick2, pick3, pick4, pick5) end
		end
	end)
end

function spiderette:update()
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
				local selmax = 3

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
				save.gametime_spiderette += delta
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
					if save.spiderette_crank == 1 then
						self:top_level_moves(false)
					elseif save.spiderette_crank == 2 then
						self:top_level_moves(true)
					elseif save.spiderette_crank == 3 then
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

	local no_moves = false
	-- TODO: calculate out if there are any immediate moves
	if no_moves and not vars.seen_no_moves_prompt then
		vars.seen_no_moves_prompt = true
		if save.spiderette_prompt_on_no_moves then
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

function spiderette:draw()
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

	if vars.scoring ~= 'none' then
		extras = extras .. '⭐️ ' .. commalize(vars.score) .. '  '
		score_str = score_str .. '⭐️ ' .. commalize(vars.score) .. '  '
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
		elseif find(handler, 'box') then
			controls = controls .. text('control_move_vert') .. text('control_select')
		else
			if handler == 'playing' then
				if selection == 'deck' then
					local all_tableaus_filled = true
					local cards_dealt = 0
					for i = 1, 7 do
						if #vars.slots[i] == 0 then
							all_tableaus_filled = false
						end
					end

					if all_tableaus_filled and #vars.deck > 0 then
						controls = controls .. text('control_deal')
					end
				elseif #table > 0 then
					controls = controls .. text('control_pick')
				end

				if save.undo and vars.undo_history[1] ~= nil then
					controls = controls .. text('control_undo')
				end
			else
				if (handler == selection) and (#table > 0 and table[#table].tf == 1) and ((#hand == 0) or ((table[#table].i == hand[#hand].i + 1) and (table[#table].t == hand[#hand].t))) then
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
							if hand[#hand].i == 13 then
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

function spiderette:get_table_from_selection(cursor)
	local table
	local modifier
	if vars.selection == 'deck' and cursor then
		table = vars.deck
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

function spiderette:get_table_from_handler(cursor)
	local table
	local modifier
	if vars.handler == 'bank1' then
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

function spiderette:get_handler_from_table(table)
	local handler
	if table == vars.banks[1] then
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
function spiderette:pick_card(crank)
	local selection_table = self:get_table_from_selection()
	local hand = vars.hand
	if (vars.handler == 'playing' or vars.handler == vars.selection) and (#selection_table > 0) then
		-- if hand is empty OR new selection's suit is a match and it's one above the next card in the hand,
		if (selection_table[#selection_table].tf == 1) and ((#hand == 0) or ((selection_table[#selection_table].i == hand[#hand].i + 1) and (selection_table[#selection_table].t == hand[#hand].t))) then
			-- We're picking up a new card!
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
		elseif (selection_table[#selection_table].tf ~= 1) and not vars.flip and vars.handler == 'playing' then
			-- We're flipping an un-flipped card over!
			randomizecardsfx(put1, put2, put3, put4, put5)
			selection_table[#selection_table].tf = 1
			vars.score += 5
			self:extras_width()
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
				self:put_card_down(selection_table)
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
end

-- if match is true, we're putting the card somewhere new (A button action on card match)
-- if match is false, we're putting it back down where it came from (B button action)
function spiderette:put_card_down(match, saving)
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

		if find(vars.handler, 'slot') and find(vars.selection, 'bank') then
			score_change = 10
		elseif find(vars.handler, 'bank') and find(vars.selection, 'slot') then
			if vars.score < 15 then
				score_change = -vars.score
			else
				score_change = -15
			end
		end

		vars.score += score_change
		if vars.score < 0 then vars.score = 0 end

		vars.moves += 1
		save.total_moves_spiderette += 1

		self:extras_width()

		table.insert(vars.undo_history, {type = 'move_card', whereitisnow = selection_table, itsposition = #selection_table + 1, whereitshouldgo = self:get_table_from_handler(true), whereitisnow_existingstack = existingstack, handler = vars.handler, score_change = score_change})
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
	self:check_win()
end

-- TODO: figure out a way to stop the crank-to-complete from getting stuck on a given loop of moves
-- check first-level moves for the cards at the top of the stacks on the tableau
function spiderette:top_level_moves(slots)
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
function spiderette:stack_level_moves()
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
function spiderette:first_level_move_banks(card, is_stack, selection_table, order)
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
			if save.spiderette_ace_order == 0 then -- no order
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
						if save.spiderette_ace_order == 1 then -- match suits (RRBB; BBRR)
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
						elseif save.spiderette_ace_order == 2 then -- alternate suits (RBRB; BRBR)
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

			-- score change if new card is revealed in tableau
			if (order - 1 > 0) and (selection_table[order - 1].tf ~= 1) and vars.flip then
				vars.score += 5
			end

			vars.score += score_change

			-- add undo step
			table.insert(vars.undo_history, {type = 'move_card', whereitisnow = vars.banks[move_card_into], itsposition = #vars.banks[move_card_into] + 1, whereitshouldgo = selection_table, whereitisnow_existingstack = existingstack, handler = self:get_handler_from_table(selection_table), score_change = score_change})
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
			save.total_moves_spiderette += 1

			self:extras_width()
			self:check_win()
			return true
		end
	end
	return false
end

function spiderette:first_level_move_slots(card, is_stack, selection_table, order)
	for i = 1, 7 do
		-- check validity against top card in stack
		-- also allow if the slot is empty
		if (#vars.slots[i] > 0 and self:check_stack_validity(card, vars.slots[i][#vars.slots[i]])) or (#vars.slots[i] == 0) then
			vars.timer_ticking = true

			-- calculate if there's an existing stack at the destination, for undo
			local existingstack = true
			if order ~= nil then
				if ((#selection_table > order) or (order > 1)) and (order - 1 > 0) and selection_table[order - 1].tf ~= 1 then
					existingstack = false
				end
			end

			-- score change if new card is revealed in tableau
			if (order - 1 > 0) and (selection_table[order - 1].tf ~= 1) and vars.flip then
				vars.score += 5
			end

			-- add undo step
			table.insert(vars.undo_history, {type = 'move_card', whereitisnow = vars.slots[i], itsposition = #vars.slots[i] + 1, whereitshouldgo = selection_table, whereitisnow_existingstack = existingstack, handler = self:get_handler_from_table(selection_table)})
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
			if #selection_table > 0 then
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
			save.total_moves_spiderette += 1

			self:extras_width()
			self:check_win()
			return true
		end
	end
	return false
end

-- check validity of stack in the tableau. card1 will be stacked on top of card2.
function spiderette:check_stack_validity(card1, card2)
	local valid = false
	-- check if both cards are actually facing up
	if card1.tf == 1 and card2.tf == 1 then
		-- check if the number is sequential
		if card2.i - 1 == card1.i then
			valid = true
		end
	end
	return valid
end

function spiderette:playing()
	return vars ~= nil and vars.box_moving ~= nil and vars.redealing ~= nil and ((vars.handler ~= '' and vars.handler ~= 'animating') and (vars.handler ~= 'auto') and not (find(vars.handler, 'box') and not vars.box_moving) and (not vars.redealing))
end

function spiderette:save_game()
	-- saving all the variables for later! yummy yummy yummy.
	if self:playing() then
		self:put_card_down(nil, true)
	end
	save.snapshot = deepcopy(vars)
	savegame()
end

function spiderette:undo()
	if save.undo and #vars.undo_history > 0 then
		local entry = vars.undo_history[#vars.undo_history]
		save.total_undos_spiderette += 1
		if entry.type == 'deal' then
			local cards_dealt = entry.cards_dealt
			local score_change = entry.score_change

			randomizecardsfx(fan1, fan2, fan3, fan4, fan5)

			vars.score += score_change

			for i = cards_dealt, 1, -1 do
				vars.slots[i][#vars.slots[i]].tf = 0
				vars.slots[i][#vars.slots[i]].tx = 50
				vars.slots[i][#vars.slots[i]].ty = (15 - (#vars.deck * 0.2))
				table.insert(vars.deck, vars.slots[i][#vars.slots[i]])
				table.remove(vars.slots[i], #vars.slots[i])

				-- re-fit the table that the card is coming from
				for n = 1, #vars.slots[i] do
					vars.slots[i][n].ty = 80 + ((n - 1) * ((save.control_bar and 75 or 100) / #vars.slots[i]))
				end
			end

			save.deals_spiderette -= 1
		elseif entry.type == 'move_card' then
			randomizecardsfx(put1, put2, put3, put4, put5)

			local now = entry.whereitisnow
			local pos = entry.itsposition
			local go = entry.whereitshouldgo
			local stack = entry.whereitisnow_existingstack
			local handler = entry.handler
			local score_change = entry.score_change

			vars.score -= score_change
			if vars.score < 0 then vars.score = 0 end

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
				end
			else
				calc_x = go[table_len].tx
			end

			local now_len = #now
			for i = pos, now_len do
				now[pos].tx = calc_x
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
		end
		table.remove(vars.undo_history, #vars.undo_history)
		vars.moves -= 1
		self:extras_width()
	end
end

function spiderette:check_win()
	-- check for four full stacks, across the tableau and/or banks
	local full_stacks = 0
	for i = 1, 7 do
		if #vars.slots[i] == 13 then
			full_stacks += 1
		end
	end
	for i = 1, 4 do
		if #vars.banks[i] == 13 then
			full_stacks += 1
		end
	end
	-- if there are four complete stacks across the game board grid, then we've won!
	if full_stacks == 4 then
		self:win()
	end
	return full_stacks == 4 and true or false
end

-- TODO: add win animation
function spiderette:win()
	if not vars.won then
		vars.won = true

		-- awarding time-based score bonus
		if vars.time >= 30 then
			vars.score += floor(700,000 / vars.time)
			self:extras_width()
		end

		-- adjusting stats
		if vars.score > save.score_spiderette then
			save.score_spiderette = vars.score
		end
		save.games_won_spiderette += 1
		if vars.time < save.best_time_spiderette or save.best_time_spiderette == 0 then
			save.best_time_spiderette = vars.time
		end
		if vars.moves < save.lowest_moves_spiderette or save.lowest_moves_spiderette == 0 then
			save.lowest_moves_spiderette = vars.moves
		end

		if catalog and save.global then
			queued_score = vars.score
			queued_time = floor(vars.time)
			queued_moves = vars.moves
			pd.scoreboards.addScore('spiderettedailyscore', queued_score)
			pd.scoreboards.addScore('spiderettescore', queued_score)
			pd.scoreboards.addScore('spiderettebesttime', queued_time)
			pd.scoreboards.addScore('spiderettelowestmoves', queued_moves)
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

function spiderette:redeal(same, won)
	won = won or false
	set_music_level(1)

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
	for i = 1, #vars.hand do
		vars.hand[i].tx = 200
		vars.hand[i].ty = 240
		vars.hand[i].tf = 0
	end
	afterdelay('redeal', 600 / (save.anim_speed / 100), function()
		scenemanager:switchscene(spiderette, same and vars.deal, false)
	end)
end

-- calculate width of 'extras' bar at bottom of t' screen
function spiderette:extras_width()
	local extras = '  '
	if vars.scoring ~= 'none' then
		extras = extras .. '⭐️ ' .. commalize(vars.score) .. '  '
	end
	if save.timer then -- show timer
		local time = vars.time
		extras = extras .. '⏱️ ' .. floor(time / 60) .. ':' .. format('%02d', floor(time % 60)) .. '  '
	end
	if save.move_count then -- show move counter
		extras = extras .. '🔄 ' .. commalize(vars.moves) .. '  '
	end
	if extras ~= '  ' then -- calculate length if any metadata is shown
		vars.extras_width = textwidth(pixolde_inverted, extras)
	end
end

-- ...the visual kind of draw. renders a card with the anchor at its top-middle
function spiderette:draw_card(card)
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
function spiderette:shuffle(tbl)
	setRandomSeed(pd.getSecondsSinceEpoch())
	for i = #tbl, 2, -1 do
		local j = randInt(1, i)
		tbl[i], tbl[j] = tbl[j], tbl[i]
	end
	return tbl
end

function spiderette:keypressed(button)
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
	elseif vars.handler ~= '' and vars.handler ~= 'animating' then
		if button == 'up' then
			local should_bonk = true
			if vars.selection == 'slot1' then
				vars.selection = 'deck'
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
			elseif vars.selection == 'bank1' then
				vars.selection = 'deck'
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
			if (vars.selection == 'deck' and vars.handler == 'playing') then
				local deck = vars.deck
				if #deck > 0 then
					local all_tableaus_filled = true
					local cards_dealt = 0
					for i = 1, 7 do
						if #vars.slots[i] == 0 then
							all_tableaus_filled = false
						end
					end

					if all_tableaus_filled then
						vars.timer_ticking = true
						randomizecardsfx(fan1, fan2, fan3, fan4, fan5)

						for i = 1, 7 do
							if #deck > 0 then
								deck[#deck].tx = 200 + ((i - 4) * 50)
								deck[#deck].tf = 1
								table.insert(vars.slots[i], deck[#deck])
								table.remove(deck, #deck)

								-- re-fit the table that the card is going into
								for n = 1, #vars.slots[i] do
									vars.slots[i][n].ty = 80 + ((n - 1) * ((save.control_bar and 75 or 100) / #vars.slots[i]))
								end

								cards_dealt += 1
							end
						end

						local score_change = 0

						if vars.score < 50 then
							score_change = vars.score
							vars.score = 0
						else
							score_change = 50
							vars.score -= 50
						end

						table.insert(vars.undo_history, {type = 'deal', cards_dealt = cards_dealt, score_change = score_change})
						-- truncate undo table if it's above the undo limit
						if vars.undo_limit > 0 and #vars.undo_history > vars.undo_limit then table.remove(vars.undo_history, 1) end

						vars.moves += 1
						save.total_moves_spiderette += 1
						save.deals_spiderette += 1
					else
						playsound(doink)
					end
				end

				self:extras_width()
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