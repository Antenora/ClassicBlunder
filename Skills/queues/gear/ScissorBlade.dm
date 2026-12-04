obj/Skills/Queue/Sen_I_Soshitsu
	ActiveMessage="cuts forth with their scissor blade, nicking the edge of their opponent's clothes and weapon to pull them apart!"
	DamageMult = 19.25
	AccuracyMult = 5
	WeaponBreaker = 5
	KBMult=0.00001
	PushOutIcon='SparkleRed.dmi'
	Cooldown=38
	EnergyCost=8
	Instinct = 1
	NeedsSword=1
	Use(mob/user, noGCD = FALSE)
		if(user.Saga == "Kamui" && user.SagaLevel < 2)
			user << "You don't know how to use this aspect of your scissor blade yet!"
			return 0
		return ..()
	verb/Sen_I_Soshitsu()
		set name="Sen-I-Soshitsu"
		set category="Skills"
		if(usr.Saga == "Kamui" && usr.SagaLevel < 2)
			usr << "You don't know how to use this aspect of your scissor blade yet!"
			return
		usr.SetQueue(src)