% ============================================================
% Maritime event description
% ============================================================

% ------------------------------------------------------------
% withinArea(Vessel, AreaType) = true    [simple fluent]
% Dependency of gap: supplies the near-a-port test.
% Area ids in the stream (e.g. nearPorts_27045) are mapped to
% their type by the background predicate bigAreaType/2.
% ------------------------------------------------------------
initiatedAt(withinArea(Vessel, AreaType)=true, T) :-
    happensAt(entersArea(Vessel, Area), T),
    bigAreaType(Area, AreaType).

terminatedAt(withinArea(Vessel, AreaType)=true, T) :-
    happensAt(leavesArea(Vessel, Area), T),
    bigAreaType(Area, AreaType).

% while we receive no signals we cannot tell where the vessel is
terminatedAt(withinArea(Vessel, _AreaType)=true, T) :-
    happensAt(gap_start(Vessel), T).

% ------------------------------------------------------------
% gap(Vessel) = nearPorts | farFromPorts  [multi-valued simple fluent]
% A communication gap starts when the vessel stops sending position
% signals, and is classified by where it was when it went silent.
% It ends when signals resume.
% ------------------------------------------------------------
initiatedAt(gap(Vessel)=nearPorts, T) :-
    happensAt(gap_start(Vessel), T),
    holdsAt(withinArea(Vessel, nearPorts)=true, T).

initiatedAt(gap(Vessel)=farFromPorts, T) :-
    happensAt(gap_start(Vessel), T),
    \+ holdsAt(withinArea(Vessel, nearPorts)=true, T).

terminatedAt(gap(Vessel)=_Status, T) :-
    happensAt(gap_end(Vessel), T).

% ------------------------------------------------------------
% Declarations
% ------------------------------------------------------------
grounding(entersArea(Vessel, Area)) :- vessel(Vessel), bigAreaType(Area, _AreaType).
grounding(leavesArea(Vessel, Area)) :- vessel(Vessel), bigAreaType(Area, _AreaType).
grounding(gap_start(Vessel))        :- vessel(Vessel).
grounding(gap_end(Vessel))          :- vessel(Vessel).

grounding(withinArea(Vessel, AreaType)=true) :- vessel(Vessel), areaType(AreaType).
grounding(gap(Vessel)=PortStatus)            :- vessel(Vessel), portStatus(PortStatus).

% ── appended fluent ──

% vessels are not declared statically (vessels.prolog is commented out of
% loadStaticData) -- the vessel domain is discovered from the input stream
dynamicDomain(vessel(_Vessel)).

% ── appended fluent ──

% ------------------------------------------------------------
% highSpeedNearCoast(Vessel) = true   [simple fluent]
% Starts on a velocity report above the coastal speed limit while the
% vessel is inside a coastal area; ends when a later velocity report
% drops back to the limit, or when the vessel leaves the coastal area.
% Reuses withinArea/2, already defined above.
% ------------------------------------------------------------
initiatedAt(highSpeedNearCoast(Vessel)=true, T) :-
    happensAt(velocity(Vessel, Speed, _CoG, _TrueHeading), T),
    thresholds(hcNearCoastMax, HcNearCoastMax),
    Speed > HcNearCoastMax,
    holdsAt(withinArea(Vessel, nearCoast)=true, T).

terminatedAt(highSpeedNearCoast(Vessel)=true, T) :-
    happensAt(velocity(Vessel, Speed, _CoG, _TrueHeading), T),
    thresholds(hcNearCoastMax, HcNearCoastMax),
    Speed =< HcNearCoastMax.

% leaving the coastal area ends the activity; end/1 also covers the
% gap_start termination of withinArea (signals lost => no longer tracked)
terminatedAt(highSpeedNearCoast(Vessel)=true, T) :-
    happensAt(end(withinArea(Vessel, nearCoast)=true), T).

grounding(velocity(Vessel, _Speed, _CoG, _TrueHeading)) :- vessel(Vessel).
grounding(highSpeedNearCoast(Vessel)=true)              :- vessel(Vessel).

% ── appended fluent ──

