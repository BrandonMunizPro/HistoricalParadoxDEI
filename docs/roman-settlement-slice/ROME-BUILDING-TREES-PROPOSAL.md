# Rome: proposed settlement and building trees

Update: the user approved this structure for iterative implementation. The first
visual catalog is documented in [Roman visual catalog](ROMAN-VISUAL-CATALOG.md).
The original design discussion below is retained; individual names, perks,
historical admission and art details remain subject to iteration.

16 November 2026. Draft for review. Diagrams first; perks, numerical balance,
unit rosters and assets follow approval. No gameplay definitions or assets are
changed by this report. All node names below are proposed game labels, not a
claim that Rome II uses these exact trees or that every stage existed in 278 BCE.

## 1. Overall structure

```mermaid
flowchart TD
  R[Roman settlement] --> C[Required settlement core: one reserved slot]
  C --> M[Minor settlement: 4 total slots]
  C --> U[City: 8 total slots]
  R --> P[Other allocated building slots]
  P --> RE[Religion: deity-specific precincts]
  P --> SA[Sanitation: aqueduct and three branches]
  P --> MI[Military: recruitment and equipment]
  P --> IN[Industry: common crafts and regional resources]
  P --> CI[Civic life: education, entertainment and markets]
  P --> AG[Agriculture: existing grain chain and future branches]
  P --> PO[Coastal ports: reserved harbor where applicable]
  P --> V[Click slot: matching 3D composition and information]
```

Keep the agreed 4/8 capacity including the core and any harbor. These are our
capacity rules. The tree is the menu of possible choices across an empire;
one settlement cannot contain every branch. Expansion unlocks plots; upgrading
changes the selected plot's building. They remain separate operations.

## 2. Settlement foundations

```mermaid
flowchart LR
  M[Minor settlement core I] --> MC[Civic colony II]
  MC --> MC3[Civic colony III] --> MC4[Civic colony IV]
  M --> MF[Farming colony II]
  MF --> MF3[Farming colony III] --> MF4[Farming colony IV]
  M --> MW[Industrial colony II]
  MW --> MW3[Industrial colony III] --> MW4[Industrial colony IV]
  C[City core I] --> CF[Friend of Rome II]
  CF --> CF3[Friend of Rome III] --> CF4[Friend of Rome IV]
  C --> CM[Roman metropolis II]
  CM --> CM3[Roman metropolis III] --> CM4[Roman metropolis IV]
  C --> CD[Fortified city II]
  CD --> CD3[Fortified city III] --> CD4[Fortified city IV]
```

These are parallel specializations, not a ladder from friend to metropolis to
fortress. Repeated names with numerals are deliberate working labels; approve
the branch structure before naming every stage.

| Branch | Proposed identity; perks to design later | Visible development |
|---|---|---|
| Civic colony | Administration and community development | Organized streets, civic court, public space |
| Farming colony | Agricultural settlement and storage | Rural housing, working yards, storage fringe |
| Industrial colony | Crafts and production | Workshop streets, service yards, material storage |
| Friend of Rome | Local civic institutions with a Roman relationship | Local architecture, civic assembly space, restrained Roman additions |
| Roman metropolis | Dense urban and administrative development | Denser residential blocks and monumental civic core |
| Fortified city | Defensive and garrison development | Enclosures, gates, towers, protected service areas |

**Recommendation:** retain the requested Friend of Rome branch in the UI, but
store the diplomatic/legal relationship separately. Its construction requires
an eligible relationship; buying the building cannot create an alliance or
transfer ownership. A metropolis specialization also does not create a national
or provincial capital. Colony labels here are working design names, not automatic
historical legal assignments.

The completed core should alter the settlement's overall composition. A farming
core is distinct from a grain-farm slot; a fortified core is distinct from a
barracks. Converting a minor settlement to a city would be a separate reviewed
transition, not an automatic result of reaching IV.

## 3. Religion: one selectable chain per deity

```mermaid
flowchart LR
  R[Religion menu: choose deity] -.-> D[Deity-specific shrine I]
  D --> T[Temple II] --> P[Temple precinct III] --> S[Great sanctuary IV]
```

The menu is not a constructed node. Each deity gets its own I–IV chain, its own
dedication and eventually distinct effects and visual identifiers. There is no
shared shrine that changes deity for free when upgraded.

Proposed initial roster:

| Group | Dedicated chains to include in the design |
|---|---|
| Principal pantheon | Jupiter, Juno, Minerva, Mars, Venus, Neptune |
| Principal pantheon, continued | Apollo, Diana, Mercury, Ceres, Vulcan, Vesta |
| Additional cults | Janus, Saturn, Dis Pater, Liber/Bacchus, Fortuna, Aesculapius |

That is 18 proposed chains, with **72 potential tier compositions**. It covers
a substantial starting roster, not every Roman deity, epithet or local cult.
Further cults can be added as data after historical review. Dedication, admission
date and regional availability require a source pass before implementation.

Recommend allowing different deities in separate slots, with one precinct per
deity per settlement. Do not retain the current blanket one-religion-building
restriction. Four/eight-slot capacity makes choosing a cult a meaningful decision.
Small household shrines can remain ambient details without consuming slots.

