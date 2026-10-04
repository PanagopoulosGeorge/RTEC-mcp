:- dynamic vessel/1, vpair/2.

initiatedAt(withinArea(_108,_110)=true, _140, _78, _146) :-
     happensAtIE(entersArea(_108,_116),_78),_140=<_78,_78<_146,
     areaType(_116,_110).

initiatedAt(gap(_108)=nearPorts, _148, _78, _154) :-
     happensAtIE(gap_start(_108),_78),_148=<_78,_78<_154,
     holdsAtProcessedSimpleFluent(_108,withinArea(_108,nearPorts)=true,_78).

initiatedAt(gap(_108)=farFromPorts, _152, _78, _158) :-
     happensAtIE(gap_start(_108),_78),_152=<_78,_78<_158,
     \+holdsAtProcessedSimpleFluent(_108,withinArea(_108,nearPorts)=true,_78).

initiatedAt(stopped(_108)=nearPorts, _148, _78, _154) :-
     happensAtIE(stop_start(_108),_78),_148=<_78,_78<_154,
     holdsAtProcessedSimpleFluent(_108,withinArea(_108,nearPorts)=true,_78).

initiatedAt(stopped(_108)=farFromPorts, _152, _78, _158) :-
     happensAtIE(stop_start(_108),_78),_152=<_78,_78<_158,
     \+holdsAtProcessedSimpleFluent(_108,withinArea(_108,nearPorts)=true,_78).

initiatedAt(lowSpeed(_108)=true, _124, _78, _130) :-
     happensAtIE(slow_motion_start(_108),_78),
     _124=<_78,
     _78<_130.

initiatedAt(changingSpeed(_108)=true, _124, _78, _130) :-
     happensAtIE(change_in_speed_start(_108),_78),
     _124=<_78,
     _78<_130.

initiatedAt(highSpeedNearCoast(_108)=true, _184, _78, _190) :-
     happensAtIE(velocity(_108,_114,_116,_118),_78),_184=<_78,_78<_190,
     thresholds(hcNearCoastMax,_130),
     \+inRange(_114,0,_130),
     holdsAtProcessedSimpleFluent(_108,withinArea(_108,nearCoast)=true,_78).

initiatedAt(movingSpeed(_108)=below, _184, _78, _190) :-
     happensAtIE(velocity(_108,_114,_116,_118),_78),_184=<_78,_78<_190,
     vesselType(_108,_130),
     typeSpeed(_130,_136,_138,_140),
     thresholds(movingMin,_146),
     inRange(_114,_146,_136).

initiatedAt(movingSpeed(_108)=normal, _172, _78, _178) :-
     happensAtIE(velocity(_108,_114,_116,_118),_78),_172=<_78,_78<_178,
     vesselType(_108,_130),
     typeSpeed(_130,_136,_138,_140),
     inRange(_114,_136,_138).

initiatedAt(movingSpeed(_108)=above, _172, _78, _178) :-
     happensAtIE(velocity(_108,_114,_116,_118),_78),_172=<_78,_78<_178,
     vesselType(_108,_130),
     typeSpeed(_130,_136,_138,_140),
     inRange(_114,_138,inf).

initiatedAt(drifting(_108)=true, _208, _78, _214) :-
     happensAtIE(velocity(_108,_114,_116,_118),_78),_208=<_78,_78<_214,
     _118=\=511.0,
     absoluteAngleDiff(_116,_118,_144),
     thresholds(adriftAngThr,_150),
     _144>_150,
     holdsAtProcessedSDFluent(_108,underWay(_108)=true,_78).

initiatedAt(tuggingSpeed(_108)=true, _168, _78, _174) :-
     happensAtIE(velocity(_108,_114,_116,_118),_78),_168=<_78,_78<_174,
     thresholds(tuggingMin,_130),
     thresholds(tuggingMax,_136),
     inRange(_114,_130,_136).

initiatedAt(trawlSpeed(_108)=true, _192, _78, _198) :-
     happensAtIE(velocity(_108,_114,_116,_118),_78),_192=<_78,_78<_198,
     thresholds(trawlspeedMin,_130),
     thresholds(trawlspeedMax,_136),
     inRange(_114,_130,_136),
     holdsAtProcessedSimpleFluent(_108,withinArea(_108,fishing)=true,_78).