% ------------------------------------------------------------
% trawlSpeed(Vessel) = true   [simple fluent]
% Starts on a velocity report inside the trawling speed band while the
% vessel is in a fishing area. Ends when a later velocity report falls
% outside the band, or when signals are lost (during a gap we can no
% longer assume the speed stays in the band).
% Reuses withinArea/2; velocity/4 and gap_start/1 are already grounded.
% ------------------------------------------------------------
initiatedAt(trawlSpeed(Vessel)=true, T) :-
    happensAt(velocity(Vessel, Speed, _CoG, _TrueHeading), T),
    thresholds(trawlspeedMin, TrawlspeedMin),
    thresholds(trawlspeedMax, TrawlspeedMax),
    Speed > TrawlspeedMin,
    Speed < TrawlspeedMax,
    holdsAt(withinArea(Vessel, fishing)=true, T).

terminatedAt(trawlSpeed(Vessel)=true, T) :-
    happensAt(velocity(Vessel, Speed, _CoG, _TrueHeading), T),
    thresholds(trawlspeedMin, TrawlspeedMin),
    Speed =< TrawlspeedMin.

terminatedAt(trawlSpeed(Vessel)=true, T) :-
    happensAt(velocity(Vessel, Speed, _CoG, _TrueHeading), T),
    thresholds(trawlspeedMax, TrawlspeedMax),
    Speed >= TrawlspeedMax.

% no signals => the speed assumption no longer holds
terminatedAt(trawlSpeed(Vessel)=true, T) :-
    happensAt(gap_start(Vessel), T).

grounding(trawlSpeed(Vessel)=true) :- vessel(Vessel).

% ── appended fluent ──

% ------------------------------------------------------------
% trawlingMovement(Vessel) = true   [simple fluent]
% Sailing in a manner typical of trawling: starts on a heading change
% made inside a fishing area, ends when the vessel leaves that area.
% end/1 on withinArea also covers the gap_start case (signals lost =>
% the vessel is no longer tracked inside the fishing area).
% Reuses withinArea/2, already defined above.
% ------------------------------------------------------------
initiatedAt(trawlingMovement(Vessel)=true, T) :-
    happensAt(change_in_heading(Vessel), T),
    holdsAt(withinArea(Vessel, fishing)=true, T).

terminatedAt(trawlingMovement(Vessel)=true, T) :-
    happensAt(end(withinArea(Vessel, fishing)=true), T).

grounding(change_in_heading(Vessel))          :- vessel(Vessel).
grounding(trawlingMovement(Vessel)=true)      :- vessel(Vessel).

% ── appended fluent ──

% ------------------------------------------------------------
% lowSpeed(Vessel) = true   [simple fluent]
% Starts when the vessel starts moving at a low speed and ends when it
% stops doing so. A signal gap also ends it: while no messages arrive we
% cannot assume the vessel keeps moving slowly.
% Terminated on the raw gap_start event (self-contained -- no derived
% fluent needed here). gap_start/1 is already grounded above.
% ------------------------------------------------------------
initiatedAt(lowSpeed(Vessel)=true, T) :-
    happensAt(slow_motion_start(Vessel), T).

terminatedAt(lowSpeed(Vessel)=true, T) :-
    happensAt(slow_motion_end(Vessel), T).

terminatedAt(lowSpeed(Vessel)=true, T) :-
    happensAt(gap_start(Vessel), T).

grounding(slow_motion_start(Vessel)) :- vessel(Vessel).
grounding(slow_motion_end(Vessel))   :- vessel(Vessel).
grounding(lowSpeed(Vessel)=true)     :- vessel(Vessel).

% ── appended fluent ──

% ------------------------------------------------------------
% tuggingSpeed(Vessel) = true   [simple fluent]
% Starts on a velocity report inside the tugging speed band; ends when a
% later report falls outside it, or when signals are lost (during a gap
% we can no longer assume the speed stays in the band).
% Unlike trawlSpeed there is no area condition -- a tugging operation is
% not confined to a particular area type.
% velocity/4 and gap_start/1 are already grounded above.
% ------------------------------------------------------------
initiatedAt(tuggingSpeed(Vessel)=true, T) :-
    happensAt(velocity(Vessel, Speed, _CoG, _TrueHeading), T),
    thresholds(tuggingMin, TuggingMin),
    thresholds(tuggingMax, TuggingMax),
    Speed > TuggingMin,
    Speed < TuggingMax.

