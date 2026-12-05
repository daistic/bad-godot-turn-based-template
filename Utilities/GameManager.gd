extends Node

var battle_points: int = 0

var sword_list: Array[SwordStats] = [
	preload("uid://cdewnx2262kwl"),
	preload("uid://cjvpwg2k7x7p1"),
	preload("uid://dw71x3vldf4fj")
]

var shield_list: Array[ShieldStats] = [
	preload("uid://mrhe2w7n4pf"),
	preload("uid://cvxa25tuiejgo"),
	preload("uid://dmeqcq7og3cmd")
]

const ENEMY_1: PackedScene = preload("uid://csq7op3wu3j42")
const ENEMY_2: PackedScene = preload("uid://bw2grhimv36c")
const ENEMY_3: PackedScene = preload("uid://d1ettdw55ek4k")
const ENEMY_4: PackedScene = preload("uid://ht8g6ddbmgml")
const ENEMY_5: PackedScene = preload("uid://cavn75kb1oxjl")

var enemy_list: Array[PackedScene] = [
	ENEMY_1, ENEMY_2, ENEMY_3, ENEMY_4, ENEMY_5
]
