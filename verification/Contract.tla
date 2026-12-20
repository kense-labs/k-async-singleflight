---- MODULE Contract ----
\* sync: 2b2b8ba735760c38978fdf7b4f83abb40612e69e
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@2b2b8ba
\* anchor accepted: verification/model.k:5@2b2b8ba
\* anchor post: verification/model.k:5@2b2b8ba
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {2,6,7,8}
Observed == {2,6,7,8}
PostOK == {1,2,3,4,5,6,7,8}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@2b2b8ba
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
