extends Node

#NPC decks and drop lists that can change without a new exe.
#
#npc_decks.gd is still where the lists are edited. tools/deck_publisher.html turns them into an encrypted
#and signed file (live/npc_decks.dat). Once that file is pushed to GitHub, every exe downloads it when it opens.
#	- Only the owner of the private key (npc_decks_private.key, never commit it) can make a file the game accepts,
#	  so an edited file is ignored. The encryption only hides the contents: its key is right here.
#	- No internet: the last file downloaded is used. No valid file at all: the lists inside the exe.
#	- Cards and NPCs this exe doesn't have are skipped, so older exes can read newer files.
#	- In the Godot editor the lists of npc_decks.gd are always used, so changes can be tested right away.

const URL : String = "https://raw.githubusercontent.com/leonardo-d-c/permitted-memories-mod/main/live/npc_decks.dat"
const SAVED_FILE : String = "user://npc_decks.dat"

#These three are filled in by deck_publisher.html, don't edit them by hand
const PUBLIC_KEY : String = ""
const BUILT_IN_REVISION : int = 0
const BUILT_IN_HASH : String = ""

#File: MAGIC, signature of everything after it, IV, AES-256-CBC of {"revision" : int, "decks" : list_of_decks}
const MAGIC : String = "PMDECKS1"
const SIGNATURE_SIZE : int = 256
const IV_SIZE : int = 16
const SECRET : String = "permitted memories mod - npc decks"
const RARITIES : Array = ["UR", "SR", "R", "C"]
const MAX_FILE_SIZE : int = 2 * 1024 * 1024

var live_file : Dictionary = {} #the newest valid file, {} = none
var decks_in_use : Dictionary = {} #filled the first time any scene needs the lists, then fixed until the game closes

func _ready():
	if OS.has_feature("editor") or PUBLIC_KEY == "":
		return
	
	var saved_file = File.new()
	if saved_file.open(SAVED_FILE, File.READ) == OK:
		live_file = read_live_file(saved_file.get_buffer(int(min(saved_file.get_len(), MAX_FILE_SIZE))))
		saved_file.close()
	
	var request = HTTPRequest.new()
	request.timeout = 15
	request.body_size_limit = MAX_FILE_SIZE
	add_child(request)
	request.connect("request_completed", self, "_on_download_completed", [request])
	if request.request(URL) != OK:
		request.queue_free()

func _on_download_completed(result, response_code, _headers, body, request):
	request.queue_free()
	if result != HTTPRequest.RESULT_SUCCESS or response_code != 200:
		print("NPC decks: couldn't download the latest file (result ", result, ", code ", response_code, ")")
		return
	
	var downloaded = read_live_file(body)
	if downloaded.empty() or downloaded.revision <= live_file.get("revision", 0):
		return
	
	var saved_file = File.new()
	if saved_file.open(SAVED_FILE, File.WRITE) == OK:
		saved_file.store_buffer(body)
		saved_file.close()
	
	#If the lists were already used, changing them now could give drops that weren't on the list shown before
	#the duel. The new file is saved, so it's used the next time the game opens.
	if decks_in_use.empty():
		live_file = downloaded

#Called by npc_decks.gd with the lists inside the exe. Returns the ones to use
func get_decks(built_in : Dictionary) -> Dictionary:
	if decks_in_use.empty():
		decks_in_use = built_in.duplicate(true)
		if should_use_live_file(built_in):
			replace_lists(decks_in_use, live_file.decks)
			print("NPC decks: using the downloaded file, revision ", live_file.revision)
	return decks_in_use.duplicate(true)

#The exe can be newer than the file: built after it, or with changes to npc_decks.gd that weren't published yet
func should_use_live_file(built_in : Dictionary) -> bool:
	if live_file.empty() or live_file.revision < BUILT_IN_REVISION:
		return false
	return live_file.revision > BUILT_IN_REVISION or decks_hash(built_in) == BUILT_IN_HASH

func replace_lists(decks : Dictionary, new_decks : Dictionary):
	for npc_name in decks.keys():
		if not new_decks.get(npc_name) is Dictionary:
			continue
		for rarity in RARITIES:
			var new_list = new_decks[npc_name].get(rarity)
			var known_cards = only_known_cards(new_list)
			#If this exe doesn't have any of the new cards, keep the old ones: an empty list could crash the game
			if known_cards.size() > 0 or (new_list is Array and new_list.empty()):
				decks[npc_name][rarity] = known_cards
		
		decks[npc_name].erase("MR")
		var mega_rares = only_known_cards(new_decks[npc_name].get("MR"))
		if mega_rares.size() > 0:
			decks[npc_name]["MR"] = mega_rares

func only_known_cards(ids) -> Array:
	var known_cards : Array = []
	if ids is Array:
		for card_id in ids:
			if CardList.card_list.has(String(card_id).pad_zeros(5)):
				known_cards.append(String(card_id))
	return known_cards

#Same text as decksText() in deck_publisher.html
func decks_hash(decks : Dictionary) -> String:
	var text = ""
	for npc_name in decks.keys():
		text += npc_name + "\n"
		for rarity in ["MR"] + RARITIES:
			text += rarity + ":" + PoolStringArray(decks[npc_name].get(rarity, [])).join(",") + "\n"
	return text.sha256_text()

#Returns {"revision", "decks"}, or {} if the file wasn't made with the private key
func read_live_file(bytes : PoolByteArray) -> Dictionary:
	var header_size = MAGIC.length() + SIGNATURE_SIZE
	var encrypted_size = bytes.size() - header_size - IV_SIZE
	if encrypted_size <= 0 or encrypted_size % 16 != 0 or bytes.subarray(0, MAGIC.length() - 1).get_string_from_ascii() != MAGIC:
		print("NPC decks: this isn't a deck file, ignored")
		return {}
	
	var signature = bytes.subarray(MAGIC.length(), header_size - 1)
	var content = bytes.subarray(header_size, bytes.size() - 1)
	var public_key = CryptoKey.new()
	if public_key.load_from_string("-----BEGIN PUBLIC KEY-----\n" + PUBLIC_KEY + "\n-----END PUBLIC KEY-----\n", true) != OK:
		push_error("NPC decks: PUBLIC_KEY isn't valid")
		return {}
	
	var hashing = HashingContext.new()
	hashing.start(HashingContext.HASH_SHA256)
	hashing.update(content)
	if not Crypto.new().verify(HashingContext.HASH_SHA256, hashing.finish(), signature, public_key):
		print("NPC decks: the file was changed by someone else, ignored")
		return {}
	
	var aes = AESContext.new()
	aes.start(AESContext.MODE_CBC_DECRYPT, SECRET.sha256_buffer(), content.subarray(0, IV_SIZE - 1))
	var decrypted = aes.update(content.subarray(IV_SIZE, content.size() - 1))
	aes.finish()
	
	var padding = decrypted[decrypted.size() - 1] #PKCS#7: the last byte says how many to remove
	var parsed = JSON.parse(decrypted.subarray(0, decrypted.size() - 1 - padding).get_string_from_utf8())
	if parsed.error != OK or not parsed.result is Dictionary or not parsed.result.get("decks") is Dictionary:
		print("NPC decks: couldn't read the file, ignored")
		return {}
	return {"revision" : int(parsed.result.get("revision", 0)), "decks" : parsed.result.decks}