terminatedAt(tuggingSpeed(Vessel)=true, T) :-
    happensAt(velocity(Vessel, Speed, _CoG, _TrueHeading), T),
    thresholds(tuggingMin, TuggingMin),
    Speed =< TuggingMin.

terminatedAt(tuggingSpeed(Vessel)=true, T) :-
    happensAt(velocity(Vessel, Speed, _CoG, _TrueHeading), T),
    thresholds(tuggingMax, TuggingMax),
    Speed >= TuggingMax.

% no signals => the speed assumption no longer holds
terminatedAt(tuggingSpeed(Vessel)=true, T) :-
    happensAt(gap_start(Vessel), T).

grounding(tuggingSpeed(Vessel)=true) :- vessel(Vessel).

% ── appended fluent ──

% ------------------------------------------------------------
% sarSpeed(Vessel) = true   [simple fluent]
% Starts on a velocity report above the minimum SAR speed; ends when a
% later report drops to or below it, or when signals are lost (during a
% gap we can no longer assume the speed stays above the threshold).
% One-sided band: sarMaxSpeed is commented out in the thresholds file,
% so there is no upper bound to test.
% velocity/4 and gap_start/1 are already grounded above.
% ------------------------------------------------------------
initiatedAt(sarSpeed(Vessel)=true, T) :-
    happensAt(velocity(Vessel, Speed, _CoG, _TrueHeading), T),
    thresholds(sarMinSpeed, SarMinSpeed),
    Speed > SarMinSpeed.

terminatedAt(sarSpeed(Vessel)=true, T) :-
    happensAt(velocity(Vessel, Speed, _CoG, _TrueHeading), T),
    thresholds(sarMinSpeed, SarMinSpeed),
    Speed =< SarMinSpeed.

% no signals => the speed assumption no longer holds
terminatedAt(sarSpeed(Vessel)=true, T) :-
    happensAt(gap_start(Vessel), T).

grounding(sarSpeed(Vessel)=true) :- vessel(Vessel).

% ── appended fluent ──

% ------------------------------------------------------------
% changingSpeed(Vessel) = true   [simple fluent]
% Starts when the vessel's speed starts changing and ends when it stops
% changing. A signal gap also ends it: while no messages arrive we cannot
% assume the speed is still changing.
% Terminated on the raw gap_start event (self-contained, as for lowSpeed).
% gap_start/1 is already grounded above.
% ------------------------------------------------------------
initiatedAt(changingSpeed(Vessel)=true, T) :-
    happensAt(change_in_speed_start(Vessel), T).

terminatedAt(changingSpeed(Vessel)=true, T) :-
    happensAt(change_in_speed_end(Vessel), T).

terminatedAt(changingSpeed(Vessel)=true, T) :-
    happensAt(gap_start(Vessel), T).

grounding(change_in_speed_start(Vessel)) :- vessel(Vessel).
grounding(change_in_speed_end(Vessel))   :- vessel(Vessel).
grounding(changingSpeed(Vessel)=true)    :- vessel(Vessel).

% ── appended fluent ──

% ------------------------------------------------------------
% movingSpeed(Vessel) = below | normal | above  [multi-valued simple fluent]
% Classifies a moving vessel's speed against the expected speed band of
% its own vessel type: typeSpeed(Type, MinSpeed, MaxSpeed, _Avg).
% 'below' additionally requires the vessel to actually be moving
% (Speed > movingMin), otherwise a stopped vessel would count as below.
% Ends when the speed drops to the minimum speed of a moving vessel, or
% when signals are lost.
% velocity/4 and gap_start/1 are already grounded above.
% ------------------------------------------------------------
initiatedAt(movingSpeed(Vessel)=below, T) :-
    happensAt(velocity(Vessel, Speed, _CoG, _TrueHeading), T),
    thresholds(movingMin, MovingMin),
    Speed > MovingMin,
    vesselType(Vessel, Type),
    typeSpeed(Type, MinSpeed, _MaxSpeed, _AvgSpeed),
    Speed < MinSpeed.

