:-['../resources/auxiliary/vesselInformation/vesselPairs.prolog'].

% --- declarations (must appear before rules that depend on them) ---

:- discontiguous dynamicDomain/1.

dynamicDomain(vessel(_Vessel)).
dynamicDomain(vpair(_Vessel1, _Vessel2)).

collectIntervals(proximity(_,_)=true).

grounding(gap_start(Vessel))                :- vessel(Vessel).
grounding(gap_end(Vessel))                  :- vessel(Vessel).
grounding(entersArea(Vessel, Area))         :- vessel(Vessel), bigAreaType(Area, _).
grounding(leavesArea(Vessel, Area))         :- vessel(Vessel), bigAreaType(Area, _).
grounding(velocity(Vessel, _, _, _))       :- vessel(Vessel).
grounding(stop_start(Vessel))               :- vessel(Vessel).
grounding(stop_end(Vessel))                 :- vessel(Vessel).
grounding(change_in_heading(Vessel))        :- vessel(Vessel).
grounding(change_in_speed_start(Vessel))    :- vessel(Vessel).
grounding(change_in_speed_end(Vessel))      :- vessel(Vessel).
grounding(slow_motion_start(Vessel))        :- vessel(Vessel).
grounding(slow_motion_end(Vessel))          :- vessel(Vessel).
grounding(proximity(Vessel1, Vessel2)=true) :- vpair(Vessel1, Vessel2).

grounding(withinArea(Vessel, AreaType)=true) :- vessel(Vessel), areaType(AreaType).
grounding(gap(Vessel)=nearPorts)            :- vessel(Vessel).
grounding(gap(Vessel)=farFromPorts)         :- vessel(Vessel).
grounding(highSpeedNearCoast(Vessel)=true)  :- vessel(Vessel).
grounding(trawlSpeed(Vessel)=true)          :- vessel(Vessel).
grounding(trawlingMovement(Vessel)=true)    :- vessel(Vessel).
grounding(lowSpeed(Vessel)=true)            :- vessel(Vessel).
grounding(tuggingSpeed(Vessel)=true)        :- vessel(Vessel).
grounding(sarSpeed(Vessel)=true)            :- vessel(Vessel).
grounding(changingSpeed(Vessel)=true)       :- vessel(Vessel).
grounding(movingSpeed(Vessel)=below)        :- vessel(Vessel), movingStatus(below).
grounding(movingSpeed(Vessel)=normal)       :- vessel(Vessel), movingStatus(normal).
grounding(movingSpeed(Vessel)=above)        :- vessel(Vessel), movingStatus(above).
grounding(trawling(Vessel)=true)            :- vessel(Vessel).
grounding(anchoredOrMoored(Vessel)=true)   :- vessel(Vessel).
grounding(tugging(Vessel1, Vessel2)=true)    :- vpair(Vessel1, Vessel2).

index(gap_start(_), 1).
index(gap_end(_), 1).
index(entersArea(_, _), 1).
index(leavesArea(_, _), 1).
index(velocity(_, _, _, _), 1).
index(stop_start(_), 1).
index(stop_end(_), 1).
index(change_in_heading(_), 1).
index(change_in_speed_start(_), 1).
index(change_in_speed_end(_), 1).
index(slow_motion_start(_), 1).
index(slow_motion_end(_), 1).
index(highSpeedNearCoast(_)=true, 1).
index(trawlSpeed(_)=true, 1).
index(trawlingMovement(_)=true, 1).
index(lowSpeed(_)=true, 1).
index(tuggingSpeed(_)=true, 1).
index(sarSpeed(_)=true, 1).
index(changingSpeed(_)=true, 1).
index(movingSpeed(_)=below, 1).
index(movingSpeed(_)=normal, 1).
index(movingSpeed(_)=above, 1).
index(trawling(_)=true, 1).
index(anchoredOrMoored(_)=true, 1).
index(proximity(_,_)=true, 1).
index(tugging(_,_)=true, 1).

% --- simple fluents ---

% withinArea is needed to decide whether a gap starts near ports
initiatedAt(withinArea(Vessel, AreaType)=true, T) :-
    happensAt(entersArea(Vessel, Area), T),
    bigAreaType(Area, AreaType).

terminatedAt(withinArea(Vessel, AreaType)=true, T) :-
    happensAt(leavesArea(Vessel, Area), T),
    bigAreaType(Area, AreaType).

