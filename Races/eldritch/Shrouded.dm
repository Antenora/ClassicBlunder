/mob/proc/selectShroudedStyle()
    var/list/ShroudedRaces=list("Nevermind", "Saiyan", "Human", "Beastkin", "Namekian");
    var/choice = Ask(src, "Every Shrouded Eldritch has a race that they were before they were cast through the Sea of Darkness. What was your vessel's origin?", "Shrouded Style", null, "pick", ShroudedRaces, 0);
    if(choice=="Nevermind") return;
    src << "You remember your Origin that has been Shrouded: That of a <b>[choice]</b>...";
    switch(choice)
        if("Beastkin")
            EnhancedSmell=1;
            EnhancedHearing=1;
            src << "Your senses sharpen!"
        if("Saiyan")
            passive_handler.Set("ZenkaiPower", 0.5);
            src << "Your power rises in response to stress!"
        if("Human")
            RPPMult=1.35;
            src << "You're better at learning!"
        if("Namekian")
            var/obj/Skills/Buffs/SlotlessBuffs/Regeneration/r = findOrAddSkill(/obj/Skills/Buffs/SlotlessBuffs/Regeneration)
            r.HealthHeal *= 2;
            src << "Your regeneration is stronger!"
    setShroudedOrigin(choice);

/mob/proc/setShroudedOrigin(race)
    var/SecretInformation/EldritchShrouded/es = GetShroudedDatum()
    if(es) es.ShroudedOrigin = race;

/mob/proc/GetShroudedDatum()
    if(!hasSecret("Eldritch (Shrouded)")) return 0;
    return secretDatum;

