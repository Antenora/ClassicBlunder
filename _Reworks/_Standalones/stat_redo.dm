mob/var/stat_redoing = FALSE

mob/proc/stat_redo()
	stat_redoing = TRUE
	GameUIStatRedo()

mob/proc/stat_retwo()
	stat_redoing = TRUE
	GameUIStatRedo()
	src.passive_handler = null

mob/Admin3/verb/Assign_Stat_Redo()
	var/mob/m = PromptArg(usr, args, 1, "Assign Stat Redo", "players")
	if(isnull(m)) return
	if(!m) return
	if(!src.Alert("Are you sure you want to assign a stat redo?")) return
	m << "You've been assigned a stat redo!"
	usr << "You've assigned [m] a stat redo!"
	m.stat_redo()