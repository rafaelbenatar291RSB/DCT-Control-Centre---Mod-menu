# Feature coverage

This is release 0.3.1 of the control centre. The original specification describes a much larger, staged roadmap. Unimplemented features remain unavailable; they do not have working toggles.

| Available feature | Status | Scope |
| --- | --- | --- |
| Add money / quick amounts | Runtime tested | Native AddMoney with balance read-back |
| Exact balance | Runtime tested | CompanyMoney and native notification |
| Infinite money | Runtime tested | Maintains highest observed balance every 250 ms |
| Add tokens | Runtime tested | Native AddTokens; storage limits apply |
| Level advancement | Runtime tested | Catalog XP thresholds, level and progression notification |
| Movement speed | Runtime tested | 0.5–25x; original values restored; does not compound |
| Camera FOV | Runtime tested | 60–120 degrees; restores original |
| Fly / noclip | Experimental | Native movement/collision state and restore tested |
| Simulation speed | Experimental | 0.25–5x global time dilation; restores original |
| Waypoint / teleport / return | Runtime tested | One waypoint per facility session; native safe teleport |
| Construction catalog | Implemented; page construction tested | 135 registered definitions; end-to-end placement remains unverified |
| Free construction | Experimental | Zero catalog costs; price restoration tested; excludes separate hardware shops |
| Custom / Unlimited cable length | Native settings tested | Metres; native 20 m limit observed; Unlimited uses 10,000 km; end-to-end long connection stress unverified |
| Distributor / junction chain depth | Native settings tested | Native 5 stages observed; custom 1–256; Unlimited uses 256; sockets and throughput unchanged |
| Maintenance off | Native settings tested | Keeps installed supplies full, stops water-stage wear and prevents new random equipment, storage drive and cable failures. Existing damage requires repair |
| Unlimited power capacity | Native capacity override | 100,000,000 kW electrical utility ratings, 100,000,000 W rack PSUs and extended UPS backup. Covers all voltage kinds, substations and transformers. Coolant and data share the splitter tiers. Original settings restore. |
| Sell whole rack with X | Native batch tested | Components before rack; native refund verified for 10 components plus rack; hold-X interaction requires enabled toggle |
| Blueprint group removal | Native UI tested; experimental | 80-piece paste tracked, highlighted and removed through confirmation; all pre-existing objects preserved; current-session placements only |
| Infrastructure dashboard / scanner | Runtime tested | Native aggregate power, cooling and rack totals |
| Save backups | Runtime tested | Binary copies verified after writing; originals preserved |
| Restore backup | Implemented | External PowerShell script; closed game; confirmation and safety copy required |
| UI / diagnostics | Partly runtime tested | Navigation, inputs, confirmations and page construction passed; search and drag/resize remain unverified |

## Remaining roadmap

| Requested feature | Status | Limitation |
| --- | --- | --- |
| Free Purchases | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Revenue Multiplier | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| No Operating Costs | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Free Electricity | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Free Water | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Instant Delivery | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Maximum Reputation | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Infinite Power | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Power Multiplier | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| No Power Outages | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Unlimited Cable Capacity | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Infinite UPS Charge | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Auto Power Connection | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Power Visualiser | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Individual Power Control | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Bulk Power Control | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Power Capacity Editor | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Infinite Cooling | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Infinite Water | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Infinite Soft Water | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| No Overheating | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| No Thermal Throttling | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Temperature Editor | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Cooling Multiplier | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Unlimited Pipe Capacity | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Automatic Filter Replacement | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Auto Cooling Connection | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Thermal Imaging | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Water Flow Visualiser | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Instant Water Treatment | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Automatic Cooling Optimisation | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Water Type Inspector | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Cooling Loop Inspector | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Infinite Bandwidth | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Zero Latency | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Unlimited Switch Capacity | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Auto Network Connection | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| No Network Outages | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Network Multiplier | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Network Topology Viewer | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Network Dashboard | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Network Cable Inspector | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Disconnected Device Finder | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Automatic Network Optimisation | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Infinite Hardware Durability | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Repair All | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Maximum Performance | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| CPU Multiplier | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| GPU Multiplier | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| RAM Multiplier | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Storage Multiplier | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Unlock All Hardware | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Remove Hardware Restrictions | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Auto Fill Rack | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Clone Rack | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Bulk Upgrade | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Remote Power Management | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Hardware Inspector | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Automatic Hardware Replacement | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Automatic Hardware Upgrades | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Bulk Repair | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Rack Performance Dashboard | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Hardware Configuration Presets | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Instant AI Training | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| AI Training Multiplier | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Instant Product Development | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Maximum Model Quality | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Unlimited AI Users | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Crypto Mining Multiplier | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Instant Contracts | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Maximum Customer Demand | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Auto Accept Contracts | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| AI Training Dashboard | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Automatic AI Training | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Automatic Contract Management | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Cloud Computing Multiplier | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Service Capacity Editor | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Unlock All Services | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Free Camera | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Freeze Time | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Fullbright | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Extended Interaction Range | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Unlock All Buildings | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Flight Speed | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Teleport to Equipment | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Teleport to Rack | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Custom Waypoints | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Hide HUD | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Construction Camera | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Item Spawner | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Infinite Inventory | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Instant Construction | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Precision Placement | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| No Placement Restrictions | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Multi-Select | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Copy and Paste | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Blueprint System | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Undo and Redo | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Bulk Cable Removal | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Bulk Cable Installation | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Bulk Delete | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Bulk Move | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Bulk Rotation | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Equipment Alignment | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Adjustable Grid Snapping | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Disable Grid Snapping | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Unlimited Construction Materials | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Instant Equipment Placement | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Save Equipment Templates | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Import Blueprints | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Export Blueprints | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Duplicate Entire Room | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Construction Cost Preview | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Connection Preview | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Auto Diagnose | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Auto Fix All | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Bottleneck Detector | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Live Performance Dashboard | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Rack Inspector | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Equipment Finder | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Capacity Calculator | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Automatic Maintenance | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Emergency Shutdown | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Facility Optimiser | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Configuration Profiles | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Infrastructure Health Score | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Equipment Status Overview | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Failure History | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Infrastructure Alerts | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Resource Consumption Tracking | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Historical Statistics | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Infrastructure Upgrade Planner | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Equipment Comparison | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
| Facility Report Export | Not Started / Unavailable | No implemented and runtime-tested adapter in this release. |
