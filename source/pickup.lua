local pd <const> = playdate
local gfx <const> = pd.graphics
local center <const> = kTextAlignment.center
local right <const> = kTextAlignment.right
local format <const> = string.format
local floor <const> = math.floor
local ceil <const> = math.ceil
local find <const> = string.find
local min <const> = math.min
local max <const> = math.max

class('pickup').extends(gfx.sprite)
function pickup:init(...)
	pickup.super.init(self)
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
			menu:addMenuItem(text('slide_restart'), function()
				self:restart()
			end)
		end
	end

	self:initialize(args)
	gfx.sprite.setBackgroundDrawingCallback(function(x, y, width, height)
		self:draw()
	end)

	self:add()
end

function pickup:initialize(args)
	last_played_mode = 'pickup'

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
			drawrect(350, 172 - (save.control_bar and 20 or 0), 40, 60, 5)
		end

		setcolor(255, 255, 255, 1, 'black')
	gfx.popContext()

	vars = {
		mode = 'pickup',
		deck = args[1] or {},
		continue = args[2] or false,
		handler = 'animating',
		hand = {},

		cursor = {x = 187, y = 260, tx = 187, ty = 260},
		cursor_left = false,
		cursor_right = false,
		cursor_up = false,
		cursor_down = false,

		undo_limit = save.undo_limit,

		undo_history = {},
		time = 0,
		oldtime = 0,
		timer_ticking = false,
		score = 0,
		moves = 0,
		box_selection = 1,
		box_moving = true,
		box_hit_edge = false,
		extras_width = 0,
		won = false,

		countups = 0,
		countdowns = 0,
		counted_countups = {},
		counted_countdowns = {},

		redealing = false,
		halt_animation = false,
	}

	-- prep timer for dialog box
	newtimer('box', 0, 1, 1)

	self:extras_width()

	set_music_level(1)

	afterdelay('transition_delay', transitiontime + 100, function()
		if (vars.continue == true and save.snapshot ~= nil) then
			vars.deck = deepcopy(save.snapshot.deck)
			vars.hand = deepcopy(save.snapshot.hand)
			vars.cursor = deepcopy(save.snapshot.cursor)

			local cursor_tx = vars.cursor.tx
			local cursor_ty = vars.cursor.ty

			randomizecardsfx(fan1, fan2, fan3, fan4, fan5)

			for i = 1, #vars.deck do
				local card = vars.deck[i]
				card.x = 200
				card.y = 280
			end

			for i = 1, #vars.hand do
				local card = vars.hand[i]
				card.x = 370
				card.y = 280
				card.r = 0
				card.f = 1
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

			vars.time = save.snapshot.time
			vars.oldtime = save.snapshot.oldtime
			vars.timer_ticking = save.snapshot.timer_ticking
			vars.score = save.snapshot.score
			vars.moves = save.snapshot.moves
			vars.won = save.snapshot.won
			vars.countups = save.snapshot.countups
			vars.countdowns = save.snapshot.countdowns
			vars.undo_limit = save.snapshot.undo_limit
			vars.counted_countups = deepcopy(save.snapshot.counted_countups)
			vars.counted_countdowns = deepcopy(save.snapshot.counted_countdowns)

			self:extras_width()
		else -- start a new game
			save.games_played_pickup += 1

			local deck = {}

			for i = 1, 13 do
				-- add cards to deck, starting at position for deck drop anim during initial shuffle
				table.insert(deck, {t = 'clubs', i = i, f = 0, x = 200, y = 280, r = 0, tf = 0, tx = 200, ty = 280, tr = 0})
				table.insert(deck, {t = 'diamonds', i = i, f = 0, x = 200, y = 280, r = 0, tf = 0, tx = 200, ty = 280, tr = 0})
				table.insert(deck, {t = 'hearts', i = i, f = 0, x = 200, y = 280, r = 0, tf = 0, tx = 200, ty = 280, tr = 0})
				table.insert(deck, {t = 'spades', i = i, f = 0, x = 200, y = 280, r = 0, tf = 0, tx = 200, ty = 280, tr = 0})
			end

			randomizecardsfx(fan1, fan2, fan3, fan4, fan5)

			vars.deck = self:shuffle(deck) -- shuffle the deck
			deck = nil

			local last_card_dealt = false

			for i = 1, 52 do
				afterdelay('card_shuffle' .. i, (((i - 1) * (10)) / (save.anim_speed / 100)), function()
					if not vars.halt_animation then
						vars.deck[i].tx = randInt(20, 380)
						if vars.deck[i].tx > 315 then
							vars.deck[i].ty = randInt(20, 130 - (save.control_bar and 20 or 0))
						else
							vars.deck[i].ty = randInt(20, 220 - (save.control_bar and 20 or 0))
						end
						vars.deck[i].f = randInt(0, 1)
						vars.deck[i].tf = randInt(0, 1)
						vars.deck[i].r = randInt(0, 360)
						vars.deck[i].tr = randInt(0, 360)
						if i == 52 and not vars.halt_animation then
							last_card_dealt = true
							afterdelay('give_input', (700 / (save.anim_speed / 100)), function()
								if not vars.halt_animation then
									vars.cursor.ty = 100
									vars.handler = 'playing'
									set_music_level(4)
								end
							end)
						end
					end
				end)
			end
		end
	end)
