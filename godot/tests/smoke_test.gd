extends SceneTree
## Fail if the game script does not parse, scene does not initialize, or
## the basic interactive stage is missing. Export success is not enough.

func _initialize() -> void:
 call_deferred("_verify")

func _fail(reason: String) -> void:
 push_error("GODOT SMOKE TEST FAILED: " + reason)
 quit(1)

func _verify() -> void:
 var packed: PackedScene = load("res://main.tscn") as PackedScene
 if packed == null:
  _fail("main.tscn cannot load")
  return
 var game: Node = packed.instantiate()
 if game == null or game.get_script() == null:
  _fail("Main GDScript failed to parse or attach")
  return
 root.add_child(game)
 await process_frame
 if game.get("phase") != "menu":
  _fail("Startup menu did not initialize")
  return
 if game.get("studio") == null or game.get("camera") == null or game.get("panel") == null:
  _fail("Studio, camera or UI missing")
  return
 var cues: Node=game.get("answer_cues")
 if cues==null or cues.get_node_or_null("CorrectAnswerCue")==null or cues.get_node_or_null("WrongAnswerCue")==null:
  _fail("Correct/wrong answer sound effects are missing")
  return
 cues.call("play_answer",true)
 var correct_audio: AudioStreamPlayer=cues.get_node("CorrectAnswerCue")
 if not correct_audio.playing or correct_audio.stream==null:
  _fail("Correct-answer sting did not start")
  return
 cues.call("play_answer",false)
 var wrong_audio: AudioStreamPlayer=cues.get_node("WrongAnswerCue")
 if not wrong_audio.playing or wrong_audio.stream==null or correct_audio.playing:
  _fail("Wrong-answer sting failed to start or interrupt the first cue")
  return
 wrong_audio.stop()
 if game.get("stage_clock") == null or game.get("table_prize") == null:
  _fail("3D clock or table prize LED missing")
  return
 # Verify a fresh game uses shuffled, nonrepeating regular Hunter draws.
 game.call("_start_show", "hunt")
 var picked:Dictionary={}
 for i in range(6):
  var selected:String=game.call("_draw_round_hunter")
  if selected=="The Raven" or picked.has(selected):
   _fail("Random Hunter bag repeated or selected final boss in regular rounds")
   return
  picked[selected]=true
 if picked.size()!=6 or (game.get("available_round_hunters") as Array).size()!=0:
  _fail("Hunter bag did not distribute all six ordinary Hunters")
  return
 game.call("_start_show", "hunt")
 await process_frame
 var lair:Node=game.get("studio").get_node_or_null("RavensLairArchitecture")
 if lair==null or lair.get_child_count()<20:
  _fail("Original 3D Raven's Lair architecture missing")
  return
 if game.get("studio").get_node_or_null("WolfpackColiseumArchitecture")!=null:
  _fail("Coliseum geometry leaked into the Hunt set")
  return
 if game.get("phase") != "builder_intro":
  _fail("Cash Builder did not initialize")
  return
 # Clock must keep running even after rebuilding an answer screen.
 game.set("phase","builder")
 var timer: Timer=game.get("countdown")
 timer.start()
 game.call("_question_screen")
 await process_frame
 var lower_third: PanelContainer=game.get("question_panel")
 var answer_buttons: Array=game.get("question_buttons")
 if lower_third==null or not lower_third.visible or answer_buttons.size()!=4:
  _fail("Broadcast red-black question and four answers did not render")
  return
 if timer.is_stopped():
  _fail("Cash Builder clock stopped while displaying first question")
  return
 var before: float=game.get("time_remaining")
 game.call("_tick")
 if float(game.get("time_remaining"))>=before:
  _fail("Cash Builder clock did not count down")
  return
 game.call("_respond",int(game.get("active_question")[2]))
 await process_frame
 if timer.is_stopped():
  _fail("Cash Builder clock stopped after an answer")
  return
 timer.stop()
 game.call("_begin_hunter_intro")
 await process_frame
 var dialogue_box: PanelContainer=game.get("dialogue_panel")
 if dialogue_box==null or not dialogue_box.visible:
  _fail("RPG sentence dialogue box was not shown during Hunter entrance")
  return
 var previous_sentence: String=(game.get("dialogue_line") as Label).text
 game.call("_next_dialogue_sentence")
 if (game.get("dialogue_line") as Label).text==previous_sentence:
  _fail("Dialogue did not advance by one sentence")
  return
 if game.get("host_rear_screen")==null:
  _fail("Host rear studio screen missing")
  return
 var led_banks: Array=game.get("uk_led_banks")
 if led_banks.size()<30:
  _fail("Side LED banks missing")
  return
 var screen: Node3D=game.get("hunter_tron")
 if screen==null:
  _fail("Hunter screen missing")
  return
 var active_name:String=str(game.get("current_hunter"))
 if active_name=="The Raven" or (game.get("available_round_hunters") as Array).size()!=5:
  _fail("New contestant did not draw a random regular Hunter")
  return
 if str(game.get("tron_title").text)!=active_name.to_upper():
  _fail("Hunter portrait and titantron are out of sync: selected=%s; tron=%s" % [active_name,str(game.get("tron_title").text)])
  return
 if str(game.get("last_intro_joke")).is_empty():
  _fail("Arianna did not announce playful Hunter banter")
  return
 var intro_lines:Array=game.get("dialogue_queue")
 if not intro_lines.has(game.get("last_intro_joke")) and str(game.get("dialogue_line").text)!=str(game.get("last_intro_joke")):
  _fail("Arianna's teasing introduction was not queued for delivery")
  return
 game.call("_set_hunter_presentation","The Red Raider",true)
 var text_node: Label3D=game.get("tron_title")
 if text_node.text!="THE RED RAIDER":
  _fail("Hunter identity did not update")
  return
 # Professor is the grown-up Karli-Rae: she wears glasses, not braces.
 var adult_professor:Node3D=game.call("_featured_hunter","The Professor")
 var model_braces:bool=false
 var model_glasses:int=0
 var smooth_body:bool=false
 for child in adult_professor.get_children():
  if child.name=="BracesSmile" or child.name=="Bracket":
   model_braces=true
  if child is MeshInstance3D and child.mesh is TorusMesh:
   model_glasses+=1
  if child.name=="JacketTorso" and child is MeshInstance3D and child.mesh is SphereMesh:
   smooth_body=true
 if model_braces or model_glasses<2 or not smooth_body:
  _fail("Adult Professor look: braces=%s, glasses=%d, rounded torso=%s" % [str(model_braces),model_glasses,str(smooth_body)])
  return
 adult_professor.queue_free()
 game.call("_set_hunter_presentation","The Professor",true)
 var route: Array=game.get("entrance_waypoints")
 var bridge: Array=game.get("bridge_lights")
 if route.size()<5 or bridge.size()<10:
  _fail("Detached cave bridge and waypoint walkout are missing")
  return
 # Hunt's cave must be centered behind the raised Hunter end, never at the
 # low/contestant side or out on the old right-hand entrance wing.
 var lair_start: Vector3=route[0]
 var hunter_end: Vector3=route[route.size()-1]
 if absf(lair_start.x)>0.2 or lair_start.z>=hunter_end.z-4.0:
  _fail("Hunter lair must be centered behind the elevated end of the table")
  return
 for i in range(route.size()-1):
  if route[i+1].z<=route[i].z:
   _fail("Hunter path must move forward from the rear cave to the table")
   return
 if absf(hunter_end.x)>0.2 or hunter_end.z>=-3.0:
  _fail("Hunter entrance must finish at the raised table end")
  return
 var sloped: Node3D=game.get("tilt_table")
 if sloped==null or sloped.rotation_degrees.x<14.0 or sloped.position.z<0.5:
  _fail("Chase-style tilted quiz table missing")
  return
 if sloped.to_global(Vector3(0,0,-3.0)).y<=sloped.to_global(Vector3(0,0,3.0)).y:
  _fail("Hunter end of tilted table must be higher than contestant end")
  return
 if game.get("phase") != "entrance" or game.get("hunter_avatar") == null:
  _fail("Hunter entrance did not initialize")
  return
 game.call("_hunter_sits_and_speaks")
 await process_frame
 game.call("_show_offers")
 game.call("_head_to_head")
 await process_frame
 if game.get("phase") != "head_to_head" or game.get("contestant_avatar") == null:
  _fail("Hunter desk and active contestant failed to initialize")
  return
 var board: Array=game.get("board_marks")
 if board.size() != 7:
  _fail("Seven-step LED table tracker is missing")
  return
 # A routine success must not play the final Raven-defeat celebration.
 game.call("_show_result",true)
 await process_frame
 if bool(game.get("raven_defeated_celebration")) or game.get("victory_confetti")!=null:
  _fail("Ordinary victory incorrectly triggered the final Raven confetti")
  return
 # Only winning after the Raven's final clock expires activates the finale.
 game.set("phase","final_raven")
 game.call("_show_result",true)
 await process_frame
 if not bool(game.get("raven_defeated_celebration")):
  _fail("Defeating The Raven did not trigger the celebration")
  return
 var confetti: Node3D=game.get("victory_confetti")
 if confetti==null or confetti.get_child_count()!=3:
  _fail("Raven defeat confetti shower missing its three color emitters")
  return
 for effect in confetti.get_children():
  if not (effect is CPUParticles3D) or not effect.emitting:
   _fail("Raven confetti shower is not active")
   return
 if not str(game.get("message")).contains("RAVEN HAS BEEN DEFEATED"):
  _fail("Raven defeat victory announcement missing")
  return
 game.call("_main_menu")
 await process_frame
 if bool(game.get("raven_defeated_celebration")):
  _fail("Raven celebration stayed active after returning to menu")
  return
 # Every broadcast avatar must now have a smooth mesh head and torso.
 var host_actor:Node3D=game.get("host_avatar")
 if host_actor==null or host_actor.get_node_or_null("Head")==null:
  _fail("Arianna's smooth 3D head is missing")
  return
 if not (host_actor.get_node("Head") as MeshInstance3D).mesh is SphereMesh:
  _fail("Arianna still has a blocky placeholder head")
  return
 if host_actor.get_node_or_null("HairCrown")==null or host_actor.get_node_or_null("GlassesFrame")==null:
  _fail("Arianna's red hairstyle or glasses were not modeled")
  return
 game.call("_start_show", "btw")
 await process_frame
 if game.get("phase") != "builder_intro":
  _fail("Beat the Wolfpack did not initialize")
  return
 var coliseum:Node=game.get("studio").get_node_or_null("WolfpackColiseumArchitecture")
 if coliseum==null or coliseum.get_child_count()<20:
  _fail("Original 3D Wolfpack Coliseum arena architecture missing")
  return
 if game.get("studio").get_node_or_null("RavensLairArchitecture")!=null:
  _fail("Raven's Lair architecture leaked into Beat the Hunters")
  return
 var new_lineup:Array=game.get("btw_lineup")
 var all_hunters:Dictionary={}
 for named in new_lineup:
  all_hunters[str(named)]=true
 if new_lineup.size()!=7 or all_hunters.size()!=7:
  _fail("Beat the Hunters must shuffle every Hunter into a unique gallery spot")
  return
 var hunters: Array=game.get("btw_actors")
 var spotlights: Array=game.get("btw_spotlights")
 if hunters.size()!=7 or spotlights.size()!=7:
  _fail("Full 3D Beat the Wolfpack seven-Hunter lineup is missing")
  return
 for hunter in hunters:
  if hunter==null or hunter.get_child_count()<5:
   _fail("A Hunter has no playable 3D character mesh")
   return
 var seated_gallery:Node=game.get("studio").get_node_or_null("SeatedHunterGallery")
 if seated_gallery==null:
  _fail("Beat the Hunters seated gallery architecture missing")
  return
 var gallery_stations:int=0
 for child in seated_gallery.get_children():
  if child.name.begins_with("HunterStation_"):
   gallery_stations+=1
 if gallery_stations!=7:
  _fail("Expected exactly seven individual Hunter desks and chairs")
  return
 for i in range(hunters.size()):
  if hunters[i].name!="BTW_Hunter_%d"%i:
   _fail("Beat the Hunters randomized avatar station name is inconsistent")
   return
  if hunters[i].get_node_or_null("Head")==null or not hunters[i].get_node("Head").mesh is SphereMesh:
   _fail("The seated Hunter is missing a smooth 3D character head")
   return
  if absf(hunters[i].scale.y-0.72)>0.08:
   _fail("Hunter must use seated proportions rather than standing behind the desk")
   return
 game.set("btw_hunters",3)
 game.call("_btw_intro")
 await process_frame
 if game.get("studio_camera_shot")!="btw_hunters" or spotlights[2].light_energy<2.0 or spotlights[3].light_energy>1.0:
  _fail("Selected BTW Hunters or camera did not activate")
  return
 game.set("time_remaining",60.0)
 game.set("btw_clock",75.0)
 game.call("_btw_duel")
 await process_frame
 var player_clock: Label3D=game.get("btw_clock_display")
 var hunters_clock: Label3D=game.get("btw_hunter_clock_display")
 if game.get("studio_camera_shot")!="btw_duel" or player_clock==null or hunters_clock==null:
  _fail("3D BTW question camera or twin clocks missing")
  return
 if not player_clock.text.contains("01:00") or not hunters_clock.text.contains("01:15"):
  _fail("3D BTW player/Hunter clocks do not display independent times")
  return
 game.call("_tick")
 if not player_clock.text.contains("00:59"):
  _fail("3D BTW player's live clock is not ticking")
  return
 game.get("countdown").stop()
 print("GODOT SMOKE TEST PASS: script, broadcast HUD, 3D studio, Hunter entrance, chase table and BTW")
 quit(0)