initiatedAt(trawlingMovement(_108)=true, _148, _78, _154) :-
     happensAtIE(change_in_heading(_108),_78),_148=<_78,_78<_154,
     holdsAtProcessedSimpleFluent(_108,withinArea(_108,fishing)=true,_78).

initiatedAt(sarSpeed(_108)=true, _156, _78, _162) :-
     happensAtIE(velocity(_108,_114,_116,_118),_78),_156=<_78,_78<_162,
     thresholds(sarMinSpeed,_130),
     inRange(_114,_130,inf).

initiatedAt(sarMovement(_108)=true, _124, _78, _130) :-
     happensAtIE(change_in_heading(_108),_78),
     _124=<_78,
     _78<_130.

initiatedAt(sarMovement(_108)=true, _134, _78, _140) :-
     happensAtProcessedSimpleFluent(_108,start(changingSpeed(_108)=true),_78),
     _134=<_78,
     _78<_140.

terminatedAt(withinArea(_108,_110)=true, _140, _78, _146) :-
     happensAtIE(leavesArea(_108,_116),_78),_140=<_78,_78<_146,
     areaType(_116,_110).

terminatedAt(withinArea(_108,_110)=true, _126, _78, _132) :-
     happensAtIE(gap_start(_108),_78),
     _126=<_78,
     _78<_132.

terminatedAt(gap(_108)=_84, _124, _78, _130) :-
     happensAtIE(gap_end(_108),_78),
     _124=<_78,
     _78<_130.

terminatedAt(stopped(_108)=_84, _124, _78, _130) :-
     happensAtIE(stop_end(_108),_78),
     _124=<_78,
     _78<_130.

terminatedAt(stopped(_108)=_84, _134, _78, _140) :-
     happensAtProcessedSimpleFluent(_108,start(gap(_108)=_118),_78),
     _134=<_78,
     _78<_140.

terminatedAt(lowSpeed(_108)=true, _124, _78, _130) :-
     happensAtIE(slow_motion_end(_108),_78),
     _124=<_78,
     _78<_130.

terminatedAt(lowSpeed(_108)=true, _134, _78, _140) :-
     happensAtProcessedSimpleFluent(_108,start(gap(_108)=_118),_78),
     _134=<_78,
     _78<_140.

terminatedAt(changingSpeed(_108)=true, _124, _78, _130) :-
     happensAtIE(change_in_speed_end(_108),_78),
     _124=<_78,
     _78<_130.

terminatedAt(changingSpeed(_108)=true, _134, _78, _140) :-
     happensAtProcessedSimpleFluent(_108,start(gap(_108)=_118),_78),
     _134=<_78,
     _78<_140.

terminatedAt(highSpeedNearCoast(_108)=true, _156, _78, _162) :-
     happensAtIE(velocity(_108,_114,_116,_118),_78),_156=<_78,_78<_162,
     thresholds(hcNearCoastMax,_130),
     inRange(_114,0,_130).

terminatedAt(highSpeedNearCoast(_108)=true, _136, _78, _142) :-
     happensAtProcessedSimpleFluent(_108,end(withinArea(_108,nearCoast)=true),_78),
     _136=<_78,
     _78<_142.

terminatedAt(movingSpeed(_108)=_84, _160, _78, _166) :-
     happensAtIE(velocity(_108,_114,_116,_118),_78),_160=<_78,_78<_166,
     thresholds(movingMin,_130),
     \+inRange(_114,_130,inf).

terminatedAt(movingSpeed(_108)=_84, _134, _78, _140) :-
     happensAtProcessedSimpleFluent(_108,start(gap(_108)=_118),_78),
     _134=<_78,
     _78<_140.

terminatedAt(drifting(_108)=true, _168, _78, _174) :-
     happensAtIE(velocity(_108,_114,_116,_118),_78),_168=<_78,_78<_174,
     absoluteAngleDiff(_116,_118,_132),
     thresholds(adriftAngThr,_138),
     _132=<_138.