end

function pickup:update()
	if pd.buttonJustPressed('up') then self:keypressed('up') end
	if pd.buttonJustPressed('down') then self:keypressed('down') end
	if pd.buttonJustPressed('left') then self:keypressed('left') end
	if pd.buttonJustPressed('right') then self:keypressed('right') end
	if pd.buttonJustPressed('b') then self:keypressed('b') end
	if pd.buttonJustPressed('a') then self:keypressed('a') end

	if pd.buttonJustReleased('up') then self:keyreleased('up') end
	if pd.buttonJustReleased('down') then self:keyreleased('down') end
	if pd.buttonJustReleased('left') then self:keyreleased('left') end
	if pd.buttonJustReleased('right') then self:keyreleased('right') end

	if vars.handler ~= '' and vars.handler ~= 'animating' then
		local ticks = pd.getCrankTicks(4)

		if find(vars.handler, 'box') and not vars.box_moving then
			if ticks > 0 then
				local selmax = 2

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
				save.gametime_pickup += delta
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

			-- cursor movement logic
			if vars.handler == 'playing' then
				if vars.cursor_up then
					if vars.cursor_left or vars.cursor_right then
						vars.cursor.ty -= 4
					else
						vars.cursor.ty -= 5
					end
				end
				if vars.cursor_down then
					if vars.cursor_left or vars.cursor_right then
						vars.cursor.ty += 4
					else
						vars.cursor.ty += 5
					end
				end
				if vars.cursor_left then
					if vars.cursor_up or vars.cursor_down then
						vars.cursor.tx -= 4
					else
						vars.cursor.tx -= 5
					end
				end
				if vars.cursor_right then
					if vars.cursor_up or vars.cursor_down then
						vars.cursor.tx += 4
					else
						vars.cursor.tx += 5
					end
				end

				if vars.cursor.tx < -10 then
					if save.loop then
						vars.cursor.tx = 385
						vars.cursor.x = 385
					else
						vars.cursor.tx = -10
						vars.cursor.x = -10
					end
				elseif vars.cursor.tx > 385 then
					if save.loop then
						vars.cursor.tx = -10
						vars.cursor.x = -10
					else
						vars.cursor.tx = 385
						vars.cursor.x = 385
					end
				end

				if vars.cursor.ty < 0 then
					if save.loop then
						vars.cursor.ty = (210 - (save.control_bar and 20 or 0))
						vars.cursor.y = (210 - (save.control_bar and 20 or 0))
					else
						vars.cursor.ty = 0
						vars.cursor.y = 0
					end
				elseif vars.cursor.ty > (210 - (save.control_bar and 20 or 0)) then
					if save.loop then
						vars.cursor.ty = 0
						vars.cursor.y = 0
					else
						vars.cursor.ty = (210 - (save.control_bar and 20 or 0))
						vars.cursor.y = (210 - (save.control_bar and 20 or 0))
					end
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

	-- update position data of cards
	for i = 1, #vars.deck do
		card = vars.deck[i]
		if save.anim_speed == 0 then
			if card.f ~= card.tf then card.f = card.tf end
			if card.x ~= card.tx then card.x = card.tx end
			if card.y ~= card.ty then card.y = card.ty end
			if card.r ~= card.tr then card.r = card.tr end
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
			if card.r ~= card.tr then
				card.r = card.r + (card.tr - card.r) * multiplier
				if (card.r >= card.tr - 0.5) and (card.r <= card.tr + 0.5) then card.r = card.tr end
			end
		end
	end
	for i = 1, #vars.hand do
		card = vars.hand[i]
		if save.anim_speed == 0 then
			if card.f ~= card.tf then card.f = card.tf end
			if card.x ~= card.tx then card.x = card.tx end
			if card.y ~= card.ty then card.y = card.ty end
			if card.r ~= card.tr then card.r = card.tr end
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
			if card.r ~= card.tr then
				card.r = card.r + (card.tr - card.r) * multiplier
				if (card.r >= card.tr - 0.5) and (card.r <= card.tr + 0.5) then card.r = card.tr end
			end
		end
	end

	-- cursor logic
	if save.anim_speed == 0 then
		vars.cursor.x = vars.cursor.tx
		vars.cursor.y = vars.cursor.ty
	else
		vars.cursor.x = vars.cursor.x + (vars.cursor.tx - vars.cursor.x) * multiplier
		vars.cursor.y = vars.cursor.y + (vars.cursor.ty - vars.cursor.y) * multiplier
	end
