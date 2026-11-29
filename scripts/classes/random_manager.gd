@icon("res://assets/icons/MdiDice.svg")
@abstract class_name RandomManager extends RefCounted

## Table containing 1000 numbers from 0 to 1000. 
static var RNG_TABLE : Array[int] = [544, 391, 982, 623, 646, 863, 187, 650, 166, 692, 171, 150, 196, 522, 844, 462, 685, 163, 817, 352, 778, 966, 767, 656, 491, 795, 217, 492, 893, 183, 616, 210, 720, 310, 878, 465, 57, 712, 497, 935, 715, 277, 365, 117, 876, 387, 608, 976, 176, 271, 580, 831, 959, 764, 648, 714, 752, 688, 380, 330, 182, 636, 866, 768, 851, 109, 233, 26, 761, 782, 202, 601, 517, 243, 717, 630, 948, 418, 882, 843, 763, 992, 249, 443, 455, 660, 605, 313, 278, 323, 247, 750, 38, 857, 75, 61, 957, 914, 803, 124, 634, 73, 659, 283, 194, 895, 928, 143, 852, 488, 135, 413, 839, 947, 119, 811, 973, 54, 175, 594, 361, 300, 141, 853, 888, 490, 781, 181, 341, 64, 445, 584, 572, 741, 364, 589, 22, 904, 956, 7, 421, 965, 354, 345, 86, 184, 123, 338, 894, 542, 949, 77, 867, 887, 941, 698, 90, 252, 515, 134, 250, 429, 786, 410, 596, 427, 298, 758, 65, 454, 379, 85, 955, 858, 371, 912, 155, 329, 430, 775, 306, 909, 713, 218, 489, 334, 507, 261, 952, 402, 835, 565, 294, 10, 723, 29, 305, 195, 367, 827, 179, 220, 314, 919, 198, 213, 191, 971, 31, 448, 890, 258, 227, 356, 611, 903, 703, 974, 765, 327, 686, 848, 376, 458, 547, 981, 281, 127, 799, 997, 644, 56, 745, 674, 551, 582, 83, 777, 880, 936, 792, 516, 8, 321, 296, 464, 58, 587, 753, 972, 604, 112, 201, 937, 81, 158, 689, 868, 518, 280, 390, 669, 120, 810, 847, 911, 289, 526, 447, 710, 615, 535, 588, 602, 573, 920, 416, 23, 771, 225, 479, 610, 735, 476, 392, 43, 930, 27, 91, 145, 248, 841, 337, 918, 170, 290, 205, 553, 816, 989, 185, 543, 245, 546, 718, 570, 825, 651, 230, 559, 987, 870, 121, 19, 814, 55, 463, 647, 372, 70, 709, 436, 908, 628, 564, 84, 791, 214, 687, 101, 963, 104, 793, 931, 457, 726, 332, 333, 861, 451, 441, 593, 14, 477, 854, 358, 377, 652, 901, 466, 728, 106, 521, 396, 943, 968, 275, 467, 431, 984, 69, 999, 693, 5, 612, 107, 641, 160, 152, 411, 471, 424, 563, 339, 102, 242, 162, 524, 291, 873, 165, 216, 434, 215, 494, 823, 336, 343, 550, 164, 613, 318, 408, 188, 501, 704, 363, 705, 756, 331, 193, 629, 978, 874, 599, 917, 621, 172, 889, 842, 346, 627, 251, 505, 807, 292, 13, 504, 49, 254, 994, 721, 190, 426, 549, 428, 189, 977, 964, 404, 344, 818, 415, 241, 437, 506, 581, 679, 824, 161, 395, 975, 653, 897, 192, 905, 473, 498, 896, 34, 557, 212, 523, 500, 872, 68, 138, 316, 80, 136, 990, 423, 815, 665, 860, 961, 224, 422, 950, 892, 362, 759, 845, 619, 42, 110, 229, 207, 180, 538, 590, 838, 279, 370, 556, 940, 389, 568, 886, 99, 37, 320, 520, 295, 307, 385, 368, 3, 276, 142, 988, 381, 513, 211, 953, 840, 801, 583, 676, 663, 773, 850, 342, 272, 862, 739, 631, 576, 661, 684, 76, 21, 151, 130, 780, 922, 760, 483, 995, 690, 635, 716, 910, 561, 35, 787, 552, 796, 221, 262, 970, 25, 849, 639, 63, 545, 743, 979, 598, 678, 53, 696, 574, 39, 72, 450, 539, 779, 622, 856, 638, 284, 335, 958, 932, 449, 737, 985, 929, 732, 533, 702, 405, 672, 414, 828, 36, 94, 939, 159, 71, 819, 528, 440, 642, 983, 486, 927, 266, 282, 885, 95, 223, 18, 525, 420, 805, 328, 222, 772, 24, 776, 400, 855, 373, 626, 146, 60, 670, 826, 273, 865, 537, 534, 933, 846, 312, 244, 734, 798, 566, 461, 821, 624, 585, 326, 325, 637, 802, 633, 425, 11, 62, 822, 435, 729, 804, 87, 902, 879, 178, 208, 16, 962, 579, 236, 967, 869, 366, 730, 12, 432, 297, 274, 877, 439, 113, 128, 206, 571, 643, 186, 532, 409, 711, 237, 600, 493, 527, 20, 509, 749, 386, 510, 324, 675, 299, 668, 900, 383, 197, 960, 514, 384, 859, 232, 923, 751, 375, 946, 555, 219, 129, 789, 177, 934, 666, 74, 774, 125, 348, 820, 655, 460, 315, 540, 260, 597, 785, 986, 311, 699, 139, 97, 111, 757, 554, 809, 926, 481, 4, 530, 748, 149, 347, 595, 137, 694, 475, 925, 499, 257, 79, 133, 32, 808, 100, 48, 456, 303, 654, 122, 836, 800, 740, 695, 747, 52, 691, 993, 126, 606, 744, 118, 980, 558, 913, 708, 200, 59, 453, 226, 407, 755, 591, 17, 45, 924, 401, 754, 738, 658, 871, 484, 40, 47, 614, 98, 915, 51, 609, 833, 30, 969, 41, 682, 433, 353, 762, 562, 256, 998, 203, 487, 144, 2, 419, 417, 239, 470, 15, 357, 899, 474, 607, 727, 228, 9, 884, 733, 645, 240, 503, 891, 255, 560, 82, 496, 140, 495, 883, 578, 640, 246, 830, 700, 0, 168, 829, 452, 398, 577, 797, 586, 485, 442, 625, 907, 351, 304, 406, 399, 875, 569, 916, 238, 548, 541, 673, 393, 592, 157, 469, 657, 269, 209, 468, 945, 340, 154, 812, 502, 832, 231, 996, 567, 78, 66, 264, 806, 378, 359, 394, 944, 667, 93, 898, 478, 115, 722, 317, 617, 736, 783, 683, 267, 620, 116, 397, 33, 951, 921, 837, 234, 864, 44, 88, 769, 512, 108, 881, 287, 511, 508, 446, 105, 991, 382, 575, 50, 92, 403, 681, 286, 784, 954, 204, 6, 706, 301, 529, 167, 28, 618, 173, 519, 794, 350, 309, 169, 746, 293, 632, 131, 742, 697, 253, 174, 285, 302, 1000, 114, 790, 235, 531, 724, 369, 153, 444, 707, 725, 270, 662, 132, 355, 480, 374, 265, 268, 412, 482, 259, 199, 96, 156, 813, 671, 603, 1, 834, 649, 731, 942, 360, 46, 148, 438, 103, 67, 388, 536, 89, 349, 677, 288, 308, 147, 322, 906, 701, 664, 719, 938, 766, 472, 788, 263, 319, 770, 459, 680]