terminatedAt(drifting(_108)=true, _136, _78, _142) :-
     happensAtIE(velocity(_108,_114,_116,511.0),_78),
     _136=<_78,
     _78<_142.

terminatedAt(drifting(_108)=true, _134, _78, _140) :-
     happensAtProcessedSDFluent(_108,end(underWay(_108)=true),_78),
     _134=<_78,
     _78<_140.

terminatedAt(tuggingSpeed(_108)=true, _172, _78, _178) :-
     happensAtIE(velocity(_108,_114,_116,_118),_78),_172=<_78,_78<_178,
     thresholds(tuggingMin,_130),
     thresholds(tuggingMax,_136),
     \+inRange(_114,_130,_136).

terminatedAt(tuggingSpeed(_108)=true, _134, _78, _140) :-
     happensAtProcessedSimpleFluent(_108,start(gap(_108)=_118),_78),
     _134=<_78,
     _78<_140.

terminatedAt(trawlSpeed(_108)=true, _172, _78, _178) :-
     happensAtIE(velocity(_108,_114,_116,_118),_78),_172=<_78,_78<_178,
     thresholds(trawlspeedMin,_130),
     thresholds(trawlspeedMax,_136),
     \+inRange(_114,_130,_136).

terminatedAt(trawlSpeed(_108)=true, _134, _78, _140) :-
     happensAtProcessedSimpleFluent(_108,start(gap(_108)=_118),_78),
     _134=<_78,
     _78<_140.

terminatedAt(trawlSpeed(_108)=true, _136, _78, _142) :-
     happensAtProcessedSimpleFluent(_108,end(withinArea(_108,fishing)=true),_78),
     _136=<_78,
     _78<_142.

terminatedAt(trawlingMovement(_108)=true, _136, _78, _142) :-
     happensAtProcessedSimpleFluent(_108,end(withinArea(_108,fishing)=true),_78),
     _136=<_78,
     _78<_142.

terminatedAt(sarSpeed(_108)=true, _156, _78, _162) :-
     happensAtIE(velocity(_108,_114,_116,_118),_78),_156=<_78,_78<_162,
     thresholds(sarMinSpeed,_130),
     inRange(_114,0,_130).

terminatedAt(sarSpeed(_108)=true, _134, _78, _140) :-
     happensAtProcessedSimpleFluent(_108,start(gap(_108)=_118),_78),
     _134=<_78,
     _78<_140.

terminatedAt(sarMovement(_108)=true, _134, _78, _140) :-
     happensAtProcessedSimpleFluent(_108,start(gap(_108)=_118),_78),
     _134=<_78,
     _78<_140.

holdsForSDFluent(underWay(_108)=true,_78) :-
     holdsForProcessedSimpleFluent(_108,movingSpeed(_108)=below,_124),
     holdsForProcessedSimpleFluent(_108,movingSpeed(_108)=normal,_140),
     holdsForProcessedSimpleFluent(_108,movingSpeed(_108)=above,_156),
     union_all([_124,_140,_156],_78).

holdsForSDFluent(anchoredOrMoored(_108)=true,_78) :-
     holdsForProcessedSimpleFluent(_108,stopped(_108)=farFromPorts,_124),
     holdsForProcessedSimpleFluent(_108,withinArea(_108,anchorage)=true,_142),
     intersect_all([_124,_142],_160),
     holdsForProcessedSimpleFluent(_108,stopped(_108)=nearPorts,_176),
     union_all([_160,_176],_194),
     thresholds(aOrMTime,_200),
     intDurGreater(_194,_200,_78).

holdsForSDFluent(tugging(_108,_110)=true,_78) :-
     holdsForProcessedIE(_108,proximity(_108,_110)=true,_128),
     oneIsTug(_108,_110),
     \+oneIsPilot(_108,_110),
     \+twoAreTugs(_108,_110),
     holdsForProcessedSimpleFluent(_108,tuggingSpeed(_108)=true,_170),
     holdsForProcessedSimpleFluent(_110,tuggingSpeed(_110)=true,_186),
     intersect_all([_128,_170,_186],_210),
     thresholds(tuggingTime,_216),
     intDurGreater(_210,_216,_78).

