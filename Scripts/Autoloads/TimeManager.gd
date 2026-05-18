extends Node

# ==========================================
# QUẢN LÝ THỜI GIAN & LƯỢT (1 Turn = 1 Tháng)
# ==========================================

var current_turn: int = 1
var current_month: int = 1
var current_year: int = 1

# Tín hiệu (Signal) này sẽ phát ra để báo cho Giao diện (UI) biết mỗi khi qua tháng
signal turn_passed(new_turn, new_month, new_year)

# Hàm xử lý việc qua tháng mới
func next_turn():
	current_turn += 1
	current_month += 1
	
	# Nếu qua tháng 12, reset về tháng 1 và cộng thêm 1 năm
	if current_month > 12:
		current_month = 1
		current_year += 1
		PlayerManager.age += 1 # Tăng tuổi nhân vật lên 1
		print("Chúc mừng năm mới! Nhân vật đã ", PlayerManager.age, " tuổi.")
		
	# Hồi phục Điểm hành động (AP) cho nhân vật mỗi tháng
	PlayerManager.ap = PlayerManager.max_ap
		
	# Phát tín hiệu đi
	turn_passed.emit(current_turn, current_month, current_year)
	print("Đã qua lượt. Hiện tại: Tháng ", current_month, " - Năm ", current_year)
