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

% --- highSpeedNearCoast (Boolean simple fluent) ---
initiatedAt(highSpeedNearCoast(Vessel)=true, T) :-
    happensAt(velocity(Vessel, Speed, _COG, _TrueHeading), T),
    thresholds(hcNearCoastMax, Limit),
    Speed > Limit,
    holdsAt(withinArea(Vessel, nearCoast)=true, T).

terminatedAt(highSpeedNearCoast(Vessel)=true, T) :-
    happensAt(velocity(Vessel, Speed, _COG, _TrueHeading), T),
    thresholds(hcNearCoastMax, Limit),
    Speed =< Limit.

terminatedAt(highSpeedNearCoast(Vessel)=true, T) :-
    happensAt(leavesArea(Vessel, Area), T),
    areaType(Area, nearCoast).

terminatedAt(highSpeedNearCoast(Vessel)=true, T) :-
    happensAt(gap_start(Vessel), T).

% --- trawlSpeed (Boolean simple fluent) ---
initiatedAt(trawlSpeed(Vessel)=true, T) :-
    happensAt(velocity(Vessel, Speed, _COG, _TrueHeading), T),
    thresholds(trawlspeedMin, Min),
    thresholds(trawlspeedMax, Max),
    Speed >= Min,
    Speed =< Max,
    holdsAt(withinArea(Vessel, fishing)=true, T).

terminatedAt(trawlSpeed(Vessel)=true, T) :-
    happensAt(velocity(Vessel, Speed, _COG, _TrueHeading), T),
    thresholds(trawlspeedMin, Min),
    Speed < Min.

terminatedAt(trawlSpeed(Vessel)=true, T) :-
    happensAt(velocity(Vessel, Speed, _COG, _TrueHeading), T),
    thresholds(trawlspeedMax, Max),
    Speed > Max.

terminatedAt(trawlSpeed(Vessel)=true, T) :-
    happensAt(gap_start(Vessel), T).

% --- trawlingMovement (Boolean simple fluent) ---
initiatedAt(trawlingMovement(Vessel)=true, T) :-
    happensAt(change_in_heading(Vessel), T),
    holdsAt(withinArea(Vessel, fishing)=true, T).

terminatedAt(trawlingMovement(Vessel)=true, T) :-
    happensAt(leavesArea(Vessel, Area), T),
    areaType(Area, fishing).

terminatedAt(trawlingMovement(Vessel)=true, T) :-
    happensAt(gap_start(Vessel), T).

% --- lowSpeed (Boolean simple fluent) ---
initiatedAt(lowSpeed(Vessel)=true, T) :-
    happensAt(slow_motion_start(Vessel), T).

terminatedAt(lowSpeed(Vessel)=true, T) :-
    happensAt(slow_motion_end(Vessel), T).

terminatedAt(lowSpeed(Vessel)=true, T) :-
    happensAt(gap_start(Vessel), T).

% --- tuggingSpeed (Boolean simple fluent) ---
initiatedAt(tuggingSpeed(Vessel)=true, T) :-
    happensAt(velocity(Vessel, Speed, _COG, _TrueHeading), T),
    thresholds(tuggingMin, Min),
    thresholds(tuggingMax, Max),
    Speed >= Min,
    Speed =< Max.

terminatedAt(tuggingSpeed(Vessel)=true, T) :-
    happensAt(velocity(Vessel, Speed, _COG, _TrueHeading), T),
    thresholds(tuggingMin, Min),
    Speed < Min.

terminatedAt(tuggingSpeed(Vessel)=true, T) :-
    happensAt(velocity(Vessel, Speed, _COG, _TrueHeading), T),
    thresholds(tuggingMax, Max),
    Speed > Max.

terminatedAt(tuggingSpeed(Vessel)=true, T) :-
    happensAt(gap_start(Vessel), T).

% --- sarSpeed (Boolean simple fluent) ---
initiatedAt(sarSpeed(Vessel)=true, T) :-
    happensAt(velocity(Vessel, Speed, _COG, _TrueHeading), T),
    thresholds(sarMinSpeed, Min),
    Speed > Min.

terminatedAt(sarSpeed(Vessel)=true, T) :-
    happensAt(velocity(Vessel, Speed, _COG, _TrueHeading), T),
    thresholds(sarMinSpeed, Min),
    Speed =< Min.