initiatedAt(movingSpeed(Vessel)=normal, T) :-
    happensAt(velocity(Vessel, Speed, _CoG, _TrueHeading), T),
    vesselType(Vessel, Type),
    typeSpeed(Type, MinSpeed, MaxSpeed, _AvgSpeed),
    Speed >= MinSpeed,
    Speed =< MaxSpeed.

initiatedAt(movingSpeed(Vessel)=above, T) :-
    happensAt(velocity(Vessel, Speed, _CoG, _TrueHeading), T),
    vesselType(Vessel, Type),
    typeSpeed(Type, _MinSpeed, MaxSpeed, _AvgSpeed),
    Speed > MaxSpeed.

% the vessel is no longer moving
terminatedAt(movingSpeed(Vessel)=_Status, T) :-
    happensAt(velocity(Vessel, Speed, _CoG, _TrueHeading), T),
    thresholds(movingMin, MovingMin),
    Speed =< MovingMin.

% no signals => the speed assumption no longer holds
terminatedAt(movingSpeed(Vessel)=_Status, T) :-
    happensAt(gap_start(Vessel), T).

grounding(movingSpeed(Vessel)=MovingStatus) :- vessel(Vessel), movingStatus(MovingStatus).

% ── appended fluent ──

% ------------------------------------------------------------
% trawling(Vessel) = true   [statically determined fluent]
% Holds while the vessel simultaneously sails at a trawling speed and
% moves in a manner typical of trawling, for longer than the minimum
% trawling duration.
% The "in a fishing area" condition is inherited from the components:
% trawlingMovement is initiated only inside a fishing area and terminated
% on leaving it, so its intervals are contained in withinArea(_,fishing);
% the intersection below is therefore confined to fishing areas.
% Reuses trawlSpeed/1 and trawlingMovement/1, both defined above.
% ------------------------------------------------------------
holdsFor(trawling(Vessel)=true, I) :-
    holdsFor(trawlSpeed(Vessel)=true, Itsp),
    holdsFor(trawlingMovement(Vessel)=true, Itm),
    intersect_all([Itsp, Itm], Itr),
    thresholds(trawlingTime, TrawlingTime),
    intDurGreater(Itr, TrawlingTime, I).

grounding(trawling(Vessel)=true) :- vessel(Vessel).

% ── appended fluent ──

% ------------------------------------------------------------
% stopped(Vessel) = nearPorts | farFromPorts  [multi-valued simple fluent]
% The vessel is idle, classified by where it became idle.
% Dependency of anchoredOrMoored.
% Terminated on the raw gap_start event (self-contained, as elsewhere).
% Reuses withinArea/2; gap_start/1 is already grounded above.
% ------------------------------------------------------------
initiatedAt(stopped(Vessel)=nearPorts, T) :-
    happensAt(stop_start(Vessel), T),
    holdsAt(withinArea(Vessel, nearPorts)=true, T).

initiatedAt(stopped(Vessel)=farFromPorts, T) :-
    happensAt(stop_start(Vessel), T),
    \+ holdsAt(withinArea(Vessel, nearPorts)=true, T).

terminatedAt(stopped(Vessel)=_Status, T) :-
    happensAt(stop_end(Vessel), T).

terminatedAt(stopped(Vessel)=_Status, T) :-
    happensAt(gap_start(Vessel), T).

grounding(stop_start(Vessel)) :- vessel(Vessel).
grounding(stop_end(Vessel))   :- vessel(Vessel).
grounding(stopped(Vessel)=PortStatus) :- vessel(Vessel), portStatus(PortStatus).

% ── appended fluent ──

