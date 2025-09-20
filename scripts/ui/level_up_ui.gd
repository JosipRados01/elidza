extends Control

var card_choices = []

func show_level_up(cards: Array):
	card_choices = cards
	for i in range(3):
		var button = $CenterContainer/CardButtons.get_child(i)
		button.text = cards[i].name + "\n" + cards[i].description
		button.show()
	show()
	get_tree().paused = true

func _on_Card1_pressed():
	select_card(0)

func _on_Card2_pressed():
	select_card(1)

func _on_Card3_pressed():
	select_card(2)

func select_card(index: int):
	card_choices[index]["apply"].call()
	hide()
	get_tree().paused = false