holdsForSDFluent(rendezVous(_108,_110)=true,_78) :-
     holdsForProcessedIE(_108,proximity(_108,_110)=true,_128),
     \+oneIsTug(_108,_110),
     \+oneIsPilot(_108,_110),
     holdsForProcessedSimpleFluent(_108,lowSpeed(_108)=true,_164),
     holdsForProcessedSimpleFluent(_110,lowSpeed(_110)=true,_180),
     holdsForProcessedSimpleFluent(_108,stopped(_108)=farFromPorts,_196),
     holdsForProcessedSimpleFluent(_110,stopped(_110)=farFromPorts,_212),
     union_all([_164,_196],_230),
     union_all([_180,_212],_248),
     intersect_all([_230,_248,_128],_272),
     _272\=[],
     holdsForProcessedSimpleFluent(_108,withinArea(_108,nearPorts)=true,_296),
     holdsForProcessedSimpleFluent(_110,withinArea(_110,nearPorts)=true,_314),
     holdsForProcessedSimpleFluent(_108,withinArea(_108,nearCoast)=true,_332),
     holdsForProcessedSimpleFluent(_110,withinArea(_110,nearCoast)=true,_350),
     relative_complement_all(_272,[_296,_314,_332,_350],_382),
     thresholds(rendezvousTime,_388),
     intDurGreater(_382,_388,_78).

holdsForSDFluent(trawling(_108)=true,_78) :-
     holdsForProcessedSimpleFluent(_108,trawlSpeed(_108)=true,_124),
     holdsForProcessedSimpleFluent(_108,trawlingMovement(_108)=true,_140),
     intersect_all([_124,_140],_158),
     thresholds(trawlingTime,_164),
     intDurGreater(_158,_164,_78).

holdsForSDFluent(inSAR(_108)=true,_78) :-
     holdsForProcessedSimpleFluent(_108,sarSpeed(_108)=true,_124),
     holdsForProcessedSimpleFluent(_108,sarMovement(_108)=true,_140),
     intersect_all([_124,_140],_158),
     intDurGreater(_158,3600,_78).

holdsForSDFluent(loitering(_108)=true,_78) :-
     holdsForProcessedSimpleFluent(_108,lowSpeed(_108)=true,_124),
     holdsForProcessedSimpleFluent(_108,stopped(_108)=farFromPorts,_140),
     union_all([_124,_140],_158),
     holdsForProcessedSimpleFluent(_108,withinArea(_108,nearCoast)=true,_176),
     holdsForProcessedSDFluent(_108,anchoredOrMoored(_108)=true,_192),
     relative_complement_all(_158,[_176,_192],_212),
     thresholds(loiteringTime,_218),
     intDurGreater(_212,_218,_78).

holdsForSDFluent(pilotOps(_108,_110)=true,_78) :-
     holdsForProcessedIE(_108,proximity(_108,_110)=true,_128),
     oneIsPilot(_108,_110),
     holdsForProcessedSimpleFluent(_108,lowSpeed(_108)=true,_150),
     holdsForProcessedSimpleFluent(_110,lowSpeed(_110)=true,_166),
     holdsForProcessedSimpleFluent(_108,stopped(_108)=farFromPorts,_182),
     holdsForProcessedSimpleFluent(_110,stopped(_110)=farFromPorts,_198),
     union_all([_150,_182],_216),
     union_all([_166,_198],_234),
     intersect_all([_216,_234,_128],_258),
     _258\=[],
     holdsForProcessedSimpleFluent(_108,withinArea(_108,nearCoast)=true,_282),
     holdsForProcessedSimpleFluent(_110,withinArea(_110,nearCoast)=true,_300),
     relative_complement_all(_258,[_282,_300],_78).

fi(trawlingMovement(_118)=true,trawlingMovement(_118)=false,_80):-
     thresholds(trawlingCrs,_80),
     grounding(trawlingMovement(_118)=true),
     grounding(trawlingMovement(_118)=false).