% ------------------------------------------------------------
% anchoredOrMoored(Vessel) = true   [statically determined fluent]
% Holds while the vessel is either
%   (a) idle far from all ports but inside an anchorage area, or
%   (b) idle near some port.
% Reuses stopped/1 and withinArea/2, both defined above.
% ------------------------------------------------------------
holdsFor(anchoredOrMoored(Vessel)=true, I) :-
    holdsFor(stopped(Vessel)=farFromPorts, Isf),
    holdsFor(withinArea(Vessel, anchorage)=true, Ia),
    intersect_all([Isf, Ia], Iaf),
    holdsFor(stopped(Vessel)=nearPorts, Isn),
    union_all([Iaf, Isn], I).

grounding(anchoredOrMoored(Vessel)=true) :- vessel(Vessel).

% ── appended fluent ──

% ------------------------------------------------------------
% tugging(Vessel1, Vessel2) = true   [statically determined fluent]
% A vessel being pulled/towed by a tugboat: the two vessels are close to
% each other, at least one of them is a tug, and both are sailing within
% the tugging speed bounds, for longer than the minimum tugging duration.
% Reuses tuggingSpeed/1 (defined above) and the input fluent proximity/2.
%
% proximity arrives in the stream as INTERVALS, so it must be loaded with
% collectIntervals; vessel pairs are discovered from the input, since
% vesselPairs.prolog is commented out of loadStaticData.
% ------------------------------------------------------------
holdsFor(tugging(Vessel1, Vessel2)=true, I) :-
    holdsFor(proximity(Vessel1, Vessel2)=true, Ip),
    oneIsTug(Vessel1, Vessel2),
    holdsFor(tuggingSpeed(Vessel1)=true, Its1),
    holdsFor(tuggingSpeed(Vessel2)=true, Its2),
    intersect_all([Ip, Its1, Its2], Ii),
    thresholds(tuggingTime, TuggingTime),
    intDurGreater(Ii, TuggingTime, I).

collectIntervals(proximity(_Vessel1, _Vessel2)=true).
dynamicDomain(vpair(_Vessel1, _Vessel2)).

grounding(proximity(Vessel1, Vessel2)=true) :- vpair(Vessel1, Vessel2).
grounding(tugging(Vessel1, Vessel2)=true)   :- vpair(Vessel1, Vessel2).

% ── appended fluent ──

% ------------------------------------------------------------
% sarMovement(Vessel) = true   [simple fluent]
% Movement typical of a search-and-rescue operation: frequent changes of
% speed or heading. Initiated by either kind of change; the only
% termination is a signal gap, after which we can no longer assume the
% vessel keeps moving in a similar fashion.
% change_in_speed_start/1, change_in_heading/1 and gap_start/1 are all
% already grounded above.
% ------------------------------------------------------------
initiatedAt(sarMovement(Vessel)=true, T) :-
    happensAt(change_in_speed_start(Vessel), T).

initiatedAt(sarMovement(Vessel)=true, T) :-
    happensAt(change_in_heading(Vessel), T).

terminatedAt(sarMovement(Vessel)=true, T) :-
    happensAt(gap_start(Vessel), T).

grounding(sarMovement(Vessel)=true) :- vessel(Vessel).

% ── appended fluent ──

% ------------------------------------------------------------
% pilotOps(Vessel1, Vessel2) = true   [statically determined fluent]
% A maritime pilot approaches with a pilot vessel and boards another
% vessel to manoeuvre it through dangerous/congested waters:
%   - the two vessels are close to each other,
%   - at least one of them is a pilot vessel,
%   - EACH is either moving at low speed or idle far from all ports,
%   - and neither is inside a coastal area.
% Reuses proximity/2 (input), lowSpeed/1, stopped/1 and withinArea/2.
% ------------------------------------------------------------
holdsFor(pilotOps(Vessel1, Vessel2)=true, I) :-
    holdsFor(proximity(Vessel1, Vessel2)=true, Ip),
    oneIsPilot(Vessel1, Vessel2),
    holdsFor(lowSpeed(Vessel1)=true, Il1),
    holdsFor(stopped(Vessel1)=farFromPorts, Is1),
    union_all([Il1, Is1], I1),
    holdsFor(lowSpeed(Vessel2)=true, Il2),
    holdsFor(stopped(Vessel2)=farFromPorts, Is2),
    union_all([Il2, Is2], I2),
    intersect_all([Ip, I1, I2], If),
    holdsFor(withinArea(Vessel1, nearCoast)=true, Iw1),
    holdsFor(withinArea(Vessel2, nearCoast)=true, Iw2),
    relative_complement_all(If, [Iw1, Iw2], I).

