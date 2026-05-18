extends Node

signal event_triggered(event_data)
var pending_chained_events: Array = []
var event_database: Dictionary = {} # Sẽ nạp hoàn toàn từ file JSON

func _ready():
	load_events_from_json()

# Hàm nạp dữ liệu sự kiện từ file JSON
func load_events_from_json():
	var file_path = "res://Data/events.json"
	if FileAccess.file_exists(file_path):
		var file = FileAccess.open(file_path, FileAccess.READ)
		var json_text = file.get_as_text()
		file.close()
		
		var data = JSON.parse_string(json_text)
		if data != null:
			event_database = data
			print("Đã tải kho dữ liệu Sự kiện từ JSON thành công!")
		else:
			print("Lỗi: File events.json sai cấu trúc định dạng JSON.")
	else:
		print("Lỗi: Không tìm thấy file events.json")

# ==========================================
# HỆ THỐNG KIỂM TRA & KÍCH HOẠT SỰ KIỆN
# ==========================================
func check_and_roll_event():
	# 1. Kiểm tra sự kiện ĐẢO CHÍNH (Vẫn giữ điều kiện đặc biệt như cũ)
	if PlayerManager.job_level >= 10 and PlayerManager.prestige < 15 and PlayerManager.power < 15:
		trigger_event("coup_detat")
		return

	# 2. Kiểm tra sự kiện Đại hội (Cứ mỗi 5 năm = 60 tháng)
	if TimeManager.current_month == 1 and TimeManager.current_year % 5 == 0 and PlayerManager.job_level >= 3:
		trigger_event("party_congress")
		return

	# 3. Kích hoạt Chuỗi sự kiện liên hoàn đang chờ (Hậu quả luôn xảy ra không phụ thuộc cấp bậc)
	if pending_chained_events.size() > 0:
		if randi() % 100 < 40:
			var next_event = pending_chained_events.pop_front()
			trigger_event(next_event)
			return

	# 4. Sự kiện ngẫu nhiên thông thường (15% cơ hội xảy ra mỗi tháng)
	if randi() % 100 < 15:
		# Tạo một mảng trống để chứa các sự kiện đủ điều kiện cấp bậc
		var valid_events: Array = []
		
		# Lấy cấp bậc hiện tại của người chơi làm mốc lọc
		var current_level = PlayerManager.job_level
		
		# Duyệt qua từng sự kiện trong cơ sở dữ liệu nạp từ JSON
		for event_key in event_database.keys():
			# Bỏ qua các sự kiện đặc biệt (Đại hội, Đảo chính, và phần sau của chuỗi sự kiện)
			if event_key == "party_congress" or event_key == "coup_detat" or event_key == "secret_mine_2":
				continue
				
			var event_data = event_database[event_key]
			
			# Kiểm tra xem cấp bậc của người chơi có nằm trong khoảng cho phép của sự kiện không
			var min_lvl = event_data.get("min_job_level", 0)
			var max_lvl = event_data.get("max_job_level", 99)
			
			if current_level >= min_lvl and current_level <= max_lvl:
				valid_events.append(event_key)
		
		# Nếu tìm thấy các sự kiện phù hợp với cấp bậc hiện tại, tiến hành bốc ngẫu nhiên 1 cái
		if valid_events.size() > 0:
			var random_event = valid_events.pick_random()
			trigger_event(random_event)

	if randi() % 100 < 15:
		# Lấy danh sách các key sự kiện thông thường từ file JSON trừ sự kiện đặc biệt
		var normal_events = ["scandal_bribes", "secret_mine_1"]
		var random_event = normal_events.pick_random()
		trigger_event(random_event)

func trigger_event(event_key: String):
	if event_database.has(event_key):
		event_triggered.emit(event_database[event_key])

# ==========================================
# XỬ LÝ HẬU QUẢ KHI NGƯỜI CHƠI CHỌN
# ==========================================
func process_choice(effect_code: String):
	match effect_code:
		"scandal_bribe": PlayerManager.money -= 1000
		"scandal_power": PlayerManager.power -= 20
		"scandal_ignore": PlayerManager.prestige -= 50
		
		"coup_fight":
			if PlayerManager.tactics >= 60:
				PlayerManager.prestige += 50
				print("Đảo chính thất bại! Bạn đã đàn áp thành công.")
			else:
				PlayerManager.health -= 50
				PlayerManager.job_level = 0
				PlayerManager.power = 0
				print("Bị thương nặng và phế truất!")
		"coup_surrender":
			PlayerManager.money = 0
			PlayerManager.job_level = 0
			PlayerManager.prestige = 0
			print("Bỏ trốn thành công nhưng mất tất cả.")
			
		"congress_lobby":
			PlayerManager.money -= 2000
			PlayerManager.prestige += 50
		"congress_speech":
			if PlayerManager.diplomacy >= 50:
				PlayerManager.power += 30
			else:
				PlayerManager.prestige -= 10
				
		"mine_illegal":
			PlayerManager.money += 3000
			pending_chained_events.append("secret_mine_2")
		"mine_legal":
			PlayerManager.prestige += 20
			
		"mine_bribe": PlayerManager.money -= 2000
		"mine_scapegoat":
			PlayerManager.leadership -= 10
			PlayerManager.prestige -= 30
