extends Node

var outfile = "no_file" #bad name for the output directory
var cdpoutput = "no_file" #output from running thread used for recycling output files

func check_for_invalid_chars(file: String) -> Dictionary:
	var output = {
		"contains_invalid_characters" = false,
		"invalid_characters_found" = [],
		"string_without_invalid_characters" = ""
	}
	#check path and file name do not contain special characters
	var check_characters = []
	if file.contains("/"):
		check_characters = file.get_basename().split("/")
	else:
		check_characters.append(file)
		
	var invalid_chars:= []
	var regex = RegEx.new()
	regex.compile("[^a-zA-Z0-9\\-_ :+]")
	for string in check_characters:
		if string != "":
			var result = regex.search_all(string)
			for matches in result:
				var character = matches.get_string()
				if invalid_chars.has(character) == false:
					invalid_chars.append(character)
	
	if invalid_chars.size() == 0:
		output["contains_invalid_characters"] = false
	else:
		output["contains_invalid_characters"] = true
		output["invalid_characters_found"] = invalid_chars
		var cleaned_string = file
		for character in invalid_chars:
			cleaned_string = cleaned_string.replace(character, "")
		output["string_without_invalid_characters"] = cleaned_string
	return output

## Returns properties of a WAV file as a Dictionary:
## {
##   "format": 1 or 3,
##   "channels": number of channels,
##   "samplerate": sample rate in Hz,
##   "bitdepth": bits per sample,
##   "duration": length in seconds
## }
func get_soundfile_properties(file: String) -> Dictionary:
	var soundfile_properties:= {
		"format": 0,
		"channels": 0,
		"samplerate": 0,
		"bitdepth": 0,
		"duration": 0.0
	}
	
	#open the audio file
	var f = FileAccess.open(file, FileAccess.READ)
	if f == null:
		print("Could not find file: " + file)
		#log_console("Could not find file: " + file, true)
		return soundfile_properties  # couldn't open
	
	#Skip the RIFF header (12 bytes: "RIFF", file size, "WAVE")
	f.seek(12)
	
	var audio_chunk_size = 0
	
	#read through file until end of file if needed
	while f.get_position() + 8 <= f.get_length():
		#read the 4 byte chunk id to identify what this chunk is
		var chunk_id = f.get_buffer(4).get_string_from_ascii() 
		#read how big this chunk is
		var chunk_size = f.get_32()
		
		if chunk_id == "fmt ":
			#found the format chunk
			#fmt chunk layout:
			#2 bytes: Audio format (1 = PCM, 3 = IEEE float, etc.)
			#2 bytes: Number of channels (1 = mono, 2 = stereo, ...)
			#4 bytes: Sample rate
			#4 bytes: Byte rate
			#2 bytes: Block align
			#2 bytes: Bits per sample
			#potentially misc other stuff depending on format
			soundfile_properties["format"] = f.get_16() #format 2 bytes: 1 = int PCM, 3 = float
			soundfile_properties["channels"] = f.get_16() #num of channels 2 bytes
			soundfile_properties["samplerate"] = f.get_32() #sample rate 4 bytes
			f.seek(f.get_position() + 6)
			soundfile_properties["bitdepth"] = f.get_16() #bitdepth 2 bytes
			
			#check if we have already found the data chunk (not likely) and break the loop
			if audio_chunk_size > 0:
				f.close()
				break
			#skip to the end of the fmt chunk - max protects against skipping weirdly if wav is malformed and we have already moved too far into the file
			f.seek(f.get_position() + (max(chunk_size - 16, 0)))
		elif chunk_id == "data":
			#this is where the audio is stored
			audio_chunk_size = chunk_size
			#check if we have already found the fmt chunk and break loop
			if soundfile_properties["format"] > 0:
				f.close()
				break
			#skip the rest of the chunk
			f.seek(f.get_position() + chunk_size)
		else:
			#don't care about any other data in the file skip it
			f.seek(f.get_position() + chunk_size)
			
	#close the file
	f.close()
	
	if audio_chunk_size > 0 and soundfile_properties["channels"] > 0 and soundfile_properties["bitdepth"] > 0 and soundfile_properties["samplerate"] > 0:
		#(channels * bitdepth) / 8 - div 8 to convet bits to bytes
		var block_align = int((soundfile_properties["channels"] * soundfile_properties["bitdepth"]) / 8)
		#number of frames = size of audio chunk / block size in bytes
		var num_frames = int(audio_chunk_size / block_align)
		#length in seconds = number of frames / sample rate
		soundfile_properties.duration = (num_frames) / soundfile_properties["samplerate"]
	else:
		#something = 0 and something has gone wrong
		print("No valid fmt chunk found in wav file, unable to establish, format, channel count, samplerate or bit-depth")
		for key in soundfile_properties:
			#normalise dictionary to 0 so code can detect errors later even if some values have ended up in the dictionary
			soundfile_properties[key] = 0
		return soundfile_properties #no fmt chunk found, invalid wav file
		
	return soundfile_properties