/mob/proc/setShroudedStyle()//ShroudedPassives are used in the AddStyleBuff and SubStyleBuff procs
    var/SecretInformation/EldritchShrouded/es = GetShroudedDatum()
    if(es)
        if(!es.ShroudedOrigin) selectShroudedStyle();
        es.ShroudedPassives = list();
        if(es.currentTier >= 1)
            switch(es.ShroudedOrigin)
                if("Beastkin")
                    es.ShroudedPassives["Fury"]=1;
                    es.ShroudedPassives["Momentum"]=1;
                if("Human")
                    es.ShroudedPassives["Tenacity"]=1;
                    es.ShroudedPassives["Shonen"]=1;
                    es.ShroudedPassives["ShonenPower"]=0.5;
                    es.ShroudedPassives["Persistence"]=1;
                if("Namekian")
                    es.ShroudedPassives["TechniqueMastery"]=1;
                    es.ShroudedPassives["Pursuer"]=1;
        if(es.currentTier >= 2)
            if(!es.ShroudedSubtype)
                switch(es.ShroudedOrigin)
                    if("Beastkin")
                        es.ShroudedSubtype = Ask(src, "You've awakened to a deeper understanding of your Origin. But what Origin was it?", "Origin Enhancement", null, "pick", list("Feathers", "Heart", "Predator"), 0)
                    if("Human")
                        es.ShroudedSubtype = Ask(src, "You've awakened to a deeper understanding of your Origin. But what Origin was it?", "Origin Enhancement", null, "pick", list("Heroism", "Resourceful", "Dogged"), 0)
                        switch(es.ShroudedSubtype)
                            if("Resourceful")
                                AngerMax -= 0.25;
                                Intelligence *= 1.5;
                                EconomyMult *= 1.5;
                            if("Dogged")
                                AngerMax += 0.5;
                    if("Saiyan")
                        es.ShroudedSubtype = Ask(src, "You've awakened to a deeper understanding of your Origin. But what Origin was it?", "Origin Enhancement", null, "pick", list("Honor", "Zeal", "Pride"), 0)
                    if("Namekian")
                        es.ShroudedSubtype = Ask(src, "You've awakened to a deeper understanding of your Origin. But what Origin was it?", "Origin Enhancement", null, "pick", list("Warrior", "Dragon", "Demon"), 0)
            switch(es.ShroudedSubtype)
                if("Feathers")
                    es.ShroudedPassives["CriticalDamage"] = 0.15;
                    es.ShroudedPassives["CriticalBlock"] = 0.15;
                if("Heart")
                    es.ShroudedPassives["Harden"] = 2;
                    es.ShroudedPassives["Adrenaline"] = 1;
                if("Predator")
                    es.ShroudedPassives["CheapShot"] = 1;
                    es.ShroudedPassives["FavoredPrey"] = "Mortal";
                if("Heroism")
                    es.ShroudedPassives["ShonenPower"] = 0.5;
                    es.ShroudedPassives["Persistence"] = 3;
                if("Resourceful")
                    es.ShroudedPassives["Godspeed"] = 4;
                if("Dogged")
                    es.ShroudedPassives["Motivation"] = 0.25;
                if("Honor")
                    es.ShroudedPassives["Juggernaut"] = 2;
                if("Zeal")
                    es.ShroudedPassives["ZenkaiPower"] = 0.5;
                if("Pride")
                    es.ShroudedPassives["CalmAnger"] = 1;
                if("Warrior")
                    es.ShroudedPassives["TechniqueMastery"] = 2;
                    es.ShroudedPassives["Tenacity"] = 2;
                if("Dragon")
                    es.ShroudedPassives["QuickCast"] = 2;
                if("Demon")
                    es.ShroudedPassives["Juggernaut"] = 1;
                    es.ShroudedPassives["LifeGeneration"] = 0.5;
        if(es.currentTier >= 5)
            if(!es.ShroudedMastery)
                if(es.ShroudedOrigin=="Beastkin") es.ShroudedMastery = "Rifts"
                if(es.ShroudedOrigin=="Human") es.ShroudedMastery = "Duplicity"
                if(es.ShroudedOrigin=="Saiyan") es.ShroudedMastery = "Despair"
                if(es.ShroudedOrigin=="Namekian") es.ShroudedMastery = "Eternity"
                src << "After being coated in the ichor of the Sea of Darkness, you are the master of <b>[es.ShroudedMastery]</b>."
            src << "You exhibit perfect mastery over your Shrouded Origin!"
            switch(es.ShroudedMastery)
                if("Rifts")
                    es.ShroudedPassives["SoulSteal"] = 0.05;
                    es.ShroudedPassives["AttackSpeed"] = 2;
                if("Duplicity")
                    es.ShroudedPassives["ShonenPower"] = 0.5;
                    es.ShroudedPassives["Conductor"] = 20;
                    es.ShroudedPassives["UnderDog"] = 2;
                    es.ShroudedPassives["Tenacity"] = 2;
                if("Despair")
                    es.ShroudedPassives["Flicker"] = 2;
                if("Eternity")
                    es.ShroudedPassives["Pursuer"] = 3;

/mob/var
    TetherPacted=0;
    TetherPactOwner;
    list/TetherPacts=list();

/mob/proc/getShadowEyeTargets()//if they're within view x asc, you can see them
    var/list/who = list();
    var/shadowRange = (50 * secretDatum.currentTier);
    for(var/mob/Players/M in view(shadowRange, src))
        who |= M;
    for(var/mob/W in who)
        if(W.AdminInviso) who.Remove(W)
        if(W.invisibility) who.Remove(W)
    return who;
/mob/proc/getAdvancedShadowEyeTargets()//if they're on the z plane, you can see them
    var/list/who = list()
    if(!passive_handler.Get("AdminVision")) passive_handler.Increase("AdminVision", 1);
    for(var/mob/Players/m in players)
        if(m.z == src.z) who |= m;
    return who;

/proc/GetTetherCost()
    return (glob.progress.EconomyMana*5);
/proc/GetTetherWarpCost()
    return (glob.progress.EconomyMana);

