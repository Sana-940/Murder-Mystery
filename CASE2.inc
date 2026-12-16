
; ============================================================
; CASE 2 - LONG-TERM PROTECTION
; ============================================================

; ------------------------------------------------------------
; CASE TITLE, VICTIM AND INTRODUCTION
; ------------------------------------------------------------

c2Title DB 'LONG-TERM PROTECTION$'

c2Victim DB 'MR. DAVID WILLIAM$'

c2Intro DB 'Mr. Stark arrives at the Williams family house,'
        DB 13,10
        DB 'where Mr. David William, a 30-year-old and'
        DB 13,10
        DB 'highly successful engineer, was found dead.'
        DB 13,10
        DB 'The discovery came shortly after his wife''s'
        DB 13,10
        DB 'birthday party.$'


; ------------------------------------------------------------
; SUSPECT NAMES
; ------------------------------------------------------------

c2Susp1Name DB 'MRS. ZOE WILLIAM$'
c2Susp2Name DB 'MR. WADE WILLIAM$'
c2Susp3Name DB 'MR. HARRY FISK$'


; ------------------------------------------------------------
; SUSPECT INFORMATION
; ------------------------------------------------------------

c2Susp1Info DB 'Age: 28 | Height: 170 cm'
            DB 13,10
            DB 'Hand: Right-handed'
            DB 13,10
            DB 'Hair: Brunette'
            DB 13,10
            DB 'The victim''s devastated wife.$'

c2Susp2Info DB 'Age: 34 | Height: 185 cm'
            DB 13,10
            DB 'Hand: Left-handed'
            DB 13,10
            DB 'Hair: Brunette'
            DB 13,10
            DB 'A held-together, yet still caring, older brother.$'

c2Susp3Info DB 'Age: 30 | Height: 190 cm'
            DB 13,10
            DB 'Hand: Right-handed'
            DB 13,10
            DB 'Hair: Blonde'
            DB 13,10
            DB 'David''s childhood best friend and life companion.$'


; ------------------------------------------------------------
; WEAPON NAMES
; ------------------------------------------------------------

c2Weap1Name DB 'THE MOROCCAN TAGINE$'
c2Weap2Name DB 'WATER$'
c2Weap3Name DB 'PILLOW$'


; ------------------------------------------------------------
; WEAPON INFORMATION
; ------------------------------------------------------------

c2Weap1Info DB 'A gift from a friend to the birthday girl,'
            DB 13,10
            DB 'symbolizing warmth and hospitality.'
            DB 13,10
            DB 'Yet, it rests cold and heavy on the marble'
            DB 13,10
            DB 'counter.$'

c2Weap2Info DB 'A drop can revive a dying soul,'
            DB 13,10
            DB 'while a depth can silence a living one.$'

c2Weap3Info DB 'You lay your head seeking one night of peace.'
            DB 13,10
            DB 'Did you ever consider it could bring you'
            DB 13,10
            DB 'your final peace?$'


; ------------------------------------------------------------
; LOCATION NAMES
; ------------------------------------------------------------

c2Loc1Name DB 'THE POOL$'
c2Loc2Name DB 'THE BEDROOM$'
c2Loc3Name DB 'THE KITCHEN$'


; ------------------------------------------------------------
; LOCATION INFORMATION
; ------------------------------------------------------------

c2Loc1Info DB 'Where everyone can enjoy a nice swim,'
           DB 13,10
           DB 'OR take their last breath.$'

c2Loc2Info DB 'Where you retreat for a good night''s sleep,'
           DB 13,10
           DB 'but will there be a good morning?$'

c2Loc3Info DB 'It includes ordinary tools crafted for daily'
           DB 13,10
           DB 'use, carrying fatal risks in the wrong hands.$'


; ------------------------------------------------------------
; CLUES
; ------------------------------------------------------------

c2Clue1 DB 'During Zoe''s birthday toast, Harry made an'
        DB 13,10
        DB 'uncomfortable remark about how marriage '
        DB 34,'takes people away',34,'.'
        DB 13,10
        DB 'A bitter reflection of how distant David had'
        DB 13,10
        DB 'grown from his best friend since tying the knot.$'

c2Clue2 DB 'One of the pillows in the master bedroom'
        DB 13,10
        DB 'appeared out of place, bearing a deep,'
        DB 13,10
        DB 'flattened indentation in the center, with a'
        DB 13,10
        DB 'faint damp patch, a tiny speck of blood, and'
        DB 13,10
        DB 'loose feathers poking through its strained'
        DB 13,10
        DB 'seams.$'

c2Clue3 DB 'A suspicious bruise was found on the victim''s'
        DB 13,10
        DB 'face. Its position and shape raised questions'
        DB 13,10
        DB 'about a possible blow delivered by a'
        DB 13,10
        DB 'left-handed person.'
        DB 13,10
        DB 'But the brother explained:'
        DB 13,10
        DB 34,'We were at the kitchen looking for cutlery.'
        DB 13,10
        DB 'He did bump into the cupboard door.',34,'$'

c2Clue4 DB 34,'Right before we went to sleep, David went'
        DB 13,10
        DB 'to get some water. He was so late, so after'
        DB 13,10
        DB 'an hour or so I went looking for him, when'
        DB 13,10
        DB 'I found him, a still body in that pool.',34
        DB 13,10
        DB 'Zoe explained.$'

