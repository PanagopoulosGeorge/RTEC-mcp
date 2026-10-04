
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

% --- declarations ---

dynamicDomain(vessel(_Vessel)).

grounding(gap_start(Vessel))                :- vessel(Vessel).
grounding(gap_end(Vessel))                  :- vessel(Vessel).
grounding(entersArea(Vessel, Area))         :- vessel(Vessel), bigAreaType(Area, _).
grounding(leavesArea(Vessel, Area))         :- vessel(Vessel), bigAreaType(Area, _).
grounding(velocity(Vessel, _, _, _))      :- vessel(Vessel).

grounding(withinArea(Vessel, AreaType)=true) :- vessel(Vessel), areaType(AreaType).
grounding(gap(Vessel)=nearPorts)            :- vessel(Vessel).
grounding(gap(Vessel)=farFromPorts)         :- vessel(Vessel).
grounding(highSpeedNearCoast(Vessel)=true) :- vessel(Vessel).
grounding(trawlSpeed(Vessel)=true)          :- vessel(Vessel).

index(gap_start(_), 1).
index(gap_end(_), 1).
index(entersArea(_, _), 1).
index(leavesArea(_, _), 1).
index(velocity(_, _, _, _), 1).
index(highSpeedNearCoast(_)=true, 1).
index(trawlSpeed(_)=true, 1).

% ── appended fluent ──

% --- trawlingMovement ---

initiatedAt(trawlingMovement(Vessel)=true, T) :-
    happensAt(change_in_heading(Vessel), T),
    holdsAt(withinArea(Vessel, fishing)=true, T).

terminatedAt(trawlingMovement(Vessel)=true, T) :-
    happensAt(end(withinArea(Vessel, fishing)=true), T),
    holdsAt(trawlingMovement(Vessel)=true, T).

% declarations for trawlingMovement
grounding(change_in_heading(Vessel))        :- vessel(Vessel).
grounding(trawlingMovement(Vessel)=true)   :- vessel(Vessel).

index(change_in_heading(_), 1).
index(trawlingMovement(_)=true, 1).

% ── appended fluent ──

% --- lowSpeed ---

initiatedAt(lowSpeed(Vessel)=true, T) :-
    happensAt(slow_motion_start(Vessel), T).

terminatedAt(lowSpeed(Vessel)=true, T) :-
    happensAt(slow_motion_end(Vessel), T).

terminatedAt(lowSpeed(Vessel)=true, T) :-
    happensAt(gap_start(Vessel), T).

% declarations for lowSpeed
grounding(slow_motion_start(Vessel)) :- vessel(Vessel).
grounding(slow_motion_end(Vessel))   :- vessel(Vessel).
grounding(lowSpeed(Vessel)=true)     :- vessel(Vessel).

index(slow_motion_start(_), 1).
index(slow_motion_end(_), 1).
index(lowSpeed(_)=true, 1).

% ── appended fluent ──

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

% declarations for tuggingSpeed
grounding(tuggingSpeed(Vessel)=true) :- vessel(Vessel).

index(tuggingSpeed(_)=true, 1).

% ── appended fluent ──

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

% declarations for sarSpeed
grounding(sarSpeed(Vessel)=true) :- vessel(Vessel).

index(sarSpeed(_)=true, 1).

% ── appended fluent ──

% --- changingSpeed ---

initiatedAt(changingSpeed(Vessel)=true, T) :-
    happensAt(change_in_speed_start(Vessel), T).

terminatedAt(changingSpeed(Vessel)=true, T) :-
    happensAt(change_in_speed_end(Vessel), T).

terminatedAt(changingSpeed(Vessel)=true, T) :-
    happensAt(gap_start(Vessel), T).

% declarations for changingSpeed
grounding(change_in_speed_start(Vessel)) :- vessel(Vessel).
grounding(change_in_speed_end(Vessel))   :- vessel(Vessel).
grounding(changingSpeed(Vessel)=true)    :- vessel(Vessel).

index(change_in_speed_start(_), 1).
index(change_in_speed_end(_), 1).
index(changingSpeed(_)=true, 1).

% ── appended fluent ──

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

% declarations for movingSpeed
grounding(movingSpeed(Vessel)=below)  :- vessel(Vessel), movingStatus(below).
grounding(movingSpeed(Vessel)=normal) :- vessel(Vessel), movingStatus(normal).
grounding(movingSpeed(Vessel)=above)  :- vessel(Vessel), movingStatus(above).

index(movingSpeed(_)=below, 1).
index(movingSpeed(_)=normal, 1).
index(movingSpeed(_)=above, 1).

% ── appended fluent ──

% --- trawling ---

holdsFor(trawling(Vessel)=true, I) :-
    holdsFor(trawlSpeed(Vessel)=true, It),
    holdsFor(trawlingMovement(Vessel)=true, Im),
    holdsFor(withinArea(Vessel, fishing)=true, If),
    intersect_all([It, Im, If], I0),
    thresholds(trawlingTime, TrawlingTime),
    intDurGreater(I0, TrawlingTime, I).

% declarations for trawling
grounding(trawling(Vessel)=true) :- vessel(Vessel).

index(trawling(_)=true, 1).

% ── appended fluent ──

% --- anchoredOrMoored ---

initiatedAt(anchoredOrMoored(Vessel)=true, T) :-
    happensAt(stop_start(Vessel), T),
    thresholds(aOrMTime, AOrMTime),
    holdsAt(withinArea(Vessel, anchorage)=true, T),
    holdsAt(withinArea(Vessel, nearPorts)=false, T).

initiatedAt(anchoredOrMoored(Vessel)=true, T) :-
    happensAt(stop_start(Vessel), T),
    thresholds(aOrMTime, AOrMTime),
    holdsAt(withinArea(Vessel, nearPorts)=true, T).

terminatedAt(anchoredOrMoored(Vessel)=true, T) :-
    happensAt(stop_end(Vessel), T).

terminatedAt(anchoredOrMoored(Vessel)=true, T) :-
    happensAt(start(gap(Vessel)=_), T).

% declarations for anchoredOrMoored
grounding(stop_start(Vessel))            :- vessel(Vessel).
grounding(stop_end(Vessel))              :- vessel(Vessel).
grounding(anchoredOrMoored(Vessel)=true) :- vessel(Vessel).

index(stop_start(_), 1).
index(stop_end(_), 1).
index(anchoredOrMoored(_)=true, 1).

% ── appended fluent ──

% Fix anchoredOrMoored rules (remove unused aOrMTime threshold)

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

% declarations for anchoredOrMoored
grounding(stop_start(Vessel))            :- vessel(Vessel).
grounding(stop_end(Vessel))              :- vessel(Vessel).
grounding(anchoredOrMoored(Vessel)=true) :- vessel(Vessel).

index(stop_start(_), 1).
index(stop_end(_), 1).
index(anchoredOrMoored(_)=true, 1).

