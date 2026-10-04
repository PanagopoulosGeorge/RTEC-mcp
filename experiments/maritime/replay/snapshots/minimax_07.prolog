% --- withinArea (dependency for gap) ---
initiatedAt(withinArea(Vessel, AreaType)=true, T) :-
    happensAt(entersArea(Vessel, Area), T),
    areaType(Area, AreaType).

terminatedAt(withinArea(Vessel, AreaType)=true, T) :-
    happensAt(leavesArea(Vessel, Area), T),
    areaType(Area, AreaType).

terminatedAt(withinArea(Vessel, _AreaType)=true, T) :-
    happensAt(gap_start(Vessel), T).

% --- gap (multi-valued: nearPorts | farFromPorts) ---
initiatedAt(gap(Vessel)=nearPorts, T) :-
    happensAt(gap_start(Vessel), T),
    holdsAt(withinArea(Vessel, nearPorts)=true, T).

initiatedAt(gap(Vessel)=farFromPorts, T) :-
    happensAt(gap_start(Vessel), T),
    \+ holdsAt(withinArea(Vessel, nearPorts)=true, T).

terminatedAt(gap(Vessel)=_Status, T) :-
    happensAt(gap_end(Vessel), T).

% --- mandatory declarations ---
dynamicDomain(vessel(_Vessel)).

grounding(entersArea(V, Area))            :- vessel(V), areaType(Area).
grounding(leavesArea(V, Area))            :- vessel(V), areaType(Area).
grounding(gap_start(V))                   :- vessel(V).
grounding(gap_end(V))                     :- vessel(V).
grounding(withinArea(Vessel, AreaType)=true) :- vessel(Vessel), areaType(AreaType).
grounding(gap(Vessel)=PortStatus)         :- vessel(Vessel), portStatus(PortStatus).

% ── appended fluent ──
% --- highSpeedNearCoast (Boolean simple fluent) ---
% Initiated: a velocity reading above the coastal speed limit while the vessel is in a coastal area.
initiatedAt(highSpeedNearCoast(Vessel)=true, T) :-
    happensAt(velocity(Vessel, Speed, _COG, _TrueHeading), T),
    thresholds(hcNearCoastMax, Limit),
    Speed > Limit,
    holdsAt(withinArea(Vessel, nearCoast)=true, T).

% Terminated: speed drops to/below the coastal speed limit.
terminatedAt(highSpeedNearCoast(Vessel)=true, T) :-
    happensAt(velocity(Vessel, Speed, _COG, _TrueHeading), T),
    thresholds(hcNearCoastMax, Limit),
    Speed =< Limit.

% Terminated: vessel leaves any nearCoast area.
terminatedAt(highSpeedNearCoast(Vessel)=true, T) :-
    happensAt(leavesArea(Vessel, Area), T),
    areaType(Area, nearCoast).

% Terminated: comms gap starts (no more velocity signals + withinArea ends).
terminatedAt(highSpeedNearCoast(Vessel)=true, T) :-
    happensAt(gap_start(Vessel), T).

% --- declarations ---
grounding(velocity(V, _Speed, _COG, _TrueHeading)) :- vessel(V).
grounding(leavesArea(V, Area))                     :- vessel(V), areaType(Area).
grounding(gap_start(V))                            :- vessel(V).
grounding(highSpeedNearCoast(Vessel)=true)          :- vessel(Vessel).

% ── appended fluent ──
% --- trawlSpeed (Boolean simple fluent) ---
% Initiated: a velocity reading within the trawling-speed bounds while the vessel is in a fishing area.
initiatedAt(trawlSpeed(Vessel)=true, T) :-
    happensAt(velocity(Vessel, Speed, _COG, _TrueHeading), T),
    thresholds(trawlspeedMin, Min),
    thresholds(trawlspeedMax, Max),
    Speed >= Min,
    Speed =< Max,
    holdsAt(withinArea(Vessel, fishing)=true, T).

% Terminated: speed drops below the trawling-speed minimum.
terminatedAt(trawlSpeed(Vessel)=true, T) :-
    happensAt(velocity(Vessel, Speed, _COG, _TrueHeading), T),
    thresholds(trawlspeedMin, Min),
    Speed < Min.

% Terminated: speed rises above the trawling-speed maximum.
terminatedAt(trawlSpeed(Vessel)=true, T) :-
    happensAt(velocity(Vessel, Speed, _COG, _TrueHeading), T),
    thresholds(trawlspeedMax, Max),
    Speed > Max.

% Terminated: comms gap starts — we can no longer assume the speed stays in bounds.
terminatedAt(trawlSpeed(Vessel)=true, T) :-
    happensAt(gap_start(Vessel), T).

% --- declarations ---
grounding(velocity(V, _Speed, _COG, _TrueHeading)) :- vessel(V).
grounding(gap_start(V))                            :- vessel(V).
grounding(trawlSpeed(Vessel)=true)                  :- vessel(Vessel).

% ── appended fluent ──
% --- trawlingMovement (Boolean simple fluent) ---
% Initiated: the vessel changes its heading while sailing inside a fishing area.
initiatedAt(trawlingMovement(Vessel)=true, T) :-
    happensAt(change_in_heading(Vessel), T),
    holdsAt(withinArea(Vessel, fishing)=true, T).