/mob/proc/canOfferTether(obj/Skills/Utility/u)
    if(u.Using)
        src << "Tether is already in use."
        return 0;
    if(!hasSecret("Eldritch (Shrouded)"))
        src << "Only Shrouded Eldritch can use Tether. (Reflected have their own Pacts!)"
        return 0;
    var/Cost = GetTetherCost()//more expensive for the Shrouded to Pact
    if(GetMineral() < Cost)
        src << "You don't have enough mana bits to offer a Tether Pact. (It needs [Commas(Cost)])"
        return 0;
    var/list/choices = list();
    for(var/mob/Players/p in view(3, src))
        if(p == src) continue;
        if(p.TetherPacted) continue;
        choices.Add(p);
    if(!choices.len)
        src << "There's nobody nearby to offer a Tether Pact to!"
        return 0;
    if(TetherPacts.len >= secretDatum.currentTier)
        src << "You can only have [secretDatum.currentTier] Tethers at once!"
        return 0;
    return choices;
    
/mob/proc/canTetherWarp(obj/Skills/Utility/u)
    if(u.Using)
        src << "It's too soon to use Tether Warp again!"
        return 0;
    if(KO)
        src << "You're knocked out. Too late to warp out."
        return 0;
    var/Cost = GetTetherWarpCost();
    if(GetMineral() < Cost)//always costs mana bits for Shrouded to warp
        src << "You don't have enough mana bits to warp (You need [Commas(Cost)])"
        return 0;
    var/list/tetherOptions = findTetherPacts();
    if(!tetherOptions)
        src << "None of your Tether Pacts are awake!"
        return 0;
    return tetherOptions;

/mob/proc/findTetherPacts()
    var/list/l = list();
    for(var/mob/Players/p in players)
        if(p.TetherPactOwner == key)
            l.Add(p);
    if(l.len > 0) return l;
    return 0;
        
obj/Skills/Utility
    Tether
        Cooldown=30;
        desc="Offer a pact to another character to allow you to teleport to them... always."
        verb/Tether_Pact()
            set category="Utility"
            set hidden = 1
            var/list/PactOptions = usr.canOfferTether(src);//will be 0 if it is invalid; will return a list otherwise
            if(!PactOptions) return;
            Using=1;
            PactOptions.Add("Cancel")
            var/mob/Players/Choice=Ask(usr, "Who do you wish to offer a Tethering Pact to?", "Offer Tether Pact", null, "pick", PactOptions, 0);
            if(Choice=="Cancel")
                Using=0
                return
            if(!Choice || !Choice.client)
                Using=0;
                return;
            var/TargetConfirm=Ask(Choice, "[usr] is offering you a Tethering Pact, wherein they will always be able to be by your side... Do you accept?", "Eldritch Pact", null, "confirm", null, 1, "Accept", "Refuse")
            if(!usr || !usr.client)
                Using=0;
                return;
            if(TargetConfirm=="Refuse")
                usr << "[Choice] has refused your pact."
                src.Using=0
                return
            OMsg(usr, "<font color='red'><b>[usr]'s Shroud</b> reaches out towards <b>[Choice]</b>...</font color>")
            usr.TakeMineral(GetTetherCost());
            Choice.TetherPacted=1
            Choice.TetherPactOwner=usr.key
            usr.TetherPacts.Add(Choice.key)
            OMsg(usr, "<font color='red'>...and the weight of the Shroud falls upon both equally. <b>The Tether Pact is successful.</b></font color>");
            Using=0;

        verb/Tether_Warp()
            set category="Utility"
            set hidden = 1
            var/list/WarpOptions = usr.canTetherWarp(src);
            if(!WarpOptions) return;
            Using=1;
            WarpOptions.Add("Cancel");
            var/mob/choice = Ask(usr, "Who do you want to Warp to?", "Tether Warp", null, "pick", WarpOptions, 0);
            if(choice=="Cancel")
                Using=0;
                return;
            OMsg(usr, "<font color='purple'><b>[usr]'s Shroud</b> reaches out towards a soul who bears the same weight...</font color>");
            usr.TakeMineral(GetTetherWarpCost());
            sleep(20)
            //aesthetics
            usr.loc = choice.loc;
            OMsg(usr, "<font color='purple'>...<b>[usr]'s Shroud</b> drags their body through space to a fellow Tether!!</font color>");
            Using=0;