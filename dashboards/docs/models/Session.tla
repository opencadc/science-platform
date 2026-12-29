---- MODULE Session ----
VARIABLES stage, everPod, seen, recordedInfo, recordedQueued, recordedTerminated, recordedQueueWait
vars == <<stage, everPod, seen, recordedInfo, recordedQueued, recordedTerminated, recordedQueueWait>>

Stages == {"queued", "pending", "running", "succeeded", "failed", "gone"}
HasPod == {"pending", "running", "succeeded", "failed"}

Init == /\ stage = "queued" /\ everPod = FALSE /\ seen = FALSE
        /\ recordedInfo = FALSE /\ recordedQueued = FALSE /\ recordedTerminated = "none" /\ recordedQueueWait = FALSE

Move(to) == stage' = to /\ everPod' = (everPod \/ to \in HasPod)
            /\ UNCHANGED <<seen, recordedInfo, recordedQueued, recordedTerminated, recordedQueueWait>>

KueueAdmits   == stage = "queued"  /\ Move("pending")
PodStarts     == stage = "pending" /\ Move("running")
ExitsZero     == stage = "running" /\ Move("succeeded")
ExitsNonZero  == stage = "running" /\ Move("failed")
OOMKilled     == stage = "running" /\ Move("failed")
UserDeletes   == stage \in {"queued", "pending", "running"} /\ Move("gone")
TTLDeletes    == stage \in {"succeeded", "failed"} /\ Move("gone")

Evaluate ==
    /\ seen' = (seen \/ stage \in HasPod)
    /\ recordedInfo' = (stage = "running")
    /\ recordedQueued' = (stage = "queued")
    /\ recordedTerminated' = IF stage \in {"succeeded", "failed"} THEN stage ELSE "none"
    /\ recordedQueueWait' = (stage = "running")
    /\ UNCHANGED <<stage, everPod>>

Next == KueueAdmits \/ PodStarts \/ ExitsZero \/ ExitsNonZero \/ OOMKilled
        \/ UserDeletes \/ TTLDeletes \/ Evaluate

TypeOK == stage \in Stages
InfoNeverQueued       == recordedInfo => stage # "queued"
QueuedNeverInInfo     == ~(recordedInfo /\ recordedQueued)
TerminatedAfterExit   == recordedTerminated # "none" => stage \in {"succeeded", "failed", "gone"}
QueueWaitOnlyIfStarted == recordedQueueWait => stage # "queued" /\ stage # "pending"
GoneSessionWasSeen    == (stage = "gone" /\ everPod) => seen
====