terminatedAt(sarSpeed(Vessel)=true, T) :-
    happensAt(gap_start(Vessel), T).

% --- changingSpeed (Boolean simple fluent) ---
initiatedAt(changingSpeed(Vessel)=true, T) :-
    happensAt(change_in_speed_start(Vessel), T).

terminatedAt(changingSpeed(Vessel)=true, T) :-
    happensAt(change_in_speed_end(Vessel), T).

terminatedAt(changingSpeed(Vessel)=true, T) :-
    happensAt(gap_start(Vessel), T).

% --- sarMovement (Boolean simple fluent) ---
initiatedAt(sarMovement(Vessel)=true, T) :-
    happensAt(change_in_speed_start(Vessel), T).
initiatedAt(sarMovement(Vessel)=true, T) :-
    happensAt(change_in_heading(Vessel), T).
terminatedAt(sarMovement(Vessel)=true, T) :-
    happensAt(gap_start(Vessel), T).

% --- drifting (Boolean simple fluent) ---
initiatedAt(drifting(Vessel)=true, T) :-
    happensAt(velocity(Vessel, _Speed, COG, TrueHeading), T),
    TrueHeading =< 360.0,
    absoluteAngleDiff(COG, TrueHeading, Diff),
    thresholds(adriftAngThr, Threshold),
    Diff > Threshold.

terminatedAt(drifting(Vessel)=true, T) :-
    happensAt(velocity(Vessel, _Speed, COG, TrueHeading), T),
    TrueHeading =< 360.0,
    absoluteAngleDiff(COG, TrueHeading, Diff),
    thresholds(adriftAngThr, Threshold),
    Diff =< Threshold.

terminatedAt(drifting(Vessel)=true, T) :-
    happensAt(velocity(Vessel, _Speed, _COG, TrueHeading), T),
    TrueHeading > 360.0.

terminatedAt(drifting(Vessel)=true, T) :-
    happensAt(stop_start(Vessel), T).

terminatedAt(drifting(Vessel)=true, T) :-
    happensAt(gap_start(Vessel), T).

% --- movingSpeed (multi-valued simple fluent: below | normal | above) ---
initiatedAt(movingSpeed(Vessel)=below, T) :-
    happensAt(velocity(Vessel, Speed, _COG, _TrueHeading), T),
    vesselType(Vessel, Type),
    typeSpeed(Type, TypeMin, _TypeMax, _TypeAvg),
    thresholds(movingMin, MovingMin),
    Speed >= MovingMin,
    Speed < TypeMin.

initiatedAt(movingSpeed(Vessel)=normal, T) :-
    happensAt(velocity(Vessel, Speed, _COG, _TrueHeading), T),
    vesselType(Vessel, Type),
    typeSpeed(Type, TypeMin, TypeMax, _TypeAvg),
    Speed >= TypeMin,
    Speed =< TypeMax.

initiatedAt(movingSpeed(Vessel)=above, T) :-
    happensAt(velocity(Vessel, Speed, _COG, _TrueHeading), T),
    vesselType(Vessel, Type),
    typeSpeed(Type, _TypeMin, TypeMax, _TypeAvg),
    Speed > TypeMax.

terminatedAt(movingSpeed(Vessel)=below, T) :-
    happensAt(velocity(Vessel, Speed, _COG, _TrueHeading), T),
    vesselType(Vessel, Type),
    typeSpeed(Type, TypeMin, _TypeMax, _TypeAvg),
    Speed >= TypeMin.

terminatedAt(movingSpeed(Vessel)=normal, T) :-
    happensAt(velocity(Vessel, Speed, _COG, _TrueHeading), T),
    vesselType(Vessel, Type),
    typeSpeed(Type, TypeMin, _TypeMax, _TypeAvg),
    Speed < TypeMin.

terminatedAt(movingSpeed(Vessel)=normal, T) :-
    happensAt(velocity(Vessel, Speed, _COG, _TrueHeading), T),
    vesselType(Vessel, Type),
    typeSpeed(Type, _TypeMin, TypeMax, _TypeAvg),
    Speed > TypeMax.

