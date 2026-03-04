; ---------- Initial Facts ----------
(deffacts monitor
  ; Robots and their current state: idle or moving, with piece info
  ; (<Robot> <id:integer> <target/idle> <<slot_targeted:>> <piece:integer>)
  (Robot 1400 idle 0)
  (Robot 2400 table 1)

  ; Conveyor status: 3 slots, 0 = empty, or numeric part value (slots on conveyor can be modified by simply adding more 0's or numbers)
  ; (<conveyor> <<integer>> )
  (conveyor 1 1 1)

  ; Vision system (camera) sees a scrap part at position 1, type 2 (i'm considering the vision system can tell the robot the coordinates of the pieces)
  ; (<optimaster> <tip:{scrap,good}> <location:integer> <type:integer> )
  (optimaster scrap 1 1)

  ; Machine tool is initialized
  ; (<machine_tool> <state> )
  (machine_tool idle)

  ; Storage S1 contents: (type slot divider)
  ; (<storage> {s1,s2} << <piece:integer> <slot:integer>  <divider> >> )(i use the divider to make the storage size easily changeable
  (storage s1 0 1 divider 0 2 divider 0 3 divider 0 4 divider)

  ; Storage S2 contents
  (storage s2 0 1 divider)
  
  

  ; Goal: we want parts 2 and 3 on the final pallet
  ;( <goal> <<<pieces:integer>>>) 
  (goal 2 3)

  ; Worktable with 4 slots: all initially empty (slots on work table can be modified by simply adding more 0's or numbers)
  ; (<work_table> <<integer>> )
  (work_table 1 1 1 1)

  ;(<scrap_procesing> <type_of_scrap>)
  ;(scrap_procesing ?)
  
  ;sensor signals true/false
  ;(<sensor> <place_of_sensor> <slot> {1,0})

  ;( <errors>  <piece_needed> <counter:integer> <part_not_clamped> <counter:integer> <free_work_table> <counter:integer>)
  ; Error counters: different error types being tracked
  (errors piece_needed 0 part_not_clamped 0 free_work_table 0)
)

; ---------- Initialization Rules ----------
; These convert symbolic parts a–f into numbers 1–6 in storage S1
(defrule initializareA
  (declare (salience 99))
  ?f1 <- (storage ?storage $?a a $?b)
  =>
  (retract ?f1)
  (assert (storage ?storage $?a 1 $?b))
)

(defrule initializareB
  (declare (salience 99))
  ?f1 <- (storage ?storage $?a b $?b)
  =>
  (retract ?f1)
  (assert (storage ?storage $?a 2 $?b))
)

(defrule initializareC
  (declare (salience 99))
  ?f1 <- (storage ?storage $?a c $?b)
  =>
  (retract ?f1)
  (assert (storage ?storage $?a 3 $?b))
)

(defrule initializareD
  (declare (salience 99))
  ?f1 <- (storage ?storage $?a d $?b)
  =>
  (retract ?f1)
  (assert (storage ?storage $?a 4 $?b))
)

(defrule initializareE
  (declare (salience 99))
  ?f1 <- (storage ?storage $?a e $?b)
  =>
  (retract ?f1)
  (assert (storage ?storage $?a 5 $?b))
)

(defrule initializareF
  (declare (salience 99))
  ?f1 <- (storage ?storage $?a f $?b)
  =>
  (retract ?f1)
  (assert (storage ?storage $?a 6 $?b))
)

; ---------- Rule Case 1 ----------
; If a required goal part is not available in storage S1, count an error
(defrule caz_1
  (goal $? ?a $?)
  (not (message part_needed))
  (not (storage s1 $? ?a ? divider $?))
  (storage s1 $? ?b ? divider $?)
  (test (and (numberp ?b) (numberp ?a) (not (< ?b ?a))))
  ?f1 <- (errors $?before piece_needed ?count $?after)
  =>
  (retract ?f1)
  (assert (errors $?before piece_needed (+ ?count 1) $?after))
  (assert (message part_needed)) 
)

; ---------- Rule Case 2: Robot 1400 moves part from S1 to conveyor ----------
(defrule caz_2_1
  (storage s1 $?a uk ?c divider $?)
  (conveyor $? 0 $?)
  ?f3 <- (Robot 1400 idle 0)
  =>
  (retract ?f3)
  (assert (Robot 1400 s1 ?c 0))
)

(defrule caz_2_2
  ?f1 <- (Robot 1400 s1 ?c 0)
  ?f2 <- (sensor s1 ?c 1)
  ?f3 <- (storage s1 $?a ?piece ?c divider $?b)
  =>
  (retract ?f1 ?f2 ?f3)
  (assert (Robot 1400 conveyor ?piece))
  (assert (storage s1 $?a 0 ?c divider $?b))
)

(defrule caz_2_3_place_conveyor
  ?f1 <- (Robot 1400 conveyor ?piece)
  ?f2 <- (conveyor $?a 0 $?b)
  ?f3 <- (sensor conveyor 1 1)
  (test (not (eq ?piece 0)))
  =>
  (retract ?f1 ?f2 ?f3)
  (assert (Robot 1400 idle 0))
  (assert (conveyor $?a ?piece $?b))
)

; ---------- Robot 2400 picks part from conveyor and places on table ----------
(defrule caz_2_3_start_pick_conveyor
  ?f1 <- (Robot 2400 idle 0)
  (conveyor $? uk $?)
  (work_table $? 0 $?)
  =>
  (retract ?f1)
  (assert (Robot 2400 conveyor 0))
)

(defrule caz_2_3_pick_conveyor
  ?f1 <- (Robot 2400 conveyor 0)
  ?f2 <- (conveyor $?a uk $?b)
  ?f3 <- (sensor conveyor 2 1)
  (work_table $? 0 $?)
  =>
  (retract ?f1 ?f2 ?f3)
  (assert (Robot 2400 table uk))
  (assert (conveyor $?a 0 $?b))
)

(defrule caz_2_3_place_table
  ?f1 <- (Robot 2400 table ?piece)
  ?f2 <- (work_table $?a 0 $?b)
  ?f3 <- (sensor table 1 1)
  =>
  (retract ?f1 ?f2 ?f3)
  (assert (Robot 2400 idle 0))
  (assert (work_table $?a ?piece $?b))
)

; ---------- Rule Case 3 ----------
; Retrieve part from S1 or conveyor for pallet if missing from work table
(defrule caz_3_1
  (goal $? ?piece $?)
  (not (work_table $? ?piece $?))
  (storage s1 $? ?piece ?slot divider $?)
  ?f3 <- (Robot 1400 idle 0)
  =>
  (retract ?f3)
  (assert (Robot 1400 s1 ?slot 0))
)

(defrule caz_3_start_pick_conv
  (goal $? ?piece $?)
  (not (work_table $? ?piece $?))
  (conveyor $? ?piece $?)
  ?f3 <- (Robot 2400 idle 0)
  =>
  (retract ?f3)
  (assert (Robot 2400 conveyor 0))
)

(defrule caz_3_pick_conv
  (goal $? ?piece $?)
  (not (work_table $? ?piece $?))
  ?f1 <- (conveyor $?a ?piece $?b)
  ?f3 <- (sensor conveyor 2 1)
  ?f4 <- (Robot 2400 conveyor 0)
  =>
  (retract ?f3 ?f4 ?f1)
  (assert (Robot 2400 table ?piece))
  (assert (conveyor $?a 0 $?b))
)

; ---------- Rule Case 4 ----------
; Handle part not clamped in machine tool
(defrule caz_4
(not(message error_machine_tool))
  (machine_tool error)
  ?f1 <- (errors $?a part_not_clamped ?count $?b)
  =>
  (retract ?f1)
  (assert (errors $?a part_not_clamped (+ ?count 1) $?b))
  (assert (message error_machine_tool))
)

; ---------- Rule Case 5: Conveyor full, return to storage ----------
(defrule caz_5_1
  (not (conveyor $?a 0 $?b))
  ?f1 <- (Robot 1400 conveyor ?piece)
  (storage s1 $? 0 ?slot $?)
  (test (not (eq ?piece 0)))
  =>
  (retract ?f1)
  (assert (Robot 1400 s1 ?slot ?piece))
)

(defrule caz_5_2
  (not (scrap_procesing $?))
  ?f1 <- (Robot 1400 s1 ?slot ?piece)
  ?f2 <- (sensor s1 ?slot 1)
  ?f3 <- (storage s1 $?a 0 ?slot $?b)
  =>
  (retract ?f1 ?f2 ?f3)
  (assert (Robot 1400 idle 0))
  (assert (storage s1 $?a ?piece ?slot divider $?b))
)

; ---------- Rule Case 6: Recycle scrap ----------
(defrule caz_6_1_pick_work
  ?f1 <- (optimaster $?a scrap ?location ?type $?b)
  (not(scrap_procesing ?))
  (goal $? ?piece $?)
  (conveyor $? 0 $?)
  ?f3 <- (Robot 2400 idle 0)
  (test (and (numberp ?type) (numberp ?piece) (> ?piece ?type)))
  =>
  (retract ?f3 ?f1)
  (assert (optimaster $?a $?b))
  (assert (Robot 2400 conveyor scrap))
  (assert (scrap_procesing ?type))
)

(defrule caz_6_2_place_conv
  ?f3 <- (Robot 2400 conveyor scrap)
  ?f1 <- (conveyor $?a 0 $?b)
  ?f2 <- (sensor conveyor 2 1)
  =>
  (retract ?f3 ?f2 ?f1)
  (assert (conveyor $?a scrap $?b))
  (assert (Robot 2400 idle 0))
)

(defrule caz_6_3_start_pick_conv
  (scrap_procesing ?)
  (conveyor $? scrap $?)
  ?f2 <- (Robot 1400 idle 0)
  (storage s1 $? 0 $?)
  =>
  (retract ?f2)
  (assert (Robot 1400 conveyor 0))
)

(defrule caz_6_3_pick_done
  (scrap_procesing ?)
  ?f1 <- (conveyor $?a2 scrap $?b2)
  ?f3 <- (Robot 1400 conveyor 0)
  (storage s1 $?a 0 ?slot divider $?b)
  (sensor conveyor 1 1)
  =>
  (retract ?f3 ?f1)
  (assert (conveyor $?a2 0 $?b2))
  (assert (Robot 1400 s1 ?slot scrap))
)

(defrule caz_6_3_place_done_storage
	  (scrap_procesing ?type)
  ?f3 <- (Robot 1400 s1 ?slot scrap)
  ?f1 <- (storage s1 $?a 0 ?slot divider $?b)
  (sensor s1 ?slot 1)
  =>
  (retract ?f3 ?f1)
  (assert (Robot 1400 idle 0 0))
  (assert (storage s1 $?a ?type ?slot divider $?b))
)

; ---------- Rule Case 7: Work table full ----------
(defrule caz_7
(not (message elibereaza_work_table))
  (Robot 2400 table ?piece)
  ?f1 <- (errors $?a free_work_table ?count $?b)
  (not (work_table $? 0 $?))
  =>
  (retract ?f1)
  (assert (errors $?a free_work_table (+ ?count 1) $?b))
  (assert (message elibereaza_work_table))
)