end

function pickup:draw()
	local deck = vars.deck
	local hand = vars.hand

	drawimage(assets.background, 0, 0)

	-- draw cards in deck
	if #deck > 0 then
		for i = 1, #deck do
			self:draw_card(deck[i])
		end
	end

	-- draw cards in banks
	local handn
	local handl
	local to_draw

	-- if stack isn't empty, we need to try to draw it
	if #hand > 0 then
		-- if the first card in the stack is properly positioned, draw the fake stack graphic, for the illusion of height
		if hand[1].f == 1 and hand[1].r == 0 then
			drawimage(assets.stack, ((hand[1].x - 20) // 2) * 2, ((hand[1].y - ((hand[1].h / 2))) // 2) * 2)
		end
		to_draw = {}
		-- seeing which cards we should draw; from top to bottom
		for n = #hand, 1, -1 do
			handn = hand[n]
			-- if this is the first card, add it to the draw queue no matter what.
			if n == #hand then
				to_draw[#to_draw + 1] = n
			elseif handl ~= nil then
				-- if the X, flip, and rotation are aligned, and the Y positions are close enough,
				if handl.x == handn.x and ((handl.y >= handn.y - 2) and (handl.y <= handn.y + 2)) and handl.f == 1 and handl.r == 0 then
					-- bottom of the visible stack! no more cards to draw
					break
				else
					-- this card will be visible. let's add it to the stack
					to_draw[#to_draw + 1] = n
				end
			end
			handl = handn
		end
		-- now, actually draw the cards! only the ones we know we can see, though — from bottom to top.
		for n = #to_draw, 1, -1 do
			self:draw_card(hand[to_draw[n]])
		end
	end

	-- drawing the cursor
	local cursor = vars.cursor
	drawimage(assets.cursor, (cursor.x // 2) * 2, ((cursor.y // 2) * 2))

	-- draw dialog box, if available
	if value('box') < 1 then
		setcolor(0, 0, 0, (-value('box') + 1) * 0.75, 'black')
		fillrect(0, 0, 400, 240)

		local box_offset = (value('box') * 200) + (save.control_bar and -10 or 0)

		drawimage(assets.box, 79, 39 + box_offset)

		if vars.handler == 'box_complete' then
			drawtext(pixolde_bold, text('box_complete'), 200, 80 + box_offset, center)
			drawtext(vars.box_selection == 1 and pixolde_bold or pixolde, text('box_playagain'), 200, 125 + box_offset, center)
			drawtext(vars.box_selection == 2 and pixolde_bold or pixolde, text('box_titlescreen'), 200, 140 + box_offset, center)
		end
	end

	-- drawing additional metadata
	local extras = '  '
	local score_str = '  '
	local time_str
	local time_len

	extras = extras .. '⭐️ ' .. commalize(vars.score) .. '  '
	score_str = score_str .. '⭐️ ' .. commalize(vars.score) .. '  '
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
		drawtext(pixolde_inverted, extras, 6, 204 + (save.control_bar and 0 or 20))
		if time_len ~= nil and not vars.timer_ticking then
			setcolor(0, 0, 0, 0.5, 'black')
			fillrect(5 + score_len, 200 + (save.control_bar and 0 or 20), time_len, 25)
			setcolor(255, 255, 255, 1, 'black')
		end
	end

	if save.control_bar then
		-- drawing control bar
		setcolor(0, 0, 0, 1, 'black')
		fillrect(0, 220, 400, 20)
		setcolor(255, 255, 255, 1, 'black')

		local controls

		-- parsing controls based on context
		if vars.handler == '' or vars.handler == 'animating' then
			controls = text('control_pleasewait')
		elseif find(vars.handler, 'box') then
			controls = text('control_move_vert') .. text('control_select')
			if handler == 'box_autocomplete' then
				controls = controls .. text('control_back')
			end
		elseif vars.handler == 'playing' then
			controls = text('control_move_all_axes') .. text('control_pick')
			if save.undo and vars.undo_history[1] ~= nil then
				controls = controls .. text('control_undo')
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

function pickup:pick_card()
	local cursor_x = vars.cursor.x + 13
	local cursor_y = vars.cursor.y

	local possible_cards = {}
	card_picked = nil

	for i = 1, #vars.deck do
		local card = vars.deck[i]
		drawrect(card.x, card.y, card.x + card.w, card.y + card.h)
		if card.w ~= nil and card.h ~= nil then
			-- if cursor is within card bounds, it may be being clicked on
			local card_x = card.x - (card.w / 2)
			local card_y = card.y - (card.h / 2)
			if (cursor_x > card_x and cursor_x < (card_x + card.w)) and (cursor_y > card_y and cursor_y < (card_y + card.h)) then
				table.insert(possible_cards, i)
			end
		end
	end

	-- pixel check on potential cards to check for any real hits
	-- working back from the top to get the top most card
	for i = #possible_cards, 1, -1 do
		local card = vars.deck[possible_cards[i]]
		if card.img ~= nil then
			local card_x = card.x - (card.w / 2)
			local card_y = card.y - (card.h / 2)
			if card.img:sample(cursor_x - card_x, cursor_y - card_y) ~= gfx.kColorClear then
				card_picked = possible_cards[i]
				break
			end
		end
	end

	if card_picked ~= nil then
		vars.timer_ticking = true

		local score_change = max((10 * vars.deck[card_picked].i) - floor(vars.time), 10)
		vars.score += score_change

		local hold_x = vars.deck[card_picked].x
		local hold_y = vars.deck[card_picked].y
		local hold_f = vars.deck[card_picked].f
		local hold_r = vars.deck[card_picked].r

		vars.deck[card_picked].tx = 370
		vars.deck[card_picked].ty = (202 - (save.control_bar and 20 or 0)) - (#vars.hand * 0.2)
		vars.deck[card_picked].tf = 1
		vars.deck[card_picked].tr = 0
		table.insert(vars.hand, vars.deck[card_picked])
		table.remove(vars.deck, card_picked)
		randomizecardsfx(pick1, pick2, pick3, pick4, pick5)

		local new_countups = 0
		local new_countdowns = 0

		-- looking for any new countups
		local start = 0
		if #vars.counted_countups > 0 then
			start = vars.counted_countups[#vars.counted_countups]
		end

		if (#vars.hand - start) >= 13 then
			local inc = 0
			for i = max(start, 1), #vars.hand do
				local card = vars.hand[i]
				if card.i == inc + 1 then
					inc += 1
				elseif card.i == 1 then
					inc = 1
				else
					inc = 0
				end
				if inc == 13 then
					new_countups += 1
					save.countups_pickup += 1
					table.insert(vars.counted_countups, i)
					break
				end
			end
		end

		-- looking for any new countdowns
		start = 0
		if #vars.counted_countdowns > 0 then
			start = vars.counted_countdowns[#vars.counted_countdowns]
		end

		if (#vars.hand - start) >= 13 then
			local inc = 14
			for i = max(start, 1), #vars.hand do
				local card = vars.hand[i]
				if card.i == inc - 1 then
					inc -= 1
				elseif card.i == 13 then
					inc = 13
				else
					inc = 14
				end
				if inc == 1 then
					new_countdowns += 1
					save.countdowns_pickup += 1
					table.insert(vars.counted_countdowns, i)
					break
				end
			end
		end

		table.insert(vars.undo_history, {x = hold_x, y = hold_y, f = hold_f, r = hold_r, score_change = score_change, new_countups = new_countups, new_countdowns = new_countdowns})
		if vars.undo_limit > 0 and #vars.undo_history > vars.undo_limit then table.remove(vars.undo_history, 1) end

		vars.moves += 1
		save.total_moves_pickup += 1
		self:extras_width()
		self:check_win()
	else
		save.total_misses_pickup += 1
		playsound(doink)
	end
end

function pickup:playing()
	return vars ~= nil and vars.box_moving ~= nil and vars.redealing ~= nil and ((vars.handler ~= '' and vars.handler ~= 'animating') and not (find(vars.handler, 'box')) and (not vars.redealing))
end

function pickup:save_game()
	-- saving all the variables for later! yummy yummy yummy.
	save.snapshot = deepcopy(vars)
	savegame()
end

function pickup:undo()
	if save.undo and #vars.undo_history > 0 then
		local entry = vars.undo_history[#vars.undo_history]
		save.total_undos_pickup += 1

		vars.hand[#vars.hand].tx = entry.x
		vars.hand[#vars.hand].ty = entry.y
		vars.hand[#vars.hand].tf = entry.f
		vars.hand[#vars.hand].tr = entry.r

		table.insert(vars.deck, vars.hand[#vars.hand])
		table.remove(vars.hand, #vars.hand)

		vars.score -= entry.score_change
		if vars.score < 0 then vars.score = 0 end

		if entry.new_countups > 0 then
			save.countups_pickup -= entry.new_countups
			for i = 1, entry.new_countups do
				table.remove(vars.counted_countups, #vars.counted_countups)
			end
		end

		if entry.new_countdowns > 0 then
			save.countdowns_pickup -= entry.new_countdowns
			for i = 1, entry.new_countdowns do
				table.remove(vars.counted_countdowns, #vars.counted_countdowns)
			end
		end

		table.remove(vars.undo_history, #vars.undo_history)
		vars.moves -= 1
		self:extras_width()
	end
end

function pickup:check_win()
	won = false
	if #vars.deck == 0 then
		won = true
	end
	if won then
		self:win()
	end
	return won
end

function pickup:win()
	if not vars.won then
		vars.won = true

		-- awarding time-based score bonus
		if vars.time >= 30 then
			vars.score += floor(700,000 / vars.time)
			self:extras_width()
		end

		-- adjusting stats
		if vars.score > save.score_pickup then
			save.score_pickup = vars.score
		end
		save.games_won_pickup += 1
		if vars.time < save.best_time_pickup or save.best_time_pickup == 0 then
			save.best_time_pickup = vars.time
		end

		if catalog and save.global then
			queued_score = vars.score
			queued_time = floor(vars.time)
			pd.scoreboards.addScore('pickupdailyscore', queued_score, function()
				pd.scoreboards.addScore('pickupscore', queued_score, function()
					pd.scoreboards.addScore('pickupbesttime', queued_time)
				end)
			end)
		end

		vars.handler = ''
		vars.cursor_up = false
		vars.cursor_down = false
		vars.cursor_left = false
		vars.cursor_right = false
		vars.cursor.ty = 240
		save.snapshot = nil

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

function pickup:restart()
	set_music_level(1)

	vars.handler = ''
	vars.redealing = true
	save.snapshot = nil

	if save.anim_speed > 0 then randomizecardsfx(fan1, fan2, fan3, fan4, fan5) end

	vars.cursor.tx = 200
	vars.cursor.ty = 260
	for i = 1, #vars.deck do
		vars.deck[i].tx = 200
		vars.deck[i].ty = 280
		vars.deck[i].tr = 0
		vars.deck[i].tf = 0
	end
	for i = 1, #vars.hand do
		vars.hand[i].tx = 200
		vars.hand[i].ty = 280
		vars.hand[i].tr = 0
		vars.hand[i].tf = 0
	end
	afterdelay('redeal', 600 / (save.anim_speed / 100), function()
		scenemanager:switchscene(pickup)
	end)
end

function pickup:extras_width()
	local extras = '  '
	extras = extras .. '⭐️ ' .. commalize(vars.score) .. '  '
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

-- ...the visual kind of draw. renders a card with the anchor at its center
function pickup:draw_card(card)
	local f = floor(card.f * 10)
	local x = (card.x // 2) * 2
	local y = (card.y // 2) * 2
	local r = floor(card.r / (360 / num_of_rotations))
	local img
	local img_w
	local img_h
	if f < 2 then
		img = card_images['card_back' .. (r > 0 and ('_rotate' .. r) or '')]
	elseif f < 5 then
		img = card_images['card_backflip3' .. (r > 0 and ('rotate' .. r) or '')]
	elseif f > 5 and f <= 8 then
		img = card_images['card_' .. card.t .. card.i .. 'flip7' .. (r > 0 and ('rotate' .. r) or '')]
	elseif f > 8 then
		img = card_images['card_' .. card.t .. card.i .. (r > 0 and 'rotate' .. r or '')]
	end
	if f ~= 5 then
		img_w, img_h = img:getSize()
		drawimage(img, x - (img_w / 2), y - (img_h / 2))
		card.img = img
		card.w = img_w
		card.h = img_h
	else
		card.img = nil
		card.w = nil
		card.h = nil
	end
end

-- Shuffly code from https://gist.github.com/Uradamus/10323382
function pickup:shuffle(tbl)
	setRandomSeed(pd.getSecondsSinceEpoch())
	for i = #tbl, 2, -1 do
		local j = randInt(1, i)
		tbl[i], tbl[j] = tbl[j], tbl[i]
	end
	return tbl
end

function pickup:keypressed(button)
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
			if vars.box_selection > 2 then
				vars.box_selection = 2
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
				self:restart()
			elseif vars.box_selection == 2 then
				vars.box_moving = true
				resettimer('box', 150, value('box'), 1, 'inSine', function()
					scenemanager:transitionsceneback(title)
				end)
			end
		end
	elseif vars.handler == 'playing' then
		if button == 'up' then
			vars.cursor_up = true
		elseif button == 'down' then
			vars.cursor_down = true
		elseif button == 'left' then
			vars.cursor_left = true
		elseif button == 'right' then
			vars.cursor_right = true
		elseif button == 'b' then
			self:undo()
		elseif button == 'a' then
			self:pick_card()
		end
	end
end

function pickup:keyreleased(button)
	if vars.handler == 'playing' then
		if button == 'up' then
			vars.cursor_up = false
		elseif button == 'down' then
			vars.cursor_down = false
		elseif button == 'left' then
			vars.cursor_left = false
		elseif button == 'right' then
			vars.cursor_right = false
		end
	end
end