## The index used by the [member RNG_TABLE]. Is increased every time an RNG call is made.
static var table_index : int = 0

static var rng_table_seed : int = 0

## THe number of elements that will exist in the [member RNG_TABLE]
const RNG_TABLE_SIZE : int = 1001

## Function that returns a number from the RNG table.
static func _get_number() -> int:
	
	# If the index is the same number as the number of elements in the table,
	# then reset the index.
	if table_index == RNG_TABLE.size():
		table_index = 0
		return RNG_TABLE[table_index]
	
	# Increases the the index for the RNG table by one.
	table_index += 1
	
	#print_rich("🎲[b] Returning Random Number: [/b]", RNG_TABLE[table_index], "[b] Index: [/b]", table_index)
	FightManager.update_ui_signal.emit()
	return RNG_TABLE[table_index]

## Returns a randomly chosen element of the [param input_array].
static func choose_random_element(input_array : Array) -> Variant:
	
	# Chooses a random integer that ranges from 0 to the size of the input array minus 1.
	var new_index : int = get_remapped_int(0, (input_array.size() - 1))
	
	return input_array[new_index]

## Returns a random float value remapped to the given [param min_value] and [param max_value]
static func get_remapped_float(min_value : float, max_value : float) -> float:
	return remap(_get_number(), 0.0, float(RNG_TABLE.max()), min_value, max_value)

## Returns a random integer value remapped to the given [param min_value] and [param max_value]
static func get_remapped_int(min_value : int, max_value : int) -> int:
	@warning_ignore("narrowing_conversion")
	return remap(_get_number(), 0, int(RNG_TABLE.max()), min_value, max_value)


static func generate_seed() -> void:
	rng_table_seed = randi()

## Creates a basic ordered array, then shuffles it according to the [member rng_table_seed].
static func generate_new_rng_table() -> void:
	seeded_shuffle(range(RNG_TABLE_SIZE))
	return

## Shuffles the given array using the [member rng_table_seed].
static func seeded_shuffle(target_array : Array) -> void:
	
	# Creats a new RNG class used to shuffle the RNG table.
	var rng = RandomNumberGenerator.new()
	
	# Sets the seed for the RNG class to be the rng_table_seed.
	rng.seed = rng_table_seed
	
	# Fisher Yates shuffle algorithm: https://en.wikipedia.org/wiki/Fisher–Yates_shuffle
	
	# Basically goes from the last entry to the first.
	for i in range(target_array.size() -1, 0, -1):
		
		# The target location of the shuffled element
		var j = target_array[rng.randi_range(0, i)]
		
		# Stores the entry so that it can be swapped around properly.
		var temp_entry = target_array[i]
		
		
		# Swaps around the entries at index i and j.
		target_array[i] = target_array[j]
		
		target_array[j] = temp_entry
	
	print_rich("🎲[b] RNG Table: [/b]", target_array)
	
	print_rich("🎲[b] RNG Table Seed: [/b]", rng_table_seed)
	return
	
