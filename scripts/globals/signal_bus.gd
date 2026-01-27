extends Node
## Global signal bus for decoupled communication between game systems

# Die signals
signal die_clicked(die: Node)
signal die_selected(die: Node)
signal die_deselected(die: Node)

# Game flow signals
signal draw_started
signal draw_completed
signal roll_started
signal roll_completed
signal score_submitted(result: Dictionary)
signal hand_used
signal discard_used
signal reroll_used

# Round signals
signal round_started(round_number: int)
signal subround_started(subround_number: int)
signal target_reached(score: int)
signal target_failed
signal game_over(won: bool)

# UI signals
signal score_preview_requested
signal sort_requested
