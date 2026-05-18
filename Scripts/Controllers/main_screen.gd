extends Control

# --- BIẾN GIAO DIỆN CHÍNH ---
@onready var name_label = $MarginContainer/VBoxContainer/NameLabel
@onready var job_label = $MarginContainer/VBoxContainer/JobLabel # Hiển thị chức vụ
@onready var time_label = $MarginContainer/VBoxContainer/TimeLabel
@onready var ap_label = $MarginContainer/VBoxContainer/APLabel
@onready var health_label = $MarginContainer/VBoxContainer/HealthLabel
@onready var money_label = $MarginContainer/VBoxContainer/MoneyLabel
# --- BIẾN CHỈ SỐ ẨN ---
@onready var power_label = $MarginContainer/VBoxContainer/StatsGrid/PowerLabel
@onready var iq_label = $MarginContainer/VBoxContainer/StatsGrid/IQLabel
@onready var leadership_label = $MarginContainer/VBoxContainer/StatsGrid/LeadershipLabel
@onready var tactics_label = $MarginContainer/VBoxContainer/StatsGrid/TacticsLabel
@onready var diplomacy_label = $MarginContainer/VBoxContainer/StatsGrid/DiplomacyLabel
@onready var traits_label = $MarginContainer/VBoxContainer/StatsGrid/TraitsLabel
@onready var next_month_button = $MarginContainer/VBoxContainer/NextMonthButton

# --- BIẾN NÚT HÀNH ĐỘNG ---
@onready var work_button = $MarginContainer/VBoxContainer/ActionPanel/WorkButton
@onready var study_button = $MarginContainer/VBoxContainer/ActionPanel/StudyButton
@onready var rest_button = $MarginContainer/VBoxContainer/ActionPanel/RestButton
@onready var promote_button = $MarginContainer/VBoxContainer/ActionPanel/PromoteButton # Nút thăng tiến

# --- BIẾN CỦA POPUP ĐẶT TÊN ---
@onready var naming_popup = $NamingPopup
@onready var family_name_input = $NamingPopup/PanelContainer/MarginContainer/VBoxContainer/FamilyNameInput
@onready var first_name_input = $NamingPopup/PanelContainer/MarginContainer/VBoxContainer/FirstNameInput
@onready var capitalist_button = $NamingPopup/PanelContainer/MarginContainer/VBoxContainer/FactionButtons/CapitalistButton
@onready var communist_button = $NamingPopup/PanelContainer/MarginContainer/VBoxContainer/FactionButtons/CommunistButton

# --- BIẾN SỰ KIỆN ---
@onready var event_popup = $EventPopup
@onready var event_title = $EventPopup/PanelContainer/MarginContainer/VBoxContainer/EventTitle
@onready var event_desc = $EventPopup/PanelContainer/MarginContainer/VBoxContainer/EventDesc
@onready var options_container = $EventPopup/PanelContainer/MarginContainer/VBoxContainer/OptionsContainer

func _ready():
	naming_popup.show()
	family_name_input.text = ""
	first_name_input.text = ""
	
	# Kết nối tín hiệu
	TimeManager.turn_passed.connect(_on_turn_passed)
	next_month_button.pressed.connect(_on_next_month_pressed)
	
	work_button.pressed.connect(_on_work_pressed)
	study_button.pressed.connect(_on_study_pressed)
	rest_button.pressed.connect(_on_rest_pressed)
	promote_button.pressed.connect(_on_promote_pressed)
	
	# Kết nối 2 nút chọn phe
	capitalist_button.pressed.connect(func(): _on_faction_selected(1))
	communist_button.pressed.connect(func(): _on_faction_selected(2))
	# Kết nối với EventManager
	EventManager.event_triggered.connect(_on_event_triggered)
	event_popup.hide()
	
# ==========================================
# CÁC HÀM XỬ LÝ HÀNH ĐỘNG
# ==========================================
func has_enough_ap(cost: int) -> bool:
	if PlayerManager.ap >= cost:
		return true
	print("Đã hết AP! Hãy qua tháng mới.")
	return false

func _on_work_pressed():
	if has_enough_ap(1):
		PlayerManager.ap -= 1
		PlayerManager.money += randi_range(50, 150)
		# Làm việc cũng giúp tăng uy tín một chút
		PlayerManager.prestige += randi_range(0, 2)
		update_ui()

func _on_study_pressed():
	if has_enough_ap(1):
		PlayerManager.ap -= 1
		PlayerManager.iq += randi_range(1, 3)
		update_ui()

func _on_rest_pressed():
	if has_enough_ap(1):
		PlayerManager.ap -= 1
		PlayerManager.health = mini(PlayerManager.health + 10, PlayerManager.max_health)
		update_ui()

# --- LOGIC THĂNG TIẾN ---
func _on_promote_pressed():
	if has_enough_ap(2): # Thăng tiến tốn 2 AP
		# Yêu cầu thăng tiến: Càng lên cao càng cần nhiều Uy tín và Tiền
		var required_prestige = (PlayerManager.job_level + 1) * 30
		var required_money = (PlayerManager.job_level + 1) * 500
		
		if PlayerManager.prestige >= required_prestige and PlayerManager.money >= required_money:
			PlayerManager.ap -= 2
			PlayerManager.money -= required_money # Tiêu tiền chạy chức
			PlayerManager.job_level += 1
			print("Chúc mừng! Bạn đã thăng chức thành: ", PlayerManager.get_job_title())
		else:
			print("Thất bại! Bạn cần ít nhất ", required_prestige, " Uy tín và $", required_money)
		
		update_ui()