fi(sarMovement(_112)=true,sarMovement(_112)=false,1800):-
     grounding(sarMovement(_112)=true),
     grounding(sarMovement(_112)=false).

collectIntervals2(_82, proximity(_82,_84)=true) :-
     vpair(_82,_84).

needsGrounding(_296,_298,_300) :- 
     fail.

grounding(change_in_speed_start(_478)) :- 
     vessel(_478).

grounding(change_in_speed_end(_478)) :- 
     vessel(_478).

grounding(change_in_heading(_478)) :- 
     vessel(_478).

grounding(stop_start(_478)) :- 
     vessel(_478).

grounding(stop_end(_478)) :- 
     vessel(_478).

grounding(slow_motion_start(_478)) :- 
     vessel(_478).

grounding(slow_motion_end(_478)) :- 
     vessel(_478).

grounding(gap_start(_478)) :- 
     vessel(_478).

grounding(gap_end(_478)) :- 
     vessel(_478).

grounding(entersArea(_478,_480)) :- 
     vessel(_478),areaType(_480).

grounding(leavesArea(_478,_480)) :- 
     vessel(_478),areaType(_480).

grounding(coord(_478,_480,_482)) :- 
     vessel(_478).

grounding(velocity(_478,_480,_482,_484)) :- 
     vessel(_478).

grounding(proximity(_484,_486)=true) :- 
     vpair(_484,_486).

grounding(gap(_484)=_480) :- 
     vessel(_484),portStatus(_480).

grounding(stopped(_484)=_480) :- 
     vessel(_484),portStatus(_480).

grounding(lowSpeed(_484)=true) :- 
     vessel(_484).

grounding(changingSpeed(_484)=true) :- 
     vessel(_484).

grounding(withinArea(_484,_486)=true) :- 
     vessel(_484),areaType(_486).

grounding(underWay(_484)=true) :- 
     vessel(_484).

grounding(sarSpeed(_484)=true) :- 
     vessel(_484),vesselType(_484,sar).

grounding(sarMovement(_484)=true) :- 
     vessel(_484),vesselType(_484,sar).

grounding(sarMovement(_484)=false) :- 
     vessel(_484),vesselType(_484,sar).

grounding(inSAR(_484)=true) :- 
     vessel(_484).

grounding(highSpeedNearCoast(_484)=true) :- 
     vessel(_484).

grounding(drifting(_484)=true) :- 
     vessel(_484).

grounding(anchoredOrMoored(_484)=true) :- 
     vessel(_484).

grounding(trawlSpeed(_484)=true) :- 
     vessel(_484),vesselType(_484,fishing).

grounding(movingSpeed(_484)=_480) :- 
     vessel(_484),movingStatus(_480).

grounding(pilotOps(_484,_486)=true) :- 
     vpair(_484,_486).

grounding(tuggingSpeed(_484)=true) :- 
     vessel(_484).

grounding(tugging(_484,_486)=true) :- 
     vpair(_484,_486).

grounding(rendezVous(_484,_486)=true) :- 
     vpair(_484,_486).

grounding(trawlingMovement(_484)=true) :- 
     vessel(_484),vesselType(_484,fishing).

grounding(trawlingMovement(_484)=false) :- 
     vessel(_484),vesselType(_484,fishing).

grounding(trawling(_484)=true) :- 
     vessel(_484).

grounding(loitering(_484)=true) :- 
     vessel(_484).

p(trawlingMovement(_478)=true).

p(sarMovement(_478)=true).

inputEntity(entersArea(_132,_134)).
inputEntity(gap_start(_132)).
inputEntity(stop_start(_132)).
inputEntity(slow_motion_start(_132)).
inputEntity(change_in_speed_start(_132)).
inputEntity(velocity(_132,_134,_136,_138)).
inputEntity(change_in_heading(_132)).
inputEntity(leavesArea(_132,_134)).
inputEntity(gap_end(_132)).
inputEntity(stop_end(_132)).
inputEntity(slow_motion_end(_132)).
inputEntity(change_in_speed_end(_132)).
inputEntity(proximity(_138,_140)=true).
inputEntity(coord(_132,_134,_136)).

