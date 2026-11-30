# Settlement building chains: research and implementation decision

Investigated 16 November 2026. Target: a playable building-choice system with
physical campaign-map districts, using Rome II as the principal reference.
This supersedes treating specialization weights as the main player interaction.

## Rome II: the player-facing system

A province groups regions, each with a settlement. Its major capital and minor
settlements differ in capacity and fortification. Growth contributes population
surplus for expansion. The useful abstraction is shared provincial development
supporting individual settlement choices, rather than one house per population
unit. We should keep geographic research records separate from mutable campaign
development. [Official province manual](https://r2encv2.totalwar.com/en/manual/single-player/0044_enc_page_campaign_play_province_regions/index.html),
[Emperor Edition manual](https://shared.fastly.steamstatic.com/store_item_assets/steam/apps/214950/manuals/RTW2EE_PC_MANUAL_EN.pdf?t=1689855991).

The encyclopedia organizes Roman options into settlement, port, military,
public, industrial, agricultural, sanitation and religious families. Farming
and livestock are alternatives; ports support fishing, commerce or naval
specialization. Availability depends on resources and research. Therefore a
slot must hold a specific building node, with explicit possible successors;
three generic level buttons cannot express the choice.
[Official buildings catalog](https://r2enc.totalwar.com/en/buildings/).

Construction has costs, time, a queue and cancellation. Existing buildings can
be demolished; damaged buildings can be repaired. Coastal infrastructure and
rural farming have different placement contexts. Slums are another development
condition. For Antiquity, transactions must reserve resources and retain the
old completed building while an upgrade is pending. Cancellation must not
erase the completed predecessor. [Official construction manual](https://r2encv2.totalwar.com/en/manual/single-player/0045_enc_page_campaign_play_province_construction/index.html).

Economic outputs belong to individual buildings, even within one family. A
category alone cannot determine all effects. Use explicit signed effects on
nodes, separate local totals from province totals, and label our numerical
values as prototype balance. Avoid granting every economic branch the same
benefits with a different picture. [Official wealth manual](https://r2encv2.totalwar.com/en/manual/single-player/0044a_enc_page_campaign_play_province_wealth/index.html).

CA designer Jack Lusted's April 2026 Jupiter discussion distinguishes past
Emperor Edition changes from proposed revisions. It identifies limited slots,
lost benefits between branches and global bonus stacking as design problems.
We should retain common benefits across specializations and differentiate the
additional outputs rather than silently deleting the purpose of an earlier
stage. This is design rationale, not evidence that every proposed Jupiter
change shipped. [Developer discussion](https://community.creative-assembly.com/total-war/total-war/forums/112-jupiter/threads/14002-jupiter-building-changes).

## Rome II: the display data

The extracted Assembly Kit schema contains building levels and upgrade edges,
chain-to-slot restrictions and cultural variants. Crucially, display IDs carry
a building-level reference plus sprawl/culture information. Display records
then resolve a model path with construction/destruction and siege/blockade
variants. Aqueduct and sprawl records are separate. That is direct evidence
for a display layer between gameplay building identity and campaign geometry.
It does not document the complete proprietary placement algorithm, every
building's exact silhouette, or a universal one-building/one-mesh rule.
[Extracted schema](https://bukowa.github.io/twr2docs/database/assemblykit/).

Our corresponding data flow is:

    province growth / treasury
      -> settlement unlocked slots
      -> completed building node + queued successor
      -> graphical-culture display definition
      -> stable district socket + authored scene composition
      -> cached near/regional representation

Keep ambient residential mass separate from these explicit building displays.
Use weighted specialization for secondary sprawl, not as a replacement for the
visible farm, workshop, sanctuary or harbor the player selected.

## Imperator: complementary lessons

Cicero's territory redesign separates rural settlements, cities and metropolises.
Rural building choices include resource-dependent specializations; cities and
metropolises are urban population centers. These are different territory roles,
not merely differently scaled city models. The diary is a development-era
description; its numerical examples are not treated as universal current rules.
[Paradox territory diary](https://store.steampowered.com/news/posts/?appids=859580&enddate=1566221901).

Paradox explicitly reduced visible urban centers to strengthen the distinction
between sparse land and growing cities. We should preserve a rural fringe and
recognizable urban core rather than distribute the same dense model everywhere.
[Paradox visual-development diary](https://store.steampowered.com/news/posts/?appgroupname=Imperator%3A+Rome&appids=859580&enddate=1572368458).

Great Wonders have an explicit design tool and a completed world-map object.
This supports direct landmark representation, but does not prove that every
ordinary Imperator building places a matching mesh. Do not attribute Rome II's
display schema to Imperator or invent an ordinary-building mapping.
[Paradox Great Wonders diary](https://store.steampowered.com/news/posts/?appgroupname=Imperator%3A+Rome&appids=859580&enddate=1613585796&feed=steam_community_announcements).

## Repository findings and decision

The repository's ordinary settlement panel still calls Buildings a future
system. The older development UI only changes levels of configured occupied
slots; empty slots cannot actually receive a chosen building. Its art and model
are opt-in. The newer visual slice normalizes culture/rank/weights but is also
opt-in and lacks approved production art. Neither is the requested player loop.

Implement the building system in the normal settlement panel and attach its
display adapter to the existing SettlementPopulation owner. Keep existing
terrain/coast loading and baseline settlements. Add explicit graph edges,
slot contexts, construction transactions, resource gates and serializable local
development state. No fabricated ownership or changes to historical starts.
Until a campaign turn/economy adapter exists, expose a clearly named development
turn, with prototype costs/growth, rather than pretend it advances the whole war.

Start with Roman/Italic records already covered by the visual test set. Families:
agriculture (grain/livestock), industry, religion, commerce, civic and coastal
ports (trade/naval). A distinct display definition is required for each choice;
upgrades should add facility organization and purpose, not scale one model.
Only valid harbor anchors may host port displays. Missing harbor validity must
disable construction with a reason rather than place a dock inland.

For actual authored art, investigate the existing licensed 0 A.D. source
evaluation and acquire compatible Roman facility meshes when necessary.
Wildfire Games' art is CC BY-SA 3.0: preserve source files, attribution and the
same license on derivatives. It is neither CA nor Paradox art. Imported assets
remain subject to period/material/LOD review and must not automatically pass
the earlier production manifest gate. [Upstream art license](https://raw.githubusercontent.com/0ad/0ad/master/binaries/data/mods/public/art/LICENSE.txt).

## Concrete acceptance examples

- Select an empty eligible Roman slot, choose agriculture, build it over turns,
  then choose grain or livestock. The branch replaces/adds its matching display.
- Choose industry instead: a workshop facility appears, not another farm model.
- Choose religion: a sanctuary district appears. Its upgrade changes composition.
- Queue an upgrade, cancel it, and retain the original structure and effects.
- Inland sites cannot build ports. A coastal site needs a validated shore socket.
- Locked slots need expansion. Duplicate/exclusive families cannot bypass capacity.
- Save/reload preserves completed buildings, queued work, treasury and growth.
- Normal game navigation reaches these controls without command-line opt-in.

Research limits: no installed proprietary game build was located through the
available Steam registry probe; this investigation uses official documentation,
developer commentary and published extracted schema. It does not claim direct
runtime inspection of Rome II or Imperator binaries.