% gap: communication gap with location-sensitive value
initiatedAt(gap(Vessel)=nearPorts, T) :-
    happensAt(gap_start(Vessel), T),
    holdsAt(withinArea(Vessel, nearPorts)=true, T).

initiatedAt(gap(Vessel)=farFromPorts, T) :-
    happensAt(gap_start(Vessel), T),
    \+ holdsAt(withinArea(Vessel, nearPorts)=true, T).

terminatedAt(gap(Vessel)=_Status, T) :-
    happensAt(gap_end(Vessel), T).

% --- highSpeedNearCoast ---

initiatedAt(highSpeedNearCoast(Vessel)=true, T) :-
    happensAt(velocity(Vessel, Speed, _COG, _TH), T),
    thresholds(hcNearCoastMax, Limit),
    Speed > Limit,
    holdsAt(withinArea(Vessel, nearCoast)=true, T).

terminatedAt(highSpeedNearCoast(Vessel)=true, T) :-
    happensAt(velocity(Vessel, Speed, _COG, _TH), T),
    thresholds(hcNearCoastMax, Limit),
    Speed < Limit,
    holdsAt(highSpeedNearCoast(Vessel)=true, T).

terminatedAt(highSpeedNearCoast(Vessel)=true, T) :-
    happensAt(end(withinArea(Vessel, nearCoast)=true), T),
    holdsAt(highSpeedNearCoast(Vessel)=true, T).

% --- trawlSpeed ---

initiatedAt(trawlSpeed(Vessel)=true, T) :-
    happensAt(velocity(Vessel, Speed, _COG, _TH), T),
    thresholds(trawlspeedMin, Min),
    thresholds(trawlspeedMax, Max),
    Speed >= Min,
    Speed =< Max,
    holdsAt(withinArea(Vessel, fishing)=true, T).

terminatedAt(trawlSpeed(Vessel)=true, T) :-
    happensAt(velocity(Vessel, Speed, _COG, _TH), T),
    thresholds(trawlspeedMin, Min),
    Speed < Min,
    holdsAt(trawlSpeed(Vessel)=true, T).

terminatedAt(trawlSpeed(Vessel)=true, T) :-
    happensAt(velocity(Vessel, Speed, _COG, _TH), T),
    thresholds(trawlspeedMax, Max),
    Speed > Max,
    holdsAt(trawlSpeed(Vessel)=true, T).

terminatedAt(trawlSpeed(Vessel)=true, T) :-
    happensAt(gap_start(Vessel), T).

% --- trawlingMovement ---

initiatedAt(trawlingMovement(Vessel)=true, T) :-
    happensAt(change_in_heading(Vessel), T),
    holdsAt(withinArea(Vessel, fishing)=true, T).

terminatedAt(trawlingMovement(Vessel)=true, T) :-
    happensAt(end(withinArea(Vessel, fishing)=true), T),
    holdsAt(trawlingMovement(Vessel)=true, T).

% --- lowSpeed ---

initiatedAt(lowSpeed(Vessel)=true, T) :-
    happensAt(slow_motion_start(Vessel), T).

terminatedAt(lowSpeed(Vessel)=true, T) :-
    happensAt(slow_motion_end(Vessel), T).

terminatedAt(lowSpeed(Vessel)=true, T) :-
    happensAt(gap_start(Vessel), T).

% --- tuggingSpeed ---

initiatedAt(tuggingSpeed(Vessel)=true, T) :-
    happensAt(velocity(Vessel, Speed, _COG, _TH), T),
    thresholds(tuggingMin, Min),
    thresholds(tuggingMax, Max),
    Speed >= Min,
    Speed =< Max.

terminatedAt(tuggingSpeed(Vessel)=true, T) :-
    happensAt(velocity(Vessel, Speed, _COG, _TH), T),
    thresholds(tuggingMin, Min),
    Speed < Min,
    holdsAt(tuggingSpeed(Vessel)=true, T).

terminatedAt(tuggingSpeed(Vessel)=true, T) :-
    happensAt(velocity(Vessel, Speed, _COG, _TH), T),
    thresholds(tuggingMax, Max),
    Speed > Max,
    holdsAt(tuggingSpeed(Vessel)=true, T).

terminatedAt(tuggingSpeed(Vessel)=true, T) :-
    happensAt(gap_start(Vessel), T).

% --- sarSpeed ---

initiatedAt(sarSpeed(Vessel)=true, T) :-
    happensAt(velocity(Vessel, Speed, _COG, _TH), T),
    thresholds(sarMinSpeed, Min),
    Speed >= Min.

