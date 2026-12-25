---- MODULE Probe ----
EXTENDS Naturals
VARIABLES pc, ownsSession, leftovers, completed, outcome, pushed
vars == <<pc, ownsSession, leftovers, completed, outcome, pushed>>

Init == pc = "sweep" /\ ownsSession = FALSE /\ leftovers = 1 /\ completed = FALSE
        /\ outcome = "none" /\ pushed = "none"

Sweep       == pc = "sweep" /\ pc' = "create" /\ leftovers' = 0
               /\ UNCHANGED <<ownsSession, completed, outcome, pushed>>
Created     == pc = "create" /\ pc' = "wait" /\ ownsSession' = TRUE
               /\ UNCHANGED <<leftovers, completed, outcome, pushed>>
Refused     == pc = "create" /\ pc' = "push" /\ outcome' = "failed"
               /\ UNCHANGED <<ownsSession, leftovers, completed, pushed>>
Completes   == pc = "wait" /\ pc' = "read" /\ completed' = TRUE
               /\ UNCHANGED <<ownsSession, leftovers, outcome, pushed>>
SessionFails == pc = "wait" /\ pc' = "delete" /\ outcome' = "failed"
               /\ UNCHANGED <<ownsSession, leftovers, completed, pushed>>
Deadline    == pc \in {"wait", "read"} /\ pc' = "delete" /\ outcome' = "failed"
               /\ UNCHANGED <<ownsSession, leftovers, completed, pushed>>
LogSaysOk   == pc = "read" /\ pc' = "delete" /\ outcome' = "ok"
               /\ UNCHANGED <<ownsSession, leftovers, completed, pushed>>
LogSaysFail == pc = "read" /\ pc' = "delete" /\ outcome' = "failed"
               /\ UNCHANGED <<ownsSession, leftovers, completed, pushed>>
Deleted     == pc = "delete" /\ pc' = "push" /\ ownsSession' = FALSE
               /\ UNCHANGED <<leftovers, completed, outcome, pushed>>
DeleteMissed == pc = "delete" /\ pc' = "push" /\ ownsSession' = FALSE
               /\ leftovers' = (IF ownsSession THEN leftovers + 1 ELSE leftovers)
               /\ UNCHANGED <<completed, outcome, pushed>>
PodKilled   == pc \in {"wait", "read", "delete"} /\ pc' = "done" /\ ownsSession' = FALSE
               /\ leftovers' = (IF ownsSession THEN leftovers + 1 ELSE leftovers)
               /\ UNCHANGED <<completed, outcome, pushed>>
PushOk      == pc = "push" /\ pc' = "done" /\ pushed' = outcome
               /\ UNCHANGED <<ownsSession, leftovers, completed, outcome>>
PushRejected == pc = "push" /\ pc' = "done"
               /\ UNCHANGED <<ownsSession, leftovers, completed, outcome, pushed>>
NextRun     == pc = "done" /\ pc' = "sweep" /\ completed' = FALSE /\ outcome' = "none"
               /\ pushed' = "none" /\ UNCHANGED <<ownsSession, leftovers>>

Next == Sweep \/ Created \/ Refused \/ Completes \/ SessionFails \/ Deadline \/ LogSaysOk
        \/ LogSaysFail \/ Deleted \/ DeleteMissed \/ PodKilled \/ PushOk \/ PushRejected \/ NextRun

AtMostOneLeftover    == leftovers + (IF ownsSession THEN 1 ELSE 0) <= 1
SuccessMeansCompleted == pushed = "ok" => completed
NoSessionAfterRun    == pc = "done" => ~ownsSession
EveryRunReported     == pc = "done" => pushed # "none"
====
