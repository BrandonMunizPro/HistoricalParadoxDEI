Stopped fixture: directly instantiating world.tscn does not activate the plugin.
poc_world.gd requires the exact campaign_boot.gd parent. No accepted report.
Corrected diagnostic uses real campaign_boot.tscn and overrides only optional
startup warmup at the world's node_added notification, before _ready.