terminatedAt(sarSpeed(Vessel)=true, T) :-
    happensAt(velocity(Vessel, Speed, _COG, _TH), T),
    thresholds(sarMinSpeed, Min),
    Speed < Min,
    holdsAt(sarSpeed(Vessel)=true, T).

terminatedAt(sarSpeed(Vessel)=true, T) :-
    happensAt(gap_start(Vessel), T).

% --- changingSpeed ---

initiatedAt(changingSpeed(Vessel)=true, T) :-
    happensAt(change_in_speed_start(Vessel), T).

terminatedAt(changingSpeed(Vessel)=true, T) :-
    happensAt(change_in_speed_end(Vessel), T).

terminatedAt(changingSpeed(Vessel)=true, T) :-
    happensAt(gap_start(Vessel), T).

% --- movingSpeed ---

initiatedAt(movingSpeed(Vessel)=below, T) :-
    happensAt(velocity(Vessel, Speed, _COG, _TH), T),
    thresholds(movingMin, MovingMin),
    Speed < MovingMin,
    vesselType(Vessel, Type),
    typeSpeed(Type, Min, _, _),
    Speed < Min.

initiatedAt(movingSpeed(Vessel)=normal, T) :-
    happensAt(velocity(Vessel, Speed, _COG, _TH), T),
    thresholds(movingMin, MovingMin),
    Speed >= MovingMin,
    vesselType(Vessel, Type),
    typeSpeed(Type, Min, Max, _),
    Speed >= Min,
    Speed =< Max.

initiatedAt(movingSpeed(Vessel)=above, T) :-
    happensAt(velocity(Vessel, Speed, _COG, _TH), T),
    thresholds(movingMax, MovingMax),
    Speed > MovingMax,
    vesselType(Vessel, Type),
    typeSpeed(Type, _, Max, _),
    Speed > Max.

terminatedAt(movingSpeed(Vessel)=_Status, T) :-
    happensAt(velocity(Vessel, Speed, _COG, _TH), T),
    thresholds(movingMin, MovingMin),
    Speed < MovingMin.

terminatedAt(movingSpeed(Vessel)=_Status, T) :-
    happensAt(gap_start(Vessel), T).

% --- trawling ---

holdsFor(trawling(Vessel)=true, I) :-
    holdsFor(trawlSpeed(Vessel)=true, It),
    holdsFor(trawlingMovement(Vessel)=true, Im),
    holdsFor(withinArea(Vessel, fishing)=true, If),
    intersect_all([It, Im, If], I0),
    thresholds(trawlingTime, TrawlingTime),
    intDurGreater(I0, TrawlingTime, I).

% --- anchoredOrMoored ---

initiatedAt(anchoredOrMoored(Vessel)=true, T) :-
    happensAt(stop_start(Vessel), T),
    holdsAt(withinArea(Vessel, anchorage)=true, T),
    \+ holdsAt(withinArea(Vessel, nearPorts)=true, T).

initiatedAt(anchoredOrMoored(Vessel)=true, T) :-
    happensAt(stop_start(Vessel), T),
    holdsAt(withinArea(Vessel, nearPorts)=true, T).

terminatedAt(anchoredOrMoored(Vessel)=true, T) :-
    happensAt(stop_end(Vessel), T).

terminatedAt(anchoredOrMoored(Vessel)=true, T) :-
    happensAt(start(gap(Vessel)=_), T).

% --- tugging (pair fluent) ---

holdsFor(tugging(Vessel1, Vessel2)=true, I) :-
    holdsFor(proximity(Vessel1, Vessel2)=true, Ip),
    oneIsTug(Vessel1, Vessel2),
    holdsFor(tuggingSpeed(Vessel1)=true, Is1),
    holdsFor(tuggingSpeed(Vessel2)=true, Is2),
    intersect_all([Ip, Is1, Is2], I0),
    thresholds(tuggingTime, MinTime),
    intDurGreater(I0, MinTime, I).

% ── appended fluent ──

% --- sarMovement ---

initiatedAt(sarMovement(Vessel)=true, T) :-
    happensAt(change_in_speed_start(Vessel), T).

initiatedAt(sarMovement(Vessel)=true, T) :-
    happensAt(change_in_heading(Vessel), T).

terminatedAt(sarMovement(Vessel)=true, T) :-
    happensAt(change_in_speed_end(Vessel), T).

terminatedAt(sarMovement(Vessel)=true, T) :-
    happensAt(gap_start(Vessel), T).

