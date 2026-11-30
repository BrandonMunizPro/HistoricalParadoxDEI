# Roman building display sources

Authored art: **Wildfire Games and 0 A.D. contributors**,
[Wildfire Games](https://www.wildfiregames.com/),
[0 A.D. source repository](https://github.com/0ad/0ad).
License: [Creative Commons Attribution-Share Alike 3.0](https://creativecommons.org/licenses/by-sa/3.0/).
Original license: [source/LICENSE.txt](source/LICENSE.txt).
The original sources and all geometry/material derivatives in this directory
are distributed under CC BY-SA 3.0. This attribution accompanies those files.
It does not change the license of unrelated game code or assets.

`source/manifest.json` records the pinned upstream commit, file URLs and hashes.
The eight static Roman facility meshes retain authored topology, normals and UVs.
`convert-building-sources.mjs` applies scene transforms and axis conversion;
`building-art-bake.gd` converts to kilometre game units, indexes geometry and
generates tangents. No architectural primitives are generated. Source actors'
secondary props, particles, equipment and animated attachments are omitted.
In particular, later Roman equipment props listed by the blacksmith actor are
not adopted. Primary structures still require historical review.

Albedo and normal maps come from the corresponding upstream actor. Source
specular maps are retained but are not claimed as calibrated PBR roughness;
current roughness is a provisional constant. Player-color alpha is not used as
glass transparency. Source authoring coordinates map to gameplay metres; this
is not an archaeological dimensional reconstruction.

These are **licensed authored development assets**, not production-approved
278 BCE reconstructions. The earlier 52-asset production manifest is not
silently promoted. Proper sanctuary types, rural field/animal detail, facilities,
authored LOD/HLOD, foundations and socket review remain art tasks.