# ==========================================
# CÁC HÀM KHÁC & CẬP NHẬT GIAO DIỆN
# ==========================================
func _on_faction_selected(faction_choice: int):
	var f_name = family_name_input.text.strip_edges()
	var l_name = first_name_input.text.strip_edges()
	if f_name != "": PlayerManager.family_name = f_name
	if l_name != "": PlayerManager.first_name = l_name
	
	PlayerManager.faction = faction_choice
	
	# --- ĐOẠN CODE BỐC THĂM BẮT BUỘC PHẢI CÓ Ở ĐÂY ---
	var all_trait_keys = PlayerManager.trait_database.keys()
	if all_trait_keys.size() >= 2:
		var trait_1 = all_trait_keys.pick_random()
		PlayerManager.add_trait(trait_1)
		
		var trait_2 = trait_1
		while trait_2 == trait_1: # Vòng lặp chống trùng tính cách
			trait_2 = all_trait_keys.pick_random()
		PlayerManager.add_trait(trait_2)
	# ------------------------------------------------
		
	naming_popup.hide()
	update_ui()

func _on_next_month_pressed():
	TimeManager.next_turn()
	EventManager.check_and_roll_event()

func _on_turn_passed(_turn, _month, _year):
	update_ui()

func update_ui():
	# ... (Giữ nguyên phần cập nhật Name, Time, AP, Health, Money cũ) ...
	name_label.text = "Gia chủ: " + PlayerManager.get_full_name() + " (" + str(PlayerManager.age) + " tuổi)"
	
	var faction_str = " (Tư Bản)" if PlayerManager.faction == 1 else " (Cộng Sản)"
	if PlayerManager.faction == 0: faction_str = ""
	job_label.text = "Chức vụ: " + PlayerManager.get_job_title() + faction_str
	
	time_label.text = "Thời gian: Tháng " + str(TimeManager.current_month) + " / Năm " + str(TimeManager.current_year)
	ap_label.text = "Điểm hành động (AP): " + str(PlayerManager.ap) + " / " + str(PlayerManager.max_ap)
	health_label.text = "Sức khỏe: " + str(PlayerManager.health) + "%"
	money_label.text = "Ngân sách: $" + str(PlayerManager.money) + " | Uy tín: " + str(PlayerManager.prestige)
	
	# --- CẬP NHẬT CHỈ SỐ ẨN (MỚI THÊM) ---
	power_label.text = "Quyền lực ngầm: " + str(PlayerManager.power)
	iq_label.text = "Trí tuệ (IQ): " + str(PlayerManager.iq)
	leadership_label.text = "Lãnh đạo: " + str(PlayerManager.leadership)
	tactics_label.text = "Quân sự: " + str(PlayerManager.tactics)
	diplomacy_label.text = "Ngoại giao: " + str(PlayerManager.diplomacy)
	
	# Vô hiệu hóa nút
	var can_act = (PlayerManager.ap > 0)
	work_button.disabled = !can_act
	study_button.disabled = !can_act
	rest_button.disabled = !can_act
	promote_button.disabled = (PlayerManager.ap < 2)
	
	var trait_names = []
	for t_id in PlayerManager.traits:
		if PlayerManager.trait_database.has(t_id):
			trait_names.append(PlayerManager.trait_database[t_id]["name"])
			
	if trait_names.size() > 0:
		# Dùng hàm join để nối các tên lại với nhau bằng dấu phẩy
		traits_label.text = "Tính cách: " + ", ".join(trait_names)
	else:
		traits_label.text = "Tính cách: Bình thường"
	
# ==========================================
# HỆ THỐNG GIAO DIỆN SỰ KIỆN
# ==========================================
func _on_event_triggered(event_data):
	# Điền tiêu đề và mô tả
	event_title.text = event_data["title"]
	event_desc.text = event_data["desc"]
	
	# Xóa các nút cũ đi (nếu có)
	for child in options_container.get_children():
		child.queue_free()
		
	# Tự động tạo nút mới dựa vào số lượng lựa chọn của sự kiện
	for option in event_data["options"]:
		var btn = Button.new()
		btn.text = option["text"]
		# Khi bấm nút, gửi mã effect vào hàm xử lý, rồi đóng Popup
		btn.pressed.connect(func():
			EventManager.process_choice(option["effect"])
			event_popup.hide()
			update_ui()
		)
		options_container.add_child(btn)
		
	# Hiện bảng sự kiện lên (Người chơi buộc phải chọn mới được chơi tiếp)
	event_popup.show()
	
func _on_confirm_pressed():
	var f_name = family_name_input.text.strip_edges()
	var l_name = first_name_input.text.strip_edges()
	if f_name != "": PlayerManager.family_name = f_name
	if l_name != "": PlayerManager.first_name = l_name
	
	# --- BỐC THĂM 2 TÍNH CÁCH NGẪU NHIÊN CHO GIA CHỦ ---
	var all_trait_keys = PlayerManager.trait_database.keys()
	if all_trait_keys.size() >= 2:
		var trait_1 = all_trait_keys.pick_random()
		PlayerManager.add_trait(trait_1)
		
		var trait_2 = trait_1
		while trait_2 == trait_1: # Đảm bảo trait thứ 2 không bị trùng trait thứ 1
			trait_2 = all_trait_keys.pick_random()
		PlayerManager.add_trait(trait_2)
	
	naming_popup.hide()
	update_ui()