#func get_analysis_file_properties(file: String) -> Dictionary:
#	var analysis_file_properties:= {
#		"windowsize": 0,
#		"windowcount": 0,
#		"decimationfactor": 0
#	}
#	
#	#open the audio file
#	var f = FileAccess.open(file, FileAccess.READ)
#	if f == null:
#		print("Could not find file: " + file)
#		return analysis_file_properties  # couldn't open
#	
#	#Skip the RIFF header (12 bytes: "RIFF", file size, "WAVE")
#	f.seek(12)
#	
#	var data_chunk_size = 0
#	
#	#read through file until end of file if needed
#	while f.get_position() + 8 <= f.get_length():
#		#read the 4 byte chunk id to identify what this chunk is
#		var chunk_id = f.get_buffer(4).get_string_from_ascii() 
#		#read how big this chunk is
#		var chunk_size = f.get_32()
#		
#		#if chunk_id == "LIST":
#			#f.seek(f.get_position() + 4) # skip first four bits of data - list type "adtl"
#			#var list_end = f.get_position() + chunk_size
#			#while f.get_position() <= list_end:
#				#var sub_chunk_id = f.get_buffer(4).get_string_from_ascii() 
#				#var sub_chunk_size = f.get_32()
#				#
#				#if sub_chunk_id == "note":
#					#var note_bytes = f.get_buffer(sub_chunk_size)
#					#var note_text = ""
#					#for b in note_bytes:
#						#note_text += char(b)
#					#var pvoc_header_data = note_text.split("\n", false)
#					#var i = 0
#					#for entry in pvoc_header_data:
#						#if entry == "analwinlen":
#							#analysis_file_properties["windowsize"] = hex_string_to_int_le(pvoc_header_data[i+1])
#						#elif entry == "decfactor":
#							#analysis_file_properties["decimationfactor"] =  hex_string_to_int_le(pvoc_header_data[i+1])
#						#i += 1
#					#break
#			##check if we have already found the data chunk (not likely) and break the loop
#			#if data_chunk_size > 0:
#				#f.close()
#				#break
#		if chunk_id == "data":
#			#this is where the audio is stored
#			data_chunk_size = chunk_size
#			break
#		else:
#			#don't care about any other data in the file skip it
#			f.seek(f.get_position() + chunk_size)
#			
#	#close the file
#	f.close()
#	
#	#set window size to size from thread, not ideal but will change when move to using pvocex, see pvocex branch for proper implementation
#	
#	analysis_file_properties["windowsize"] = fft_size
#	
#	if analysis_file_properties["windowsize"] != 0 and data_chunk_size != 0:
#		var bytes_per_frame = (analysis_file_properties["windowsize"] + 2) * 4
#		analysis_file_properties["windowcount"] = int(data_chunk_size / bytes_per_frame)
#	else:
#		print("Error: Could not get information from analysis file")
#		
#	print(analysis_file_properties)
#	return analysis_file_properties
#	
#func hex_string_to_int_le(hex_string: String) -> int:
#	# Ensure the string is 8 characters (4 bytes)
#	if hex_string.length() != 8:
#		push_error("Invalid hex string length: " + hex_string)
#		return 0
#	var le_string = ""
#	for i in [6, 4, 2, 0]: #flip the order of the bytes as ana format uses little endian
#		le_string += hex_string.substr(i, 2)
#	
#	return le_string.hex_to_int()
