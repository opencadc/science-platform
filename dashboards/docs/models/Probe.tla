---- MODULE Probe ----
EXTENDS Naturals
\* One perfpulse session probe (session-launch, or any probe with `session:` set), run
\* after run by its CronJob. `alive` is this run's session; `leftovers` counts sessions that
\* earlier runs failed to delete. `pushed` is what this run wrote to Mimir.
VARIABLES pc, alive, leftovers, completed, outcome, pushed
vars == <<pc, alive, leftovers, completed, outcome, pushed>>

Init == pc = "sweep" /\ alive = FALSE /\ leftovers = 1 /\ completed = FALSE
        /\ outcome = "none" /\ pushed = "none"

Sweep       == pc = "sweep" /\ pc' = "create" /\ leftovers' = 0
               /\ UNCHANGED <<alive, completed, outcome, pushed>>
Created     == pc = "create" /\ pc' = "wait" /\ alive' = TRUE
               /\ UNCHANGED <<leftovers, completed, outcome, pushed>>
Refused     == pc = "create" /\ pc' = "push" /\ outcome' = "failed"
               /\ UNCHANGED <<alive, leftovers, completed, pushed>>
Completes   == pc = "wait" /\ pc' = "read" /\ completed' = TRUE
               /\ UNCHANGED <<alive, leftovers, outcome, pushed>>
SessionFails == pc = "wait" /\ pc' = "delete" /\ outcome' = "failed"
               /\ UNCHANGED <<alive, leftovers, completed, pushed>>
Deadline    == pc \in {"wait", "read"} /\ pc' = "delete" /\ outcome' = "failed"
               /\ UNCHANGED <<alive, leftovers, completed, pushed>>
LogSaysOk   == pc = "read" /\ pc' = "delete" /\ outcome' = "ok"
               /\ UNCHANGED <<alive, leftovers, completed, pushed>>
LogSaysFail == pc = "read" /\ pc' = "delete" /\ outcome' = "failed"
               /\ UNCHANGED <<alive, leftovers, completed, pushed>>
Deleted     == pc = "delete" /\ pc' = "push" /\ alive' = FALSE
               /\ UNCHANGED <<leftovers, completed, outcome, pushed>>
\* The delete call fails, or the child is killed 20 s past the deadline before it deletes.
DeleteMissed == pc = "delete" /\ pc' = "push" /\ alive' = FALSE
               /\ leftovers' = (IF alive THEN leftovers + 1 ELSE leftovers)
               /\ UNCHANGED <<completed, outcome, pushed>>
\* The kernel kills the probe pod (OOM, node loss): nothing runs after this.
PodKilled   == pc \in {"wait", "read", "delete"} /\ pc' = "done" /\ alive' = FALSE
               /\ leftovers' = (IF alive THEN leftovers + 1 ELSE leftovers)
               /\ UNCHANGED <<completed, outcome, pushed>>
PushOk      == pc = "push" /\ pc' = "done" /\ pushed' = outcome
               /\ UNCHANGED <<alive, leftovers, completed, outcome>>
PushRejected == pc = "push" /\ pc' = "done"
               /\ UNCHANGED <<alive, leftovers, completed, outcome, pushed>>
NextRun     == pc = "done" /\ pc' = "sweep" /\ completed' = FALSE /\ outcome' = "none"
               /\ pushed' = "none" /\ UNCHANGED <<alive, leftovers>>

Next == Sweep \/ Created \/ Refused \/ Completes \/ SessionFails \/ Deadline \/ LogSaysOk
        \/ LogSaysFail \/ Deleted \/ DeleteMissed \/ PodKilled \/ PushOk \/ PushRejected \/ NextRun

\* Rules the reader agrees to.
AtMostOneLeftover    == leftovers + (IF alive THEN 1 ELSE 0) <= 1
SuccessMeansCompleted == pushed = "ok" => completed
NoSessionAfterRun    == pc = "done" => ~alive
EveryRunReported     == pc = "done" => pushed # "none"
====
