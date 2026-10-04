% --- drifting (Boolean simple fluent) ---
% Initiate: angle difference exceeds the threshold.
initiatedAt(drifting(Vessel)=true, T) :-
    happensAt(velocity(Vessel, _Speed, COG, TrueHeading), T),
    TrueHeading =< 360.0,
    absoluteAngleDiff(COG, TrueHeading, Diff),
    thresholds(adriftAngThr, Threshold),
    Diff > Threshold.

% Terminate: divergence drops to/below the threshold, or heading unavailable.
terminatedAt(drifting(Vessel)=true, T) :-
    happensAt(velocity(Vessel, _Speed, COG, TrueHeading), T),
    TrueHeading =< 360.0,
    absoluteAngleDiff(COG, TrueHeading, Diff),
    thresholds(adriftAngThr, Threshold),
    Diff =< Threshold.

terminatedAt(drifting(Vessel)=true, T) :-
    happensAt(velocity(Vessel, _Speed, _COG, TrueHeading), T),
    TrueHeading > 360.0.

% Terminate: vessel stops moving.
terminatedAt(drifting(Vessel)=true, T) :-
    happensAt(stop_start(Vessel), T).

% Terminate: comms gap starts.
terminatedAt(drifting(Vessel)=true, T) :-
    happensAt(gap_start(Vessel), T).

% --- declarations ---
grounding(velocity(V, _S, _C, _H))   :- vessel(V).
grounding(stop_start(V))              :- vessel(V).
grounding(gap_start(V))               :- vessel(V).
grounding(drifting(Vessel)=true)      :- vessel(Vessel).