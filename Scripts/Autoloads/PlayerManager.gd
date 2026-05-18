extends Node

# --- THÔNG TIN ĐỊNH DANH & GIA TỘC ---
var first_name: String = "Vô"
var family_name: String = "Danh"
func get_full_name() -> String: return family_name + " " + first_name
var spouse: Dictionary = {} # Lưu thông tin vợ/chồng (rỗng nghĩa là đang độc thân)
var children: Array = []    # Mảng chứa danh sách các con

# --- CHỨC VỤ & PHE PHÁI ---
var faction: int = 0 
var job_level: int = 0 
var capitalist_jobs: Array = [] # Sẽ nạp từ JSON
var communist_jobs: Array = []  # Sẽ nạp từ JSON


# --- 1. Thể chất & Đời sống ---
var health: int = 100
var max_health: int = 100
var ap: int = 5          
var max_ap: int = 5
var happiness: int = 80
var age: int = 18        

# --- 2. Chính trị & Quyền lực ---
var power: int = 10      
var prestige: int = 50   
var ambition: int = 50
var money: int = 1000    

# --- 3. Kỹ năng (Năng lực) ---
var iq: int = 50
var leadership: int = 50
var economics: int = 50
var tactics: int = 50
var diplomacy: int = 50

# --- 4. Đặc điểm (Traits) ---
var traits: Array = [] 
var trait_database: Dictionary = {} # Chứa toàn bộ dữ liệu nạp từ JSON

func _ready():
	load_jobs_from_json()
	load_traits_from_json()
	
func load_traits_from_json():
	var file_path = "res://Data/traits.json"
	if FileAccess.file_exists(file_path):
		var file = FileAccess.open(file_path, FileAccess.READ)
		var json_text = file.get_as_text()
		file.close()
		
		var data = JSON.parse_string(json_text)
		if data != null:
			trait_database = data
			print("Đã tải dữ liệu Tính cách từ JSON thành công!")
	else:
		print("Lỗi: Không tìm thấy file traits.json")

# Hàm đọc file JSON trong Godot 4
func load_jobs_from_json():
	var file_path = "res://Data/jobs.json"
	if FileAccess.file_exists(file_path):
		var file = FileAccess.open(file_path, FileAccess.READ)
		var json_text = file.get_as_text()
		file.close()
		
		var data = JSON.parse_string(json_text)
		if data != null:
			capitalist_jobs = data.get("capitalist_jobs", [])
			communist_jobs = data.get("communist_jobs", [])
			print("Đã tải dữ liệu chức vụ từ JSON thành công!")
		else:
			print("Lỗi: File jobs.json sai cấu trúc định dạng JSON.")
	else:
		print("Lỗi: Không tìm thấy file jobs.json")

func get_job_title() -> String:
	# Xác định mảng chức vụ cần quét dựa trên phe phái
	var current_job_list: Array = []
	if faction == 1:
		current_job_list = capitalist_jobs
	elif faction == 2:
		current_job_list = communist_jobs
		
	# Chạy vòng lặp tìm chức vụ có level trùng khớp
	for job_data in current_job_list:
		if job_data.get("level", -1) == job_level:
			return job_data.get("title", "Thường dân")
			
	# Nếu không tìm thấy (hoặc chưa chọn phe), mặc định là Thường dân
	return "Thường dân"
	
func add_trait(trait_id: String):
	# Kiểm tra xem trait có tồn tại trong dữ liệu và nhân vật chưa có trait này không
	if trait_database.has(trait_id) and not traits.has(trait_id):
		traits.append(trait_id)
		
		var trait_data = trait_database[trait_id]
		var effects = trait_data.get("effects", {})
		
		# Quét và áp dụng các hiệu ứng chỉ số
		if effects.has("iq"): iq += effects["iq"]
		if effects.has("leadership"): leadership += effects["leadership"]
		if effects.has("diplomacy"): diplomacy += effects["diplomacy"]
		if effects.has("economics"): economics += effects["economics"]
		if effects.has("ambition"): ambition += effects["ambition"]
		
		if effects.has("max_health"): 
			max_health += effects["max_health"]
			health = mini(health, max_health) # Cập nhật máu hiện tại không vượt quá giới hạn mới
			
		print("Nhân vật đã nhận tính cách bẩm sinh: ", trait_data["name"])
