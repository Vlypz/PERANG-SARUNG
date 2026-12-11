extends RefCounted
class_name CharacterCatalog

# Original PERANG SARUNG heroes. Character appearance is procedural blockout art
# until authored high-detail meshes, rigs, and facial animation assets are added.
static func all_characters() -> Array[Dictionary]:
	return [
		{"id":"bima","name":"Bima","role":"Penjaga","skill":"Tekad Kuat","ultimate":"Semangat Nusantara","skill_type":"guard","ultimate_type":"team_guard","primary":Color(0.12,0.34,0.72),"sarong":Color(0.76,0.12,0.13),"accent":Color(0.98,0.72,0.2),"hair":Color(0.07,0.05,0.04)},
		{"id":"sari","name":"Sari","role":"Pendukung","skill":"Pulih Cepat","ultimate":"Bantuan Sahabat","skill_type":"heal","ultimate_type":"team_heal","primary":Color(0.84,0.32,0.14),"sarong":Color(0.24,0.18,0.62),"accent":Color(0.98,0.78,0.36),"hair":Color(0.12,0.07,0.045)},
		{"id":"jaka","name":"Jaka","role":"Pelari","skill":"Langkah Gesit","ultimate":"Lari Kilat","skill_type":"sprint","ultimate_type":"team_speed","primary":Color(0.16,0.48,0.36),"sarong":Color(0.82,0.58,0.18),"accent":Color(0.88,0.84,0.66),"hair":Color(0.09,0.06,0.04)},
		{"id":"ayu","name":"Ayu","role":"Pengamat","skill":"Fokus Tajam","ultimate":"Peta Terbuka","skill_type":"scan","ultimate_type":"team_scan","primary":Color(0.7,0.28,0.48),"sarong":Color(0.2,0.42,0.64),"accent":Color(0.96,0.76,0.25),"hair":Color(0.12,0.08,0.055)},
		{"id":"bayu","name":"Bayu","role":"Penjaga","skill":"Lapisan Pelindung","ultimate":"Benteng Tim","skill_type":"guard","ultimate_type":"team_guard","primary":Color(0.22,0.42,0.58),"sarong":Color(0.64,0.18,0.12),"accent":Color(0.9,0.72,0.3),"hair":Color(0.08,0.05,0.03)},
		{"id":"citra","name":"Citra","role":"Pendukung","skill":"Perawatan","ultimate":"Pemulihan Tim","skill_type":"heal","ultimate_type":"team_heal","primary":Color(0.72,0.4,0.18),"sarong":Color(0.18,0.48,0.35),"accent":Color(0.98,0.82,0.4),"hair":Color(0.1,0.07,0.05)},
		{"id":"raka","name":"Raka","role":"Pelari","skill":"Sprint Ringan","ultimate":"Gerak Serempak","skill_type":"sprint","ultimate_type":"team_speed","primary":Color(0.36,0.38,0.68),"sarong":Color(0.78,0.2,0.2),"accent":Color(0.9,0.8,0.42),"hair":Color(0.06,0.05,0.04)},
		{"id":"naya","name":"Naya","role":"Pengamat","skill":"Penanda Lawan","ultimate":"Pemetaan Area","skill_type":"scan","ultimate_type":"team_scan","primary":Color(0.78,0.35,0.52),"sarong":Color(0.25,0.38,0.7),"accent":Color(0.98,0.76,0.31),"hair":Color(0.13,0.08,0.06)},
		{"id":"damar","name":"Damar","role":"Penjaga","skill":"Tahan Banting","ultimate":"Perisai Bersama","skill_type":"guard","ultimate_type":"team_guard","primary":Color(0.36,0.3,0.22),"sarong":Color(0.56,0.25,0.15),"accent":Color(0.83,0.72,0.45),"hair":Color(0.08,0.06,0.04)},
		{"id":"kirana","name":"Kirana","role":"Pendukung","skill":"Sentuhan Pulih","ultimate":"Cahaya Harapan","skill_type":"heal","ultimate_type":"team_heal","primary":Color(0.66,0.3,0.72),"sarong":Color(0.16,0.52,0.58),"accent":Color(0.95,0.79,0.43),"hair":Color(0.1,0.07,0.05)},
		{"id":"galang","name":"Galang","role":"Pelari","skill":"Akselerasi","ultimate":"Langkah Juara","skill_type":"sprint","ultimate_type":"team_speed","primary":Color(0.18,0.5,0.58),"sarong":Color(0.76,0.42,0.16),"accent":Color(0.94,0.82,0.4),"hair":Color(0.08,0.05,0.035)},
		{"id":"intan","name":"Intan","role":"Pengamat","skill":"Insting Pulau","ultimate":"Mata Nusantara","skill_type":"scan","ultimate_type":"team_scan","primary":Color(0.75,0.3,0.28),"sarong":Color(0.24,0.42,0.68),"accent":Color(0.98,0.78,0.34),"hair":Color(0.12,0.075,0.05)}
	]


static func get_character(index: int) -> Dictionary:
	var roster := all_characters()
	return roster[posmod(index, roster.size())]


static func get_index_by_id(character_id: String) -> int:
	var roster := all_characters()
	for i in range(roster.size()):
		if roster[i]["id"] == character_id:
			return i
	return 0