outputEntity(withinArea(_278,_280)=true).
outputEntity(gap(_278)=nearPorts).
outputEntity(gap(_278)=farFromPorts).
outputEntity(stopped(_278)=nearPorts).
outputEntity(stopped(_278)=farFromPorts).
outputEntity(lowSpeed(_278)=true).
outputEntity(changingSpeed(_278)=true).
outputEntity(highSpeedNearCoast(_278)=true).
outputEntity(movingSpeed(_278)=below).
outputEntity(movingSpeed(_278)=normal).
outputEntity(movingSpeed(_278)=above).
outputEntity(drifting(_278)=true).
outputEntity(tuggingSpeed(_278)=true).
outputEntity(trawlSpeed(_278)=true).
outputEntity(trawlingMovement(_278)=true).
outputEntity(sarSpeed(_278)=true).
outputEntity(sarMovement(_278)=true).
outputEntity(trawlingMovement(_278)=false).
outputEntity(sarMovement(_278)=false).
outputEntity(underWay(_278)=true).
outputEntity(anchoredOrMoored(_278)=true).
outputEntity(tugging(_278,_280)=true).
outputEntity(rendezVous(_278,_280)=true).
outputEntity(trawling(_278)=true).
outputEntity(inSAR(_278)=true).
outputEntity(loitering(_278)=true).
outputEntity(pilotOps(_278,_280)=true).

event(entersArea(_490,_492)).
event(gap_start(_490)).
event(stop_start(_490)).
event(slow_motion_start(_490)).
event(change_in_speed_start(_490)).
event(velocity(_490,_492,_494,_496)).
event(change_in_heading(_490)).
event(leavesArea(_490,_492)).
event(gap_end(_490)).
event(stop_end(_490)).
event(slow_motion_end(_490)).
event(change_in_speed_end(_490)).
event(coord(_490,_492,_494)).

simpleFluent(withinArea(_630,_632)=true).
simpleFluent(gap(_630)=nearPorts).
simpleFluent(gap(_630)=farFromPorts).
simpleFluent(stopped(_630)=nearPorts).
simpleFluent(stopped(_630)=farFromPorts).
simpleFluent(lowSpeed(_630)=true).
simpleFluent(changingSpeed(_630)=true).
simpleFluent(highSpeedNearCoast(_630)=true).
simpleFluent(movingSpeed(_630)=below).
simpleFluent(movingSpeed(_630)=normal).
simpleFluent(movingSpeed(_630)=above).
simpleFluent(drifting(_630)=true).
simpleFluent(tuggingSpeed(_630)=true).
simpleFluent(trawlSpeed(_630)=true).
simpleFluent(trawlingMovement(_630)=true).
simpleFluent(sarSpeed(_630)=true).
simpleFluent(sarMovement(_630)=true).
simpleFluent(trawlingMovement(_630)=false).
simpleFluent(sarMovement(_630)=false).


sDFluent(underWay(_856)=true).
sDFluent(anchoredOrMoored(_856)=true).
sDFluent(tugging(_856,_858)=true).
sDFluent(rendezVous(_856,_858)=true).
sDFluent(trawling(_856)=true).
sDFluent(inSAR(_856)=true).
sDFluent(loitering(_856)=true).
sDFluent(pilotOps(_856,_858)=true).
sDFluent(proximity(_856,_858)=true).