terminatedAt(movingSpeed(Vessel)=above, T) :-
    happensAt(velocity(Vessel, Speed, _COG, _TrueHeading), T),
    vesselType(Vessel, Type),
    typeSpeed(Type, _TypeMin, TypeMax, _TypeAvg),
    Speed =< TypeMax.

terminatedAt(movingSpeed(Vessel)=_Status, T) :-
    happensAt(velocity(Vessel, Speed, _COG, _TrueHeading), T),
    thresholds(movingMin, MovingMin),
    Speed < MovingMin.

terminatedAt(movingSpeed(Vessel)=_Status, T) :-
    happensAt(gap_start(Vessel), T).

% --- trawling (Boolean statically-determined fluent) ---
holdsFor(trawling(Vessel)=true, I) :-
    holdsFor(withinArea(Vessel, fishing)=true, I1),
    holdsFor(trawlSpeed(Vessel)=true, I2),
    holdsFor(trawlingMovement(Vessel)=true, I3),
    intersect_all([I1, I2, I3], I0),
    thresholds(trawlingTime, MinDuration),
    intDurGreater(I0, MinDuration, I).

% --- idle (private helper simple fluent for anchoredOrMoored / pilotOps) ---
initiatedAt(idle(Vessel)=true, T) :-
    happensAt(stop_start(Vessel), T).

terminatedAt(idle(Vessel)=true, T) :-
    happensAt(stop_end(Vessel), T).

terminatedAt(idle(Vessel)=true, T) :-
    happensAt(gap_start(Vessel), T).

% --- anchoredOrMoored (Boolean statically-determined fluent) ---
holdsFor(anchoredOrMoored(Vessel)=true, I) :-
    holdsFor(idle(Vessel)=true, I_idle),
    holdsFor(withinArea(Vessel, anchorage)=true, I_anc),
    holdsFor(withinArea(Vessel, nearPorts)=true, I_near),
    relative_complement_all(I_anc, [I_near], I_anc_far),
    union_all([I_anc_far, I_near], I0),
    intersect_all([I_idle, I0], Iraw),
    thresholds(aOrMTime, MinDuration),
    intDurGreater(Iraw, MinDuration, I).

% --- tugging (Boolean statically-determined fluent, vessel-pair) ---
holdsFor(tugging(Vessel1, Vessel2)=true, I) :-
    holdsFor(proximity(Vessel1, Vessel2)=true, Ip),
    \+ oneIsTug(Vessel1, Vessel2),
    holdsFor(tuggingSpeed(Vessel1)=true, It1),
    holdsFor(tuggingSpeed(Vessel2)=true, It2),
    intersect_all([Ip, It1, It2], I0),
    thresholds(tuggingTime, MinDuration),
    intDurGreater(I0, MinDuration, I).

% --- pilotOps (Boolean statically-determined fluent, vessel-pair) ---
holdsFor(pilotOps(Vessel1, Vessel2)=true, I) :-
    holdsFor(proximity(Vessel1, Vessel2)=true, Ip),
    \+ oneIsPilot(Vessel1, Vessel2),
    holdsFor(lowSpeed(Vessel1)=true, I_ls1),
    holdsFor(idle(Vessel1)=true, I_id1),
    holdsFor(lowSpeed(Vessel2)=true, I_ls2),
    holdsFor(idle(Vessel2)=true, I_id2),
    union_all([I_ls1, I_id1], I_motion1),
    union_all([I_ls2, I_id2], I_motion2),
    intersect_all([I_motion1, I_motion2, Ip], If),
    If \= [],
    holdsFor(withinArea(Vessel1, nearPorts)=true, Iw1),
    holdsFor(withinArea(Vessel2, nearPorts)=true, Iw2),
    holdsFor(withinArea(Vessel1, nearCoast)=true, Iw3),
    holdsFor(withinArea(Vessel2, nearCoast)=true, Iw4),
    holdsFor(withinArea(Vessel1, nearCoast5k)=true, Iw5),
    holdsFor(withinArea(Vessel2, nearCoast5k)=true, Iw6),
    relative_complement_all(If, [Iw1, Iw2, Iw3, Iw4, Iw5, Iw6], I).

% --- mandatory declarations ---
dynamicDomain(vessel(_Vessel)).

