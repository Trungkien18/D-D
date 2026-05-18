extends Node

# ==========================================
# QUẢN LÝ NPC & TẠO TÊN NGẪU NHIÊN
# ==========================================

# 1. Các danh sách (Database) chứa Họ và Tên
var family_names = ["Nguyễn", "Trần", "Lê", "Phạm", "Hoàng", "Huỳnh", "Phan", "Vũ", "Võ", "Đặng", "Bùi", "Đỗ", "Hồ", "Ngô", "Dương", "Lý"]
var first_names_male = ["Anh", "Tuấn", "Minh", "Bảo", "Hùng", "Cường", "Khoa", "Đạt", "Kiên", "Trung", "Nghĩa", "Thành", "Vinh", "Phúc", "Lâm"]
var first_names_female = ["Trang", "Linh", "Phương", "Hương", "Thảo", "Hà", "Mai", "Ngọc", "Chi", "Quỳnh", "Lan", "Nhung", "Thanh", "Yến", "My"]

# 2. Danh sách lưu trữ toàn bộ NPC đang sống trong game
var all_npcs: Array = []


# --- HÀM 1: Sinh Tên Ngẫu Nhiên ---
func generate_random_name(is_male: bool) -> String:
	# Hàm pick_random() của Godot 4 tự động lấy 1 phần tử ngẫu nhiên trong mảng
	var f_name = family_names.pick_random() 
	var l_name = ""
	
	if is_male:
		l_name = first_names_male.pick_random()
	else:
		l_name = first_names_female.pick_random()
		
	return f_name + " " + l_name


# --- HÀM 2: Tạo một NPC hoàn chỉnh với các chỉ số ---
func create_random_npc(age_min: int = 18, age_max: int = 60) -> Dictionary:
	# Tung đồng xu xem nam hay nữ (0 hoặc 1)
	var is_male = (randi() % 2 == 0) 
	var full_name = generate_random_name(is_male)
	
	# Tạo một cuốn từ điển (Dictionary) chứa dữ liệu của NPC này
	var new_npc = {
		"name": full_name,
		"is_male": is_male,
		"age": randi_range(age_min, age_max), 
		
		# Các chỉ số ngẫu nhiên ban đầu
		"health": randi_range(60, 100),
		"power": randi_range(5, 40),
		"prestige": randi_range(10, 60),
		"iq": randi_range(40, 90),
		"leadership": randi_range(30, 80),
		"tactics": randi_range(10, 80),
		
		"traits": [] # Mảng chứa tính cách sẽ thêm sau
	}
	
	# Lưu NPC này vào danh sách quản lý chung
	all_npcs.append(new_npc)
	
	return new_npc