% Terminated: the vessel leaves any fishing area.
terminatedAt(trawlingMovement(Vessel)=true, T) :-
    happensAt(leavesArea(Vessel, Area), T),
    areaType(Area, fishing).

% Terminated: comms gap starts — withinArea ends and we can no longer observe heading changes.
terminatedAt(trawlingMovement(Vessel)=true, T) :-
    happensAt(gap_start(Vessel), T).

% --- declarations ---
grounding(change_in_heading(V))                  :- vessel(V).
grounding(leavesArea(V, Area))                   :- vessel(V), areaType(Area).
grounding(gap_start(V))                          :- vessel(V).
grounding(trawlingMovement(Vessel)=true)          :- vessel(Vessel).

% ── appended fluent ──
% --- lowSpeed (Boolean simple fluent) ---
% Initiated: the vessel starts moving at a low speed.
initiatedAt(lowSpeed(Vessel)=true, T) :-
    happensAt(slow_motion_start(Vessel), T).

% Terminated: the vessel stops moving at a low speed.
terminatedAt(lowSpeed(Vessel)=true, T) :-
    happensAt(slow_motion_end(Vessel), T).

% Terminated: comms gap starts — we can no longer assume the vessel continues at low speed.
terminatedAt(lowSpeed(Vessel)=true, T) :-
    happensAt(gap_start(Vessel), T).

% --- declarations ---
grounding(slow_motion_start(V))            :- vessel(V).
grounding(slow_motion_end(V))              :- vessel(V).
grounding(gap_start(V))                    :- vessel(V).
grounding(lowSpeed(Vessel)=true)           :- vessel(Vessel).

% ── appended fluent ──
% --- tuggingSpeed (Boolean simple fluent) ---
% Initiated: a velocity reading within the tugging-speed bounds.
initiatedAt(tuggingSpeed(Vessel)=true, T) :-
    happensAt(velocity(Vessel, Speed, _COG, _TrueHeading), T),
    thresholds(tuggingMin, Min),
    thresholds(tuggingMax, Max),
    Speed >= Min,
    Speed =< Max.

% Terminated: speed drops below the tugging-speed minimum.
terminatedAt(tuggingSpeed(Vessel)=true, T) :-
    happensAt(velocity(Vessel, Speed, _COG, _TrueHeading), T),
    thresholds(tuggingMin, Min),
    Speed < Min.

% Terminated: speed rises above the tugging-speed maximum.
terminatedAt(tuggingSpeed(Vessel)=true, T) :-
    happensAt(velocity(Vessel, Speed, _COG, _TrueHeading), T),
    thresholds(tuggingMax, Max),
    Speed > Max.

% Terminated: comms gap starts — we can no longer assume the speed stays within bounds.
terminatedAt(tuggingSpeed(Vessel)=true, T) :-
    happensAt(gap_start(Vessel), T).

% --- declarations ---
grounding(velocity(V, _Speed, _COG, _TrueHeading)) :- vessel(V).
grounding(gap_start(V))                            :- vessel(V).
grounding(tuggingSpeed(Vessel)=true)                :- vessel(Vessel).

% ── appended fluent ──
% --- sarSpeed (Boolean simple fluent) ---
% Initiated: a velocity reading strictly above the SAR minimum speed.
initiatedAt(sarSpeed(Vessel)=true, T) :-
    happensAt(velocity(Vessel, Speed, _COG, _TrueHeading), T),
    thresholds(sarMinSpeed, Min),
    Speed > Min.

% Terminated: speed drops to/below the SAR minimum speed.
terminatedAt(sarSpeed(Vessel)=true, T) :-
    happensAt(velocity(Vessel, Speed, _COG, _TrueHeading), T),
    thresholds(sarMinSpeed, Min),
    Speed =< Min.

% Terminated: comms gap starts — we can no longer assume the speed stays above the threshold.
terminatedAt(sarSpeed(Vessel)=true, T) :-
    happensAt(gap_start(Vessel), T).

% --- declarations ---
grounding(velocity(V, _Speed, _COG, _TrueHeading)) :- vessel(V).
grounding(gap_start(V))                            :- vessel(V).
grounding(sarSpeed(Vessel)=true)                   :- vessel(Vessel).

% ── appended fluent ──
% --- changingSpeed (Boolean simple fluent) ---
% Initiated: the vessel starts changing its speed.
initiatedAt(changingSpeed(Vessel)=true, T) :-
    happensAt(change_in_speed_start(Vessel), T).

% Terminated: the vessel stops changing its speed.
terminatedAt(changingSpeed(Vessel)=true, T) :-
    happensAt(change_in_speed_end(Vessel), T).

% Terminated: comms gap starts — we can no longer assume the speed is currently changing.
terminatedAt(changingSpeed(Vessel)=true, T) :-
    happensAt(gap_start(Vessel), T).

% --- declarations ---
grounding(change_in_speed_start(V))       :- vessel(V).
grounding(change_in_speed_end(V))         :- vessel(V).
grounding(gap_start(V))                   :- vessel(V).
grounding(changingSpeed(Vessel)=true)     :- vessel(Vessel).
