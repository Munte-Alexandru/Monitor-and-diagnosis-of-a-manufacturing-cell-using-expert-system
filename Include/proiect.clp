;case 4 cand apare mesajul da mai departe , fara robot
;banda 
;



(deffacts monitorizare
;Robots <catre ce merg/idle> <ce piesa are robotul> daca robotul merge la storagee se indica si locatia in care se merge
(Robot 1400 idle 0 )
(Robot 2400  idle 0)
;(conveyor <numarul de locuri libere sunt notate cu 0 iar cand unul din paleti este ocupat se schimba numarul in valoare piesei> 
(conveyor 0 0 0)
;ce piese vede camera
(optimaster scrap 1 2 )
(machine_tool )
;ce piese sunt in storage
(storage s1  0 1 divider 1 2 divider 0 3 divider 0 4 divider )

(storage s2 0 1 divider)

(goal  2 3)

;ce piese sunt pe masa(poate ca la conveyor pentru numarul de locuri)
(work_table 0 0 0 0 )
;ce piesa este nevoie
;(next_needed_piece  2)
(errors piece_needed 0 part_not_clamped 0 free_work_table 0)


)

(defrule initializareA
(declare (salience 99) )
?f1 <- (storage s1 $?a a $?b) 
=>
(retract ?f1)
(assert (storage s1 $?a 1 $?b ))
)


(defrule initializareB
(declare (salience 99) )
?f1 <- (storage s1 $?a b $?b) 
=>
(retract ?f1)
(assert (storage s1 $?a 2 $?b ))
)

(defrule initializareC
(declare (salience 99) )
?f1 <- (storage s1 $?a c $?b) 
=>
(retract ?f1)
(assert (storage s1 $?a 3 $?b ))
)

(defrule initializareD
(declare (salience 99) )
?f1 <- (storage s1 $?a d $?b) 
=>
(retract ?f1)
(assert (storage s1 $?a 4 $?b ))
)

(defrule initializareE
(declare (salience 99) )
?f1 <- (storage s1 $?a e $?b) 
=>
(retract ?f1)
(assert (storage s1 $?a 5 $?b ))
)

(defrule initializareF
(declare (salience 99) )
?f1 <- (storage s1 $?a f $?b) 
=>
(retract ?f1)
(assert (storage s1 $?a 6 $?b ))
)


;good
(defrule caz_1
(goal $? ?a $? )
(not (storage s1 $? ?a ? divider $?))
(storage s1 $? ?b ? divider $?)
(test 
(and(and (numberp ?b) (numberp ?a))
(not(< ?b ?a))))
?f1<-(errors $?a piece_needed ?count $?b)
=>
(retract ?f1)
(assert (errors $?a piece_needed (+ ?count 1) $?b))
(assert (babuin mere))
)

(defrule caz_2_1
(storage s1 $?a uk ?c divider $?b )
(conveyor $? 0 $?)
?f3<-(Robot 1400 idle 0)
=>
(retract ?f3)
(assert (Robot 1400 s1 ?c 0)) 

)

(defrule caz_2_2
?f1<-(Robot 1400 s1 ?c 0)
?f2<-(senzor s1 ?c 1 ) 
?f3<-(storage s1 $?a ?uk ?c divider $?b )
=>
(retract ?f1)
(retract ?f2)
(retract ?f3)
(assert (Robot 1400 conveyor  ?uk)) 
;(assert (senzor s1  ?c 0 )) 
(assert (storage s1 $?a 0 ?c divider $?b ))

)

(defrule caz_2_3_place_conveyor
?f1<-(Robot 1400 conveyor ?piesa)
?f2<-(conveyor $?a 0 $?b)
?f3<-(senzor conveyor 1 1)
(test (not (eq ?piesa 0)))
=>
(retract ?f1)
(retract ?f2)
(retract ?f3)
(assert (Robot 1400 idle  0)) 
(assert (conveyor $?a ?piesa $?b)) 
)

(defrule caz_2_3_start_pick_conveyor
?f1<-(Robot 2400 idle 0 )
(conveyor $? uk $? )
(work_table $? 0 $? )
=>
(retract ?f1)
(assert (Robot 2400 conveyor 0)) 
 
)

(defrule caz_2_3_pick_conveyor
?f1<-(Robot 2400 conveyor 0)
?f2<-(conveyor $?a uk $?b)
?f3<-(senzor conveyor 2 1)
(work_table $? 0 $?)
=>
(retract ?f1) 
(retract ?f2)
(retract ?f3)
(assert (Robot 2400 table uk)) 
(assert (conveyor $?a 0 $?b)) 
)

(defrule caz_2_3_place_table
?f1<-(Robot 2400 table ?piece)
?f2<-(work_table $?a 0 $?b)
?f3<-(senzor table 2 1)
=>
(retract ?f1) 
(retract ?f2)
(retract ?f3)
(assert (Robot 2400 idle 0)) 
(assert (work_table $?a ?piece $?b)) 
)


(defrule caz_3_1
(goal $? ?piece $?)
(not(work_table $? ?piece $?))
(storage s1 $? ?piece ?slot divider $?)
?f3<-(Robot 1400 idle 0)
=>
(retract ?f3)
(assert (Robot 1400 s1 ?slot 0)) 

)

(defrule caz_3_start_pick_conv
(goal $? ?piece $?)
(not(work_table $? ?piece $?))
(conveyor $? ?piece $?)
?f3<-(Robot 2400 idle 0)
=>
(retract ?f3)
(assert (Robot 2400 conveyor 0)) 

)

(defrule caz_3_pick_conv
(goal $? ?piece $?)
(not(work_table $? ?piece $?))
?f1<-(conveyor $?a ?piece $?b)
?f3<-(senzor conveyor 2 1)
?f4<-(Robot 2400 conveyor 0)
=>
(retract ?f3)
(retract ?f4)
(retract ?f1)
(assert (Robot 2400 table ?piece)) 
(assert (conveyor $?a 0 $?b))
)


(defrule caz_4
(machine_tool error)
?f1<-(errors $?a part_not_clamped ?count $?b)
=>
(retract ?f1)
(assert (errors $?a part_not_clamped (+ ?count 1) $?b))
(assert (babuin error_machine_tool))
)


; (defrule go_idle
; (declare (salience 99))
; ?f1<-(Robot ?Robot ? 0 0)
; =>
; (retract ?f1)
; (assert (Robot ?Robot idle 0))
; )


(defrule caz_5_1
(not(conveyor $?a 0 $?b))
?f1<-(Robot 1400 conveyor ?piesa)
(storage s1 $? 0 ?slot $?)
(test (not (eq ?piesa 0)))
=>
(retract ?f1)
(assert (Robot 1400 s1 ?slot ?piesa))
)



(defrule caz_5_2
(not (scrap_procesing $?))
?f1<-(Robot 1400 s1 ?slot ?piesa)
?f2<-(senzor s1 ?slot 1 ) 
?f3<-(storage s1 $?a 0 ?slot $?b )
=>
(retract ?f1 ?f2 ?f3)
(assert (Robot 1400 idle 0 ))
(assert (storage s1 $?a ?piesa ?slot $?b ))
)


(defrule caz_6_1_pick_work
?f1<-(optimaster $?a scrap ?location ?type $?b )
(goal $? ?piece $?)
(conveyor $? 0 $?)
?f3<-(Robot 2400 idle 0)
(test(and 	(and(numberp ?type)
				(numberp ?piece))
		(> ?piece ?type))
)
=>
(retract ?f3 ?f1)
(assert (optimaster $?a $?b ))
(assert (Robot 2400 conveyor scrap))
(assert (scrap_procesing ?type))

)


(defrule caz_6_2_place_conv
?f3<-(Robot 2400 conveyor scrap)
?f1<-(conveyor $?a 0 $?b)
?f2<-(senzor conveyor 2 1)
=>
(retract ?f3 ?f2 ?f1)
(assert (conveyor $?a scrap $?b))
(assert (Robot 2400 idle 0))
)


(defrule caz_6_3_start_pick_conv
(scrap_procesing ?)
(conveyor $? scrap $?)
?f2<-(Robot 1400 idle 0)
(storage s1 $? 0 $?)
=>
(retract  ?f2)
(assert (Robot 1400 conveyor 0))
)

(defrule caz_6_3_pick_done
(scrap_procesing ?)
?f1<-(conveyor $?a2 scrap $?b2)
?f3<-(Robot 1400 conveyor 0)
(storage s1 $?a 0 ?slot divider $?b)
(senzor conveyor 1 1)
=>
(retract ?f3 ?f1)
(assert (conveyor  $?a2 0 $?b2 ))
(assert (Robot 1400 s1 ?slot scrap))
)

(defrule caz_6_3_place_done_storage
?f2<-(scrap_procesing ?type)
?f3<-(Robot 1400 s1 ?slot scrap)
?f1<-(storage s1 $?a 0 ?slot divider $?b)
(senzor s1 ?slot 1)
=>
(retract ?f3 ?f2 ?f1)
(assert (Robot 1400 idle 0 0))
(assert (storage s1 $?a ?type ?slot divider $?b))
)



(defrule caz_7
(Robot 2400 work_table ?piesa)
?f1<-(errors $?a free_work_table ?count $?b)
(not(work_table $? 0 $?))
=>
(retract ?f1)
(assert (errors $?a free_work_table (+ ?count 1) $?b))
(assert (babuin elibereaza_work_table))
)