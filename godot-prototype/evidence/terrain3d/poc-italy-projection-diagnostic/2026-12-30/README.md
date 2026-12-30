# Native inverse-projection defect isolation

Minimal actual D3D12/Terrain3D fixture, no original campaign cutover claim. The pre-fix product function at native point (-256906,-441475.2) produces latitude error above 0.001 degree relative to the CPU frame (over 100 m), and GPU height differs from 47.20676 m by more than 1 m. Its native projected witnesses fall outside the drawn edge.

A shader-only Newton correction of latitude and longitude against the same forward trigonometric relation makes both angular errors smaller than 0.001 degree, height within 1 m, and all three projected witnesses covered. Both runs exit 0, known certificate warning only. Exact fixtures/logs/images retained. These boolean channels are a diagnosis, not a precision certification across Italy. The permanent 4096-point GPU arithmetic regression and actual original-boot material comparison must verify the production revision.

The preceding minimal sampling attempt used Camera.unproject_position logical viewport coordinates directly against a physically scaled image. That scratch coordinate error was corrected before these retained checks. Original-boot tests already use explicit projection/image-size calibration.
