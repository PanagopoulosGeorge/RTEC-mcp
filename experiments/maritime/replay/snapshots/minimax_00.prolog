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