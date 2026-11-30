# Settlement foundations: Rome II research for Antiquity

Researched 16 November 2026. Scope: the mature, unmodded Rome II settlement
system, principally Emperor Edition / the post-Patch-15 building overhaul.
This is research and an implementation specification, not a claim that the
settlement foundation below has already replaced Antiquity's current prototype.

## The central finding

Each settlement needs its own **main settlement chain**. It is part of the
settlement's identity and progression, separate from a farm, temple or workshop.
Rome II then varies that chain by administrative role, cultural building set,
specialization and local resources. A single `major` boolean plus three generic
hub upgrades cannot represent it.

The strongest concrete example is the name **Civil Colonia**. Rome II uses it for
`rome_city_civil_2` and also `rome_town_civil_4`: different tiers in different
chains. We must not derive size or capacity from a displayed name such as colony.
[Capital Civil Colonia](https://r2encv2.totalwar.com/en/building/rome_city_civil_2rom_Roman/),
[minor Civil Colonia](https://r2encv2.totalwar.com/en/building/rome_town_civil_4rom_Roman/).

## What Rome II actually separates

| Layer | Verified behavior | Meaning for Antiquity |
|---|---|---|
| Administrative role | A province has up to four regions; its capital is the major walled settlement, with the others minor and normally unwalled. | Store region/province role independently of urban size. A metropolis label does not make a town the provincial capital. |
| Core chain and tier | Provincial-capital and minor-settlement chains are distinct building families. | A required main slot contains an explicit node with a tier and valid successors. |
| Branch | Main chains can branch into economic or security roles. | Choosing the city's direction should change effects, unlocks and physical core composition. |
| Regional resources | Resource settlements have dedicated chains, including grain. | A grain-resource town core and a separately purchased farm are different things. |
| Expansion | Provincial surplus is spent to open additional building slots. | Track unlocked plots separately from the main-building tier. |
| Availability | Buildings have cultural/faction availability, resource and research requirements. | Resolve options from rules, not Roman names hardcoded into every city. |
| Infrastructure | Coastal settlements have port chains; not every site has the same context. | Port access and the harbor plot are contextual properties. |

Sources: [official regions manual](https://r2encv2.totalwar.com/en/manual/single-player/0044_enc_page_campaign_play_province_regions/index.html),
[building catalog](https://r2encv2.totalwar.com/en/buildings/index.html),
[Creative Assembly's province tutorial](https://academy.totalwar.com/category/total-war-rome-ii/).
The tutorial explicitly distinguishes spending surplus on slots from upgrading
existing buildings. Treat these as two development actions, even if future
Antiquity rules make some slot unlocks require a particular core tier.

## Concrete Roman chains

The following graph describes the main capital progression in the post-overhaul
system. The official patch notes explicitly confirm the tier-two civic/garrison
split; individual encyclopedia entries confirm the names and distinct effects.

```mermaid
flowchart LR
  A[City - I] --> B[Civil Colonia - II]
  B --> C[Civil Municipium - III]
  C --> D[Civil Urbs - IV]
  A --> E[Garrison Colonia - II]
  E --> F[Garrison Municipium - III]
  F --> G[Garrison Urbs - IV]
```

[Official building overhaul](https://wiki.totalwar.com/w/Total_War_ROME_II:_Patch_15.html),
[City](https://r2encv2.totalwar.com/en/building/rome_city_1rom_Roman/),
[Civil Municipium](https://r2encv2.totalwar.com/en/building/rome_city_civil_3rom_Roman/),
[Civil Urbs](https://r2encv2.totalwar.com/en/building/rome_city_civil_4rom_Roman/),
[Garrison Colonia](https://r2encv2.totalwar.com/en/building/rome_city_garrison_2rom_Roman/),
[Garrison Urbs](https://r2encv2.totalwar.com/en/building/rome_city_garrison_4rom_Roman/).
The intermediate Garrison Municipium page was not retrievable in this pass;
its numeric effects are not asserted here.

These are meaningful alternatives. Civil Colonia provides Latin cultural
influence, stronger growth and higher broad wealth bonuses; Garrison Colonia
provides public order and has a lower construction cost. Both consume food.
The main chain contributes to the defensive/economic role of a settlement,
rather than simply changing its title.
[Civil effects](https://r2encv2.totalwar.com/en/building/rome_city_civil_2rom_Roman/),
[garrison effects](https://r2encv2.totalwar.com/en/building/rome_city_garrison_2rom_Roman/).

For **non-resource minor settlements**, the Roman core branches at tier two into
civic, market and farming lines. At higher tiers the confirmed names include
Civil Town / Civil Colonia, Farming Town / Farming Colonia, and Market Colonia.
The dedicated grain-resource core is instead labeled **Colonia (Grain Estate)**
at its fourth tier. That resource node produces food, while the generic Farming
Colonia shown in the encyclopedia consumes food and boosts agricultural wealth.
These similarly named choices are not interchangeable.
[Overhaul branches](https://wiki.totalwar.com/w/Total_War_ROME_II:_Patch_15.html),
[Civil Town](https://r2encv2.totalwar.com/en/building/rome_town_civil_3rom_Roman/),
[Farming Town](https://r2encv2.totalwar.com/en/building/rome_town_farm_3rom_Roman/),
[Farming Colonia](https://r2encv2.totalwar.com/en/building/rome_town_farm_4rom_Roman/),
[Market Colonia](https://r2encv2.totalwar.com/en/building/rome_town_trade_4rom_Roman/),
[grain-resource core](https://r2encv2.totalwar.com/en/building/rome_grain_4rom_Roman/).

## Faction and culture determine the available grammar

The Hellenistic **Polis** and **Metropolis** entries list Greek factions,
Hellenistic kingdoms and Carthage as users. Therefore it would be inaccurate to
say every faction gets an entirely unique main chain: several share one, while
others use different branches or exceptions.
[Polis availability](https://r2encv2.totalwar.com/en/building/greek_city_2rom_Hellenistic/),
[Metropolis availability](https://r2encv2.totalwar.com/en/building/greek_city_4rom_Hellenistic/).

The same overhaul gives Eastern capitals royal/satrap branches and changes
barbarian capital branching at tier four. The branch shape is not universal.
Rome also has a separate special-region effect, alongside other notable cities.
Consequently **national capital**, **provincial capital**, **famous city bonus**
and **core-chain tier** should be independent concepts.
[Official overhaul and special regions](https://wiki.totalwar.com/w/Total_War_ROME_II:_Patch_15.html).

I did not verify **Allied Polis** as a named main-chain node in the official
unmodded entries checked. It may be a remembered term, a mod or another campaign.
We can support allied poleis in Antiquity, but should describe that as our
political-status design unless a specific Rome II node is established. An
alliance must not silently become a building upgrade or settlement-size tier.

Version matters: the official catalog exposes both old and new building data;
Patch 15 says its overhaul required new campaigns. DLCs also alter the rules.
This research does not merge old Roman Colonia data, post-overhaul branches,
Rise of the Republic and modded trees into one supposed vanilla system.
[Old/new catalog](https://r2encv2.totalwar.com/en/buildings/index.html),
[overhaul compatibility](https://wiki.totalwar.com/w/Total_War_ROME_II:_Patch_15.html).

## The repository's current gap

`settlement_building_model.gd` currently reserves slot zero for the settlement
family, but it has only `hub_1 -> hub_2 -> hub_3`. The definitions assign all six
test settlements `roman_italic`, a `major` flag and that same main chain.
Availability currently equates the building's culture with that definition's
culture. The local development model has no separate political status or
controller-based main-chain resolver. It must not become the authority for
historical ownership simply because it provides the building UI.

The existing main-slot reservation, graph edges, transactions, saves, plot
anchors and display adapter are useful. The missing layer belongs above them:
which core graph applies to this settlement, who may change it, and what a
completed core node means for the whole settlement.

## Proposed Antiquity foundation

The following is a design recommendation, not verified Rome II internal schema:

```text
SettlementIdentity
    settlement_id
    province_id / administrative_role
    owner_faction_id / controller_faction_id
    political_status_id            # allied polis, colony, subject community...
    local_culture_id / graphical_culture_id
    settlement_class_id            # minor or city; capacity policy 4 or 8
    capital_flags                  # faction/province roles
    evidenced_resources[] / coastal

SettlementDevelopment
    core_node_id                   # explicit branch + tier via definition
    unlocked_plot_ids[]
    buildings_by_plot / construction / damage

SettlementCoreDefinition
    id / localized_name / tier / successors[]
    eligible_roles[] / classes[]
    faction_set / allowed_statuses[]
    technology / resource / date requirements
    effects / garrison / unlocks
    visual_core_profile_id
```

Keep culture-based shared sets with faction overrides. Resolve eligibility from
the authoritative campaign state, then require explicit transitions. A change
of controller must not instantly change local architectural culture, legal
status or completed buildings. Define retention/conversion rules explicitly.
Rome II's official patches confirm building conversion is a distinct operation,
including research restrictions; they do not justify making these all one field.
[Conversion restrictions](https://wiki.totalwar.com/w/Total_War_ROME_II:_Patch_3.html).

For our **278 BCE** start, the exact colonia/municipium/polis statuses, dates and
rights need a separate historical source pass before assignment to individual
sites. Rome II's progression is a game abstraction, not sufficient evidence for
Rome, Capua or an allied Greek city's legal position in 278 BCE.

The user's **four minor / eight city plots** remain our capacity rule. Do not
claim those numbers are copied from Rome II. Core tier governs baseline urban
composition and unlock rules; provincial surplus governs expansion; political
status governs rights/obligations; ordinary buildings govern their districts.
A fully expanded minor colony does not automatically become a metropolis.

## Implementation order after this research

1. Introduce the explicit identity/core definitions and resolve one Roman minor
   and one Roman city graph against real campaign ownership, keeping save IDs.
2. Display class, core tier, branch, political status and controller separately
   in the settlement panel. Give disabled options a reason.
3. Replace the generic hub graph with reviewed, date-appropriate Roman choices.
   Validate Greek shared sets and faction overrides as data, before making art.
4. Make the completed core drive the town's base residential blocks, civic core,
   entrances and fortification policy. A core upgrade must alter the whole town
   silhouette, not add one small municipal building to an unchanged proxy town.
5. Place the current farm chain in one allocated economic plot. A farming town
   core may support it, but the core and farm keep separate IDs and effects.
6. Test branch eligibility, faction/status gates, expansion versus upgrading,
   conquest/conversion, save migration and visible layout changes.

The farm revision is implemented now. The broader foundation is deliberately
documented first, as requested; this report does not silently assign colony or
allied status to the current six test sites or rebuild their political rules.
