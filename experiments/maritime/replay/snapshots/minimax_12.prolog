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

% ── appended fluent ──
% --- movingSpeed (multi-valued simple fluent: below | normal | above) ---
% Per-type expected-speed bands come from typeSpeed(Type, Min, Max, Avg).
% An additional global movingMin = 0.5 floor disambiguates "stopped" vs "moving".
% When comms are lost (gap_start), no value holds; a fresh velocity event re-classifies.

% --- initiation ---

% below the type's expected band, but at least movingMin
initiatedAt(movingSpeed(Vessel)=below, T) :-
    happensAt(velocity(Vessel, Speed, _COG, _TrueHeading), T),
    vesselType(Vessel, Type),
    typeSpeed(Type, TypeMin, _TypeMax, _TypeAvg),
    thresholds(movingMin, MovingMin),
    Speed >= MovingMin,
    Speed < TypeMin.

% within the type's expected band
initiatedAt(movingSpeed(Vessel)=normal, T) :-
    happensAt(velocity(Vessel, Speed, _COG, _TrueHeading), T),
    vesselType(Vessel, Type),
    typeSpeed(Type, TypeMin, TypeMax, _TypeAvg),
    Speed >= TypeMin,
    Speed =< TypeMax.

% above the type's expected band
initiatedAt(movingSpeed(Vessel)=above, T) :-
    happensAt(velocity(Vessel, Speed, _COG, _TrueHeading), T),
    vesselType(Vessel, Type),
    typeSpeed(Type, _TypeMin, TypeMax, _TypeAvg),
    Speed > TypeMax.

% --- termination ---

% below -> ends when a new velocity reaches or exceeds the per-type minimum
terminatedAt(movingSpeed(Vessel)=below, T) :-
    happensAt(velocity(Vessel, Speed, _COG, _TrueHeading), T),
    vesselType(Vessel, Type),
    typeSpeed(Type, TypeMin, _TypeMax, _TypeAvg),
    Speed >= TypeMin.

% normal -> ends when speed drops below the per-type minimum
terminatedAt(movingSpeed(Vessel)=normal, T) :-
    happensAt(velocity(Vessel, Speed, _COG, _TrueHeading), T),
    vesselType(Vessel, Type),
    typeSpeed(Type, TypeMin, _TypeMax, _TypeAvg),
    Speed < TypeMin.

% normal -> ends when speed exceeds the per-type maximum
terminatedAt(movingSpeed(Vessel)=normal, T) :-
    happensAt(velocity(Vessel, Speed, _COG, _TrueHeading), T),
    vesselType(Vessel, Type),
    typeSpeed(Type, _TypeMin, TypeMax, _TypeAvg),
    Speed > TypeMax.

% above -> ends when a new velocity drops to or below the per-type maximum
terminatedAt(movingSpeed(Vessel)=above, T) :-
    happensAt(velocity(Vessel, Speed, _COG, _TrueHeading), T),
    vesselType(Vessel, Type),
    typeSpeed(Type, _TypeMin, TypeMax, _TypeAvg),
    Speed =< TypeMax.

% All values end when the vessel is no longer "moving" (speed below movingMin).
terminatedAt(movingSpeed(Vessel)=_Status, T) :-
    happensAt(velocity(Vessel, Speed, _COG, _TrueHeading), T),
    thresholds(movingMin, MovingMin),
    Speed < MovingMin.

% All values end when a comms gap starts.
terminatedAt(movingSpeed(Vessel)=_Status, T) :-
    happensAt(gap_start(Vessel), T).

% --- declarations ---
grounding(velocity(V, _Speed, _COG, _TrueHeading)) :- vessel(V).
grounding(gap_start(V))                            :- vessel(V).
grounding(movingSpeed(Vessel)=Status)              :- vessel(Vessel), movingStatus(Status).

% ── appended fluent ──
% --- trawling (Boolean statically-determined fluent) ---
% Trawling holds while the vessel is simultaneously inside a fishing area, moving
% at a trawling speed, and exhibiting trawling-style heading changes.
% Trawling activities cannot be arbitrarily brief — they must exceed trawlingTime.
holdsFor(trawling(Vessel)=true, I) :-
    holdsFor(withinArea(Vessel, fishing)=true, I1),
    holdsFor(trawlSpeed(Vessel)=true, I2),
    holdsFor(trawlingMovement(Vessel)=true, I3),
    intersect_all([I1, I2, I3], I0),
    thresholds(trawlingTime, MinDuration),
    intDurGreater(I0, MinDuration, I).