index(entersArea(_912,_966),_912).
index(gap_start(_912),_912).
index(stop_start(_912),_912).
index(slow_motion_start(_912),_912).
index(change_in_speed_start(_912),_912).
index(velocity(_912,_966,_968,_970),_912).
index(change_in_heading(_912),_912).
index(leavesArea(_912,_966),_912).
index(gap_end(_912),_912).
index(stop_end(_912),_912).
index(slow_motion_end(_912),_912).
index(change_in_speed_end(_912),_912).
index(coord(_912,_966,_968),_912).
index(withinArea(_912,_972)=true,_912).
index(gap(_912)=nearPorts,_912).
index(gap(_912)=farFromPorts,_912).
index(stopped(_912)=nearPorts,_912).
index(stopped(_912)=farFromPorts,_912).
index(lowSpeed(_912)=true,_912).
index(changingSpeed(_912)=true,_912).
index(highSpeedNearCoast(_912)=true,_912).
index(movingSpeed(_912)=below,_912).
index(movingSpeed(_912)=normal,_912).
index(movingSpeed(_912)=above,_912).
index(drifting(_912)=true,_912).
index(tuggingSpeed(_912)=true,_912).
index(trawlSpeed(_912)=true,_912).
index(trawlingMovement(_912)=true,_912).
index(sarSpeed(_912)=true,_912).
index(sarMovement(_912)=true,_912).
index(trawlingMovement(_912)=false,_912).
index(sarMovement(_912)=false,_912).
index(underWay(_912)=true,_912).
index(anchoredOrMoored(_912)=true,_912).
index(tugging(_912,_972)=true,_912).
index(rendezVous(_912,_972)=true,_912).
index(trawling(_912)=true,_912).
index(inSAR(_912)=true,_912).
index(loitering(_912)=true,_912).
index(pilotOps(_912,_972)=true,_912).
index(proximity(_912,_972)=true,_912).


cachingOrder2(_1392, withinArea(_1392,_1394)=true) :- % level in dependency graph: 1, processing order in component: 1
     vessel(_1392),areaType(_1394).

cachingOrder2(_1620, gap(_1620)=farFromPorts) :- % level in dependency graph: 2, processing order in component: 1
     vessel(_1620),portStatus(farFromPorts).

cachingOrder2(_1636, gap(_1636)=nearPorts) :- % level in dependency graph: 2, processing order in component: 2
     vessel(_1636),portStatus(nearPorts).

cachingOrder2(_1598, highSpeedNearCoast(_1598)=true) :- % level in dependency graph: 2, processing order in component: 1
     vessel(_1598).

cachingOrder2(_1560, trawlingMovement(_1560)=true) :- % level in dependency graph: 2, processing order in component: 1
     vessel(_1560),vesselType(_1560,fishing).

cachingOrder2(_1560, trawlingMovement(_1560)=false) :- % level in dependency graph: 2, processing order in component: 2
     vessel(_1560),vesselType(_1560,fishing).

cachingOrder2(_2264, stopped(_2264)=farFromPorts) :- % level in dependency graph: 3, processing order in component: 1
     vessel(_2264),portStatus(farFromPorts).

cachingOrder2(_2280, stopped(_2280)=nearPorts) :- % level in dependency graph: 3, processing order in component: 2
     vessel(_2280),portStatus(nearPorts).

cachingOrder2(_2242, lowSpeed(_2242)=true) :- % level in dependency graph: 3, processing order in component: 1
     vessel(_2242).

cachingOrder2(_2220, changingSpeed(_2220)=true) :- % level in dependency graph: 3, processing order in component: 1
     vessel(_2220).

cachingOrder2(_2166, movingSpeed(_2166)=above) :- % level in dependency graph: 3, processing order in component: 1
     vessel(_2166),movingStatus(above).

cachingOrder2(_2182, movingSpeed(_2182)=normal) :- % level in dependency graph: 3, processing order in component: 2
     vessel(_2182),movingStatus(normal).

cachingOrder2(_2198, movingSpeed(_2198)=below) :- % level in dependency graph: 3, processing order in component: 3
     vessel(_2198),movingStatus(below).

cachingOrder2(_2144, tuggingSpeed(_2144)=true) :- % level in dependency graph: 3, processing order in component: 1
     vessel(_2144).

cachingOrder2(_2122, trawlSpeed(_2122)=true) :- % level in dependency graph: 3, processing order in component: 1
     vessel(_2122),vesselType(_2122,fishing).

cachingOrder2(_2100, sarSpeed(_2100)=true) :- % level in dependency graph: 3, processing order in component: 1
     vessel(_2100),vesselType(_2100,sar).

cachingOrder2(_3262, sarMovement(_3262)=true) :- % level in dependency graph: 4, processing order in component: 1
     vessel(_3262),vesselType(_3262,sar).

