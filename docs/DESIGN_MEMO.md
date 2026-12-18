### Design Memo: System Design for a Maritime Search-and-Rescue Drone Fleet

**Author:** Christiane Lesesne<br>
**Date:** December 2026<br>
**Repository:** sar-uas-mbse (systems engineering baseline, rev C)

#### 1. Problem

When a vessel goes missing at sea, the first few hours decide whether survivors are found. This project designs TERN, a notional fleet of three autonomous drones that searches a 400 km² stretch of ocean and reports what it finds to a ground crew. The hard part is keeping the system safe and predictable when things go wrong. Radio links drop, GPS can be jammed, and wind changes how far a battery will carry the aircraft.

This repository holds the systems engineering side of that work. It starts from a Concept of Operations and works down through seven stakeholder needs, 24 system requirements, a SysML v2 architecture and two interface control documents. It ends with a traceability matrix that shows each requirement has been verified by a test in one of the two implementation repositories.

#### 2. Key decisions

I chose to model the system rather than just describe it. The architecture is written in SysML v2, which is a text-based modeling language. It divides the system into Mission Planning, Mission Autonomy, and Command and Control, and each requirement is allocated to the part responsible for it. Because the model is text, CI can validate it on every commit with the OMG reference implementation, and it can't drift out of date without someone noticing.

The requirements themselves live in a single YAML file that acts as the source of truth. A script generates the requirement and verification packages of the model from that file. Every requirement traces up to a stakeholder need and down to an automated test. When the planner and autonomy repos run their tests, their results flow back here and close out verification, so the current baseline shows all 24 requirements verified. A lint step also rejects vague wording that INCOSE guidance flags as untestable.

For safety, I set a rule that every hazard rated Hazardous or worse must be covered by requirements in at least two different subsystems. The tooling checks this automatically, so a single software fault can't take down the only line of defense. Finally, I froze rev B as a baseline and put every later change through a numbered change proposal, with an impact report showing what each change touches.

#### 3. Alternatives considered

The obvious alternative was to keep requirements in Word or Excel, which is quicker to start. I decided against it because nothing could check those files automatically, and gaps tend to surface only at design review, when they are expensive to fix. I also looked at working only in a graphical tool like Cameo, which is the industry norm. That has real advantages for reviews, but diagrams are hard to compare between versions or check in CI. A text model fit the version-controlled workflow I wanted, and it can still be imported into a graphical tool later.

On safety, a single layer of protection would have been simpler to build. Simulation showed why that wasn't enough. A geofence bug that appeared only in strong wind slipped past every scripted test, and it took a second safeguard in the planner to close the gap.

#### 4. What I tested and found

To check that the quality gates actually work, I added the word "quickly" to SYS-MA-002, the lost-link requirement. The trace checker immediately failed with `ambiguous term 'quickly'`, since there is no way to verify how fast "quickly" is. The model check reported that the generated SysML was out of date. Either failure would block the change from merging. I then ran the change-impact tool on the same requirement. It showed that SYS-MA-002 traces to stakeholder need STK-003, is satisfied by the contingency manager in the model, and mitigates HAZ-03, which covers unpredictable behavior after link loss. It also named the exact autonomy test that would need to be rerun.

The more interesting results came from integration. Two requirements that were each reasonable on their own turned out to conflict. The planner was allowed to send an aircraft beyond radio range, while the autonomy software was required to abandon the search after 30 seconds without a link. Taken together, one aircraft could never finish its assigned area. That finding and three others from simulation led to a formal revision from rev B to rev C through change proposals CP-001 to CP-004. One trade remains open. The planner's study showed that the 95 percent coverage requirement doesn't capture timeliness, because the baseline design finds only 56 percent of survivors within two hours. CP-005 proposes a time-to-detect requirement and is waiting on a stakeholder decision about the target.

#### 5. Next steps

The first priority would be closing CP-005 by agreeing on a time-to-detect target and writing it into the requirements. After that, I would import the model into a commercial tool such as Cameo for a formal design review, and extend the requirements to cover night search with thermal cameras.
