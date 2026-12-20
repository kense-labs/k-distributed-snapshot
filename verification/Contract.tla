---- MODULE Contract ----
\* sync: 6944d2d21ba5f4f7c6ea2eb75391bc080cae5c25
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@6944d2d
\* anchor accepted: verification/model.k:5@6944d2d
\* anchor post: verification/model.k:5@6944d2d
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {9,11}
Observed == {9,11}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@6944d2d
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