grounding(sarMovement(Vessel)=true) :- vessel(Vessel).
index(sarMovement(_)=true, 1).

% ── appended fluent ──

% --- stopped (multi-valued simple fluent) ---

initiatedAt(stopped(Vessel)=nearPorts, T) :-
    happensAt(stop_start(Vessel), T),
    holdsAt(withinArea(Vessel, nearPorts)=true, T).

initiatedAt(stopped(Vessel)=farFromPorts, T) :-
    happensAt(stop_start(Vessel), T),
    \+ holdsAt(withinArea(Vessel, nearPorts)=true, T).

terminatedAt(stopped(Vessel)=_Status, T) :-
    happensAt(stop_end(Vessel), T).

terminatedAt(stopped(Vessel)=_Status, T) :-
    happensAt(start(gap(Vessel)=_), T).

grounding(stopped(Vessel)=nearPorts)    :- vessel(Vessel).
grounding(stopped(Vessel)=farFromPorts) :- vessel(Vessel).
index(stopped(_)=nearPorts, 1).
index(stopped(_)=farFromPorts, 1).

% --- pilotOps (pair fluent) ---

holdsFor(pilotOps(Vessel1, Vessel2)=true, I) :-
    holdsFor(proximity(Vessel1, Vessel2)=true, Ip),
    oneIsPilot(Vessel1, Vessel2),
    holdsFor(lowSpeed(Vessel1)=true, Il1),
    holdsFor(lowSpeed(Vessel2)=true, Il2),
    holdsFor(stopped(Vessel1)=farFromPorts, Is1),
    holdsFor(stopped(Vessel2)=farFromPorts, Is2),
    union_all([Il1, Is1], I1b),
    union_all([Il2, Is2], I2b),
    intersect_all([I1b, I2b, Ip], If),
    holdsFor(withinArea(Vessel1, nearPorts)=true, Iw1),
    holdsFor(withinArea(Vessel2, nearPorts)=true, Iw2),
    holdsFor(withinArea(Vessel1, nearCoast)=true, Iw3),
    holdsFor(withinArea(Vessel2, nearCoast)=true, Iw4),
    relative_complement_all(If, [Iw1, Iw2, Iw3, Iw4], I).

grounding(pilotOps(Vessel1, Vessel2)=true) :- vpair(Vessel1, Vessel2).
index(pilotOps(_,_)=true, 1).

% ── appended fluent ──

% --- drifting ---

initiatedAt(drifting(Vessel)=true, T) :-
    happensAt(velocity(Vessel, _Speed, COG, TH), T),
    TH =\= 511.0,
    thresholds(adriftAngThr, Thr),
    absoluteAngleDiff(COG, TH, Diff),
    Diff > Thr.

terminatedAt(drifting(Vessel)=true, T) :-
    happensAt(velocity(Vessel, _Speed, COG, TH), T),
    TH =\= 511.0,
    thresholds(adriftAngThr, Thr),
    absoluteAngleDiff(COG, TH, Diff),
    Diff < Thr,
    holdsAt(drifting(Vessel)=true, T).

terminatedAt(drifting(Vessel)=true, T) :-
    happensAt(stop_start(Vessel), T).

terminatedAt(drifting(Vessel)=true, T) :-
    happensAt(gap_start(Vessel), T).

grounding(drifting(Vessel)=true) :- vessel(Vessel).
index(drifting(_)=true, 1).

% ── appended fluent ──

% --- inSAR ---

holdsFor(inSAR(Vessel)=true, I) :-
    holdsFor(sarSpeed(Vessel)=true, Is),
    holdsFor(sarMovement(Vessel)=true, Im),
    intersect_all([Is, Im], I).

grounding(inSAR(Vessel)=true) :- vessel(Vessel).
index(inSAR(_)=true, 1).

% ── appended fluent ──

% --- loitering ---

holdsFor(loitering(Vessel)=true, I) :-
    holdsFor(lowSpeed(Vessel)=true, Il),
    holdsFor(stopped(Vessel)=farFromPorts, Is),
    union_all([Il, Is], Ils),
    holdsFor(withinArea(Vessel, nearCoast)=true, Ic),
    holdsFor(anchoredOrMoored(Vessel)=true, Ia),
    relative_complement_all(Ils, [Ic, Ia], If),
    thresholds(loiteringTime, MinTime),
    intDurGreater(If, MinTime, I).

grounding(loitering(Vessel)=true) :- vessel(Vessel).
index(loitering(_)=true, 1).

