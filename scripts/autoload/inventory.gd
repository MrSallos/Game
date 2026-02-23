extends Node
## Inventory - Global inventory management
## Handles item storage, key items, and documents

signal item_added(item_id: String)
signal item_removed(item_id: String)
signal item_used(item_id: String)

# Item data structure
class ItemData:
	var id: String
	var display_name: String
	var description: String
	var icon_path: String
	var is_key_item: bool
	var is_document: bool
	var document_text: String
	var is_evidence: bool

	func _init(p_id: String = "", p_name: String = "", p_desc: String = "",
			p_icon: String = "", p_key: bool = false, p_doc: bool = false,
			p_doc_text: String = "", p_evidence: bool = false) -> void:
		id = p_id
		display_name = p_name
		description = p_desc
		icon_path = p_icon
		is_key_item = p_key
		is_document = p_doc
		document_text = p_doc_text
		is_evidence = p_evidence


# Current inventory
var items: Dictionary = {}  # item_id -> ItemData

# Item database - all items in the game
var item_database: Dictionary = {}


func _ready() -> void:
	_register_items()


func _register_items() -> void:
	# Key items
	_register("house_key", "House Key", "An old brass key to the Marsh family home.", "", true)
	_register("church_key", "Church Key", "Heavy iron key with a cross-shaped bow.", "", true)
	_register("mill_key", "Mill Key", "A rusted key found in the sheriff's desk.", "", true)
	_register("basement_key", "Basement Key", "A key hidden behind the church altar.", "", true)
	_register("flashlight", "Flashlight", "A heavy metal flashlight. The beam flickers occasionally.", "", true)
	_register("crowbar", "Crowbar", "A bent crowbar. Could pry something open.", "", true)

	# Documents (evidence)
	_register("father_journal_1", "Father's Journal (Early)",
		"Edwin Marsh's journal, early entries. Discusses founding The Congregation.",
		"", true, true,
		"March 14, 1971\n\nThe others have agreed. We will meet at the old mill every third night. What we seek cannot be found in scripture alone. There are older texts, older truths. Harold brought the book from his trip east - leather-bound, pages thin as insect wings. The language is unlike anything I've studied.\n\nWe are seven now. That feels right. Seven pillars.\n\n- E.M.",
		true)

	_register("father_journal_2", "Father's Journal (Middle)",
		"Edwin Marsh's journal, middle entries. The rituals begin.",
		"", true, true,
		"November 2, 1973\n\nThe children don't understand what they're part of. That is by design. Innocence is the catalyst, Harold says. The book is clear on this point. Their fear opens the channel.\n\nGod forgive me. But God is not what answers when we call.\n\nSomething does answer. I have heard it.\n\n- E.M.",
		true)

	_register("father_journal_3", "Father's Journal (Late)",
		"Edwin Marsh's journal, final entries. Something has arrived.",
		"", true, true,
		"August 19, 1978\n\nIt is here. Not fully - not yet - but the membrane is thin now. The fog came three days ago and hasn't lifted. Margaret says she saw it moving between the houses at night. Not walking. Gliding. A shape that doesn't hold still when you look at it.\n\nWe opened the door. We cannot close it.\n\nThe others want to leave. I told them: there is no leaving. Greywater Falls is ITS place now. We belong to it.\n\nDavid must never come back here.\n\n- E.M.",
		true)

	_register("newspaper_clipping", "Newspaper Clipping",
		"A yellowed newspaper clipping about missing children.",
		"", true, true,
		"GREYWATER FALLS GAZETTE - June 15, 1974\n\nTHIRD CHILD MISSING IN TWO MONTHS\n\nSheriff Howard Crane has confirmed that 9-year-old Lily Pemberton has been reported missing, the third child to vanish from Greywater Falls since April. The sheriff's office urges residents to keep children indoors after dark.\n\nReverend Edwin Marsh of First Light Church has organized community prayer vigils.\n\n'We must come together in faith during these dark times,' Rev. Marsh told this paper.",
		true)

	_register("ritual_photograph", "Ritual Photograph",
		"A disturbing photograph found in the mill.",
		"", true, true,
		"[A black-and-white photograph showing seven robed figures standing in a circle. The floor beneath them is marked with symbols. In the center of the circle, something dark and indistinct. The photograph seems to resist focus - the center is always blurry no matter how you hold it.]",
		true)

	_register("sheriff_report", "Sheriff's Report",
		"A hidden report from the sheriff's files.",
		"", true, true,
		"CONFIDENTIAL - OFFICE OF SHERIFF H. CRANE\n\nRE: Missing persons cases 74-01 through 74-05\n\nI know what's happening to these kids. I've known since April. The Reverend and his people are taking them to the mill. I followed them once. I saw enough.\n\nI can't report this. Half the town council is in that group. Judge Harlow. Dr. Pembrook. My own deputy.\n\nGod help me, I'm going to do nothing. Because if I speak, I'm a dead man.\n\nAnd because of what I saw in that basement. What they called up. Some things are bigger than justice.\n\n- H.C.",
		false)

	_register("congregation_ledger", "Congregation Ledger",
		"A coded ledger listing members and meeting dates.",
		"", true, true,
		"THE CONGREGATION OF THE EMBER - ROLL\n\n1. The Shepherd (E.M.) - First Light Church\n2. The Judge (R.H.) - County Courthouse\n3. The Healer (Dr. P.) - Greywater Clinic\n4. The Keeper (H.C.) - Sheriff's Office\n5. The Scholar (H.W.) - Greywater Library\n6. The Builder (T.G.) - Greywater Mill\n7. The Watcher (M.S.) - [illegible]\n\nMeetings: Every third night, mill basement\nNext offering: [multiple dates, increasingly frantic handwriting]",
		true)

	_register("childs_drawing", "Child's Drawing",
		"A crayon drawing found in the church basement.",
		"", true, true,
		"[A child's drawing in crayon. Seven tall figures in black robes surround a smaller figure. Above them, taking up most of the page, is a large dark shape with too many angles. The child has pressed so hard with the black crayon that the paper is torn in places. On the back, in a child's handwriting: 'It watches from the fog']",
		true)

	_register("mothers_letter", "Mother's Letter",
		"A letter from David's mother, hidden in the house.",
		"", true, true,
		"David,\n\nIf you're reading this, I'm gone, and you've come back to this place. I prayed you never would.\n\nYour father is not a good man. I loved him once, before I understood what he was part of. The Congregation took everything from this town - its children, its innocence, its future. And they brought something back in return. Something that lives in the fog.\n\nThere is a way to send it back. The book they used - it has a passage near the end. A reversal. But it requires the truth to be spoken aloud in the place where the door was opened.\n\nBurn the mill if you have to. But close that door.\n\nI love you. I'm sorry I couldn't protect you from this.\n\n- Mom",
		true)

	_register("ritual_book", "The Ember Codex",
		"The book used by the Congregation. Bound in dark leather.",
		"", true, true,
		"[An ancient book bound in leather that feels unpleasantly warm. Most of the text is in an unrecognizable language. Several pages have been bookmarked by Edwin Marsh with handwritten translations.\n\nThe final bookmarked passage reads:\n\n'To sever the tether, seven truths must be spoken at the threshold. The names of the guilty. The names of the taken. The name of That Which Answered. Speak them, and the door closes. The ember dies.'\n\nIn the margin, Edwin has written: 'I could never bring myself to do this. The cost is knowing what we did. All of it. Remembering every face.']",
		true)

	# Utility items
	_register("battery", "Battery", "A fresh battery. Could power something.", "", false)
	_register("lockpick", "Bent Wire", "A piece of wire that could work as a lockpick.", "", false)


func _register(id: String, display_name: String, description: String,
		icon_path: String = "", is_key: bool = false, is_doc: bool = false,
		doc_text: String = "", is_evidence: bool = false) -> void:
	item_database[id] = ItemData.new(id, display_name, description, icon_path, is_key, is_doc, doc_text, is_evidence)


func add_item(item_id: String) -> bool:
	if item_id in item_database and item_id not in items:
		items[item_id] = item_database[item_id]
		item_added.emit(item_id)
		print("[Inventory] Added: %s" % item_database[item_id].display_name)

		# If it's evidence, also register with GameManager
		if item_database[item_id].is_evidence:
			GameManager.collect_evidence(item_id)

		return true
	return false


func remove_item(item_id: String) -> bool:
	if item_id in items:
		items.erase(item_id)
		item_removed.emit(item_id)
		return true
	return false


func has_item(item_id: String) -> bool:
	return item_id in items


func get_item(item_id: String) -> ItemData:
	if item_id in items:
		return items[item_id]
	return null


func get_all_items() -> Array:
	return items.values()


func get_item_count() -> int:
	return items.size()


func use_item(item_id: String) -> bool:
	if item_id in items:
		item_used.emit(item_id)
		return true
	return false