grounding(pilotOps(Vessel1, Vessel2)=true) :- vpair(Vessel1, Vessel2).

% ── appended fluent ──

% ------------------------------------------------------------
% drifting(Vessel) = true   [simple fluent]
% The vessel's course over ground (actual direction of travel) diverges
% significantly from its true heading (the direction its bow points),
% as happens with strong currents or harsh weather.
% Starts when the absolute angle difference exceeds adriftAngThr; ends
% when it falls back to the threshold, or when the vessel stops moving.
% TrueHeading = 511.0 is the AIS "heading unavailable" code and must be
% excluded, otherwise the comparison is meaningless.
% velocity/4 and stop_start/1 are already grounded above.
% ------------------------------------------------------------
initiatedAt(drifting(Vessel)=true, T) :-
    happensAt(velocity(Vessel, _Speed, CoG, TrueHeading), T),
    TrueHeading =\= 511.0,
    absoluteAngleDiff(CoG, TrueHeading, AngleDiff),
    thresholds(adriftAngThr, AdriftAngThr),
    AngleDiff > AdriftAngThr.

terminatedAt(drifting(Vessel)=true, T) :-
    happensAt(velocity(Vessel, _Speed, CoG, TrueHeading), T),
    TrueHeading =\= 511.0,
    absoluteAngleDiff(CoG, TrueHeading, AngleDiff),
    thresholds(adriftAngThr, AdriftAngThr),
    AngleDiff =< AdriftAngThr.

% the vessel is no longer moving
terminatedAt(drifting(Vessel)=true, T) :-
    happensAt(stop_start(Vessel), T).

grounding(drifting(Vessel)=true) :- vessel(Vessel).

% ── appended fluent ──

% ------------------------------------------------------------
% inSAR(Vessel) = true   [statically determined fluent]
% The vessel is performing a search-and-rescue operation: it is both
% sailing at a speed typical of a SAR operation and moving in a manner
% typical of one (frequent speed/heading changes).
% Reuses sarSpeed/1 and sarMovement/1, both defined above.
% ------------------------------------------------------------
holdsFor(inSAR(Vessel)=true, I) :-
    holdsFor(sarSpeed(Vessel)=true, Isp),
    holdsFor(sarMovement(Vessel)=true, Ism),
    intersect_all([Isp, Ism], I).

grounding(inSAR(Vessel)=true) :- vessel(Vessel).

% ── appended fluent ──

% ------------------------------------------------------------
% loitering(Vessel) = true   [statically determined fluent]
% The vessel loafs around an area for a long time with no evident
% purpose: it is moving slowly or idle far from all ports, while NOT
% near a coast and NOT anchored or moored, for longer than the minimum
% loitering duration.
% anchoredOrMoored covers both the "not anchored" and "not moored"
% exclusions in one term.
% Reuses lowSpeed/1, stopped/1, withinArea/2 and anchoredOrMoored/1.
% ------------------------------------------------------------
holdsFor(loitering(Vessel)=true, I) :-
    holdsFor(lowSpeed(Vessel)=true, Il),
    holdsFor(stopped(Vessel)=farFromPorts, Is),
    union_all([Il, Is], Iu),
    holdsFor(withinArea(Vessel, nearCoast)=true, Iw),
    holdsFor(anchoredOrMoored(Vessel)=true, Ia),
    relative_complement_all(Iu, [Iw, Ia], Ir),
    thresholds(loiteringTime, LoiteringTime),
    intDurGreater(Ir, LoiteringTime, I).

grounding(loitering(Vessel)=true) :- vessel(Vessel).

