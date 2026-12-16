
;----------CASE 1 DATA-----------------

c1Title     DB 'New Einstein$'
c1Victim    DB 'MR.Parker$'
c1Intro     DB "Detictive Stark arrives at the crime Scene 'The National chemistry research institution'",13,10
            DB "Where MR.Parker's (a 43y, 158cm chem scientist) Body was found$"

;----------SUSPECTS-----------------

c1Susp1Name DB 'MR. Noah$'
c1Susp1Info DB '180 cn 30 y Righthanded Brownhair',13,10
            DB "MR ParKer's private assistant & an intern at the institution$"

c1Susp2Name DB 'MRS. Austen$'
c1Susp2Info DB "175 cm 58 y left handed white hair",13,10
            DB "MR. Parker's direct Boss, The head of the department$"

c1Susp3Name DB 'miss grey$'
c1Susp3Info DB '155 38y Right handed, blonde hair',13,10
            DB 'MR parker lab Partner, they are work besties$'

;----------WEAPONS-----------------

c1Weap1Name DB 'a rare Vase$'
c1Weap1Info DB 'a very expensive gift that could Cause big harm$'

c1Weap2Name DB 'Gas Cylinder$'
c1Weap2Info DB 'a routine lab tool, yet heavy enough to be fatal$'

c1Weap3Name DB 'food$'
c1Weap3Info DB 'where it doesn''t belong , or is it poisend$'

;----------LOCATIONS-----------------

c1Loc1Name  DB 'MR Parker''s office$'
c1Loc1Info  DB 'Very Limited access, He is the only one can let you in ,or also perhaps his assitant$'

c1Loc2Name  DB 'The Lab$'
c1Loc2Info  DB "Strictly off-limits to anyone except the lead scientists. Anyone else inside shouldn't be there$"

c1Loc3Name  DB 'The roof$'
c1Loc3Info  DB 'where everyone enjoys the sun and nice lunches, However, not a very hygienic Place$'

;----------CLUES-----------------

c1Clue1     DB 'Miss grey said that the rare vase belongs to MR Parker office, at least untill yesterday, ',34
            DB 'He told me he got it for a friend',34,' She Says$'

c1Clue2     DB 'The gas cylinder was near Poor MR parker',39,'s injured head ,Coverd in his blood$'

c1Clue3     DB 'MR. Noah mentions',34,' MR parker',39,'s latest work files are missing',34
            DB '  He claims to know nothig about them ',34
            DB 'He worked Solo on this one ',34,' He Said$'

c1Clue4     DB 'MRS Austin Said ',34,'I rarely enter Parker',39,'s office, He perfers working alone and I respect that, It is his assistant who helps him with his work',34,'$'

c1Clue5     DB 'a Set of Shoeprints was found at the lab, obviously belongs to Someone who is TALL$'

c1Clue6     DB 'The roof top table is suspiciously clean, as of Some one had spilled their Coffee Cup and hurriedly wiped it away$'

c1Clue7     DB 'The food was found on MR Parker',39,'s desk, very unusaul Why did he have lunch in his office$'

c1Clue8     DB 'In his pocket, found MR Parker',39,'s Planner, ',34,'Roof top CongratlationLunch',34,', With who??$'

c1Clue9     DB 'a ridiculous amount of light Colored hair was found behind MR Purkers desk All over his chair$'

;----------CONFESSION-----------------

c1Conf1     DB 'That Stupid man she even wouldn',39,'t give me any credit',13,10,13,10
            DB 'a couple days ago he came to me very happy',34,' I have great news',34
            DB,' He Said, He told me about that research of his . it was great, That research would make him',34,' The new Einstein of chemistry',34,',',13,10
            DB 'And that greedy despicable man was Keeping it to him Self ,He had no intention of Sharing!!!!,i knew that right away',13,10,13,10
            DB 'So i made a happy face and invited him for a ',34,'Congratulation Lunch',34,'$'

c1Conf2     DB 'He came with this vase ',34,'that is thank you gift for all your efforts ,after all i wouldn',39,'t be able to do this accomplishment without you',34,13,10
            DB 'oh really, then why wouldn',39,'t he put my name with him !!',13,10,13,10
            DB 'anyways, this kindness was usless now the food was already poisoned , afew minutes in and the poison worked,',13,10
            DB 'He Vomits blood all overy of course he has to make my life misrable even in his death.',13,10,13,10
            DB 'I clean the table, Transfer his body to the lab, too many People pass there everyday it is good to deflect suspicion of me, the gas Cylinder fill on his head$'

c1Conf3     DB 'I didn',39,'t really Care,  it was a blessing in disguise, returned to the roof to collect his office keys from his bag and the food of course',13,10
            DB ', Can',39,'t leave uny evidence behind, the gas cylinder already made me afavor, I won',39,'t lose it',13,10,13,10
            DB 'I sit on his chair looking for the research leaving the food on the desk & i think this explains the hair, I am an old wowan after all, & right when i find the papers',13,10,13,10
            DB 'I hear that the body was found, I didn',39,'t get enough time to dispose of the food$'

;----------CASE 1 RECORD (order must match the F_ offsets in DATA.INC)-----------------

case1Record DW OFFSET c1Title, OFFSET c1Victim, OFFSET c1Intro
            DW OFFSET c1Susp1Name, OFFSET c1Susp2Name, OFFSET c1Susp3Name
            DW OFFSET c1Susp1Info, OFFSET c1Susp2Info, OFFSET c1Susp3Info
            DW OFFSET c1Weap1Name, OFFSET c1Weap2Name, OFFSET c1Weap3Name
            DW OFFSET c1Weap1Info, OFFSET c1Weap2Info, OFFSET c1Weap3Info
            DW OFFSET c1Loc1Name, OFFSET c1Loc2Name, OFFSET c1Loc3Name
            DW OFFSET c1Loc1Info, OFFSET c1Loc2Info, OFFSET c1Loc3Info
            DW OFFSET c1Clue1, OFFSET c1Clue2, OFFSET c1Clue3
            DW OFFSET c1Clue4, OFFSET c1Clue5, OFFSET c1Clue6
            DW OFFSET c1Clue7, OFFSET c1Clue8, OFFSET c1Clue9
            DW OFFSET c1Conf1, OFFSET c1Conf2, OFFSET c1Conf3

;----------CASE 1 SOLUTION-----------------

c1SolSuspect  DB 2
c1SolWeapon   DB 3
c1SolLocation DB 3
c1ClueCount   DB 9