% --- declarations ---
grounding(trawling(Vessel)=true) :- vessel(Vessel).

% ── appended fluent ──
% --- idle (private helper simple fluent for anchoredOrMoored) ---
% Initiated: the vessel stops moving (becomes idle).
initiatedAt(idle(Vessel)=true, T) :-
    happensAt(stop_start(Vessel), T).

% Terminated: the vessel starts moving again.
terminatedAt(idle(Vessel)=true, T) :-
    happensAt(stop_end(Vessel), T).

% Terminated: comms gap starts — we can no longer assume the vessel is still idle.
terminatedAt(idle(Vessel)=true, T) :-
    happensAt(gap_start(Vessel), T).

% --- anchoredOrMoored (Boolean statically-determined fluent) ---
% The vessel is anchored or moored when it has been idle
%   (i)  in an anchorage area, while far from all ports,  OR
%   (ii) near some port,
% and the idle period lasts at least aOrMTime time-points.

holdsFor(anchoredOrMoored(Vessel)=true, I) :-
    holdsFor(idle(Vessel)=true, I_idle),
    holdsFor(withinArea(Vessel, anchorage)=true, I_anc),
    holdsFor(withinArea(Vessel, nearPorts)=true, I_near),
    % branch (i): anchorage AND NOT near-ports
    relative_complement_all(I_anc, [I_near], I_anc_far),
    % union (i) and (ii)
    union_all([I_anc_far, I_near], I0),
    intersect_all([I_idle, I0], Iraw),
    % minimum-duration filter
    thresholds(aOrMTime, MinDuration),
    intDurGreater(Iraw, MinDuration, I).

% --- declarations ---
grounding(stop_start(V))               :- vessel(V).
grounding(stop_end(V))                 :- vessel(V).
grounding(gap_start(V))                :- vessel(V).
grounding(idle(Vessel)=true)           :- vessel(Vessel).
grounding(anchoredOrMoored(Vessel)=true) :- vessel(Vessel).

% ── appended fluent ──
% --- tugging (Boolean statically-determined fluent) ---
% Tugging: one of the two vessels is a tug, the two are sailing close together,
% and both are sailing at a tugging speed. Activities shorter than tuggingTime
% are discarded.
holdsFor(tugging(Vessel1, Vessel2)=true, I) :-
    holdsFor(proximity(Vessel1, Vessel2)=true, Ip),
    \+ oneIsTug(Vessel1, Vessel2),
    holdsFor(tuggingSpeed(Vessel1)=true, It1),
    holdsFor(tuggingSpeed(Vessel2)=true, It2),
    intersect_all([Ip, It1, It2], I0),
    thresholds(tuggingTime, MinDuration),
    intDurGreater(I0, MinDuration, I).

% --- declarations ---
grounding(tugging(Vessel1, Vessel2)=true) :- vpair(Vessel1, Vessel2).

% ── appended fluent ──
% --- tugging (Boolean statically-determined fluent) ---
% Tugging: one of the two vessels is a tug, the two are sailing close together,
% and both are sailing at a tugging speed. Activities shorter than tuggingTime
% are discarded.
holdsFor(tugging(Vessel1, Vessel2)=true, I) :-
    holdsFor(proximity(Vessel1, Vessel2)=true, Ip),
    \+ oneIsTug(Vessel1, Vessel2),
    holdsFor(tuggingSpeed(Vessel1)=true, It1),
    holdsFor(tuggingSpeed(Vessel2)=true, It2),
    intersect_all([Ip, It1, It2], I0),
    thresholds(tuggingTime, MinDuration),
    intDurGreater(I0, MinDuration, I).

% --- declarations ---
% Derive pair-groundings from the proximity input fluent (no need for an
% upfront vessel-pair enumeration).
grounding(proximity(V1, V2))            :- vessel(V1), vessel(V2), V1 @< V2.
grounding(tugging(Vessel1, Vessel2)=true) :- vessel(Vessel1), vessel(Vessel2), Vessel1 @< Vessel2.
