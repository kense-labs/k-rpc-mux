---- MODULE Contract ----
\* sync: 47ac81f0685d67857ac1d20540ac8a75af9f1703
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@47ac81f
\* anchor accepted: verification/model.k:5@47ac81f
\* anchor post: verification/model.k:5@47ac81f
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {3,5,15,17,21,23}
Observed == {3,5,15,17,21,23}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@47ac81f
Evaluate == /\ sample = 0
            /\ \E i \in 1..Cases :
                /\ sample' = i
                /\ accepted' = (i \in Observed)
                /\ post' = (i \in PostOK)
\* anchor Done: model-only — terminal observation
Done == /\ sample > 0
        /\ UNCHANGED vars
Next == Evaluate \/ Done
ContractHolds == (sample = 0) \/ ((accepted = (sample \in Expected)) /\ post)
====