cachingOrder2(_3262, sarMovement(_3262)=false) :- % level in dependency graph: 4, processing order in component: 2
     vessel(_3262),vesselType(_3262,sar).

cachingOrder2(_3240, underWay(_3240)=true) :- % level in dependency graph: 4, processing order in component: 1
     vessel(_3240).

cachingOrder2(_3218, anchoredOrMoored(_3218)=true) :- % level in dependency graph: 4, processing order in component: 1
     vessel(_3218).

cachingOrder2(_3194, tugging(_3194,_3196)=true) :- % level in dependency graph: 4, processing order in component: 1
     vpair(_3194,_3196).

cachingOrder2(_3170, rendezVous(_3170,_3172)=true) :- % level in dependency graph: 4, processing order in component: 1
     vpair(_3170,_3172).

cachingOrder2(_3148, trawling(_3148)=true) :- % level in dependency graph: 4, processing order in component: 1
     vessel(_3148).

cachingOrder2(_3124, pilotOps(_3124,_3126)=true) :- % level in dependency graph: 4, processing order in component: 1
     vpair(_3124,_3126).

cachingOrder2(_4030, drifting(_4030)=true) :- % level in dependency graph: 5, processing order in component: 1
     vessel(_4030).

cachingOrder2(_4008, inSAR(_4008)=true) :- % level in dependency graph: 5, processing order in component: 1
     vessel(_4008).

cachingOrder2(_3986, loitering(_3986)=true) :- % level in dependency graph: 5, processing order in component: 1
     vessel(_3986).

collectGrounds([entersArea(_678,_692), gap_start(_678), stop_start(_678), slow_motion_start(_678), change_in_speed_start(_678), velocity(_678,_692,_694,_696), change_in_heading(_678), leavesArea(_678,_692), gap_end(_678), stop_end(_678), slow_motion_end(_678), change_in_speed_end(_678), coord(_678,_692,_694)],vessel(_678)).

collectGrounds([proximity(_666,_668)=true],vpair(_666,_668)).

dgrounded(withinArea(_1754,_1756)=true, vessel(_1754)).
dgrounded(gap(_1712)=nearPorts, vessel(_1712)).
dgrounded(gap(_1670)=farFromPorts, vessel(_1670)).
dgrounded(stopped(_1628)=nearPorts, vessel(_1628)).
dgrounded(stopped(_1586)=farFromPorts, vessel(_1586)).
dgrounded(lowSpeed(_1554)=true, vessel(_1554)).
dgrounded(changingSpeed(_1522)=true, vessel(_1522)).
dgrounded(highSpeedNearCoast(_1490)=true, vessel(_1490)).
dgrounded(movingSpeed(_1448)=below, vessel(_1448)).
dgrounded(movingSpeed(_1406)=normal, vessel(_1406)).
dgrounded(movingSpeed(_1364)=above, vessel(_1364)).
dgrounded(drifting(_1332)=true, vessel(_1332)).
dgrounded(tuggingSpeed(_1300)=true, vessel(_1300)).
dgrounded(trawlSpeed(_1256)=true, vessel(_1256)).
dgrounded(trawlingMovement(_1212)=true, vessel(_1212)).
dgrounded(sarSpeed(_1168)=true, vessel(_1168)).
dgrounded(sarMovement(_1124)=true, vessel(_1124)).
dgrounded(trawlingMovement(_1080)=false, vessel(_1080)).
dgrounded(sarMovement(_1036)=false, vessel(_1036)).
dgrounded(underWay(_1004)=true, vessel(_1004)).
dgrounded(anchoredOrMoored(_972)=true, vessel(_972)).
dgrounded(tugging(_936,_938)=true, vpair(_936,_938)).
dgrounded(rendezVous(_900,_902)=true, vpair(_900,_902)).
dgrounded(trawling(_868)=true, vessel(_868)).
dgrounded(inSAR(_836)=true, vessel(_836)).
dgrounded(loitering(_804)=true, vessel(_804)).
dgrounded(pilotOps(_768,_770)=true, vpair(_768,_770)).