grounding(entersArea(V, Area))               :- vessel(V), areaType(Area).
grounding(leavesArea(V, Area))               :- vessel(V), areaType(Area).
grounding(gap_start(V))                      :- vessel(V).
grounding(gap_end(V))                        :- vessel(V).
grounding(velocity(V, _S, _C, _H))           :- vessel(V).
grounding(change_in_heading(V))              :- vessel(V).
grounding(change_in_speed_start(V))          :- vessel(V).
grounding(change_in_speed_end(V))            :- vessel(V).
grounding(slow_motion_start(V))              :- vessel(V).
grounding(slow_motion_end(V))                :- vessel(V).
grounding(stop_start(V))                     :- vessel(V).
grounding(stop_end(V))                       :- vessel(V).
grounding(withinArea(Vessel, AreaType)=true) :- vessel(Vessel), areaType(AreaType).
grounding(gap(Vessel)=PortStatus)            :- vessel(Vessel), portStatus(PortStatus).
grounding(highSpeedNearCoast(Vessel)=true)   :- vessel(Vessel).
grounding(trawlSpeed(Vessel)=true)           :- vessel(Vessel).
grounding(trawlingMovement(Vessel)=true)     :- vessel(Vessel).
grounding(lowSpeed(Vessel)=true)             :- vessel(Vessel).
grounding(tuggingSpeed(Vessel)=true)         :- vessel(Vessel).
grounding(sarSpeed(Vessel)=true)             :- vessel(Vessel).
grounding(changingSpeed(Vessel)=true)        :- vessel(Vessel).
grounding(sarMovement(Vessel)=true)          :- vessel(Vessel).
grounding(drifting(Vessel)=true)             :- vessel(Vessel).
grounding(movingSpeed(Vessel)=Status)        :- vessel(Vessel), movingStatus(Status).
grounding(trawling(Vessel)=true)             :- vessel(Vessel).
grounding(idle(Vessel)=true)                 :- vessel(Vessel).
grounding(anchoredOrMoored(Vessel)=true)     :- vessel(Vessel).
grounding(tugging(V1, V2)=true)              :- vessel(V1), vessel(V2), V1 @< V2.
grounding(pilotOps(V1, V2)=true)             :- vessel(V1), vessel(V2), V1 @< V2.

% ── appended fluent ──
% --- inSAR (Boolean statically-determined fluent) ---
% A vessel is performing a SAR operation while sailing at a pilotvessel-typical
% SAR speed (above sarMinSpeed AND within the pilotvessel's normal speed band)
% and while exhibiting SAR-style motion (changing speed or heading).
holdsFor(inSAR(Vessel)=true, I) :-
    holdsFor(sarSpeed(Vessel)=true, I_sar),
    holdsFor(movingSpeed(Vessel)=normal, I_normal),
    holdsFor(sarMovement(Vessel)=true, I_move),
    intersect_all([I_sar, I_normal, I_move], I).

% --- declarations ---
grounding(inSAR(Vessel)=true) :- vessel(Vessel).

% ── appended fluent ──
% --- loitering (Boolean statically-determined fluent) ---
% The vessel is loitering when it has been loafing around (low speed or idle)
% far from all ports, outside coastal areas (nearCoast + nearCoast5k), and is
% not anchored/moored, for longer than loiteringTime (1800 s).
holdsFor(loitering(Vessel)=true, I) :-
    holdsFor(lowSpeed(Vessel)=true, I_ls),
    holdsFor(idle(Vessel)=true, I_idle),
    union_all([I_ls, I_idle], I_motion),
    holdsFor(withinArea(Vessel, nearPorts)=true, Iw1),
    holdsFor(withinArea(Vessel, nearCoast)=true, Iw2),
    holdsFor(withinArea(Vessel, nearCoast5k)=true, Iw3),
    holdsFor(anchoredOrMoored(Vessel)=true, Iam),
    relative_complement_all(I_motion, [Iw1, Iw2, Iw3, Iam], I0),
    I0 \= [],
    thresholds(loiteringTime, MinDuration),
    intDurGreater(I0, MinDuration, I).

% --- declarations ---
grounding(loitering(Vessel)=true) :- vessel(Vessel).
