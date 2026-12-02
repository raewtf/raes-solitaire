langs = {
	en = {
		-- title screen

		["title_continue"] = "Continue",
		["title_play"] = "Play",
		["title_statistics"] = "Statistics",
		["title_highscores"] = "Global",
		["title_settings"] = "Settings",
		["title_credits"] = "Credits",

		["title_klondike"] = "Klondike",
		["title_spiderette"] = "Spiderette",
		["title_yukon"] = "Yukon",
		["title_pickup"] = "52-Pickup",



		-- prompt boxes

		["box_complete"] = "Game Complete!",
		["box_newdeal"] = "New Deal",
		["box_playagain"] = "Play Again",
		["box_replaydeal"] = "Replay Deal",
		["box_titlescreen"] = "Title Screen",

		["box_no_moves"] = "Seems you're stuck!",
		["box_no_moves_desc"] = "We can't reckon out any\nimmediate moves. Would you\nlike to re-shuffle and try again?",
		["box_no_moves_new"] = "Sure, New Deal",
		["box_no_moves_same"] = "Try This Deal Again",
		["box_no_moves_no"] = "I'll Keep Playing",

		["box_autocomplete"] = "Auto-Complete?",
		["box_autocomplete_desc"] = "All cards revealed! Would\nyou like the game to sort them\ninto their banks automatically?",
		["box_sure"] = "Sure!",
		["box_nothanks"] = "No, Thanks",

		["box_inprogress"] = "Game In Progress",
		["box_inprogress_desc"] = "Starting a new game will\nend your existing game in\nprogress as a loss. Whaddya say?",
		["box_newgame"] = "Start a New Game",
		["box_nevermind"] = "Never Mind, Actually",



		-- how to play

		-- how to play: klondike

		["howtoplay_klondike"] = "How to Play: Klondike",
		["howtoplay_klondike_standard_scoring"] = "Klondike: Standard Scoring",
		["howtoplay_klondike_vegas_scoring"] = "Klondike: Vegas Scoring",
		["howtoplay_klondike_1"] = "In Klondike solitaire, you start\nwith a 'tableau' of 28 cards, plus\na 'deck' with 24 more. The goal's to\nsort the cards into the 'banks'\nat the top, in order, by suit.",
		["howtoplay_klondike_2"] = "In the tableau, cards can be\nstacked by alternating color;\nstarting with K at the top,\ndown to A. In banks, cards are\nstacked by suit, from A to K.",
		["howtoplay_klondike_3"] = "Cards can be flipped and drawn\nfrom the deck, and moved either\ninto the tableau, or straight\ninto a bank. If all cards have\nbeen flipped, it goes from the top.",

		["howtoplay_klondike_4"] = "Deck -> Tableau: +5; Reveal card: +5\nDeck/Tableau -> Bank: +10\nBank -> Tableau: -15\nReversing deck: -100 (1-Draw);\n-50 (2-Draw); -20 (3-Draw)",
		["howtoplay_klondike_5"] = "Timer bonus: +(700,000 / seconds)\n(if the game's taken >30 seconds)\n\nTime penalty: -2 for every\n10 seconds elapsed in-game",

		["howtoplay_klondike_6"] = "Ante $52 for each game\nCard to bank: +$5\n\nIn cumulative scoring, you play\nwith the same pot between games.",

		-- how to play: spiderette

		["howtoplay_spiderette"] = "How to Play: Spiderette",
		["howtoplay_spiderette_standard_scoring"] = "Spiderette: Standard Scoring",
		["howtoplay_spiderette_1"] = "In Spiderette solitaire, you start\nwith a 'tableau' of 28 cards, plus\na 'deck' with 24 more. The goal's to\nsort the cards into four piles of\nthirteen, in order, by suit.",
		["howtoplay_spiderette_2"] = "You can move around the top\ncard in any tableau. If it's part\nof a stack of the same suit,\nin order, then you can pick all\nthose cards up as well!",
		["howtoplay_spiderette_3"] = "You can move any card into\nan empty space on the tableau,\nbut Kings don't have anything\nto stack on top of otherwise,\nso those spots are great for 'em.",
		["howtoplay_spiderette_4"] = "If every spot on the tableau\nis full, then you can 'deal' from\nthe deck, adding seven more cards\ninto the tableau; one at the\ntop of each stack.",
		["howtoplay_spiderette_5"] = "In 'Will o' the Wisp' dealing, every\nslot in the tableau has just three\ncards dealt into it, instead of\nfollowing the typical Klondike\nlayout. This makes it a bit easier.",
		["howtoplay_spiderette_6"] = "You can also adjust how many\nsuits are in play. Less suits\ncan also make the game easier,\nby way of letting more tall\nstacks of alike suits be made.",
		["howtoplay_spiderette_7"] = "\nReveal card: +5\nTableau -> Bank: +10\nBank -> Tableau: -15\nDealing from deck: -50",
		["howtoplay_spiderette_8"] = "Timer bonus: +(700,000 / seconds)\n(if the game's taken >30 seconds)\n\nTime penalty: -2 for every\n10 seconds elapsed in-game",

		-- how to play: yukon

		["howtoplay_yukon"] = "How to Play: Yukon",
		["howtoplay_yukon_standard_scoring"] = "Yukon: Standard Scoring",
		["howtoplay_yukon_vegas_scoring"] = "Yukon: Vegas Scoring",
		["howtoplay_yukon_1"] = "In Yukon solitaire, you start\nwith a 'tableau' of all 52 cards!\nThe goal is to sort the\ncards into the 'banks' at the top,\nin order, by suit.",
		["howtoplay_yukon_2"] = "You can pick up as many cards\nat a time as you want. To\nmove them somewhere else, the\ncolors of the connecting cards\nmust alternate; descending rank.",
		["howtoplay_yukon_3"] = "(If you're playing using Russian\nstacking rules, then the connecting\ncards must match suits exactly;\ndescending rank.) In banks, cards\nare stacked by suit, from A to K.",

		["howtoplay_yukon_4"] = "Reveal card: +5\n\nTableau -> Bank: +10\n\nBank -> Tableau: -15",
		["howtoplay_yukon_5"] = "Timer bonus: +(700,000 / seconds)\n(if the game's taken >30 seconds)\n\nTime penalty: -2 for every\n10 seconds elapsed in-game",

		["howtoplay_yukon_6"] = "Ante $52 for each game\nCard to bank: +$5\n\nIn cumulative scoring, you play\nwith the same pot between games.",

		-- how to play: 52-pickup

		["howtoplay_pickup"] = "How to Play: 52-Pickup",
		["howtoplay_pickup"] = "52-Pickup: Scoring",
		["howtoplay_pickup_1"] = "\nA deck has 52 cards.\n\nYou must pick them up.",
		["howtoplay_pickup_2"] = "Card: +max((10 * rank) - sec.), 10)\nTimer bonus: +(700,000 / seconds)\n(if the game's taken >30 seconds)\nTime penalty: -2 for every\n10 seconds elapsed in-game",



		-- statistics

		["statistics_all_modes"] = "Stats: All Modes",
		["statistics_klondike"] = "Stats: Klondike",
		["statistics_spider"] = "Stats: Spider",
		["statistics_spiderette"] = "Stats: Spiderette",
		["statistics_yukon"] = "Stats: Yukon",
		["statistics_pickup"] = "Stats: 52-Pickup",

		["statistics_playtime"] = "Total play time: ",
		["h"] = " hours, ",
		["m"] = " minutes, and ",
		["s"] = " seconds",
		["h1"] = " hour, ",
		["m1"] = " minute, and ",
		["s1"] = " second",

		["na"] = "[Nothing to report yet!]",

		["statistics_games_played"] = "Total games played: ",
		["statistics_played"] = " games played",
		["statistics_play"] = " game played",

		["statistics_games_won"] = "Total games won: ",
		["statistics_won"] = " games won",
		["statistics_win"] = " game won",

		["statistics_win_rate"] = "Win rate: ",
		["statistics_rate"] = "% of games won",

		["statistics_games_finished"] = "Total games finished: ",
		["statistics_fonish"] = " games finished",
		["statistics_finish"] = " game finished",

		["statistics_finish_rate"] = "Finish rate: ",
		["statistics_fin_rate"] = "% of games finished",

		["statistics_best_time"] = "Best time in a game: ",

		["statistics_high_score"] = "Highest score in a game: ",
		["statistics_points"] = " points",

		["statistics_lowest_moves"] = "Fewest moves in a game: ",
		["statistics_total_moves"] = "Total moves made: ",
		["statistics_moves_minus_undos"] = "Total moves minus total undos: ",
		["statistics_moves"] = " moves",
		["statistics_move"] = " move",

		["statistics_total_undos"] = "Total undos made: ",
		["statistics_undos"] = " undos",
		["statistics_undo"] = " undo",

		["statistics_least_deck_passes"] = "Least deck passes in a game: ",
		["statistics_total_deck_passes"] = "Total deck passes: ",
		["statistics_deck_passes"] = " deck passes",
		["statistics_deck_pass"] = " deck pass",

		["statistics_total_deals"] = "Total deals dealt: ",
		["statistics_deals"] = " deals",
		["statistics_deal"] = " deal",

		["statistics_countups"] = "Total count-ups: ",
		["statistics_ups"] = " count-ups",
		["statistics_up"] = " count-up",

		["statistics_countdowns"] = "Total count-downs: ",
		["statistics_downs"] = " count-downs",
		["statistics_down"] = " count-down",



		-- leaderboards

		["scores_klondike_score"] = "High Scores: Klondike",
		["scores_klondike_daily_score"] = "Today's High Scores: Klondike",
		["scores_klondike_best_time"] = "Best Time: Klondike",
		["scores_klondike_lowest_moves"] = "Fewest Moves: Klondike",

		["scores_spiderette_score"] = "High Scores: Spiderette",
		["scores_spiderette_daily_score"] = "Today's High Scores: Spiderette",
		["scores_spiderette_best_time"] = "Best Time: Spiderette",
		["scores_spiderette_lowest_moves"] = "Fewest Moves: Spiderette",

		["scores_yukon_score"] = "High Scores: Yukon",
		["scores_yukon_daily_score"] = "Today's High Scores: Yukon",
		["scores_yukon_best_time"] = "Best Time: Yukon",
		["scores_yukon_lowest_moves"] = "Fewest Moves: Yukon",

		["scores_pickup_score"] = "High Scores: 52-Pickup",
		["scores_pickup_daily_score"] = "Today's High Scores: 52-Pickup",
		["scores_pickup_best_time"] = "Best Time: 52-Pickup",

		["scores_loading"] = "Loading records, please wait...",
		["scores_failed"] = "Load failed!",
		["scores_empty"] = "No records in this category.",

		["scores_you"] = "(That's you!)",

		["scores_username_cta"] = "Change your username! https://play.date/account",



		-- settings

		["settings"] = "Settings",
		["settings_true"] = "ON",
		["settings_false"] = "OFF",

		-- gameplay settings

		["settings_gameplay"] = "Gameplay",

		["settings_music"] = "Music",
		["settings_music_desc"] = "Toggle background\nmusic during the\ngame, and in menus.",

		["settings_sfx"] = "UI Sound Effects",
		["settings_sfx_desc"] = "Toggle sound effects\nwhen perusing the\ngame's menus;\nand making selections\nduring the game.",

		["settings_card_sfx"] = "Card Sound Effects",
		["settings_card_sfx_desc"] = "Toggle card placing\nsound effects during\nthe game.",

		["settings_undo"] = "Undo",
		["settings_undo_desc"] = "Toggle the ability to\nundo moves in-game;\nletting you revert\ndecisions and try\nagain.",

		["settings_undo_limit"] = "Undo Limit",
		["settings_undo_limit_desc"] = "Change the number\nof undos that you\ncan have queued at\none time. If you\nmake more moves\nthan this number,\nolder moves will be\nforgotten to make\nroom.\n\n_(For this setting\nto have any effect,\nUndo must be ON.)_",

		["settings_undo_limit_0"] = "Unlimited",
		["settings_undo_limit_1"] = "1",
		["settings_undo_limit_5"] = "5",
		["settings_undo_limit_10"] = "10",
		["settings_undo_limit_25"] = "25",
		["settings_undo_limit_50"] = "50",
		["settings_undo_limit_100"] = "100",
		["settings_undo_limit_250"] = "250",
		["settings_undo_limit_500"] = "500",

		["settings_loop"] = "Loop Selection",
		["settings_loop_desc"] = "Toggle the ability for\nthe cursor to loop\naround at the left\nand right edges of\nthe screen in-game.",

		["settings_crank_direction"] = "Crank Direction",
		["settings_crank_direction_desc"] = "Change the directions\nthat the Playdate's\nCrank will register\nrotation in when\nexecuting moves\nduring a game.",

		["settings_crank_direction_0"] = "Clockwise",
		["settings_crank_direction_1"] = "Reverse",
		["settings_crank_direction_2"] = "Both",

		["settings_quickpick"] = "Quick-Pick",
		["settings_quickpick_desc"] = "Toggle the ability to\nuse the Playdate's\nCrank to quickly\npick up stacks of\ncards at once.\n\nTo use Quick-Pick,\npress A to pick up\nthe first card in a\nstack. Then, turn the\nCrank to pick up the\nrest of the stack.",

		["settings_timer"] = "Show Timer",
		["settings_timer_desc"] = "Toggle a timer during\ngameplay, and on the\nend scorecard.\n\n_(Regardless of\nthe selection,\ntime will still be\ncalculated, and\nfactored into scores\nand gameplay\nstatistics.)_",

		["settings_move_count"] = "Show Move Counter",
		["settings_move_count_desc"] = "Toggle a move\ncounter during\ngameplay, and on\nthe end scorecard.\n\n_(Regardless of\nthe selection,\nmoves will still be\ncalculated, and\nfactored into\ngameplay statistics.)_",

		["settings_global"] = "On-line Participation",
		["settings_global_desc"] = "Toggle participation\nin on-line aspects,\ni.e. global records.\nIf this setting is OFF,\nreading and writing\nwill be disabled.\n\n_(If you've submitted\nany data to global\nrecords in the past,\nturning this setting\nOFF will not erase\ndata stored there.)_",

		-- customization settings

		["settings_customization"] = "Customization",

		["settings_card_front"] = "Card Art (Front)",
		["settings_card_front_desc"] = "Change the designs on\nthe front face of the\ncards.",

		["settings_card_front_antennae"] = "Antennae",
		["settings_card_front_big"] = "Large Print",
		["settings_card_front_interstellar"] = "Interstellar",
		["settings_card_front_dynamic"] = "Dynamic",
		["settings_card_front_placeholder"] = "Placeholder",

		["settings_card_front_by"] = "\n\nThis set was made by\n",

		["settings_card_front_casino"] = "Casino",
		["credits_card_front_casino"] = "gurtt",

		["settings_card_front_shattered"] = "Shattered",
		["credits_card_front_shattered"] = "Powerdive Games",

		["settings_card_front_reelistic"] = "Dock of Cods",
		["credits_card_front_reelistic"] = "Toad",

		["settings_card_front_bedbeard"] = "Post Hero",
		["credits_card_front_bedbeard"] = "Scenic Route",

		["settings_card_front_void"] = "Voidblazers",
		["credits_card_front_void"] = "Tijn & Jazzie",

		["settings_card_front_folded"] = "Folded",
		["credits_card_front_folded"] = "DPS2004 (Daphne S.)",

		["settings_card_back"] = "Card Art (Back)",
		["settings_card_back_desc"] = "Change the design on\nthe back face of the\ncards.",

		["settings_card_back_antennae"] = "Antennae",
		["settings_card_back_logo"] = "Logo",
		["settings_card_back_simple"] = "Simple",
		["settings_card_back_gradient"] = "Gradient",
		["settings_card_back_feather"] = "Feather",
		["settings_card_back_dino"] = "Dinosaur",
		["settings_card_back_smiley"] = "Smiley",
		["settings_card_back_fullmoon"] = "Full Moon",
		["settings_card_back_breakfast"] = "Breakfast",
		["settings_card_back_lavalamp"] = "Lava Lamp",
		["settings_card_back_nosignal"] = "No Signal",
		["settings_card_back_peedee"] = "PeeDee",
		["settings_card_back_catalog"] = "Catalog",
		["settings_card_back_bunny"] = "Bunny",
		["settings_card_back_pesto"] = "Pesto",
		["settings_card_back_spiral"] = "Spiral",
		["settings_card_back_nest"] = "Birds' Nest",
		["settings_card_back_plaid"] = "Plaid",
		["settings_card_back_checker"] = "Checkerboard",
		["settings_card_back_circles"] = "Circles",
		["settings_card_back_skull"] = "Skull 'n' Bones",
		["settings_card_back_x"] = "Root Weave",

		["settings_card_back_by"] = "\n\nThis art was made by\n",

		["settings_card_back_joker"] = "Joker",
		["credits_card_back_joker"] = "gurtt",

		["settings_card_back_shattered"] = "Shattered",
		["credits_card_back_shattered"] = "Powerdive Games",

		["settings_card_back_reelistic"] = "Dock of Cods",
		["credits_card_back_reelistic"] = "Toad",

		["settings_card_back_bedbeard"] = "Post Hero",
		["credits_card_back_bedbeard"] = "Scenic Route",

		["settings_card_back_groove"] = "G.R.O.O.V.E.",
		["credits_card_back_groove"] = "Synaptic Sugar",

		["settings_card_back_void"] = "Voidblazers",
		["credits_card_back_void"] = "Tijn & Jazzie",

		["settings_card_back_void_alt"] = "Voidblazers (Alt)",
		["credits_card_back_void_alt"] = "Tijn & Jazzie",

		["settings_card_back_folded"] = "Folded",
		["credits_card_back_folded"] = "DPS2004 (Daphne S.)",

		["settings_cursor"] = "Cursor Design",
		["settings_cursor_desc"] = "Change the design of\nthe in-game cursor.",

		["settings_cursor_cartoon"] = "Cartoon",
		["settings_cursor_pinky"] = "Fancy",
		["settings_cursor_triangle"] = "Simple",
		["settings_cursor_heart"] = "Heart",
		["settings_cursor_diamond"] = "Diamond",
		["settings_cursor_club"] = "Club",
		["settings_cursor_spade"] = "Spade",
		["settings_cursor_retro_light"] = "Retro",
		["settings_cursor_retro_dark"] = "Unix Retro",
		["settings_cursor_pointer"] = "Pointer",
		["settings_cursor_crank"] = "Crank",
		["settings_cursor_paw_light"] = "Paw (Light)",
		["settings_cursor_paw_gray"] = "Paw (Gray)",
		["settings_cursor_paw_dark"] = "Paw (Dark)",
		["settings_cursor_stick"] = "Twig",
		["settings_cursor_fork"] = "Fork",
		["settings_cursor_spoon"] = "Spoon",
		["settings_cursor_bang"] = "*gasp!*",
		["settings_cursor_oar"] = "Oar",

		["settings_backdrop"] = "Backdrop Lightness",
		["settings_backdrop_desc"] = "Change the \"color\"\nof the game board's\nbackground.",

		["settings_card_guide"] = "Card Guide Lightness",
		["settings_card_guide_desc"] = "Change the \"color\"\nof the card guides\non the game board.\n\n_(You can 'disable' the\ncard guide by setting\nthis to the value of\nBackdrop Lightness.)_",

		["settings_anim_speed"] = "Animation Speed",
		["settings_anim_speed_desc"] = "Change the playback\nspeed of in-game\nanimations, such as\ncard movement and\ninitial shuffle.",

		["settings_anim_speed_0"] = "Instant",

		["settings_control_bar"] = "Control Bar",
		["settings_control_bar_desc"] = "Toggle a control bar\nat the bottom of\nthe screen, in the\ngame and in menus,\nthat shows you\ncurrently-available\nbutton actions, as\nwell as a handy\nbattery readout, and\nreal-time clock.",

		["settings_shoulddo24hour"] = "Time Display",
		["settings_shoulddo24hour_desc"] = "Change time display\nin the control bar.\n\n*System*: Display will\nreflect the Playdate's\nown setting.\n*12-Hour*: Time shows\nin AM and PM.\n*24-Hour*: Time shows\nin absolute format.",

		["settings_shoulddo24hour_0"] = "System",
		["settings_shoulddo24hour_1"] = "12-Hour",
		["settings_shoulddo24hour_2"] = "24-Hour",

		["settings_invert"] = "Invert Screen",
		["settings_invert_desc_false"] = "Change the inversion\nof what's on screen.\n\n*Normal*: Standard\ndisplay.\n*Inverted*: Black is\nwhite; white is black.\n*On Noons*: Cycles\nat 12:00a/12:00p.\n*On Sixes*: Cycles\nat 6:00a/6:00p.",
		["settings_invert_desc_true"] = "Change the inversion\nof what's on screen.\n\n*Normal*: Standard\ndisplay.\n*Inverted*: Black is\nwhite; white is black.\n*On Noons*: Cycles\nat 00:00/12:00.\n*On Sixes*: Cycles\nat 06:00/18:00.",

		["settings_invert_0"] = "Normal",
		["settings_invert_1"] = "Inverted",
		["settings_invert_2"] = "On Noons",
		["settings_invert_3"] = "On Sixes",

		-- rules: klondike

		["settings_klondike_rules"] = "Rules: Klondike",

		["settings_klondike_scoring"] = "Scoring",
		["settings_klondike_scoring_desc"] = "Change the display\nof scoring during\nthe game. Please refer\nto the 'How to Play'\nsection for info\non scoring types.\n\n_(Regardless of\nthe selection, any\nsubmission to on-line\nrecords will be\ncounted by Standard\nscoring rules.)_",

		["settings_klondike_scoring_standard"] = "Standard",
		["settings_klondike_scoring_vegas"] = "Vegas",
		["settings_klondike_scoring_vegas_cumulative"] = "Vegas (Cumulative)",
		["settings_klondike_scoring_off"] = "None",

		["settings_klondike_deck_draw"] = "Deck Difficulty",
		["settings_klondike_deck_draw_desc"] = "Change the difficulty\nof the game in\nterms of deck draws.\n\n*1-Draw*: Cards\nare drawn from the\ndeck one-at-a-time.\n*2-Draw*: Cards\nare drawn from the\ndeck two-at-a-time.\n*3-Draw*: Cards\nare drawn from the\ndeck three-at-a-time.",

		["settings_klondike_deck_draw_1"] = "1-Draw",
		["settings_klondike_deck_draw_2"] = "2-Draw",
		["settings_klondike_deck_draw_3"] = "3-Draw",

		["settings_klondike_deck_passes"] = "Deck Passes",
		["settings_klondike_deck_passes_desc"] = "Change the number\nof passes through\nthe deck you're\nallotted per game.\nIf you exceed this\nnumber, you won't be\nable to advance\nthe deck anymore.",

		["settings_klondike_deck_passes_0"] = "Unlimited",
		["settings_klondike_deck_passes_1"] = "1",
		["settings_klondike_deck_passes_2"] = "2",
		["settings_klondike_deck_passes_3"] = "3",
		["settings_klondike_deck_passes_5"] = "5",
		["settings_klondike_deck_passes_10"] = "10",
		["settings_klondike_deck_passes_25"] = "25",
		["settings_klondike_deck_passes_50"] = "50",

		["settings_klondike_shuffle"] = "Shuffle Algorithm",
		-- TODO: add desc for 'Guaranteed' option
		["settings_klondike_shuffle_desc"] = "Change the way the\ncards are shuffled\nat the beginning\nof the game.\n\n*Random*: As if you've\nshuffled a real pack\nof cards. Solvability\nis not guaranteed.\n*Easy*: The starting\nlayout is tweaked\nto be a measure\nmore solvable.",

		["settings_klondike_shuffle_0"] = "Random",
		["settings_klondike_shuffle_1"] = "Easy",
		["settings_klondike_shuffle_2"] = "Guaranteed",

		["settings_klondike_stack_anywhere"] = "Stack on Empties",
		["settings_klondike_stack_anywhere_desc"] = "Change which cards\ncan be stacked into\nempty spaces in the\ntableau.\n\n*Kings Only*: Only\nKings can be stacked\ninto empty spaces.\n*Any Card*: Anything\ncan be stacked into\nan empty space.",

		["settings_klondike_stack_anywhere_true"] = "Any Card",
		["settings_klondike_stack_anywhere_false"] = "Kings Only",

		["settings_klondike_auto"] = "Auto-Complete",
		["settings_klondike_auto_desc"] = "Change behavior for\nwhen all the cards\nin the tableau are\nrevealed.\n\n*None*: You'll need to\nsort cards manually.\n*Prompt*: The game\nwill ask if you want\nit to sort for you.\n*Auto*: The game will\nsort the cards as\nsoon as possible.",

		["settings_klondike_auto_0"] = "None",
		["settings_klondike_auto_1"] = "Prompt",
		["settings_klondike_auto_2"] = "Auto",

		["settings_klondike_prompt_on_no_moves"] = "'Stuck' Prompt",
		["settings_klondike_prompt_on_no_moves_desc"] = "Toggle a prompt for\nif the game can't\nreckon out any\nimmediate moves in\nthe current layout.\n\nBeing stuck is\nreckoned by if no\nmoves can be made\nin the tableau, and\nno more moves are\nfound after thumbing\nthrough the deck.",

		["settings_klondike_crank"] = "Crank-to-Complete",
		["settings_klondike_crank_desc"] = "Change the ability to\nuse the Playdate's\nCrank to auto-sort\nobvious moves, if\nany are available.\n\n*Banks*: Crank only\nsorts cards into the\nbanks at the top.\n*Top-Level*: Crank\nsorts singular cards.\n*Stacks*: Crank sorts\nentire stacks.",

		["settings_klondike_crank_0"] = "None",
		["settings_klondike_crank_1"] = "Banks",
		["settings_klondike_crank_2"] = "Top-Level",
		["settings_klondike_crank_3"] = "Stacks",

		["settings_klondike_ace_order"] = "Ace Order",
		["settings_klondike_ace_order_desc"] = "Change the order of\nsuits in the banks,\nwhen auto-sorting\ne.g. using the Crank.\n\n*No Order*: Cards are\nmatched randomly.\n*Match Suits*: E.g. Red,\nRed, Black, Black.\n*Alternate Suits*: E.g.\nRed, Black, Red, Black.",

		["settings_klondike_ace_order_0"] = "No Order",
		["settings_klondike_ace_order_1"] = "Match Suits",
		["settings_klondike_ace_order_2"] = "Alternate Suits",

		["settings_klondike_flip"] = "Auto-Flip Cards",
		["settings_klondike_flip_desc"] = "Toggle whether or\nnot face-down cards\nin the tableau should\nautomatically flip\nover when uncovered.\n\n_(Manual card flips\ndon't count as extra\nmoves with regards\nto the move counter.)_",

		-- rules: spiderette

		["settings_spiderette_rules"] = "Rules: Spiderette",

		["settings_spiderette_scoring"] = "Scoring",
		["settings_spiderette_scoring_desc"] = "Change the display\nof scoring during\nthe game. Please refer\nto the 'How to Play'\nsection for info\non scoring types.\n\n_(Regardless of\nthe selection, any\nsubmission to on-line\nrecords will be\ncounted by Standard\nscoring rules.)_",

		["settings_spiderette_scoring_standard"] = "Standard",
		["settings_spiderette_scoring_off"] = "None",

		["settings_spiderette_suits"] = "Suits",
		["settings_spiderette_suits_desc"] = "Change how many\nsuits are used in new\ngames of Spiderette.\n\nLowering the number\nof suits will make the\ngame easier to play.",

		["settings_spiderette_will_o_the_wisp"] = "Initial Deal",
		["settings_spiderette_will_o_the_wisp_desc"] = "Change how the cards\nare initially dealt.\n\n*Klondike*: Deals\ncards into the slots\nof the tableau from\n1 on the left, to\n7 on the right.\n*Will o' the Wisp*:\nDeals with three\ncards in each slot\nof the tableau.",

		["settings_spiderette_will_o_the_wisp_false"] = "Klondike",
		["settings_spiderette_will_o_the_wisp_true"] = "Will o' the Wisp",

		["settings_spiderette_prompt_on_no_moves"] = "'Stuck' Prompt",
		["settings_spiderette_prompt_on_no_moves_desc"] = "Toggle a prompt for\nif the game can't\nreckon out any\nimmediate moves in\nthe current layout,\nassuming you've\nalready dealed all\ncards from the deck.",

		["settings_spiderette_crank"] = "Crank-to-Complete",
		["settings_spiderette_crank_desc"] = "Change the ability to\nuse the Playdate's\nCrank to auto-sort\nobvious moves, if\nany are available.\n\n*Banks*: Crank only\nsorts cards into the\nbanks at the top.\n*Top-Level*: Crank\nsorts singular cards.\n*Stacks*: Crank sorts\nentire stacks.",

		["settings_spiderette_crank_0"] = "None",
		["settings_spiderette_crank_1"] = "Banks",
		["settings_spiderette_crank_2"] = "Top-Level",
		["settings_spiderette_crank_3"] = "Stacks",

		["settings_spiderette_ace_order"] = "Ace Order",
		["settings_spiderette_ace_order_desc"] = "Change the order of\nsuits in the banks,\nwhen auto-sorting\ne.g. using the Crank.\n\n*No Order*: Cards are\nmatched randomly.\n*Match Suits*: E.g. Red,\nRed, Black, Black.\n*Alternate Suits*: E.g.\nRed, Black, Red, Black.",

		["settings_spiderette_ace_order_0"] = "No Order",
		["settings_spiderette_ace_order_1"] = "Match Suits",
		["settings_spiderette_ace_order_2"] = "Alternate Suits",

		["settings_spiderette_flip"] = "Auto-Flip Cards",
		["settings_spiderette_flip_desc"] = "Toggle whether or\nnot face-down cards\nin the tableau should\nautomatically flip\nover when uncovered.\n\n_(Manual card flips\ndon't count as extra\nmoves with regards\nto the move counter.)_",

		-- rules: yukon

		["settings_yukon_rules"] = "Rules: Yukon",

		["settings_yukon_scoring"] = "Scoring",
		["settings_yukon_scoring_desc"] = "Change the display\nof scoring during\nthe game. Please refer\nto the 'How to Play'\nsection for info\non scoring types.\n\n_(Regardless of\nthe selection, any\nsubmission to on-line\nrecords will be\ncounted by Standard\nscoring rules.)_",

		["settings_yukon_scoring_standard"] = "Standard",
		["settings_yukon_scoring_vegas"] = "Vegas",
		["settings_yukon_scoring_vegas_cumulative"] = "Vegas (Cumulative)",
		["settings_yukon_scoring_off"] = "None",

		["settings_yukon_stacking"] = "Stacking Rules",
		["settings_yukon_stacking_desc"] = "Change the rules for\ncreating new stacks\nof cards in the\ntableau.\n\n*Yukon*: Cards must\nbe stacked by\nalternating color.\n*Russian*: Cards must\nbe stacked by\nmatching suit.",

		["settings_yukon_stacking_yukon"] = "Yukon",
		["settings_yukon_stacking_russian"] = "Russian",

		["settings_yukon_alaska"] = "Stack Direction",
		["settings_yukon_alaska_desc"] = "Change the\norientation in which\ncards can be\nstacked, judging by\ntheir rank.",

		["settings_yukon_alaska_0"] = "Up",
		["settings_yukon_alaska_1"] = "Down",
		["settings_yukon_alaska_2"] = "Both",

		["settings_yukon_stack_anywhere"] = "Stack on Empties",
		["settings_yukon_stack_anywhere_desc"] = "Change which cards\ncan be stacked into\nempty spaces in the\ntableau.\n\n*Kings Only*: Only\nKings can be stacked\ninto empty spaces.\n*Any Card*: Anything\ncan be stacked into\nan empty space.",

		["settings_yukon_stack_anywhere_true"] = "Any Card",
		["settings_yukon_stack_anywhere_false"] = "Kings Only",

		["settings_yukon_prompt_on_no_moves"] = "'Stuck' Prompt",
		["settings_yukon_prompt_on_no_moves_desc"] = "Toggle a prompt for\nif the game can't\nreckon out any\nimmediate moves in\nthe current layout\nof the tableau.",

		["settings_yukon_crank"] = "Crank-to-Complete",
		["settings_yukon_crank_desc"] = "Change the ability to\nuse the Playdate's\nCrank to auto-sort\nobvious moves, if\nany are available.\n\n*Banks*: Crank only\nsorts cards into the\nbanks at the top.\n*Top-Level*: Crank\nsorts singular cards.\n*Stacks*: Crank sorts\nentire stacks.",

		["settings_yukon_crank_0"] = "None",
		["settings_yukon_crank_1"] = "Banks",
		["settings_yukon_crank_2"] = "Top-Level",
		["settings_yukon_crank_3"] = "Stacks",

		["settings_yukon_ace_order"] = "Ace Order",
		["settings_yukon_ace_order_desc"] = "Change the order of\nsuits in the banks,\nwhen auto-sorting\ne.g. using the Crank.\n\n*No Order*: Cards are\nmatched randomly.\n*Match Suits*: E.g. Red,\nRed, Black, Black.\n*Alternate Suits*: E.g.\nRed, Black, Red, Black.",

		["settings_yukon_ace_order_0"] = "No Order",
		["settings_yukon_ace_order_1"] = "Match Suits",
		["settings_yukon_ace_order_2"] = "Alternate Suits",

		["settings_yukon_flip"] = "Auto-Flip Cards",
		["settings_yukon_flip_desc"] = "Toggle whether or\nnot face-down cards\nin the tableau should\nautomatically flip\nover when uncovered.\n\n_(Manual card flips\ndon't count as extra\nmoves with regards\nto the move counter.)_",



		-- control bar prompts

		["control_play"] = "Ⓐ Play  ",
		["control_draw"] = "Ⓐ Draw  ",
		["control_deal"] = "Ⓐ Deal  ",
		["control_refill"] = "Ⓐ Refill  ",
		["control_flip"] = "Ⓐ Flip  ",
		["control_pick"] = "Ⓐ Pick up  ",
		["control_put"] = "Ⓐ Set down  ",
		["control_put_back"] = "Ⓑ Put back  ",
		["control_undo"] = "Ⓑ Undo  ",
		["control_settings"] = "Ⓒ Options",
		["control_move_hori"] = "↔ Move  ",
		["control_howtoplay"] = "→ How to play  ",
		["control_category"] = "↔ Change category  ",
		["control_move_vert"] = "↕/🎣 Move  ",
		["control_toggle"] = "Ⓐ Toggle  ",
		["control_change"] = "Ⓐ Change  ",
		["control_select"] = "Ⓐ Select  ",
		["control_refresh"] = "Ⓐ Refresh records  ",
		["control_back"] = "Ⓑ Back  ",
		["control_pleasewait"] = "Please wait...",
		["control_auto"] = "Auto-completing, please wait...",
		["control_howtoplay_close_b"] = "←/Ⓑ Close  ",
		["control_howtoplay_previous"] = "←/Ⓑ Previous slide  ",
		["control_howtoplay_next"] = "→/Ⓐ Next slide  ",
		["control_howtoplay_close_a"] = "→/Ⓐ Close  ",
		["control_howtoplay_close_all"] = "↔/Ⓑ/Ⓐ Close  ",
		["control_move_all_axes"] = "➕ Move  ",



		-- slide menu prompts

		["slide_back"] = "back",
		["slide_refresh"] = "refresh",
		["slide_resetthese"] = "reset these",
		["slide_titlescreen"] = "title screen",
		["slide_replaydeal"] = "replay deal",
		["slide_newdeal"] = "new deal",
		["slide_restart"] = "restart",



		-- credits

		["credits_begin"] = "Thanks for playing Rae's Solitaire!",
		["credits_main"] = "Rae (that's me) did...\n...the main game art,\nthe programming,\nthe music, and\nthe sound effects.",
		["credits_guest_decks"] = "Additional card art was made by:\nPowerdive Games, Toad, Scenic\nRoute Software, Synaptic Sugar,\nTijn and Jazzie, gurtt, and\nDPS2004 (Daphne S.).",
		["credits_thanks"] = "With thanks to:\nEli Piilonen for the randomization algo,\nFont End Dev for this nice 'Pixolde' font,\npotch and Kenney, for getting me into Klondike,\nthe Café, for giving me a devlog to call home,\nPanic, as always; and you, for playing!",
	}
}

return langs