c2Clue5 DB 'Someone noticed Harry slip out of the living'
        DB 13,10
        DB 'room shortly before the guests dispersed.'
        DB 13,10
        DB 'He claimed he needed fresh air, though having'
        DB 13,10
        DB 'visited David''s house countless times, he knew'
        DB 13,10
        DB 'every room and hallway like his own.$'

c2Clue6 DB 'David''s recent career success had shifted'
        DB 13,10
        DB 'the balance between the brothers.'
        DB 13,10
        DB 'Wade had grown somewhat reliant on his late'
        DB 13,10
        DB 'brother''s support.$'

c2Clue7 DB 34,'When I passed by the master bedroom, one'
        DB 13,10
        DB 'side of the bed looked untouched, while the'
        DB 13,10
        DB 'other was heavily creased. I assumed David'
        DB 13,10
        DB 'had already gone to sleep.',34
        DB 13,10
        DB 'Wade mentioned.$'

c2Clue8 DB 'David was found submerged in the pool.'
        DB 13,10
        DB 'Despite that, his body was completely relaxed,'
        DB 13,10
        DB 'with no foam around his mouth.'
        DB 13,10
        DB 'Only tiny bruises on his inner lip and a pale'
        DB 13,10
        DB 'ring around his nose and mouth were observed.$'

c2Clue9 DB 'An unread email sat in David''s inbox from a'
        DB 13,10
        DB 'financial firm, confirming a recent update to'
        DB 13,10
        DB 'his ',34,'family protection policy',34
        DB 13,10
        DB 'and naming a new sole beneficiary.$'


; ------------------------------------------------------------
; CONFESSION - PAGE 1
; ------------------------------------------------------------

c2Conf1 DB 34,'I''m so, so sorry. I didn''t want to do it,'
        DB 13,10
        DB 'I had to.'
        DB 13,10
        DB 'He was the sweetest, most loving husband ever,'
        DB 13,10
        DB 'but I''m drowning in this huge debt with the'
        DB 13,10
        DB 'wrong people, those loan sharks.'
        DB 13,10
        DB 'They will kill me if I don''t pay them back.'
        DB 13,10
        DB 'I couldn''t ask anyone for that kind of money.'
        DB 13,10
        DB 'God, I couldn''t even admit it.'
        DB 13,10
        DB 'When David told me about that life insurance'
        DB 13,10
        DB 'and that I was the only beneficiary,'
        DB 13,10
        DB 'I saw hope, one last solution.$'


; ------------------------------------------------------------
; CONFESSION - PAGE 2
; ------------------------------------------------------------

c2Conf2 DB 'So, after the party, when we all went up to'
        DB 13,10
        DB 'sleep, I decided it was the right time.'
        DB 13,10
        DB 'When I was sure that he was already asleep,'
        DB 13,10
        DB 'I smothered him with that pillow.'
        DB 13,10
        DB 'I gave him a peaceful death.'
        DB 13,10
        DB 'After I made sure he wasn''t breathing anymore,'
        DB 13,10
        DB 'I dragged him downstairs and toward the pool.'
        DB 13,10
        DB 'I was supposed to have more time.'
        DB 13,10
        DB 'We were supposed to find him in the morning,'
        DB 13,10
        DB 'when it was too late to figure anything out.$'


; ------------------------------------------------------------
; CONFESSION - PAGE 3
; ------------------------------------------------------------

c2Conf3 DB 'But then, when I was on my way up, I heard'
        DB 13,10
        DB 'that Harry had woken up.'
        DB 13,10
        DB 'He hates me and would have figured it all out'
        DB 13,10
        DB 'right away.'
        DB 13,10
        DB 'So I rushed back down to pretend that I had'
        DB 13,10
        DB 'just found David in the pool, hoping that it'
        DB 13,10
        DB 'would be ruled an accident or even pinned on'
        DB 13,10
        DB 'someone else,',34
        DB 13,10
        DB 'lamented the convicted killer.$'


; ------------------------------------------------------------
; CASE 2 RECORD
; FIELD ORDER MUST MATCH DATA2.INC
; ------------------------------------------------------------

case2Record DW OFFSET c2Title
            DW OFFSET c2Victim
            DW OFFSET c2Intro

            DW OFFSET c2Susp1Name
            DW OFFSET c2Susp2Name
            DW OFFSET c2Susp3Name

            DW OFFSET c2Susp1Info
            DW OFFSET c2Susp2Info
            DW OFFSET c2Susp3Info

            DW OFFSET c2Weap1Name
            DW OFFSET c2Weap2Name
            DW OFFSET c2Weap3Name

            DW OFFSET c2Weap1Info
            DW OFFSET c2Weap2Info
            DW OFFSET c2Weap3Info

            DW OFFSET c2Loc1Name
            DW OFFSET c2Loc2Name
            DW OFFSET c2Loc3Name

            DW OFFSET c2Loc1Info
            DW OFFSET c2Loc2Info
            DW OFFSET c2Loc3Info

            DW OFFSET c2Clue1
            DW OFFSET c2Clue2
            DW OFFSET c2Clue3
            DW OFFSET c2Clue4
            DW OFFSET c2Clue5
            DW OFFSET c2Clue6
            DW OFFSET c2Clue7
            DW OFFSET c2Clue8
            DW OFFSET c2Clue9

            DW OFFSET c2Conf1
            DW OFFSET c2Conf2
            DW OFFSET c2Conf3