Reuse foundations, roofs, walls and props where appropriate, while giving each
dedication identifiable altar arrangements, plan details and decoration. Vesta
and other distinctive traditions should not receive an identical rectangular
temple with only a different label. Statue/iconography review comes before art.

## 4. Sanitation: shared aqueduct base, three upgrade branches

```mermaid
flowchart LR
  A[Aqueduct I] --> F[Fountain II]
  F --> F3[Fountain court III] --> F4[Monumental fountain precinct IV]
  A --> L[Public latrines II]
  L --> L3[Latrines and drains III] --> L4[Integrated sanitation district IV]
  A --> W[Water tank II]
  W --> W3[Cistern complex III] --> W4[Reservoir and distribution works IV]
```

This follows the requested aqueduct-first structure. Each successor retains the
water-supply infrastructure; upgrading to a fountain must not erase the aqueduct.
Names describe increasing compositions, not a single mesh growing larger.

Recommend one developed sanitation slot per settlement initially, choosing one
of the three branches. Everyday fountains, drains or cisterns can still appear
as ambient details. If we later allow several sanitation slots, connect them to
one settlement water network rather than spawning three unrelated aqueducts.

The inspection scene can show an inlet and representative aqueduct segment.
World placement needs a plausible source and route; the inspection diorama
does not certify a working water connection. Do not force monumental arches
everywhere: buried channels and terrain-following supply are also valid forms.

## 5. Military

```mermaid
flowchart LR
  R[Recruitment menu] -.-> B[Provincial barracks I]
  B --> B2[Barracks II] --> B3[Barracks III] --> B4[Barracks IV]
  R -.-> A[Allied muster I]
  A --> A2[Allied camp II] --> A3[Allied recruitment centre III] --> A4[Allied headquarters IV]
  E[Equipment menu] -.-> AR[Armorer I]
  AR --> AR2[Armorer II] --> AR3[Armorer III] --> AR4[Armorer IV]
  E -.-> S[Siege workshop I]
  S --> S2[Siege workshop II] --> S3[Siege workshop III] --> S4[Siege workshop IV]
```

Recommend barracks versus allied recruitment as alternatives within the
recruitment family in a settlement. Armorer and siege works are separate
support families and may occupy other slots. Regional specialization can then
create recruitment cities and equipment-producing cities.

The allied branch expresses the requested non-citizen recruitment role.
**Allies and mercenaries should use separate eligibility rules:** allied recruits
depend on treaties, local communities and manpower; mercenary contracts depend
on an available pool and payment. A future contract action could appear in the
same panel, without turning every ally into a mercenary. "Allied cohorts" can be
a later display name if the date and military organization support it.

Unit rosters, manpower, equipment inputs and reforms remain undecided. A higher
tier does not automatically grant units from every culture or historical era.

## 6. Industry: useful everywhere, specialized where resources exist

```mermaid
flowchart TD
  I[Industry menu] -.-> C[Common crafts: no special deposit required]
  C -.-> M[Masonry I → II → III → IV]
  C -.-> S[Sculpture I → II → III → IV]
  C -.-> B[Brickmaking I → II → III → IV]
  I -.-> R[Regional-resource specialists]
  R -.-> G[Gold → goldsmith / jeweller I → II → III → IV]
  R -.-> SI[Silver → silversmith I → II → III → IV]
  R -.-> IR[Iron → ironworks I → II → III → IV]
  R -.-> L[Lead → leadworking I → II → III → IV]
  R -.-> BR[Copper + tin → bronze foundry I → II → III → IV]
```

The compressed I→IV labels above each mean four actual nodes and three upgrade
edges. They are independent chains, not four buildings constructed at once.
Use workshop, kiln, foundry and working district as visual language rather than
modern factories.

Recommend keeping masonry, sculpture and brickmaking available without a
special strategic deposit, as requested. They still need normal materials;
"no special deposit" does not mean production from nothing. Rare marble,
fine stone and clay can later provide specialist variants or advantages.

For the first version, require a matching **evidenced regional resource** for
resource specialists. Unknown resources remain unknown; no gold or iron is
inferred from a region name or terrain texture. Extraction and processing are
different responsibilities: a city jeweller does not create a gold mine beneath
the slot. Model bronze as an alloy supplied by copper and tin rather than a
natural bronze deposit. A later trade system may satisfy imported input access;
that is a separate unlock policy, not part of this first proposal.

Keep civilian ironworks distinct from military armorers: the former produces
material, the latter turns appropriate inputs into military equipment. Whether
either supplies a province or a trade network belongs to later system design.

## 7. Civic life, commerce and prestige

These use ordinary building slots. They are **not** alternative main settlement
cores, even though the menu can be called City centre / Civic life.

```mermaid
flowchart LR
  C[Civic life menu] -.-> F[Forum I → II → III → IV]
  C -.-> S[School I → II → III → IV]
  C -.-> L[Library I → II → III → IV]
  C -.-> G[Gymnasium I → II → III → IV]
  C -.-> E[Games ground I → II → III → IV]
  C -.-> T[Theatre I → II → III → IV]
  C -.-> W[Wine market I → II → III → IV]
  C -.-> I[Inn I → II → III → Prestige inn IV]
```

