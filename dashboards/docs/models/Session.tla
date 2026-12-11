---- MODULE Session ----
\* One CANFAR session as the dashboards see it. `stage` is what Kubernetes holds; the r*
\* variables are what the last recording-rule evaluation wrote to Mimir. The ruler
\* evaluates every minute, so between two Evaluate steps the session can move freely.
VARIABLES stage, everPod, seen, rInfo, rQueued, rTerminated, rQueueWait
vars == <<stage, everPod, seen, rInfo, rQueued, rTerminated, rQueueWait>>

Stages == {"queued", "pending", "running", "succeeded", "failed", "gone"}
HasPod == {"pending", "running", "succeeded", "failed"}

Init == /\ stage = "queued" /\ everPod = FALSE /\ seen = FALSE
        /\ rInfo = FALSE /\ rQueued = FALSE /\ rTerminated = "none" /\ rQueueWait = FALSE

Move(to) == stage' = to /\ everPod' = (everPod \/ to \in HasPod)
            /\ UNCHANGED <<seen, rInfo, rQueued, rTerminated, rQueueWait>>

KueueAdmits   == stage = "queued"  /\ Move("pending")
PodStarts     == stage = "pending" /\ Move("running")
ExitsZero     == stage = "running" /\ Move("succeeded")
ExitsNonZero  == stage = "running" /\ Move("failed")
OOMKilled     == stage = "running" /\ Move("failed")
UserDeletes   == stage \in {"queued", "pending", "running"} /\ Move("gone")
TTLDeletes    == stage \in {"succeeded", "failed"} /\ Move("gone")

\* One ruler evaluation: copy what Kubernetes holds now into the recorded series.
Evaluate ==
    /\ seen' = (seen \/ stage \in HasPod)
    /\ rInfo' = (stage = "running")
    /\ rQueued' = (stage = "queued")
    /\ rTerminated' = IF stage \in {"succeeded", "failed"} THEN stage ELSE "none"
    /\ rQueueWait' = (stage = "running")
    /\ UNCHANGED <<stage, everPod>>

Next == KueueAdmits \/ PodStarts \/ ExitsZero \/ ExitsNonZero \/ OOMKilled
        \/ UserDeletes \/ TTLDeletes \/ Evaluate

TypeOK == stage \in Stages
\* Rules the reader agrees to.
InfoNeverQueued       == rInfo => stage # "queued"
QueuedNeverInInfo     == ~(rInfo /\ rQueued)
TerminatedAfterExit   == rTerminated # "none" => stage \in {"succeeded", "failed", "gone"}
QueueWaitOnlyIfStarted == rQueueWait => stage # "queued" /\ stage # "pending"
GoneSessionWasSeen    == (stage = "gone" /\ everPod) => seen
====