These are proposed separate chains, so a school and library may coexist if
capacity allows. Wine-market supply can eventually come from local production
or trade; it need not imply a vineyard under the city. Forums differ from the
core's ordinary civic streets and spaces by representing an explicitly developed
public district.

**Entertainment recommendation:** retain the requested coliseum idea as the
late monumental end of the games/amphitheatre family, with a separate unique
Colosseum landmark if the campaign reaches the appropriate era. Do not place
the actual Flavian Colosseum in 278 BCE or duplicate it in every city. Permanent
amphitheatres, public libraries, Roman gymnasia and monumental civic forms also
need date/local-culture review; diagrams reserve the design space, not opening
availability. Early games spaces and teaching spaces can have period-appropriate
forms without borrowing later imperial architecture.

## 8. Other existing families and slot pressure

Retain the revised grain I–IV chain. Add livestock, vineyards, orchards, fishing
and port specializations in their own review rather than silently replacing
the working farms. Coastal ports retain their shore requirement and reserved slot.

Examples of legal four/eight-slot layouts, not historical starting assignments:

| Minor inland: four slots | Coastal city: eight slots |
|---|---|
| Farming colony core | Roman metropolis core |
| Grain farm | Reserved trading harbor |
| Ceres precinct | Aqueduct → fountain branch |
| Common masonry workshop | Jupiter precinct |
| — | Provincial barracks |
| — | Armorer |
| — | Forum |
| — | Wine market |

This is why the full menu should be broad while individual settlements remain
specialized. The metropolis label does not exempt a city from its slot budget.
Potential family restrictions should be explicit: deity-specific religion,
one recruitment specialization, one sanitation specialization, one of each
individual industry chain, and separately permitted military support chains.

## 9. What the Rome II reference supports

The official catalog supports building slots and resource/technology conditions;
it is the reference for the graph-and-eligibility approach, not our full roster.
[Official building catalog](https://r2encv2.totalwar.com/en/buildings/).

Patch 15 separates Roman capital civic/garrison branches and minor farm/market/
civic branches. It also adds minor town-centre trade/theatre choices and changes
Roman industry to amphorae/goldsmith/mint. Those are reference patterns: our
industrial-colony and Friend of Rome choices are deliberate adaptations.
[Official Patch 15 notes](https://wiki.totalwar.com/w/Total_War_ROME_II:_Patch_15.html).

That overhaul also reduces religious chains and removes dedicated weapon/armor
upgrade chains in favor of iron-region upgrades while retaining siege engines.
Our full pantheon and four-tier armorer are therefore **our additions**, not an
exact description of post-overhaul Rome II. Old and new trees must not be mixed
and presented as one unchanged ruleset. [Same official overhaul](https://wiki.totalwar.com/w/Total_War_ROME_II:_Patch_15.html).

The current encyclopedia has Aqueduct and Auxiliary Camp entries. They support
the water/recruitment reference but do not establish our proposed branch names,
all tier edges or 278 BCE military organization. The auxiliary entry itself
discusses imperial service, illustrating the need for our own period checks.
[Aqueduct](https://r2encv2.totalwar.com/en/building/rome_water_1rom_Roman/),
[Auxiliary Camp](https://r2encv2.totalwar.com/en/building/rome_military_aux_2rom_Roman/).

The official archaeological park dates the Colosseum's inauguration to AD 80;
this is a later landmark rather than an opening Roman building.
[Parco archeologico del Colosseo, service charter](https://colosseo.it/sito/wp-content/uploads/2020/07/Carta-della-qualita-dei-servizi-Colosseo.pdf).

## 10. After structural approval

1. Confirm branches, deity roster and slot/exclusivity rules. Numerical perks
   can wait, but choose intended roles so every chain has a reason to exist.
2. Review historical names, cultural eligibility and date windows for 278 BCE
   and later development. Mark later nodes visibly rather than invent starts.
3. Define the graph as faction data: node IDs, tiers, successors, requirements,
   exclusion groups and display profiles. Keep politics and ownership authoritative
   elsewhere. Use the same template for the next faction, with its own content.
4. Plan distinct asset compositions for each tier and branch, with reusable
   architectural kits, construction states and distance representations. Many
   chains mean hundreds of possible compositions; shared modules make that viable.
5. First prove one core branch, one deity, the sanitation split, recruitment,
   one support workshop and one resource-gated industry in the slot inspector
   and world. Then expand the roster in reviewed batches.
6. Add family-specific inspection information when its underlying system exists:
   recruitment lists for barracks, inputs/outputs for industry, supply for water,
   dedication for temples and civic functions for public districts. Display
   unknown/unconnected values honestly; do not synthesize working economies.

Recommendation for this review: approve the branching structure first. Do not
commission every final asset or assign every city's political status from this
brainstorm alone. The diagrams provide the Roman template for the faction-by-
faction design process requested here.
